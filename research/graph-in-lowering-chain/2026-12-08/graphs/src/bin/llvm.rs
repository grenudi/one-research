//! LLVM's graph of values and their uses, counted through the system's libLLVM 23 - the same library Arch's rustc
//! links - by llvm-sys. It reads the bitcode rustc wrote (`--emit=llvm-bc`): the one way in that needs no nightly
//! flag; inside rustc's own process the way is `-Z llvm-plugins` (no Rust binding for LLVM 23 yet). Counts the
//! module's functions, basic blocks and instructions, the def-use edges (every use of an instruction's value), the
//! control-flow edges between blocks and the call graph between functions.
//!
//! Usage: `llvm FILE.bc`. Exits non-zero if a check fails.

use std::collections::HashSet;
use std::ffi::CString;
use std::ptr;

use llvm_sys::LLVMOpcode;
use llvm_sys::bit_reader::LLVMParseBitcodeInContext2;
use llvm_sys::core::*;
use llvm_sys::prelude::*;

fn main() {
    let path = std::env::args().nth(1).expect("usage: llvm FILE.bc");
    let t = std::time::Instant::now();
    // SAFETY: plain LLVM C API calls on objects this function creates and owns; every pointer comes from LLVM and
    // is checked before use.
    unsafe {
        let ctx = LLVMContextCreate();
        let mut buf: LLVMMemoryBufferRef = ptr::null_mut();
        let mut msg = ptr::null_mut();
        let p = CString::new(path).unwrap();
        assert_eq!(LLVMCreateMemoryBufferWithContentsOfFile(p.as_ptr(), &mut buf, &mut msg), 0, "the file reads");
        let mut m: LLVMModuleRef = ptr::null_mut();
        assert_eq!(LLVMParseBitcodeInContext2(ctx, buf, &mut m), 0, "the bitcode parses");
        let read = t.elapsed();

        let (mut funcs, mut decls, mut blocks, mut insts, mut uses, mut cfg) = (0usize, 0, 0, 0, 0, 0);
        let mut calls: HashSet<(LLVMValueRef, LLVMValueRef)> = HashSet::new();
        let mut f = LLVMGetFirstFunction(m);
        while !f.is_null() {
            if LLVMIsDeclaration(f) != 0 {
                decls += 1;
            } else {
                funcs += 1;
                let mut b = LLVMGetFirstBasicBlock(f);
                while !b.is_null() {
                    blocks += 1;
                    let mut i = LLVMGetFirstInstruction(b);
                    while !i.is_null() {
                        insts += 1;
                        let mut u = LLVMGetFirstUse(i);
                        while !u.is_null() {
                            uses += 1;
                            u = LLVMGetNextUse(u);
                        }
                        if LLVMIsATerminatorInst(i).is_null() == false {
                            cfg += LLVMGetNumSuccessors(i) as usize;
                        }
                        let op = LLVMGetInstructionOpcode(i);
                        if op == LLVMOpcode::LLVMCall || op == LLVMOpcode::LLVMInvoke {
                            let callee = LLVMGetCalledValue(i);
                            if !LLVMIsAFunction(callee).is_null() {
                                calls.insert((f, callee));
                            }
                        }
                        i = LLVMGetNextInstruction(i);
                    }
                    b = LLVMGetNextBasicBlock(b);
                }
            }
            f = LLVMGetNextFunction(f);
        }
        let mut globals = 0usize;
        let mut g = LLVMGetFirstGlobal(m);
        while !g.is_null() {
            globals += 1;
            g = LLVMGetNextGlobal(g);
        }
        println!(
            "LLVM module, read in {read:?}: {funcs} functions defined ({decls} declared only), {globals} globals; {blocks} basic blocks, {insts} instructions; {uses} def-use edges, {cfg} control-flow edges, {} call edges between functions; counted in {:?}",
            calls.len(),
            t.elapsed() - read
        );
        LLVMDisposeModule(m);
        LLVMContextDispose(ctx);
        if funcs == 0 || uses == 0 {
            eprintln!("1 check(s) failed");
            std::process::exit(1);
        }
    }
}
