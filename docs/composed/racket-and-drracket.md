# Racket, DrRacket and Scribble, seen from where we stand

**The question.** Racket is a Lisp-family language built to make languages. DrRacket is its IDE, and Scribble is its way of writing documents as programs. The author asked what they are seen from where this project stands. How does Racket turn text into machine code, and how much of that can a program reach? What is its runtime, against the JVM's and Rust's? Why is DrRacket slow? Which of its features resemble what we are building: arrows from each definition to its uses drawn in the code, a drawn graph of modules, no file tree? And how does Scribble compare with our own way of keeping knowledge (typed tables, named queries, pages written by queries)?

**The answer.** Racket already does one thing we are after. Its compiler works out what every name means, and every tool asks the compiler instead of searching the text: the arrows, renaming, the documentation boxes, Scribble's links, the module graph. Many notations (Racket, Typed Racket, Scribble, Rhombus, the teaching languages) share one meaning. Its cost is the same design: after every edit DrRacket rebuilds the whole picture from the text, 4.5 seconds for a 6,000-line file here, and its editor and GUI are written in Racket over GTK, 3 seconds and 578 MB to open. Racket itself starts in 70 ms. Scribble is better than our pages for writing and for documenting code; ours are better for facts that can be asked, checked and dated. So we take Racket's ideas, not Racket: its arrows become the first thing the lens shows for a Rust program, asked of rust-analyzer and kept up to date by each edit instead of rebuilt.

**What comes next.** The lens's owner gets the arrows view as its first piece of work. A test in this research states what that view must do. Today the arrows come out right, so that part passes. Keeping them up to date from the edit alone fails, because rust-analyzer still has to be handed the whole file; that is the same gap the lens's earlier work already left open. The tad engine's owner is offered shared pieces for composed pages, Scribble's lesson.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q racket-and-drracket`, 2026-12-20) - 5 layers of Racket's and 5 of Chez Scheme's, printed for one function on the author's desktop; 21 timings; 19 features of DrRacket, 13 of them shot; 13 aspects of Scribble beside tad; 7 findings; 30 sources, each read on the day it names. It builds on [how Rust compiles](how-is/compilation-lowering-pipeline.md), [Clojure and the JVM](clojure-lowering-chain.md) (the JVM open at bytecode, closed at its JIT), [altering the lowering chain](altering-lowering-chain.md) (Rust open at its ends), [the lens](concepts/lens.md) (join where a shape is made), [a program's composition](a-program-composition.md) (a dialect is a notation over one meaning), [event Lisps](event-lisps-and-layers.md) and [a Lisp for one](lisp.md) (not yet). Everything was run on Racket 9.3 [cs] as Arch packages it, with nothing installed; the material - printouts, scripts, screenshots - is in [research/racket-and-drracket/2026-12-20](../../research/racket-and-drracket/2026-12-20/).*

## 1. Three chains, and where a program enters its own

Left, Rust's chain as rustc and LLVM have it; middle, Racket's own layers handing over to Chez Scheme's at the schemified lambda; right, Clojure's and the JVM's, from [the Clojure page](clojure-lowering-chain.md). Each layer is coloured by how a program of that chain reaches it from inside: green on stable, yellow only watched (an undocumented debug variable, an internal class), orange on nightly, red not at all.

```mermaid
flowchart TB
    subgraph R["Rust: rustc and LLVM"]
        rust_source_text["Source text"]
        rust_tokens["Tokens and token trees"]
        rust_ast["AST"]
        rust_expanded["Expanded AST, names resolved"]
        rust_hir["HIR"]
        rust_thir["THIR"]
        rust_mir_built["MIR, as built"]
        rust_mir_optimised["MIR, optimised and made monomorphic"]
        llvm_ir_unoptimised["LLVM IR, as rustc hands it over"]
        llvm_passes["LLVM optimisation passes"]
        llvm_ir_optimised["LLVM IR, optimised"]
        llvm_globalisel["GlobalISel (generic machine IR)"]
        llvm_selectiondag["SelectionDAG to machine instructions"]
        llvm_machineinstr["MachineInstr after register allocation"]
        llvm_mc["MC: instructions as bytes"]
        elf_object["Object file"]
        link["Linking"]
        elf_executable["ELF executable"]
        rust_source_text --> rust_tokens --> rust_ast --> rust_expanded --> rust_hir --> rust_thir --> rust_mir_built --> rust_mir_optimised --> llvm_ir_unoptimised --> llvm_passes --> llvm_ir_optimised --> llvm_globalisel --> llvm_selectiondag --> llvm_machineinstr --> llvm_mc --> elf_object --> link --> elf_executable
    end
    subgraph K["Racket 9.3 CS"]
        rkt_source_text["Source text with its #lang"]
        rkt_read_syntax["Syntax objects: read, not yet expanded"]
        rkt_fully_expanded["Fully expanded program: kernel forms with scopes"]
        rkt_linklet["Linklets: a module as S-expression bundles"]
        rkt_schemified["Schemified: a linklet made a Chez Scheme lambda"]
        rkt_source_text --> rkt_read_syntax --> rkt_fully_expanded --> rkt_linklet --> rkt_schemified
    end
    subgraph C["Chez Scheme 10.5, inside Racket"]
        chez_cp0["Chez's source optimizer: cp0, cptypes, cpletrec"]
        chez_nanopass["The nanopass back end: about 40 passes over 28 languages"]
        chez_assembly["Machine code for x86-64, shown as Chez's assembly"]
        chez_compiled_zo["Compiled .zo: machine code in fasl, or machine-independent"]
        chez_running["Running: native code over Chez's collector, Racket's threads in engines"]
        chez_cp0 --> chez_nanopass --> chez_assembly --> chez_compiled_zo --> chez_running
    end
    subgraph J["Clojure on the JVM"]
        clj_source_text["Source text"]
        clj_read_forms["Read forms: the program as data"]
        clj_macroexpanded["Macroexpanded forms"]
        clj_analyzed_exprs["Analyzed Expr graph"]
        clj_bytecode["JVM bytecode: one class per fn"]
        jvm_loaded_classes["Loaded, verified, linked classes"]
        jvm_interpreted["Interpreted, with profiles"]
        jvm_c1_ir["C1: HIR and LIR, the quick JIT"]
        jvm_c2_sea_of_nodes["C2: the Sea of Nodes, the optimizing JIT"]
        jvm_machine_code["Machine code in the code cache, and deoptimization"]
        jvm_heap_gc["The heap and its collector"]
        clj_source_text --> clj_read_forms --> clj_macroexpanded --> clj_analyzed_exprs --> clj_bytecode --> jvm_loaded_classes --> jvm_interpreted --> jvm_c1_ir --> jvm_c2_sea_of_nodes --> jvm_machine_code --> jvm_heap_gc
    end
    rkt_schemified ==> chez_cp0
    langs(["Typed Racket, Scribble, Rhombus, the teaching languages: each a #lang"]) ==> rkt_read_syntax
    classDef open fill:#cdeccd,stroke:#2e7d32
    classDef peek fill:#fff1bf,stroke:#b58900
    classDef nightly fill:#ffd8b0,stroke:#e65100
    classDef closed fill:#f6d0d0,stroke:#b71c1c
    class chez_cp0 peek
    class chez_nanopass peek
    class chez_assembly peek
    class chez_compiled_zo open
    class chez_running open
    class clj_source_text open
    class clj_read_forms open
    class clj_macroexpanded open
    class clj_analyzed_exprs peek
    class clj_bytecode open
    class jvm_loaded_classes open
    class jvm_interpreted closed
    class jvm_c1_ir closed
    class jvm_c2_sea_of_nodes closed
    class jvm_machine_code closed
    class jvm_heap_gc closed
    class rkt_source_text open
    class rkt_read_syntax open
    class rkt_fully_expanded open
    class rkt_linklet open
    class rkt_schemified peek
    class rust_source_text open
    class rust_tokens open
    class rust_ast open
    class rust_expanded nightly
    class rust_hir nightly
    class rust_thir nightly
    class rust_mir_built nightly
    class rust_mir_optimised nightly
    class llvm_ir_unoptimised open
    class llvm_passes open
    class llvm_ir_optimised open
    class llvm_globalisel closed
    class llvm_selectiondag closed
    class llvm_machineinstr closed
    class llvm_mc open
    class elf_object open
    class link open
    class elf_executable open
```

*What to see: Racket is open from the top all the way through its expansion - the reader, the macros, the fully expanded program with every binding - and again at the linklet, which a program may write by hand; below that it is yellow, watched by debug variables but changed by nothing. Rust keeps the same middle (expansion, name resolution) inside rustc, behind nightly; the JVM is closed at the top of its own chain and open at bytecode. Racket's many languages all enter at the same green box: the reader.*

## 2. Racket's layers and Chez Scheme's, one function through them

The function: `#lang racket/base (provide add) (define (add a b) (+ a b))`, printed at each layer into [layers/](../../research/racket-and-drracket/2026-12-20/layers/) by the `PLT_LINKLET_SHOW` variables of `racket/src/cs/README.txt`, `raco expand` and the scripts beside the printouts. Paths are in [racket/racket at v9.3](https://github.com/racket/racket/tree/v9.3/racket/src). Back: whether the layer above can be had back from it. Reached: how a Racket program reaches the layer from inside, and with what.

