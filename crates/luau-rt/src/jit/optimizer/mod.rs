//! IR optimization passes (DeepSeek).
//!
//! Each pass is `fn(&mut Trace) -> bool` (`true` when it changed the trace).
//! Passes rewrite instructions in place and turn removed ones into `Op::Nop`,
//! so every `Ref` index stays stable (snapshots and Phis point at them).
//! `optimize_checked` validates after every pass and after the fixpoint.

use luau_common::fflags;
use super::ir::validate;
use super::trace::Trace;

pub mod abc;
pub mod constant_folding;
pub mod copy_propagation;
pub mod cse;
pub mod dce;
pub mod forwarding;
pub mod hoist_consts;
pub mod hoist_guards;
pub mod licm;
pub mod narrow;
pub mod redundant;
pub mod sink;
pub mod strength;
pub mod util;

#[cfg(test)]
mod tests;

/// Runs the pass pipeline to a fixed point, validating after each pass.
/// Validates the IR between passes in debug builds (or with
/// `LUAU_TRACE_VALIDATE=1`): a full walk per pass, too slow to pay on every
/// trace in release.
thread_local! {
    /// LUAU_TRACE_PASSTIME: time per pass (since the previous check)
    static PASS_T: std::cell::RefCell<(Option<std::time::Instant>, Vec<(String, u128)>)> = const { std::cell::RefCell::new((None, Vec::new())) };
}

struct PassReport;
impl Drop for PassReport {
    fn drop(&mut self) {
        PASS_T.with(|p| {
            let p = p.borrow();
            let mut v = p.1.clone();
            v.sort_by(|a, b| b.1.cmp(&a.1));
            for (n, t) in v.iter().take(12) {
                eprintln!("[PASS] {:<28} {:.3} ms", n, *t as f64 / 1e6);
            }
        });
    }
}

fn pass_time(after: &str) {
    if !fflags::TRACE_PASSTIME.get() {
        return;
    }
    static REPORT: std::sync::OnceLock<()> = std::sync::OnceLock::new();
    PASS_T.with(|p| {
        let mut p = p.borrow_mut();
        let now = std::time::Instant::now();
        if let Some(t0) = p.0 {
            let d = now.duration_since(t0).as_nanos();
            match p.1.iter_mut().find(|x| x.0 == after) {
                Some(x) => x.1 += d,
                None => p.1.push((after.to_string(), d)),
            }
        }
        p.0 = Some(now);
    });
    REPORT.get_or_init(|| {
        // (reported at thread exit)
        thread_local! { static R: PassReport = const { PassReport }; }
        R.with(|_| {});
    });
}

fn check(t: &Trace, after: &str) -> Result<(), String> {
    pass_time(after);
    if cfg!(debug_assertions) || fflags::TRACE_VALIDATE.get() {
        validate(t).map_err(|e| format!("after {after}: {e}"))
    } else {
        Ok(())
    }
}

pub fn optimize_checked(t: &mut Trace) -> Result<(), String> {
    // The validator reads the actual entries after every pass.
    let deferred = !(cfg!(debug_assertions) || fflags::TRACE_VALIDATE.get());
    pass_time("(start)");
    // The passes in a fixed cycle until a whole cycle changes nothing (at
    // most 5 cycles). A pass that changed nothing on this trace changes
    // nothing on it again, so the cycle stops as soon as every pass has run
    // once on the current trace without a change - mid-cycle, not after one
    // more full cycle (the run sequence is a prefix of the full-cycle
    // version's, and what it skips would change nothing).
    let mut refs = util::SnapshotRefs::new(t, deferred);
    type Pass = fn(&mut Trace, &mut util::SnapshotRefs) -> bool;
    const PASSES: [(Pass, &str); 8] = [
        (|t, _| constant_folding::run(t), "constant_folding"),
        (copy_propagation::run_with_refs, "copy_propagation"),
        (|t, _| strength::run(t), "strength"),
        (cse::run_with_refs, "cse"),
        (redundant::run_with_refs, "redundant"),
        (forwarding::run_with_refs, "forwarding"),
        (dce::run_with_refs, "dce"),
        (licm::run_with_refs, "licm"),
    ];
    let mut quiet = 0;
    for k in 0..5 * PASSES.len() {
        let (pass, name) = PASSES[k % PASSES.len()];
        if k % PASSES.len() == 0 && fflags::TRACE_ROUNDS.get() {
            eprintln!("[ROUND] {}", k / PASSES.len());
        }
        if pass(t, &mut refs) {
            quiet = 0;
        } else {
            quiet += 1;
        }
        check(t, name)?;
        if quiet == PASSES.len() {
            break;
        }
    }
    check(t, "fixpoint")?;
    if narrow::run_with_refs(t, &mut refs)
        | narrow::int_induction_with_refs(t, &mut refs)
        | narrow::int_mod_phi_with_refs(t, &mut refs)
    {
        check(t, "narrow+narrow+narrow")?;
        // (the conversions may now be loop-invariant or common: the same
        // cycle-until-quiet as above, at most 3 cycles)
        const CLEANUP: [Pass; 4] =
            [cse::run_with_refs, redundant::run_with_refs, dce::run_with_refs, licm::run_with_refs];
        let mut quiet = 0;
        for k in 0..3 * CLEANUP.len() {
            if CLEANUP[k % CLEANUP.len()](t, &mut refs) {
                quiet = 0;
            } else {
                quiet += 1;
            }
            if quiet == CLEANUP.len() {
                break;
            }
        }
        check(t, "cse+redundant+dce+licm")?;
    }
    hoist_consts::run_with_refs(t, &mut refs);
    refs.finish(t);
    check(t, "hoist_consts")?;
    sink::run(t);
    check(t, "sink")?;
    // (sinking drops stores that kept loads in the loop)
    if hoist_guards::run(t) {
        check(t, "hoist_guards")?;
        // (loop values carried in memory become PHIs there: integers too -
        // not with sunk tables: these passes don't keep their states)
        if t.sinks.is_empty() && narrow::int_mod_phi(t) {
            check(t, "narrow")?;
            let _ = cse::run(t) | dce::run(t);
            check(t, "cse+dce")?;
        }
    }
    // (with the array sizes hoisted: counting loops' bounds checks move
    // before the loop; not with sunk tables, whose states the reordering
    // passes after sinking don't all keep)
    if t.sinks.is_empty() && abc::run(t) {
        check(t, "abc")?;
    }
    // (the compiler validates the trace once more before generating code)
    check(t, "end")
}

/// Convenience entry point for callers that already checked the trace.
/// Debug builds assert on a broken result; release builds leave it to the
/// final `optimize_checked` caller/backend.
pub fn optimize(t: &mut Trace) {
    if let Err(error) = optimize_checked(t) {
        if fflags::TRACE_VALIDATE.get() {
            eprintln!("[TRACE] invalid IR from the optimizer: {error}");
        }
        debug_assert!(false, "trace optimizer produced invalid IR: {error}");
    }
}
