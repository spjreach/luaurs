//! Executable memory for native code (x64: Windows and Linux).
//!
//! One region is reserved per process. Its first page holds the unwind data
//! (Windows) and the shared entry stub; native functions are appended after
//! it. One unwind entry covers the whole region and describes the stub's
//! prologue, which every native function runs under (they are entered through
//! the stub), so the system unwinder can unwind through native frames — needed
//! when an error is raised by unwinding (see `ldo.rs`) or a Rust panic passes
//! through. Windows: a `RUNTIME_FUNCTION`; Linux: a DWARF CIE + FDE given to
//! `__register_frame`.

use std::sync::Mutex;

#[cfg(windows)]
mod os {
    #[allow(non_camel_case_types, non_snake_case)]
    #[repr(C)]
    struct RUNTIME_FUNCTION {
        BeginAddress: u32,
        EndAddress: u32,
        UnwindData: u32,
    }

    #[link(name = "kernel32")]
    extern "system" {
        fn VirtualAlloc(addr: *mut u8, size: usize, alloc_type: u32, protect: u32) -> *mut u8;
        fn FlushInstructionCache(process: *mut u8, base: *const u8, size: usize) -> i32;
        fn GetCurrentProcess() -> *mut u8;
        fn RtlAddFunctionTable(table: *const RUNTIME_FUNCTION, count: u32, base: u64) -> u8;
    }

    const MEM_COMMIT: u32 = 0x1000;
    const MEM_RESERVE: u32 = 0x2000;
    const PAGE_EXECUTE_READWRITE: u32 = 0x40;

    pub unsafe fn reserve(size: usize) -> *mut u8 {
        VirtualAlloc(std::ptr::null_mut(), size, MEM_RESERVE, PAGE_EXECUTE_READWRITE)
    }

    pub unsafe fn commit(at: *mut u8, size: usize) -> bool {
        !VirtualAlloc(at, size, MEM_COMMIT, PAGE_EXECUTE_READWRITE).is_null()
    }

    pub unsafe fn flush(at: *const u8, size: usize) {
        FlushInstructionCache(GetCurrentProcess(), at, size);
    }

    /// Unwind data for the stub prologue (see `super::STUB_PROLOGUE`),
    /// covering `[base + stub_off, base + region)`: written into the
    /// region's first bytes.
    pub unsafe fn register_unwind(base: *mut u8, stub_off: usize, region: usize) -> bool {
        //   push rbx; push rbp; push r12; push r13; push r14; push r15; sub rsp, 8
        // (codes in reverse order: offset-of-end, op | info << 4)
        const PUSH: u8 = 0; // UWOP_PUSH_NONVOL
        const ALLOC_SMALL: u8 = 2;
        let codes: [(u8, u8); 7] = [
            (super::STUB_PROLOGUE, ALLOC_SMALL), // 8 bytes: info = (8 - 8) / 8 = 0
            (10, PUSH | (15 << 4)),
            (8, PUSH | (14 << 4)),
            (6, PUSH | (13 << 4)),
            (4, PUSH | (12 << 4)),
            (2, PUSH | (5 << 4)),
            (1, PUSH | (3 << 4)),
        ];
        let mut unwind = vec![1u8 /* version 1, no flags */, super::STUB_PROLOGUE, codes.len() as u8, 0];
        for (off, op) in codes {
            unwind.push(off);
            unwind.push(op);
        }
        unwind.extend_from_slice(&[0, 0]); // pad CountOfCodes to even
        let unwind_off = 64usize;
        std::ptr::copy_nonoverlapping(unwind.as_ptr(), base.add(unwind_off), unwind.len());
        let rf = base as *mut RUNTIME_FUNCTION;
        *rf = RUNTIME_FUNCTION { BeginAddress: stub_off as u32, EndAddress: region as u32, UnwindData: unwind_off as u32 };
        RtlAddFunctionTable(rf, 1, base as u64) != 0
    }
}

#[cfg(target_os = "linux")]
mod os {
    extern "C" {
        fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8;
        /// libgcc (glibc targets) registers the `.eh_frame` data at `begin`
        /// (CIEs and FDEs up to a zero terminator); LLVM's libunwind (musl
        /// targets) takes one FDE
        fn __register_frame(begin: *const u8);
    }
    const PROT_RWX: i32 = 1 | 2 | 4;
    const MAP_PRIVATE: i32 = 0x02;
    const MAP_ANONYMOUS: i32 = 0x20;
    const MAP_NORESERVE: i32 = 0x4000;

