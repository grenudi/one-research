# Altering the lowering chain with Rust itself

**The question.** A compiler turns a program into running bytes in steps - text, tokens, syntax trees, several inner forms, LLVM's form, machine instructions, a linked file. The author asked: at which of these steps can a program written in Rust step in and change what the compiler holds, and with what - official, stable tools, or experimental ones that break with every compiler release? And where would code tuned to one particular machine be chosen?

**The answer.** At both ends, yes, with stable tools - and we did it, once per step, on the author's desktop: a macro rewrote a function (the program's answer went from 30 to 100), a rename kept every comment, a Rust program re-targeted LLVM's code for this CPU, another stood in as the linker, another added a section to the finished file. The middle - where Rust checks types and borrows and plans the code - opens only to experimental hooks that this machine's Rust cannot even link; we leave it closed. Code tuned per machine needs none of it: it is chosen when instructions are picked, by flags or by a check at run time.

**What comes next.** Read the middle's main form (MIR) as data once Rust's stable reader for it can link here - its one failing test waits on that. Oxur, an existing Lisp-to-Rust converter, was tested first as a notation over Rust and gave none of 204 files back; the notation will be written over rust-analyzer's lossless tree instead, and Oxur's maintainer can be told what failed, if the author agrees.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q altering-lowering-chain`, 2026-12-08) - 18 hooks into 11 stages, 15 of them tried on the author's desktop, 26 sources each read on the day it names. It builds on [a program's composition](a-program-composition.md) (every layer printed for one function) and [hardware-aware Rust](hardware-aware-rust.md) (capabilities as needs, adapters chosen per machine); the rows are `tad q stage-hooks`.*

## 1. The chain, and where a Rust program enters

Down the middle, the stages from text to the binary. Beside each, the hooks a Rust program has into it: a solid arrow is stable (or a crate on stable), a dashed one needs nightly. A green stage can be altered on stable, a yellow one only chosen among what is there, a red one is closed to a stable program.

```mermaid
flowchart TB
    s_tokens["tokens"]
    s_lossless_tree["the lossless tree, beside rustc"]
    s_ast_expansion["AST and macro expansion"]
    s_hir["HIR"]
    s_thir["THIR"]
    s_mir["MIR"]
    s_codegen_backend["the codegen backend"]
    s_llvm_ir["LLVM IR and its passes"]
    s_machine_code["machine code"]
    s_linker["the linker"]
    s_binary["the binary"]
    s_tokens ==> s_lossless_tree ==> s_ast_expansion ==> s_hir ==> s_thir ==> s_mir ==> s_codegen_backend ==> s_llvm_ir ==> s_machine_code ==> s_linker ==> s_binary
    h_proc_macro_attribute(["proc-macro-attribute - stable, yes"]) --> s_tokens
    h_ra_ap_syntax_edit(["ra-ap-syntax-edit - crate, yes"]) --> s_lossless_tree
    h_driver_after_parsing(["driver-after-parsing - nightly, yes"]) -.-> s_ast_expansion
    h_early_lint_pass(["early-lint-pass - nightly, suggests"]) -.-> s_ast_expansion
    h_late_lint_pass(["late-lint-pass - nightly, suggests"]) -.-> s_hir
    h_thir_body(["thir-body - nightly, no"]) -.-> s_thir
    h_override_queries_mir(["override-queries-mir - nightly, yes"]) -.-> s_mir
    h_rustc_public_mir(["rustc-public-mir - nightly, own-copy"]) -.-> s_mir
    h_mir_pass_flags(["mir-pass-flags - nightly, chooses"]) -.-> s_mir
    h_codegen_backend_dylib(["codegen-backend-dylib - nightly, yes"]) -.-> s_codegen_backend
    h_llvm_pass_flags(["llvm-pass-flags - stable, chooses"]) --> s_llvm_ir
    h_llvm_plugins(["llvm-plugins - nightly, yes"]) -.-> s_llvm_ir
    h_llvm_sys_rewrite(["llvm-sys-rewrite - crate, yes"]) --> s_llvm_ir
    h_target_cpu_features(["target-cpu-features - stable, chooses"]) --> s_machine_code
    h_inline_asm(["inline-asm - stable, yes"]) --> s_machine_code
    h_any_linker(["any-linker - stable, yes"]) --> s_linker
    h_object_rewrite(["object-rewrite - crate, yes"]) --> s_binary
    h_bolt_pgo(["bolt-pgo - crate, yes"]) --> s_binary
    classDef open fill:#cdeccd,stroke:#2e7d32
    classDef chosen fill:#fff1bf,stroke:#b58900
    classDef closed fill:#f6d0d0,stroke:#b71c1c
    class s_tokens open
    class s_lossless_tree open
    class s_ast_expansion closed
    class s_hir closed
    class s_thir closed
    class s_mir closed
    class s_codegen_backend closed
    class s_llvm_ir open
    class s_machine_code open
    class s_linker open
    class s_binary open
