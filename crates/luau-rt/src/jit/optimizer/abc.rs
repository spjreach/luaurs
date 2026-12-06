//! Array bounds checks of counting loops move before the loop.
//!
//! In a loop whose integer counter `i` starts at `e`, steps up by a positive
//! `step` and continues only while `i + step <= lim` (or `<`), every value
//! the body sees lies in `[e, lim]` (`lim - 1` for `<`). A body check
//! `i + K <u size` with `size` and `lim` fixed before the loop then holds for
//! every iteration when it holds at both ends, so it is replaced by checks
//! before the loop (as LuaJIT does for loop-indexed arrays):
//!
//! - `0 < step` (when not a positive constant),
//! - `lim < 2^30` (the counter can't wrap around),
//! - `e + K <u size` and `lim + K <u size`.
//!
//! Their exits resume at the loop's start with nothing done (the entry
//! snapshot), and side traces never start there, so a side trace re-entering
//! the body still continues one counter from `[e, lim]`.

use super::super::ir::instruction::{Inst, Op, Ref, SnapId};
use super::super::ir::types::IrType;
use super::super::trace::Trace;
use super::hoist_consts::move_before_loop;
use crate::jit::ir::instruction::Cmp;

pub fn run(t: &mut Trace) -> bool {
    if luau_common::fflags::TRACE_NOABC.get() {
        return false;
    }
    let Some(loop_ref) = t.loop_ref else { return false };
    let l = loop_ref.index();
    let n = t.insts.len();
    let pre = |r: Ref| r.index() < l;
    let ki32 = |t: &Trace, r: Ref| match t.inst(r).op {
        Op::KI32(c) => Some(c),
        _ => None,
    };
    // counters: phi -> (entry, step, limit, limit adjustment)
    let mut counters: Vec<(Ref, Ref, Ref, Ref, i32)> = Vec::new();
    for j in l + 1..n {
        let Op::Phi { pre: e, back } = t.insts[j].op else { continue };
        if t.insts[j].ty != IrType::I32 || !pre(e) {
            continue;
        }
        let phi = Ref(j as u32);
        let Op::AddI32(x, y) = t.inst(back).op else { continue };
        let step = if x == phi { y } else if y == phi { x } else { continue };
        if !pre(step) || ki32(t, step).is_some_and(|c| c <= 0) {
            continue;
        }
        // the loop's condition on the next value
        let exit = (l + 1..n).find_map(|k| match t.insts[k].op {
            Op::Guard { cmp: Cmp::Le, a, b, .. } if a == back && pre(b) => Some((b, 0)),
            Op::Guard { cmp: Cmp::Lt, a, b, .. } if a == back && pre(b) => Some((b, -1)),
            _ => None,
        });
        let Some((lim, adj)) = exit else { continue };
        if t.ty(lim) != IrType::I32 || t.ty(step) != IrType::I32 {
            continue;
        }
        counters.push((phi, e, step, lim, adj));
    }
    if counters.is_empty() {
        return false;
    }
    let mut changed = false;
    let mut new_insts: Vec<Inst> = Vec::new();
    // (the new instructions go after the current ones, then before the loop)
    let mut next = n as u32;
    let mut push = |v: &mut Vec<Inst>, op: Op, ty: IrType| {
        v.push(Inst { op, ty });
        next += 1;
        Ref(next - 1)
    };
    let mut checked: Vec<Ref> = Vec::new();
    for k in l + 1..n {
        let Op::Guard { cmp: Cmp::ULt, a: idx, b: size, .. } = t.insts[k].op else { continue };
        if !pre(size) || t.ty(size) != IrType::I32 {
            continue;
        }
        let (phi, off) = match t.inst(idx).op {
            Op::AddI32(x, y) if counters.iter().any(|c| c.0 == x) => match ki32(t, y) {
                Some(c) => (x, c),
                None => continue,
            },
            Op::AddI32(x, y) if counters.iter().any(|c| c.0 == y) => match ki32(t, x) {
                Some(c) => (y, c),
                None => continue,
            },
            _ if counters.iter().any(|c| c.0 == idx) => (idx, 0),
            _ => continue,
        };
        if !(-(1 << 16)..(1 << 16)).contains(&off) {
            continue;
        }
        let &(_, e, step, lim, adj) = counters.iter().find(|c| c.0 == phi).unwrap();
        let snap = SnapId(0);
        if !checked.contains(&phi) {
            checked.push(phi);
            if ki32(t, step).is_none() {
                let zero = push(&mut new_insts, Op::KI32(0), IrType::I32);
                push(&mut new_insts, Op::Guard { cmp: Cmp::Lt, a: zero, b: step, snap }, IrType::Nil);
            }
            let big = push(&mut new_insts, Op::KI32(1 << 30), IrType::I32);
            push(&mut new_insts, Op::Guard { cmp: Cmp::Lt, a: lim, b: big, snap }, IrType::Nil);
        }
        let ko = push(&mut new_insts, Op::KI32(off), IrType::I32);
        let lo = push(&mut new_insts, Op::AddI32(e, ko), IrType::I32);
        push(&mut new_insts, Op::Guard { cmp: Cmp::ULt, a: lo, b: size, snap }, IrType::Nil);
        let kh = push(&mut new_insts, Op::KI32(off + adj), IrType::I32);
        let hi = push(&mut new_insts, Op::AddI32(lim, kh), IrType::I32);
        push(&mut new_insts, Op::Guard { cmp: Cmp::ULt, a: hi, b: size, snap }, IrType::Nil);
        t.insts[k].op = Op::Nop;
        changed = true;
    }
    if changed {
        let first = t.insts.len();
        t.insts.extend(new_insts);
        let moved: Vec<usize> = (first..t.insts.len()).collect();
        move_before_loop(t, &moved);
    }
    changed
}
