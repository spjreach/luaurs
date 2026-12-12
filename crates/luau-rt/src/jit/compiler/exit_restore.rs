use super::*;

// Restore into the trace frame's reserved register block. XMM homes include
// all 16 bytes so a vector can be reconstructed without reloading registers.
const GPR_BYTES: i32 = GPRS.len() as i32 * 8;
const _: () = assert!(GPR_BYTES + XMMS.len() as i32 * 16 <= (EXIT_SLOT - REG_BLOCK) as i32 * 16);

const NIL: u32 = 0;
const CONSTANT: u32 = 1;
const SCALAR: u32 = 2;
const VECTOR: u32 = 3;
const I32: u32 = 4;
const I64: u32 = 5;

/// Three words in the executable's read-only data. The source kind and its
/// frame offset share a word. The argument is a constant, an I32 addend or an
/// I64 scale. The final word holds the TValue tag and extra field.
#[derive(Clone, Copy)]
struct Source([u64; 3]);

impl Source {
    const NONE: Self = Self([0; 3]);

    fn scalar_offset(home: Home) -> Result<i32, String> {
        match home {
            Home::G(reg) => Ok(spill_off(REG_BLOCK)
                + GPRS.iter().position(|&r| r == reg).ok_or("exit GPR home")? as i32 * 8),
            Home::S(slot) => Ok(spill_off(slot)),
            _ => Err("exit scalar without a home".into()),
        }
    }

    fn new(t: &Trace, homes: &[Home], v: Ref) -> Result<Self, String> {
        let ty = t.ty(v);
        let tag = ty.tag().ok_or("exit restore of a non-Lua value")?;
        let (kind, offset, argument) = match (homes[v.index()], &t.inst(v).op) {
            (Home::F(reg), _) => {
                let index = XMMS
                    .iter()
                    .position(|&r| r == reg.0)
                    .ok_or("exit XMM home")?;
                let kind = if ty == IrType::Vector { VECTOR } else { SCALAR };
                (
                    kind,
                    spill_off(REG_BLOCK) + GPR_BYTES + index as i32 * 16,
                    0,
                )
            }
            (home @ (Home::G(_) | Home::S(_)), _) => {
                let kind = if ty == IrType::Vector { VECTOR } else { SCALAR };
                (kind, Self::scalar_offset(home)?, 0)
            }
            (Home::None, Op::KBool(b)) => (CONSTANT, 0, *b as u64),
            (Home::None, Op::KNum(n)) => (CONSTANT, 0, n.to_bits()),
            (Home::None, Op::KInt(n)) => (CONSTANT, 0, *n as u64),
            (Home::None, Op::KPtr(p)) => (CONSTANT, 0, *p as u64),
            (Home::None, Op::I32ToNum(v)) => {
                let (raw, add) = match (homes[v.index()], &t.inst(*v).op) {
                    (Home::None, Op::AddI32(raw, k)) => {
                        let Op::KI32(add) = t.inst(*k).op else {
                            return Err("deferred add of a non-constant".into());
                        };
                        (*raw, add)
                    }
                    _ => (*v, 0),
                };
                (I32, Self::scalar_offset(homes[raw.index()])?, add as u64)
            }
            (Home::None, Op::I64ToNum(v, shift)) => (
                I64,
                Self::scalar_offset(homes[v.index()])?,
                (2f64).powi(-i32::from(*shift)).to_bits(),
            ),
            (Home::None, _) if ty == IrType::Nil => (NIL, 0, 0),
            _ => return Err("exit value without a home".into()),
        };
        let extra = if ty == IrType::LightUserdata {
            LU_TAG_ITERATOR as u32
        } else {
            0
        };
        Ok(Self([
            (u64::from(kind) << 32) | offset as u64,
            argument,
            ((tag as u32 as u64) << 32) | u64::from(extra),
        ]))
    }

    unsafe fn payload(self, frame: *const u8) -> u64 {
        let raw = || {
            frame
                .add(self.0[0] as u32 as usize)
                .cast::<u64>()
                .read_unaligned()
        };
        match (self.0[0] >> 32) as u32 {
            CONSTANT => self.0[1],
            SCALAR => raw(),
            I32 => ((raw() as i32).wrapping_add(self.0[1] as i32) as f64).to_bits(),
            I64 => ((raw() as i64) as f64 * f64::from_bits(self.0[1])).to_bits(),
            _ => unreachable!("invalid exit payload"),
        }
    }

    unsafe fn write(self, frame: *const u8, dst: *mut TValue) {
        let dst = dst.cast::<u8>();
        match (self.0[0] >> 32) as u32 {
            NIL => {}
            VECTOR => {
                let src = frame.add(self.0[0] as u32 as usize);
                std::ptr::copy_nonoverlapping(src, dst, 12);
                dst.add(OFF_TT as usize)
                    .cast::<u32>()
                    .write_unaligned((self.0[2] >> 32) as u32);
                return;
            }
            _ => dst.cast::<u64>().write_unaligned(self.payload(frame)),
        }
        dst.add(OFF_TAGWORD as usize)
            .cast::<u64>()
            .write_unaligned(self.0[2]);
    }
}