| Layer | What it is | Seen as | Defined in | Back | Reached from inside | With | Who does it |
|---|---|---|---|:-:|---|---|---|
| Racket 0. **Source text with its #lang** | The module as the author wrote it: characters in a .rkt file whose first line names the language that reads the rest (#lang racket/base). | `#lang racket/base (provide add) (define (add a b) (+ a b))` | the .rkt file; a module's name is its path (racket/src/expander/namespace/, the module name resolver) | yes | stable: read and written as a file, like any program's text; a language may define what its text is | file ports; DrRacket's text%; #lang | every editor |
| Racket 1. **Syntax objects: read, not yet expanded** | The reader turns text into data wrapped as syntax objects: each datum with its source location, properties and an empty set of scopes. #lang names the reader; a readtable or a #lang may read any notation into these same objects. | `#<syntax:add.rkt::7 (module add racket/base (#%module-begin (provide add) (define (add a b) (+ a b))))>` | racket/src/expander/read/ (main.rkt, readtable.rkt, language.rkt for #lang and #reader), syntax/module-reader for a language's reader | partly | stable: written by the program itself: a #lang or readtable reads any notation into syntax objects, and read-syntax returns them as values | read-syntax, make-readtable, syntax/module-reader, #reader | every #lang: scribble/manual (@-expressions), Rhombus (shrubbery notation), the teaching languages, Datalog, Typed Racket |
| Racket 2. **Fully expanded program: kernel forms with scopes** | The expander runs every macro, phase by phase, until only the kernel forms are left (define-values, lambda, #%app, if, let-values ...). Each identifier carries its set of scopes, and a binding is the one whose scopes are the largest subset of the use's (Flatt 2016). Here the bindings are known: + is racket/base's, imported from '#%runtime. | `(define-values (add) (lambda (a b) (#%app + a b)))` | racket/src/expander/ (expand/ for module.rkt, local-expand.rkt; syntax/scope.rkt for scope sets; namespace/); the expander is written in Racket and flattened by extract/ into one linklet the runtime carries | partly | stable: written by the program itself: macros run at compile-time phases and see and make syntax objects; expand, local-expand and syntax-local-* give the expansion to the program; identifier-binding and syntax-debug-info answer for each name's binding and scopes | define-syntax, syntax-parse, expand, local-expand, identifier-binding, syntax-debug-info, the macro stepper | Typed Racket (its checker runs inside the expansion), Check Syntax, racket-langserver |
| Racket 3. **Linklets: a module as S-expression bundles** | The expander compiles each module into a bundle of linklets - one body per phase, plus decl and data - each a (linklet imports exports body) S-expression with no syntax objects left. Scopes are gone; imports and exports are variables. | `(linklet ((.get-syntax-literal!) (.set-transformer!)) (add) (define-values (add) (#%name add (lambda (a_1 b_2) (+ a_1 b_2)))))` | racket/src/expander/compile/ (module.rkt, form.rkt, expr.rkt, linklet.rkt); the primitive module '#%linklet | partly | stable: read and written by a program: racket/linklet compiles and instantiates a linklet written as an S-expression; PLT_LINKLET_SHOW prints the expander's own, undocumented | racket/linklet (compile-linklet, instantiate-linklet, linklet-export-variables); PLT_LINKLET_SHOW | the expander itself (it is a linklet); Racket's own layers built by extract/ |
| Racket 4. **Schemified: a linklet made a Chez Scheme lambda** | Schemify turns each linklet into one Chez Scheme lambda over its imported and exported variables. It infers what each export is - a known procedure, its arity, its body if small - so other modules may inline it, converts structs to Chez records, lifts closures and fixes left-to-right order. A very large linklet is interpreted at its outer level instead. | `(lambda (instance-variable-reference .get-syntax-literal!1 .set-transformer!2 add3) (define add (#%name add (lambda (a_1 b_2) (+ a_1 b_2)))) (variable-set!/define add3 add 'consistent))` | racket/src/schemify/ (schemify.rkt, known.rkt, inline.rkt, struct-convert.rkt, lift.rkt, left-to-right.rkt, jitify.rkt, interpret.rkt) | partly | watched only: seen only: debug variables of the CS linklet layer print it; no API takes or gives it | PLT_LINKLET_SHOW, PLT_LINKLET_SHOW_KNOWN, PLT_LINKLET_TIMES | Racket's developers |
| Chez 0. **Chez's source optimizer: cp0, cptypes, cpletrec** | Chez Scheme expands the lambda into its own record language (Lsrc) and runs its source-level passes: cp0 inlines and folds constants, cptypes recovers types to drop checks, cpletrec untangles letrec. The primitive + is now Chez's safe + (#2%+). | `(letrec ([add.65 (lambda (a_1.66 b_2.67) (#2%+ a_1.66 b_2.67))]) (variable-set!/define add3.64 add.65 'consistent))` | racket/src/ChezScheme/s/cp0.ss (define-pass cp0 : Lsrc -> Lsrc), s/cptypes.ss, s/cpletrec.ss, driven by s/compile.ss | partly | watched only: seen through debug variables; reached in Chez's own terms through ffi/unsafe/vm: vm-eval runs Chez code, which may call expand/optimize on a form | PLT_LINKLET_SHOW_CP0; vm-eval and vm-primitive (ffi/unsafe/vm) | Racket's developers |
| Chez 1. **The nanopass back end: about 40 passes over 28 languages** | cpnanopass lowers the program through declared intermediate languages, L1 to L16 (28 with the half steps), one small pass at a time: closure conversion, primitive expansion (cpprim), calling conventions, basic blocks, liveness, instruction selection, register allocation, code generation. Each pass is checked against its input and output language (Keep and Dybvig 2013). | `output of np-recognize-let ... np-convert-closures ... np-impose-calling-conventions ... np-select-instructions! ... np-allocate-registers ... np-generate-code (52 named outputs for add)` | racket/src/ChezScheme/s/cpnanopass.ss (10,912 lines, 57 define-pass, 40 pass steps), s/cpprim.ss, s/np-languages.ss (28 languages) | no | watched only: seen only, by a debug variable printing each pass; no hook adds or changes a pass from a Racket program | PLT_LINKLET_SHOW_PASSES=all | Chez's developers |
| Chez 2. **Machine code for x86-64, shown as Chez's assembly** | The code Chez writes for the CPU: add checks it got two arguments, tests both for the fixnum tag with one or, adds, and branches on overflow to the generic +. A counter decremented on the slow path calls event, the timer that lets Racket's green threads preempt (123 bytes in all). | `cmpi (imm 18), %ac0 ... or, test low 3 bits ... add %rdi, %ac0 ... bvs to the library's + ... (library-code event)` | racket/src/ChezScheme/s/x86_64.ss (instruction selection and encoding), s/cpnanopass.ss np-generate-code | no | watched only: seen: a debug variable prints the assembly; raco decompile prints the bytes; nothing writes it | PLT_LINKLET_SHOW_ASSEMBLY; raco decompile; the disassemble package | Racket's developers |
| Chez 3. **Compiled .zo: machine code in fasl, or machine-independent** | raco make writes each module as a .zo: a linklet directory of bundles whose linklets are Chez machine code in Chez's fasl format, for one machine type (ta6le, threaded x86-64 Linux). Compiled with current-compile-target-machine #f, the same file instead keeps the linklets as S-expressions to be compiled where it is loaded (2,303 bytes against 5,713). | `(linkl-directory ... (linkl-bundle ... (vm . #"ta6le") ... #<linklet>))` | racket/src/expander/compile/ (write and read of compiled modules), racket/src/cs/linklet.sls (fasl of code); compiler/zo-parse reads the outer shape | no | stable: written by raco make and read back by compiler/zo-parse, but only its outer shape: the linklets inside are opaque; machine-independent .zo keeps them readable | raco make, compiler/zo-parse, current-compile-target-machine | raco setup, the package build service |
| Chez 4. **Running: native code over Chez's collector, Racket's threads in engines** | There is no bytecode VM: the code runs natively in one process. Chez's collector is generational and copying, with in-place marking for old objects and parallel collection (stop-the-world, collector threads in parallel). Racket's threads are green coroutines run in Chez engines (timer-preempted continuations); futures and parallel threads (9.0) run on OS threads; places are separate instances that pass messages; custodians own threads, ports and memory. | `GC: 0:min0 @ 96,403K(+39,116K); free 4,695K(-4,695K) 2ms ... atexit peak 96,403K; major 2; minor 16` | racket/src/ChezScheme/c/ (gc.c, the collector in C), racket/src/cs/rumble/ (engine.ss, future.ss, place.ss), racket/src/thread/ (the scheduler), racket/src/rktio/ (I/O, epoll) | no | stable: chosen and watched from inside: custodians limit and account memory, threads, futures, places and parallel thread pools are made by the program; the collector is asked (collect-garbage, -W debug@GC) but not replaced | custodian-limit-memory, collect-garbage, thread, future, place, make-parallel-thread-pool, vector-set-performance-stats! | DrRacket (a custodian per Run, its memory limit 128 MB) |

*Observed on:* Racket v9.3 [cs] (Arch racket 9.3-1.1), Chez Scheme 10.5.0 inside it, on the author's CachyOS desktop (x86-64), 2026-12-20.

## 3. Racket beside the other Lisps and languages

The Lisps whose layers were printed for one add in [event Lisps](event-lisps-and-layers.md), with the layer each shares with other languages:

| Lisp | Its layers | First shared layer | Each layer printable |
|---|---|---|---|
| **racket** | fully expanded program (#%app + a b) -> schemified linklet -> Chez cp0 output (#2%+ a b) -> Chez machine-independent assembly -> x86-64 (fixnum tag test, add, overflow branch) | own-native | every |
| carp | Carp forms -> C -> the C compiler's layers (clang: LLVM IR) | c | not-measured |
| chicken | canonicalized Scheme -> CPS (csc -debug 23) -> C (csc -t) -> the C compiler's own layers (GCC or clang: LLVM IR) | c | every |
| clasp | bytecode (on defun) -> LLVM IR (on compile: 224 lines, 6 functions for one add) -> the machine code LLVM makes | llvm-ir | every |
| clojure | Clojure forms -> JVM bytecode -> the JVM's JIT tiers | host-vm | not-measured |
| ecl | Lisp -> C (ecl_plus called for +) -> the C compiler's layers | c | every |
| gambit | expanded Scheme with inlined fixnum and flonum checks -> GVM, Gambit's virtual machine code -> C -> the C compiler's layers | c | every |
| genera | Lisp -> macroinstructions -> microcode -> the hardware (tags checked by it) | hardware | not-measured |
| guile | Tree-IL (after expansion and partial evaluation) -> CPS (dumped by (language cps dump)) -> Guile VM bytecode -> x86-64 by its own JIT (lightening) at run time, which no flag prints | own-native | some |
| janet | Janet forms -> its bytecode, run by its C VM | bytecode | not-measured |
| jank | Clojure forms -> C++ (compile-module --output-target cpp: one function per fn, calls through vars) -> LLVM IR from jank's own clang 23 (one (+ a b) became 3904 lines: the runtime's whole add for integers, ratios and bignums inlined) -> x86-64 (1870 lines, 136 calls) | llvm-ir | every |
| lfe | LFE forms -> Core Erlang -> BEAM bytecode -> the BEAM JIT (not printed here) | host-vm | not-measured |
| sbcl | IR1 (blocks of combinations, derived types) -> IR2 (VOPs, virtual operations on registers) -> assembly -> x86-64 (a generic add: 61 bytes calling the + routine; with fixnum declarations: 12 bytes, one ADD) | own-native | every |
| steel | Steel forms -> its bytecode, run by its VM written in Rust; only the VM itself goes through rustc's layers | bytecode | not-measured |

And beside the languages of [a program's composition](a-program-composition.md) (`tad q languages`): **Racket CS (and every #lang over it: Typed Racket, Rhombus, Scribble, the teaching languages)** - its own forms: text with #lang, syntax objects, fully expanded kernel forms, linklets, schemified Chez lambdas; joins others at: none; back end: Chez Scheme (10.5, kept inside the racket repository): cp0 and cptypes, about 40 nanopass passes, its own x86-64, AArch64, RISC-V, PowerPC and portable-bytecode back ends; BC's JIT still in racket/src/bc. *Why:* Racket's many languages meet above the machine, at the fully expanded program and at its bindings; below that every one is Racket, so a shared back end with other languages was never needed. Chez was taken whole as the back end in 2019 to replace Racket's own C runtime and JIT. *Gains:* every language over Racket shares one meaning, its bindings, its modules and its tools (Check Syntax, the macro stepper, Scribble's cross-references); interop between them is a require. *Loses:* no shared layer with languages outside Racket: Chez's IR is reached only by debug variables or vm-eval; Idris 2 and Chez programs compile to Chez Scheme source, not to Racket's layers (Racket 9.3 (2026-08) on Chez Scheme 10.5.0, seen 2026-12-20).

## 4. Why it is slow - measured, and by nature

Start-up on the author's desktop, each the middle of three runs (`tad q row --id ID` gives the command):

| What ran | Wall time | Peak memory | Note |
|---|--:|--:|---|
| racket -n: the Racket CS core, no library instantiated | 50 ms | 64.0 MB |  |
| racket -l racket/base | 70 ms | 66.0 MB |  |
| racket -l racket (the full language) | 190 ms | 103.0 MB | ICFP 2019 measured 462 ms on an i7-2600 with Racket 7.3 |
| racket -l typed/racket | 360 ms | 141.0 MB |  |
| racket -l scribble/manual | 350 ms | 144.0 MB |  |
| racket -l drracket/check-syntax (Check Syntax without the GUI) | 390 ms | 152.0 MB |  |
| racket -l racket/gui/base (the GUI toolkit over GTK 3, no window) | 540 ms | 204.0 MB |  |
| drracket: until its first window is mapped, a fresh profile | 3066 ms | 565.0 MB | 578 MB resident five seconds after the window; its own status bar says 421 MB in use with nothing open, 550 to 578 MB after Check Syntax on the demo; ICFP 2019 measured a 709 MB peak |
| java Hello (a class printing one line), for comparison | 20 ms | 40.0 MB | OpenJDK 27 with its default class-data sharing |
| sbcl: start and exit, for comparison | 0 ms | 22.0 MB | under the 10 ms the clock shows |
| rg --version: a program rustc compiled, for comparison | 0 ms | 4.0 MB | under the 10 ms the clock shows |

Check Syntax, which DrRacket runs again in the background after every edit, timed without the GUI by [syncheck-time.rkt](../../research/racket-and-drracket/2026-12-20/measure/syncheck-time.rkt):

```mermaid
xychart-beta
    title "Check Syntax on one module (ms), by its lines"
    x-axis ["446", "2,824", "3,170", "3,769", "6,005", "1,318", "2,279", "1,460", "110", "2,654"]
    bar [169, 1206, 2410, 4185, 4458, 769, 1009, 759, 155, 1637]
```

| Module | Check Syntax | What it found |
|---|--:|---|
| collects/racket/private/list.rkt, 446 lines | 169 ms | read 2 ms, expand 33 ms; 1,294 arrows, 971 tooltips, 3,863 annotations |
| collects/racket/private/for.rkt, 2,824 lines | 1206 ms | read 10 ms, expand 597 ms; 7,454 arrows, 6,484 tooltips, 20,802 annotations |
| drracket/private/syncheck/gui.rkt, 3,170 lines (Check Syntax's own GUI) | 2410 ms | read 14 ms, expand 2,121 ms; 7,824 arrows, 28,130 annotations |
| typed-racket/base-env/base-env.rkt, 3,769 lines | 4185 ms | read 27 ms, expand 1,103 ms; 20,280 arrows, 18,955 tooltips, 69,030 annotations: the walk, not the expansion, is most of it |
| drracket/private/unit.rkt, 6,005 lines (DrRacket's main window) | 4458 ms | read 26 ms, expand 3,892 ms; 13,732 arrows, 155 unused requires, 51,500 annotations |
| Scribble's scribble/private/manual-proc.rkt, 1,318 lines (defproc and its kin) | 769 ms | read 6 ms, expand 352 ms; 4,078 arrows, 3,507 tooltips, 15,669 annotations |
| Scribble's scribble/html-render.rkt, 2,279 lines | 1009 ms | read 10 ms, expand 437 ms; 6,670 arrows, 24,000 annotations |
| Scribble's scribble/racket.rkt, 1,460 lines (typesetting Racket code) | 759 ms | read 7 ms, expand 348 ms; 5,742 arrows, 22,013 annotations |
| Scribble's own document bnf.scrbl, 110 lines | 155 ms | a document: read 7 ms, expand 179 ms; 218 arrows, 229 tooltips |
| Scribble's own document manual.scrbl, 2,654 lines (the manual of scribble/manual) | 1637 ms | a document: read 55 ms, expand 735 ms; 6,100 arrows, 6,749 tooltips, 29,752 annotations |

The causes, each inherent (it comes with the design), fixable (a defect the design allows to be fixed) or fixed:

| Where | Cause | Nature | Evidence | Measured here |
|---|---|---|---|---|
| racket itself | Racket's own start-up is not slow. The core starts in 50 ms, racket/base in 70 ms, the full racket language in 190 ms. What costs is what a program instantiates: typed/racket 360 ms, the GUI toolkit 540 ms. | **inherent** | Our timings, start-up series. ICFP 2019 measured 91 ms and 461 ms on a 2011 i7-2600. Machine code is loaded eagerly where BC's bytecode was lazy, so CS starts slower than BC did. | racket -n 50 ms / 66 MB; -l racket/base 70 ms; -l racket 190 ms / 105 MB; -l racket/gui/base 540 ms / 208 MB |
| DrRacket's start-up and memory | DrRacket is a large Racket program: editor, framework, GUI toolkit, Check Syntax, the debugger, steppers and the documentation index. It is all instantiated at start, and most of its memory is that code. | **inherent** | ICFP 2019: DrRacket's memory use is mostly the code that implements DrRacket (709 MB peak on CS against 414 MB on BC). | 3.07 s to the first window, 578 MB resident; 421 MB in use with nothing open by its own meter |
| online check syntax | After each edit the whole module is sent to a separate place, expanded again from its text, and walked for arrows. Nothing is incremental. Expansion runs the macros, so its cost is the program's own compile-time code. | **inherent** | drracket:module-language-tools: on every change the contents are sent to a separate place; the expander may be killed when the user types. Our measure: on unit.rkt (6,005 lines) expand 3.9 s and Check Syntax 4.5 s; on base-env.rkt (3,769 lines) expand 1.1 s but Check Syntax 4.2 s for 69,030 annotations. | Check Syntax 169 ms on 446 lines, 1.2 s on 2,824, 2.4 s on 3,170, 4.2 s on 3,769, 4.5 s on 6,005 |
| the GUI thread | The results of expansion are installed on the one GUI thread: arrows, colours, blue-box data. A long install, or the synchronous copy of the buffer before expansion, stops typing, and Check Syntax blocks every tab, not only its own. | **fixable** | #350 (closed 2020) the buffer was copied synchronously while keystrokes were ignored; #208 (open since 2018) Check Syntax blocks all tabs; the 2012 rework moved installation into smaller chunks. | - |
| the editor (text%) and drawing | The editor, text%, is written in Racket over racket/draw and Cairo, with snips, always-computed line information, and redraw cost growing with the window's area. On large high-resolution windows typing and scrolling lag. The cost is in the toolkit: a bare text% in an editor-canvas% shows it. | **inherent** | #715 (open 2025): when the window is large and the file is not short, scrolling is slow (Findler); #184: reproduced with a bare text%; #212: no mode without line information; racket/gui #115: text% too slow for much data; #295: scroll range capped near 30,000 lines. | - |
| racket/gui on GTK 3 | The GTK backend builds a deep nesting of GtkFixed and GtkEventBox where a native GTK program has a flat tree. Flushing and invalidation were over-eager; Wayland adds instability. | **fixable** | racket/gui #311 (open 2023): scrolling 100 sliders takes seconds a frame, not seen on macOS; racket/gui PR 95 fixed part of #184 by flushing order; #796: unstable on Wayland, fine on X11. | racket/gui/base alone: 540 ms and 208 MB before any window |
| the background expansion place | The place that expands in the background is a second Racket instance in the process, with its own copy of the program's compile-time world. Its memory grows with the program's macros and is off on a single CPU because it is too heavy. | **inherent** | racket-users: the background expansion place took 60% of 8 GB; #117: off by default on one CPU, a second place compiling continuously being too heavy. | - |
| the documentation index | The first blue box loaded the whole documentation cache, stopping DrRacket for 2-3 s. | **fixed** | #376 (closed 2020), fixed by Findler. | - |
| compiled code on disk | A collection whose compiled .zo files are missing or stale is expanded from source when loaded, which makes start-up take tens of seconds. Here a user-scope link to a scribble checkout (~/build/scribble) shadows the distribution's and makes every racket run warn that the tool scribble is registered twice. | **fixable** | racket-users threads on slow GUI start-up from missing .zo files; this machine's raco pkg show -u lists scribble, scribble-lib and four more linked from /home/mll/build/scribble. | the warning on every racket and raco run here; scribble/manual loads from the checkout at 7d6a114b (2026-12-10), which is compiled, so it costs no time |

*Observed on:* DrRacket 9.3 [cs], CachyOS, KDE Plasma (Wayland, XWayland); OpenJDK 27.0.1.1, CachyOS; Racket v9.3 [cs] (Arch package racket 9.3-1.1), CachyOS, 12 cores, 31 GB; measure/startup.txt; Racket v9.3 [cs] with Scribble from the user-scope checkout ~/build/scribble at 7d6a114b, CachyOS; measure/startup.txt; Racket v9.3 [cs], CachyOS; measure/startup.txt; Racket v9.3 [cs], CachyOS; measure/syncheck-time.txt; Racket v9.3 [cs], GTK 3 through XWayland, KDE Plasma, CachyOS; measure/startup.txt; Racket v9.3 [cs], racket/scribble checkout at 7d6a114b (2026-12-10) in ~/build/scribble, read only; measure/syncheck-time-scribble.txt; SBCL 2.6.11, CachyOS; ripgrep (Arch package), CachyOS (2026-12-20).

## 5. DrRacket's features, run and shot

Each feature was run in DrRacket 9.3 on the author's desktop, under a fresh profile, by [drive.rkt](../../research/racket-and-drracket/2026-12-20/shots/drive.rkt) - a program that starts DrRacket in its own process and presses its buttons - on a [small demo](../../research/racket-and-drracket/2026-12-20/demo/), and by [drive-scribble.rkt](../../research/racket-and-drracket/2026-12-20/shots/drive-scribble.rkt) on the Racket authors' own code: a read-only checkout of [racket/scribble](https://github.com/racket/scribble) at 7d6a114b, left unchanged. Shown: shot (run and shot here), run (run here, not shot), read (from its documentation).

| Feature | What it does | What it touches of ours | Shown |
|---|---|---|---|
| 1. **No file tree: a file is reached by its name or by a require** | DrRacket has no project or folder view. A file comes by File > Open, by the recent list, or by right-clicking a require and opening the module it names; tabs hold several. The third-party files-viewer package adds a tree from the View menu (MatrixForChange, last push 2023-07); none is shipped. | The rhizome's navigation is by relation, not by folder: DrRacket already reaches a module through its require, which is a binding, not a path in a tree. It still saves to files and names a module by its path, so the file stays the unit of storage and of the module's name. (notion `the-name-is-not-the-thing`) | [shot](https://docs.racket-lang.org/drracket/index.html) |
| 2. **Check Syntax: an arrow from every binding to its uses, drawn in the code** | Check Syntax expands the module and draws, over the text, an arrow from each binding to each use; blue where certain, purple with a question mark where a macro may have made it. Here the arrows from circles (line 10) reach its use inside for/sum (line 13); arrows tacked with Ctrl-x a stay. It also runs by itself in the background as you type (online check syntax), in a separate place. | This is the rhizome's graph of definitions and references, held for one module and drawn on its text: the relation is the program's own, made by the expander's sets of scopes, not by a search for the name. It is lost when the window closes and rebuilt by a whole expansion after each edit. (notion `lens`) | [shot](https://docs.racket-lang.org/drracket/buttons.html) |
| 3. **Arrows into another module: a use points at the require that brought it** | A name imported from another module gets an arrow to the require form that brought it in (area and scale point at (require "shapes.rkt") on line 4); the mouse-over says which module it was imported from, and right-click opens that module at the definition. | A reference crosses a module's edge by its binding and names where it was provided - provided and required made visible. The arrow stops at the require line; the definition in the other file is one more jump, not one graph. (notion `provided-and-required`) | [shot](https://docs.racket-lang.org/drracket/buttons.html) |
| 4. **Tooltips and the status line: what the expander knows of a name** | Over an identifier, a tooltip says how many bound occurrences it has, whether it is imported and from where, and for a contracted export the contract; the status line repeats it. On list.rkt Check Syntax produced 971 tooltips beside 1,294 arrows. | The expander's answer to 'what are you' for each name, asked live rather than re-derived by grep. (notion `asking-nearer-than-deriving`) | [run](https://docs.racket-lang.org/drracket/buttons.html) |
| 5. **Rename by binding (alpha-rename)** | Right-click on a name: Rename renames every occurrence bound by the same binding and no other - two variables of the same name in different scopes stay apart. Jump to binding, to next occurrence and to definition use the same table (Ctrl-x b, n, d). Driven on Scribble's manual-proc.rkt, the dialog ('Rename "stx-id" to:') opened in one of four runs and was cancelled; in the others no binding was found at the cursor and no dialog came, and the arrows of that part of the module were not drawn though Check Syntax had them headless - each run also logged 'open-input-text-editor: starting index is out of range' (why: not known yet). | The name is not the thing: a rename changes the name of one binding, found by identity, never by text. It reaches only the open module; another module's uses of an export are not renamed. (notion `nini`) | [run](https://docs.racket-lang.org/drracket/buttons.html) |
| 6. **Unused requires shown as unbound** | A require whose bindings nothing uses is coloured like an unbound name. On drracket/private/unit.rkt Check Syntax reported 155 unused requires. | A relation with no other end shows on the text itself. | [run](https://docs.racket-lang.org/drracket/buttons.html) |
| 7. **Blue boxes: the documentation of the name under the cursor** | With the cursor on a library name, a box in the upper right shows its documented signature and contract ((map proc lst ...+) -> list?), with read more to the manual; Ctrl-/ unfolds it. It is found through Scribble's cross-reference index by the name's binding, so a local map of the same spelling would show none. | Documentation reached by binding, not by name: the docs are a node joined to the definition, the same relation Check Syntax draws. (notion `reference-by-identity`) | [shot](https://docs.racket-lang.org/drracket/Keyboard_Shortcuts.html) |
| 8. **Run: the REPL is the module, reset on every Run** | Run evaluates the definitions window as one module and puts the interactions window inside it: its definitions (swap-pair, circles) are in scope at the prompt. Each Run throws the old state away and starts again, so the REPL never holds a state the text does not explain. | The running program is a view of the text kept true by starting over, not by patching a live image: the opposite of a Lisp image or a long-lived REPL. (notion `views-kept-true`) | [shot](https://docs.racket-lang.org/drracket/interactions-window.html) |
| 9. **The module browser: the require graph, drawn** | View > Show Module Browser draws the modules this one requires as boxes and arrows (main.rkt -> shapes.rkt); Visible Packages adds the library's modules, which run to hundreds (racket/base alone reaches 125 modules over 608 import edges across phases). A standalone one opens on any file (drracket/module-browser). | The graph of the program at module grain, made from the require forms after expansion - the same graph Cargo holds for crates, kept here per module, drawn rather than listed. (notion `provided-and-required`) | [shot](https://docs.racket-lang.org/drracket/module-browser.html) |
| 10. **The macro stepper: each expansion step, shown** | Macro Stepper shows the module rewritten one macro step at a time, the redex and its result highlighted, from the text down to the fully expanded program of kernel forms; macro hiding keeps library macros folded. It is the expander's own history, recorded as it ran (Culpepper and Felleisen, 2010). | A layer of the lowering chain made visible step by step, each step a relation between two forms - what the lens asks of every stage, done here for one stage. (notion `each-stage-also-adds`) | [shot](https://docs.racket-lang.org/macro-debugger/index.html) |
| 11. **Teaching languages and #lang per file** | Each file says its language on its first line (#lang racket, #lang scribble/manual, #lang typed/racket) or, for the teaching languages of How to Design Programs, in a header DrRacket writes (Beginning Student here). The language decides the reader, the macros, the errors and which tools appear: the Step button shows only for a teaching language. | Many notations over one core, chosen per file: a dialect is a library, and the IDE follows it. (notion `text-is-a-rendering`) | [shot](https://docs.racket-lang.org/drracket/htdp-langs.html) |
| 12. **The algebraic stepper: evaluation as rewriting** | In a teaching language, Step shows evaluation as a sequence of programs: (f (+ 1 2)) becomes (f 3), then the body with x replaced, step 1 of 5 here, each step a rewrite the learner can check by hand (Clements, Flatt and Felleisen, ESOP 2001). | Running shown as a chain of forms, each related to the one before - the run as a lens over the program. (notion `lens`) | [shot](https://docs.racket-lang.org/stepper/index.html) |
| 13. **Debugger, profiler, coverage, errortrace** | Debug runs the module with breakpoints set on the text and the stack's variables shown; the profiler and test coverage instrument the expanded program through errortrace, so an error points at the source form that made it. Not available in the teaching languages. | Each instruments the fully expanded program and maps back to the text by source location - the shadow of the text riding along every expanded form. (notion `the-shadow-that-rides-along`) | [read](https://docs.racket-lang.org/drracket/debugger.html) |
| 14. **Check Syntax as a library: drracket/check-syntax** | The arrows, tooltips, unused requires and rename sets are a library without the GUI: show-content returns them as vectors (syncheck:add-arrow/name-dup/pxpy and the rest), make-traversal gives the walker. racket-langserver serves them over LSP; Greg Hendershott's pdb keeps them for many files. | The graph is askable by a program, not only drawn: the nearest thing in Racket to the rhizome's graph as an interface. It is still remade by a whole expansion and handed over as a list, not held live. (notion `typed-interface-askable`) | [run](https://docs.racket-lang.org/drracket-tools/Accessing_Check_Syntax_Programmatically.html) |
| 15. **Plug-ins (tools) and the online expansion API** | A package may add a tool: menus, buttons, keymaps, and handlers run on each background expansion (drracket:module-language-tools add-online-expansion-handler). A language may tell DrRacket which buttons and colours it wants through its reader's get-info. | The IDE is a program over the expansion's result, extended by the languages it edits. (notion `programs-are-views`) | [read](https://docs.racket-lang.org/tools/index.html) |
| 16. **Search, tabs, the log follower, the memory meter** | Find and replace over the open text; tabs for several files in one window; a log window following Racket's loggers (GC, expansion); the status bar's memory meter (421 MB with nothing open, about 560 MB after Check Syntax on the demo) with a click to collect. | Ordinary editor features; the memory meter shows the cost discussed under why it is slow. | [shot](https://docs.racket-lang.org/drracket/follow-log.html) |
| 17. **On the Racket authors' code: a require's arrows to every name it brings** | In Scribble's scribble/private/manual-proc.rkt, Check Syntax with the cursor on the require of "manual-utils.rkt" draws one arrow from that line to every use of a name it imports, down the whole visible module. Headless, Check Syntax gives this module 4,078 arrows in 0.77 s. | A module's edge as a bundle of relations: which names cross it, from where, to where - the provided-and-required graph at name grain, drawn on real code. (notion `provided-and-required`) | [shot](https://docs.racket-lang.org/drracket/buttons.html) |
| 18. **On the Racket authors' code: arrows inside a Scribble document** | In Scribble's own document bnf.scrbl (#lang scribble/doc), the names in @-expressions (BNF, nonterm, BNF-seq) are bindings: Check Syntax draws arrows from the require of scribble/bnf to each, as in a program. The bar below shows the background expansion failing: under the fresh profile DrRacket sees only the installation's Scribble 9.3, whose scribble/typst-properties this newer document's utils.rkt requires and which does not exist there; the user-scope checkout is seen only under the author's own profile. | A document is a program: its references are bindings, the same graph as the code's - what tad's pages lack for code. (notion `reference-by-identity`) | [shot](https://docs.racket-lang.org/scribble/index.html) |
| 19. **On the Racket authors' code: the module browser of manual-proc.rkt** | The module browser draws manual-proc.rkt's require graph: about 30 of Scribble's modules, each a box named by its abbreviation, arrows for each require. On scribble/manual (which requires the whole manual library) the driven run reached its 500 s bound before anything was shot. | The program's graph at module grain, drawn from real code; and its cost: computed on demand, not held, slow on a large library. (notion `provided-and-required`) | [shot](https://docs.racket-lang.org/drracket/module-browser.html) |

<details><summary>No file tree: a file is reached by its name or by a require</summary>

![No file tree: a file is reached by its name or by a require](../../research/racket-and-drracket/2026-12-20/shots/01-main-opened.png)

</details>

<details><summary>Check Syntax: an arrow from every binding to its uses, drawn in the code</summary>

![Check Syntax: an arrow from every binding to its uses, drawn in the code](../../research/racket-and-drracket/2026-12-20/shots/02-check-syntax-arrows-local.png)

</details>

<details><summary>Arrows into another module: a use points at the require that brought it</summary>

![Arrows into another module: a use points at the require that brought it](../../research/racket-and-drracket/2026-12-20/shots/03-check-syntax-arrow-to-require.png)

</details>

<details><summary>Blue boxes: the documentation of the name under the cursor</summary>

![Blue boxes: the documentation of the name under the cursor](../../research/racket-and-drracket/2026-12-20/shots/04-blue-box.png)

</details>

<details><summary>Run: the REPL is the module, reset on every Run</summary>

![Run: the REPL is the module, reset on every Run](../../research/racket-and-drracket/2026-12-20/shots/05-run-repl.png)

</details>

<details><summary>The module browser: the require graph, drawn</summary>

![The module browser: the require graph, drawn](../../research/racket-and-drracket/2026-12-20/shots/07-module-browser-graph.png)

</details>

<details><summary>The macro stepper: each expansion step, shown</summary>

![The macro stepper: each expansion step, shown](../../research/racket-and-drracket/2026-12-20/shots/08-macro-stepper.png)

</details>

<details><summary>Teaching languages and #lang per file</summary>

![Teaching languages and #lang per file](../../research/racket-and-drracket/2026-12-20/shots/09-teaching-language.png)

</details>

<details><summary>The algebraic stepper: evaluation as rewriting</summary>

![The algebraic stepper: evaluation as rewriting](../../research/racket-and-drracket/2026-12-20/shots/10-stepper.png)

</details>

<details><summary>Search, tabs, the log follower, the memory meter</summary>

![Search, tabs, the log follower, the memory meter](../../research/racket-and-drracket/2026-12-20/shots/05-run-repl.png)

</details>

<details><summary>On the Racket authors' code: a require's arrows to every name it brings</summary>

![On the Racket authors' code: a require's arrows to every name it brings](../../research/racket-and-drracket/2026-12-20/shots/12-scribble-arrows-of-a-require.png)

</details>

<details><summary>On the Racket authors' code: arrows inside a Scribble document</summary>

![On the Racket authors' code: arrows inside a Scribble document](../../research/racket-and-drracket/2026-12-20/shots/14-scribble-document-arrows.png)

</details>

<details><summary>On the Racket authors' code: the module browser of manual-proc.rkt</summary>

![On the Racket authors' code: the module browser of manual-proc.rkt](../../research/racket-and-drracket/2026-12-20/shots/15-scribble-module-browser.png)

</details>

## 6. Scribble beside tad and ikb

A small [Scribble document](../../research/racket-and-drracket/2026-12-20/scribble/circles.scrbl) was built here to check the claims ([its output](../../research/racket-and-drracket/2026-12-20/scribble/out/circles.html)). Better: which does the aspect better - theirs (Scribble), ours (tad and ikb), both, neither, or differ (another kind, not better or worse).

| Aspect | Scribble | tad and ikb | Better | What one could take |
|---|---|---|:-:|---|
| **What a document is** | A program: a module in #lang scribble/manual, written as prose with @-escapes into Racket. Running it builds a tree of parts, blocks and elements, which a renderer writes as HTML, LaTeX/PDF, Markdown or text. | The answer of a query: a composed page is the md column of one named SQL query over typed rows (ikb composed-page names it, ikb compose writes it). The facts are rows; the page only arranges them. | differ | Both make the document something computed, never kept by hand. Scribble computes it from a program, ours from data. Ours keeps the facts apart from the page, so other pages can ask for the same facts. |
| **Where the facts live** | In the prose and in the code the prose names: a defproc form states a function's contract as text in the document, or in the source itself with scribble/srcdoc. Apart from the bindings, nothing in a document is a fact a program can ask for. | In typed rows (tables.toml declares each field, its type, enum, pattern and references; tad check refuses a row that breaks them). A value that comes from observing something carries its day and what it was observed from. | ours | For one, kept as it is: a fact is a row, and the page is a view of it. |
| **Cross-references** | Resolved through bindings. @racket[map] links to the module that defines map: (lib racket/private/map.rkt), not the name 'map' and not racket/base, which only re-exports it (scribble/build.txt). A local definition of the same name would link elsewhere. A broken one is only a warning ('undefined tags'). | By id. A field that names another row is checked by rules.references, and a missing target refuses the row. Identity is a kebab-case id typed by hand, or one made from the brief. | both | Each has the identity its subject needs. Code is reached by its binding, which only the compiler knows. Facts are reached by an id their owner gives. For one: a link from a page to code should go through the binding the compiler holds (rust-analyzer's definition), never through the name as text. |
| **What can be asked** | The cross-reference index: from a definition tag to its page and anchor, plus index entries (words, tag, description), in docindex.sqlite and per-document .sxref files. Nothing about what a document says can be asked. | Every record, by named queries (tad q NAME, tad statements lists them), answered by DuckDB over the rows; pages, summaries and backlog are themselves answers. | ours | - |
| **Documentation from the code** | The contract is the documentation. srcdoc's proc-doc/names writes the contract once in the source, and it serves both as the run-time check and as the typeset signature. Blue boxes in DrRacket show that same entry by binding. | None. one-research holds no code, and its rows are written by research. The Rust tools' docs are rustdoc, apart from the base. | Scribble | One could take this from Scribble: an interface's documentation as the declaration itself, read from the compiler's model (argenv's declared doors, rust-analyzer's signatures) rather than written beside it. |
| **When a document goes stale** | raco setup rebuilds the documents of the packages that changed and resolves their references to a fixed point. A missing target is a warning, not a failure. | ikb compose --check, run in CI after tad canon, fails when a page is not what its query writes. A row that breaks the schema is refused before it is written. | ours | - |
| **How far the writing reaches** | A whole programming language for prose: functions and macros make abstractions over text; pict and plot draw figures; math, tables and several renderers. A repeated block is a function. | SQL that joins strings into Markdown, one query per page. A repeated block is copied from page to page: the sources block is written out in 22 of the 63 queries, the 'weighed and not chosen' decisions block in 20 (grep, 2026-12-20). There is one renderer, Markdown with Mermaid. | Scribble | One could take from Scribble that a page's recurring parts become named, shared pieces: shared SQL macros or views for a layer table, a sources list, a decisions block, rather than copies in each query. |
| **Writing it** | Prose first: one text file reads like the document, @-expressions mark what is code. An editor sees the bindings in it: Check Syntax draws arrows inside a .scrbl file. | Records first: ikb RECORD --field value, with long text from a file. The prose is split into fields (brief, found, decision, why, rejected), and the page is read only once it is composed. | differ | Ours chooses records so that a fact can be asked. The cost is that a writer never sees the page while writing a row. A view that shows a row in the page it lands in would close that gap (the tad web viewer's work). |
| **What building costs** | A small document took 0.7-0.8 s and 200 MB here (raco scribble --html, scribble/build.txt). The whole distribution's documentation is a large part of the 1 h 55 min build ICFP 2019 measured. | ikb compose --check over all 30-odd pages of this base took 7.9 s and 148 MB here. | both | - |
| **Across projects** | One index for every installed package. docs.racket-lang.org is built from the whole package catalog, so any document links into any other package's definitions by binding. | One base per project. A row of another base is reached by naming that base; there is no index across bases. | Scribble | One could take from Scribble one index over all bases, by identity, so a decision in one base can cite a row of another and the link is checked. |
| **Where a claim came from, and its age** | Nothing per claim. A document has authors and a version; a sentence has no source and no date. | Every source carries the day it was read and what was taken from it. A research row names its sources, a decision names its research, and a measured value carries its day. | ours | - |
| **The identity of what is linked to** | The binding's module path plus its name, in the tag. For a file module that is its absolute path: our test document's tags carry /home/mll/... (scribble/out/circles.html), so moving the file changes every tag. | An id independent of where the row is stored. Renaming a file leaves it unchanged. nini goes further, with the id a counter and the name only a way to reach it. | ours | For one: what Scribble resolves by binding should still be named by an identity that survives a move - the binding as the link, a nini id as its name. |
| **Code and prose in one text** | scribble/lp2 writes literate programs, where one file is both the program and its explanation. | Not done. Code lives in its own repositories, and the base cites it by path and commit. | Scribble | - |

## 7. What was found

1. **Racket CS's chain printed for one add in 10 layers: Racket's 5 (text, syntax objects, fully expanded, linklet, schemified) and Chez's 5 (cp0, nanopass, x86-64, .zo, running)**
2. **A Racket program writes its top - reader, macros, expansion - and linklets by hand; schemify and Chez's passes it only watches; its runtime it chooses: the JVM's openness reversed**
3. **No VM: Chez compiles ahead of time to native code, no profile, no deoptimization; a generational collector, stop-the-world but parallel; green threads preempted in every function**
4. **Racket starts fast (racket/base 70 ms); DrRacket takes 3 s and 578 MB, and re-expands the whole module per edit (4.5 s on 6,005 lines): its design, plus fixable GUI defects**
5. **19 DrRacket features, 13 shot here, 3 on Scribble's own code: each a view of the expander's bindings and module graph, not of text - the lens's way - but remade per edit and dropped**
6. **Scribble makes a document a program, tad a page a query's answer: ours better for facts (typed, askable, checked, dated), Scribble for code docs, abstraction and one index**
7. **Racket is already one of our notions: bindings as the compiler's graph every tool asks, many notations over one meaning; it is not one holding that graph live across a program**

<details><summary>Racket CS's chain printed for one add in 10 layers: Racket's 5 (text, syntax objects, fully expanded, linklet, schemified) and Chez's 5 (cp0, nanopass, x86-64, .zo, running)</summary>

*Asked:* What is Racket's own lowering chain, stage by stage, and what does each stage hold?

One function, (define (add a b) (+ a b)) in #lang racket/base, was printed at every stage Racket 9.3 [cs] shows (layers/, made by the PLT_LINKLET_SHOW variables of racket/src/cs/README.txt and raco expand). Racket's own five: the text with its #lang; syntax objects from read-syntax (each datum with its source location and an empty scope set); the fully expanded program, only kernel forms, each identifier with its set of scopes and its binding known ((define-values (add) (lambda (a b) (#%app + a b)))); linklets, S-expression bundles per phase with the scopes gone; and the schemified Chez lambda, with the export facts other modules inline from (add: known-procedure/can-inline, arity mask 4).

Chez Scheme's five: cp0, cptypes and cpletrec over Lsrc ((#2%+ a b)); the nanopass back end, 40 pass steps of cpnanopass.ss over 28 declared languages (52 named outputs for add); x86-64 code, 123 bytes - argument count, a fixnum tag test of both, add, overflow to the generic +, and the engine timer's event call that lets green threads preempt; the .zo, machine code in fasl for ta6le or machine-independent S-expressions; and the running code over Chez's collector.

The expander itself is Racket, flattened into one linklet (racket/src/expander/extract). Large linklets are interpreted at their outer level (PLT_CS_COMPILE_LIMIT, 10000). The old BC path - bytecode .zo and a GNU lightning JIT - is still in racket/src/bc, retired as the default in Racket 8.0 (2021).

*Material:* [research/racket-and-drracket/2026-12-20/](../../research/racket-and-drracket/2026-12-20/)

Ask: `tad q row --id racket-chain-printed`

</details>

<details><summary>A Racket program writes its top - reader, macros, expansion - and linklets by hand; schemify and Chez's passes it only watches; its runtime it chooses: the JVM's openness reversed</summary>

*Asked:* Can a Racket program see or change each stage of its chain from inside, and how does that compare with Rust and the JVM?

Open to writing, on stable: the text, the reader (a #lang or a readtable reads any notation into syntax objects), the expansion (macros run at compile-time phases; expand, local-expand, identifier-binding and syntax-debug-info answer for every name), and the linklet (racket/linklet compiles and runs one written as data).

Seen only, by undocumented debug variables: the schemified form, cp0's output, every nanopass pass and the assembly (PLT_LINKLET_SHOW, _KNOWN, _CP0, _PASSES, _ASSEMBLY); ffi/unsafe/vm's vm-eval reaches Chez itself. Written by tools, read only in outer shape: the .zo. Chosen and watched, not replaced: the runtime (custodians limit memory; threads, futures, places, parallel thread pools; the collector asked, not swapped).

Against the others: Rust is open at its ends and nightly in its middle; the JVM is open at bytecode and closed at its JIT; Racket is open furthest down from the top - through the expansion, where the meaning is fixed - and only watched below. It is the one chain here whose language layer is a public, programmable API: what Rust keeps inside rustc (expansion, name resolution), Racket gives the program.

*Material:* [research/racket-and-drracket/2026-12-20/](../../research/racket-and-drracket/2026-12-20/)

Ask: `tad q row --id racket-layers-from-inside`

</details>

<details><summary>No VM: Chez compiles ahead of time to native code, no profile, no deoptimization; a generational collector, stop-the-world but parallel; green threads preempted in every function</summary>

*Asked:* Racket's runtime - VM or not, GC, places, futures, custodians, threads - against the JVM, rustc's code and the other Lisps

No bytecode VM: each module is compiled to machine code when it is compiled (raco make), not when it runs; only oversized outer bodies are interpreted. Chez's collector is generational and copying, marks old objects in place, and since Racket CS 7.9 / Chez 10 runs its collection in parallel threads, but stops the program to do it (no concurrent collector like ZGC); custodians account and limit memory (a Chez patch). Threads are green coroutines in Chez engines, and the cost shows in every function: add's slow path decrements a counter and calls event. Futures and, since 9.0, parallel threads run on OS threads; places are separate instances passing messages (whether they share one collector: not known yet).

Against HotSpot: no interpreter tier, no profile-driven JIT, no deoptimization; Racket inlines across modules from static facts (schemify's known procedures) where HotSpot speculates from the run. Against rustc's code: both native ahead of time, but Racket pays a tag test and an overflow branch on +, a timer check, and a collector; Rust pays none and frees by ownership checked at compile time. Against the other Lisps (lisp_stacks): like SBCL it prints every layer of its own native compiler and shares none with other languages; unlike SBCL it keeps no image - DrRacket's Run starts from the text each time.

Measured: a GC log shows minor collections of 2 ms and majors of 28 ms on a 96 MB heap (layers/7-gc-log.txt).

*Material:* [research/racket-and-drracket/2026-12-20/](../../research/racket-and-drracket/2026-12-20/)

Ask: `tad q row --id racket-runtime-beside`

</details>

<details><summary>Racket starts fast (racket/base 70 ms); DrRacket takes 3 s and 578 MB, and re-expands the whole module per edit (4.5 s on 6,005 lines): its design, plus fixable GUI defects</summary>

*Asked:* Why are Racket and above all DrRacket slow - measured here, with the known reasons, each nature or fixable

Racket itself is not slow to start: the core in 50 ms, racket/base in 70 ms, the full racket language in 190 ms (ICFP 2019 measured 461 ms on a 2011 machine). What costs is what is instantiated: typed/racket 360 ms, racket/gui/base 540 ms and 208 MB before any window. DrRacket took 3.07 s to its first window and held 578 MB; its own meter says 421 MB with nothing open. For comparison on the same machine: java Hello 20 ms and 41 MB (OpenJDK 27's class-data sharing), sbcl and a Rust binary under the clock's 10 ms (timings, series start-up).

Check Syntax, which DrRacket also runs in the background after each edit, cost 169 ms on a 446-line module and 4.5 s on a 6,005-line one; the expansion is most of it on most files (unit.rkt: expand 3.9 s), the annotation walk on others (base-env.rkt: expand 1.1 s, Check Syntax 4.2 s for 69,030 annotations) (series check-syntax).

The causes (slowness_causes), by nature. Inherent: DrRacket is a large Racket program whose memory is mostly its own code; the whole module is expanded again after every edit, in a second place with its own compile-time world; the editor, text%, is written in Racket over Cairo and redraws by window area. Fixable: results installed on the one GUI thread (Check Syntax blocks every tab, #208, open since 2018); the GTK backend's deep widget nesting (racket/gui #311); stale or shadowed compiled collections (here a user-scope scribble link warns on every run). Fixed: the first blue box's 2-3 s stall (#376), whole-region invalidation per keystroke (2012). So the IDE is slow by design where it is most like what we want - every edit re-derives the whole graph - and by defects in its GUI layer that could be fixed.

*Material:* [research/racket-and-drracket/2026-12-20/](../../research/racket-and-drracket/2026-12-20/)

Ask: `tad q row --id racket-slowness-measured`

</details>

<details><summary>19 DrRacket features, 13 shot here, 3 on Scribble's own code: each a view of the expander's bindings and module graph, not of text - the lens's way - but remade per edit and dropped</summary>

*Asked:* Which DrRacket features touch our notions - binding arrows, module graph, no file navigation and the rest - shown on this machine?

Sixteen features of DrRacket 9.3 (ide_features), ten run and shot on this machine by a driver inside DrRacket's own process (shots/drive.rkt, a fresh profile): no file tree (a file comes by Open or by a require); Check Syntax's arrows from each binding to its uses, drawn on the text, including into another module's require; tooltips and the status line; rename by binding; unused requires; blue boxes (documentation reached by the name's binding); Run, where the REPL is the module and is reset each time; the module browser (the require graph drawn); the macro stepper (each expansion step); teaching languages and #lang per file; the algebraic stepper; debugger, profiler and coverage over errortrace; Check Syntax as a library (show-content) that racket-langserver serves over LSP; plug-ins and the online expansion API; search, tabs, the log follower and the memory meter.

What they share: each is a view of the expander's result - the bindings and the module graph the compiler made - not of the text searched. That is the lens's way: join where the shape is made, draw it where someone looks. What they lack: the graph is remade from the whole text after each edit and dropped when the window closes; an arrow stops at the require line instead of crossing into one graph of the whole program; a rename reaches one module.

On the Racket authors' own code (the author's note, turn 2026-12-20 after 205700): DrRacket driven on a checkout of racket/scribble (7d6a114b, read only, left unchanged) by shots/drive-scribble.rkt. A require's arrows reach every name it brings into manual-proc.rkt; a Scribble document's names are bindings with arrows like a program's; the module browser draws manual-proc.rkt's graph of about 30 modules but had drawn nothing for scribble/manual when the run's 500 s bound came. Headless, Check Syntax takes 0.16-1.6 s on Scribble's modules and documents (4,078 arrows in manual-proc.rkt). Driven, the arrows of one part of manual-proc.rkt were never drawn and the rename dialog opened in one of four runs, each run logging an editor index error - why is not known yet.

*Material:* [research/racket-and-drracket/2026-12-20/](../../research/racket-and-drracket/2026-12-20/)

Ask: `tad q row --id drracket-features-shown`

</details>

<details><summary>Scribble makes a document a program, tad a page a query's answer: ours better for facts (typed, askable, checked, dated), Scribble for code docs, abstraction and one index</summary>

*Asked:* Scribble against tad and ikb by their natures: where they overlap, the gaps each has, which does what better or worse, what one could take

Thirteen aspects (nature_comparisons). By nature Scribble makes a document a program - #lang scribble/manual, prose with @-escapes, run to a tree a renderer writes - while tad and ikb make a page the answer of a query over typed rows. Both make the document something computed, never kept by hand.

Ours is better where facts are concerned: where facts live (typed, checked rows against prose), what can be asked (every record by named queries against Scribble's index of tags), staleness (compose --check fails CI where raco setup warns), provenance (each source with its day, against none per claim), and the identity of a target (an id that survives a move, where Scribble's tags carry a file module's absolute path).

Scribble is better where code and writing are concerned: documentation from the code itself (srcdoc's contract is both check and doc, blue boxes show it by binding), expressiveness (a language for prose, a repeated block a function, where our sources block is written out in 22 of 63 queries and the decisions block in 20), one index across every package (we have none across bases), and literate programs. Both do cross-references well, each with the identity its subject needs: Scribble links code by binding (our test document's map went to (lib racket/private/map.rkt) map, not to the name), we link facts by checked ids. Building: 0.7-0.8 s for one small Scribble document; 7.9 s for compose --check over every page of this base.

*Material:* [research/racket-and-drracket/2026-12-20/](../../research/racket-and-drracket/2026-12-20/)

Ask: `tad q row --id scribble-beside-tad`

</details>

<details><summary>Racket is already one of our notions: bindings as the compiler's graph every tool asks, many notations over one meaning; it is not one holding that graph live across a program</summary>

*Asked:* Where is Racket already what we discover for THE ONE and the rhizome, and where is it not?

Where Racket already is what we are discovering. (1) Bindings are the program's own graph, made by the compiler and given to every tool: Check Syntax, rename, blue boxes, Scribble's links and the module browser all ask the expansion, none searches text - the lens and nini (the name is not the thing) in practice. (2) Many notations over one meaning: a #lang reads any syntax into syntax objects and expands into the same kernel forms, so Racket, Typed Racket, Scribble, Rhombus (1.0, June 2026) and the teaching languages share bindings, modules and tools, and interoperate by require (Languages as Libraries, PLDI 2011; A Programmable Programming Language, CACM 2018). That is our finding that a dialect is a notation entering at the tokens or the tree, over one meaning (decision 2026-12-07-a-dialect-is-a-notation-over-rusts-meaning) - in Racket the entry is public and the dialects are libraries. (3) The running program as a view kept true: Run resets the REPL to the text. (4) Needs declared with the code: a package's info.rkt deps; submodules (test, main) instantiated only when asked.

Where it is not. The graph is not held: it is rebuilt from the whole text after each edit, in memory, per module, and dropped; there is no graph of the whole program across modules and packages (Greg Hendershott's pdb is a third-party attempt). A module's name is its file path, and a file is still the unit of storage. The meaning is dynamic: no ownership, types only in Typed Racket, contracts at run time. Its tools are one more runtime and GUI beside ours. And nothing below the expansion is open to the program: the lowering below is only watched.

*Material:* [research/racket-and-drracket/2026-12-20/](../../research/racket-and-drracket/2026-12-20/)

Ask: `tad q row --id racket-and-the-one`

</details>

## 8. The decision

**Take Racket's ideas, not its runtime: Check Syntax's arrows as the lens's first view of Rust, held across edits; Scribble's shared pieces and links by binding for tad** (`2026-12-20-take-check-syntaxs-arrows-not-racket`, 2026-12-20)

Take from Racket its ideas, not its runtime or its IDE. Three things carry over, each into the tool that owns it:

1. The lens's first view of a Rust program is Check Syntax's set: an arrow from each binding to each use drawn on the text, the tooltip (type, where it was imported from), the unused import, the rename set by binding, and the documentation reached by the binding (the blue box). All five are asked in-process of rust-analyzer, which already holds the bindings, as the lens decided (2026-12-08-the-lens-joins-at-rust-analyzers-tree). Beyond Racket, the set is held and moved by each edit, not remade from the whole text as DrRacket does after every keystroke; and an arrow crosses into the module that defines a name, within one graph of the whole program, where DrRacket's stops at the require line. The test is research/racket-and-drracket/2026-12-20/arrows: the arrows come from rust-analyzer's bindings (passes); they follow an edit without the whole text being handed over (fails: 206 bytes handed for a 6-byte edit, the seam of backlog lens-host-takes-the-tree).

2. For tad and ikb, two things from Scribble: a composed page's recurring blocks (sources, decisions, the next steps) become shared, named pieces instead of copies in each query, and a link from a page to code goes through the binding the compiler holds, never through the name as text. Both are offered to the tad engine's and ikb's owners as upstream items; one-research does not change the engine.

3. Racket's openness at the language layer stays a reference, not a model to copy into rustc: a Rust dialect still enters at the tokens or rust-analyzer's tree (2026-12-07-a-dialect-is-a-notation-over-rusts-meaning).

Nothing is installed system-wide and nothing goes to the Racket project. The Lisp decision stands (2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one).

*Why.* Measured here, 2026-12-20: Racket's tools are views of the expander's bindings (16 features, 10 shot), which is what the lens asks of rust-analyzer. Its cost is that the graph is remade per edit (Check Syntax 0.17-4.5 s per module; DrRacket 3.07 s and 578 MB to start), and that is what we must not copy. Scribble beside tad (13 aspects): ours better for facts, Scribble for writing and code documentation. The author's turn 2026-12-20-205700 asked for this comparison and for what carries over.

<details><summary>What was weighed and not chosen</summary>

Racket and DrRacket as THE ONE's platform: rejected. It is a second runtime with its own collector, beside Rust and not inside it. Its meaning is dynamic: no ownership, and types only in Typed Racket. Its IDE is slow by design where it matters most to us, since it rebuilds the whole graph after every edit (4.5 s on a 6,005-line module) and its editor and toolkit are written in Racket over GTK (3.07 s and 578 MB to a first window). And the Lisp decision found nothing a Lisp adds that Rust does not.

Racket as a front end for Rust (a #lang that emits Rust, or Rust read into syntax objects): rejected. It would put Racket's expander, not rustc's, in charge of what names mean, and it is the "skin over another semantics" the composition decision ruled out. A dialect enters at rust-analyzer's tree.

Taking nothing, and seeing Racket only as one more Lisp: rejected. It is the one system measured so far whose tools all ask the compiler's bindings rather than search the text, and the only one whose many notations share one meaning by design. It shows the lens and the dialect decision working at scale, with a quarter-century of use, and it shows where they cost: rebuilding the graph per edit.

Scribble in place of composed pages: rejected. It keeps prose, not facts: a document cannot be asked what it says, its references only warn when broken, and its tags carry a file's absolute path. Our pages exist so that the facts beneath them can be asked and checked.

Building DrRacket-like arrows in one-research: rejected. one-research holds no code. The view belongs to the lens's owner (rust-lowering-chains-lensed and rust-ide-one); the test here only states what it must do.

</details>

*Binds:* one-research; the lens's owner (rust-lowering-chains-lensed, rust-ide-one) for the arrows view; tad-engine and ikb for composed-page pieces and links by binding, by upstream items.

## 9. Next, and what proves it done

| Step | Status | Waits on | Proof |
|---|---|---|---|
| Composed pages share their recurring blocks (sources, decisions with what was rejected, next steps) as named pieces, not copies in each query - Scribble's abstraction, offered to tad-engine and ikb | open | - | one composed page of one-research written with a shared piece, and ikb compose --check passing |
| The lens draws Check Syntax's set for a Rust file - arrows binding to uses, tooltip, unused import, rename set, docs by binding - asked in-process of rust-analyzer and held across edits | open | lens-host-takes-the-tree | research/racket-and-drracket/2026-12-20/arrows: cargo test - the_arrows_follow_an_edit_without_the_whole_text passes |
| How Racket CS runs, stage by stage: pipeline_stages chain racket-cs with stage_parallels beside Rust's and the JVM's, composed as docs/composed/how-is/racket-cs-lowering-pipeline.md | open | - | ikb compose --check passes with the how-is page listed in docs/composed/README.md |

The failing test is [arrows](../../research/racket-and-drracket/2026-12-20/arrows/): `cargo test` passes `the_arrows_come_from_the_bindings` and fails `the_arrows_follow_an_edit_without_the_whole_text` (206 bytes handed for a 6-byte edit). Ask: `tad q next --about racket-and-drracket`

## 10. Where it came from

*The author, 2026-12-20T20:57:00+01:00:* "ok, i want to probe, research lookaround another stack/pl , the racket and its ide drracket and its modules like scribble and others, to make a research in one-research, composed properly with out latest advancments on composition. the research should touch and compare it with the rest of point that we touched for other languages , its own lowering pipeline and comparison with others (with proper names and references) , vm, gc, and so on, comparison of its scribble in comparison to tad/ikb upsides and downsides from perspective of their natures, where they overlap, where's gaps, whichone does something better and which one worse. why the racket is so slow, at least its ide, yet what features it has that make it very similar to notions that we are discoverying for THE ONE/rhizome, where the drracket doesnt have files navigation, it draws dependency graphs it has arrows drawn in the code area (and the rest of all the features need to be explored and demonstrated) . research lead can find and advance everything that is needed to touch the racket, drracket in the flash localy on machine, installing , setting it up, and using properly (i have already installed some with pacman, but havent looked on all this fully, like we are trying to do with this research) . do you understand the direction, have i missed something ?" (`tad q row --id 2026-12-20-205700`)

*The author, 2026-12-20T21:46:35+01:00:* "if some codebase to look at, to checkout ide features and so on is needed we can use canon of the authors /home/mll/build/scribble/ or any other of their canons. just a note" (`tad q row --id 2026-12-20-214635`)

<details><summary>The 30 sources, each with what was taken and the day it was read</summary>

- [DrRacket Tools: Accessing Check Syntax Programmatically](https://docs.racket-lang.org/drracket-tools/Accessing_Check_Syntax_Programmatically.html) - read 2026-12-20: show-content returns Check Syntax's annotations as vectors - syncheck:add-arrow/name-dup/pxpy, add-mouse-over-status, add-jump-to-definition, add-unused-require, add-docs-menu, add-rename-menu; make-traversal gives the walker
- [racket/drracket issues on performance: #117, #184, #208, #212, #350, #376, #585, #622, #715, #796](https://github.com/racket/drracket/issues/715) - read 2026-12-20 through gh: #715 (open 2025) Findler: when the window is large and the file is not short, scrolling and some editing are slow; #184 (closed 2018) typing slow at high resolution, reproduced with a bare text% in an editor-canvas%, partly fixed by racket/gui PR 95; #208 (open since 2018) Check Syntax blocks every tab until done; #350 (closed 2020) the buffer copied synchronously for background expansion; #212 text% always computes line information; #376 (fixed) a 2-3 s stall on the first blue box; #117 background expansion off on one CPU, a second place compiling continuously being too heavy; #796 unstable on Wayland, fine on X11; #585 the program contour slows highlighting at 4K; #622 a non-terminating macro makes Check Syntax run forever
- [DrRacket: The Racket Programming Environment (manual, 9.3)](https://docs.racket-lang.org/drracket/index.html) - read 2026-12-20: buttons (Check Syntax arrows blue and purple, rename, run resets the interactions), the interactions window, the module browser, the debugger, the teaching languages, searching, tabs, the log follower; no file or project browser in its contents
- [DrRacket Plugins: drracket:module-language-tools, online expansion](https://docs.racket-lang.org/tools/drracket_module-language-tools.html) - read 2026-12-20: on every change the editor's contents are sent to a separate place and expanded; the expander may be killed whenever the user types; results are handled on the GUI thread, where long work freezes DrRacket
- [DrRacket, now more responsive](https://blog.racket-lang.org/2012/11/drracket-now-more-responsive.html) - read 2026-12-20: a keystroke invalidated the whole visible region; Check Syntax results were installed in too large chunks; fixed by measuring: 80% of events under 26 ms, against about 60 ms before
- [files-viewer: a file tree for DrRacket](https://github.com/MatrixForChange/files-viewer) - read 2026-12-20: a third-party DrRacket plug-in adding a file tree from the View menu; created 2018-07, last push 2023-07, 84 stars; not shipped with Racket
- [Languages as Libraries](https://doi.org/10.1145/1993498.1993514) - PLDI 2011: a language is a library of macros over Racket's core; Typed Racket built that way, its type checker run inside the expansion (not opened)
- [Debugging hygienic macros](https://docs.racket-lang.org/macro-debugger/index.html) - Science of Computer Programming 75(7), 2010: the macro stepper records the expander's steps and shows them with macro hiding; the link is the tool's manual, the paper not opened
- [A Nanopass Infrastructure for Compiler Education](https://doi.org/10.1145/1016850.1016878) - ICFP 2004: the nanopass idea: a compiler as dozens of passes, each from one declared language to the next (not opened)
- [A Nanopass Framework for Commercial Compiler Development](https://doi.org/10.1145/2500365.2500618) - ICFP 2013: Chez Scheme's back end rewritten as many small passes over declared intermediate languages; the framework behind cpnanopass.ss (not opened; cited for the framework)
- [A Programmable Programming Language](https://doi.org/10.1145/3127323) - CACM 61(3), 2018: language-oriented programming - a program made of many small languages, each a module, linked over one core (not opened)
- [racket-users: DrRacket Background Expansion Memory Usage](https://groups.google.com/g/racket-users/c/GhEQoyIFekM) - seen 2026-12-20: the background expansion place took 60% of 8 GB
- [Supplementary Material for Rebuilding Racket on Chez Scheme](https://www-old.cs.utah.edu/plt/rkt-on-chez/appendix.pdf) - read 2026-12-20: on an i7-2600, Racket 7.3: racket -n 91 ms CS against about 46 ms BC; racket -l racket 461 against about 288 ms; DrRacket peak 709 MB CS against 414 MB BC, mostly the code that implements DrRacket; the distribution built in 1 h 55 min
- [Rebuilding Racket on Chez Scheme (Experience Report)](https://doi.org/10.1145/3341642) - read 2026-12-09: Racket's C core replaced by Chez Scheme, the expander and I/O rewritten in Racket; it 'works well - as long as we're allowed a few patches to Chez Scheme'
- [Racket FFI: Virtual Machine Primitives (ffi/unsafe/vm)](https://docs.racket-lang.org/foreign/vm.html) - read 2026-12-20: vm-primitive and vm-eval reach Chez Scheme beneath Racket CS from a Racket program
- [Racket Reference: Syntax Model, Fully Expanded Programs](https://docs.racket-lang.org/reference/syntax-model.html) - read 2026-12-20: the kernel forms every module expands into: module, #%module-begin, define-values, define-syntaxes, lambda, case-lambda, if, begin, let-values, letrec-values, set!, quote, quote-syntax, with-continuation-mark, #%app, #%top, #%variable-reference
- [racket/gui issues on performance: #115, #295, #311](https://github.com/racket/gui/issues/311) - read 2026-12-20: #311 (open 2023) scrolling 100 sliders takes seconds a frame; the GTK backend builds a deep GtkFixed/GtkEventBox nesting where a native program is flat, not seen on macOS; #115 text% and editor-canvas% too slow for much data, no data attached to ranges; #295 a canvas scroll range capped at 1,000,000 px, about 30,000 lines
- [racket-langserver](https://github.com/jeapostrophe/racket-langserver) - read 2026-12-20: serves DrRacket's Check Syntax results (definitions, references, hover, rename) over the Language Server Protocol
- [Racket Reference: Linklets and the Core Compiler](https://docs.racket-lang.org/reference/linklets.html) - read 2026-12-20: a linklet is (linklet imports exports body); compile-linklet, instantiate-linklet, linklet-export-variables in racket/linklet
- [Parallel Threads in Racket](https://blog.racket-lang.org/2025/11/parallel-threads.html) - read 2026-12-20: Racket 9.0 adds (thread #:pool p), a coroutine thread paired with a future; the collector runs in parallel with itself, not concurrently with the program
- [Racket package management: Package Metadata](https://docs.racket-lang.org/pkg/metadata.html) - read 2026-12-20: a package's info.rkt holds deps and build-deps in the info language; a catalog is a set of files served over HTTP (pkgs-all a hash from name to details)
- [racket/racket at tag v9.3: racket/src](https://github.com/racket/racket/tree/v9.3/racket/src) - read 2026-12-20: expander/ (read/, expand/, syntax/scope.rkt, compile/, extract/), schemify/ (known.rkt, inline.rkt, struct-convert.rkt, lift.rkt, jitify.rkt, interpret.rkt), cs/ (linklet.sls, rumble/, README.txt with the PLT_LINKLET_SHOW variables), thread/, io/, ChezScheme/ (Chez 10.5.0: s/cp0.ss, cptypes.ss, cpnanopass.ss 10,912 lines and 57 define-pass, cpprim.ss, np-languages.ss with 28 languages), bc/ (the old bytecode and JIT path, lightning/)
- [Rhombus v1.0](https://blog.racket-lang.org/2026/06/rhombus-v1.0.html) - seen in search 2026-12-20: Rhombus 1.0 released June 2026 on Racket 9.2; shrubbery notation over Racket's expander and runtime (the day not known yet)
- [Scribble: Closing the Book on Ad Hoc Documentation Tools](https://doi.org/10.1145/1596550.1596569) - ICFP 2009: documents are programs in #lang scribble, written with @-expressions; references to code are resolved through bindings with for-label (not opened; the claims checked by our own build, scribble/build.txt)
- [Scribble: In-Source Documentation (scribble/srcdoc)](https://docs.racket-lang.org/scribble/srcdoc.html) - read 2026-12-20: proc-doc/names makes one contract both the run-time check and the documentation; include-extracted pulls it into a document without running the library
- [Scribble: Cross-Reference Utilities (scribble/xref)](https://docs.racket-lang.org/scribble/xref.html) - read 2026-12-20: load-xref, xref-binding->definition-tag, xref-tag->path+anchor, xref-index; the installed index is in docindex.sqlite pointing at per-document out<n>.sxref files, installed by racket-index
- [Binding as Sets of Scopes](https://doi.org/10.1145/2837614.2837620) - POPL 2016: Racket's hygiene as each identifier carrying a set of scopes; a binding is found by the largest subset; the model of the expander in racket/src/expander (DOI as cited, read 2026-12-20 through the expander's sources)
- [Modeling an Algebraic Stepper](https://docs.racket-lang.org/stepper/index.html) - ESOP 2001: evaluation of the teaching languages shown as rewriting steps that agree with the language's reduction semantics; the link is the stepper's manual, the paper not opened
- [Submodules in Racket: You Want It When, Again?](https://doi.org/10.1145/2517208.2517211) - GPCE 2013: modules nested in a module (module+ test, main), instantiated only when asked (not opened)
- [The Design and Implementation of Typed Scheme](https://doi.org/10.1145/1328438.1328486) - POPL 2008: Typed Racket's origin - occurrence typing, sound interop with untyped modules by contracts at the edge (not opened)

</details>

