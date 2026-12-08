Material for the question altering-lowering-chain (2026-12-08): how a Rust program can alter each stage of the
lowering chain, measured on grig (x86_64 znver2, Arch rust 1.100.1 with LLVM 23.1.5, no rustup, no rustc-dev).
The rows are `tad q stage-hooks`; the page is docs/composed/altering-lowering-chain.md.

- `stage-hooks.jsonl` - the 18 hooks, one per line, recorded with `ikb stage-hooks-surveyed`.
- `stages/` - one small alteration per stage a Rust program reaches here, each counted (a Cargo workspace; build with
  `cargo build --release` inside it):
  - `retoken` + `sum` - tokens: `#[retoken::cube]` rewrites `x * x` to `x * x * x`; `sum` exits 100, not 30.
  - `retree` - the lossless tree: `retree FILE OLD NEW` renames through rust-analyzer's tree; comments and every
    other byte kept, checked.
  - `rellvm` - LLVM IR outside rustc: `rellvm IN.ll OUT.ll CPU FEATURES PIPELINE` sets the CPU on every function and
    runs a pipeline through llvm-sys 231 (LLVM 23).
  - `relink` - the linker: given to rustc as `-C linker`, it adds two arguments and runs cc.
  - `rebin` - the binary: `rebin IN OUT` adds a section through the object crate's ELF builder.
  - `mirread` - MIR through rustc_public: built with `RUSTC_BOOTSTRAP=1 cargo build --release` against Arch's
    rustc-dev 1.100.1, installed later the same day (it did not build before: no rustc-dev). It prints each function's
    blocks, statements and locals, each call's callee as a definition in its crate, each local's type, the span.
- The commands and their counts, in order (sum.rs is a-program-composition's `layers/00-sum.rs`; `sumlib.rs` is its
  function as `extern "C"` in a `#![no_std]` lib, `main.c` calls it with 1, 2, 3, 4):
  - `target/release/sum` - exit 100.
  - `retree sum.rs sum_of_squares sum_of_cubes` - "2 places renamed, 3 comments kept, 329 -> 325 bytes"; built, exit 30.
  - `RUSTC_BOOTSTRAP=1 rustc -O --emit=mir` - 306 lines; with `-Zmir-enable-passes=-Inline` 104; `-Zmir-opt-level=0` 140.
  - `rustc -O --emit=llvm-ir` - 254 lines; `-Cpasses=strip` 240; `-Cno-prepopulate-passes` 900.
  - `rustc -O --emit=asm` - 0 ymm uses; `-Ctarget-cpu=native` (znver2) 16.
  - `rellvm sumlib0.ll OUT x86-64 "" 'default<O3>'` - 122 -> 39 instructions, 0 ymm after llc; with `znver2 +avx2`
    122 -> 73 instructions, 16 ymm; `clang -O2 main.c OUT` exits 30.
  - `rustc -O -Clinker=relink` - exit 30, 0 build-id notes (1 without), symbol `one_relinked` = 1.
  - `rebin plain rebinned` - "read 34 sections and 1081 symbols, wrote 35 sections"; exit 30; `readelf -p .one` shows the note.
  - `RUSTC_BOOTSTRAP=1 rustc -Zunpretty=hir` 15 lines, `thir-tree` 918 lines; `clippy-driver -W clippy::pedantic` 2 warnings.
  - `mirread inputs/sum.rs` (after rustc-dev was installed) - `sum_of_squares` 4 blocks, 0 statements, 4 locals; its
    closure 2 blocks; `main` 10 blocks, 15 statements, 21 locals - the same block counts `-Zunpretty=mir` prints
    (cleanup blocks counted). What the text gives only as text, rustc_public gives as values: `main` calls
    `sum::sum_of_squares` in crate sum (a CrateItem, not a printed path), the closure calls `std::ops::Mul::mul`
    in crate core (the trait's method, as rustc's type check names it), each local's type (`u32 | &[u32] | ...`).
  - not reachable before rustc-dev: `mirread` (4 errors: rustc_driver a metadata stub, rustc_interface, rustc_middle,
    rustc_data_structures missing); `-Zcodegen-backend=cranelift` (no codegen-backends folder); `-Zllvm-plugins`
    (no plugin crate for LLVM 23); llvm-bolt (not installed).
