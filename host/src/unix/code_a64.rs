//! Fault recovery for native code on Linux aarch64 (interpreter mode).
use tinydroid_core::a64::trap;
use std::ffi::c_void;

/// A fault that is nobody's. True if execution goes on where somebody waits for it.
pub unsafe fn resume(ctx: *mut c_void, a: usize) -> bool {
    let mc = &mut (*(ctx as *mut libc::ucontext_t)).uc_mcontext;
    let mut r = trap::Regs { regs: mc.regs, sp: mc.sp, pc: mc.pc, pstate: mc.pstate };
    if !trap::fault(&mut r, a as u64) { return false; }
    mc.regs = r.regs;
    mc.sp = r.sp;
    mc.pc = r.pc;
    mc.pstate = r.pstate;
    true
}
