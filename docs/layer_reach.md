<!-- Generated from data/ by tad. Do not edit by hand. -->

# Layer Reach

### Row 1

Layer
: rust-source-text

How
: read and write its own files; std::fs, include_str!

Tools
: std

Stable
: stable

Users
: every build script

Checked on
: 2026-12-07


### Row 2

Layer
: rust-tokens

How
: a proc macro receives and returns a TokenStream; proc-macro2 the same outside rustc

Tools
: proc_macro, proc-macro2

Stable
: stable

Users
: serde and every derive macro; multiversion and dynasm!

Sources
: proc-macro-docs

Checked on
: 2026-12-07


### Row 3

Layer
: rust-ast

How
: a parallel syntax tree parsed and printed beside rustc's own (syn), or rust-analyzer's lossless tree with names and types (ra_ap_syntax, ra_ap_hir)

Tools
: syn, quote; ra_ap_syntax, ra_ap_hir 0.0.370

Stable
: crate

Users
: derive macros; rust-analyzer and its assists (ra_ap_* break weekly: 0.0.x)

Sources
: syn-docs, ra-ap-syntax

Checked on
: 2026-12-07


### Row 4

Layer
: rust-expanded

How
: text only: rustc -Z unpretty=expanded; as data only inside rustc_driver

Tools
: rustc, cargo expand

Stable
: nightly

Users
: cargo-expand

Sources
: rustc-dev-guide-debugging

Checked on
: 2026-12-07


### Row 5

Layer
: rust-hir

How
: text: -Z unpretty=hir (works on this stable rustc with RUSTC_BOOTSTRAP=1); data: rustc_private with rustc_driver Callbacks - which Arch's rustc cannot link, only a metadata stub

Tools
: rustc -Z unpretty; rustc_driver, rustc_interface

Stable
: nightly

Users
: clippy, Prusti, Creusot, Flux

Sources
: rustc-dev-guide-driver, rustc-dev-guide-debugging

Checked on
: 2026-12-07


### Row 6

Layer
: rust-thir

How
: text: -Z unpretty=thir-tree (139 lines for one add here); data: rustc_driver only

Tools
: rustc -Z unpretty; rustc_driver

Stable
: nightly

Users
: Charon, Creusot

Sources
: rustc-dev-guide-driver

Checked on
: 2026-12-07


### Row 7

Layer
: rust-mir-built

How
: text: -Z unpretty=mir or stable-mir; data: rustc_driver, or rustc_public inside the compiler - not on crates.io on 2026-12-07, its publishing a 2026-27 goal

Tools
: rustc -Z unpretty; rustc_public; rustc_driver

Stable
: nightly

Users
: miri, Kani (moving to rustc_public), Charon

Sources
: rustc-public-goal-2026, kani-stable-mir

Checked on
: 2026-12-07


### Row 8

Layer
: rust-mir-optimised

How
: text: -O -Z unpretty=mir; another backend takes it with -Z codegen-backend (cranelift, gcc)

Tools
: rustc; rustc_codegen_cranelift (rustup preview component), rustc_codegen_gcc

Stable
: nightly

Users
: Kani's own backend, rust-gpu

Sources
: cg-clif-repo, cg-gcc-repo

Checked on
: 2026-12-07


### Row 9

Layer
: llvm-ir-unoptimised

How
: rustc --emit=llvm-ir (stable flag; the text is not a contract)

Tools
: rustc

Stable
: stable

Users
: cargo-show-asm

Sources
: rustc-codegen-options

Checked on
: 2026-12-07


### Row 10

Layer
: llvm-passes

How
: only -C llvm-args or -C passes on rustc's LLVM; a program's own IR optimised by its own LLVM through inkwell

Tools
: rustc -C llvm-args; inkwell, llvm-sys

Stable
: crate

Users
: language projects on inkwell

Sources
: inkwell-crate

Checked on
: 2026-12-07


### Row 11

Layer
: llvm-ir-optimised

How
: rustc -O --emit=llvm-ir; or build, optimise and JIT one's own IR through inkwell against a separate system LLVM

Tools
: rustc; inkwell 0.11, llvm-sys

Stable
: crate

Users
: language projects

Sources
: inkwell-crate