    /// The whole region, readable, writable and executable; pages are only
    /// backed once touched (so `commit` has nothing to do).
    pub unsafe fn reserve(size: usize) -> *mut u8 {
        let p = mmap(std::ptr::null_mut(), size, PROT_RWX, MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE, -1, 0);
        if p as isize == -1 { std::ptr::null_mut() } else { p }
    }

    pub unsafe fn commit(_at: *mut u8, _size: usize) -> bool {
        true
    }

    /// (x86 keeps instruction fetch coherent with stores)
    pub unsafe fn flush(_at: *const u8, _size: usize) {}

    fn uleb(v: &mut Vec<u8>, mut x: u64) {
        loop {
            let b = (x & 0x7f) as u8;
            x >>= 7;
            if x == 0 {
                v.push(b);
                return;
            }
            v.push(b | 0x80);
        }
    }

    /// Pads a CIE/FDE (after its length field) to 8 bytes with DW_CFA_nop
    /// and fills in the length.
    fn finish(v: &mut Vec<u8>, start: usize) {
        while (v.len() - start) % 8 != 0 {
            v.push(0);
        }
        let len = (v.len() - start - 4) as u32;
        v[start..start + 4].copy_from_slice(&len.to_le_bytes());
    }

    /// The `.eh_frame` data of the region: a CIE and one FDE from the stub
    /// to the end of the region, with the stub's prologue (push rbx, rbp,
    /// r12, r13, r14, r15 at 1, 2, 4, 6, 8, 10; sub rsp, 8 ending at
    /// STUB_PROLOGUE): after it the CFA is rsp + 64 in all native code.
    /// Returns the data and the offset of its FDE.
    pub fn eh_frame(begin: u64, len: u64) -> (Vec<u8>, usize) {
        const RSP: u64 = 7;
        const RIP: u8 = 16;
        let mut v = Vec::new();
        // CIE
        v.extend_from_slice(&[0; 4]);
        v.extend_from_slice(&0u32.to_le_bytes()); // CIE id
        v.push(1); // version
        v.extend_from_slice(b"zR\0");
        uleb(&mut v, 1); // code alignment
        v.push(0x78); // data alignment -8 (sleb)
        v.push(RIP); // return address register
        uleb(&mut v, 1); // augmentation data length
        v.push(0x00); // FDE pointers: DW_EH_PE_absptr
        v.push(0x0c); // DW_CFA_def_cfa rsp, 8
        uleb(&mut v, RSP);
        uleb(&mut v, 8);
        v.push(0x80 | RIP); // DW_CFA_offset rip, cfa - 8
        uleb(&mut v, 1);
        finish(&mut v, 0);
        // FDE
        let fde = v.len();
        v.extend_from_slice(&[0; 4]);
        v.extend_from_slice(&((fde + 4) as u32).to_le_bytes()); // back to the CIE
        v.extend_from_slice(&begin.to_le_bytes());
        v.extend_from_slice(&len.to_le_bytes());
        uleb(&mut v, 0); // augmentation data length
        let mut at = 0u8;
        let mut cfa = 8u64;
        // (end offset of each push, DWARF register)
        for (end, reg) in [(1u8, 3u8), (2, 6), (4, 12), (6, 13), (8, 14), (10, 15)] {
            v.push(0x40 | (end - at)); // DW_CFA_advance_loc
            at = end;
            cfa += 8;
            v.push(0x0e); // DW_CFA_def_cfa_offset
            uleb(&mut v, cfa);
            v.push(0x80 | reg); // DW_CFA_offset reg, cfa - cfa
            uleb(&mut v, cfa / 8);
        }
        v.push(0x40 | (super::STUB_PROLOGUE - at));
        v.push(0x0e);
        uleb(&mut v, cfa + 8);
        finish(&mut v, fde);
        v.extend_from_slice(&[0; 4]); // terminator
        (v, fde)
    }

