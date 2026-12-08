//! Trace -> native code.

#[cfg(all(target_arch = "x86_64", any(windows, target_os = "linux")))]
pub mod x64;

use super::trace::Trace;

/// Native code for a trace. `entry` is an
/// `extern "sysv64" fn(base: StkId, L: *mut lua_State) -> u32` returning the
/// snapshot it exited through (high bit set: interrupted at the loop header,
/// low bits = the loop-closing snapshot whose slots were written back).
#[derive(Clone, Copy)]
pub struct CompiledTrace {
    pub entry: usize,
    pub size: usize,
    /// root trace: where a side trace jumps to run it again (after the
    /// prologue: base and L already in r13 / r12)
    pub reentry: usize,
    /// root trace: where a side trace may jump to run the loop body again
    /// without the pre-loop part (0: none; see `x64::compile`)
    pub body_entry: usize,
    /// root trace: the body re-entry taking the PHIs' values in their homes
    /// (`Trace::phi_homes`), not from the stack (0: none)
    pub body_regs: usize,
    /// root trace: spill slots side traces must leave alone
    pub reserved: u32,
    /// root trace: (slot, kind 0 gpr / 1 xmm / 2 spill, register or spill
    /// slot, type) of each PHI - where `body_regs` expects its value
    pub phi_homes: &'static [(u16, u8, u8, crate::jit::ir::types::IrType)],
}

pub type TraceFn = unsafe extern "sysv64" fn(*mut crate::lobject::TValue, *mut crate::lobject::lua_State) -> u32;

/// How a trace ends: looping, jumping to its root's re-entry (a side
/// trace), or jumping through a link cell to another loop's trace.
#[derive(Clone, Copy, PartialEq)]
pub enum End {
    Loop,
    Root(usize),
    Cell(usize),
    /// a side trace running its root's body again with the PHIs' values
    /// moved into their homes: (the root's `body_regs`, its `body_entry` -
    /// used when the values can't be moved)
    RootRegs(usize, usize),
}

pub struct CompiledExits {
    pub registers: Vec<Vec<(u16, u8, u8)>>,
    pub values: Vec<Vec<(super::trace::ExitValue, u8)>>,
}

/// `t.tag` and `t.link_table` must be set. Side traces (`t.side_of`) have
/// no prologue: they run in their root's frame.
pub fn compile(t: &Trace, end: End) -> Result<(CompiledTrace, CompiledExits), String> {
    super::ir::validate(t)?;
    #[cfg(all(target_arch = "x86_64", any(windows, target_os = "linux")))]
    {
        let code = unsafe { x64::compile(t, end)? };
        // (LUAU_TRACE_ASM=dir: the machine code, for a disassembler)
        if let Some(dir) = luau_common::fflags::TRACE_ASM.get() {
            let _ = std::fs::create_dir_all(&dir);
            let _ = std::fs::write(std::path::Path::new(&dir).join(format!("trace-{}{}.bin", t.id.0, if t.side_of.is_some() { "s" } else { "" })), &code.bytes);
        }
        let entry = crate::codegen::mem::with_code(|m| unsafe { m.place(&code.bytes) }).ok_or("out of executable memory")?;
        Ok((CompiledTrace { entry, size: code.bytes.len(), reentry: entry + code.reentry, body_entry: code.body_entry.map_or(0, |o| entry + o), body_regs: code.body_regs.map_or(0, |o| entry + o), reserved: code.reserved, phi_homes: code.phi_homes }, CompiledExits { registers: code.exit_regs, values: code.exit_values }))
    }
    #[cfg(not(all(target_arch = "x86_64", any(windows, target_os = "linux"))))]
    {
        let _ = end;
        Err("no trace compiler for this platform".into())
    }
}
