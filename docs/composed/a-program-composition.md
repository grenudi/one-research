# A program's composition

**The question.** A program is written as text and runs as bytes; between them a compiler turns it into a dozen other forms. The author's idea: most languages are the same thing said differently - each a front end that lowers into the same shared structures (more and more of them into LLVM) - so the syntax a person sees could be a switchable view, one developer reading a program as Lisp, another as Rust, a third as Haskell, while the program underneath stays one. Is that so, at which layer, and has anyone done it?

**The answer.** Partly. Languages do converge: the same loop in Rust and in C became the same LLVM IR, and 18 languages join a shared layer somewhere (or, like Go, keep their own). But that shared layer is below each language's meaning - names, types, ownership, macros and comments are gone there, and nothing turns it back into the program written. The only layer that gives the program back exactly is the top one, a lossless syntax tree. And every system that made syntax a switchable view (Reason over OCaml, Scala's two layouts, Lean's notations, MPS) did it over one semantics; nobody has one structure under Rust-, Haskell- and Lisp-like meaning. So one holds a Rust program at its lossless tree, asks rustc for any lower layer when wanted, and takes syntax as a view only as a skin - another notation for the same Rust.

**What comes next.** First, a measure: a Lisp-like skin printed from rust-analyzer's tree and parsed back, run over our own Rust crates - how many files come back byte for byte, comments included, and what it cannot spell. Its failing test is written. If skins hold, rust-ide-one shows them, and also shows any function at any lower layer by asking rustc. Below syntax, rustc_public is watched until it is published; Cranelift and GCC are run when a toolchain allows.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q a-program-composition`, 2026-12-28) - 23 layers, 19 languages, 27 entries of systems that made syntax a view (some name a family), 132 sources, each read on the day it names; every code block is the real output of a run kept in [the material](../../research/a-program-composition/2026-12-07/). It is the pair of [a program's surface](a-programs-surface.md) - how a program meets others, where this is how it is made - and builds on [a Lisp for one](lisp.md).*

## 1. The thesis, and what survives of it

The author's picture: languages are front ends that lower into the same structures, so the syntax a person sees could be switched like a theme while the program stays one. Left, as he drew it; right, what holds after one program was followed down and thirty systems were read.

```mermaid
flowchart LR
    subgraph thesis["The thesis"]
        direction TB
        a1["Lisp-like view"] & a2["Rust-like view"] & a3["Haskell-like view"] <--> core1[("one coherent structure,<br/>shared by every language")]
        core1 --> be1["shared backend<br/>LLVM"]
    end
    subgraph kept["What survives"]
        direction TB
        s1["skins: Lisp-like, Rust-like notation"] <-->|"print + parse,<br/>round-trip law"| top[("lossless syntax tree<br/>+ semantic model<br/>one semantics: Rust's")]
        top --> mid["HIR, THIR, MIR<br/>Rust's own meaning"]
        mid --> low[("LLVM IR - shared,<br/>C and Rust the same here")]
        low --> bytes["machine code"]
        bytes -. "decompilers: C,<br/>never the program" .-> low
        hs["Haskell-like meaning:<br/>laziness, purity"] -. "another language,<br/>not a view" .-> x(("✗"))
    end
    thesis ==>|"tested on 21 layers,<br/>18 languages, 30 systems"| kept
    classDef broke fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827
    classDef shared fill:#dcfce7,stroke:#15803d,color:#111827
    class core1,hs,x broke
    class top,s1 new
    class low,be1 shared
```

*What to see: the shared structure is real (green) but sits low, below names, types and ownership; the red one - a single structure under different semantics - is where the thesis breaks. Views live at the top (blue), over one semantics, where nothing has been lost yet.*

## 2. From text to the CPU: one function, every layer

One small program - `sum_of_squares(xs: &[u32]) -> u32 { xs.iter().map(|x| x * x).sum() }` called on `vec![1, 2, 3, 4]`, exit status 30 - compiled on the author's machine and printed at every layer. Each box is a layer; its colour says whether the layer above can be had back from it.

```mermaid
flowchart TB
    subgraph st_front["Front end - rustc's own"]
        direction LR
        rust_source_text["0. Source text"]
        rust_tokens["1. Tokens and token trees"]
        rust_ast["2. AST"]
        rust_expanded["3. Expanded AST, names resolved"]
        rust_hir["4. HIR"]
        rust_thir["5. THIR"]
    end
    subgraph st_middle["Middle - Rust's own IR"]
        direction LR
        rust_mir_built["6. MIR, as built"]
        rust_mir_optimised["7. MIR, optimised and made monomorphic"]
    end
    subgraph st_back["Back end - LLVM, shared with other languages"]
        direction LR
        llvm_ir_unoptimised["8. LLVM IR, as rustc hands it over"]
        llvm_passes["9. LLVM optimisation passes"]
        llvm_ir_optimised["10. LLVM IR, optimised"]
        llvm_globalisel["11. GlobalISel (generic machine IR)"]
        llvm_selectiondag["12. SelectionDAG to machine instructions"]
        llvm_machineinstr["13. MachineInstr after register allocation"]
        llvm_mc["14. MC: instructions as bytes"]
    end
    subgraph st_object["Object"]
        direction LR
        elf_object["15. Object file"]
    end
    subgraph st_link["Link"]
        direction LR
        link["16. Linking"]
        elf_executable["17. ELF executable"]
    end
    subgraph st_load["Load - the kernel and ld.so"]
        direction LR
        kernel_exec["18. execve: the kernel maps the file"]
        dynamic_loader["19. ld.so: libraries, relocations, start"]
    end
    subgraph st_run["Run"]
        direction LR
        cpu["20. The CPU runs the bytes"]
    end
    rust_source_text --> rust_tokens
    rust_tokens --> rust_ast
    rust_ast --> rust_expanded
    rust_expanded --> rust_hir
    rust_hir --> rust_thir
    rust_thir --> rust_mir_built
    rust_mir_built --> rust_mir_optimised
    rust_mir_optimised --> llvm_ir_unoptimised
    llvm_ir_unoptimised --> llvm_passes
    llvm_passes --> llvm_ir_optimised
    llvm_ir_optimised --> llvm_selectiondag
    llvm_selectiondag --> llvm_machineinstr
    llvm_machineinstr --> llvm_mc
    llvm_mc --> elf_object
    elf_object --> link
    link --> elf_executable
    elf_executable --> kernel_exec
    kernel_exec --> dynamic_loader
    dynamic_loader --> cpu
    llvm_ir_optimised -. "or, the default on AArch64 at -O0" .-> llvm_globalisel -.-> llvm_machineinstr
    cranelift_clif["Cranelift: CLIF to machine code<br/><i>not run here</i>"]
    rust_mir_optimised -.-> cranelift_clif -.-> elf_object
    gcc_libgccjit["GCC: libgccjit to GIMPLE and RTL<br/><i>not run here</i>"]
    rust_mir_optimised -.-> gcc_libgccjit -.-> elf_object
    classDef yes fill:#dcfce7,stroke:#15803d,color:#111827
    classDef partly fill:#fef3c7,stroke:#b45309,color:#111827
    classDef no fill:#fee2e2,stroke:#b91c1c,color:#111827
    class rust_expanded,llvm_ir_unoptimised,cranelift_clif,gcc_libgccjit,llvm_passes,llvm_ir_optimised,llvm_globalisel,llvm_selectiondag,llvm_machineinstr no
    class rust_source_text yes
    class rust_tokens,rust_ast,rust_hir,rust_thir,rust_mir_built,rust_mir_optimised,llvm_mc,elf_object,link,elf_executable,kernel_exec,dynamic_loader,cpu partly
```

*What to see: green gives the program back exactly, amber gives a readable program but not the one written, red gives nothing back. Only the text itself is green. Red first appears at macro expansion - what was written as a macro cannot be had back - and holds from the hand-over to LLVM down to machine code; the object file and below are amber again only because a disassembler reads instructions back. GlobalISel (dashed) is the other way to select instructions; x86 takes the SelectionDAG.*

