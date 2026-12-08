//! The LLVM IR stage, written by a Rust program on stable but outside rustc (llvm-sys over the system's LLVM 23):
//! `rellvm IN.ll OUT.ll CPU FEATURES PIPELINE` reads IR rustc emitted, sets "target-cpu" and "target-features" on
//! every defined function - where a per-machine adapter would choose - runs the pass pipeline, and writes the IR.
//! It says how many functions and instructions it read and wrote. Inside rustc the same edit would be an LLVM pass
//! plugin (-Z llvm-plugins), which no Rust crate builds for LLVM 23 today.
#![allow(deprecated)] // LLVMParseIRInContext: its successor takes the buffer by reference; the old one is kept for llvm-sys 231 and older alike
use llvm_sys::{core::*, ir_reader::LLVMParseIRInContext, transforms::pass_builder::*, *};
use std::ffi::{CStr, CString};

unsafe fn count(m: prelude::LLVMModuleRef) -> (usize, usize) {
    let (mut fns, mut insts) = (0, 0);
    unsafe {
        let mut f = LLVMGetFirstFunction(m);
        while !f.is_null() {
            if LLVMCountBasicBlocks(f) > 0 {
                fns += 1;
                let mut b = LLVMGetFirstBasicBlock(f);
                while !b.is_null() {
                    let mut i = LLVMGetFirstInstruction(b);
                    while !i.is_null() {
                        insts += 1;
                        i = LLVMGetNextInstruction(i);
                    }
                    b = LLVMGetNextBasicBlock(b);
                }
            }
            f = LLVMGetNextFunction(f);
        }
    }
    (fns, insts)
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let [input, output, cpu, features, pipeline] = a.as_slice() else {
        eprintln!("usage: rellvm IN.ll OUT.ll CPU FEATURES PIPELINE");
        std::process::exit(2)
    };
    let c = |s: &str| CString::new(s).expect("no NUL");
    unsafe {
        llvm_sys::target::LLVM_InitializeAllTargetInfos();
        llvm_sys::target::LLVM_InitializeAllTargets();
        llvm_sys::target::LLVM_InitializeAllTargetMCs();
        let ctx = LLVMContextCreate();
        let mut buf = std::ptr::null_mut();
        let mut msg = std::ptr::null_mut();
        assert_eq!(llvm_sys::core::LLVMCreateMemoryBufferWithContentsOfFile(c(input).as_ptr(), &mut buf, &mut msg), 0, "IN is readable");
        let mut m = std::ptr::null_mut();
        assert_eq!(LLVMParseIRInContext(ctx, buf, &mut m, &mut msg), 0, "IN is IR LLVM 23 reads");
        let before = count(m);
        let mut f = LLVMGetFirstFunction(m);
        while !f.is_null() {
            if LLVMCountBasicBlocks(f) > 0 {
                for (k, v) in [("target-cpu", cpu.as_str()), ("target-features", features.as_str())] {
                    LLVMRemoveStringAttributeAtIndex(f, LLVMAttributeFunctionIndex, k.as_ptr().cast(), k.len() as u32);
                    let at = LLVMCreateStringAttribute(ctx, k.as_ptr().cast(), k.len() as u32, v.as_ptr().cast(), v.len() as u32);
                    LLVMAddAttributeAtIndex(f, LLVMAttributeFunctionIndex, at);
                }
            }
            f = LLVMGetNextFunction(f);
        }
        let triple = LLVMGetTarget(m);
        let mut target = std::ptr::null_mut();
        assert_eq!(llvm_sys::target_machine::LLVMGetTargetFromTriple(triple, &mut target, &mut msg), 0, "the triple's target is built in");
        let tm = llvm_sys::target_machine::LLVMCreateTargetMachine(
            target, triple, c(cpu).as_ptr(), c(features).as_ptr(),
            llvm_sys::target_machine::LLVMCodeGenOptLevel::LLVMCodeGenLevelAggressive,
            llvm_sys::target_machine::LLVMRelocMode::LLVMRelocPIC,
            llvm_sys::target_machine::LLVMCodeModel::LLVMCodeModelDefault,
        );
        let opts = LLVMCreatePassBuilderOptions();
        let err = LLVMRunPasses(m, c(pipeline).as_ptr(), tm, opts);
        assert!(err.is_null(), "the pipeline runs: {:?}", CStr::from_ptr(llvm_sys::error::LLVMGetErrorMessage(err)));
        let after = count(m);
        assert_eq!(llvm_sys::core::LLVMPrintModuleToFile(m, c(output).as_ptr(), &mut msg), 0, "OUT is writable");
        eprintln!("rellvm: read {} functions, {} instructions; set target-cpu={cpu} on each; after {pipeline}: {} functions, {} instructions", before.0, before.1, after.0, after.1);
    }
}