    pub unsafe fn register_unwind(base: *mut u8, stub_off: usize, region: usize) -> bool {
        let (data, fde) = eh_frame(base as u64 + stub_off as u64, (region - stub_off) as u64);
        let data = data.leak();
        if cfg!(target_env = "gnu") {
            __register_frame(data.as_ptr());
        } else {
            __register_frame(data.as_ptr().add(fde));
        }
        true
    }
}

/// Size of the reserved region.
const REGION: usize = 256 << 20;
/// Commit granularity.
const COMMIT: usize = 1 << 20;

pub struct CodeMemory {
    base: *mut u8,
    /// bytes committed
    committed: usize,
    /// next free byte
    top: usize,
    /// address of the shared entry stub
    pub enter: usize,
    /// freed blocks (offset, size), reused first-fit
    free: Vec<(usize, usize)>,
}

unsafe impl Send for CodeMemory {}

pub static CODE: Mutex<Option<CodeMemory>> = Mutex::new(None);

/// Total bytes of native code placed so far (`luau-compile --codegennull`).
pub static PLACED: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

/// Size of the entry stub's prologue (see `emit_enter_stub`).
pub const STUB_PROLOGUE: u8 = 14;

impl CodeMemory {
    unsafe fn create() -> Option<CodeMemory> {
        let base = os::reserve(REGION);
        if base.is_null() {
            return None;
        }
        if !os::commit(base, COMMIT) {
            return None;
        }
        let mut m = CodeMemory { base, committed: COMMIT, top: 0, enter: 0, free: Vec::new() };

        // the stub, then the function table entry covering the whole region
        let stub_off = 256usize;
        let stub = super::x64::emit_enter_stub();
        std::ptr::copy_nonoverlapping(stub.as_ptr(), base.add(stub_off), stub.len());
        m.enter = base as usize + stub_off;
        m.top = (stub_off + stub.len() + 63) & !63;

        if !os::register_unwind(base, stub_off, REGION) {
            return None;
        }
        os::flush(base, COMMIT);
        Some(m)
    }

    /// Copies `code` into executable memory; returns its address.
    pub unsafe fn place(&mut self, code: &[u8]) -> Option<usize> {
        PLACED.fetch_add(code.len(), std::sync::atomic::Ordering::Relaxed);
        let need = (code.len() + 31) & !31;
        if let Some(k) = self.free.iter().position(|&(_, size)| size >= need) {
            let (off, size) = self.free[k];
            if size > need {
                self.free[k] = (off + need, size - need);
            } else {
                self.free.swap_remove(k);
            }
            std::ptr::copy_nonoverlapping(code.as_ptr(), self.base.add(off), code.len());
            os::flush(self.base.add(off), code.len());
            return Some(self.base as usize + off);
        }
        let start = (self.top + 31) & !31;
        let end = start + code.len();
        if end > REGION {
            return None;
        }
        while end > self.committed {
            if !os::commit(self.base.add(self.committed), COMMIT) {
                return None;
            }
            self.committed += COMMIT;
        }
        std::ptr::copy_nonoverlapping(code.as_ptr(), self.base.add(start), code.len());
        os::flush(self.base.add(start), code.len());
        self.top = end;
        Some(self.base as usize + start)
    }
}

impl CodeMemory {
    /// Returns a block from `place` (size = the code length it was given).
    pub fn release(&mut self, addr: usize, len: usize) {
        let off = addr - self.base as usize;
        let size = (len + 31) & !31;
        // merge with an adjacent free block when possible
        if let Some(k) = self.free.iter().position(|&(o, sz)| o + sz == off) {
            self.free[k].1 += size;
        } else if let Some(k) = self.free.iter().position(|&(o, _)| off + size == o) {
            self.free[k] = (off, self.free[k].1 + size);
        } else {
            self.free.push((off, size));
        }
    }
}

/// Runs `f` with the process-wide code memory (created on first use).
pub fn with_code<T>(f: impl FnOnce(&mut CodeMemory) -> Option<T>) -> Option<T> {
    let mut g = CODE.lock().ok()?;
    if g.is_none() {
        *g = unsafe { CodeMemory::create() };
    }
    f(g.as_mut()?)
}

/// Address of the entry stub (code memory must exist).
pub fn enter_stub() -> usize {
    with_code(|m| Some(m.enter)).unwrap_or(0)
}
