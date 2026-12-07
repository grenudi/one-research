<!-- Generated from data/ by tad. Do not edit by hand. -->

# Layers

<a id="rust-source-text"></a>
### Source text

Pos
: 0

Stage
: front

Defined
: The program as the author wrote it: a UTF-8 file of characters, with layout and comments.

Form
: fn sum_of_squares(xs: &[u32]) -> u32 { xs.iter().map(|x| x * x).sum() } - 11 lines, 4 of them comments or attributes

Excerpt
: research/a-program-composition/2026-12-07/layers/00-sum.rs

Defined in
: the file; rustc_span's SourceMap keeps it for spans and messages

Performed by
: the author, an editor

Keeps
: everything: names, layout, comments, macros as written

Reverse
: yes

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07

Checked on
: 2026-12-07


<a id="rust-tokens"></a>
### Tokens and token trees

Pos
: 1

Stage
: front

Defined
: The text cut into words - identifiers, punctuation, literals - and grouped by brackets into trees; what a macro receives.

Form
: Ident fn / Ident sum_of_squares / Group Parenthesis [Ident xs, Punct :, Punct &, Group Bracket [Ident u32]] / Punct - Joint, Punct > Alone ...

Excerpt
: research/a-program-composition/2026-12-07/layers/01-tokens.txt

Defined in
: compiler/rustc_lexer (raw tokens, comments and whitespace included), compiler/rustc_parse/src/lexer (token trees), library/proc_macro (TokenStream)

Performed by
: rustc's lexer; rustc has no flag that prints tokens, so a 15-line proc macro printed the TokenStream it was given (research/a-program-composition/2026-12-07/layers/01-tokens-dump-macro.rs)

Keeps
: every word and its span; -> is two puncts joined

Loses
: whitespace and plain comments (rustc_lexer sees them, token trees drop them; doc comments become attributes)

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview

Checked on
: 2026-12-07


<a id="rust-ast"></a>
### AST

Pos
: 2

Stage
: front

Defined
: The abstract syntax tree: items, signatures, expressions as written, each node with an id and a span; macro calls still unexpanded.

Form
: Fn { ident: sum_of_squares, sig: FnSig { decl: FnDecl { inputs: [Param { ty: Ref(Slice(u32)) }] } }, body: MethodCall(MethodCall(MethodCall(xs.iter).map).sum) } - 755 lines for 11 of text

Excerpt
: research/a-program-composition/2026-12-07/layers/02-ast-tree-excerpt.txt

Defined in
: compiler/rustc_ast (the types), compiler/rustc_parse (the parser)

Performed by
: rustc -Z unpretty=ast-tree sum.rs (RUSTC_BOOTSTRAP=1 on a stable rustc)

Keeps
: the program as written: names, paths, macro calls, sugar

Loses
: comments and layout (the pretty-printer re-reads comments from the source file by position)

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview

Checked on
: 2026-12-07


<a id="rust-expanded"></a>
### Expanded AST, names resolved

Pos
: 3

Stage
: front

Defined
: The AST after every macro has run and every name is tied to what it means; the prelude is injected.

Form
: vec![1, 2, 3, 4] became ::alloc::boxed::box_assume_init_into_vec_unsafe(::alloc::intrinsics::write_box_via_move(Box::new_uninit(), [1, 2, 3, 4])); the comment printed beside it landed on the wrong line

Excerpt
: research/a-program-composition/2026-12-07/layers/03-expanded.rs

Defined in
: compiler/rustc_expand, compiler/rustc_resolve, compiler/rustc_builtin_macros

Performed by
: rustc -Z unpretty=expanded

Keeps
: names, items, types as written

Loses
: what was written as a macro: vec! is gone into the code it made; comments are not in the tree (printed back by position, misplaced here)

Reverse
: no

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview

Checked on
: 2026-12-07


<a id="rust-hir"></a>
### HIR

Pos
: 4

Stage
: front