| # | Layer | What it looks like for this function | Made and shown by | Defined in | Back up? |
|---|---|---|---|---|---|
| 0 | **Source text** | fn sum_of_squares(xs: &[u32]) -> u32 { xs.iter().map(\|x\| x * x).sum() } - 11 lines, 4 of them comments or attributes | the author, an editor | the file; rustc_span's SourceMap keeps it for spans and messages | yes |
| 1 | **Tokens and token trees** | Ident fn / Ident sum_of_squares / Group Parenthesis [Ident xs, Punct :, Punct &, Group Bracket [Ident u32]] / Punct - Joint, Punct > Alone ... | rustc's lexer; rustc has no flag that prints tokens, so a 15-line proc macro printed the TokenStream it was given (research/a-program-composition/2026-12-07/layers/01-tokens-dump-macro.rs) | compiler/rustc_lexer (raw tokens, comments and whitespace included), compiler/rustc_parse/src/lexer (token trees), library/proc_macro (TokenStream) | partly |
| 2 | **AST** | Fn { ident: sum_of_squares, sig: FnSig { decl: FnDecl { inputs: [Param { ty: Ref(Slice(u32)) }] } }, body: MethodCall(MethodCall(MethodCall(xs.iter).map).sum) } - 755 lines for 11 of text | rustc -Z unpretty=ast-tree sum.rs (RUSTC_BOOTSTRAP=1 on a stable rustc) | compiler/rustc_ast (the types), compiler/rustc_parse (the parser) | partly |
| 3 | **Expanded AST, names resolved** | vec![1, 2, 3, 4] became ::alloc::boxed::box_assume_init_into_vec_unsafe(::alloc::intrinsics::write_box_via_move(Box::new_uninit(), [1, 2, 3, 4])); the comment printed beside it landed on the wrong line | rustc -Z unpretty=expanded | compiler/rustc_expand, compiler/rustc_resolve, compiler/rustc_builtin_macros | no |
| 4 | **HIR** | #[attr = Inline(Never)] fn sum_of_squares(xs: &'_ [u32]) -> u32 { ... } - 1260 lines as a tree | rustc -Z unpretty=hir, -Z unpretty=hir-tree | compiler/rustc_ast_lowering (AST to HIR), compiler/rustc_hir (the types) | partly |
| 5 | **THIR** | Call { ty: FnDef(core::iter::traits::iterator::Iterator::sum, [Map&lt;slice::Iter&lt;u32>, Closure(sum_of_squares::{closure#0})>, u32]) } - 908 lines | rustc -Z unpretty=thir-tree, -Z unpretty=thir-flat | compiler/rustc_middle/src/thir.rs (the types), compiler/rustc_mir_build/src/thir (built), compiler/rustc_hir_typeck (the types inferred) | partly |
| 6 | **MIR, as built** | bb0: _3 = core::slice::&lt;impl [u32]>::iter(copy _1) -> [return: bb1, unwind continue]; bb1: _2 = &lt;Iter&lt;u32> as Iterator>::map(move _3, const ZeroSized) ...; closure: _0 = &lt;&u32 as Mul>::mul(copy _2, copy _2) | rustc -Z unpretty=mir (or --emit=mir) | compiler/rustc_middle/src/mir (the types), compiler/rustc_mir_build (THIR to MIR), compiler/rustc_borrowck | partly |
| 7 | **MIR, optimised and made monomorphic** | iter, map and sum inlined into one call of Iterator::fold with the closure; 105 lines grew to 293, mostly inlining scopes | rustc -O -Z unpretty=mir | compiler/rustc_mir_transform (the passes), compiler/rustc_monomorphize (the instances to generate) | partly |
| 8 | **LLVM IR, as rustc hands it over** | define internal fastcc noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1) | rustc -O -C no-prepopulate-passes --emit=llvm-ir | compiler/rustc_codegen_ssa (backend-neutral), compiler/rustc_codegen_llvm (writes LLVM IR through LLVM's C++ API) | no |
| 9 | **LLVM optimisation passes** | default&lt;O3>: 1626 pass runs, 176 changed the IR; LoopVectorize turned the loop into two &lt;4 x i32> multiplies per step and a reduction | inside rustc at -O; shown by opt -passes='default&lt;O3>' -debug-pass-manager / -print-changed=quiet | llvm/lib/Passes/PassBuilderPipelines.cpp (the pipeline), llvm/lib/Transforms (the passes; LoopVectorize in Transforms/Vectorize) | no |
| 10 | **LLVM IR, optimised** | vector.body: %wide.load = load &lt;4 x i32>; %3 = mul &lt;4 x i32> %wide.load, %wide.load; ... middle.block: call i32 @llvm.vector.reduce.add.v4i32; then a scalar tail loop | rustc -O --emit=llvm-ir | llvm/include/llvm/IR (the IR), llvm/lib/Bitcode (its binary form) | no |
| 11 | **GlobalISel (generic machine IR)** | %17:_(&lt;4 x s32>) = G_LOAD %16(p0); %22:_(&lt;4 x s32>) = G_MUL %17, %17; %24:_(&lt;4 x s32>) = G_ADD %22, %13 | llc -O2 -global-isel -stop-after=irtranslator \| legalizer \| regbankselect \| instruction-select | llvm/lib/CodeGen/GlobalISel (IRTranslator, Legalizer, RegBankSelect, InstructionSelect), llvm/lib/Target/X86/GISel | no |
| 12 | **SelectionDAG to machine instructions** | %29:vr128 = PMULUDQrr %27, %27; %30:vr128 = PSHUFDri killed %29, -24 - SSE2 has no 32-bit vector multiply, so mul &lt;4 x i32> became two pmuludq and shuffles | llc -O2 -stop-after=finalize-isel; the DAG itself prints only on an LLVM built with assertions (-debug-only=isel), which this llc refuses | llvm/lib/CodeGen/SelectionDAG, llvm/lib/Target/X86/X86ISelLowering.cpp and X86ISelDAGToDAG.cpp, llvm/lib/Target/X86/X86InstrInfo.td (TableGen patterns) | no |
| 13 | **MachineInstr after register allocation** | renamable $ecx = MOV32r0 implicit-def dead $eflags; CMP64ri32 renamable $rsi, 8; JCC_1 %bb.4, 3 - 203 machine passes in llc's pipeline | llc -O2 -stop-after=virtregrewriter; -debug-pass=Structure lists the passes | llvm/lib/CodeGen (RegAllocGreedy.cpp, MachineScheduler.cpp, PrologEpilogInserter.cpp ...), llvm/lib/Target/X86 | no |
| 14 | **MC: instructions as bytes** | movl (%rdi,%rcx,4), %edx  # encoding: [0x8b,0x14,0x8f]  &lt;MCInst MOV32rm &lt;Reg:EDX> &lt;Reg:RDI> &lt;Imm:4> &lt;Reg:RCX>>; imull %edx, %edx = 0f af d2 | llc -O2 -asm-show-inst -show-mc-encoding; rustc --emit=asm (research/a-program-composition/2026-12-07/layers/15-assembly.s) | llvm/lib/MC, llvm/lib/Target/X86/MCTargetDesc (X86MCCodeEmitter.cpp), llvm/lib/Target/X86/X86AsmPrinter.cpp | partly |
| 15 | **Object file** | sum.o, 5,104 bytes, 28 sections, 28 relocations (R_X86_64_PLT32, GOTPCREL to std); .text._RNvCs3ffa20hPz6a_3sum14sum_of_squares: 8b 14 8f mov (%rdi,%rcx,4),%edx | rustc --emit=obj; shown by readelf -S -r, objdump -dr | llvm/lib/MC/ELFObjectWriter.cpp; the ELF format (System V gABI, x86-64 psABI) | partly |
| 16 | **Linking** | rustc runs x86_64-linux-gnu-gcc with its objects, a symbols.o and std's rlibs statically (-Wl,-Bstatic ... libstd-*.rlib), -Wl,--as-needed, then libgcc_s and libc dynamically | rustc's driver calls cc; shown by rustc --print link-args | compiler/rustc_codegen_ssa/src/back/link.rs (builds the command), the system linker (GNU ld or lld through cc) | partly |
| 17 | **ELF executable** | DYN (position-independent), entry 0x14650, 12 program headers: INTERP /lib64/ld-linux-x86-64.so.2, LOAD R / R E / RW / RW, NEEDED libgcc_s.so.1, libc.so.6; 438,600 bytes, 1,079 symbols | the linker; shown by readelf -h -l -d, ldd | the System V ABI and its x86-64 supplement; produced by the linker | partly |
| 18 | **execve: the kernel maps the file** | AT_PHDR 0x55e43c7fa040, AT_ENTRY 0x55e43c80e650, AT_BASE 0x7f0cae99b000 (ld.so), AT_PAGESZ 4096, AT_HWCAP 0x178bfbff, AT_RANDOM ... | execve(2); shown by LD_SHOW_AUXV=1 ./sum | linux fs/exec.c and fs/binfmt_elf.c | partly |
| 19 | **ld.so: libraries, relocations, start** | find library=libgcc_s.so.1, search cache=/etc/ld.so.cache; 221 relocations and 578 relative ones; 68,763 cycles in the loader; calling init: libc.so.6; initialize program: ./sum | /lib64/ld-linux-x86-64.so.2; shown by LD_DEBUG=libs,statistics ./sum | glibc elf/rtld.c and elf/dl-*.c; Rust's std/src/rt.rs (lang_start) | partly |
| 20 | **The CPU runs the bytes** | breakpoint at sum::sum_of_squares: rdi = 0x5555555a8d50 (the heap holding 1 2 3 4), rsi = 4; bytes 48 85 f6 = test %rsi,%rsi; 4 &lt; 8 takes the scalar loop; exit status 30 | the CPU; shown by gdb -batch (break, info registers, x/16xb $pc, info proc mappings) | the x86-64 instruction set (AMD64 manuals); the process's mappings (r-xp of the file at 0x555555568000) | partly |

Ask: `tad q layers` (`--stage S`, `--toolchain T`)

<details><summary><b>0. Source text</b> - The program as the author wrote it: a UTF-8 file of characters, with layout and comments.</summary>

*Made by:* `the author, an editor`. *Defined in:* the file; rustc_span's SourceMap keeps it for spans and messages.

*Keeps:* everything: names, layout, comments, macros as written. *Back up:* exactly.

```rust
// The one program followed through every layer.
#[inline(never)]
fn sum_of_squares(xs: &[u32]) -> u32 {
    xs.iter().map(|x| x * x).sum()
}

fn main() {
    let v = vec![1, 2, 3, 4];
    let v = std::hint::black_box(v); // keep the optimiser from folding it all to 30
    std::process::exit(sum_of_squares(&v) as i32); // 30
}
```

*The first 11 of 11 lines of [00-sum.rs](../../research/a-program-composition/2026-12-07/layers/00-sum.rs).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id rust-source-text`

</details>

<details><summary><b>1. Tokens and token trees</b> - The text cut into words - identifiers, punctuation, literals - and grouped by brackets into trees; what a macro receives.</summary>

*Made by:* `rustc's lexer; rustc has no flag that prints tokens, so a 15-line proc macro printed the TokenStream it was given (research/a-program-composition/2026-12-07/layers/01-tokens-dump-macro.rs)`. *Defined in:* compiler/rustc_lexer (raw tokens, comments and whitespace included), compiler/rustc_parse/src/lexer (token trees), library/proc_macro (TokenStream).

*Keeps:* every word and its span; -> is two puncts joined. *Loses:* whitespace and plain comments (rustc_lexer sees them, token trees drop them; doc comments become attributes). *Back up:* a readable program, not the one written.

```text
Ident fn
Ident sum_of_squares
Group Parenthesis
  Ident xs
  Punct : Alone
  Punct & Alone
  Group Bracket
    Ident u32
Punct - Joint
Punct > Alone
Ident u32
Group Brace
  Ident xs
  Punct . Alone
  Ident iter
  Group Parenthesis
  Punct . Alone
  Ident map
  Group Parenthesis
    Punct | Alone
    Ident x
    Punct | Alone
    Ident x
    Punct * Alone
    Ident x
  Punct . Alone
  Ident sum
  Group Parenthesis
```

*The first 28 of 28 lines of [01-tokens.txt](../../research/a-program-composition/2026-12-07/layers/01-tokens.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id rust-tokens`

</details>

<details><summary><b>2. AST</b> - The abstract syntax tree: items, signatures, expressions as written, each node with an id and a span; macro calls still unexpanded.</summary>

*Made by:* `rustc -Z unpretty=ast-tree sum.rs (RUSTC_BOOTSTRAP=1 on a stable rustc)`. *Defined in:* compiler/rustc_ast (the types), compiler/rustc_parse (the parser).

*Keeps:* the program as written: names, paths, macro calls, sugar. *Loses:* comments and layout (the pretty-printer re-reads comments from the source file by position). *Back up:* a readable program, not the one written.

```text
                    ident: sum_of_squares#0,
                    generics: Generics {
                        params: [],
                        where_clause: WhereClause {
                            has_where_token: false,
                            predicates: [],
                            span: sum.rs:3:37: 3:37 (#0),
                        },
                        span: sum.rs:3:18: 3:18 (#0),
                    },
                    sig: FnSig {
                        header: FnHeader {
                            constness: No,
                            coroutine_marker: None,
                            safety: Default,
                            ext: None,
                        },
                        decl: FnDecl {
                            inputs: [
                                Param {
                                    attrs: [],
                                    ty: Ty {
                                        id: NodeId(4294967040),
                                        kind: Ref(
                                            None,
                                            MutTy {
                                                ty: Ty {
                                                    id: NodeId(4294967040),
                                                    kind: Slice(
                                                        Ty {
                                                            id: NodeId(4294967040),
                                                            kind: Path(
                                                                None,
                                                                Path {
                                                                    span: sum.rs:3:25: 3:28 (#0),
                                                                    segments: [
                                                                        PathSegment {
                                                                            ident: u32#0,
                                                                            id: NodeId(4294967040),
                                                                            args: None,
```

*The first 40 of 140 lines of [02-ast-tree-excerpt.txt](../../research/a-program-composition/2026-12-07/layers/02-ast-tree-excerpt.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id rust-ast`

</details>

<details><summary><b>3. Expanded AST, names resolved</b> - The AST after every macro has run and every name is tied to what it means; the prelude is injected.</summary>

*Made by:* `rustc -Z unpretty=expanded`. *Defined in:* compiler/rustc_expand, compiler/rustc_resolve, compiler/rustc_builtin_macros.

*Keeps:* names, items, types as written. *Loses:* what was written as a macro: vec! is gone into the code it made; comments are not in the tree (printed back by position, misplaced here). *Back up:* no.

```rust
#![feature(prelude_import)]
#![no_std]
extern crate std;
#[prelude_import]
use ::std::prelude::rust_2015::*;
// The one program followed through every layer.
#[inline(never)]
fn sum_of_squares(xs: &[u32]) -> u32 { xs.iter().map(|x| x * x).sum() }

fn main() {
    let v =  // keep the optimiser from folding it all to 30
        // 30
        ::alloc::boxed::box_assume_init_into_vec_unsafe(::alloc::intrinsics::write_box_via_move(::alloc::boxed::Box::new_uninit(),
                [1, 2, 3, 4]));
    let v = std::hint::black_box(v);
    std::process::exit(sum_of_squares(&v) as i32);
}
```

*The first 17 of 17 lines of [03-expanded.rs](../../research/a-program-composition/2026-12-07/layers/03-expanded.rs).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id rust-expanded`

</details>

<details><summary><b>4. HIR</b> - The high-level IR: the expanded AST desugared - for loops into loop and match, ? into match, async into coroutines - with attributes parsed and elided lifetimes made explicit; the unit the compiler's queries work on.</summary>

*Made by:* `rustc -Z unpretty=hir, -Z unpretty=hir-tree`. *Defined in:* compiler/rustc_ast_lowering (AST to HIR), compiler/rustc_hir (the types).

*Keeps:* names, items, the shape of expressions. *Loses:* the sugar as written (a for loop is no longer a for loop). *Back up:* a readable program, not the one written.

```rust
extern crate std;
#[attr = PreludeImport]
use ::std::prelude::rust_2015::*;
// The one program followed through every layer.
#[attr = Inline(Never)]
fn sum_of_squares(xs: &'_ [u32]) -> u32 { xs.iter().map(|x| x * x).sum() }

fn main() {
    let v =  // keep the optimiser from folding it all to 30
        // 30
        ::alloc::boxed::box_assume_init_into_vec_unsafe(::alloc::intrinsics::write_box_via_move(::alloc::boxed::Box::new_uninit(),
                [1, 2, 3, 4]));
    let v = std::hint::black_box(v);
    std::process::exit(sum_of_squares(&v) as i32);
}
```

*The first 15 of 15 lines of [04-hir.rs](../../research/a-program-composition/2026-12-07/layers/04-hir.rs).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id rust-hir`

</details>

<details><summary><b>5. THIR</b> - The typed HIR of one body: every expression carries its type, method calls are calls of one resolved function, auto-references and dereferences are explicit.</summary>

*Made by:* `rustc -Z unpretty=thir-tree, -Z unpretty=thir-flat`. *Defined in:* compiler/rustc_middle/src/thir.rs (the types), compiler/rustc_mir_build/src/thir (built), compiler/rustc_hir_typeck (the types inferred).

*Keeps:* every type, every resolved method, closures as their own types. *Loses:* method-call syntax and inference holes: all is explicit. *Back up:* a readable program, not the one written.

```text
DefId(0:3 ~ sum[25ce]::sum_of_squares):
params: [
    Param {
        ty: &'{erased} [u32]
        ty_span: Some(sum.rs:3:23: 3:29 (#0))
        self_kind: None
        hir_id: Some(HirId(DefId(0:3 ~ sum[25ce]::sum_of_squares).1))
        param: Some( 
            Pat {
                ty: &'{erased} [u32]
                span: sum.rs:3:19: 3:21 (#0)
                kind: PatKind {
                    Binding {
                        name: "xs"
                        mode: BindingMode(No, Not)
                        var: LocalVarId(HirId(DefId(0:3 ~ sum[25ce]::sum_of_squares).2))
                        ty: &'{erased} [u32]
                        is_primary: true
                        is_shorthand: false
                        subpattern: None
                    }
                }
            }
        )
    }
]
body:
    Expr {
        ty: u32
        temp_scope_id: 21
        span: sum.rs:3:38: 5:2 (#0)
        kind: 
            Scope {
                region_scope: Node(21)
                hir_id: HirId(DefId(0:3 ~ sum[25ce]::sum_of_squares).21)
                value:
                    Expr {
                        ty: u32
                        temp_scope_id: 21
                        span: sum.rs:3:38: 5:2 (#0)
```

*The first 40 of 160 lines of [05-thir-tree-excerpt.txt](../../research/a-program-composition/2026-12-07/layers/05-thir-tree-excerpt.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id rust-thir`

</details>

<details><summary><b>6. MIR, as built</b> - The mid-level IR: each body a control-flow graph of basic blocks, each of statements on places (_0, _1, _2) and one terminator - a call, a return, a jump - with unwind edges; the closure is its own body. Borrow checking runs here.</summary>

*Made by:* `rustc -Z unpretty=mir (or --emit=mir)`. *Defined in:* compiler/rustc_middle/src/mir (the types), compiler/rustc_mir_build (THIR to MIR), compiler/rustc_borrowck.

*Keeps:* types, debug names (debug xs => _1), spans, generics. *Loses:* expressions as a tree: now blocks and temporaries. *Back up:* a readable program, not the one written.

```text
// WARNING: This output format is intended for human consumers only
// and is subject to change without notice. Knock yourself out.
// HINT: See also -Z dump-mir for MIR at specific points during compilation.
fn sum_of_squares(_1: &[u32]) -> u32 {
    debug xs => _1;
    let mut _0: u32;
    let mut _2: std::iter::Map<std::slice::Iter<'_, u32>, {closure@sum.rs:4:19: 4:22}>;
    let mut _3: std::slice::Iter<'_, u32>;

    bb0: {
        _3 = core::slice::<impl [u32]>::iter(copy _1) -> [return: bb1, unwind continue];
    }

    bb1: {
        _2 = <std::slice::Iter<'_, u32> as Iterator>::map::<u32, {closure@sum.rs:4:19: 4:22}>(move _3, const ZeroSized: {closure@sum.rs:4:19: 4:22}) -> [return: bb2, unwind continue];
    }

    bb2: {
        _0 = <Map<std::slice::Iter<'_, u32>, {closure@sum.rs:4:19: 4:22}> as Iterator>::sum::<u32>(move _2) -> [return: bb3, unwind continue];
    }

    bb3: {
        return;
    }
}

fn sum_of_squares::{closure#0}(_1: &mut {closure@sum.rs:4:19: 4:22}, _2: &u32) -> u32 {
    debug x => _2;
    let mut _0: u32;

    bb0: {
        _0 = <&u32 as Mul>::mul(copy _2, copy _2) -> [return: bb1, unwind continue];
    }

    bb1: {
        return;
    }
}

fn main() -> () {
```

*The first 40 of 123 lines of [06-mir-built.txt](../../research/a-program-composition/2026-12-07/layers/06-mir-built.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id rust-mir-built`

</details>

<details><summary><b>7. MIR, optimised and made monomorphic</b> - MIR after rustc's own passes - inlining, GVN, simplification, storage markers - then collected per concrete type (monomorphisation): the last form that is still Rust's.</summary>

*Made by:* `rustc -O -Z unpretty=mir`. *Defined in:* compiler/rustc_mir_transform (the passes), compiler/rustc_monomorphize (the instances to generate).

*Keeps:* Rust types, borrow-checked places, debug names. *Loses:* the calls it inlined, as calls. *Back up:* a readable program, not the one written.

```text
// WARNING: This output format is intended for human consumers only
// and is subject to change without notice. Knock yourself out.
// HINT: See also -Z dump-mir for MIR at specific points during compilation.
fn sum_of_squares(_1: &[u32]) -> u32 {
    debug xs => _1;
    let mut _0: u32;
    let mut _2: std::slice::Iter<'_, u32>;
    scope 1 (inlined core::slice::<impl [u32]>::iter) {
        scope 2 (inlined std::slice::Iter::<'_, u32>::new) {
            let _3: usize;
            let mut _5: std::ptr::NonNull<[u32]>;
            let mut _7: *mut u32;
            let mut _8: *mut u32;
            scope 3 {
                let _4: std::ptr::NonNull<u32>;
                scope 4 {
                    let _6: *const u32;
                    scope 5 {
                    }
                    scope 9 (inlined std::ptr::without_provenance::<u32>) {
                        scope 10 (inlined std::ptr::without_provenance_mut::<u32>) {
                        }
                    }
                    scope 11 (inlined NonNull::<u32>::as_ptr) {
                    }
                    scope 12 (inlined #[track_caller] std::ptr::mut_ptr::<impl *mut u32>::add) {
                    }
                }
                scope 6 (inlined NonNull::<[u32]>::from_ref) {
                    let mut _9: *const [u32];
                }
                scope 7 (inlined NonNull::<[u32]>::cast::<u32>) {
                    let mut _10: *mut u32;
                    let mut _11: *mut [u32];
                    scope 8 (inlined NonNull::<[u32]>::as_ptr) {
                    }
                }
            }
        }
    }
```

*The first 40 of 306 lines of [07-mir-optimised.txt](../../research/a-program-composition/2026-12-07/layers/07-mir-optimised.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id rust-mir-optimised`

</details>

<details><summary><b>8. LLVM IR, as rustc hands it over</b> - LLVM's language-neutral IR: functions of typed SSA values (i32, i64, ptr, vectors) in basic blocks, with attributes; rustc writes what Rust guarantees as attributes LLVM can use.</summary>

*Made by:* `rustc -O -C no-prepopulate-passes --emit=llvm-ir`. *Defined in:* compiler/rustc_codegen_ssa (backend-neutral), compiler/rustc_codegen_llvm (writes LLVM IR through LLVM's C++ API).

*Keeps:* the name, mangled (v0: _R...), and what references promise: noalias, nonnull, readonly, the length's range. *Loses:* Rust's types (u32 is i32, &[u32] is a pointer and a length), traits, generics, lifetimes, ownership. *Back up:* no.

```llvm
define internal noundef i32 @_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_(ptr noundef nonnull %self.0, ptr noundef %self.1, i32 noundef %init) unnamed_addr #2 personality ptr @rust_eh_personality !guid !16 {
start:
  %_32 = alloca [1 x i8], align 1
  %_31 = alloca [1 x i8], align 1
  %len = alloca [8 x i8], align 8
  %i = alloca [8 x i8], align 8
  %acc = alloca [4 x i8], align 4
  %_4 = alloca [1 x i8], align 1
  %_0 = alloca [4 x i8], align 4
  %f = alloca [0 x i8], align 1
  call void @llvm.lifetime.start.p0(ptr %_4)
  br label %bb2

bb2:                                              ; preds = %start
  %0 = icmp ne ptr %self.1, null
  call void @llvm.assume(i1 %0)
  %1 = icmp ne ptr %self.0, null
  call void @llvm.assume(i1 %1)
  %2 = icmp ne ptr %self.1, null
  call void @llvm.assume(i1 %2)
  %3 = icmp eq ptr %self.0, %self.1
  %4 = zext i1 %3 to i8
  store i8 %4, ptr %_4, align 1
  br label %bb3

bb3:                                              ; preds = %bb2
  %5 = load i8, ptr %_4, align 1, !range !17, !noundef !12
  %6 = trunc nuw i8 %5 to i1
  br i1 %6, label %bb4, label %bb5

bb5:                                              ; preds = %bb3
  call void @llvm.lifetime.end.p0(ptr %_4)
  call void @llvm.lifetime.start.p0(ptr %acc)
  store i8 0, ptr %_32, align 1
  store i8 1, ptr %_31, align 1
  store i32 %init, ptr %acc, align 4
  store i64 0, ptr %i, align 8
  br label %bb7

bb4:                                              ; preds = %bb3
```

*The first 40 of 204 lines of [08-llvm-ir-before-passes.ll](../../research/a-program-composition/2026-12-07/layers/08-llvm-ir-before-passes.ll).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id llvm-ir-unoptimised`

</details>

<details><summary><b>9. LLVM optimisation passes</b> - The middle end shared by every LLVM language: a fixed pipeline of passes, each rewriting the IR - inline, simplify, combine, vectorise.</summary>

*Made by:* `inside rustc at -O; shown by opt -passes='default<O3>' -debug-pass-manager / -print-changed=quiet`. *Defined in:* llvm/lib/Passes/PassBuilderPipelines.cpp (the pipeline), llvm/lib/Transforms (the passes; LoopVectorize in Transforms/Vectorize).

*Keeps:* the function's meaning under LLVM's rules. *Loses:* the loop as written; iterator and closure are gone. *Back up:* no.

```text
     31 PostOrderFunctionAttrsPass
     22 SimplifyCFGPass
     21 InstCombinePass
     14 TailCallElimPass
     14 InlinerPass
     14 EarlyCSEPass
     13 SROAPass
     10 ArgumentPromotionPass
      8 LCSSAPass
      7 LoopSimplifyPass
      6 JumpThreadingPass
      2 GVNPass
      2 GlobalOptPass
      1 SLPVectorizerPass
      1 ReassociatePass
      1 MergedLoadStoreMotionPass
      1 LowerExpectIntrinsicPass
      1 LoopVectorizePass
      1 LoopUnrollPass
      1 LoopLoadEliminationPass
      1 IPSCCPPass
      1 InstSimplifyPass
      1 InferFunctionAttrsPass
      1 IndVarSimplifyPass
      1 CorrelatedValuePropagationPass
```

*The first 25 of 25 lines of [09-llvm-passes-that-changed-it.txt](../../research/a-program-composition/2026-12-07/layers/09-llvm-passes-that-changed-it.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id llvm-passes`

</details>

<details><summary><b>10. LLVM IR, optimised</b> - The IR the backend receives; for this function it is the same shape clang makes from the same loop in C.</summary>

*Made by:* `rustc -O --emit=llvm-ir`. *Defined in:* llvm/include/llvm/IR (the IR), llvm/lib/Bitcode (its binary form).

*Keeps:* the mangled name, the arithmetic. *Loses:* any sign of Rust: the C version's IR has the same vector loop. *Back up:* no.

```llvm
define internal fastcc noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 captures(none) %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1) unnamed_addr #3 personality ptr @rust_eh_personality !guid !16 {
start:
  %0 = icmp eq i64 %xs.1, 0
  br i1 %0, label %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit, label %bb8.i.preheader

bb8.i.preheader:                                  ; preds = %start
  %min.iters.check = icmp samesign ult i64 %xs.1, 8
  br i1 %min.iters.check, label %bb8.i.preheader3, label %vector.ph

vector.ph:                                        ; preds = %bb8.i.preheader
  %n.vec = and i64 %xs.1, 2305843009213693944
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.phi = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %5, %vector.body ]
  %vec.phi1 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %6, %vector.body ]
  %1 = getelementptr inbounds nuw [4 x i8], ptr %xs.0, i64 %index
  %2 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %wide.load = load <4 x i32>, ptr %1, align 4
  %wide.load2 = load <4 x i32>, ptr %2, align 4
  %3 = mul <4 x i32> %wide.load, %wide.load
  %4 = mul <4 x i32> %wide.load2, %wide.load2
  %5 = add <4 x i32> %3, %vec.phi
  %6 = add <4 x i32> %4, %vec.phi1
  %index.next = add nuw i64 %index, 8
  %7 = icmp eq i64 %index.next, %n.vec
  br i1 %7, label %middle.block, label %vector.body, !llvm.loop !17

middle.block:                                     ; preds = %vector.body
  %bin.rdx = add <4 x i32> %6, %5
  %8 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %bin.rdx)
  %cmp.n = icmp eq i64 %xs.1, %n.vec
  br i1 %cmp.n, label %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit, label %bb8.i.preheader3

bb8.i.preheader3:                                 ; preds = %bb8.i.preheader, %middle.block
  %i.sroa.0.0.i.ph = phi i64 [ 0, %bb8.i.preheader ], [ %n.vec, %middle.block ]
  %acc.sroa.0.0.i.ph = phi i32 [ 0, %bb8.i.preheader ], [ %8, %middle.block ]
  br label %bb8.i

```

*The first 40 of 55 lines of [10-llvm-ir-optimised.ll](../../research/a-program-composition/2026-12-07/layers/10-llvm-ir-optimised.ll).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id llvm-ir-optimised`

</details>

<details><summary><b>11. GlobalISel (generic machine IR)</b> - LLVM's newer instruction selector: the whole function in generic machine instructions with sized types, legalised, given register banks, then selected - default on AArch64 at -O0, an option on x86.</summary>

*Made by:* `llc -O2 -global-isel -stop-after=irtranslator | legalizer | regbankselect | instruction-select`. *Defined in:* llvm/lib/CodeGen/GlobalISel (IRTranslator, Legalizer, RegBankSelect, InstructionSelect), llvm/lib/Target/X86/GISel.

*Keeps:* operations and sizes; IR value names as comments. *Loses:* IR types beyond their size. *Back up:* no.

```text
--- |
  ; ModuleID = 'f.ll'
  source_filename = "sum.25ce886d3ed63804-cgu.0"
  target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
  target triple = "x86_64-pc-linux-gnu"
  
  ; Function Attrs: nofree noinline norecurse nosync nounwind nonlazybind memory(argmem: read) uwtable
  define hidden fastcc noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 captures(none) %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1) unnamed_addr #0 personality ptr @rust_eh_personality !guid !5 {
  start:
    %0 = icmp eq i64 %xs.1, 0
    br i1 %0, label %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit, label %bb8.i.preheader
  
  bb8.i.preheader:                                  ; preds = %start
    %min.iters.check = icmp samesign ult i64 %xs.1, 8
    br i1 %min.iters.check, label %bb8.i.preheader3, label %vector.ph
  
  vector.ph:                                        ; preds = %bb8.i.preheader
    %n.vec = and i64 %xs.1, 2305843009213693944
    %1 = lshr i64 %xs.1, 3
    %2 = shl nuw nsw i64 %1, 5
    br label %vector.body
  
  vector.body:                                      ; preds = %vector.body, %vector.ph
    %lsr.iv = phi i64 [ %lsr.iv.next, %vector.body ], [ 0, %vector.ph ]
    %vec.phi = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %5, %vector.body ]
    %vec.phi1 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %6, %vector.body ]
    %sunkaddr = getelementptr i8, ptr %xs.0, i64 %lsr.iv
    %wide.load = load <4 x i32>, ptr %sunkaddr, align 4
    %sunkaddr7 = getelementptr i8, ptr %xs.0, i64 %lsr.iv
    %sunkaddr8 = getelementptr i8, ptr %sunkaddr7, i64 16
    %wide.load2 = load <4 x i32>, ptr %sunkaddr8, align 4
    %3 = mul <4 x i32> %wide.load, %wide.load
    %4 = mul <4 x i32> %wide.load2, %wide.load2
    %5 = add <4 x i32> %3, %vec.phi
    %6 = add <4 x i32> %4, %vec.phi1
    %lsr.iv.next = add nuw nsw i64 %lsr.iv, 32
    %7 = icmp eq i64 %2, %lsr.iv.next
    br i1 %7, label %middle.block, label %vector.body, !llvm.loop !6
  
  middle.block:                                     ; preds = %vector.body
```

*The first 40 of 304 lines of [11-globalisel-irtranslator.mir](../../research/a-program-composition/2026-12-07/layers/11-globalisel-irtranslator.mir).* *Seen on:* LLVM 23.1.5 llc on grig, 2026-12-07. Ask: `tad q row --id llvm-globalisel`

</details>

<details><summary><b>12. SelectionDAG to machine instructions</b> - x86's default selector: each block becomes a graph of operations, legalised for the target, combined, and matched against the target's TableGen patterns, giving machine instructions on virtual registers.</summary>

*Made by:* `llc -O2 -stop-after=finalize-isel; the DAG itself prints only on an LLVM built with assertions (-debug-only=isel), which this llc refuses`. *Defined in:* llvm/lib/CodeGen/SelectionDAG, llvm/lib/Target/X86/X86ISelLowering.cpp and X86ISelDAGToDAG.cpp, llvm/lib/Target/X86/X86InstrInfo.td (TableGen patterns).

*Keeps:* operations, target opcodes. *Loses:* target independence. *Back up:* no.

```text
--- |
  ; ModuleID = 'f.ll'
  source_filename = "sum.25ce886d3ed63804-cgu.0"
  target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
  target triple = "x86_64-pc-linux-gnu"
  
  ; Function Attrs: nofree noinline norecurse nosync nounwind nonlazybind memory(argmem: read) uwtable
  define hidden fastcc noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 captures(none) %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1) unnamed_addr #0 personality ptr @rust_eh_personality !guid !5 {
  start:
    %0 = icmp eq i64 %xs.1, 0
    br i1 %0, label %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit, label %bb8.i.preheader
  
  bb8.i.preheader:                                  ; preds = %start
    %min.iters.check = icmp samesign ult i64 %xs.1, 8
    br i1 %min.iters.check, label %bb8.i.preheader3, label %vector.ph
  
  vector.ph:                                        ; preds = %bb8.i.preheader
    %n.vec = and i64 %xs.1, 2305843009213693944
    %1 = lshr i64 %xs.1, 3
    %2 = shl nuw nsw i64 %1, 5
    br label %vector.body
  
  vector.body:                                      ; preds = %vector.body, %vector.ph
    %lsr.iv = phi i64 [ %lsr.iv.next, %vector.body ], [ 0, %vector.ph ]
    %vec.phi = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %5, %vector.body ]
    %vec.phi1 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %6, %vector.body ]
    %sunkaddr = getelementptr i8, ptr %xs.0, i64 %lsr.iv
    %wide.load = load <4 x i32>, ptr %sunkaddr, align 4
    %sunkaddr7 = getelementptr i8, ptr %xs.0, i64 %lsr.iv
    %sunkaddr8 = getelementptr i8, ptr %sunkaddr7, i64 16
    %wide.load2 = load <4 x i32>, ptr %sunkaddr8, align 4
    %3 = mul <4 x i32> %wide.load, %wide.load
    %4 = mul <4 x i32> %wide.load2, %wide.load2
    %5 = add <4 x i32> %3, %vec.phi
    %6 = add <4 x i32> %4, %vec.phi1
    %lsr.iv.next = add nuw nsw i64 %lsr.iv, 32
    %7 = icmp eq i64 %2, %lsr.iv.next
    br i1 %7, label %middle.block, label %vector.body, !llvm.loop !6
  
  middle.block:                                     ; preds = %vector.body
```

*The first 40 of 299 lines of [12-machineinstr-after-selectiondag.mir](../../research/a-program-composition/2026-12-07/layers/12-machineinstr-after-selectiondag.mir).* *Seen on:* LLVM 23.1.5 llc on grig, 2026-12-07. Ask: `tad q row --id llvm-selectiondag`

</details>

<details><summary><b>13. MachineInstr after register allocation</b> - The machine instructions after the machine passes - scheduling, coalescing, greedy register allocation, prologue and epilogue: physical registers, no SSA.</summary>

*Made by:* `llc -O2 -stop-after=virtregrewriter; -debug-pass=Structure lists the passes`. *Defined in:* llvm/lib/CodeGen (RegAllocGreedy.cpp, MachineScheduler.cpp, PrologEpilogInserter.cpp ...), llvm/lib/Target/X86.

*Keeps:* instructions, block layout. *Loses:* virtual values: one register now holds many. *Back up:* no.

```text
--- |
  ; ModuleID = 'f.ll'
  source_filename = "sum.25ce886d3ed63804-cgu.0"
  target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
  target triple = "x86_64-pc-linux-gnu"
  
  ; Function Attrs: nofree noinline norecurse nosync nounwind nonlazybind memory(argmem: read) uwtable
  define hidden fastcc noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 captures(none) %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1) unnamed_addr #0 personality ptr @rust_eh_personality !guid !5 {
  start:
    %0 = icmp eq i64 %xs.1, 0
    br i1 %0, label %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit, label %bb8.i.preheader
  
  bb8.i.preheader:                                  ; preds = %start
    %min.iters.check = icmp samesign ult i64 %xs.1, 8
    br i1 %min.iters.check, label %bb8.i.preheader3, label %vector.ph
  
  vector.ph:                                        ; preds = %bb8.i.preheader
    %n.vec = and i64 %xs.1, 2305843009213693944
    %1 = lshr i64 %xs.1, 3
    %2 = shl nuw nsw i64 %1, 5
    br label %vector.body
  
  vector.body:                                      ; preds = %vector.body, %vector.ph
    %lsr.iv = phi i64 [ %lsr.iv.next, %vector.body ], [ 0, %vector.ph ]
    %vec.phi = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %5, %vector.body ]
    %vec.phi1 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %6, %vector.body ]
    %sunkaddr = getelementptr i8, ptr %xs.0, i64 %lsr.iv
    %wide.load = load <4 x i32>, ptr %sunkaddr, align 4
    %sunkaddr7 = getelementptr i8, ptr %xs.0, i64 %lsr.iv
    %sunkaddr8 = getelementptr i8, ptr %sunkaddr7, i64 16
    %wide.load2 = load <4 x i32>, ptr %sunkaddr8, align 4
    %3 = mul <4 x i32> %wide.load, %wide.load
    %4 = mul <4 x i32> %wide.load2, %wide.load2
    %5 = add <4 x i32> %3, %vec.phi
    %6 = add <4 x i32> %4, %vec.phi1
    %lsr.iv.next = add nuw nsw i64 %lsr.iv, 32
    %7 = icmp eq i64 %2, %lsr.iv.next
    br i1 %7, label %middle.block, label %vector.body, !llvm.loop !6
  
  middle.block:                                     ; preds = %vector.body
```

*The first 40 of 253 lines of [13-machineinstr-after-regalloc.mir](../../research/a-program-composition/2026-12-07/layers/13-machineinstr-after-regalloc.mir).* *Seen on:* LLVM 23.1.5 llc on grig, 2026-12-07. Ask: `tad q row --id llvm-machineinstr`

</details>

<details><summary><b>14. MC: instructions as bytes</b> - The machine-code layer: each instruction an opcode with operands (MCInst), encoded to its bytes, or printed as assembly.</summary>

*Made by:* `llc -O2 -asm-show-inst -show-mc-encoding; rustc --emit=asm (research/a-program-composition/2026-12-07/layers/15-assembly.s)`. *Defined in:* llvm/lib/MC, llvm/lib/Target/X86/MCTargetDesc (X86MCCodeEmitter.cpp), llvm/lib/Target/X86/X86AsmPrinter.cpp.

*Keeps:* every instruction exactly; labels and symbol names. *Loses:* structure: blocks are now addresses. *Back up:* a readable program, not the one written.

```asm
.LBB0_4:                                # %bb8.i
	movl	(%rdi,%rcx,4), %edx             # encoding: [0x8b,0x14,0x8f]
                                        # <MCInst #2587 MOV32rm
                                        #  <MCOperand Reg:EDX>
                                        #  <MCOperand Reg:RDI>
                                        #  <MCOperand Imm:4>
                                        #  <MCOperand Reg:RCX>
                                        #  <MCOperand Imm:0>
                                        #  <MCOperand Reg:>>
	imull	%edx, %edx                      # encoding: [0x0f,0xaf,0xd2]
                                        # <MCInst #1837 IMUL32rr
                                        #  <MCOperand Reg:EDX>
                                        #  <MCOperand Reg:EDX>
                                        #  <MCOperand Reg:EDX>>
	addl	%edx, %eax                      # encoding: [0x01,0xd0]
                                        # <MCInst #643 ADD32rr
                                        #  <MCOperand Reg:EAX>
                                        #  <MCOperand Reg:EAX>
                                        #  <MCOperand Reg:EDX>>
	incq	%rcx                            # encoding: [0x48,0xff,0xc1]
                                        # <MCInst #1927 INC64r
                                        #  <MCOperand Reg:RCX>
                                        #  <MCOperand Reg:RCX>>
.LBB0_8:                                # %bb8.i
	cmpq	%rcx, %rsi                      # encoding: [0x48,0x39,0xce]
                                        # <MCInst #1335 CMP64rr
                                        #  <MCOperand Reg:RSI>
                                        #  <MCOperand Reg:RCX>>
	jne	.LBB0_4                         # encoding: [0x75,A]
                                        #   fixup A - offset: 1, value: .LBB0_4, kind: FK_PCRel_1
                                        # <MCInst #2000 JCC_1
                                        #  <MCOperand Expr:.LBB0_4>
                                        #  <MCOperand Imm:5>>
# %bb.9:                                # %_RINvXs2J_NtNtCseom6HVdvq1d_4core5slice4iterINtB7_4ItermENtNtNtNtBb_4iter6traits8iterator8Iterator4foldmNCINvNtNtBY_8adapters3map8map_foldRmmmNCNvCs3ffa20hPz6a_3sum14sum_of_squares0NCINvXsy_NtBW_5accummNtB31_3Sum3sumINtB1I_3MapBF_B2f_EE0E0EB2j_.exit
	retq                                    # encoding: [0xc3]
```

*The first 35 of 35 lines of [14-mc-inst-encoding.s](../../research/a-program-composition/2026-12-07/layers/14-mc-inst-encoding.s).* *Seen on:* LLVM 23.1.5 on grig, 2026-12-07. Ask: `tad q row --id llvm-mc`

</details>

<details><summary><b>15. Object file</b> - A relocatable ELF file: machine code in sections (one per function here), a symbol table, and relocations - holes the linker fills with addresses it alone knows.</summary>

*Made by:* `rustc --emit=obj; shown by readelf -S -r, objdump -dr`. *Defined in:* llvm/lib/MC/ELFObjectWriter.cpp; the ELF format (System V gABI, x86-64 psABI).

*Keeps:* symbols (mangled names), code, data. *Loses:* everything above the instruction. *Back up:* a readable program, not the one written.

```text
There are 27 section headers, starting at offset 0xd30:

Section Headers:
  [Nr] Name              Type            Address          Off    Size   ES Flg Lk Inf Al
  [ 0]                   NULL            0000000000000000 000000 000000 00      0   0  0
  [ 1] .strtab           STRTAB          0000000000000000 000910 00041e 00      0   0  1
  [ 2] .text             PROGBITS        0000000000000000 000040 000000 00  AX  0   0  4
  [ 3] .text._RINvNtCs3v1L0gP5ODY_3std2rt10lang_startuECs3ffa20hPz6a_3sum PROGBITS        0000000000000000 000040 000020 00  AX  0   0 16
  [ 4] .rela.text._RINvNtCs3v1L0gP5ODY_3std2rt10lang_startuECs3ffa20hPz6a_3sum RELA            0000000000000000 000670 000030 18   I 26   3  8
  [ 5] .text._RINvNtNtCs3v1L0gP5ODY_3std3sys9backtrace28___rust_begin_short_backtraceFEuuECs3ffa20hPz6a_3sum PROGBITS        0000000000000000 000060 000005 00  AX  0   0  8
  [ 6] .text._RNCINvNtCs3v1L0gP5ODY_3std2rt10lang_startuE0Cs3ffa20hPz6a_3sum PROGBITS        0000000000000000 000070 00000d 00  AX  0   0 16
  [ 7] .rela.text._RNCINvNtCs3v1L0gP5ODY_3std2rt10lang_startuE0Cs3ffa20hPz6a_3sum RELA            0000000000000000 0006a0 000018 18   I 26   6  8
  [ 8] .text._RNSNvYNCINvNtCs3v1L0gP5ODY_3std2rt10lang_startuE0INtNtNtCseom6HVdvq1d_4core3ops8function6FnOnceuE9call_once6vtableCs3ffa20hPz6a_3sum PROGBITS        0000000000000000 000080 00000d 00  AX  0   0 16
  [ 9] .rela.text._RNSNvYNCINvNtCs3v1L0gP5ODY_3std2rt10lang_startuE0INtNtNtCseom6HVdvq1d_4core3ops8function6FnOnceuE9call_once6vtableCs3ffa20hPz6a_3sum RELA            0000000000000000 0006b8 000018 18   I 26   8  8
  [10] .text._RNvCs3ffa20hPz6a_3sum14sum_of_squares PROGBITS        0000000000000000 000090 0000bf 00  AX  0   0 16
  [11] .rodata.cst16     PROGBITS        0000000000000000 000150 000010 10  AM  0   0 16
  [12] .text._RNvCs3ffa20hPz6a_3sum4main PROGBITS        0000000000000000 000160 000098 00  AX  0   0 16
  [13] .rela.text._RNvCs3ffa20hPz6a_3sum4main RELA            0000000000000000 0006d0 0000c0 18   I 26  12  8
  [14] .gcc_except_table._RNvCs3ffa20hPz6a_3sum4main PROGBITS        0000000000000000 0001f8 00000c 00   A  0   0  4
  [15] .text.main        PROGBITS        0000000000000000 000210 000027 00  AX  0   0 16
  [16] .rela.text.main   RELA            0000000000000000 000790 000048 18   I 26  15  8
  [17] .data.rel.ro..Lvtable.0 PROGBITS        0000000000000000 000238 000030 00  WA  0   0  8
  [18] .rela.data.rel.ro..Lvtable.0 RELA            0000000000000000 0007d8 000048 18   I 26  17  8
  [19] .group            GROUP           0000000000000000 0003a8 00000c 04     26  27  4
  [20] .data.DW.ref.rust_eh_personality PROGBITS        0000000000000000 000268 000008 00 WAG  0   0  8
  [21] .rela.data.DW.ref.rust_eh_personality RELA            0000000000000000 000820 000018 18   G 26  20  8
  [22] .comment          PROGBITS        0000000000000000 000270 00004c 01  MS  0   0  1
  [23] .note.GNU-stack   PROGBITS        0000000000000000 0002bc 000000 00      0   0  1
  [24] .eh_frame         X86_64_UNWIND   0000000000000000 0002c0 0000e8 00   A  0   0  8
  [25] .rela.eh_frame    RELA            0000000000000000 000838 0000d8 18   I 26  24  8
  [26] .symtab           SYMTAB          0000000000000000 0003b8 0002b8 18      1  17  8
Key to Flags:
  W (write), A (alloc), X (execute), M (merge), S (strings), I (info),
  L (link order), O (extra OS processing required), G (group), T (TLS),
  C (compressed), x (unknown), o (OS specific), E (exclude),
  D (mbind), l (large), p (processor specific)


Relocation section '.rela.text._RINvNtCs3v1L0gP5ODY_3std2rt10lang_startuECs3ffa20hPz6a_3sum' at offset 0x670 contains 2 entries:
    Offset             Info             Type               Symbol's Value  Symbol's Name + Addend
```

*The first 40 of 131 lines of [16-object-file.txt](../../research/a-program-composition/2026-12-07/layers/16-object-file.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id elf-object`

</details>

<details><summary><b>16. Linking</b> - The objects of the program and of std joined into one file: symbols resolved, sections merged, relocations filled; for a dynamic executable, what is left for the loader is listed.</summary>

*Made by:* `rustc's driver calls cc; shown by rustc --print link-args`. *Defined in:* compiler/rustc_codegen_ssa/src/back/link.rs (builds the command), the system linker (GNU ld or lld through cc).

*Keeps:* symbols (unless stripped: -C strip=symbols took the file from 438,600 to 334,000 bytes and left no names). *Loses:* the boundaries between crates. *Back up:* a readable program, not the one written.

```text
LC_ALL="C"
PATH="/usr/lib/rustlib/x86_64-unknown-linux-gnu/bin:/home/mll/.local/bin:/home/mll/.cargo/bin:/home/mll/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/opt/cuda/bin:/usr/lib/jvm/default/bin:/usr/bin/site_perl:/usr/bin/vendor_perl:/usr/bin/core_perl:/home/mll/go/bin:/home/mll/bin:/home/mll/.claude/plugins/cache/ideal-agent/ideal-agent/0.3.94/bin:/home/mll/.claude/plugins/cache/rust-ide-one/rust-ide-one/828be441005b/bin"
VSLANG="1033"
"x86_64-linux-gnu-gcc"
"-m64"
"./rustchd3nGX/symbols.o"
"sum.sum.25ce886d3ed63804-cgu.0.rcgu.o"
"sum.4vr3qs89tv89ws25chnee0cqp.rcgu.o"
"-Wl,--as-needed"
"-Wl,-Bstatic"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libstd-99d07e5a334280a9.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libpanic_unwind-70f7d34cd4246854.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libobject-0678bcff6675e352.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libmemchr-2371659af2b0c821.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libaddr2line-cb112190b187536e.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libgimli-9a8ec5ebc1ab9b1e.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libcfg_if-ea1e7e339ea2ce5e.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/librustc_demangle-0a4ced16bebbcd05.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libstd_detect-2b674c2b2b866cdd.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libhashbrown-2caf74a40542e784.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/librustc_std_workspace_alloc-22a628233c8a79c6.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libminiz_oxide-8e43bb8fdd5f807f.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libadler2-0e801d1c3292b356.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libunwind-ec105fdbc2c13be6.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/liblibc-9351a4946c9787fe.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/librustc_std_workspace_core-c7a745990973f690.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/liballoc-d42590b61a2f9035.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libcore-f074ee329d89b83a.rlib"
"/usr/lib/rustlib/x86_64-unknown-linux-gnu/lib/libcompiler_builtins-c569b2f683f1eac9.rlib"
"-Wl,-Bdynamic"
"-lgcc_s"
"-lutil"
"-lrt"
"-lpthread"
"-lm"
"-ldl"
"-lc"
"-L"
"./rustchd3nGX/raw-dylibs"
"-fuse-ld=lld"
```

*The first 40 of 51 lines of [17-link-command.txt](../../research/a-program-composition/2026-12-07/layers/17-link-command.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id link`

</details>

<details><summary><b>17. ELF executable</b> - The program as a file the kernel can run: a header, program headers that say what to map where, the interpreter to start, the libraries it needs.</summary>

*Made by:* `the linker; shown by readelf -h -l -d, ldd`. *Defined in:* the System V ABI and its x86-64 supplement; produced by the linker.

*Keeps:* code, data, symbols, unwind tables (.eh_frame). *Loses:* nothing more than the object files lost. *Back up:* a readable program, not the one written.

```text
ELF Header:
  Magic:   7f 45 4c 46 02 01 01 00 00 00 00 00 00 00 00 00 
  Class:                             ELF64
  Data:                              2's complement, little endian
  Version:                           1 (current)
  OS/ABI:                            UNIX - System V
  ABI Version:                       0
  Type:                              DYN (Position-Independent Executable file)
  Machine:                           Advanced Micro Devices X86-64
  Version:                           0x1
  Entry point address:               0x14650
  Start of program headers:          64 (bytes into file)
  Start of section headers:          436360 (bytes into file)
  Flags:                             0x0
  Size of this header:               64 (bytes)
  Size of program headers:           56 (bytes)
  Number of program headers:         12
  Size of section headers:           64 (bytes)
  Number of section headers:         35
  Section header string table index: 33

Elf file type is DYN (Position-Independent Executable file)
Entry point 0x14650
There are 12 program headers, starting at offset 64

Program Headers:
  Type           Offset   VirtAddr           PhysAddr           FileSiz  MemSiz   Flg Align
  PHDR           0x000040 0x0000000000000040 0x0000000000000040 0x0002a0 0x0002a0 R   0x8
  INTERP         0x0002e0 0x00000000000002e0 0x00000000000002e0 0x00001c 0x00001c R   0x1
      [Requesting program interpreter: /lib64/ld-linux-x86-64.so.2]
  LOAD           0x000000 0x0000000000000000 0x0000000000000000 0x013644 0x013644 R   0x1000
  LOAD           0x013650 0x0000000000014650 0x0000000000014650 0x03a8f0 0x03a8f0 R E 0x1000
  LOAD           0x04df40 0x000000000004ff40 0x000000000004ff40 0x002510 0x0030c0 RW  0x1000
  LOAD           0x050450 0x0000000000053450 0x0000000000053450 0x000a48 0x000b0a RW  0x1000
  TLS            0x04df40 0x000000000004ff40 0x000000000004ff40 0x000030 0x000050 R   0x8
  DYNAMIC        0x04f998 0x0000000000051998 0x0000000000051998 0x0001d0 0x0001d0 RW  0x8
  GNU_RELRO      0x04df40 0x000000000004ff40 0x000000000004ff40 0x002510 0x0030c0 R   0x1
  GNU_EH_FRAME   0x00cef8 0x000000000000cef8 0x000000000000cef8 0x001074 0x001074 R   0x4
  GNU_STACK      0x000000 0x0000000000000000 0x0000000000000000 0x000000 0x000000 RW  0
  NOTE           0x0002fc 0x00000000000002fc 0x00000000000002fc 0x000044 0x000044 R   0x4
```

*The first 40 of 91 lines of [18-elf.txt](../../research/a-program-composition/2026-12-07/layers/18-elf.txt).* *Seen on:* rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07. Ask: `tad q row --id elf-executable`

</details>

<details><summary><b>18. execve: the kernel maps the file</b> - The kernel reads the program headers, maps each LOAD segment with its rights, maps the interpreter, builds the stack - arguments, environment, the auxiliary vector - and jumps to the interpreter.</summary>

*Made by:* `execve(2); shown by LD_SHOW_AUXV=1 ./sum`. *Defined in:* linux fs/exec.c and fs/binfmt_elf.c.

*Keeps:* the file's segments, as pages. *Loses:* the file's sections (only segments are mapped). *Back up:* a readable program, not the one written.

```text
AT_SYSINFO_EHDR:      0x7f0cae999000
AT_MINSIGSTKSZ:       1776
AT_HWCAP:             0x178bfbff
AT_PAGESZ:            4096
AT_CLKTCK:            100
AT_PHDR:              0x55e43c7fa040
AT_PHENT:             56
AT_PHNUM:             12
AT_BASE:              0x7f0cae99b000
AT_FLAGS:             0x0
AT_ENTRY:             0x55e43c80e650
AT_UID:               1000
AT_EUID:              1000
AT_GID:               1000
AT_EGID:              1000
AT_SECURE:            0
AT_RANDOM:            0x7ffc3039bc59
AT_HWCAP2:            0x2
AT_EXECFN:            ./sum
AT_PLATFORM:          x86_64
AT_RSEQ_FEATURE_SIZE: 33
AT_RSEQ_ALIGN:        64

   1045672:	find library=libgcc_s.so.1 [0]; searching
   1045672:	 search cache=/etc/ld.so.cache
   1045672:	  trying file=/usr/lib/libgcc_s.so.1
   1045672:	
   1045672:	find library=libc.so.6 [0]; searching
   1045672:	 search cache=/etc/ld.so.cache
   1045672:	  trying file=/usr/lib/libc.so.6
   1045672:	
   1045672:	
   1045672:	calling init: /lib64/ld-linux-x86-64.so.2
   1045672:	
   1045672:	
   1045672:	calling init: /usr/lib/libc.so.6
   1045672:	
   1045672:	
   1045672:	calling init: /usr/lib/libgcc_s.so.1
   1045672:	
```

*The first 40 of 71 lines of [19-loader.txt](../../research/a-program-composition/2026-12-07/layers/19-loader.txt).* *Seen on:* Linux 7.3.7-cachyos on grig, 2026-12-07. Ask: `tad q row --id kernel-exec`

</details>

<details><summary><b>19. ld.so: libraries, relocations, start</b> - The dynamic loader finds the needed libraries, maps them, fills the remaining relocations, runs their initialisers, then enters the program: _start, __libc_start_main, C main, Rust's lang_start, sum::main.</summary>

*Made by:* `/lib64/ld-linux-x86-64.so.2; shown by LD_DEBUG=libs,statistics ./sum`. *Defined in:* glibc elf/rtld.c and elf/dl-*.c; Rust's std/src/rt.rs (lang_start).

*Keeps:* the program's code as mapped. *Loses:* nothing. *Back up:* a readable program, not the one written.

```text
AT_SYSINFO_EHDR:      0x7f0cae999000
AT_MINSIGSTKSZ:       1776
AT_HWCAP:             0x178bfbff
AT_PAGESZ:            4096
AT_CLKTCK:            100
AT_PHDR:              0x55e43c7fa040
AT_PHENT:             56
AT_PHNUM:             12
AT_BASE:              0x7f0cae99b000
AT_FLAGS:             0x0
AT_ENTRY:             0x55e43c80e650
AT_UID:               1000
AT_EUID:              1000
AT_GID:               1000
AT_EGID:              1000
AT_SECURE:            0
AT_RANDOM:            0x7ffc3039bc59
AT_HWCAP2:            0x2
AT_EXECFN:            ./sum
AT_PLATFORM:          x86_64
AT_RSEQ_FEATURE_SIZE: 33
AT_RSEQ_ALIGN:        64

   1045672:	find library=libgcc_s.so.1 [0]; searching
   1045672:	 search cache=/etc/ld.so.cache
   1045672:	  trying file=/usr/lib/libgcc_s.so.1
   1045672:	
   1045672:	find library=libc.so.6 [0]; searching
   1045672:	 search cache=/etc/ld.so.cache
   1045672:	  trying file=/usr/lib/libc.so.6
   1045672:	
   1045672:	
   1045672:	calling init: /lib64/ld-linux-x86-64.so.2
   1045672:	
   1045672:	
   1045672:	calling init: /usr/lib/libc.so.6
   1045672:	
   1045672:	
   1045672:	calling init: /usr/lib/libgcc_s.so.1
   1045672:	
```

*The first 40 of 71 lines of [19-loader.txt](../../research/a-program-composition/2026-12-07/layers/19-loader.txt).* *Seen on:* glibc on grig, 2026-12-07. Ask: `tad q row --id dynamic-loader`

</details>

<details><summary><b>20. The CPU runs the bytes</b> - The processor fetches the bytes at the instruction pointer, decodes and executes them; arguments arrive in registers by the System V calling convention.</summary>

*Made by:* `the CPU; shown by gdb -batch (break, info registers, x/16xb $pc, info proc mappings)`. *Defined in:* the x86-64 instruction set (AMD64 manuals); the process's mappings (r-xp of the file at 0x555555568000).

*Keeps:* only what runs. *Loses:* names, unless the symbol table stays. *Back up:* a readable program, not the one written.

```text

This GDB supports auto-downloading debuginfo from the following URLs:
Breakpoint 1 at 0x14780
[Thread debugging using libthread_db enabled]
Using host libthread_db library "/usr/lib/libthread_db.so.1".

Breakpoint 1, 0x0000555555568780 in sum::sum_of_squares ()
rdi            0x5555555a8d50      93824992578896
rsi            0x4                 4
rip            0x555555568780      0x555555568780 <sum::sum_of_squares>
0x5555555a8d50:	0x00000001	0x00000002	0x00000003	0x00000004
=> 0x555555568780 <_RNvCs3ffa20hPz6a_3sum14sum_of_squares>:	test   %rsi,%rsi
   0x555555568783 <_RNvCs3ffa20hPz6a_3sum14sum_of_squares+3>:	je     0x555555568794 <_RNvCs3ffa20hPz6a_3sum14sum_of_squares+20>
   0x555555568785 <_RNvCs3ffa20hPz6a_3sum14sum_of_squares+5>:	cmp    $0x8,%rsi
   0x555555568789 <_RNvCs3ffa20hPz6a_3sum14sum_of_squares+9>:	jae    0x555555568797 <_RNvCs3ffa20hPz6a_3sum14sum_of_squares+23>
   0x55555556878b <_RNvCs3ffa20hPz6a_3sum14sum_of_squares+11>:	xor    %ecx,%ecx
   0x55555556878d <_RNvCs3ffa20hPz6a_3sum14sum_of_squares+13>:	xor    %eax,%eax
0x555555568780 <_RNvCs3ffa20hPz6a_3sum14sum_of_squares>:	0x48	0x85	0xf6	0x74	0x0f	0x48	0x83	0xfe
0x555555568788 <_RNvCs3ffa20hPz6a_3sum14sum_of_squares+8>:	0x08	0x73	0x0c	0x31	0xc9	0x31	0xc0	0xe9
process 1045789
Mapped address spaces:

Start Addr         End Addr           Size               Offset             Perms File 
0x0000555555554000 0x0000555555568000 0x14000            0x0                r--p  ./sum 
0x0000555555568000 0x00005555555a3000 0x3b000            0x13000            r-xp  ./sum 
0x00005555555a3000 0x00005555555a7000 0x4000             0x4d000            r--p  ./sum 
0x00005555555a7000 0x00005555555a8000 0x1000             0x50000            rw-p  ./sum 
0x00005555555a8000 0x00005555555c9000 0x21000            0x0                rw-p  [heap] 
0x00007ffff7c00000 0x00007ffff7c24000 0x24000            0x0                r--p  /usr/lib/libc.so.6 
0x00007ffff7c24000 0x00007ffff7dd3000 0x1af000           0x24000            r-xp  /usr/lib/libc.so.6 
0x00007ffff7dd3000 0x00007ffff7e4c000 0x79000            0x1d3000           r--p  /usr/lib/libc.so.6 
0x00007ffff7e4c000 0x00007ffff7e50000 0x4000             0x24b000           r--p  /usr/lib/libc.so.6 
0x00007ffff7e50000 0x00007ffff7e52000 0x2000             0x24f000           rw-p  /usr/lib/libc.so.6 
0x00007ffff7e52000 0x00007ffff7e5a000 0x8000             0x0                rw-p   
0x00007ffff7f36000 0x00007ffff7f37000 0x1000             0x0                ---p   
0x00007ffff7f37000 0x00007ffff7f39000 0x2000             0x0                rw-p   
0x00007ffff7f39000 0x00007ffff7f3c000 0x3000             0x0                rw-p   
0x00007ffff7f3c000 0x00007ffff7f40000 0x4000             0x0                r--p  /usr/lib/libgcc_s.so.1 
0x00007ffff7f40000 0x00007ffff7f6c000 0x2c000            0x4000             r-xp  /usr/lib/libgcc_s.so.1 
0x00007ffff7f6c000 0x00007ffff7f70000 0x4000             0x30000            r--p  /usr/lib/libgcc_s.so.1 
```

*The first 40 of 55 lines of [20-cpu-gdb.txt](../../research/a-program-composition/2026-12-07/layers/20-cpu-gdb.txt).* *Seen on:* AMD znver2 on grig, 2026-12-07. Ask: `tad q row --id cpu`

</details>

## 3. The other backends

rustc's back end is a seam: after monomorphic MIR, `rustc_codegen_ssa` hands the program to a backend crate. LLVM is the default; two others exist.

| Backend | What it does | Defined in | Made by | Gains, loses | Seen |
|---|---|---|---|---|---|
| **Cranelift: CLIF to machine code** | Rust's other backend: monomorphic MIR into Cranelift's IR (CLIF), optimised by an e-graph, lowered by ISLE rules into VCode, registers by regalloc2, then machine code - built for compile speed, not peak code. | compiler/rustc_codegen_cranelift; wasmtime's cranelift/codegen (ISLE rules in .isle files), regalloc2 | `rustc -Z codegen-backend=cranelift (nightly)` | the deeper optimisations (no loop vectoriser); debug info was missing in 2025H2 | tried 2026-12-07 on grig: error: failed to find a codegen-backends folder |
| **GCC: libgccjit to GIMPLE and RTL** | Rust through GCC's backend: monomorphic MIR handed to libgccjit, which builds GCC's GIMPLE, optimises it, lowers to RTL and assembly - to reach the targets LLVM lacks. | compiler/rustc_codegen_gcc; GCC's gcc/jit, GIMPLE and RTL passes | `rustc -Z codegen-backend=gcc with a libgccjit built for it` | nothing known beyond LLVM's; experimental | tried 2026-12-07 on grig: no libgccjit installed |

## 4. The same function in C and in Go

The same loop written in C (clang -O2) and in Go (go build), on the same machine the same day. C goes through LLVM like Rust; Go has its own compiler all the way down.

```mermaid
flowchart LR
    rs["Rust<br/>sum.rs"] --> mir["HIR, THIR, MIR"] --> ir[("LLVM IR<br/>mul &lt;4 x i32&gt;<br/>vector.reduce.add")]
    c["C<br/>sum.c"] --> cast["Clang AST"] --> ir
    ir --> x86a["x86: pmuludq, paddd<br/>4 numbers per step"]
    go["Go<br/>sum.go"] --> gossa["types2, IR,<br/>SSA: 26 phases"] --> x86b["x86: imull<br/>1 number per step"]
    classDef shared fill:#dcfce7,stroke:#15803d,color:#111827
    class ir shared
```

*What to see: from LLVM IR down, nothing tells the Rust from the C - the shared structure of the thesis, measured. Go never joins it, and does not vectorise the loop.*

<details><summary>C's LLVM IR, beside Rust's in layer 10</summary>

```llvm
define dso_local i32 @sum_of_squares(ptr nofree noundef readonly captures(none) %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = icmp eq i64 %1, 0
  br i1 %3, label %29, label %4

4:                                                ; preds = %2
  %5 = icmp ult i64 %1, 8
  br i1 %5, label %26, label %6

6:                                                ; preds = %4
  %7 = and i64 %1, -8
  br label %8

8:                                                ; preds = %8, %6
  %9 = phi i64 [ 0, %6 ], [ %20, %8 ]
  %10 = phi <4 x i32> [ zeroinitializer, %6 ], [ %18, %8 ]
  %11 = phi <4 x i32> [ zeroinitializer, %6 ], [ %19, %8 ]
  %12 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %9
  %13 = getelementptr inbounds nuw i8, ptr %12, i64 16
  %14 = load <4 x i32>, ptr %12, align 4, !tbaa !9
  %15 = load <4 x i32>, ptr %13, align 4, !tbaa !9
  %16 = mul <4 x i32> %14, %14
  %17 = mul <4 x i32> %15, %15
  %18 = add <4 x i32> %16, %10
  %19 = add <4 x i32> %17, %11
  %20 = add nuw i64 %9, 8
  %21 = icmp eq i64 %20, %7
  br i1 %21, label %22, label %8, !llvm.loop !10

22:                                               ; preds = %8
  %23 = add <4 x i32> %19, %18
  %24 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %23)
  %25 = icmp eq i64 %1, %7
  br i1 %25, label %29, label %26

26:                                               ; preds = %4, %22
  %27 = phi i64 [ 0, %4 ], [ %7, %22 ]
  %28 = phi i32 [ 0, %4 ], [ %24, %22 ]
  br label %31

29:                                               ; preds = %31, %22, %2
  %30 = phi i32 [ 0, %2 ], [ %24, %22 ], [ %37, %31 ]
  ret i32 %30

31:                                               ; preds = %26, %31
  %32 = phi i64 [ %38, %31 ], [ %27, %26 ]
  %33 = phi i32 [ %37, %31 ], [ %28, %26 ]
  %34 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %32
  %35 = load i32, ptr %34, align 4, !tbaa !9
  %36 = mul i32 %35, %35
  %37 = add i32 %36, %33
  %38 = add nuw i64 %32, 1
  %39 = icmp eq i64 %38, %1
  br i1 %39, label %29, label %31, !llvm.loop !14
}
```

</details>

<details><summary>Go's machine code, from its own assembler</summary>

```text
main.sumOfSquares STEXT nosplit size=30 align=0x0 args=0x18 locals=0x0 funcid=0x0
	0x0000 00000 (./beside/sum.go:6)	TEXT	main.sumOfSquares(SB), NO
	0x0000 00000 (./beside/sum.go:6)	MOVQ	AX, main.xs+8(FP)
	0x0005 00005 (./beside/sum.go:8)	XORL	CX, CX
	0x0007 00007 (./beside/sum.go:8)	XORL	DX, DX
	0x0009 00009 (./beside/sum.go:8)	JMP	22
	0x000b 00011 (./beside/sum.go:8)	MOVL	(AX)(DX*4), SI
	0x000e 00014 (./beside/sum.go:9)	IMULL	SI, SI
	0x0011 00017 (./beside/sum.go:9)	ADDL	SI, CX
	0x0013 00019 (./beside/sum.go:8)	INCQ	DX
	0x0016 00022 (./beside/sum.go:8)	CMPQ	BX, DX
	0x0019 00025 (./beside/sum.go:8)	JGT	11
	0x001b 00027 (./beside/sum.go:11)	MOVL	CX, AX
	0x001d 00029 (./beside/sum.go:11)	RET
	0x0000 48 89 44 24 08 31 c9 31 d2 eb 0b 8b 34 90 0f af  H.D$.1.1....4...
	0x0010 f6 01 f1 48 ff c2 48 39 d3 7f f0 89 c8 c3        ...H..H9......
main.main STEXT size=82 align=0x0 args=0x0 locals=0x30 funcid=0x0
```

</details>

## 5. Languages by the layer where they join a shared one

Every language keeps its own front layers; the question is where it hands over, and to what. 19 languages and backends, each to the first layer it shares.

```mermaid
flowchart LR
    j_llvm_ir[("LLVM IR")]
    j_mlir[("MLIR, then LLVM IR")]
    j_gcc[("GCC: GENERIC and GIMPLE")]
    j_bytecode[("A VM's bytecode")]
    j_wasm[("WebAssembly")]
    j_none[("Its own backend")]
    clr["C#, F#, VB (CLR)"] --> j_bytecode
    jvm["Java, Kotlin, Scala, Clojure (JVM)"] --> j_bytecode
    gcc["GCC's languages (C, C++, Fortran, Ada, Go, D, Modula-2, Rust, COBOL)"] --> j_gcc
    gccrs["Rust in GCC (gccrs)"] --> j_gcc
    rust_gcc["Rust through GCC (rustc_codegen_gcc)"] --> j_gcc
    clang_c["C and C++ (Clang)"] --> j_llvm_ir
    julia["Julia"] --> j_llvm_ir
    kotlin_native["Kotlin/Native"] --> j_llvm_ir
    rust["Rust (rustc)"] --> j_llvm_ir
    swift["Swift"] --> j_llvm_ir
    zig["Zig"] --> j_llvm_ir
    flang["Fortran (Flang)"] --> j_mlir
    mlir["MLIR (the infrastructure)"] --> j_mlir
    ghc["Haskell (GHC)"] --> j_none
    go["Go (gc)"] --> j_none
    ocaml["OCaml"] --> j_none
    racket_cs["Racket CS (and every #lang over it: Typed Racket, Rhombus, Scribble, the teaching languages)"] --> j_none
    rust_cranelift["Rust through Cranelift"] --> j_none
    wasm["WebAssembly"] --> j_wasm
    j_mlir --> j_llvm_ir
    classDef join fill:#dcfce7,stroke:#15803d,color:#111827
    classDef own fill:#f3f4f6,stroke:#6b7280,color:#111827
    class j_bytecode,j_gcc,j_llvm_ir,j_mlir,j_wasm join
    class j_none own
```

*What to see: most compiled languages now meet at LLVM IR; the ones that stay out (Go, GHC, OCaml, Cranelift) do it for compile speed or for a runtime LLVM cannot express; and the newest arrivals (Flang, ClangIR) put a layer of their own on top, because LLVM IR alone lost what they needed.*

Ask: `tad q languages` (`--joins-at J`)

<details><summary><b>LLVM IR</b> (6) - the same typed SSA IR, the same passes and targets</summary>

| Language | Its own layers | Backends | Why | Gains | Loses | State |
|---|---|---|---|---|---|---|
| **C and C++ (Clang)** | tokens, Clang AST (typed), optionally CIR (an MLIR dialect) | LLVM | C was LLVM's first language; Clang and LLVM grew together | the same passes and targets; the C sum_of_squares gave the same vector IR as Rust's on 2026-12-07 | the jump from AST to LLVM IR is large, so C++ meaning (lifetimes, classes) is gone before any optimisation - why CIR is being built | CIR incubator frozen February 2026, work upstream, not default (seen 2026-12-07) |
| **Julia** | AST, lowered IR, typed SSA IR after inference | LLVM, as a JIT (ORC) | methods are compiled per concrete type signature at run time | speed near C for type-stable code | first-call latency; its GC fits LLVM poorly | stable (from the known record) |
| **Kotlin/Native** | K2 FIR, backend IR, lowerings | LLVM bitcode for Native; the same IR also feeds JVM, JS and Wasm backends | one front end for every target | one compiler for all platforms | its own GC and runtime on top of LLVM | stable (seen 2026-12-07) |
| **Rust (rustc)** | tokens, AST, expanded AST, HIR, THIR, MIR (built, optimised, monomorphic) | LLVM (default); Cranelift (nightly component); GCC through libgccjit (experimental) | optimisation depth and targets for free; Rust's own checks (borrows, traits) are done in its own layers first | LLVM's vectoriser and every LLVM target: sum_of_squares became a &lt;4 x i32> loop identical in shape to clang's | compile time spent in LLVM; what LLVM cannot say (ownership beyond noalias) is gone below MIR | rustc 1.100.1 with LLVM 23.1.5, run 2026-12-07 |
| **Swift** | AST, raw SIL, canonical SIL (ARC, ownership, definite initialisation) | LLVM | ARC, ownership and generic specialisation need a high-level SSA of their own before LLVM | language-level optimisation and diagnostics before LLVM | two optimisers; slow compiles (from the known record) | stable (from the known record) |
| **Zig** | AST, ZIR (untyped), AIR (typed, per function) | LLVM for release builds; its own x86_64 and aarch64 backends and linker; a C backend | leaving LLVM for compile speed and freedom from LLVM's release cycle; LLVM kept where optimisation matters | hello world 918 ms to 275 ms; the compiler builds in 20 s instead of 75 s; incremental builds | optimisation quality in its own backend | own x86_64 backend the debug default since 2025-06-08, not on Windows; aarch64 at 79% of tests (seen 2026-12-07) |

</details>

<details><summary><b>MLIR, then LLVM IR</b> (2) - a dialect of its own above LLVM IR - one IR is not enough</summary>

| Language | Its own layers | Backends | Why | Gains | Loses | State |
|---|---|---|---|---|---|---|
| **Fortran (Flang)** | parse tree, HLFIR, FIR (MLIR dialects), LLVM dialect | MLIR, then LLVM | Fortran's arrays need an IR that knows arrays; lowering at once loses them | array optimisations, OpenMP and OpenACC as dialects | many layers; build complexity | LLVM's default Fortran; the HLFIR transition done (seen 2026-12-07) |
| **MLIR (the infrastructure)** | many dialects - affine, linalg, scf, gpu, llvm - lowered step by step | LLVM IR, SPIR-V and others | one IR is not enough: each level needs its own operations, kept until they can be dropped safely | high meaning kept until lowering is safe; used by Flang, ClangIR, Mojo, Triton, IREE | dialects multiply; no stable format | active (from the known record) |

</details>

<details><summary><b>GCC: GENERIC and GIMPLE</b> (3) - GCC's middle and back end</summary>

| Language | Its own layers | Backends | Why | Gains | Loses | State |
|---|---|---|---|---|---|---|
| **GCC's languages (C, C++, Fortran, Ada, Go, D, Modula-2, Rust, COBOL)** | each front end's own trees, then GENERIC | GCC's middle end (GIMPLE) and back end (RTL) | one middle end for many languages, the oldest shared backend | many targets; gcobol joined in GCC 15 | GENERIC is shaped by C (from the known record) | GCC 16.1 released 2026-04-30 |
| **Rust in GCC (gccrs)** | AST, HIR, TyTy (types), then GENERIC | GCC | a second, independent Rust compiler; GCC-only platforms | a Rust without LLVM | cannot compile core yet; aims at Rust 1.49 parity | in GCC; August 2026 report still working toward core |
| **Rust through GCC (rustc_codegen_gcc)** | rustc's own, to MIR | GCC through libgccjit | reach the targets LLVM lacks | old and embedded architectures | little use yet; a patched libgccjit | experimental (July 2026) |

</details>

<details><summary><b>A VM's bytecode</b> (2) - JVM or CLR, then a JIT</summary>

| Language | Its own layers | Backends | Why | Gains | Loses | State |
|---|---|---|---|---|---|---|
| **C#, F#, VB (CLR)** | Roslyn trees (C#, VB) or F#'s own, then CIL | RyuJIT, NativeAOT, Mono | as the JVM | as the JVM | as the JVM | stable (from the known record) |
| **Java, Kotlin, Scala, Clojure (JVM)** | each compiler's own trees, then JVM bytecode | HotSpot C1 and C2, Graal, OpenJ9 | portable code; a JIT can speculate on the run's own profile | many languages on one VM, sharing its GC and JIT | warm-up; a GC always; the class model shapes every language | stable (from the known record) |

</details>

<details><summary><b>WebAssembly</b> (1) - a portable format, then an engine</summary>

| Language | Its own layers | Backends | Why | Gains | Loses | State |
|---|---|---|---|---|---|---|
| **WebAssembly** | any toolchain's IR, then Wasm (Binaryen optimises it) | V8, SpiderMonkey, Wasmtime (Cranelift), Wasmer (LLVM, Cranelift, singlepass) | a portable, sandboxed format every host can run | one format for every host | structured control flow only; GC arrived late | WASI 0.3 ratified June 2026 |

</details>

<details><summary><b>Its own backend</b> (5) - no shared layer below the language</summary>

| Language | Its own layers | Backends | Why | Gains | Loses | State |
|---|---|---|---|---|---|---|
| **Go (gc)** | syntax tree, types2, IR (Unified IR), generic SSA, architecture SSA (26 phases seen in GOSSAFUNC) | its own assembler and linker; gccgo through GCC | compile speed, cross-compilation, control of goroutine stacks and of the GC's stack maps | fast builds, static binaries | optimisation depth: the same loop was one scalar imull per element on 2026-12-07, no vectorising | go 1.27.4, run 2026-12-07 |
| **Haskell (GHC)** | Core (System FC), STG, Cmm | its native code generator; LLVM IR with -fllvm; JS and Wasm backends | lazy evaluation, tail calls, its own stack and GC do not map onto LLVM's model | optimisation at the Core level, where purity and laziness are still visible | -fllvm compiles slower and seldom gains | native code generator the default (from the known record) |
| **OCaml** | Parsetree, Typedtree, Lambda, Flambda, Clambda, Cmm, Mach | its own native backend; bytecode | a uniform value layout for its GC; a fast compiler | fast builds, predictable code | fewer vectorising optimisations | OCaml 5 (from the known record) |
| **Racket CS (and every #lang over it: Typed Racket, Rhombus, Scribble, the teaching languages)** | text with #lang, syntax objects, fully expanded kernel forms, linklets, schemified Chez lambdas | Chez Scheme (10.5, kept inside the racket repository): cp0 and cptypes, about 40 nanopass passes, its own x86-64, AArch64, RISC-V, PowerPC and portable-bytecode back ends; BC's JIT still in racket/src/bc | Racket's many languages meet above the machine, at the fully expanded program and at its bindings; below that every one is Racket, so a shared back end with other languages was never needed. Chez was taken whole as the back end in 2019 to replace Racket's own C runtime and JIT | every language over Racket shares one meaning, its bindings, its modules and its tools (Check Syntax, the macro stepper, Scribble's cross-references); interop between them is a require | no shared layer with languages outside Racket: Chez's IR is reached only by debug variables or vm-eval; Idris 2 and Chez programs compile to Chez Scheme source, not to Racket's layers | Racket 9.3 (2026-08) on Chez Scheme 10.5.0, seen 2026-12-20 |
| **Rust through Cranelift** | rustc's own, to MIR | Cranelift | debug builds faster than LLVM can make them | faster code generation | deeper optimisation; debug info (missing in 2025H2) | nightly component, not stable; 2026 goal aims at 2x faster incremental codegen |

</details>

## 6. What each layer keeps, and whether it reverses

**A language is a front end over shared structures only below its meaning: they converge at LLVM IR, where names, types and ownership are gone; source comes back exactly only from a lossless tree**

Holds: below each language's own layers there are shared structures, and they are real - LLVM IR, GIMPLE, JVM bytecode, Wasm; C and Rust were measured making the same IR for the same loop. Breaks, where the shared layer sits: it is below the language's meaning. Ownership and borrows are checked in MIR and reach LLVM only as noalias; laziness, tail calls, green threads and precise GC kept GHC, Go and OCaml off LLVM; Swift, Flang and ClangIR each added a layer above LLVM IR because the low one lost what they needed (MLIR's answer: share the infrastructure, not one IR). Lost going down, layer by layer (tad q layers, keeps and loses): comments at tokens (no tree holds them), macros at expansion, sugar at HIR, inference at THIR, expression trees at MIR, types, traits and generics at LLVM IR, names at strip. Reversible: exactly only at source, tokens with trivia, and a lossless syntax tree (Roslyn, rowan); partly from AST to MIR (a readable program, not the one written); not from LLVM IR down - decompilers (rev.ng, Ghidra) give C, never the program. So the author's two claims part: 'a language is a front end' is how compilers are built; 'syntax is a switchable view of one coherent program' can only live at the top, inside one semantics, where nothing has been lost yet.

| Layer | Keeps | Loses | Back up? |
|---|---|---|---|
| 0. Source text | everything: names, layout, comments, macros as written |  | yes |
| 1. Tokens and token trees | every word and its span; -> is two puncts joined | whitespace and plain comments (rustc_lexer sees them, token trees drop them; doc comments become attributes) | partly |
| 2. AST | the program as written: names, paths, macro calls, sugar | comments and layout (the pretty-printer re-reads comments from the source file by position) | partly |
| 3. Expanded AST, names resolved | names, items, types as written | what was written as a macro: vec! is gone into the code it made; comments are not in the tree (printed back by position, misplaced here) | no |
| 4. HIR | names, items, the shape of expressions | the sugar as written (a for loop is no longer a for loop) | partly |
| 5. THIR | every type, every resolved method, closures as their own types | method-call syntax and inference holes: all is explicit | partly |
| 6. MIR, as built | types, debug names (debug xs => _1), spans, generics | expressions as a tree: now blocks and temporaries | partly |
| 7. MIR, optimised and made monomorphic | Rust types, borrow-checked places, debug names | the calls it inlined, as calls | partly |
| 8. LLVM IR, as rustc hands it over | the name, mangled (v0: _R...), and what references promise: noalias, nonnull, readonly, the length's range | Rust's types (u32 is i32, &[u32] is a pointer and a length), traits, generics, lifetimes, ownership | no |
| 9. LLVM optimisation passes | the function's meaning under LLVM's rules | the loop as written; iterator and closure are gone | no |
| 10. LLVM IR, optimised | the mangled name, the arithmetic | any sign of Rust: the C version's IR has the same vector loop | no |
| 11. GlobalISel (generic machine IR) | operations and sizes; IR value names as comments | IR types beyond their size | no |
| 12. SelectionDAG to machine instructions | operations, target opcodes | target independence | no |
| 13. MachineInstr after register allocation | instructions, block layout | virtual values: one register now holds many | no |
| 14. MC: instructions as bytes | every instruction exactly; labels and symbol names | structure: blocks are now addresses | partly |
| 15. Object file | symbols (mangled names), code, data | everything above the instruction | partly |
| 16. Linking | symbols (unless stripped: -C strip=symbols took the file from 438,600 to 334,000 bytes and left no names) | the boundaries between crates | partly |
| 17. ELF executable | code, data, symbols, unwind tables (.eh_frame) | nothing more than the object files lost | partly |
| 18. execve: the kernel maps the file | the file's segments, as pages | the file's sections (only segments are mapped) | partly |
| 19. ld.so: libraries, relocations, start | the program's code as mapped | nothing | partly |
| 20. The CPU runs the bytes | only what runs | names, unless the symbol table stays | partly |

Ask: `tad q row --id the-front-end-thesis-tested`

## 7. Who made syntax a view, and how far it goes back

Rows: how a system's views go back into its one structure. Each row names its systems and carries the ruling on its whole group.

| How the views go | Systems | Ruling |
|---|---|---|
| **Round-trip** - two or more syntaxes, each printed and parsed back into one structure | Boomerang and bidirectional lenses · Dion Systems · Enso (formerly Luna) · Glamorous Toolkit · Intentional Programming (Simonyi; Intentional Software) · Isomorf · Language workbenches: Spoofax, Xtext, Rascal · Lean 4 notation, macros and delaborator (also Rocq Notation, Agda mixfix) · MPS, Hazel, Lamdu, tylr, Pantograph · ProjecturEd · Reason over OCaml (and ReScript, which left) · Scala 3: braces and indentation · camlp5 (OCaml's revised syntax) | **learn**: Two or more syntaxes printed and parsed back into one structure work - but only over one semantics (OCaml under Reason and camlp5, Scala under its two layouts, Lean under notations, a typed model under MPS). The pattern a skin of ours would follow; none of them is a tool for Rust. |
| **One-way** - many surfaces lowered into one core; nothing prints it back as another | Decompilers and lifters: Ghidra (P-code), RetDec, rev.ng, remill/McSema · Infix over s-expressions: Dylan, Julia, sweet-expressions (SRFI 110), Wisp (SRFI 119) · Racket · Racket #lang · Rhombus | **learn**: Many surfaces lowered into one core (Racket's #lang, Rhombus, Elixir on BEAM, decompilers to C): proves a language can be a front end, but nothing prints the core back as another surface, so it is not a view one could switch. |
| **One surface, kept exact** - a lossless tree, or names kept beside the structure | Darklang · Roslyn (.NET compiler platform) · Unison · rust-analyzer crates and rustdoc JSON · tree-sitter, ast-grep, Semgrep | **learn**: A single surface kept exact - lossless trees (Roslyn, rowan, tree-sitter) and Unison's names as metadata: the base every skin would print from, and the proof that names and layout can sit beside the structure rather than in it. |
| **Read-only, across languages** - one structure read for analysis; nobody edits back through it | GraalVM Truffle (polyglot) · Universal ASTs: Babelfish UAST, GitHub Semantic, srcML · WebAssembly Component Model, WIT, WASI | **leave**: One structure read across languages - universal ASTs (Babelfish, Semantic), one interpreter framework (Truffle), interface types (WIT): the semantics do not line up, so they stayed analysis or boundaries, and two of them are archived. |

```mermaid
flowchart TB
    idea(["one program, many syntaxes"])
    idea --> p1["a second syntax over one AST<br/><i>Reason, camlp5, Scala 3, Lean</i><br/>proven"]
    idea --> p2["names and layout as metadata<br/><i>Unison, Lamdu</i><br/>proven"]
    idea --> p3["projection over a typed model<br/><i>MPS, Hazel, Enso</i><br/>proven, off text"]
    idea --> p4["exact text to tree to text<br/><i>Roslyn, rowan, tree-sitter</i><br/>proven"]
    idea --> p5["one structure under<br/>different semantics<br/><i>Intentional, Isomorf, UAST</i>"]
    p5 --> stop["never shown;<br/>shared trees stayed read-only"]
    classDef ok fill:#dcfce7,stroke:#15803d,color:#111827
    classDef broke fill:#fee2e2,stroke:#b91c1c,color:#111827
    class p1,p2,p3,p4 ok
    class p5,stop broke
```

*What to see: every proven branch is over one semantics. The branch the author drew - Rust-, Haskell- and Lisp-like views of one program - is the red one.*

Ask: `tad q candidates --family syntax-view`, `tad q rulings --question a-program-composition`

<details><summary><b>Round-trip</b> (13)</summary>

| Name | The one structure | What it shows | Where it stopped, or what was learned | Stance |
|---|---|---|---|---|
| [Boomerang and bidirectional lenses](https://www.seas.upenn.edu/~harmony/) | the source text, with a lens to each view | a view of a source with get and put laws, so an edited view goes back without loss; keyed alignment |  | **learn** the laws a switchable view must obey to be honest; proven for regular string formats only |
| Dion Systems | a structured program | structured C-like code with projectional views (Handmade talk) | not known yet | **unknown** a demo of many views over one structure; never shipped, why not known yet |
| [Enso (formerly Luna)](https://enso.org) | one AST behind both views | one program shown as connected nodes and as text, kept in sync | keeping the two views in sync was buggy | **learn** two editable views of one program, shipped - with a long list of sync bugs, and a move toward data analytics |
| Glamorous Toolkit | live Smalltalk objects in an image | objects with contextual views and tools per object |  | **learn** closest practice of programs as views: a view is attached to the thing it explains |
| Intentional Programming (Simonyi; Intentional Software) | the intentions tree | a tree of intentions shown as C#, Lisp-like text, tables | never shipped as programming; absorbed into Office | **leave** showed the whole idea publicly; Microsoft did not ship it in 2001, the company turned to office productivity and was acquired in 2017 |
| Isomorf | the language's AST | a language shown in a syntax of the user's choice | not known yet | **leave** the author's exact idea, as a startup around 2017; gone, and why is not known yet |
| Language workbenches: Spoofax, Xtext, Rascal | the AST its grammar defines | a grammar gives a parser, an AST and a pretty-printer; several notations per language | niche: DSLs (from the known record) | **leave** make a language's parser and printer from one definition - used for small DSLs, not for a systems language one already has |
| [Lean 4 notation, macros and delaborator (also Rocq Notation, Agda mixfix)](https://lean-lang.org) | Syntax trees, elaborated into Expr (kernel terms) | user-made syntax that both parses and prints back, hygienically; terms elaborated into one kernel language | printing back is best-effort per notation; ambiguity, the printer picks one | **learn** the strongest proof that notation is a view over one core: you add syntax and the printer uses it - inside one language family, best-effort per notation |
| MPS, Hazel, Lamdu, tylr, Pantograph | a typed node model (MPS), a typed AST with holes (Hazel, tylr, Pantograph), a typed AST in a database (Lamdu) | code edited as structure; Hazel gives every editor state a type and a result through holes |  | **learn** shows text as one projection; none can sit under a Rust tool |
| ProjecturEd | one typed data structure | typed data shown as JSON, Markdown, Julia or graphics; edits in any view are typed operations on the data |  | **learn** new (September 2026) and the idea stated plainly: the data is the source, every view is computed from it |
| [Reason over OCaml (and ReScript, which left)](https://reasonml.github.io) | OCaml's parse tree (Parsetree) | a second surface syntax over OCaml's Parsetree; refmt prints one program in either | the skin became its own language and community (ReScript, 2020; v11 removed Reason) | **learn** the proof that a second syntax over one AST works in production - and the warning: ReScript took the skin, grew its own semantics and dropped Reason in v11 |
| [Scala 3: braces and indentation](https://docs.scala-lang.org/scala3/) | the compiler's trees | one compiler's trees printed in two layouts; -rewrite -indent / -no-indent converts a codebase | rewrite bugs; a proposal to remove the options; two styles argued over | **learn** an industrial compiler converts between two layouts of one language - and its community split over which, with bugs in the rewrite |
| [camlp5 (OCaml's revised syntax)](https://camlp5.github.io) | OCaml's AST | OCaml AST with normal and revised syntaxes; pr_o and pr_r print one program in either | the revised syntax was barely used; comments and layout are lost in conversion (from the known record) | **learn** conversion between two syntaxes by printers is old and works; nobody used the second syntax, and comments and layout do not survive |

</details>

<details><summary><b>One-way</b> (5)</summary>

| Name | The one structure | What it shows | Where it stopped, or what was learned | Stance |
|---|---|---|---|---|
| Decompilers and lifters: Ghidra (P-code), RetDec, rev.ng, remill/McSema | P-code or LLVM IR lifted from machine code | machine code lifted into one IR (P-code, LLVM IR) and printed as C | the produced C keeps neither names nor the program's own structure | **learn** reversibility from the bottom: one IR under many instruction sets, and readable C - not the program written: names, types and structure are guessed |
| Infix over s-expressions: Dylan, Julia, sweet-expressions (SRFI 110), Wisp (SRFI 119) | s-expressions (Julia's Expr) | an infix or indented surface over Lisp data | Dylan's two syntaxes collapsed to one; SRFI 110 and 119 not adopted (from the known record) | **leave** old and repeated; Dylan dropped its prefix syntax, the readable-Lisp efforts were not adopted; Julia keeps one infix surface over Expr |
| [Racket](https://racket-lang.org/) | the fully expanded program in Racket's core forms | Scheme family, language-oriented: languages as libraries; Typed Racket optional |  | **leave** Its own runtime; nothing it adds over Steel for the one place a Lisp might fit |
| [Racket #lang](https://racket-lang.org) | the fully expanded program in core forms | any reader turns text into syntax objects; every language expands into Racket's core; modules of different languages interoperate |  | **learn** a language as a front end, literally: many surfaces, one core, one module system - but expansion cannot be undone into another #lang |
| [Rhombus](https://github.com/racket/rhombus) | Racket's core forms and syntax objects | Racket's macro power with infix, shrubbery-notation syntax |  | **leave** by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours |

</details>

<details><summary><b>One surface, kept exact</b> (5)</summary>

| Name | The one structure | What it shows | Where it stopped, or what was learned | Stance |
|---|---|---|---|---|
| Darklang | a typed AST behind a structured editor, dropped in 2025 for text with an LSP | language, editor and backend as one hosted system |  | **leave** a warning on funding and on owning the whole stack |
| [Roslyn (.NET compiler platform)](https://github.com/dotnet/roslyn) | an immutable green tree with a red facade; every token, space and comment | full-fidelity red-green syntax trees for C# and VB, with the semantic model over them |  | **learn** solved text to tree to text exactly, inside an industrial compiler; rust-analyzer's rowan took its shape |
| Unison | content-addressed syntax trees; names and layout are metadata | terms, types, abilities; identity = SHA3-512 of syntax tree with dependency hashes; names as metadata; SQLite codebase; update/upgrade/merge open affected dependents |  | **learn** the working proof of code as a typed content-addressed database; take the hash form, names as metadata and the update flow |
| rust-analyzer crates and rustdoc JSON | a lossless rowan syntax tree (every token, space and comment) and the semantic model over it (ra_ap_hir: names, types, references) | Rust items, types and references (ra_ap_hir); API surface as JSON (rustdoc-types); SCIP export from rust-analyzer |  | **adopt** the only sources of typed Rust facts; rhizome already names ra_ap_hir |
| tree-sitter, ast-grep, Semgrep | a concrete syntax tree (tree-sitter), every token kept | syntax trees and structural patterns; no types or name resolution |  | **adopt** replaces grep for shell, TOML and other non-Rust files |

</details>

<details><summary><b>Read-only, across languages</b> (3)</summary>

| Name | The one structure | What it shows | Where it stopped, or what was learned | Stance |
|---|---|---|---|---|
| [GraalVM Truffle (polyglot)](https://www.graalvm.org) | each language's own AST, on one interpreter and JIT | languages written as self-specialising AST interpreters on one framework, sharing memory and values through interop |  | **leave** many languages in one process, but each keeps its own tree; shared only at the interop boundary, not one program |
| Universal ASTs: Babelfish UAST, GitHub Semantic, srcML | a universal AST | one normalised tree across many languages, roles instead of each language's nodes | Semantic archived; source{d} folded | **leave** the semantics of languages do not line up, so a shared tree stays read-only; source{d} folded, Semantic archived 2025-04-01 |
| WebAssembly Component Model, WIT, WASI | interfaces and worlds in WIT: typed edges between components of any language | interfaces, worlds, versioned packages, records, variants, resources with own and borrow handles; async streams and futures in 0.3 | Values copied at every component boundary by the canonical ABI, chosen over shared memory; streams and futures only in WASI 0.3 | **learn** nearest thing to programs as typed functions composed in one system |

</details>

## 8. Above the text: the idea layers

An idea is not its words. It is a set of parts - the question it answers, its purpose, the concepts it uses, its claims, the reasons and evidence for them, the options it weighed and the objections, the decision, the procedure that carries it out, the test that shows it holds - and the relations between them. Twenty kinds of part and about thirty kinds of relation recur across philosophy, argument theory, design, linguistics and mathematics, though no tradition claims the list is complete. Prose, a diagram or an interactive view are only ways of showing those parts. This knowledge base already keeps most of them as records, and its pages are printed from them. What it lacks is the link from an idea down to the code that carries it out. Mathematicians working in Lean have built that link: each statement names the code that proves it, and the computer checks the link. The decision is to do the same for Rust: an idea names the code that carries it out, and a check reading the code says whether that code exists and is finished.

The parts and their relations, as the traditions name them. Colour says whether this base already holds a part as a row of its own (green), only inside other records' text (amber), or nowhere (red); a solid edge is carried by a field that links two rows, a dashed one only in text or not at all.

```mermaid
flowchart TB
    subgraph s_why["Why - what it is for and what it asks"]
        direction TB
        p_question["Question, problem"]
        p_purpose["Purpose, goal"]
        p_consequence["Consequence, result"]
    end
    subgraph s_what["What - what it is about"]
        direction TB
        p_concept["Concept"]
        p_definition["Definition"]
        p_instance["Instance, example"]
        p_part["Part, material"]
        p_analogy["Analogy, perspective"]
    end
    subgraph s_whether["Whether - what holds it up, what speaks against, what was chosen"]
        direction TB
        p_claim["Claim, statement"]
        p_reason["Reason, warrant"]
        p_evidence["Evidence, data"]
        p_assumption["Condition, assumption"]
        p_criterion["Constraint, force, criterion"]
        p_option["Option, position"]
        p_objection["Objection, obstacle, risk"]
        p_decision["Decision, solution"]
    end
    subgraph s_how["How - how it is made so, and known to be so"]
        direction TB
        p_procedure["Procedure, algorithm, plan"]
        p_agent["Agent, role"]
        p_specification["Specification, invariant"]
        p_test["Test, verification"]
    end
    p_code[["code: the lossless tree"]]
    p_bytes[["bytes: 21 layers down"]]
    p_agent -.->|"answers for"| p_purpose
    p_analogy -->|"is a perspective on"| p_concept
    p_assumption -.->|"must hold for"| p_claim
    p_objection -.->|"causes"| p_consequence
    p_claim -->|"supports"| p_decision
    p_claim -.->|"is tested by"| p_test
    p_claim -.->|"uses"| p_definition
    p_code -->|"is lowered, layer by layer, to"| p_bytes
    p_concept -.->|"is a kind of"| p_concept
    p_criterion -.->|"assesses"| p_option
    p_decision -->|"answers"| p_question
    p_decision -->|"replaces or amends"| p_decision
    p_decision -.->|"resolves"| p_objection
    p_definition -->|"defines"| p_concept
    p_evidence -->|"supports"| p_claim
    p_instance -->|"is an instance of"| p_concept
    p_objection -.->|"attacks"| p_option
    p_objection -.->|"obstructs"| p_purpose
    p_option -.->|"is a possible answer to"| p_question
    p_option -.->|"is preferred to"| p_option
    p_part -.->|"is part of"| p_concept
    p_procedure -.->|"achieves"| p_purpose
    p_procedure -->|"waits on"| p_procedure
    p_procedure -.->|"is realised by"| p_code
    p_purpose -.->|"is refined into (AND/OR)"| p_purpose
    p_purpose -->|"was said by"| p_agent
    p_reason -.->|"licenses the step to"| p_claim
    p_specification -.->|"is realised by"| p_code
    p_test -.->|"verifies"| p_specification
    classDef yes fill:#dcfce7,stroke:#15803d,color:#111827
    classDef partly fill:#fef3c7,stroke:#b45309,color:#111827
    classDef no fill:#fee2e2,stroke:#b91c1c,color:#111827
    class p_assumption,p_procedure,p_consequence no
    class p_purpose,p_claim,p_reason,p_criterion,p_option,p_objection,p_agent,p_part,p_specification,p_test partly
    class p_question,p_concept,p_definition,p_instance,p_evidence,p_decision,p_analogy yes
    linkStyle 2,6,8,20,23,24,27 stroke:#b91c1c,stroke-width:2px
```

*What to see: 7 of 20 parts are rows here already, 10 live inside other records' text, 3 nowhere (condition, assumption; procedure, algorithm, plan; consequence, result). 10 of 29 relations are carried by a field. The red edges into code are the gap that matters most: nothing links an idea down to what realises it.*

Ask: `tad q idea-parts` (`--held yes|partly|no`), `tad q idea-relations`

<details><summary><b>Why</b> (3) - what it is for and what it asks</summary>

| Part | What it is | Named by | In this research | Held here | |
|---|---|---|---|---|---|
| **Question, problem** | What is unknown or wanted - where an idea starts. | Polya: the unknown; IBIS: issue; QOC: question; Alexander: problem; RST: solutionhood; Peirce: the surprising fact; Hempel: explanandum | question a-program-composition: is a language only a front end over shared structures, and can syntax be a switchable view? | questions | yes |
| **Purpose, goal** | The end the idea serves - why anyone wants it. | Aristotle: final cause; KAOS and i*: goal; AMR and RST: purpose; Walton: practical reasoning from a goal | the author's turn: syntax as a switchable view, for comfort and fun, with the program underneath coherent | turns (the words); plain (aspect problem); thing_answers to q-why | partly |
| **Consequence, result** | What follows from it, wanted or not. | Alexander: resulting context; RST: result; Sowa: RSLT; QOC: assessment; MADR: consequences | if skins hold, rust-ide-one shows them; a skin may grow its own semantics | nowhere as a row: in decisions text; proposals.pains says what a change would have prevented | no |

</details>

<details><summary><b>What</b> (5) - what it is about</summary>

| Part | What it is | Named by | In this research | Held here | |
|---|---|---|---|---|---|
| **Concept** | A regularity given a name, so it can be thought with and pointed at. | Novak: concept; OWL: class; Minsky and FrameNet: frame; Bloom: conceptual knowledge; Aristotle: categories | a layer of composition; a skin; a lossless tree | notions | yes |
| **Definition** | What makes a concept that concept and not another. | Aristotle: formal cause; OWL: equivalence axioms; Lean blueprint: definition | a layer: one form a program takes between its source and the running bytes (the layers table's own comment) | notions (its line), notion_explained, tables.toml comments | yes |
| **Instance, example** | One concrete case of a concept. | OWL: individual; AMR: :example; Sowa: referent; Alexander: the picture; Bloom: factual knowledge | sum_of_squares compiled on grig; each row of tad q layers | examples (of a notion); every row of a typed table (a candidate, a layer) | yes |
| **Part, material** | What it is made of. | Aristotle: material cause; AMR: :part; FrameNet: Subframe | a program made of its 21 layers; a layer made of its keeps and loses | the rows of a typed table as parts of what it describes (layers, surfaces, boundaries.made_of) | partly |
| **Analogy, perspective** | The same structure seen elsewhere, or from another side. | Polya: a related problem; FrameNet: Perspective_on; Novak: cross-links | the Lean blueprint as the pattern for Rust; Reason over OCaml for a skin | teachings (how another field grasps a notion), candidates' stance learn | yes |

</details>

<details><summary><b>Whether</b> (8) - what holds it up, what speaks against, what was chosen</summary>

| Part | What it is | Named by | In this research | Held here | |
|---|---|---|---|---|---|
| **Claim, statement** | Something asserted, which can be true or false. | Toulmin: claim; AIF: information node; Novak: proposition; Lean blueprint: lemma, theorem | the same loop in C and in Rust becomes the same LLVM IR | research (its brief is one claim; the rest are inside found) | partly |
| **Reason, warrant** | The rule that licenses the step from evidence to a claim. | Toulmin: warrant and backing; Walton: scheme; AIF: RA node; Hempel: law; Lean blueprint: proof | the shared layer sits below meaning, so a view can only live at the top | decisions.why, research.found (prose) | partly |
| **Evidence, data** | The facts offered for a claim. | Toulmin: grounds; RST: evidence; Polya: data; Hempel: initial conditions; GSN: solution | the artifacts of composition-run-2026-12-07: the IR of C and of Rust side by side | sources, measures, research.material | yes |
| **Condition, assumption** | What must hold first for the claim or the plan to hold. | Polya: condition; AMR and RST: condition; Hoare: precondition; KAOS: expectation; GSN: assumption | a skin keeps Rust's semantics; ra_ap_syntax's tree is lossless (assumed, not run here) | nowhere as a row: said in decisions and research text | no |
| **Constraint, force, criterion** | The pressure an answer is judged against. | Alexander: forces; QOC: criteria; ISO/IEC/IEEE 29148: constraint | the round-trip law: Rust text through the skin and back, byte for byte | rulings (a criterion over a group of candidates); decisions.why (prose) | partly |
| **Option, position** | One possible answer to a question. | IBIS: position; QOC: option; RST: disjunction; MADR: considered option | hold MIR; hold LLVM IR; a universal AST; a projectional editor; hold the lossless tree | candidates (systems as options); decisions.rejected (prose) | partly |
| **Objection, obstacle, risk** | What speaks against a claim or an option, or stands in a goal's way. | Toulmin: rebuttal; IBIS: con; AIF: CA node; KAOS: obstacle; Walton: critical questions | ReScript took Reason's skin and grew its own language; nothing reverses from LLVM IR | pains (met in our work), notions of kind risk, decisions.rejected (prose) | partly |
| **Decision, solution** | The option chosen, with what was not. | Alexander: solution; QOC: the option chosen against criteria; MADR: decision outcome; Jansen and Bosch: decisions first-class (IBIS keeps issues open) | 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured | decisions | yes |

</details>

<details><summary><b>How</b> (4) - how it is made so, and known to be so</summary>

| Part | What it is | Named by | In this research | Held here | |
|---|---|---|---|---|---|
| **Procedure, algorithm, plan** | The steps that make it so. | Bloom: procedural knowledge; Polya: plan; KAOS: operation; Knuth: algorithm; Schank: acts | sum_of_squares itself (square each, add up); the commands that printed each layer | nowhere as a row: in code, in the material's commands, in backlog titles | no |
| **Agent, role** | Who acts or answers for it. | KAOS: agent and responsibility; PropBank: ARG0; Sowa: AGNT; Aristotle: efficient cause | the author who asked; the research lead; rust-ide-one's builder | decisions.scope (prose), turns.by, ours, upstreams | partly |
| **Specification, invariant** | What must stay true, apart from how it is done. | Hoare: pre- and postcondition, invariant; refinement calculus; KAOS: goal as a property; Formal Abstracts: the statement without its proof | Rust shown in a skin and read back is the same Rust | backlog.proof (the test, named); the test file in the material | partly |
| **Test, verification** | How one knows it holds. | ISO/IEC/IEEE 29148: verification; Peirce: induction tests a hypothesis; Polya: looking back; GSN: solution; OSLC: validatedBy | research/a-program-composition/2026-12-07/skin_round_trip.rs | backlog.proof, measures, the failing tests in research material | partly |

</details>

<details><summary><b>The 29 relations</b>, each with who names it and the field that carries it here</summary>

| From | Relation | To | Named by | Carried by | Held |
|---|---|---|---|---|---|
| agent | **answers for** | purpose | KAOS: responsibility; i*: dependency | decisions.scope (prose) | partly |
| analogy | **is a perspective on** | concept | FrameNet: Perspective_on; Polya: related problem; Novak: cross-link | teachings.feeds | yes |
| assumption | **must hold for** | claim | Polya: condition; RST and AMR: condition; GSN: in-context-of | - | no |
| claim | **is tested by** | test | Peirce: deduction then induction | measures (a count with how it was counted) | partly |
| claim | **supports** | decision | Toulmin; DRL: supports; GSN: supported-by | decisions.research | yes |
| claim | **uses** | definition | Lean blueprint: uses; FrameNet: Using | - | no |
| code | **is lowered, layer by layer, to** | bytes | every compiler: rustc, LLVM (tad q layers) | layers (pos, keeps, loses) - asked of rustc, never stored | yes |
| concept | **is a kind of** | concept | OWL: subClassOf; FrameNet: Inheritance | - | no |
| criterion | **assesses** | option | QOC: criteria and assessments | rulings (by a field over a group), candidates.stance | partly |
| decision | **answers** | question | IBIS: responds-to; QOC; RST: solutionhood | questions.answered_by | yes |
| decision | **replaces or amends** | decision | MADR and ADRs: supersedes; Jansen and Bosch | decisions.supersedes, decisions.amends | yes |
| decision | **resolves** | objection | Alexander: resolves forces; KAOS: countermeasure | proposals.pains (what a change would have prevented) | partly |
| definition | **defines** | concept | OWL: equivalence; Lean blueprint: definition | notions (the line), notion_explained | yes |
| evidence | **supports** | claim | Toulmin; IBIS: pro; AIF: RA node; RST: evidence | research.sources | yes |
| instance | **is an instance of** | concept | OWL: type; Sowa: referent; AMR: :example | examples.notion | yes |
| objection | **attacks** | option | IBIS: objects-to; AIF: CA node; Toulmin: rebuttal; Walton: critical questions | decisions.rejected (prose) | partly |
| objection | **causes** | consequence | Aristotle: efficient cause; RST: cause, result; AMR: :cause | pains.root | partly |
| objection | **obstructs** | purpose | KAOS: obstruction | pains.root (a pain grows from a root) | partly |
| option | **is a possible answer to** | question | IBIS: position responds-to issue; QOC | rulings.question, candidates (by family) | partly |
| option | **is preferred to** | option | AIF: PA node; QOC: assessment | decisions (the chosen) against decisions.rejected (prose) | partly |
| part | **is part of** | concept | Aristotle: material cause; AMR: :part; FrameNet: Subframe | - | no |
| procedure | **achieves** | purpose | KAOS: operationalises; AMR: :purpose; RST: purpose; Walton: practical reasoning | decisions.tracked_by (the backlog item that carries a decision out) | partly |
| procedure | **is realised by** | code | Knuth: tangle; OSLC: implementedBy; Sphinx-Needs codelinks | - | no |
| procedure | **waits on** | procedure | FrameNet: Precedes; KAOS: operation ordering | backlog.blocked_by | yes |
| purpose | **is refined into (AND/OR)** | purpose | KAOS; i*: refinement; Wirth: stepwise refinement | - | no |
| purpose | **was said by** | agent | i*: actor; IBIS: the stakeholder raising an issue | turns.about, turns.by, turns.at | yes |
| reason | **licenses the step to** | claim | Toulmin: warrant; AIF: RA node; Walton: scheme | decisions.why (prose) | partly |
| specification | **is realised by** | code | Hoare and refinement: an implementation refines a specification; Lean blueprint: lean; OSLC: implementedBy; Verso Blueprint: realisation in Lean, Rocq or Rust | - | no |
| test | **verifies** | specification | ISO/IEC/IEEE 29148: verification; OSLC: validatedBy; GSN: solution; Lean blueprint: proves | backlog.proof (names the test) | partly |

</details>

### Who held ideas as structure

| System | The structure it holds | Where it stopped, or what was learned | Stance |
|---|---|---|---|
| Argument models: IBIS, Toulmin, AIF, Argdown, Kialo | a graph of statements joined only through typed relation nodes - issues, positions, claims, data, warrants, rebuttals; in AIF every relation is a node of its own (inference, conflict, preference) | capture costs now and pays later; weak evidence of use (Buckingham Shum and Hammond) | **learn** the reasoning side of an idea is well modelled and renders as text or map (Argdown both ways); none reaches code; AIF's rule - a relation is a thing that can be backed or attacked - fits the author's 'an idea is connections' |
| [Design rationale: QOC, DRL, ADRs (Nygard, MADR)](https://github.com/adr/madr) | a decision with its options and criteria; ADRs as prose files beside the code - questions, options, criteria, assessments; context, options, decision, consequences | capture is the key difficulty (Burge); knowledge vaporisation (Jansen and Bosch) | **learn** our decisions table is this, with supersedes, amends and tracked-by; the lesson is the obstacle - rationale vaporises when not recorded and rots when kept apart |
| [Explorable explanations and the ladder of abstraction (Bret Victor)](https://worrydream.com/ExplorableExplanations/) | a model that runs - a running model with its parameters, shown at several levels of abstraction |  | **learn** an idea rendered as something to move, not to read - the author's interactive rendering; essays, no general tool |
| Goal models: KAOS, i*, GRL, GSN | a goal graph down to operations (KAOS) or to evidence (GSN) - goals refined AND/OR, obstacles, agents, operations; GSN: goal, strategy, solution (evidence), context, assumption | formality against adoption; iStar's standard unfinished | **learn** the purpose side, with refinement and obstruction as typed edges; GSN ends each goal in evidence - our failing-test convention; iStar 2.0 never finished standardising |
| [Lean blueprints: leanblueprint, Verso Blueprint, LeanArchitect](https://github.com/PatrickMassot/leanblueprint) | a dependency graph of labelled statements, each linked to the declaration that realises it - definitions, lemmas and theorems with uses edges (statement apart from proof), each realised by a named Lean declaration; done or not read from the code | uses written by hand in LaTeX diverged from the code (LeanArchitect 2026) | **learn** the one family that links an idea down to code and has the machine check the link: checkdecls confirms the declaration exists, sorry marks it not done; LeanArchitect works the edges out of the code because writing them twice drifted - the pattern for Rust |
| Meaning as a graph: concept maps, conceptual graphs, OWL/BFO, AMR, FrameNet, RST | concepts and typed relations, apart from the words that say them - concepts and propositions; classes and properties; a sentence's meaning as a graph of roles; relations between spans of text | annotation cost (AMR); relations analysts cannot tell apart (RST) | **learn** AMR shows one graph for many sentences that mean the same - the author's 'not tied to words' - but one sentence at a time; OWL is heavy and open-world; RST's analysts disagree on relations |
| Requirements traceability: OSLC RM, ReqIF, SysML v2, Sphinx-Needs, StrictDoc | requirements and their trace links, as linked data or XML - requirements with typed links - implementedBy, satisfiedBy, validatedBy; markers in code comments | trace links rot; StrictDoc's code tracing still experimental; no standard for links into code (ReqIF) | **learn** reaches code, but the link is only stated and checked to exist, never checked for meaning; OSLC's relation names are worth reusing rather than inventing |
| [Hold That Thought](https://code.chuanqisun.com/master-thesis/) |  - discarded-archived-fruitless-chuanqisun-tryout: the body, what code interprets, what a model interprets, and the bindings between them |  | **leave** discarded-archived-fruitless-chuanqisun-tryout. It asks how a person takes hold of an idea, which we have not asked |
| Literate programming: WEB, org-babel; Isabelle's document model | the program inside the idea's prose - prose and code chunks woven into a document and tangled into a program; a prover-checked document | one reading order; little adoption outside Knuth's own work | **leave** the code cannot drift from the text that holds it, but the idea is prose in one reading order, not structure; Isabelle/PIDE shows a checked document, for proofs |

*What to see: reasoning, goals and meaning are all modelled apart from words somewhere; only the Lean blueprints carry an idea down to code and let the machine check the link.* Ask: `tad q candidates --family idea-model`

### This research, as an idea graph

The same idea as the prose of this page, drawn from the rows alone - turns, the question, research, decisions, backlog, tests - with no sentence re-read. The prose is one rendering; this is another.

```mermaid
flowchart LR
    q(("question:<br/>a-program-composition"))
    t_2026_12_07_134720[/"the author, 13:47"/] -->|asks| q
    t_2026_12_07_144353[/"the author, 14:43"/] -->|asks| q
    t_2026_12_07_134720 -.->|then| t_2026_12_07_144353
    r_rust_to_bytes_followed["research:<br/>rust to bytes followed"] -->|evidence for| q
    r_languages_by_where_they_join["research:<br/>languages by where they join"] -->|evidence for| q
    r_the_front_end_thesis_tested["research:<br/>the front end thesis tested"] -->|evidence for| q
    r_syntax_as_a_view_systems["research:<br/>syntax as a view systems"] -->|evidence for| q
    r_ideas_as_structure_systems["research:<br/>ideas as structure systems"] -->|evidence for| q
    r_the_parts_of_an_idea["research:<br/>the parts of an idea"] -->|evidence for| q
    r_the_base_as_idea_layers["research:<br/>the base as idea layers"] -->|evidence for| q
    r_the_base_as_idea_layers ==>|supports| d_2026_12_07_an_idea_is_held_as_typed_rows_realised_by_code_checked
    r_the_front_end_thesis_tested ==>|supports| d_2026_12_07_a_program_is_held_at_its_lossless_tree_a_skin_is_measured
    d_2026_12_07_a_program_is_held_at_its_lossless_tree_a_skin_is_measured{{"decision:<br/>a program is held at its lossless tree a skin is measured"}}
    d_2026_12_07_an_idea_is_held_as_typed_rows_realised_by_code_checked{{"decision:<br/>an idea is held as typed rows realised by code checked"}}
    d_2026_12_07_an_idea_is_held_as_typed_rows_realised_by_code_checked -->|amends| d_2026_12_07_a_program_is_held_at_its_lossless_tree_a_skin_is_measured
    d_2026_12_07_a_program_is_held_at_its_lossless_tree_a_skin_is_measured ==>|answers| q
    d_2026_12_07_a_program_is_held_at_its_lossless_tree_a_skin_is_measured -->|carried out by| b_skin_round_trip_measured
    d_2026_12_07_an_idea_is_held_as_typed_rows_realised_by_code_checked -->|carried out by| b_realised_by_rust_checked
    b_skin_round_trip_measured["work:<br/>skin round trip measured"]
    b_layer_views_asked_of_rustc["work:<br/>layer views asked of rustc"]
    b_rustc_public_read_on_stable["work:<br/>rustc public read on stable"]
    b_other_backends_run["work:<br/>other backends run"]
    b_ideas_encoded_measured["work:<br/>ideas encoded measured"]
    b_realised_by_rust_checked["work:<br/>realised by rust checked"]
    b_idea_gaps_proposed_to_idealkb["work:<br/>idea gaps proposed to idealkb"]
    b_ideas_encoded_measured -.->|before| b_idea_gaps_proposed_to_idealkb
    b_skin_round_trip_measured -.->|before| b_layer_views_asked_of_rustc
    b_realised_by_rust_checked -->|proved by| f_idea_realised_by[["test:<br/>idea_realised_by.rs"]]
    b_skin_round_trip_measured -->|proved by| f_skin_round_trip[["test:<br/>skin_round_trip.rs"]]
    classDef dec fill:#dbeafe,stroke:#1d4ed8,color:#111827
    classDef tst fill:#fee2e2,stroke:#b91c1c,color:#111827
    class d_2026_12_07_a_program_is_held_at_its_lossless_tree_a_skin_is_measured,d_2026_12_07_an_idea_is_held_as_typed_rows_realised_by_code_checked dec
    class f_idea_realised_by,f_skin_round_trip tst
```

*What to see: every edge here is a field of a row (turns.about and after, decisions.research, amends and tracked_by, questions.answered_by, backlog.blocked_by and proof). The red tests fail today - the leaves still to be realised.*

## 9. From idea to bytes, in one drawing

Every layer this research found, from the idea down to the CPU, with the relations between them. It can be drawn honestly only with its seams marked: the step from idea to code is made by people and is held nowhere today; the steps from code to bytes are computed; and the reasons do not travel below the source text.

```mermaid
flowchart TB
    subgraph idea["The idea - its parts and relations (tad rows)"]
        direction LR
        i_why["<b>Why</b><br/>question, problem<br/>purpose, goal<br/>consequence, result"]
        i_what["<b>What</b><br/>concept<br/>definition<br/>instance, example<br/>part, material<br/>analogy, perspective"]
        i_whether["<b>Whether</b><br/>claim, statement<br/>reason, warrant<br/>evidence, data<br/>condition, assumption<br/>constraint, force, criterion<br/>option, position<br/>objection, obstacle, risk<br/>decision, solution"]
        i_how["<b>How</b><br/>procedure, algorithm, plan<br/>agent, role<br/>specification, invariant<br/>test, verification"]
        i_why -->|asks for| i_what
        i_what -->|weighed in| i_whether
        i_whether -->|decides| i_how
    end
    subgraph code["The program written"]
        src["source text<br/>held as the lossless tree"]
    end
    subgraph g_front["Front end - rustc's own"]
        n_front["Tokens and token trees<br/>AST<br/>Expanded AST, names resolved<br/>HIR<br/>THIR"]
    end
    subgraph g_middle["Middle - Rust's own IR"]
        n_middle["MIR, as built<br/>MIR, optimised and made monomorphic"]
    end
    subgraph g_back["Back end - LLVM, shared with other languages"]
        n_back["LLVM IR, as rustc hands it over<br/>LLVM optimisation passes<br/>LLVM IR, optimised<br/>GlobalISel (generic machine IR)<br/>SelectionDAG to machine instructions<br/>MachineInstr after register allocation<br/>MC: instructions as bytes"]
    end
    subgraph g_object["Object"]
        n_object["Object file"]
    end
    subgraph g_link["Link"]
        n_link["Linking<br/>ELF executable"]
    end
    subgraph g_load["Load - the kernel and ld.so"]
        n_load["execve: the kernel maps the file<br/>ld.so: libraries, relocations, start"]
    end
    subgraph g_run["Run"]
        n_run["The CPU runs the bytes"]
    end
    i_how -. "is realised by<br/>(made by people; checked as the Lean blueprints check it -<br/>held nowhere today)" .-> src
    src -->|"parsed, expanded,<br/>typed (rustc)"| n_front
    n_front --> n_middle
    n_middle -->|"hand-over to LLVM"| n_back
    n_back --> n_object --> n_link --> n_load --> n_run
    lost["does not travel down:<br/>the reasons,<br/> the ways tried and rejected,<br/> what the authors took for granted"]
    src -.- lost
    classDef seam fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef ideaclass fill:#dbeafe,stroke:#1d4ed8,color:#111827
    class lost seam
    class i_why,i_what,i_whether,i_how ideaclass
```

*What to see: blue is held as rows and rendered by queries; below the source text everything is computed (section 2). The dashed red seam is where the honesty of the drawing lies: the link from an idea to its code is not computed but made, and the reasons, the rejected ways and what was taken for granted stay above it - the base's own stages table says so (stage 2, source text, drops them), after Naur: the theory of a program lives in people, and in rows if they are kept.*

## 10. What was found

1. **One Rust function followed through 21 layers on this machine: Rust's meaning ends at MIR, from LLVM IR on nothing says it was Rust, and every layer prints by a flag**
2. **18 languages by the first layer they share: LLVM IR (C, Swift, Zig, Julia, Kotlin), MLIR, GCC, a VM's bytecode, Wasm, or none (Go, GHC, OCaml); C and Rust made the same vector IR**
3. **A language is a front end over shared structures only below its meaning: they converge at LLVM IR, where names, types and ownership are gone; source comes back exactly only from a lossless tree**
4. **30 systems tried syntax as a view: skins over one semantics, names as metadata, projection and lossless trees work; one structure under semantically different languages nobody has shown**
5. **34 systems held ideas as structure; only the Lean blueprints link an idea down to code with a machine check; the rest stop at reasoning, or link code by marker or prose**
6. **An idea is 20 kinds of part on four sides - why, what, whether, how - joined by 29 typed relations; the traditions share a core, and none claims the set is complete**
7. **This base already holds 9 of an idea's 20 parts as rows and 9 of its relations as fields; assumption, procedure and consequence are nowhere, and nothing links an idea down to code**

<details><summary>One Rust function followed through 21 layers on this machine: Rust's meaning ends at MIR, from LLVM IR on nothing says it was Rust, and every layer prints by a flag</summary>

*Asked:* How does a Rust program get from source to bytes the CPU runs - each layer, what it looks like, where it is defined, what makes it?

Run 2026-12-07 on grig (rustc 1.100.1, LLVM 23.1.5, x86_64 znver2) on sum_of_squares(xs: &[u32]) -> u32 { xs.iter().map(|x| x * x).sum() }; every artifact is in the material (layers/00 to 21). Front (rustc's own): tokens (28 token trees; no rustc flag prints them, a 15-line proc macro did), AST (755 lines of tree), expanded (vec! became box_assume_init_into_vec_unsafe(...)), HIR (desugared, lifetimes explicit, 1260 lines), THIR (each expression typed, methods resolved to one function, 908 lines). Middle: MIR built (105 lines of basic blocks; borrow checking here), MIR optimised (293: iter, map, sum inlined into one fold), then monomorphisation. Back (LLVM, shared): LLVM IR keeps the name (v0-mangled) and what references promise (noalias, readonly, a range on the length) but not Rust's types; default<O3> ran 1626 passes, 176 changed the IR, LoopVectorize made two <4 x i32> multiplies per step; SelectionDAG picked PMULUDQ+PSHUFD (SSE2 has no 32-bit vector multiply); GlobalISel shows the same as G_MUL <4 x s32>; 203 machine passes; MC encodes movl (%rdi,%rcx,4),%edx as 8b 14 8f. Object: 5,104 bytes, 28 relocations. Link: rustc runs cc with std's rlibs static and libc dynamic: 438,600 bytes, 1,079 symbols (334,000 and none when stripped). Load: execve maps 4 LOAD segments and ld.so (auxv); ld.so does 221+578 relocations in 68,763 cycles. Run: gdb shows rdi at the heap holding 1 2 3 4, rsi = 4, exit 30. Without black_box the whole program folded to mov $30,%edi; call exit - the heap allocation removed. Comments are in no tree: the pretty-printer re-reads them by position and put one on the wrong line. Cranelift and rustc_codegen_gcc were not run: Arch's rustc has neither (no codegen-backends folder; no libgccjit).

*Material:* [research/a-program-composition/2026-12-07/](../../research/a-program-composition/2026-12-07/)

Ask: `tad q row --id rust-to-bytes-followed`

</details>

<details><summary>18 languages by the first layer they share: LLVM IR (C, Swift, Zig, Julia, Kotlin), MLIR, GCC, a VM's bytecode, Wasm, or none (Go, GHC, OCaml); C and Rust made the same vector IR</summary>

*Asked:* Which languages share Rust's backend and its optimisations, which do not, and why - what each gains and loses?

Laid side by side (tad q languages): each language keeps its own front layers - Swift's SIL, Zig's ZIR and AIR, Julia's typed IR, Kotlin's FIR, GHC's Core, STG and Cmm, OCaml's Lambda and Cmm - and joins a shared layer at some height. LLVM IR: Rust, C/C++, Swift, Zig (release), Julia, Kotlin/Native; measured 2026-12-07, clang -O2 on the same loop in C gave the same IR as Rust (mul <4 x i32>, llvm.vector.reduce.add) and near-identical x86. MLIR above LLVM IR: Flang (HLFIR, FIR) and now ClangIR - because one low IR loses each language's meaning (Lattner's 'one IR is not enough'). GCC's GENERIC and GIMPLE: C, C++, Fortran, Ada, Go (gccgo), D, Modula-2, COBOL (GCC 15), Rust (gccrs, rustc_codegen_gcc). A VM's bytecode: JVM and CLR languages, then a JIT. Wasm: any toolchain, then an engine (often Cranelift or LLVM again). None: Go (own SSA, assembler, linker; the same loop was one scalar imull per element, no vectorising), GHC by default (laziness, tail calls, its own stack and GC), OCaml (uniform values for its GC), and Rust through Cranelift. Leaving the shared backend buys compile speed (Go, Zig's 918 ms to 275 ms, Cranelift) or control of the runtime (GHC, Go); staying buys optimisation depth and targets.

*Material:* [research/a-program-composition/2026-12-07/](../../research/a-program-composition/2026-12-07/)

Ask: `tad q row --id languages-by-where-they-join`

</details>

<details><summary>A language is a front end over shared structures only below its meaning: they converge at LLVM IR, where names, types and ownership are gone; source comes back exactly only from a lossless tree</summary>

*Asked:* Is a language only a front end, a dialect lowering into the same intelligible structures - and is that structure reversible, at which layer?

Holds: below each language's own layers there are shared structures, and they are real - LLVM IR, GIMPLE, JVM bytecode, Wasm; C and Rust were measured making the same IR for the same loop. Breaks, where the shared layer sits: it is below the language's meaning. Ownership and borrows are checked in MIR and reach LLVM only as noalias; laziness, tail calls, green threads and precise GC kept GHC, Go and OCaml off LLVM; Swift, Flang and ClangIR each added a layer above LLVM IR because the low one lost what they needed (MLIR's answer: share the infrastructure, not one IR). Lost going down, layer by layer (tad q layers, keeps and loses): comments at tokens (no tree holds them), macros at expansion, sugar at HIR, inference at THIR, expression trees at MIR, types, traits and generics at LLVM IR, names at strip. Reversible: exactly only at source, tokens with trivia, and a lossless syntax tree (Roslyn, rowan); partly from AST to MIR (a readable program, not the one written); not from LLVM IR down - decompilers (rev.ng, Ghidra) give C, never the program. So the author's two claims part: 'a language is a front end' is how compilers are built; 'syntax is a switchable view of one coherent program' can only live at the top, inside one semantics, where nothing has been lost yet.

*Material:* [research/a-program-composition/2026-12-07/](../../research/a-program-composition/2026-12-07/)

Ask: `tad q row --id the-front-end-thesis-tested`

</details>

<details><summary>30 systems tried syntax as a view: skins over one semantics, names as metadata, projection and lossless trees work; one structure under semantically different languages nobody has shown</summary>

*Asked:* Who has made syntax a switchable view over one program - each part scattered, or all together - what each proves, where it stopped and why?

Read 2026-12-07 (tad q candidates --family syntax-view and neighbours; rulings by views). Proven, round-trip, over ONE semantics: Reason over OCaml's Parsetree (refmt), camlp5's revised syntax, Scala 3's braces and indentation, Lean 4 notations with a delaborator, MPS's notations over a typed model, Enso's text and node views. One-way, many surfaces into one core: Racket's #lang, Rhombus, decompilers. Names and layout as metadata: Unison (1.0, Nov 2025), Lamdu. Exact text to tree to text: Roslyn, rowan (rust-analyzer), tree-sitter. Laws for an honest view: Boomerang's lenses. Read-only, across languages: Babelfish UAST, GitHub Semantic (archived 2025-04-01), Truffle, WIT - the semantics did not line up. The exact idea as a product: Intentional Programming (never shipped, absorbed by Microsoft 2017), Isomorf (~2017, gone), Dion Systems (demo); ProjecturEd is new (Sep 2026). Obstacles named by those who tried: a skin grows its own semantics and its own community (ReScript left Reason and dropped it in v11; Scala argued over two layouts); off-text tooling costs too much (Darklang called its editor bad and disjointed, half the code; Fleet ended Dec 2025; MPS diffs only in MPS); keeping views in sync is buggy (Enso); comments and layout get lost (camlp5, Scala rewrites); errors and macros must speak each view. Not shown anywhere: a Rust-like, a Haskell-like and a Lisp-like view of one program, all editable - because those are different semantics (ownership, laziness and purity, macros), not notations.

*Material:* [research/a-program-composition/2026-12-07/](../../research/a-program-composition/2026-12-07/)

Ask: `tad q row --id syntax-as-a-view-systems`

</details>

<details><summary>34 systems held ideas as structure; only the Lean blueprints link an idea down to code with a machine check; the rest stop at reasoning, or link code by marker or prose</summary>

*Asked:* Who has modelled ideas, reasoning or design intent as structure apart from its words - and who follows it down to code?

Read 2026-12-07 (tad q candidates --family idea-model). Reasoning: IBIS (issue, position, argument), Toulmin (claim, data, warrant, backing, qualifier, rebuttal), AIF (statements joined only through typed inference, conflict and preference nodes - every relation a node), Argdown (text to maps), Kialo. Rationale: QOC, DRL, ADRs and MADR. Goals: KAOS (refinement, obstacles, agents, operations), i* (standard unfinished), GSN (goal to strategy to evidence - our failing-test convention). Meaning: concept maps, conceptual graphs, OWL and BFO, AMR (one graph for sentences that mean the same, one sentence at a time), FrameNet, RST. Down to code: literate programming and org-babel hold code inside one-order prose; traceability (OSLC RM's implementedBy, validatedBy; ReqIF; SysML v2; Sphinx-Needs and StrictDoc markers) links code but only checks the link exists; the Lean blueprints (leanblueprint 2020, Verso Blueprint, LeanArchitect 2026) keep a graph of statements with uses edges, each realised by a Lean declaration that the checker confirms, sorry marking not done, rendered as prose, PDF, an interactive graph and a progress page - and LeanArchitect now works the edges out of the code because writing them twice drifted. Renderings: Victor's explorable explanations make an idea something to move. Obstacles named by those who tried: capture costs now and pays later (Burge; Buckingham Shum and Hammond), decisions vaporise unrecorded (Jansen and Bosch), what is written twice diverges (LeanArchitect), formality fights adoption (iStar, Formal Abstracts, AMR's cost, RST's disagreement).

*Material:* [research/a-program-composition/2026-12-07/](../../research/a-program-composition/2026-12-07/)

Ask: `tad q row --id ideas-as-structure-systems`

</details>

<details><summary>An idea is 20 kinds of part on four sides - why, what, whether, how - joined by 29 typed relations; the traditions share a core, and none claims the set is complete</summary>

*Asked:* What is the complete set of what makes an idea, and how do its parts relate?

Read 2026-12-07 across philosophy (Aristotle's four causes, Peirce's abduction-deduction-induction, Hempel), argument (Toulmin, Walton, AIF), knowledge representation (frames, conceptual graphs, OWL, AMR and PropBank, FrameNet, Schank, RST), learning (Bloom's knowledge types, Novak), design (Polya, IBIS, QOC, KAOS, Alexander's pattern form) and mathematics (definition, statement, proof, Hoare's specification). The 20 parts (tad q idea-parts): why - question, purpose, consequence; what - concept, definition, instance, part, analogy; whether - claim, reason, evidence, assumption, criterion, option, objection, decision; how - procedure, agent, specification, test. The 29 relations (tad q idea-relations): answers, supports, licenses, attacks, is preferred to, assesses, must hold for, is refined into, achieves, answers for, obstructs, resolves, is an instance of, is a kind of, defines, uses, is part of, verifies, is tested by, causes, is a perspective on, replaces, was said by, waits on - and, leaving the idea, is realised by (code) and is lowered to (bytes). Four rules recur: a relation is itself a thing that can be backed or attacked (AIF; Toulmin's warrant is a statement); status (hypothesis, proved, probable) is a property, not a part (Toulmin's qualifier, Peirce's modes, the blueprint's colours); purpose is disputed as an explanation (Aristotle's final cause against Hempel's laws); and no tradition gives the whole - each covers one side, so the set stays open, with Novak's free linking phrase as the fallback. The author's four - reasonings, purposes, concepts, algorithms - are reason, purpose, concept and procedure here; the traditions add sixteen.

*Material:* [research/a-program-composition/2026-12-07/](../../research/a-program-composition/2026-12-07/)

Ask: `tad q row --id the-parts-of-an-idea`

</details>

<details><summary>This base already holds 9 of an idea's 20 parts as rows and 9 of its relations as fields; assumption, procedure and consequence are nowhere, and nothing links an idea down to code</summary>

*Asked:* Which of tad's existing tables already are idea layers, what is missing, and can one drawing go from idea to bytes honestly?

Counted 2026-12-07 from idea_parts.held and idea_relations.held (tad q idea-parts, tad q idea-relations). Rows of their own: question (questions), concept and definition (notions), instance (examples), evidence (sources, measures, material), decision (decisions), analogy (teachings) and more. Inside other records' text only: purpose (turns, plain), claim (a research's brief holds one, found the rest), reason (decisions.why), criterion (rulings), option (candidates; decisions.rejected), objection (pains, risks), agent (decisions.scope), part, specification and test (backlog.proof names a test). Nowhere: assumption, procedure, consequence. Relations carried by a field: decisions.research (supports), questions.answered_by (answers), examples.notion (instance of), teachings.feeds (perspective on), decisions.supersedes and amends (replaces), turns.about (was said by), backlog.blocked_by (waits on), decisions.tracked_by (achieves, in part), pains.root (causes). Missing: assumes, is a kind of, uses, is part of - and the downward link, is realised by code. The base's own stages table already names the idea layer - stage 1, 'a wish, and an understanding in someone's head' (Naur's theory building) - and says what source text drops: the reasons, the ways rejected, what was taken for granted. So one drawing from idea to bytes can be drawn honestly only with its seams marked: idea to code is many-to-many and made by people (held nowhere today, checkable only as the blueprints check it); code to bytes is computed (the 21 layers); and below source text the idea does not travel - only names (as symbols, until stripped) and the code's own structure, never the reasons.

*Material:* [research/a-program-composition/2026-12-07/](../../research/a-program-composition/2026-12-07/)

Ask: `tad q row --id the-base-as-idea-layers`

</details>

## 11. The decisions

**One holds a program at its top layer - rust-analyzer's lossless tree and model; lower layers are views asked of rustc; a syntax skin over Rust's one semantics waits on a round-trip measure** (`2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured`, 2026-12-07)

1. The structure one's tools (rust-ide-one, crius, tad) hold and query for a Rust program is its top layer: rust-analyzer's lossless syntax tree and the semantic model over it (ra_ap_syntax, ra_ap_hir; candidate ra-ap-and-rustdoc-json, already adopt) - the only layer from which the program as written comes back exactly. 2. Every lower layer - HIR, THIR, MIR, LLVM IR, machine code, object, ELF - is a derived view, asked of rustc on demand (-Z unpretty, --emit, as this research did) and never stored as the program (layer-views-asked-of-rustc). 3. Syntax as a switchable view is taken only as a skin: a printer and a parser over that tree, Rust's semantics untouched, obeying the round-trip law; Lisp-like and Haskell-like mean notation, never their semantics. Whether to carry skins at all is not yet decided: the measure is skin-round-trip-measured, its failing test research/a-program-composition/2026-12-07/skin_round_trip.rs. 4. Below syntax, the one door watched is rustc_public, once it is on crates.io (rustc-public-read-on-stable).

*Why.* Measured on one function through 21 layers (rust-to-bytes-followed): Rust's meaning ends at MIR, and from LLVM IR down C and Rust are the same IR - the shared structure is real but holds neither names, types, ownership, macros nor comments, and nothing reverses from it (the-front-end-thesis-tested). Thirty systems (syntax-as-a-view-systems): every working switchable view is over one semantics and a lossless or typed tree (Reason, camlp5, Scala 3, Lean, MPS, Roslyn); every attempt at one structure under different semantics stayed read-only or died (Babelfish, Semantic, Intentional, Isomorf). The author asked for syntax as a view for comfort and fun with the structure coherent: one semantics, many notations, is the part the world has proven.

<details><summary>What was weighed and not chosen</summary>

MIR or LLVM IR as the structure held: names, types and comments are gone, MIR is internal (rustc_private, nightly), and nothing reverses from them. A universal AST under several languages: their semantics do not line up; Babelfish folded, Semantic archived. Views carrying other semantics (a truly Haskell-like or Lisp-like program over the same structure): not notation but a different language; nobody has shown it. A projectional editor of our own: Intentional, Darklang, Fleet and Isomorf paid for off-text tooling and stopped; text, git and grep stay. A Unison-like own language and code store: one keeps Rust and cargo. A Rust dialect of MLIR: research-sized, with no owner and no stable MIR to lower from.

</details>

*Binds:* one-research; rust-ide-one, crius and tad when they hold or show code; the author's thesis of syntax as a view.

**Above the lossless tree, an idea is held as typed rows - 20 parts, typed relations - rendered by queries; it reaches code by a realised-by link checked against the code, never written twice** (`2026-12-07-an-idea-is-held-as-typed-rows-realised-by-code-checked`, 2026-12-07)

Amends the composition decision upward. 1. An idea is held as typed rows, not as prose: its parts and their relations, in the vocabulary of idea_parts and idea_relations (20 parts on four sides, 29 relations), each named from the traditions that name it - OSLC's implementedBy and validatedBy, Toulmin's and AIF's supports and attacks, KAOS's refines and achieves - not invented. Prose, a page, a diagram, an interactive view are renderings: queries over the rows, as every page of this base already is. 2. Most idea layers already exist as tad tables (questions, notions, examples, sources, decisions, teachings, turns, backlog); the base is extended where a measure shows need, not by a new idea store. 3. The first gap filled is the downward link: an idea row names the Rust items that realise it, and a check reading the code through rust-analyzer says whether each exists and is done, and works out the uses between ideas from the calls - as the Lean blueprints do (realised-by-rust-checked, failing test research/a-program-composition/2026-12-07/idea_realised_by.rs). 4. The other gaps - assumption, consequence, objection as rows; assumes, uses, is-a-kind-of as links - wait on ideas-encoded-measured, then go to ideal-knowledge-base as a proposal. 5. The one drawing from idea to bytes is drawn with its seams marked: idea to code made by people and checked, code to bytes computed, the reasons not travelling below source text.

*Why.* Thirty-four systems (ideas-as-structure-systems): reasoning, goals and meaning are well modelled apart from words, but only the Lean blueprints link an idea to code with a machine check, and LeanArchitect learned that what is written twice drifts. The traditions (the-parts-of-an-idea) share a core of 20 parts and none claims completeness, so the set stays open and measured. This base already holds 9 parts as rows and 9 relations as fields (the-base-as-idea-layers) - it is an idea layer already, missing the link down.

<details><summary>What was weighed and not chosen</summary>

Prose-only records (ADRs as files): one rendering, and rationale vaporises or rots apart from what it explains. OWL as the carrier: an outside tool, open-world reasoning fits attack and preference poorly, heavy for agents to write. AIF verbatim, every relation a node: the right rule, but heavier than a relation row; kept as the reason relations are rows. Untyped graph notes (Roam, Obsidian, Logseq): links without kinds cannot be asked. Literate programming: the idea as prose in one reading order. Comment-marker traceability (Sphinx-Needs, StrictDoc): checks only that a link exists. SysML v2 or ReqIF: a model of systems, not of our code, and heavy. A 3D or new interactive idea editor now: no evidence it shows a relation a graph does not; the rows come first, renderings are queries. A closed, 'complete' set of parts: no tradition has one.

</details>

*Binds:* one-research; tad and rust-ide-one when they link an idea to code; ideal-knowledge-base's standing tables, by proposal only; the author's idea layers. *Amends:* `2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured`.

## 12. Next, and what proves each done

```mermaid
flowchart LR
    skin_round_trip_measured["skin round trip measured"]
    layer_views_asked_of_rustc["layer views asked of rustc"]
    rustc_public_read_on_stable["rustc public read on stable"]
    other_backends_run["other backends run"]
    ideas_encoded_measured["ideas encoded measured"]
    realised_by_rust_checked["realised by rust checked"]
    idea_gaps_proposed_to_idealkb["idea gaps proposed to idealkb"]
    ideas_encoded_measured --> idea_gaps_proposed_to_idealkb
    skin_round_trip_measured --> layer_views_asked_of_rustc
```

| Step | For | Waits on | Proof |
|---|---|---|---|
| A skin measured: an s-expression printer and parser over rust-analyzer's lossless tree, round-tripped on our own Rust crates - share of files back byte for byte, comments included, and every construct it cannot spell | its builder | - | research/a-program-composition/2026-12-07/skin_round_trip.rs passes, then the count over our crates is recorded as a measure |
| rust-ide-one: show one function at a chosen layer - HIR, THIR, MIR, LLVM IR, assembly - asked of rustc on demand (-Z unpretty, --emit) and never stored | rust-ide-one | - | asking rust-ide-one for sum_of_squares at MIR and at LLVM IR gives what rustc -Z unpretty=mir and --emit=llvm-ir give for it |
| When rustc_public is on crates.io: read the MIR of one of our crates from a stable toolchain, and say whether a structure below syntax can be held without nightly | one-research | rustc_public's first crates.io release (a 2026 project goal, not out on 2026-12-07) | a research row with the MIR of one function read through rustc_public on stable, or why not |
| Run sum_of_squares through Cranelift and rustc_codegen_gcc beside LLVM and add their layers' real output: what each backend makes of the same MIR | one-research | a nightly toolchain with rustc-codegen-cranelift-preview, and a libgccjit, on a machine where installing them is agreed | the cranelift-clif and gcc-libgccjit layers carry excerpts from a run |
| Encode two real decisions whole as idea parts and relations - this subject's and a-programs-surface's - and count what the 20 parts and the base's tables leave over | one-research | - | a research row with the counts: parts used, relations used, what no part or relation could hold |
| A blueprint for Rust: an idea row names the Rust items that realise it; a check through rust-analyzer says each exists and is done (no todo!, unimplemented!), and works out which ideas use which from the calls between their items | tad or rust-ide-one | - | research/a-program-composition/2026-12-07/idea_realised_by.rs passes |
| Propose to ideal-knowledge-base the idea parts its standing tables lack - assumption, consequence, objection as rows; assumes, uses, is-a-kind-of as links - sized by the encoding measure | one-research | the author's word on the proposal, and idealkb's owner | a proposal row with its changes, approved or refused by the author |

The failing tests: [skin_round_trip.rs](../../research/a-program-composition/2026-12-07/skin_round_trip.rs), [idea_realised_by.rs](../../research/a-program-composition/2026-12-07/idea_realised_by.rs). Ask: `tad q next --about a-program-composition`

## 13. Where it came from

*The author, 2026-12-07T13:47:20+00:00:* "and another research a-program-composition. that most programming languages are basically the same said in a different way, where we can take recent conversion points on llvm, where more and more languages start to use llvm and same backends for shared optimization, where the research should outline in all detail how rust source gets to machine bites and runs there, descirbing each layer of composition frontend and backend (with explanations of what all of this is along the way, with concrete examples how it looks in the flash, where that composition defined and how it happens i mean exact pieces for code or program calls, where this all actually happening) and lay them down next to other programming languages that share same backend optimizations, and pl's that dont and why , what are they missing. and a conversion of research is understanding of all those layers, how can (or maybe already are) they be used to compose any language basically where a language is just a front end, a dialect that turns into same intelligable structures and how (or already are) those underlying structurs are interchangabe and reversable, giving ability to look at syntax as just a switchable representation for comfort and fun, where devs on the same project can view a program through different representation, one as a lisp like, another rust like, third one haskel like and so on, but the underlying structure stays coherent. and research at each point maybe it already exists in the world, each point separatly scattered or all of them together made by someone and already working in that direction." (`tad q row --id 2026-12-07-134720`)

*The author, 2026-12-07T14:43:53+00:00:* "continuation of a-program-composition. after discoverying layers we can add even higher layers above them - idea-layers . where we structure them most appropriate way after research where idea layer is connections between prose(where prose is just one rendering of idea, and idea-layer isnt tied to a text format, idea can be depicted as a 2d diagram, infografics, 3d interactive animation and so on, where the point is not to use speciffic words but for a person/an agent to grasp the notion of a moment of idea and idea as a whole. idea--reasonings,purposes,concepts,algorithms(and so on, need to actually research and discover complete set of what makes an idea and relations between them) and maybe one big diagram could be made depicting all layers from idea to bites showing relations between all of them" (`tad q row --id 2026-12-07-144353`)

<details><summary>The 132 sources, each with what was taken and the day it was read</summary>

- [Argument Interchange Format](https://en.wikipedia.org/wiki/Argument_Interchange_Format) - Read 2026-12-07 (by a researcher): information nodes (statements) and scheme nodes - RA (inference), CA (conflict), PA (preference); no edge goes from one statement to another except through a typed scheme node, so every relation is itself a node
- [Alexandrian form](https://c2.com/ppr/wiki/WikiPagesAboutWhatArePatterns/AlexandrianForm.html) - Read 2026-12-07 (by a researcher): a pattern is context, problem, forces, solution, resulting context
- [Abstract Meaning Representation for Sembanking](https://aclanthology.org/W13-2322.pdf) - Read 2026-12-07 (by a researcher): a sentence's meaning as a rooted labelled graph; sentences that mean the same get the same graph; one sentence at a time
- [AMR 1.2 guidelines](https://github.com/amrisi/amr-guidelines/blob/master/amr.md) - Read 2026-12-07 (by a researcher): core roles ARG0-5 per predicate; non-core :purpose, :cause, :manner, :instrument, :condition, :part, :example, :concession
- [Argdown syntax](https://argdown.org/syntax/) - Read 2026-12-07 (by a researcher): argument text is the source, maps are rendered from it (SVG, DOT, JSON): statements, arguments, premise-conclusion, support, attack, undercut
- [Aristotle on Causality (Stanford Encyclopedia of Philosophy)](https://plato.stanford.edu/entries/aristotle-causality/) - Read 2026-12-07 (by a researcher): four answers to why - material, formal, efficient, final cause
- [awesome-lisp-languages](https://github.com/dundalek/awesome-lisp-languages) - Read 2026-12-07 (last push 2026-06-25): the list of Lisp dialects the census started from
- [Babelfish documentation (UAST)](https://github.com/bblfsh/documentation/blob/32ee7049ff55b10763b31c8a070a8bc2514fc223/README.md) - Read 2026-12-07 (by a researcher): a universal AST normalised across languages with language-agnostic roles, read-only, for analysis
- [ISO/IEC 21838-2:2021 Basic Formal Ontology](https://www.iso.org/standard/74572.html) - Read 2026-12-07 (by a researcher): BFO a top-level ontology, axiomatised in OWL 2 and Common Logic
- [Revised Bloom's Taxonomy](https://www.celt.iastate.edu/teaching/effective-practice/revised-blooms-taxonomy/) - Read 2026-12-07 (by a researcher): the knowledge dimension - factual, conceptual, procedural, metacognitive (Krathwohl 2002)
- [Boomerang: Resourceful Lenses for String Data](https://bibtex.github.io/POPL-2008-BohannonFPPS.html) - Read 2026-12-07 (by a researcher): bidirectional transformations with put/get laws and keyed alignment, so an edited view goes back into its source without loss - for regular string formats
- [Design rationale: Researching under uncertainty](https://www.cambridge.org/core/journals/ai-edam/article/design-rationale-researching-under-uncertainty/CA05C6AE6DDD832D828B28590ACAE23D) - Read 2026-12-07 (by a researcher): capture is the key difficulty of design rationale; little empirical evaluation
- [Camlp5: the revised syntax](https://camlp5.readthedocs.io/en/latest/revsynt.html) - Read 2026-12-07 (by a researcher): a second OCaml syntax; pr_o and pr_r print one program in either
- [Cedalion: a language for language oriented programming](https://www.openu.ac.il/home/lorenz/publication/bibtex/inproceedings/lorenz-2011-cll/) - Read 2026-12-07 (by a researcher): a logic language with projectional editing for internal DSLs
- [Production-ready cranelift backend - Rust Project Goals 2025H2](https://rust-lang.github.io/rust-project-goals/2025h2/production-ready-cranelift.html) - Read 2026-12-07 (by a researcher): rustc_codegen_cranelift is a nightly rustup component, not production-ready; debug info missing
- [Improve cg_clif performance - Rust Project Goals 2026](https://rust-lang.github.io/rust-project-goals/2026/improve-cg_clif-performance.html) - Read 2026-12-07 (by a researcher): faster code generation than LLVM but not yet the hoped-for developer experience; aims at 2x faster incremental codegen
- [ClangIR (CIR) - Clang documentation](https://clang.llvm.org/docs/CIR/index.html) - Read 2026-12-07 (by a researcher): CIR is an MLIR dialect for C/C++ above LLVM IR, developed upstream; an RFC on building it by default is listed, its outcome not checked
- [ClangIR: transition plans for the ClangIR incubator](https://discourse.llvm.org/t/clangir-transition-plans-for-the-clangir-incubator/89583) - Read 2026-12-07 (by a researcher): the CIR incubator is frozen from February 2026 and work goes upstream; analysis passes and GPU support are not upstream yet
- [crates.io API: versions, dates and licences of Rust crates](https://crates.io/api/v1/crates/trustfall) - read 2026-12-02: ra_ap_hir 0.0.369 (2026-11-30), salsa 0.28.7, trustfall 0.8.2, rustdoc-types 0.61.0, cozo 0.7.6 (2023-12-11), ascent 0.8.1, crepe 0.2.0, datafrog 2.0.1, dbsp 0.394.0, automerge 0.12.0, loro 1.19.1, yrs 0.28.2, wasmtime 51.0.0, capnp 0.28.3, adapton 0.3.31 (2019).
- [GitHub REST API: repository, release, licence, language and issue metadata for about 95 repositories](https://api.github.com/repos/unisonweb/unison) - read 2026-12-02: licence id, last push date, archived flag and latest release tag for each system; e.g. Unison 2.0.2 on 2026-11-22, DDlog/Noms/Adapton/stack-graphs/Kuzu archived, Cozo last release 2023-12-11, unison issue 4443 'remove patches from UCM' closed.
- [README files of the studied repositories read through the GitHub API](https://api.github.com/repos/obi1kenobi/trustfall/readme) - read 2026-12-02: project self-descriptions and status lines, e.g. Cozo pre-1.0 no stability promise, stack-graphs no longer supported, CodeQL CLI needs a commercial licence for closed code, dark-next not production ready, rustdoc JSON unstable per cargo-semver-checks.
- [The WebAssembly Component Model: Introduction](https://component-model.bytecodealliance.org/introduction.html) - read 2026-12-02: an architecture for interoperable Wasm libraries, applications and environments; current stable WASI is 0.3.2 with native async via future and stream.
- [A program's composition: one Rust program compiled through every layer on the author's machine](https://github.com/grenudi/one-research/tree/main/research/a-program-composition/2026-12-07) - Run 2026-12-07 on grig (x86_64, znver2, Linux 7.3.7-cachyos): rustc 1.100.1 with LLVM 23.1.5, clang (LLVM 23), go 1.27.4, gdb, binutils; every layer's real output kept in the material - tokens to the CPU
- [ISLE (Cranelift)](https://github.com/bytecodealliance/wasmtime/tree/main/cranelift/isle) - Read 2026-12-07 (cranelift-isle 0.139.0-rc.1 2026-12-05): a typed s-expression term-rewriting language compiled into Rust for Cranelift's instruction selection
- [Darklang blog index](https://blog.darklang.com/) - read 2026-12-02: June 2025 posts say Dark Inc ran out of money, Darklang Inc took over, all repositories went Apache 2.0, and Darklang-Classic is being wound down.
- [Darklang: an overdue status update](https://blog.darklang.com/an-overdue-status-update/) - Read 2026-12-07 (by a researcher): dropped its own structured editor - bad, disjointed from normal workflows, about half the code
- [Enso dev blog, 19 June 2020](https://dev.to/enso_org/enso-dev-blog-19th-june-2020-52da) - Read 2026-12-07 (by a researcher): bugs in keeping the text and visual views of one program in sync, fixed one by one
- [Eve is winding down (eve-talk)](https://groups.google.com/g/eve-talk/c/YFguOGkNrBo) - read 2026-12-02: on 2018-01-24 Granger wrote they were not able to find a good home for Eve and are winding the company down; the 0.4 Rust runtime was open sourced that day.
- [High-Level Fortran IR (HLFIR) - Flang](https://flang.llvm.org/docs/HighLevelFIR.html) - Read 2026-12-07 (by a researcher): why an array-level IR sits above FIR - Fortran's array semantics are lost if lowered at once
- [Overview of Compiler Phases - Flang](https://flang.llvm.org/docs/Overview.html) - Read 2026-12-07 (by a researcher): parse tree, semantic analysis, lowering to HLFIR and FIR (MLIR dialects), then LLVM IR
- [JetBrains abandons Fleet IDE](https://www.devclass.com/ai-ml/2025/12/09/jetbrains-abandons-fleet-ide-pins-hopes-on-forthcoming-air-agentic-development-tool/1728894) - Read 2026-12-07 (by a researcher): Fleet discontinued December 2025, no niche found
- [Formal Abstracts](https://formalabstracts.github.io) - Read 2026-12-07 (by a researcher): theorem statements in Lean without their proofs - the statement kept apart; still in its design phase
- [FrameNet](https://en.wikipedia.org/wiki/FrameNet) - Read 2026-12-07 (by a researcher): frames and frame-to-frame relations - Inheritance, Using, Subframe, Precedes, Perspective_on, Causative_of
- [GNU Compiler Collection Internals](https://gcc.gnu.org/onlinedocs/gccint/) - From the known record (not opened 2026-12-07): every GCC front end lowers to GENERIC, then GIMPLE (SSA tree passes), then RTL and assembly - one middle end for C, C++, Fortran, Ada, Go, D, Modula-2, Rust, COBOL
- [GCC 15 Release Series: Changes](https://gcc.gnu.org/gcc-15/changes.html) - Read 2026-12-07 (by a researcher): the COBOL front end (gcobol) joined GCC in 15
- [GCC 16 Release Series](https://gcc.gnu.org/gcc-16/) - Read 2026-12-07 (by a researcher): GCC 16.1 released 2026-04-30
- [gccrs monthly report, August 2026](https://gcc.gnu.org/pipermail/gcc/2026-September/248892.html) - Read 2026-12-07 (by a researcher): gccrs (a second Rust front end inside GCC) still works toward compiling core at Rust 1.49 parity
- [GHC commentary: the compiler pipeline](https://gitlab.haskell.org/ghc/ghc/-/wikis/commentary/compiler/hsc-main) - From the known record (not opened 2026-12-07): Haskell desugars to Core (System FC), then STG, then Cmm, then the native code generator or LLVM IR with -fllvm
- [github/semantic](https://github.com/github/semantic) - Read 2026-12-07 (by a researcher): parsing and analysing many languages into one representation; archived 2025-04-01
- [elf/rtld.c - glibc's dynamic loader (ld.so)](https://sourceware.org/git/?p=glibc.git;a=blob;f=elf/rtld.c) - From the known record (not opened 2026-12-07): ld-linux finds DT_NEEDED libraries through ld.so.cache, relocates, runs initialisers, then the program's entry (_start, then __libc_start_main, then Rust's lang_start and main)
- [Introduction to the Go compiler (cmd/compile README)](https://go.dev/src/cmd/compile/README) - From the known record (not opened 2026-12-07): syntax, types2, IR (Unified IR), generic SSA, architecture SSA by rewrite rules, then obj and Go's own linker - no LLVM
- [GraalVM compiler](https://www.graalvm.org/latest/reference-manual/java/compiler/) - From the known record (not opened 2026-12-07): a JIT over JVM bytecode - the bytecode is the shared IR of every JVM language
- [GraalVM polyglot programming](https://docs.oracle.com/en/graalvm/jdk/25/docs/reference-manual/polyglot-programming) - Read 2026-12-07 (by a researcher): Truffle languages share one memory space and pass values through an interop protocol
- [Goal Structuring Notation Community Standard v3](https://scsc.uk/scsc-141c) - Read 2026-12-07 (by a researcher): goal, strategy, solution, context, assumption, justification; supported-by, in-context-of; a solution points to evidence - a test or an analysis
- [Glamorous Toolkit](https://gtoolkit.com/) - read 2026-12-02: moldable development environment with contextual tools and views attached to objects; built mainly in Pharo with a significant part in Rust; MIT.
- [Live Functional Programming with Typed Holes](https://arxiv.org/abs/1805.00155) - Read 2026-12-07 (by a researcher): every edit state of a Hazel program has a type and a result, through holes
- [Hazel](https://hazel.org/) - read 2026-12-02: live functional environment with typed holes where no editor state is meaningless; research project led by Cyrus Omar; papers listed for October and November 2026.
- [Scientific Explanation (Stanford Encyclopedia of Philosophy)](https://plato.stanford.edu/entries/scientific-explanation-20th/) - Read 2026-12-07 (by a researcher): an explanandum deduced from laws and initial conditions (1948); the flagpole asymmetry shows the conditions are not enough
- [An Axiomatic Basis for Computer Programming](https://dl.acm.org/doi/10.1145/363235.363259) - From the known record (not opened 2026-12-07): preconditions, postconditions and invariants - a specification kept apart from the program that realises it
- [Issue-based information system](https://en.wikipedia.org/wiki/Issue-based_information_system) - Read 2026-12-07 (by a researcher): Kunz and Rittel 1970 - issue, position, argument (pro, con); gIBIS then Compendium (Conklin); arose from wicked problems and keeps issues open
- [Microsoft to acquire Intentional Software](https://blogs.microsoft.com/blog/2017/04/18/microsoft-acquire-intentional-software-expand-future-productivity-capabilities/) - Read 2026-12-07 (by a researcher): acquired 2017; the team turned to Office productivity, not programming
- [iStar 2.0 Language Guide](https://arxiv.org/abs/1605.07767) - Read 2026-12-07 (by a researcher): actors, roles, goals, qualities, tasks, resources; dependency, refinement, contribution; says it does not conclude the standardisation process
- [Software Architecture as a Set of Architectural Design Decisions](https://www.bibsonomy.org/bibtex/21aa2dfe9e83593c3d5b81b0112da625c/leonardo) - Read 2026-12-07 (by a researcher): architecture erodes through knowledge vaporisation; decisions must be first-class
- [Goal-oriented requirements engineering (KAOS), slides](https://asimod.in.tum.de/2012/slides/slides-lamsweerde.pdf) - Read 2026-12-07 (by a researcher): AND/OR goal refinement, obstacles that obstruct goals, agents responsible, operations that operationalise goals
- [Kialo](https://en.wikipedia.org/wiki/Kialo) - Read 2026-12-07 (by a researcher): thesis-rooted trees of pro and con claims under 500 characters; research datasets of over a million relations
- [Literate Programming](https://www.cs.tufts.edu/~nr/cs257/archive/don-knuth/literate.pdf) - From the known record (not opened 2026-12-07): WEB weaves prose and code chunks into a document and tangles them into a program - the code inside the idea's text, in one reading order
- [Kotlin compiler structure](https://pigweed.googlesource.com/third_party/github/JetBrains/kotlin/+/a94a6dc085d3d1f1010ea8bbc9d8754c3aa02b35/docs/compiler/structure.md) - Read 2026-12-07 (by a researcher): K2 FIR, FIR2IR, backend IR lowerings, then the JVM, JS, Wasm or Native (LLVM bitcode) backend
- [lamdu/lamdu on ecosyste.ms](https://awesome.ecosyste.ms/projects/github.com%2Flamdu%2Flamdu) - Read 2026-12-07 (by a researcher): last push 2025-10-26
- [Languages as Libraries](https://doi.org/10.1145/1993498.1993514) - PLDI 2011: a language is a library of macros over Racket's core; Typed Racket built that way, its type checker run inside the expansion (not opened)
- [Beyond Notations: Hygienic Macro Expansion for Theorem Proving Languages](https://arxiv.org/abs/2001.10490) - Read 2026-12-07 (by a researcher): Lean 4 notation is itself a hygienic macro; the delaborator prints terms back through notations, best-effort
- [Lean FRO roadmap, year 4](https://lean-lang.org/fro/roadmap/y4-1) - Read 2026-12-07 (by a researcher): Verso Blueprints are to move from prototype to maturity and adoption
- [LeanArchitect: blueprints worked out from Lean code](https://arxiv.org/html/2601.22554v1) - Read 2026-12-07 (by a researcher): 30 January 2026; an @[blueprint] attribute works out dependencies and sorry status from the code, because writing the LaTeX and the Lean twice risks divergence
- [leanblueprint](https://github.com/PatrickMassot/leanblueprint) - Read 2026-12-07 (by a researcher): a blueprint of definitions and lemmas in LaTeX with \lean (the realising declaration), \leanok, \uses and \proves; rendered as HTML, PDF and a coloured dependency graph; checkdecls checks the named declarations exist; used by FLT, Liquid Tensor, Sphere Eversion
- [fs/binfmt_elf.c - the Linux ELF loader](https://github.com/torvalds/linux/blob/master/fs/binfmt_elf.c) - From the known record (not opened 2026-12-07): execve maps PT_LOAD segments, maps the PT_INTERP interpreter, builds the stack with argv, envp and the auxiliary vector (AT_PHDR, AT_ENTRY, AT_BASE) and jumps to the interpreter
- [Persistence, façades and Roslyn's red-green trees](https://ericlippert.com/2012/06/08/red-green-trees/) - Read 2026-12-07 (by a researcher): an immutable green tree shared between versions, a red facade with parents and positions - the shape rust-analyzer's rowan took
- [Census of every Lisp and Lisp-like system (110 rows, JSON Lines)](https://github.com/grenudi/one-research/blob/main/research/lisp/2026-12-07/census.jsonl) - Read 2026-12-07: 110 Lisps with lineage, memory, host, typing, purpose, maturity, last release or commit, named users; dates from the GitHub, GitLab, Codeberg, crates.io APIs and GNU ftp listings; 'not read' where none was read
- [The LLVM Target-Independent Code Generator](https://llvm.org/docs/CodeGenerator.html) - From the known record (not opened 2026-12-07): SelectionDAG building, legalisation, combining, instruction selection by TableGen patterns, scheduling; MachineInstr; register allocation; prolog/epilog; the MC layer emits assembly or object code
- [Global Instruction Selection - LLVM](https://llvm.org/docs/GlobalISel/index.html) - From the known record (not opened 2026-12-07): GlobalISel works on whole functions in generic MachineInstr (G_ADD, G_LOAD): IRTranslator, Legalizer, RegBankSelect, InstructionSelect - replacing SelectionDAG's per-block DAGs; default on AArch64 at -O0
- [Machine IR (MIR) Format Reference Manual](https://llvm.org/docs/MIRLangRef.html) - From the known record (not opened 2026-12-07): llc -stop-after / -run-pass print and read MachineFunctions as YAML-wrapped text, so each machine pass can be seen and re-run
- [Using the New Pass Manager - LLVM](https://llvm.org/docs/NewPassManager.html) - From the known record (not opened 2026-12-07): default<O3> is a pipeline built in PassBuilderPipelines.cpp; -debug-pass-manager lists each pass run, -print-changed what each changed
- [Rust and GCC, 2026 (LWN)](https://lwn.net/Articles/1083202/) - Read 2026-12-07 (by a researcher): rustc_codegen_gcc (MIR to libgccjit) is experimental and in progress, July 2026
- [MADR - Markdown Architectural Decision Records](https://github.com/adr/madr) - Read 2026-12-07 (by a researcher): MADR 4.0: context, considered options, decision outcome, consequences; grew out of Nygard's ADRs (2011) and Zimmermann's Y-statements
- [MLIR: A Compiler Infrastructure for the End of Moore's Law](https://arxiv.org/abs/2002.11054) - From the known record (not opened 2026-12-07): one IR level is not enough - each domain needs its own operations, so MLIR holds many dialects lowered step by step, keeping meaning until it can be dropped safely
- [What's new in MPS 2026.1](https://www.jetbrains.com/mps/whatsnew/2026-1/) - Read 2026-12-07 (by a researcher): an MCP toolkit lets agents edit MPS nodes directly
- [MPS FAQ](https://www.jetbrains.com/help/mps/2025.2/mps-faq.html) - Read 2026-12-07 (by a researcher): no parsing - the editor projects a typed node model; many notations per language (text, tables, diagrams)
- [JetBrains MPS](https://www.jetbrains.com/mps/) - read 2026-12-02: a system for domain-specific languages with projectional editing and non-textual notations; storage format and licence not stated on the page.
- [Programming as Theory Building](https://pablo.rauzy.name/dev/naur1985programming.pdf) - read 2026-12-03: the theory of a program 'could not conceivably be expressed' and is bound to people; a program dies when its team is dissolved though it still executes; full text plus documentation did not carry the design to a second group.
- [The Theory Underlying Concept Maps and How to Construct Them](https://cmap.ihmc.us/docs/theory-of-concept-maps) - Read 2026-12-07 (by a researcher): a proposition is concept, linking phrase, concept; any linking phrase is allowed; cross-links join regions of a map
- [OCaml manual: optimisation with Flambda](https://ocaml.org/manual/latest/flambda.html) - From the known record (not opened 2026-12-07): Parsetree, Typedtree, Lambda, Flambda, Clambda, Cmm, then OCaml's own native backend
- [OSLC Requirements Management 2.1 vocabulary](https://docs.oasis-open.org/oslc-domains/oslc-rm/v2.1/cs01/part2-requirements-management-vocab/oslc-rm-v2.1-cs01-part2-requirements-management-vocab.html) - Read 2026-12-07 (by a researcher): a requirement's links - implementedBy, satisfiedBy, validatedBy, trackedBy, elaboratedBy, affectedBy, specifiedBy - as linked data
- [OWL 2 Web Ontology Language Primer](https://www.w3.org/TR/owl2-primer/) - Read 2026-12-07 (by a researcher): classes, individuals, object and data properties, subClassOf, disjointness, equivalence axioms
- [Pantograph: A Fluid and Typed Structure Editor](https://arxiv.org/abs/2411.16571) - Read 2026-12-07 (by a researcher): typed one-hole contexts make structure editing fluid; a user study; a prototype
- [Charles Sanders Peirce (Stanford Encyclopedia of Philosophy)](https://plato.stanford.edu/entries/peirce/) - Read 2026-12-07 (by a researcher): abduction proposes a hypothesis, deduction derives its consequences, induction tests them - the stages of inquiry
- [Interaction with Formal Mathematical Documents in Isabelle/PIDE](https://arxiv.org/pdf/1905.01735) - Read 2026-12-07 (by a researcher): a document model replaces the read-eval-print loop; the prover checks the document asynchronously and marks it up
- [ProjecturEd: one data structure, many editable views](https://discourse.julialang.org/t/projectured-one-data-structure-many-editable-views-with-an-ai-assistant/139707) - Read 2026-12-07 (by a researcher): September 2026; edits in any view become typed operations on the one data; early
- [Questions, Options, and Criteria: Elements of Design Space Analysis](https://www.taylorfrancis.com/chapters/edit/10.1201/9781003064053-4/questions-options-criteria-elements-design-space-analysis-allan-maclean-richard-young-victoria-bellotti-thomas-moran) - Read 2026-12-07 (by a researcher): questions, options, criteria and assessments of options against criteria
- [r7rs-benchmarks (ecraven)](https://github.com/ecraven/r7rs-benchmarks) - Read 2026-12-07 (last push 2026-02-03): the Scheme implementations benchmarked
- [rust-analyzer: syntax (rowan lossless trees)](https://github.com/rust-lang/rust-analyzer/blob/master/docs/book/src/contributing/syntax.md) - From the known record (not opened 2026-12-07): rust-analyzer parses Rust into a lossless rowan tree - every token, whitespace and comment kept - and builds its semantic model (HIR, types, names) over it; published as ra_ap_syntax and ra_ap_hir
- [Racket and Coalton repositories](https://github.com/coalton-lang/coalton) - Read 2026-12-07: Racket v9.3 2026-08-13 on Chez Scheme; Coalton, Hindley-Milner types with type classes on Common Lisp, commits through 2026-12-03, no main release
- [Rebuilding Racket on Chez Scheme (Experience Report)](https://doi.org/10.1145/3341642) - read 2026-12-09: Racket's C core replaced by Chez Scheme, the expander and I/O rewritten in Racket; it 'works well - as long as we're allowed a few patches to Chez Scheme'
- [racket/racket at tag v9.3: racket/src](https://github.com/racket/racket/tree/v9.3/racket/src) - read 2026-12-20: expander/ (read/, expand/, syntax/scope.rkt, compile/, extract/), schemify/ (known.rkt, inline.rkt, struct-convert.rkt, lift.rkt, jitify.rkt, interpret.rkt), cs/ (linklet.sls, rumble/, README.txt with the PLT_LINKLET_SHOW variables), thread/, io/, ChezScheme/ (Chez 10.5.0: s/cp0.ss, cptypes.ss, cpnanopass.ss 10,912 lines and 57 define-pass, cpprim.ss, np-languages.ss with 28 languages), bc/ (the old bytecode and JIT path, lightning/)
- [ReqIF 1.2](https://www.omg.org/spec/ReqIF) - Read 2026-12-07 (by a researcher): requirements exchange as XML: SpecObjects, typed SpecRelations; no standard for trace links into models or code
- [rescript-lang/rescript PR 5683: remove refmt and Reason syntax](https://github.com/rescript-lang/rescript/pull/5683) - Read 2026-12-07 (by a researcher): ReScript removed refmt and the Reason syntax; dropped in v11 - the skin became its own language
- [BuckleScript and Reason rebrand to ReScript](https://rescript-lang.org/bucklescript-rebranding) - Read 2026-12-07 (by a researcher): August 2020, ReScript reimplements Reason's syntax for JS; Reason stays for native OCaml
- [rev.ng decompiler (DEF CON 33)](https://infocondb.org/con/def-con/def-con-33/revng-decompiler) - Read 2026-12-07 (by a researcher): lifts machine code to LLVM IR and produces valid C - one IR under many instruction sets, the C not the one written
- [Rhombus: A New Spin on Macros without All the Parentheses](https://users.cs.utah.edu/~blg/publications/rhombus/faadffggkkmppst-oopsla-2023.html) - Read 2026-12-07 (by a researcher): Racket's macro power with infix shrubbery notation over the same core; modules of either syntax interoperate
- [.NET Compiler Platform (Roslyn) overview](https://github.com/dotnet/roslyn/blob/main/docs/wiki/Roslyn-Overview.md) - Read 2026-12-07 (by a researcher): full-fidelity syntax trees - every token, whitespace and comment - give back the original text exactly
- [Rhetorical Structure Theory](https://www.sfu.ca/rst/01intro/definitions.html) - Read 2026-12-07 (by a researcher): about 28 relations between a nucleus and a satellite (evidence, purpose, condition, result, contrast, elaboration, solutionhood...); an open set that has grown; analysts disagree on many
- [RFC 2603: Rust symbol name mangling v0](https://rust-lang.github.io/rfcs/2603-rust-symbol-name-mangling-v0.html) - From the known record (not opened 2026-12-07): _R symbols encode the path, crate disambiguator and generic arguments, so a name survives into the object file and demangles back (sum::sum_of_squares)
- [Overview of the compiler - Rust Compiler Development Guide](https://rustc-dev-guide.rust-lang.org/overview.html) - Read 2026-12-07: the query-driven pipeline and its crates - rustc_lexer and rustc_parse (tokens, AST), rustc_expand (macros), rustc_ast_lowering into rustc_hir, typeck, THIR built in rustc_mir_build, MIR in rustc_middle, rustc_borrowck, rustc_mir_transform, rustc_codegen_ssa then a backend; rustc_driver and rustc_interface run it
- [Publish first version of rustc_public on crates.io - Rust Project Goals 2026](https://goals.rust-lang.org/2026/rustc-public.html) - Read 2026-12-07: rustc_public (formerly Stable MIR) is a SemVer-minded API over MIR for tools, still imported with extern crate, no version, not on crates.io; publishing it is a 2026 goal; rustc_private breaks without notice and needs nightly
- [rust-lang/rustc_public: compiler intermediate representation usable by external tools](https://github.com/rust-lang/rustc_public) - Read 2026-12-07: project group active; aims at a SemVer-compliant API over MIR as the foundation for analysis tools
- [The rustdoc book: Unstable features](https://doc.rust-lang.org/nightly/rustdoc/unstable-features.html) - read 2026-12-02: --output-format json emits the experimental JSON format, tracking issue 76578; toolchain crates JSON available via the rust-docs-json component.
- [RyuJIT overview](https://github.com/dotnet/runtime/blob/main/docs/design/coreclr/jit/ryujit-overview.md) - From the known record (not opened 2026-12-07): CIL imported into HIR, then LIR, then linear-scan register allocation - the CLR's shared IR is CIL
- [Could we remove syntax rewriting options from Dotty?](https://contributors.scala-lang.org/t/could-we-remove-syntax-rewriting-options-from-dotty/6178) - Read 2026-12-07 (by a researcher): rewrite bugs and a proposal to remove the options; two styles split the community
- [Scala 3 syntax rewriting](https://docs.scala-lang.org/scala3/guides/migration/tooling-syntax-rewriting.html) - Read 2026-12-07 (by a researcher): -rewrite with -indent / -no-indent converts a codebase between braces and indentation, two passes each way
- [Conceptual dependency theory](https://en.wikipedia.org/wiki/Conceptual_dependency_theory) - Read 2026-12-07 (by a researcher): meaning as a few primitive acts (ATRANS, PTRANS, MTRANS ...) - 11 to 14 by different counts
- [schemedoc implementation-metadata](https://github.com/schemedoc/implementation-metadata) - Read 2026-12-07 (last push 2024-11-29): about 150 Scheme implementation names
- [Argumentation-based design rationale: what use at what cost?](https://dblp1.uni-trier.de/rec/journals/ijmms/ShumH94.html) - Read 2026-12-07 (by a researcher): weak evidence that argument notations are usable or useful; they sometimes help and sometimes impede reasoning
- [Thematic roles (Sowa)](https://jfsowa.com/ontology/thematic.htm) - Read 2026-12-07 (by a researcher): conceptual graphs of concept and relation nodes; roles AGNT, PTNT, INST, RSLT ...
- [sphinx-codelinks](https://pypi.org/project/sphinx-codelinks/) - Read 2026-12-07 (by a researcher): markers in code comments traced to sphinx-needs items - the link is stated in the code and checked to exist
- [StrictDoc user guide](https://strictdoc.readthedocs.io/en/latest/strictdoc_01_user_guide.html) - Read 2026-12-07 (by a researcher): requirements as text with links to source files; tracing to source still marked experimental
- [List of structural editors](https://github.com/yairchu/list-of-structural-editors) - Read 2026-12-07 (by a researcher): Isomorf (about 2017) showed a language in a syntax of the user's choice; Dion Systems showed projectional C-like views
- [Hold That Thought: A Somatic-Symbolic-Semantic Architecture for Shaping Ideas in Real Time (thesis proposal, MIT)](https://code.chuanqisun.com/master-thesis/) - discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it. Why talking in turns is indirect, what a handle is, the three parts and who interprets each; its studies are planned for spring 2027; read 2026-12-28
- [Swift Intermediate Language (SIL)](https://github.com/swiftlang/swift/blob/main/docs/SIL/SIL.md) - From the known record (not opened 2026-12-07): SIL is a high-level SSA IR between the AST and LLVM IR where ARC, ownership, definite initialisation and generic specialisation are done
- [SysML v2 release](https://github.com/systems-modeling/sysml-v2-release) - Read 2026-12-07 (by a researcher): adopted June 2025; requirement, satisfy, verify, derive; a textual and a graphical notation over one model; updated March 2026 for ISO submission
- [Toulmin model of argument](https://en.wikipedia.org/wiki/Toulmin_model_of_argument) - Read 2026-12-07 (by a researcher): claim, grounds, warrant, backing, qualifier, rebuttal (Toulmin 1958)
- [Unison 1.0](https://www.unison-lang.org/unison-1-0/) - read 2026-12-02: 1.0 listed under November 2025; code lives in a database, definitions identified by contents; C FFI was still underway; lists UCM, Share, Cloud, BYOC.
- [The big idea - Unison docs](https://www.unison-lang.org/docs/the-big-idea/) - read 2026-12-02: each definition is identified by a 512-bit SHA3 hash of its syntax tree with dependencies replaced by hashes; names are separately stored metadata; parse/typecheck cache is never invalidated; concedes the existing text-tool ecosystem is given up.
- [Unison Cloud](https://www.unison.cloud/) - read 2026-12-02: deploy services with a function call, typed transactional storage checked by the typechecker, BYOC clusters; no licence or price stated on the page.
- [Project workflows - Unison docs](https://www.unison-lang.org/docs/tooling/project-workflows/) - read 2026-12-02: projects, parent-child branches, lib.install into lib, upgrade between library versions, releases as immutable snapshots without history; patches not mentioned.
- [Unison codebase format v2 (docs/repoformats/v2.markdown)](https://github.com/unisonweb/unison/blob/trunk/docs/repoformats/v2.markdown) - read 2026-12-02: the v2 codebase format is a sqlite3 database with hash, text and object tables; some objects relational, term and decl components as blobs.
- [Update code - Unison docs](https://www.unison-lang.org/docs/usage-topics/workflow-how-tos/update-code/) - read 2026-12-02: update propagates to dependents; on failure all impacted terms open in a scratch file on a temporary branch; upgrade and merge follow the same pattern with upgrade.commit and merge.commit.
- [Verso Blueprint](https://github.com/leanprover/verso-blueprint) - Read 2026-12-07 (by a researcher): labelled nodes with several realisations (Lean, Rocq, Rust), uses of the statement kept apart from uses of the proof, progress read from Lean, JSON export; last commit date not checked
- [Explorable Explanations](https://worrydream.com/ExplorableExplanations/) - Read 2026-12-07 (by a researcher): reactive documents - the reader changes a parameter and the explanation recomputes; no general tool followed
- [Up and Down the Ladder of Abstraction](https://worrydream.com/LadderOfAbstraction/) - Read 2026-12-07 (by a researcher): understanding a system by moving deliberately between levels of abstraction, interactively, on a running model
- [Argumentation Schemes](https://www.cambridge.org/core/books/argumentation-schemes/9AE7E4E6ABDE690565442B2BD516A8B6) - Read 2026-12-07 (by a researcher): schemes of argument, each with critical questions; practical reasoning goes from a goal to an action
- [WASI 0.3](https://bytecodealliance.org/articles/WASI-0.3) - Read 2026-12-07 (by a researcher): async in the Component Model, ratified June 2026 - languages meet at typed interfaces, not one program structure
- [WASI roadmap](https://wasi.dev/roadmap) - read 2026-12-02: WASI 0.2.0 shipped January 2024; 0.3.0 on 2026-06-11 with async func, stream and future; 0.3.2 on 2026-10-13; Wasmtime 46 and later enable 0.3 by default; no date for 1.0.
- [List of Lisp-family programming languages](https://en.wikipedia.org/wiki/List_of_Lisp-family_programming_languages) - Read 2026-12-07 via the API: Lisp dialects, historical ones included
- [The WebAssembly Component Model: WIT reference](https://component-model.bytecodealliance.org/design/wit.html) - read 2026-12-02: WIT defines only contracts: interfaces, worlds with imports and exports, versioned packages, records, variants, flags, resources with own and borrow handles; no user-defined generics, no package resolution.
- [Zig devlog 2025](https://ziglang.org/devlog/2025/) - Read 2026-12-07 (by a researcher): the self-hosted x86_64 backend is the debug default since 2025-06-08 (not Windows); hello world 918 ms to 275 ms; the compiler builds in 20 s instead of 75 s; 1987 behaviour tests pass vs 1980 with LLVM; aarch64 backend 79%

</details>

