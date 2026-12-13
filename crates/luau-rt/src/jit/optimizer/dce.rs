//! Dead-code elimination.
//!
//! Removes pure instructions (and unused Phis) whose result is never read.
//! `Nop` is used instead of deleting an entry so refs stay valid.  Snapshot
//! entries are treated as uses; an exit can still need them after a guard is
//! rewritten, and keeping a value is cheaper than a dangling ref.

use super::super::ir::instruction::Op;
use super::super::trace::Trace;

pub fn run(t: &mut Trace) -> bool {
    run_with_refs(t, &mut super::util::SnapshotRefs::default())
}

pub(super) fn run_with_refs(t: &mut Trace, refs: &mut super::util::SnapshotRefs) -> bool {
    // use counts (snapshot entries count) and a worklist: removing an
    // instruction may leave its operands unused. The same fixpoint as
    // re-walking the whole trace until nothing changes, in one walk.
    let n = t.insts.len();
    let mut uses = vec![0u32; n];
    for inst in &t.insts {
        for o in inst.operands() {
            if o.index() < n {
                uses[o.index()] += 1;
            }
        }
    }
    refs.for_each(t, |r| {
        if r.index() < n {
            // A snapshot use is never decremented by the worklist.
            uses[r.index()] += 1;
        }
    });
    let removable = |t: &Trace, i: usize| {
        let op = &t.insts[i].op;
        !matches!(op, Op::Nop) && (t.insts[i].is_pure() || matches!(op, Op::Phi { .. }))
    };
    let mut work: Vec<usize> = (0..n).filter(|&i| uses[i] == 0 && removable(t, i)).collect();
    let mut any = false;
    while let Some(i) = work.pop() {
        if !removable(t, i) {
            continue;
        }
        let ops = t.insts[i].operands();
        t.insts[i].op = Op::Nop;
        any = true;
        for o in ops {
            let j = o.index();
            if j < n {
                uses[j] -= 1;
                if uses[j] == 0 && removable(t, j) {
                    work.push(j);
                }
            }
        }
    }
    any
}