/// Cold exits rebuild their tables before restoring ordinary values, just
/// like the inline path. Allocation order follows the snapshot's slots.
pub(super) fn plan(t: &Trace, homes: &[Home], sid: u32, sn: &Snapshot) -> Result<Vec<u64>, String> {
    let mut data = vec![0, 0];
    let mut sunk = Vec::new();
    for e in &sn.entries {
        if !matches!(t.inst(e.value).op, Op::Sunk) || sunk.contains(&e.value) {
            continue;
        }
        sunk.push(e.value);
        let sk = t
            .sinks
            .iter()
            .find(|s| s.at == e.value)
            .ok_or("sunk table without a description")?;
        let st = sk
            .states
            .iter()
            .find(|s| s.snap == sid)
            .ok_or("sunk table without a state for this exit")?;
        let (flag, entry) = if let Some((entry, flag)) = sk.entry {
            (
                Source::scalar_offset(homes[flag.index()])? as u64 + 1,
                Source::new(t, homes, entry)?,
            )
        } else {
            (0, Source::NONE)
        };
        let meta = st
            .meta
            .map(|v| Source::new(t, homes, v))
            .transpose()?
            .unwrap_or(Source::NONE);
        let slots = sn.entries.iter().filter(|x| x.value == e.value);
        data.extend([
            sk.tpl as u64,
            sk.narray as u64,
            sk.nhash as u64,
            flag,
            slots.clone().count() as u64,
            st.fields.len() as u64,
        ]);
        data.extend(entry.0);
        data.extend(meta.0);
        data.extend(slots.map(|x| u64::from(x.slot)));
        for &(node, value) in &st.fields {
            data.push(node as u64);
            data.extend(Source::new(t, homes, value)?.0);
        }
    }
    data[0] = sunk.len() as u64;
    for e in &sn.entries {
        if !matches!(t.inst(e.value).op, Op::Sunk) {
            data[1] += 1;
            data.push(u64::from(e.slot));
            data.extend(Source::new(t, homes, e.value)?.0);
        }
    }
    Ok(data)
}

pub(super) fn emit(a: &mut Asm) {
    a.lea(R::R11, R::Rsp, spill_off(REG_BLOCK));
    for (index, &r) in GPRS.iter().enumerate() {
        a.store(R::R11, index as i32 * 8, r);
    }
    for (index, &reg) in XMMS.iter().enumerate() {
        a.movups_store(R::R11, GPR_BYTES + index as i32 * 16, X(reg));
    }
    a.mov_rr(R::R11, R::Rsp);
    call_out(
        a,
        &[],
        restore as *const () as usize,
        &[Arg::L, Arg::G(R::R13), Arg::G(R::R11), Arg::G(R::R10)],
    );
}

/// The code and its data live in the same allocation. The compiler emits
/// native words but code labels need not be aligned.
unsafe extern "sysv64" fn restore(
    L: *mut lua_State,
    base: *mut TValue,
    frame: *const u8,
    mut data: *const u64,
) {
    unsafe fn take<const N: usize>(data: &mut *const u64) -> [u64; N] {
        let words = data.cast::<[u64; N]>().read_unaligned();
        *data = data.add(N);
        words
    }

    let [sinks, stores] = take(&mut data);
    for _ in 0..sinks {
        let [template, array, hash, flag, slots, fields] = take(&mut data);
        let entry = Source(take(&mut data));
        let meta = Source(take(&mut data));
        let is_first =
            flag != 0 && frame.add(flag as usize - 1).cast::<u64>().read_unaligned() != 0;
        let table = if is_first {
            entry.payload(frame) as *mut LuaTable
        } else if template != 0 {
            helpers::dup_table(L, template as *mut LuaTable)
        } else {
            helpers::new_table(L, array as i64, hash as i64)
        };
        let slots_data = data;
        data = data.add(slots as usize);
        for _ in 0..fields {
            let [node] = take(&mut data);
            let value = Source(take(&mut data));
            if !is_first {
                value.write(frame, &mut (*(*table).node.add(node as usize)).val);
            }
        }
        if !is_first && meta.0[0] != 0 {
            (*table).metatable = meta.payload(frame) as *mut LuaTable;
        }
        for i in 0..slots as usize {
            let slot = slots_data.add(i).read_unaligned();
            let value = Source([
                (u64::from(CONSTANT) << 32),
                table as u64,
                (LUA_TTABLE as u64) << 32,
            ]);
            value.write(frame, base.add(slot as usize));
        }
    }
    for _ in 0..stores {
        let [slot] = take(&mut data);
        Source(take(&mut data)).write(frame, base.add(slot as usize));
    }
}
