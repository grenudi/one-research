Material for the question lens-into-lowering-chain (2026-12-08): where an editor and the program that makes Rust's
tree become one Rust program sharing the tree live, measured on grig (x86_64, Arch rust 1.100.1, no rustc-dev) with
rust-analyzer's crates 0.0.370 from crates.io. The rows are `tad q about --subject lens-into-lowering-chain`; the page
is docs/composed/lens-into-lowering-chain.md.

- `lens/` - one Cargo crate (build with `cargo build --release` inside it; ra_ap_ide builds on stable in 1m36s here):
  - `src/lib.rs` - what the probes and tests share: the kernel's I/O count (/proc/self/io), a tree's green elements by
    address (a green element two trees share is one allocation), what an edit made anew, an analysis host of one file.
  - `src/bin/shape.rs` - the lossless tree (ra_ap_syntax) held in memory and edited: keystrokes through
    `Parse::reparse`, a typed edit through `SyntaxEditor`; per edit, the share of the tree made anew and re-lexed, the
    check against a full parse, and the bytes that crossed the kernel while editing.
  - `src/bin/analysis.rs` - one level up: ra_ap_ide's AnalysisHost linked in-process; a type asked before and after a
    keystroke, the bytes the host takes per keystroke, and how much of its tree is the editor's own.
  - `src/bin/others.rs` - the tree-makers not joined: syn 2 (printed back with prettyplease) and tree-sitter-rust 0.24.
  - `tests/tree.rs` (passes) and `tests/analysis.rs` (one passes, `the_analysis_host_holds_the_editors_tree` fails) -
    the tests of decision 2026-12-08-the-lens-joins-at-rust-analyzers-tree.
- `runs.txt` - every command and what it printed, 2026-12-08; FILE is rust-ide-one a3fcb00 `src/broker.rs` (890 lines,
  32506 bytes), one of our own.
