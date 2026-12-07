<!-- Generated from data/ by tad. Do not edit by hand. -->

# Languages

<a id="rust"></a>
### Rust (rustc)

Front irs
: tokens, AST, expanded AST, HIR, THIR, MIR (built, optimised, monomorphic)

Joins at
: llvm-ir

Backends
: LLVM (default); Cranelift (nightly component); GCC through libgccjit (experimental)

Why
: optimisation depth and targets for free; Rust's own checks (borrows, traits) are done in its own layers first

Gains
: LLVM's vectoriser and every LLVM target: sum_of_squares became a <4 x i32> loop identical in shape to clang's

Loses
: compile time spent in LLVM; what LLVM cannot say (ownership beyond noalias) is gone below MIR

State
: rustc 1.100.1 with LLVM 23.1.5, run 2026-12-07

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview

Checked on
: 2026-12-07


<a id="clang-c"></a>
### C and C++ (Clang)

Front irs
: tokens, Clang AST (typed), optionally CIR (an MLIR dialect)

Joins at
: llvm-ir

Backends
: LLVM

Why
: C was LLVM's first language; Clang and LLVM grew together

Gains
: the same passes and targets; the C sum_of_squares gave the same vector IR as Rust's on 2026-12-07

Loses
: the jump from AST to LLVM IR is large, so C++ meaning (lifetimes, classes) is gone before any optimisation - why CIR is being built

State
: CIR incubator frozen February 2026, work upstream, not default (seen 2026-12-07)

Sources
: composition-run-2026-12-07,clangir-transition,clang-cir-docs

Checked on
: 2026-12-07


<a id="swift"></a>
### Swift

Front irs
: AST, raw SIL, canonical SIL (ARC, ownership, definite initialisation)

Joins at
: llvm-ir

Backends
: LLVM

Why
: ARC, ownership and generic specialisation need a high-level SSA of their own before LLVM

Gains
: language-level optimisation and diagnostics before LLVM

Loses
: two optimisers; slow compiles (from the known record)

State
: stable (from the known record)

Sources
: swift-sil

Checked on
: 2026-12-07


<a id="zig"></a>
### Zig

Front irs
: AST, ZIR (untyped), AIR (typed, per function)

Joins at
: llvm-ir

Backends
: LLVM for release builds; its own x86_64 and aarch64 backends and linker; a C backend

Why
: leaving LLVM for compile speed and freedom from LLVM's release cycle; LLVM kept where optimisation matters

Gains
: hello world 918 ms to 275 ms; the compiler builds in 20 s instead of 75 s; incremental builds

Loses
: optimisation quality in its own backend

State
: own x86_64 backend the debug default since 2025-06-08, not on Windows; aarch64 at 79% of tests (seen 2026-12-07)

Sources
: zig-devlog-2025

Checked on
: 2026-12-07


<a id="julia"></a>
### Julia

Front irs
: AST, lowered IR, typed SSA IR after inference

Joins at
: llvm-ir

Backends
: LLVM, as a JIT (ORC)

Why
: methods are compiled per concrete type signature at run time

Gains
: speed near C for type-stable code

Loses
: first-call latency; its GC fits LLVM poorly

State
: stable (from the known record)

Checked on
: 2026-12-07


<a id="kotlin-native"></a>
### Kotlin/Native

Front irs
: K2 FIR, backend IR, lowerings

Joins at
: llvm-ir

Backends
: LLVM bitcode for Native; the same IR also feeds JVM, JS and Wasm backends

Why
: one front end for every target

Gains
: one compiler for all platforms

Loses
: its own GC and runtime on top of LLVM

State
: stable (seen 2026-12-07)

Sources
: kotlin-compiler-structure

Checked on
: 2026-12-07


<a id="flang"></a>
### Fortran (Flang)

Front irs
: parse tree, HLFIR, FIR (MLIR dialects), LLVM dialect

Joins at
: mlir

Backends
: MLIR, then LLVM

Why
: Fortran's arrays need an IR that knows arrays; lowering at once loses them

Gains
: array optimisations, OpenMP and OpenACC as dialects

Loses
: many layers; build complexity

State
: LLVM's default Fortran; the HLFIR transition done (seen 2026-12-07)

Sources
: flang-overview,flang-hlfir

Checked on
: 2026-12-07


<a id="mlir"></a>
### MLIR (the infrastructure)

Front irs
: many dialects - affine, linalg, scf, gpu, llvm - lowered step by step

Joins at
: mlir

Backends
: LLVM IR, SPIR-V and others

Why
: one IR is not enough: each level needs its own operations, kept until they can be dropped safely

Gains
: high meaning kept until lowering is safe; used by Flang, ClangIR, Mojo, Triton, IREE

Loses
: dialects multiply; no stable format

State
: active (from the known record)

Sources
: mlir-paper

Checked on
: 2026-12-07


<a id="gcc"></a>
### GCC's languages (C, C++, Fortran, Ada, Go, D, Modula-2, Rust, COBOL)

