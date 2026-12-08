//! Not a workspace member: the input of rellvm, emitted with rustc -O --crate-type=lib -Cpanic=abort -Cno-prepopulate-passes --emit=llvm-ir.
#![no_std]
#[unsafe(no_mangle)]
pub extern "C" fn sum_of_squares(p: *const u32, n: usize) -> u32 {
    let xs = unsafe { core::slice::from_raw_parts(p, n) };
    xs.iter().map(|x| x * x).sum()
}
