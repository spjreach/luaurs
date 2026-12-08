//! Building a trace's IR while recording.
//!
//! The builder keeps the recorder's view of the VM stack: for each slot,
//! the IR value it currently holds (if the trace has read or written it).
//! Reading a slot that hasn't been touched emits a guarded `SLoad`;
//! writing one just updates the map (the store happens in snapshots and
//! at trace exit, LuaJIT style).

use super::instruction::{Inst, Op, Ref, SnapId};
use super::types::IrType;
use crate::jit::snapshots::{SnapEntry, SnapFrame, Snapshot};
use crate::jit::trace::Trace;
use luau_common::fasthash::HashMap;

pub struct IrBuilder {
    pub trace: Trace,
    /// bytecode index that a snapshot taken now resumes at
    pub pc: u32,
    /// slot -> current value (None: untouched, still in the VM stack)
    slots: Vec<Option<Ref>>,
    /// Bitset of slots written by the trace, in ascending slot order.
    dirty: Vec<u64>,
    consts: HashMap<ConstKey, Ref>,
    /// the last snapshot, reused while nothing it covers changed
    last_snap: Option<(SnapId, u32, usize)>,
    /// bumped on every slot write (invalidates `last_snap`)
    writes: usize,
    /// slot offset of the current (innermost inlined) frame: `slot`,
    /// `peek`, `set_slot` and `forget_slot` take frame-relative slots
    pub off: usize,
    /// inlined frames, outermost first (copied into snapshots)
    pub frames: Vec<SnapFrame>,
    /// see `Snapshot::top`
    pub(crate) top: Option<u16>,
    /// inside a metamethod (called from C: its frame can't be recreated):
    /// every exit resumes at the arithmetic instruction that called it
    pub forced: Option<SnapId>,
    /// a call of Lua code was recorded: slots are read where they are used
    /// (SReload), not once at trace entry
    pub reload: bool,
    /// trace slots whose type is known on entry (a side trace: what its
    /// parent's exit wrote or checked) - their loads need no tag check
    pub known: Vec<Option<IrType>>,
}

#[derive(Clone, Copy, PartialEq, Eq, Hash)]
enum ConstKey {
    Nil,
    Bool(bool),
    Num(u64),
    Int(i64),
    Ptr(usize, u8),
    I32(i32),
}

impl IrBuilder {
    pub fn new(trace: Trace, nslots: usize, pc: u32) -> IrBuilder {
        IrBuilder {
            trace,
            pc,
            slots: vec![None; nslots],
            dirty: vec![0; nslots.div_ceil(64)],
            consts: HashMap::default(),
            last_snap: None,
            writes: 0,
            off: 0,
            frames: Vec::new(),
            top: None,
            forced: None,
            reload: false,
            known: Vec::new(),
        }
    }

    /// The finished trace.
    pub fn into_trace(self) -> Trace {
        self.trace
    }

    /// Slots read (loaded) by the trace so far, with their SLoad.
    pub fn loaded(&self) -> Vec<(usize, Ref)> {
        let mut v = Vec::new();
        for (i, inst) in self.trace.insts.iter().enumerate() {
            if let Op::SLoad { slot, .. } = inst.op {
                v.push((slot as usize, Ref(i as u32)));
            }
        }
        v
    }

    pub fn emit(&mut self, op: Op, ty: IrType) -> Ref {
        let r = Ref(self.trace.insts.len() as u32);
        self.trace.insts.push(Inst { op, ty });
        r
    }

    fn konst(&mut self, key: ConstKey, op: Op, ty: IrType) -> Ref {
        if let Some(&r) = self.consts.get(&key) {
            return r;
        }
        let r = self.emit(op, ty);
        self.consts.insert(key, r);
        r
    }

    pub fn knil(&mut self) -> Ref {
        self.konst(ConstKey::Nil, Op::KNil, IrType::Nil)
    }
    pub fn kbool(&mut self, b: bool) -> Ref {
        self.konst(ConstKey::Bool(b), Op::KBool(b), IrType::Boolean)
    }
    pub fn knum(&mut self, n: f64) -> Ref {
        self.konst(ConstKey::Num(n.to_bits()), Op::KNum(n), IrType::Number)
    }
    pub fn kint(&mut self, n: i64) -> Ref {
        self.konst(ConstKey::Int(n), Op::KInt(n), IrType::Integer)
    }
    pub fn ki32(&mut self, n: i32) -> Ref {
        self.konst(ConstKey::I32(n), Op::KI32(n), IrType::I32)
    }
    pub fn kptr(&mut self, p: usize, ty: IrType) -> Ref {
        self.konst(ConstKey::Ptr(p, ty as u8), Op::KPtr(p), ty)
    }

    /// The value of stack slot `slot`; `ty` is the type observed in the
    /// interpreter right now (its guard checks that on later runs).
    pub fn slot(&mut self, slot: usize, ty: IrType) -> Ref {
        let slot = self.abs(slot);
        if let Some(r) = self.slots[slot] {
            return r;
        }
        let snap = self.snapshot();
        let r = if self.reload {
            self.emit(Op::SReload { slot: slot as u16, snap }, ty)
        } else {
            let guarded = self.known.get(slot).copied().flatten() != Some(ty);
            self.emit(Op::SLoad { slot: slot as u16, guarded, snap }, ty)
        };
        self.slots[slot] = Some(r);
        r
    }