Checked on
: 2026-12-07


### Row 12

Layer
: llvm-globalisel

How
: only by LLVM's printing flags (-C llvm-args=-print-after=...); no program reaches rustc's

Tools
: rustc -C llvm-args

Stable
: none

Checked on
: 2026-12-07


### Row 13

Layer
: llvm-selectiondag

How
: only by LLVM's printing flags; no program reaches rustc's

Tools
: rustc -C llvm-args

Stable
: none

Checked on
: 2026-12-07


### Row 14

Layer
: llvm-machineinstr

How
: only by LLVM's printing flags; a program generating its own code holds the same stage in Cranelift (regalloc2)

Tools
: rustc -C llvm-args; cranelift-codegen

Stable
: none

Checked on
: 2026-12-07


### Row 15

Layer
: llvm-mc

How
: --emit=asm; a program emits its own machine code at run time with dynasm-rs, or Cranelift through cranelift-jit

Tools
: rustc --emit=asm; dynasmrt 5.1, cranelift-jit 0.138

Stable
: crate

Users
: wasmtime, emulators, JITs

Sources
: dynasm-repo, cranelift-jit-crate

Checked on
: 2026-12-07


### Row 16

Layer
: elf-object

How
: --emit=obj; read and write objects and DWARF

Tools
: object 0.41, goblin, gimli

Stable
: crate

Users
: std's backtrace (gimli), cg_clif (object), linkers

Sources
: object-crate

Checked on
: 2026-12-07


### Row 17

Layer
: link

How
: build.rs says cargo::rustc-link-arg or gives a linker script; -C link-arg; --print link-args

Tools
: cargo, rustc

Stable
: stable

Users
: embedded crates (cortex-m-rt's memory.x)

Sources
: cargo-build-scripts

Checked on
: 2026-12-07


### Row 18

Layer
: elf-executable

How
: read its own executable with object; shape it by a workload's profile (-Cprofile-generate, -Cprofile-use); BOLT outside rustc, experimental

Tools
: object; rustc PGO; cargo-pgo

Stable
: stable

Users
: rustc's own release builds

Sources
: rustc-pgo, cargo-pgo-repo

Checked on
: 2026-12-07


### Row 19

Layer
: kernel-exec

How
: read what the kernel handed over at execve: getauxval(AT_HWCAP, AT_HWCAP2, AT_EXECFN)

Tools
: rustix param::linux_hwcap, libc

Stable
: crate

Users
: std_detect on ARM, cpufeatures

Sources
: rustix-param

Checked on
: 2026-12-07


### Row 20

Layer
: dynamic-loader

How
: load a library at run time (dlopen, dlsym); install one per x86-64 level under glibc-hwcaps for ld.so to pick; no Rust ifunc attribute

Tools
: libloading 0.9; glibc-hwcaps

Stable
: crate

Users
: evcxr, hot-lib-reloader, Dioxus subsecond

Sources
: libloading-crate, ld-so-man

Checked on
: 2026-12-07


### Row 21

Layer
: cpu

How
: ask it (is_x86_feature_detected!, cpuid), use it (std::arch intrinsics, safe #[target_feature] since 1.86, asm! since 1.59), and pick per function at run time (multiversion) or per binary (cargo-multivers)

Tools
: std::arch; multiversion; cargo-multivers

Stable
: stable

Users
: memchr, RustCrypto, pulp

Sources
: std-arch, rust-1-86, multiversion-docs, cargo-multivers-repo

Checked on
: 2026-12-07


### Row 22

Layer
: cranelift-clif

How
: a program builds its own CLIF and compiles it into memory, the ISA set for the host by cranelift-native; rustc's own CLIF only through -Z codegen-backend

Tools
: cranelift-frontend, cranelift-jit, cranelift-native; wasmtime

Stable
: crate

Users
: wasmtime, cg_clif's JIT mode

Sources
: cranelift-jit-crate, cranelift-native-docs

Checked on
: 2026-12-07


### Row 23

Layer
: gcc-libgccjit

How
: only through -Z codegen-backend=gcc with a patched libgccjit built from git

Tools
: rustc_codegen_gcc

Stable
: nightly

Sources
: cg-gcc-repo

Checked on
: 2026-12-07