Defined
: The high-level IR: the expanded AST desugared - for loops into loop and match, ? into match, async into coroutines - with attributes parsed and elided lifetimes made explicit; the unit the compiler's queries work on.

Form
: #[attr = Inline(Never)] fn sum_of_squares(xs: &'_ [u32]) -> u32 { ... } - 1260 lines as a tree

Excerpt
: research/a-program-composition/2026-12-07/layers/04-hir.rs

Defined in
: compiler/rustc_ast_lowering (AST to HIR), compiler/rustc_hir (the types)

Performed by
: rustc -Z unpretty=hir, -Z unpretty=hir-tree

Keeps
: names, items, the shape of expressions

Loses
: the sugar as written (a for loop is no longer a for loop)

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview

Checked on
: 2026-12-07


<a id="rust-thir"></a>
### THIR

Pos
: 5

Stage
: front

Defined
: The typed HIR of one body: every expression carries its type, method calls are calls of one resolved function, auto-references and dereferences are explicit.

Form
: Call { ty: FnDef(core::iter::traits::iterator::Iterator::sum, [Map<slice::Iter<u32>, Closure(sum_of_squares::{closure#0})>, u32]) } - 908 lines

Excerpt
: research/a-program-composition/2026-12-07/layers/05-thir-tree-excerpt.txt

Defined in
: compiler/rustc_middle/src/thir.rs (the types), compiler/rustc_mir_build/src/thir (built), compiler/rustc_hir_typeck (the types inferred)

Performed by
: rustc -Z unpretty=thir-tree, -Z unpretty=thir-flat

Keeps
: every type, every resolved method, closures as their own types

Loses
: method-call syntax and inference holes: all is explicit

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview

Checked on
: 2026-12-07


<a id="rust-mir-built"></a>
### MIR, as built

Pos
: 6

Stage
: middle

Defined
: The mid-level IR: each body a control-flow graph of basic blocks, each of statements on places (_0, _1, _2) and one terminator - a call, a return, a jump - with unwind edges; the closure is its own body. Borrow checking runs here.

Form
: bb0: _3 = core::slice::<impl [u32]>::iter(copy _1) -> [return: bb1, unwind continue]; bb1: _2 = <Iter<u32> as Iterator>::map(move _3, const ZeroSized) ...; closure: _0 = <&u32 as Mul>::mul(copy _2, copy _2)

Excerpt
: research/a-program-composition/2026-12-07/layers/06-mir-built.txt

Defined in
: compiler/rustc_middle/src/mir (the types), compiler/rustc_mir_build (THIR to MIR), compiler/rustc_borrowck

Performed by
: rustc -Z unpretty=mir (or --emit=mir)

Keeps
: types, debug names (debug xs => _1), spans, generics

Loses
: expressions as a tree: now blocks and temporaries

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview,rustc-public-goal-2026

Checked on
: 2026-12-07


<a id="rust-mir-optimised"></a>
### MIR, optimised and made monomorphic

Pos
: 7

Stage
: middle

Defined
: MIR after rustc's own passes - inlining, GVN, simplification, storage markers - then collected per concrete type (monomorphisation): the last form that is still Rust's.

Form
: iter, map and sum inlined into one call of Iterator::fold with the closure; 105 lines grew to 293, mostly inlining scopes

Excerpt
: research/a-program-composition/2026-12-07/layers/07-mir-optimised.txt

Defined in
: compiler/rustc_mir_transform (the passes), compiler/rustc_monomorphize (the instances to generate)

Performed by
: rustc -O -Z unpretty=mir

Keeps
: Rust types, borrow-checked places, debug names

Loses
: the calls it inlined, as calls

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview

Checked on
: 2026-12-07


<a id="llvm-ir-unoptimised"></a>
### LLVM IR, as rustc hands it over

Pos
: 8

Stage
: back

Defined
: LLVM's language-neutral IR: functions of typed SSA values (i32, i64, ptr, vectors) in basic blocks, with attributes; rustc writes what Rust guarantees as attributes LLVM can use.

Form
: define internal fastcc noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1)

Excerpt
: research/a-program-composition/2026-12-07/layers/08-llvm-ir-before-passes.ll

Defined in
: compiler/rustc_codegen_ssa (backend-neutral), compiler/rustc_codegen_llvm (writes LLVM IR through LLVM's C++ API)

Performed by
: rustc -O -C no-prepopulate-passes --emit=llvm-ir

Keeps
: the name, mangled (v0: _R...), and what references promise: noalias, nonnull, readonly, the length's range

Loses
: Rust's types (u32 is i32, &[u32] is a pointer and a length), traits, generics, lifetimes, ownership

Reverse
: no

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,rust-v0-mangling

Checked on
: 2026-12-07


<a id="llvm-passes"></a>
### LLVM optimisation passes

Pos
: 9

Stage
: back

Defined
: The middle end shared by every LLVM language: a fixed pipeline of passes, each rewriting the IR - inline, simplify, combine, vectorise.

Form
: default<O3>: 1626 pass runs, 176 changed the IR; LoopVectorize turned the loop into two <4 x i32> multiplies per step and a reduction

Excerpt
: research/a-program-composition/2026-12-07/layers/09-llvm-passes-that-changed-it.txt

Defined in
: llvm/lib/Passes/PassBuilderPipelines.cpp (the pipeline), llvm/lib/Transforms (the passes; LoopVectorize in Transforms/Vectorize)

Performed by
: inside rustc at -O; shown by opt -passes='default<O3>' -debug-pass-manager / -print-changed=quiet

Keeps
: the function's meaning under LLVM's rules

Loses
: the loop as written; iterator and closure are gone

Reverse
: no

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07,llvm-new-pm

Checked on
: 2026-12-07


<a id="llvm-ir-optimised"></a>
### LLVM IR, optimised

Pos
: 10

Stage
: back

Defined
: The IR the backend receives; for this function it is the same shape clang makes from the same loop in C.

Form
: vector.body: %wide.load = load <4 x i32>; %3 = mul <4 x i32> %wide.load, %wide.load; ... middle.block: call i32 @llvm.vector.reduce.add.v4i32; then a scalar tail loop

Excerpt
: research/a-program-composition/2026-12-07/layers/10-llvm-ir-optimised.ll

Defined in
: llvm/include/llvm/IR (the IR), llvm/lib/Bitcode (its binary form)

Performed by
: rustc -O --emit=llvm-ir

Keeps
: the mangled name, the arithmetic

Loses
: any sign of Rust: the C version's IR has the same vector loop

Reverse
: no

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07

Checked on
: 2026-12-07


<a id="llvm-globalisel"></a>
### GlobalISel (generic machine IR)

Pos
: 11

Stage
: back

Defined
: LLVM's newer instruction selector: the whole function in generic machine instructions with sized types, legalised, given register banks, then selected - default on AArch64 at -O0, an option on x86.

Form
: %17:_(<4 x s32>) = G_LOAD %16(p0); %22:_(<4 x s32>) = G_MUL %17, %17; %24:_(<4 x s32>) = G_ADD %22, %13

Excerpt
: research/a-program-composition/2026-12-07/layers/11-globalisel-irtranslator.mir

Defined in
: llvm/lib/CodeGen/GlobalISel (IRTranslator, Legalizer, RegBankSelect, InstructionSelect), llvm/lib/Target/X86/GISel

Performed by
: llc -O2 -global-isel -stop-after=irtranslator | legalizer | regbankselect | instruction-select

Keeps
: operations and sizes; IR value names as comments

Loses
: IR types beyond their size

Reverse
: no

Toolchain
: rustc-llvm

Observed
: LLVM 23.1.5 llc on grig, 2026-12-07

Sources
: composition-run-2026-12-07,llvm-globalisel-doc,llvm-mir-langref

Checked on
: 2026-12-07


<a id="llvm-selectiondag"></a>
### SelectionDAG to machine instructions

Pos
: 12

Stage
: back

Defined
: x86's default selector: each block becomes a graph of operations, legalised for the target, combined, and matched against the target's TableGen patterns, giving machine instructions on virtual registers.

Form
: %29:vr128 = PMULUDQrr %27, %27; %30:vr128 = PSHUFDri killed %29, -24 - SSE2 has no 32-bit vector multiply, so mul <4 x i32> became two pmuludq and shuffles

Excerpt
: research/a-program-composition/2026-12-07/layers/12-machineinstr-after-selectiondag.mir

Defined in
: llvm/lib/CodeGen/SelectionDAG, llvm/lib/Target/X86/X86ISelLowering.cpp and X86ISelDAGToDAG.cpp, llvm/lib/Target/X86/X86InstrInfo.td (TableGen patterns)

Performed by
: llc -O2 -stop-after=finalize-isel; the DAG itself prints only on an LLVM built with assertions (-debug-only=isel), which this llc refuses

Keeps
: operations, target opcodes

Loses
: target independence

Reverse
: no

Toolchain
: rustc-llvm

Observed
: LLVM 23.1.5 llc on grig, 2026-12-07

Sources
: composition-run-2026-12-07,llvm-codegen-doc,llvm-mir-langref

Checked on
: 2026-12-07


<a id="llvm-machineinstr"></a>
### MachineInstr after register allocation

Pos
: 13

Stage
: back

Defined
: The machine instructions after the machine passes - scheduling, coalescing, greedy register allocation, prologue and epilogue: physical registers, no SSA.

Form
: renamable $ecx = MOV32r0 implicit-def dead $eflags; CMP64ri32 renamable $rsi, 8; JCC_1 %bb.4, 3 - 203 machine passes in llc's pipeline

Excerpt
: research/a-program-composition/2026-12-07/layers/13-machineinstr-after-regalloc.mir

Defined in
: llvm/lib/CodeGen (RegAllocGreedy.cpp, MachineScheduler.cpp, PrologEpilogInserter.cpp ...), llvm/lib/Target/X86

Performed by
: llc -O2 -stop-after=virtregrewriter; -debug-pass=Structure lists the passes

Keeps
: instructions, block layout

Loses
: virtual values: one register now holds many

Reverse
: no

Toolchain
: rustc-llvm

Observed
: LLVM 23.1.5 llc on grig, 2026-12-07

Sources
: composition-run-2026-12-07,llvm-codegen-doc

Checked on
: 2026-12-07


<a id="llvm-mc"></a>
### MC: instructions as bytes

Pos
: 14

Stage
: back

Defined
: The machine-code layer: each instruction an opcode with operands (MCInst), encoded to its bytes, or printed as assembly.

Form
: movl (%rdi,%rcx,4), %edx  # encoding: [0x8b,0x14,0x8f]  <MCInst MOV32rm <Reg:EDX> <Reg:RDI> <Imm:4> <Reg:RCX>>; imull %edx, %edx = 0f af d2

Excerpt
: research/a-program-composition/2026-12-07/layers/14-mc-inst-encoding.s

Defined in
: llvm/lib/MC, llvm/lib/Target/X86/MCTargetDesc (X86MCCodeEmitter.cpp), llvm/lib/Target/X86/X86AsmPrinter.cpp

Performed by
: llc -O2 -asm-show-inst -show-mc-encoding; rustc --emit=asm (research/a-program-composition/2026-12-07/layers/15-assembly.s)

Keeps
: every instruction exactly; labels and symbol names

Loses
: structure: blocks are now addresses

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: LLVM 23.1.5 on grig, 2026-12-07

Sources
: composition-run-2026-12-07,llvm-codegen-doc

Checked on
: 2026-12-07


<a id="elf-object"></a>
### Object file

Pos
: 15

Stage
: object

Defined
: A relocatable ELF file: machine code in sections (one per function here), a symbol table, and relocations - holes the linker fills with addresses it alone knows.

Form
: sum.o, 5,104 bytes, 28 sections, 28 relocations (R_X86_64_PLT32, GOTPCREL to std); .text._RNvCs3ffa20hPz6a_3sum14sum_of_squares: 8b 14 8f mov (%rdi,%rcx,4),%edx

Excerpt
: research/a-program-composition/2026-12-07/layers/16-object-file.txt

Defined in
: llvm/lib/MC/ELFObjectWriter.cpp; the ELF format (System V gABI, x86-64 psABI)

Performed by
: rustc --emit=obj; shown by readelf -S -r, objdump -dr

Keeps
: symbols (mangled names), code, data

Loses
: everything above the instruction

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07

Checked on
: 2026-12-07


<a id="link"></a>
### Linking

Pos
: 16

Stage
: link

Defined
: The objects of the program and of std joined into one file: symbols resolved, sections merged, relocations filled; for a dynamic executable, what is left for the loader is listed.

Form
: rustc runs x86_64-linux-gnu-gcc with its objects, a symbols.o and std's rlibs statically (-Wl,-Bstatic ... libstd-*.rlib), -Wl,--as-needed, then libgcc_s and libc dynamically

Excerpt
: research/a-program-composition/2026-12-07/layers/17-link-command.txt

Defined in
: compiler/rustc_codegen_ssa/src/back/link.rs (builds the command), the system linker (GNU ld or lld through cc)

Performed by
: rustc's driver calls cc; shown by rustc --print link-args

Keeps
: symbols (unless stripped: -C strip=symbols took the file from 438,600 to 334,000 bytes and left no names)

Loses
: the boundaries between crates

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07

Checked on
: 2026-12-07


<a id="elf-executable"></a>
### ELF executable

Pos
: 17

Stage
: link

Defined
: The program as a file the kernel can run: a header, program headers that say what to map where, the interpreter to start, the libraries it needs.

Form
: DYN (position-independent), entry 0x14650, 12 program headers: INTERP /lib64/ld-linux-x86-64.so.2, LOAD R / R E / RW / RW, NEEDED libgcc_s.so.1, libc.so.6; 438,600 bytes, 1,079 symbols

Excerpt
: research/a-program-composition/2026-12-07/layers/18-elf.txt

Defined in
: the System V ABI and its x86-64 supplement; produced by the linker

Performed by
: the linker; shown by readelf -h -l -d, ldd

Keeps
: code, data, symbols, unwind tables (.eh_frame)

Loses
: nothing more than the object files lost

Reverse
: partly

Toolchain
: rustc-llvm

Observed
: rustc 1.100.1 (LLVM 23.1.5) on grig, x86_64 znver2, Linux 7.3.7, 2026-12-07

Sources
: composition-run-2026-12-07

Checked on
: 2026-12-07


<a id="kernel-exec"></a>
### execve: the kernel maps the file

Pos
: 18

Stage
: load

Defined
: The kernel reads the program headers, maps each LOAD segment with its rights, maps the interpreter, builds the stack - arguments, environment, the auxiliary vector - and jumps to the interpreter.

Form
: AT_PHDR 0x55e43c7fa040, AT_ENTRY 0x55e43c80e650, AT_BASE 0x7f0cae99b000 (ld.so), AT_PAGESZ 4096, AT_HWCAP 0x178bfbff, AT_RANDOM ...

Excerpt
: research/a-program-composition/2026-12-07/layers/19-loader.txt

Defined in
: linux fs/exec.c and fs/binfmt_elf.c

Performed by
: execve(2); shown by LD_SHOW_AUXV=1 ./sum

Keeps
: the file's segments, as pages

Loses
: the file's sections (only segments are mapped)

Reverse
: partly

Toolchain
: linux

Observed
: Linux 7.3.7-cachyos on grig, 2026-12-07

Sources
: composition-run-2026-12-07,linux-binfmt-elf

Checked on
: 2026-12-07


<a id="dynamic-loader"></a>
### ld.so: libraries, relocations, start

Pos
: 19

Stage
: load

Defined
: The dynamic loader finds the needed libraries, maps them, fills the remaining relocations, runs their initialisers, then enters the program: _start, __libc_start_main, C main, Rust's lang_start, sum::main.

Form
: find library=libgcc_s.so.1, search cache=/etc/ld.so.cache; 221 relocations and 578 relative ones; 68,763 cycles in the loader; calling init: libc.so.6; initialize program: ./sum

Excerpt
: research/a-program-composition/2026-12-07/layers/19-loader.txt

Defined in
: glibc elf/rtld.c and elf/dl-*.c; Rust's std/src/rt.rs (lang_start)

Performed by
: /lib64/ld-linux-x86-64.so.2; shown by LD_DEBUG=libs,statistics ./sum

Keeps
: the program's code as mapped

Loses
: nothing

Reverse
: partly

Toolchain
: linux

Observed
: glibc on grig, 2026-12-07

Sources
: composition-run-2026-12-07,glibc-rtld

Checked on
: 2026-12-07


<a id="cpu"></a>
### The CPU runs the bytes

Pos
: 20

Stage
: run

Defined
: The processor fetches the bytes at the instruction pointer, decodes and executes them; arguments arrive in registers by the System V calling convention.

Form
: breakpoint at sum::sum_of_squares: rdi = 0x5555555a8d50 (the heap holding 1 2 3 4), rsi = 4; bytes 48 85 f6 = test %rsi,%rsi; 4 < 8 takes the scalar loop; exit status 30

Excerpt
: research/a-program-composition/2026-12-07/layers/20-cpu-gdb.txt

Defined in
: the x86-64 instruction set (AMD64 manuals); the process's mappings (r-xp of the file at 0x555555568000)

Performed by
: the CPU; shown by gdb -batch (break, info registers, x/16xb $pc, info proc mappings)

Keeps
: only what runs

Loses
: names, unless the symbol table stays

Reverse
: partly

Toolchain
: linux

Observed
: AMD znver2 on grig, 2026-12-07

Sources
: composition-run-2026-12-07

Checked on
: 2026-12-07


<a id="cranelift-clif"></a>
### Cranelift: CLIF to machine code

Pos
: 8

Stage
: back

Defined
: Rust's other backend: monomorphic MIR into Cranelift's IR (CLIF), optimised by an e-graph, lowered by ISLE rules into VCode, registers by regalloc2, then machine code - built for compile speed, not peak code.

Form
: not run here: Arch's rustc has no codegen-backends folder; it ships as the nightly rustup component rustc-codegen-cranelift-preview

Defined in
: compiler/rustc_codegen_cranelift; wasmtime's cranelift/codegen (ISLE rules in .isle files), regalloc2

Performed by
: rustc -Z codegen-backend=cranelift (nightly)

Keeps
: the function's meaning

Loses
: the deeper optimisations (no loop vectoriser); debug info was missing in 2025H2

Reverse
: no

Toolchain
: rustc-cranelift

Observed
: tried 2026-12-07 on grig: error: failed to find a codegen-backends folder

Sources
: cg-clif-goal-2025h2,cg-clif-goal-2026,cranelift-isle

Checked on
: 2026-12-07


<a id="gcc-libgccjit"></a>
### GCC: libgccjit to GIMPLE and RTL

Pos
: 8

Stage
: back

Defined
: Rust through GCC's backend: monomorphic MIR handed to libgccjit, which builds GCC's GIMPLE, optimises it, lowers to RTL and assembly - to reach the targets LLVM lacks.

Form
: not run here: no libgccjit on this machine

Defined in
: compiler/rustc_codegen_gcc; GCC's gcc/jit, GIMPLE and RTL passes

Performed by
: rustc -Z codegen-backend=gcc with a libgccjit built for it

Keeps
: the function's meaning

Loses
: nothing known beyond LLVM's; experimental

Reverse
: no

Toolchain
: rustc-gcc

Observed
: tried 2026-12-07 on grig: no libgccjit installed

Sources
: lwn-rust-gcc-2026,gcc-internals

Checked on
: 2026-12-07