    /// Trace slots the trace has a value for.
    pub fn known_slots(&self) -> Vec<usize> {
        self.slots.iter().enumerate().filter(|(_, v)| v.is_some()).map(|(s, _)| s).collect()
    }

    /// The value currently mapped to `slot`, if any (no load).
    pub fn peek(&mut self, slot: usize) -> Option<Ref> {
        let slot = self.abs(slot);
        self.slots[slot]
    }

    /// Frame-relative slot -> trace slot (growing the slot map).
    fn abs(&mut self, slot: usize) -> usize {
        let s = self.off + slot;
        if s >= self.slots.len() {
            self.slots.resize(s + 1, None);
            self.dirty.resize(s / 64 + 1, 0);
        }
        s
    }

    /// Enters an inlined call frame whose base is frame-relative slot
    /// `base` of the current frame.
    pub fn push_frame(&mut self, f: SnapFrame) {
        self.off = f.base as usize;
        self.frames.push(f);
        self.writes += 1;
    }

    /// PREPVARARGS in the innermost frame: its base moves up by `shift`.
    pub fn shift_frame(&mut self, shift: u16) {
        let f = self.frames.last_mut().expect("an inlined frame");
        f.base += shift;
        f.shift = shift;
        f.vararg = true;
        self.off = f.base as usize;
        self.writes += 1;
    }

    /// Sets (or clears) the stack top that snapshots carry.
    pub fn set_top(&mut self, top: Option<usize>) {
        self.top = top.map(|t| t as u16);
        self.writes += 1;
    }

    /// The trace's frame became another (its caller, after a RETURN in a
    /// function trace): nothing is known about the new frame's slots, and
    /// they are read where used (SReload).
    pub fn rebase(&mut self) {
        self.slots.fill(None);
        self.dirty.fill(0);
        self.known.clear();
        self.reload = true;
        self.top = None;
        self.writes += 1;
    }

    /// Leaves the innermost inlined frame: its slots (from its function
    /// slot up) are dead.
    pub fn pop_frame(&mut self) -> Option<SnapFrame> {
        let f = self.frames.pop()?;
        let from = f.func_slot();
        if from < self.slots.len() {
            self.slots[from..].fill(None);
            self.dirty[from / 64] &= (1u64 << (from % 64)) - 1;
            self.dirty[from / 64 + 1..].fill(0);
        }
        self.off = self.frames.last().map_or(0, |g| g.base as usize);
        self.writes += 1;
        Some(f)
    }

    pub fn set_slot(&mut self, slot: usize, v: Ref) {
        let slot = self.abs(slot);
        self.slots[slot] = Some(v);
        self.dirty[slot / 64] |= 1u64 << (slot % 64);
        self.writes += 1;
    }

    /// Forget a slot's value (written in a way the trace doesn't model):
    /// the next read reloads it.
    pub fn forget_slot(&mut self, slot: usize) {
        let slot = self.abs(slot);
        self.slots[slot] = None;
        self.dirty[slot / 64] &= !(1u64 << (slot % 64));
        self.writes += 1;
    }

    /// A snapshot of the current state (resuming at `self.pc`); consecutive
    /// guards with no slot writes in between share one.
    pub fn snapshot(&mut self) -> SnapId {
        if let Some(f) = self.forced {
            return f;
        }
        if let Some((id, pc, w)) = self.last_snap {
            if pc == self.pc && w == self.writes {
                return id;
            }
        }
        let count = self.dirty.iter().map(|word| word.count_ones() as usize).sum();
        let mut entries = Vec::with_capacity(count);
        entries.extend(self.dirty_slots().map(|slot| SnapEntry { slot: slot as u16, value: self.slots[slot].unwrap() }));
        let id = SnapId(self.trace.snapshots.len() as u32);
        self.trace.snapshots.push(Snapshot { pc: self.pc, entries, ref_limit: Ref(self.trace.insts.len() as u32), frames: self.frames.clone(), top: self.top, stack_current: self.reload });
        self.last_snap = Some((id, self.pc, self.writes));
        id
    }

    /// A snapshot of its own (not shared with other guards: its pc may be
    /// changed).
    pub fn snapshot_fresh(&mut self) -> SnapId {
        self.last_snap = None;
        let id = self.snapshot();
        self.last_snap = None;
        id
    }

    /// Slots written by the trace and their values (for loop closing: the
    /// loop-carried values).
    pub fn written(&self) -> Vec<(usize, Ref)> {
        self.dirty_slots().map(|slot| (slot, self.slots[slot].unwrap())).collect()
    }

    fn dirty_slots(&self) -> impl Iterator<Item = usize> + '_ {
        self.dirty.iter().copied().enumerate().flat_map(|(word, mut bits)| {
            std::iter::from_fn(move || {
                if bits == 0 {
                    return None;
                }
                let slot = word * 64 + bits.trailing_zeros() as usize;
                bits &= bits - 1;
                Some(slot)
            })
        })
    }
}
