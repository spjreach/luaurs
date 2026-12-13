//! Constants used in the loop body move in front of the `Loop` marker.
//!
//! The recorder leaves them in the body (each iteration rematerializes
//! them, keeping their registers free in between). A `movabs` + `movq` per
//! use per iteration costs more than holding them: the backend spills the
//! values live to the loop's end first when registers run out, and a
//! spilled constant is one load. Constants have no operands, so moving one
//! earlier never breaks a definition-before-use order; this pass renumbers
//! the trace (a permutation) and remaps every reference.

use super::super::ir::instruction::{Op, Ref};
use super::super::recorder::remap_operands;
use super::super::trace::Trace;
use super::util::SnapshotRefs;

pub fn run(t: &mut Trace) {
    run_with_refs(t, &mut SnapshotRefs::default());
}

pub(super) fn run_with_refs(t: &mut Trace, refs: &mut SnapshotRefs) {
    let Some(loop_ref) = t.loop_ref else { return };
    let l = loop_ref.index();
    let n = t.insts.len();
    // (not a PHI's back value: that must stay in the body - `x = 1` each
    // iteration)
    let backs = super::util::phi_back_refs(t);
    let moved: Vec<usize> = (l + 1..n).filter(|&i| t.insts[i].is_const() && !backs.contains(&Ref(i as u32))).collect();
    if !moved.is_empty() {
        move_before_loop_with_refs(t, &moved, refs);
    }
}

/// Moves instructions `moved` (after the Loop marker, their operands all
/// defined before it) to just before it, in that order: renumbers the
/// trace and remaps every reference.
pub fn move_before_loop(t: &mut Trace, moved: &[usize]) {
    move_before_loop_with_refs(t, moved, &mut SnapshotRefs::default());
}

pub(super) fn move_before_loop_with_refs(t: &mut Trace, moved: &[usize], refs: &mut SnapshotRefs) {
    let Some(loop_ref) = t.loop_ref else { return };
    let l = loop_ref.index();
    let n = t.insts.len();
    let set: luau_common::fasthash::HashSet<usize> = moved.iter().copied().collect();
    // new order: pre-loop, the moved ones, Loop, the rest
    let mut order: Vec<usize> = (0..l).collect();
    order.extend(moved.iter().copied());
    order.push(l);
    order.extend((l + 1..n).filter(|i| !set.contains(i)));
    reorder_with_refs(t, &order, refs);
}

/// Renumbers the trace: instruction `order[k]` becomes number k (every
/// reference remapped; `order` is a permutation keeping definitions
/// before uses, Phi back values excepted). Returns old -> new.
pub fn reorder(t: &mut Trace, order: &[usize]) -> Vec<u32> {
    reorder_with_refs(t, order, &mut SnapshotRefs::default())
}

pub(super) fn reorder_with_refs(t: &mut Trace, order: &[usize], refs: &mut SnapshotRefs) -> Vec<u32> {
    let n = t.insts.len();
    let loop_ref = t.loop_ref;
    let mut new_of = vec![0u32; n];
    for (new, &old) in order.iter().enumerate() {
        new_of[old] = new as u32;
    }
    let rm = |r: Ref| Ref(new_of[r.index()]);
    let old = std::mem::take(&mut t.insts);
    t.insts = order
        .iter()
        .map(|&i| {
            let mut inst = old[i].clone();
            remap_operands(&mut inst.op, &rm);
            inst
        })
        .collect();
    refs.remap(t, rm);
    for sn in &mut t.snapshots {
        sn.ref_limit = Ref(u32::MAX);
    }
    t.loop_ref = loop_ref.map(rm);
    for sk in &mut t.sinks {
        sk.at = rm(sk.at);
        if let Some((x, e)) = sk.entry.as_mut() {
            *x = rm(*x);
            *e = rm(*e);
        }
        for st in &mut sk.states {
            for f in &mut st.fields {
                f.1 = rm(f.1);
            }
            st.meta = st.meta.map(rm);
        }
    }
    // each snapshot covers what is defined before its first user (or
    // everything it names). An unguarded SLoad never exits: not a user. (A
    // side trace's loads of the values its parent's exit left in registers
    // name the entry snapshot and move to the front: counted, they emptied
    // that snapshot, and an exit through it - a failed entry check - lost
    // those values: sat.lua, http.lua)
    for (i, inst) in t.insts.iter().enumerate() {
        if matches!(inst.op, Op::SLoad { guarded: false, .. }) {
            continue;
        }
        if let Some(s) = inst.snapshot() {
            let sn = &mut t.snapshots[s.0 as usize];
            sn.ref_limit = Ref(sn.ref_limit.0.min(i as u32));
        }
    }
    for sn in &mut t.snapshots {
        if sn.ref_limit.0 == u32::MAX {
            sn.ref_limit = refs.ref_limit(sn);
        }
    }
    let _ = Op::Nop;
    new_of
}