```

*What to see: the green runs only at the two ends. From the expanded AST to the codegen backend every arrow is dashed: nightly, rustc_private, and on this machine not even linkable. Per-machine tuning enters at machine code, where a flag or a run-time check chooses the instructions.*

## 2. The stages by hook

Reads: yes (as data), text (printed only), no. Writes: yes, own-copy (the tool's copy, not rustc's), chooses (among what is there), suggests (text for a person), no. In rustc: whether the hook runs inside the compiler or around it. Counted: what our own small program did on the day named, or why it could not run.

| Stage | Hook | Channel | Reads | Writes | In rustc | Who uses it | Counted here |
|---|---|---|:-:|:-:|:-:|---|---|
| tokens | an attribute or function-like proc macro: TokenStream in, TokenStream out (syn, quote) | stable | yes | yes | yes | every derive; serde, multiversion, html!, sqlx::query! | stages/retoken: #[retoken::cube] rewrote x * x to x * x * x in sum_of_squares; the program exited 100 instead of 30 (2026-12-08) |
| the lossless tree, beside rustc | rust-analyzer's lossless tree (ra_ap_syntax): parse, find, edit the text; rustc reads the result | crate | yes | yes | no | rust-analyzer's assists; a skin of ours | stages/retree: renamed sum_of_squares in 2 places through the tree; 3 of 3 comments kept, every other byte the same (329 -> 325 bytes); the result built and exited 30 (2026-12-08) |
| AST and macro expansion | rustc_driver Callbacks: after_crate_root_parsing and after_expansion, with the AST mutable in the first | nightly | yes | yes | yes | clippy (reads); cargo-expand prints the text | rustc_driver links with rustc-dev installed: held, a driver cargo runs as the crate's rustc, builds in 1.3 s (it hooks after_analysis, below); before rustc-dev, rustc_driver linked only as a metadata stub (2026-12-08) |
| AST and macro expansion | an EarlyLintPass (clippy, dylint): visits the AST before name resolution | nightly | yes | suggests | yes | clippy, dylint libraries | not measured yet |
| HIR | a LateLintPass, or after_analysis in a driver: HIR with types | nightly | yes | suggests | yes | clippy, dylint, Flux | read through after_analysis in held: every path, method call and field of rust-ide-one's library resolved with its types - 4860 edges between definitions, 2056 DefIds, 482 MIR bodies (research rustc-graphs-measured) (2026-12-08) |
| THIR | tcx.thir_body in a driver | nightly | yes | no | yes | Charon, Creusot | read as text only: -Z unpretty=thir-tree printed 918 lines for sum.rs (2026-12-08) |
| MIR | Config::override_queries: replace rustc's own query (mir_built, mir_borrowck) with one's own | nightly | yes | yes | yes | Creusot replaces mir_built; Flux and Charon replace mir_borrowck | not measured yet |
| MIR | rustc_public (stable MIR): a versioned view of MIR and types; MutMirVisitor edits the tool's own copy | nightly | yes | own-copy | yes | Kani's transform passes | stages/mirread builds and reads sum.rs's MIR: 4, 2 and 10 basic blocks (as -Zunpretty=mir), each call's callee as a definition in its crate, each local's type (research mir-read-counted); before rustc-dev it did not build (4 errors) (2026-12-08) |
| MIR | -Z mir-opt-level, -Z mir-enable-passes=+/-PASS: choose among rustc's own MIR passes | nightly | text | chooses | yes | rustc's own tests | with RUSTC_BOOTSTRAP=1: optimised MIR of sum.rs 306 lines, 104 with -Inline, 140 at mir-opt-level=0 (2026-12-08) |
| the codegen backend | -Z codegen-backend=PATH.so: any dylib implementing CodegenBackend takes optimised MIR and makes the whole output | nightly | yes | yes | yes | rustc_codegen_cranelift, rustc_codegen_gcc, Kani, rust-gpu | not reachable here: -Z codegen-backend=cranelift finds no codegen-backends folder in /usr; building one needs rustc-dev (2026-12-08) |
| LLVM IR and its passes | -C passes=LIST (adds passes), -C llvm-args, -C no-prepopulate-passes | stable | text | chooses | yes | PGO and BOLT setups | -C passes=strip took sum.rs's optimised IR from 254 to 240 lines (names stripped); -C no-prepopulate-passes gave 900 (2026-12-08) |
| LLVM IR and its passes | -Z llvm-plugins=PATH.so: a pass plugin loaded into rustc's LLVM | nightly | yes | yes | yes | not found | not reachable from Rust here: llvm-plugin-rs stops before LLVM 23 (crate features to 18), rustc's LLVM is 23.1.5; the flag itself loads a .so (it tried /nonexistent.so) (2026-12-08) |
| LLVM IR and its passes | --emit=llvm-ir or llvm-bc, then a Rust program over llvm-sys (or inkwell) reads, edits and re-optimises it with the same LLVM, outside rustc | crate | yes | yes | no | language projects on inkwell | stages/rellvm: rustc's unoptimised IR of sumlib.rs (5 functions, 122 instructions), target-cpu=znver2 +avx2 set on each, default<O3> run: 73 instructions and 16 ymm uses, against 39 and 0 for x86-64; linked with clang, it exited 30 (2026-12-08) |
| machine code | -C target-cpu, -C target-feature, #[target_feature(enable)], is_x86_feature_detected!, multiversion: choose the instructions per machine, at build or at run time | stable | no | chooses | yes | memchr, pulp, multiversion users | sum.rs's assembly: 0 ymm uses at the default x86-64, 16 with -C target-cpu=native (znver2) (2026-12-08) |
| machine code | asm!, global_asm!, #[unsafe(naked)] with naked_asm!: write the instructions themselves | stable | no | yes | yes | RustCrypto, kernels, bootloaders | not measured yet |
| the linker | -C linker=ANY and -C link-arg: rustc runs any program with the link line | stable | yes | yes | no | cortex-m-rt; wild; mold | stages/relink as -C linker: added --build-id=none and a symbol one_relinked=1; the executable had 0 build-id notes (1 without), the symbol, and exited 30 (2026-12-08) |
| the binary | the object crate's ELF builder (or goblin, gimli): read a built executable and write it back changed | crate | yes | yes | no | cg_clif, linkers, BOLT-like tools | stages/rebin: read 34 sections and 1081 symbols, added a section .one, wrote 35; the executable still exited 30 (2026-12-08) |
| the binary | BOLT through cargo-pgo: rewrite the binary's layout from a profile | crate | yes | yes | no | rustc's own release builds | not reachable here: llvm-bolt is not installed (2026-12-08) |

*Observed on:* grig, x86_64 znver2, Arch rust 1.100.1 with LLVM 23.1.5; the programs are in [stages/](../../research/altering-lowering-chain/2026-12-08/stages/).

## 3. What was found

1. **Oxur's oxur-ast 0.2.0 round-trips none of our 204 Rust files: 0 byte for byte, 0 with the same tokens, 0 of 1083 comments; 11 came back, all with meaning changed**
2. **MIR read through rustc_public once Arch's rustc-dev was in: sum.rs's blocks as the text has them (4, 2, 10), and as values what the text only prints - callees as definitions, locals' types**
3. **A Rust program alters the chain on stable at its two ends - tokens, lossless tree, LLVM IR outside rustc, machine code, linker, binary; the middle, AST to backend, is nightly and rustc-dev**

<details><summary>Oxur's oxur-ast 0.2.0 round-trips none of our 204 Rust files: 0 byte for byte, 0 with the same tokens, 0 of 1083 comments; 11 came back, all with meaning changed</summary>

*Asked:* Does Oxur's two-way converter (oxur-ast) pass skin-round-trip-measured's law on our own crates - the share of files back byte for byte, comments included, and what it cannot spell?

Run 2026-12-08 on grig (Arch rust 1.100.1) with a small Cargo project (research/hardware-aware-rust/2026-12-08/oxur-round-trip) that drives Oxur's own chain - syn, from_syn, Generator, print_sexp, Parser, AstBuilder, generate_rust - over every .rs file of eight of our repositories: 204 files, all parsed by syn.

Counted: 129 had every top-level item spellable; Rust came back for 11; 0 came back byte for byte; 0 came back with the same token trees; 0 of 1083 plain comments came back; 3.0 MB of Rust became 176 MB of s-expressions (58 times larger).

Where it stopped: reading its own s-expressions back fails on a let statement (116 files: "Expected Semi, Expr, MacCall, or Empty, found Let"; 7 more as an expression), on & and &mut (26), on macro_rules (29), on bool, char and float literals (13). Unspellable items: a block that ends in statements, not an expression (135 items), const or macro in an impl or trait (7).

What came back lost meaning: rhizoid-core's ports.rs returned with every parameter as `param: i32`, every &self and return type dropped, every doc comment gone - it parses, but it is another program.

The skin_round_trip.rs tests with Oxur as the skin: what cannot be spelled is said (passes); the program comes back with the same meaning (fails, stops at `let`); byte for byte with comments (fails: 0 of 3 comments).

Why, read from its source: Oxur's s-expressions mirror rustc's AST node by node (Span, NodeId and all), not a notation for people; it starts from syn, which holds no plain comments or layout, and prints through prettyplease; its own verify compares item counts only. Upstream: 9 stars, last push 2026-07-26.

So Oxur is not a skin under the law, and adding comments and layout would mean replacing its base (syn) with a lossless tree. Its gaps size ours: a skin must start from rust-analyzer's lossless tree (retree in altering-lowering-chain's material kept 3 of 3 comments and every other byte), spell let, references, macros and every literal, and be read by people.

*Material:* [research/hardware-aware-rust/2026-12-08/](../../research/hardware-aware-rust/2026-12-08/)

Ask: `tad q row --id oxur-round-trip-counted`

</details>

<details><summary>MIR read through rustc_public once Arch's rustc-dev was in: sum.rs's blocks as the text has them (4, 2, 10), and as values what the text only prints - callees as definitions, locals' types</summary>

*Asked:* Can a Rust program read MIR through rustc_public (stable MIR) here, and what does it give that -Z unpretty=mir does not? (backlog mir-read-measured)

Measured 2026-12-08 on the author's desktop, after he installed Arch's rustc-dev 1:1.100.1-1 (matching rust 1:1.100.1-1): stages/mirread, the reader that did not link before, builds with RUSTC_BOOTSTRAP=1 cargo build --release (the one unstable door: rustc_private) and the test mir_is_read_through_rustc_public passes, with the other four stages of the_chain_altered.rs (5 of 5).



Counts on inputs/sum.rs: sum::sum_of_squares 4 basic blocks, 0 statements, 4 locals; its closure 2 blocks, 0 statements, 3 locals; sum::main 10 blocks, 15 statements, 21 locals. -Z unpretty=mir prints the same block counts (main's 10 include its two cleanup blocks, written "bbN (cleanup)").



What rustc_public gives that the text does not, as values a program can follow: each call's callee as a definition with its crate - main calls sum::sum_of_squares in crate sum, std::hint::black_box in core, std::process::exit in std; the closure calls std::ops::Mul::mul in core (the trait's method, as rustc's type check names it - the impl that runs is chosen later); each local's type as a type, not a printed string; each item's span as lines and columns. The text has the same facts only as text to parse back (<&u32 as Mul>::mul(copy _2, copy _2)).



rustc_public reads only: MIR comes out, none goes back in. And the item names come crate-qualified (sum::sum_of_squares), which the test written before it could run did not expect; it now checks the counts and the callees.



Limit: rustc-dev is matched to the installed rust, but Arch's rustc-dev depends on rust with no version (pacman -Qi rustc-dev: Depends On glibc libgcc rust). Both come from the one package base, so a full pacman -Syu moves them together; a rust upgraded alone leaves rustc-dev behind and mirread no longer builds. Owner: Arch's rust packaging (the unversioned dependency); on this machine, whoever upgrades rust upgrades rustc-dev with it - the author.

*Material:* [research/altering-lowering-chain/2026-12-08/](../../research/altering-lowering-chain/2026-12-08/)

Ask: `tad q row --id mir-read-counted`

</details>

<details><summary>A Rust program alters the chain on stable at its two ends - tokens, lossless tree, LLVM IR outside rustc, machine code, linker, binary; the middle, AST to backend, is nightly and rustc-dev</summary>

*Asked:* At each stage of the lowering chain, what hook lets a Rust program read or write it, stable or nightly, and who uses it - and can each be altered here, counted?

18 hooks over 11 stages (tad q stage-hooks), surveyed 2026-12-08 and, where this machine reaches them, each altered once by a small Rust program of ours and counted (grig, Arch rust 1.100.1, LLVM 23.1.5).

Altered here, on stable: tokens - an attribute macro turned sum of squares into sum of cubes (exit 30 became 100); the lossless tree - a rename through rust-analyzer's tree kept 3 of 3 comments and every other byte; LLVM IR outside rustc - a Rust program over llvm-sys 231 set znver2 on rustc's IR and re-optimised it (0 to 16 ymm uses, still exit 30); machine code by choice - -C target-cpu=native, 0 to 16 ymm uses; the linker - a Rust program as -C linker changed the link line (build id gone, a symbol added); the binary - the object crate added a section to a built executable, which still ran. -C passes chose among LLVM's own passes (254 to 240 lines).

Closed here: from the expanded AST to the codegen backend every hook that takes data is rustc_driver and rustc_private - nightly, and it needs rustc-dev, which Arch's rust does not ship: our stable-MIR reader (rustc_public) failed with 4 errors though its rmeta is shipped; -Z codegen-backend found no backend; no Rust crate builds an LLVM pass plugin for LLVM 23 (llvm-plugin-rs stops before it). What reached these stages was text: -Z unpretty (with RUSTC_BOOTSTRAP=1) and nightly flags that choose among rustc's own MIR passes (306 to 104 lines without Inline).

Writing the middle, in the world: only Config::override_queries puts a program's MIR back into rustc (Creusot replaces mir_built; Flux and Charon replace mir_borrowck); rustc_public edits a tool's own copy (Kani); lints write suggestions as text (clippy, dylint); a backend dylib replaces everything below MIR (cranelift, gcc, Kani, rust-gpu) - each nightly, rebased at every pin.

Where a per-machine adapter is chosen: at machine code (target-cpu, target_feature, is_x86_feature_detected!, multiversion - stable, at build, load or run time) and, for code a program makes itself, at LLVM IR through llvm-sys; no stage between needs opening for it.

*Material:* [research/altering-lowering-chain/2026-12-08/](../../research/altering-lowering-chain/2026-12-08/)

Ask: `tad q row --id stage-hooks-measured`

</details>

## 4. The decisions

**Rust alters the lowering chain at its ends on stable - tokens, tree, LLVM IR outside rustc, machine code, linker, binary; the middle stays closed to writing; adapters are chosen at machine code** (`2026-12-08-rust-alters-the-chain-at-its-ends`, 2026-12-08)

1. A Rust program of ours alters the lowering chain only at its open ends, all on stable: at the top, tokens (proc macros) and the lossless tree (rust-analyzer's syntax crate, before rustc); at the bottom, LLVM IR outside rustc (llvm-sys against the same LLVM, for IR a program emits or makes), machine code (target-cpu, target_feature, multiversion, asm!), the linker (-C linker is any program, wild among them) and the binary (the object crate). Each was altered once here and counted.

2. The middle - expanded AST, HIR, THIR, MIR, the codegen backend and rustc's own LLVM passes - stays closed to writing: we write no rustc_driver that overrides queries, no codegen backend, no LLVM pass plugin. Of it we read text (-Z unpretty) and choose among rustc's own passes by flag; MIR as data is read through rustc_public once it links here (mir-read-measured), never written. This is why the dialect decision (2026-12-07-a-dialect-is-a-notation-over-rusts-meaning) keeps dialects at the tokens and the tree: below them nothing stable takes anything in.

3. A per-machine adapter of hardware-aware-rust is chosen at the machine-code stage: at build by -C target-cpu or target-feature per machine, at load or run by target_feature with is_x86_feature_detected! or multiversion - the same IR gave 0 or 16 ymm uses by that choice alone. LLVM IR through llvm-sys is the place only for code a program generates itself. No stage in the middle needs opening for adapters.

*Why.* stage-hooks-measured, 2026-12-08 (18 hooks, tad q stage-hooks): every write hook from the expanded AST to the backend is rustc_driver and rustc_private - nightly, rebased at every pin, and not even linkable on Arch's rust, which ships no rustc-dev (our rustc_public reader failed with 4 errors; -Z codegen-backend found no backend; no Rust plugin crate builds for LLVM 23). In the world only Creusot, Flux and Charon put MIR back into rustc (override_queries) and only backend dylibs replace what is below MIR - verification tools and other targets, none of them per-machine tuning. At both ends a small Rust program altered each stage and the result still ran: exit 30 became 100 at the tokens; 3 of 3 comments kept through the tree; 0 to 16 ymm by CPU choice; build id gone and a symbol added at the link; a section added to the binary. The author's turn 2026-12-08-073605.

<details><summary>What was weighed and not chosen</summary>

A nightly rustc_driver that rewrites MIR through override_queries, as Creusot does: real, but every rustc pin breaks it, it needs rustc-dev this machine lacks, and nothing we want - dialects, adapters - needs MIR written.

Our own codegen backend dylib (as cranelift, gcc, Kani, rust-gpu): it replaces everything below MIR to change something a flag or target_feature already chooses; the costliest way, nightly.

An LLVM pass plugin in Rust through -Z llvm-plugins: nightly, unused in the world as far as found, and no crate builds one for LLVM 23 (llvm-plugin-rs stops before); rewriting IR outside rustc through llvm-sys reaches the same IR on stable.

Installing rustup nightly with rustc-dev now just to read MIR as data: -Z unpretty=mir already gives the text, and rustc_public is to reach crates.io (goal 2026); it waits (mir-read-measured), the author's call.

BOLT and Propeller on our binaries: not installed here and nothing of ours is measured slow enough to ask for it.

</details>

*Binds:* one-research; hardware-aware-rust's adapters (where they are chosen); a-program-composition's skin; any tool of ours that would hook rustc.

**Oxur is not our skin: it round-trips none of our 204 files; ours is written over rust-analyzer's lossless tree, sized by Oxur's gaps, under the same law; Oxur gets an offer, not a fork** (`2026-12-08-oxur-is-not-our-skin-ours-is-on-the-tree`, 2026-12-08, amends `2026-12-07-a-dialect-is-a-notation-over-rusts-meaning`)

Point 7's honest test ran against Oxur first, as decided: Oxur's two-way converter (oxur-ast 0.2.0) is not taken as the skin. The skin of skin-round-trip-measured is written by us, over rust-analyzer's lossless tree, and must pass skin_round_trip.rs and the count oxur-round-trip-counted made, over the same 204 files.

Oxur's gaps are the skin's first requirements: spell let, & and &mut, macro_rules as tokens, and every literal; keep every comment and the layout; print a notation people read, not rustc's AST node by node.

What the round trip counted is offered to Oxur's maintainer as an issue, only on the author's go (oxur-gaps-told); we do not fork Oxur or build on it.

*Why.* oxur-round-trip-counted, 2026-12-08: of 204 files of our own, 0 came back byte for byte, 0 with the same token trees, 0 of 1083 comments; reading its own s-expressions back stops at let in 123 files; the 11 that came back changed meaning (parameters as param: i32). Its base, syn, holds no plain comments or layout, so passing the law would mean replacing its base - at which point it is our skin, not Oxur. retree showed rust-analyzer's tree keeps every byte and comment through an edit. The author's turn 2026-12-08-073605 asked for this test project.

<details><summary>What was weighed and not chosen</summary>

Taking Oxur and fixing it: its base is syn, which drops comments and layout by design; the fix is a new base, and its s-expressions are rustc's AST dumped (58 times the bytes), not a notation - two rewrites of its core, not patches.

Forking Oxur: a second copy of a work in progress, against practice 13's contribute-back; an offer of what was counted serves it better.

Sending the issue now: a message on the author's behalf; proposed only (oxur-gaps-told).

Dropping the skin altogether: the law has not been tried on a lossless base yet; Oxur failing says nothing of it.

</details>

*Binds:* one-research; a-program-composition's skin (skin-round-trip-measured) and whoever builds it; Oxur only by an offer the author sends (oxur-gaps-told).

## 5. Next, and what proves each done

| Step | Status | Waits on | Proof |
|---|---|---|---|
| Run Oxur's oxur-ast two-way converter through skin-round-trip-measured's test on our own crates, before any skin of ours is written: share of files back byte for byte, comments included, and what it cannot spell | done | - | research/a-program-composition/2026-12-07/skin_round_trip.rs run against oxur-ast, counted |
| A skin measured: an s-expression printer and parser over rust-analyzer's lossless tree, round-tripped on our own Rust crates - share of files back byte for byte, comments included, and every construct it cannot spell | open | - | research/a-program-composition/2026-12-07/skin_round_trip.rs passes, then the count over our crates is recorded as a measure |
| Read MIR through rustc_public: build stages/mirread where rustc-dev is installed, count each function's blocks and statements for sum.rs, and note what rustc_public gives that -Z unpretty=mir does not | done | - | research/altering-lowering-chain/2026-12-08/stages/chain/tests/the_chain_altered.rs: mir_is_read_through_rustc_public passes (2026-12-08, with the other four: 5 of 5) |
| Offer Oxur's maintainer what the round trip counted - let, & and &mut, macro_rules and bool, char, float literals not read back; parameters and return types lost; comments dropped by syn - as an issue on oxur/oxur | open | the author's go: a message to Oxur's maintainer is sent on his behalf | an upstream item in tad q upstream, sent, with its state moved on as replies come |

Ask: `tad q next --about altering-lowering-chain`

## 6. Where it came from

*The author, 2026-12-08T07:36:05+01:00:* "what about a little research test project for this "Next, queued: the round-trip test runs first against Oxur, before we write any skin of our own. That's the "look around first, build on what exists" rule applied."   another research about how we can alter the-lowering-chain with rust itself at each stage ?" (`tad q row --id 2026-12-08-073605`)

*He named it the-lowering-chain altered; a purpose's name is held to 24 characters, so it was handed on as altering-lowering-chain.*

<details><summary>The 26 sources, each with what was taken and the day it was read</summary>

- [Arch Linux package extra/rustc-dev 1:1.100.1-1](https://archlinux.org/packages/extra/x86_64/rustc-dev/) - Read 2026-12-08 and checked with pacman -Si here: rustc's compiler libraries (231 .rmeta of the rustc_* crates) for exactly the installed rust 1.100.1, built 2026-11-28, 85 MiB to download and 344 MiB installed, depending on rust; its librustc_driver rmeta carries the hash of the installed /usr/lib/librustc_driver-50aae87d32cf0b58.so. Not installed here.
- [Kobzol/cargo-pgo](https://github.com/Kobzol/cargo-pgo) - instrument, gather, optimise; BOLT experimental; profiles are of workloads (read 2026-12-07)
- [rust-lang/rustc_codegen_cranelift](https://github.com/rust-lang/rustc_codegen_cranelift) - the Cranelift backend as a nightly rustup preview component; a JIT mode (read 2026-12-07)
- [rust-lang/rustc_codegen_gcc](https://github.com/rust-lang/rustc_codegen_gcc) - a GCC backend through a patched libgccjit, work in progress (read 2026-12-07)
- [creusot-rs/creusot: deductive verification of Rust code](https://github.com/creusot-rs/creusot) - Read 2026-12-08 (creusot/src/callbacks.rs via gh): overrides rustc's mir_built query through Config::override_queries - the one way a program writes MIR rustc then uses, nightly and rustc_private.
- [trailofbits/dylint: run Rust lints from dynamic libraries](https://github.com/trailofbits/dylint) - Read 2026-12-08: 6.4.0; EarlyLintPass and LateLintPass libraries on a pinned nightly; a lint writes only suggestions, applied as text by --fix.
- [inkwell on crates.io](https://crates.io/crates/inkwell) - LLVM IR built, optimised and JITted from Rust against a system LLVM (read 2026-12-07)
- [Kani: Stable MIR](https://model-checking.github.io/kani/stable-mir.html) - Kani moving its MIR reading to rustc_public (read 2026-12-07)
- [jamesmth/llvm-plugin-rs: out-of-tree LLVM pass plugins in Rust](https://github.com/jamesmth/llvm-plugin-rs) - Read 2026-12-08: crate 0.6.0 (2024-08) has features llvm10-0 to llvm18-0, the repository speaks of up to 20, last push 2025-08-17; nothing for LLVM 23, so no pass plugin in Rust loads into this rustc.
- [-Z llvm-plugins, The Rust Unstable Book](https://doc.rust-lang.org/nightly/unstable-book/compiler-flags/llvm-plugins.html) - Read 2026-12-08: loads LLVM pass plugins into rustc's LLVM; nightly, no tracking issue, the plugin must be built for exactly rustc's LLVM.
- [llvm-sys 231.0.4: bindings to LLVM's C API](https://crates.io/crates/llvm-sys/231.0.4) - Read 2026-12-08: version 231 binds LLVM 23.1, the LLVM rustc 1.100.1 runs on Arch; used here to read, re-target and re-optimise rustc's IR from a Rust program.
- [Stabilizing naked functions, Rust Blog](https://blog.rust-lang.org/2025/07/03/stabilizing-naked-functions/) - Read 2026-12-08: #[unsafe(naked)] with naked_asm! stable since 1.88 (2025-06); with asm! and global_asm! a Rust program writes machine code on stable.
- [object (crates.io)](https://crates.io/crates/object) - Used 2026-12-08 (0.37): reads an ELF object's symbols, sections and relocations; our count: 13213 symbols defined, 569 undefined, 215147 relocations, 15937 symbol-to-symbol edges in rust-ide-one's library object.
- [oxur-ast 0.2.0: Rust AST <-> S-expression conversion](https://crates.io/crates/oxur-ast/0.2.0) - Read 2026-12-08, source unpacked from crates.io: the chain is syn parse, from_syn to an AST shaped like rustc's, Generator to s-expressions, Parser, AstBuilder, generate_rust through prettyplease; its own verify compares item counts only.
- [oxur/oxur: WIP: A Rust Lisp dialect with 100% interoperability](https://github.com/oxur/oxur) - Read 2026-12-08 via the GitHub API: 9 stars, 8 open issues, last push 2026-07-26 (workspace 0.2.1).
- [proc_macro](https://doc.rust-lang.org/proc_macro/) - TokenStream in and out of a macro: the stable reach into tokens (read 2026-12-07)
- [ra_ap_syntax on crates.io](https://crates.io/crates/ra_ap_syntax) - rust-analyzer's crates published weekly as 0.0.x, 0.0.370 that day (read 2026-12-07)
- [rust-analyzer: syntax (rowan lossless trees)](https://github.com/rust-lang/rust-analyzer/blob/master/docs/book/src/contributing/syntax.md) - From the known record (not opened 2026-12-07): rust-analyzer parses Rust into a lossless rowan tree - every token, whitespace and comment kept - and builds its semantic model (HIR, types, names) over it; published as ra_ap_syntax and ra_ap_hir
- [rustc codegen options](https://doc.rust-lang.org/rustc/codegen-options/index.html) - -C target-cpu and target-feature apply to the whole crate (read 2026-12-07)
- [rustc-dev-guide: debugging the compiler](https://rustc-dev-guide.rust-lang.org/compiler-debugging.html) - -Z unpretty forms: expanded, hir, thir-tree, mir, stable-mir (read 2026-12-07)
- [rustc-dev-guide: rustc_driver and rustc_interface](https://rustc-dev-guide.rust-lang.org/rustc-driver/intro.html) - Callbacks after each phase through rustc_private; internal APIs always unstable (read 2026-12-07)
- [rustc: profile-guided optimization](https://doc.rust-lang.org/rustc/profile-guided-optimization.html) - -Cprofile-generate and -Cprofile-use stable (read 2026-12-07)
- [Publish first version of rustc_public on crates.io - Rust Project Goals 2026](https://goals.rust-lang.org/2026/rustc-public.html) - Read 2026-12-07: rustc_public (formerly Stable MIR) is a SemVer-minded API over MIR for tools, still imported with extern crate, no version, not on crates.io; publishing it is a 2026 goal; rustc_private breaks without notice and needs nightly
- [rust-lang/rust compiler/rustc_public, as Arch's rust 1.100.1 ships it](https://github.com/rust-lang/rust/tree/main/compiler/rustc_public) - Read 2026-12-08 in /usr/lib/rustlib/rustc-src: run! drives rustc_driver and names rustc_middle and rustc_interface; Arch ships librustc_public's rmeta but not rustc-dev, so a reader cannot link; MutMirVisitor edits the tool's copy only.
- [syn](https://docs.rs/syn) - a parallel syntax tree, parsed and printed (read 2026-12-07)
- [wild: a very fast linker for Linux](https://github.com/davidlattimore/wild) - Read 2026-12-08: wild-linker 0.11.0 (2026-10-24) in Rust; Linux x86-64, AArch64, RISC-V, LoongArch, wasm32; used as -Clinker=clang -Clink-arg=--ld-path=wild; no incremental linking yet.

</details>