Front irs
: each front end's own trees, then GENERIC

Joins at
: gcc

Backends
: GCC's middle end (GIMPLE) and back end (RTL)

Why
: one middle end for many languages, the oldest shared backend

Gains
: many targets; gcobol joined in GCC 15

Loses
: GENERIC is shaped by C (from the known record)

State
: GCC 16.1 released 2026-04-30

Sources
: gcc-internals,gcc15-changes,gcc16

Checked on
: 2026-12-07


<a id="gccrs"></a>
### Rust in GCC (gccrs)

Front irs
: AST, HIR, TyTy (types), then GENERIC

Joins at
: gcc

Backends
: GCC

Why
: a second, independent Rust compiler; GCC-only platforms

Gains
: a Rust without LLVM

Loses
: cannot compile core yet; aims at Rust 1.49 parity

State
: in GCC; August 2026 report still working toward core

Sources
: gccrs-aug-2026

Checked on
: 2026-12-07


<a id="go"></a>
### Go (gc)

Front irs
: syntax tree, types2, IR (Unified IR), generic SSA, architecture SSA (26 phases seen in GOSSAFUNC)

Joins at
: none

Backends
: its own assembler and linker; gccgo through GCC

Why
: compile speed, cross-compilation, control of goroutine stacks and of the GC's stack maps

Gains
: fast builds, static binaries

Loses
: optimisation depth: the same loop was one scalar imull per element on 2026-12-07, no vectorising

State
: go 1.27.4, run 2026-12-07

Sources
: composition-run-2026-12-07,go-compiler-readme

Checked on
: 2026-12-07


<a id="ghc"></a>
### Haskell (GHC)

Front irs
: Core (System FC), STG, Cmm

Joins at
: none

Backends
: its native code generator; LLVM IR with -fllvm; JS and Wasm backends

Why
: lazy evaluation, tail calls, its own stack and GC do not map onto LLVM's model

Gains
: optimisation at the Core level, where purity and laziness are still visible

Loses
: -fllvm compiles slower and seldom gains

State
: native code generator the default (from the known record)

Sources
: ghc-pipeline

Checked on
: 2026-12-07


<a id="ocaml"></a>
### OCaml

Front irs
: Parsetree, Typedtree, Lambda, Flambda, Clambda, Cmm, Mach

Joins at
: none

Backends
: its own native backend; bytecode

Why
: a uniform value layout for its GC; a fast compiler

Gains
: fast builds, predictable code

Loses
: fewer vectorising optimisations

State
: OCaml 5 (from the known record)

Sources
: ocaml-flambda

Checked on
: 2026-12-07


<a id="jvm"></a>
### Java, Kotlin, Scala, Clojure (JVM)

Front irs
: each compiler's own trees, then JVM bytecode

Joins at
: bytecode

Backends
: HotSpot C1 and C2, Graal, OpenJ9

Why
: portable code; a JIT can speculate on the run's own profile

Gains
: many languages on one VM, sharing its GC and JIT

Loses
: warm-up; a GC always; the class model shapes every language

State
: stable (from the known record)

Sources
: graal-compiler

Checked on
: 2026-12-07


<a id="clr"></a>
### C#, F#, VB (CLR)

Front irs
: Roslyn trees (C#, VB) or F#'s own, then CIL

Joins at
: bytecode

Backends
: RyuJIT, NativeAOT, Mono

Why
: as the JVM

Gains
: as the JVM

Loses
: as the JVM

State
: stable (from the known record)

Sources
: ryujit-overview

Checked on
: 2026-12-07


<a id="wasm"></a>
### WebAssembly

Front irs
: any toolchain's IR, then Wasm (Binaryen optimises it)

Joins at
: wasm

Backends
: V8, SpiderMonkey, Wasmtime (Cranelift), Wasmer (LLVM, Cranelift, singlepass)

Why
: a portable, sandboxed format every host can run

Gains
: one format for every host

Loses
: structured control flow only; GC arrived late

State
: WASI 0.3 ratified June 2026

Sources
: wasi-0-3

Checked on
: 2026-12-07


<a id="rust-cranelift"></a>
### Rust through Cranelift

Front irs
: rustc's own, to MIR

Joins at
: none

Backends
: Cranelift

Why
: debug builds faster than LLVM can make them

Gains
: faster code generation

Loses
: deeper optimisation; debug info (missing in 2025H2)

State
: nightly component, not stable; 2026 goal aims at 2x faster incremental codegen

Sources
: cg-clif-goal-2025h2,cg-clif-goal-2026

Checked on
: 2026-12-07


<a id="rust-gcc"></a>
### Rust through GCC (rustc_codegen_gcc)

Front irs
: rustc's own, to MIR

Joins at
: gcc

Backends
: GCC through libgccjit

Why
: reach the targets LLVM lacks

Gains
: old and embedded architectures

Loses
: little use yet; a patched libgccjit

State
: experimental (July 2026)

Sources
: lwn-rust-gcc-2026

Checked on
: 2026-12-07
