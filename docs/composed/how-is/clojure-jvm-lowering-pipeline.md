# How Clojure runs on the JVM: the lowering chain, stage by stage

A Clojure program starts as text and ends as machine code a CPU runs - but, unlike a Rust program, it gets there while it runs. Clojure's own compiler reads the text as data, lets macros rewrite it, analyses it and writes JVM bytecode, one class per function, straight into the running Java Virtual Machine. The JVM then checks and links each class, interprets it, watches how it runs, and compiles the hot parts to machine code in tiers - throwing that code away again when a guess turns out wrong - over a heap whose garbage collector runs beneath every stage. This page walks that chain from the top, as [How Rust compiles](compilation-lowering-pipeline.md) walks Rust's, and lays each stage beside the Rust stage it parallels: what is alike, what differs, and which stages have no counterpart at all.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q clojure-jvm-lowering-pipeline`) - 8 stages and 23 steps (table pipeline_stages, chain clojure-jvm), 8 graphs they hold (chain_graphs), 15 ways a program reaches in (stage_hooks), 32 parallels with Rust's chain (stage_parallels) - the same rows [the Rust page](compilation-lowering-pipeline.md) reads for its lines on the JVM - and 26 sources. Names are exact and linked to clojure-1.12.8 and jdk-27-ga, as each stage's observed_from names it; every name was checked on 2026-12-09. One function went through the whole chain on the author's desktop: [layers.txt](../../../research/clojure-lowering-chain/2026-12-09/layers/layers.txt). What the chain means for The ONE is on [Clojure and the JVM, seen through our lowering chain](../clojure-lowering-chain.md).*

## The whole, top to bottom

Each box is a stage; each arrow says what the next stage receives. The left box is Clojure's compiler, inside the running program; the right box is the JVM. The dotted box is what reads Clojure beside the compiler, as rust-analyzer does for Rust. The heap and its collector sit under every stage below bytecode.

```mermaid
flowchart TB
    start(["`a require (or load, or the -m of clojure.main) naming a namespace`"])
    subgraph clj["`Clojure's compiler, in the running program`"]
        direction TB
        cj_load["`**Loading a namespace: require and RT.load**`"]
        cj_front["`**Clojure's compiler: text to an Expr graph**`"]
        cj_emit["`**Emitting bytecode: one class per fn**`"]
    end
    subgraph jvm["`the JVM: HotSpot`"]
        direction TB
        jvm_load["`**The JVM takes a class: load, verify, link**`"]
        jvm_run["`**The interpreter, with profiles**`"]
        jvm_jit["`**The JIT: compiled in tiers, while it runs**`"]
        jvm_runtime["`**The runtime under every stage: heap and collector**`"]
    end
    start --> cj_load
    cj_load -- "`one top-level form's text`" --> cj_front
    cj_front -- "`an Expr graph`" --> cj_emit
    cj_emit -- "`the bytes of a class file`" --> jvm_load
    jvm_load -- "`a linked class's methods`" --> jvm_run
    jvm_run -- "`a hot method, its bytecode and profile`" --> jvm_jit
    jvm_runtime -. "`every allocation, from the interpreter and from compiled code`" .- jvm_run
    jvm_runtime -. "`under the compiled code too`" .- jvm_jit
    done(["`machine code installed in the code cache`"])
    jvm_jit --> done
    jvm_jit -. "`a guess failed: deoptimize`" .-> jvm_run
    beside["`**Beside the compiler: Clojure analysed in Clojure**`"]
    start -. "`source, or forms`" .-> beside
    beside -. "`the compiler's analysis again, as data`" .- cj_front
    classDef stage fill:#e8eef8,stroke:#33518a,color:#000
    classDef runtime fill:#fdf3dc,stroke:#a07a1c,color:#000
    classDef beside fill:#f4f4f4,stroke:#777,stroke-dasharray: 4 3,color:#000
    class cj_load,cj_front,cj_emit,jvm_load,jvm_run,jvm_jit stage
    class jvm_runtime runtime
    class beside beside
```

## Side by side: the JVM's chain and Rust's

Every stage and step of this chain, in order, with the Rust stage it parallels and how. *Alike*: the same idea, done another way. *Differs in kind*: the stage answers the Rust stage's question in a way of another kind. *No counterpart*: Rust's chain has nothing there. The Rust stages link to [How Rust compiles](compilation-lowering-pipeline.md).

| Clojure and the JVM | Rust and rustc | How | What differs |
|---|---|---|---|
| [Loading a namespace: require and RT.load](#loading-a-namespace-require-and-rtload) | [Cargo: the build plan](compilation-lowering-pipeline.md#cargo-the-build-plan) | alike | Cargo plans the whole build before anything runs and starts rustc once per crate; Clojure loads a namespace while the program runs, when a require first names it - loading is compiling, on demand. |
| [Finding it, and deciding source or classes](#finding-it-and-deciding-source-or-classes) | [The unit graph and freshness](compilation-lowering-pipeline.md#the-unit-graph-and-freshness) | alike | Cargo's fingerprint covers a unit's inputs and its dependencies' fingerprints; Clojure compares one timestamp - the __init class against the .clj - and knows nothing of what the namespace depends on. |
| [One form at a time: read, compile, run](#one-form-at-a-time-read-compile-run) | [Queries and the incremental cache](compilation-lowering-pipeline.md#queries-and-the-incremental-cache) | differs in kind | rustc's driver asks queries over the whole crate before any of it runs; Clojure reads, compiles and runs one top-level form before reading the next, so a macro defined earlier in a file shapes how later forms compile. |
| [Clojure's compiler: text to an Expr graph](#clojures-compiler-text-to-an-expr-graph) | *not laid beside one* | - | - |
| [Reading: text to data](#reading-text-to-data) | [Lexing](compilation-lowering-pipeline.md#lexing) | alike | rustc makes tokens - not yet a tree, and private to the compiler; Clojure's reader goes straight to a tree, and that tree is ordinary data the program itself holds. |
| [Reading: text to data](#reading-text-to-data) | [The lossless syntax tree](compilation-lowering-pipeline.md#the-lossless-syntax-tree) | differs in kind | rust-analyzer's tree keeps every character and gives the text back exactly; Clojure's reader keeps only line and column, so text does not come back from forms - an editor or clj-kondo parses again for that. |
| [Reading: text to data](#reading-text-to-data) | [Parsing](compilation-lowering-pipeline.md#parsing) | alike | Rust's AST has a type per construct (an item, an expression, a pattern) and exists only inside rustc; Clojure's forms are lists, vectors and symbols, the same values any program uses - code as data, which is why its macros need no syntax library. |
| [Macro expansion](#macro-expansion) | [Macro expansion and name resolution](compilation-lowering-pipeline.md#macro-expansion-and-name-resolution) | alike | Rust's procedural macros are separate compiled crates loaded into rustc, working on tokens, with hygiene; Clojure's macros are functions in the same running program, working on its data, with no hygiene beyond qualified symbols and gensyms - and expansion is interleaved with analysis, form by form. |
| [Analysis: special forms to Expr objects](#analysis-special-forms-to-expr-objects) | [Lowering to HIR](compilation-lowering-pipeline.md#lowering-to-hir) | alike | HIR is one form among several in rustc (then THIR, then MIR); Clojure's Expr graph is its only one - it evaluates or emits itself directly. |
| [Analysis: special forms to Expr objects](#analysis-special-forms-to-expr-objects) | [Type checking and trait solving](compilation-lowering-pipeline.md#type-checking-and-trait-solving) | differs in kind | rustc proves every expression's type and every trait bound and refuses a program that fails; Clojure checks no types: where a Java type is unknown it emits a reflective call made at run time, warned of only if *warn-on-reflection* is set. |
| [Emitting bytecode: one class per fn](#emitting-bytecode-one-class-per-fn) | [The middle: MIR](compilation-lowering-pipeline.md#the-middle-mir) | differs in kind | Rust has a middle of its own - MIR, a control-flow graph where borrows are checked and the program optimised; Clojure has none: the Expr graph emits bytecode at once, and every optimisation is left to the JVM's JIT. |
| [Bytecode for each fn](#bytecode-for-each-fn) | [LLVM IR](compilation-lowering-pipeline.md#llvm-ir) | alike | Bytecode is specified and stable (the JVM specification), and checked by the VM before it runs; LLVM IR changes with each LLVM release and is trusted. Bytecode is a stack machine with names; LLVM IR is SSA with registers. |
| [Handing the class to the JVM, or to a file](#handing-the-class-to-the-jvm-or-to-a-file) | [Object files and Rust libraries](compilation-lowering-pipeline.md#object-files-and-rust-libraries) | alike | An object file is written to disk once per crate for the linker; a Clojure class is one per fn, usually never written anywhere - defined in memory, straight into the running VM. |
| [The JVM takes a class: load, verify, link](#the-jvm-takes-a-class-load-verify-link) | *not laid beside one* | - | - |
| [Parsing the class file](#parsing-the-class-file) | - | no counterpart | A Rust binary is loaded by the kernel and the dynamic loader without being read for meaning; the JVM parses every class it is given, at run time, into its own metadata. |
| [Verification](#verification) | [Borrow checking](compilation-lowering-pipeline.md#borrow-checking) | differs in kind | The verifier checks types on the operand stack and in the locals - that bytecode cannot forge a pointer - at load time, in the VM, for code from anyone; the borrow checker proves aliasing and lifetimes at compile time, which is what lets Rust have no collector. Bytecode can still leak, race and be freed only by the GC. |
| [Linking, resolution and initialisation](#linking-resolution-and-initialisation) | [Linking](compilation-lowering-pipeline.md#linking) | alike | The linker resolves every symbol of the program once, before it runs, into one file; the JVM resolves each reference lazily, the first time it is used, and a class can arrive later and be linked then - so the program's graph of calls is never closed. |
| [The interpreter, with profiles](#the-interpreter-with-profiles) | *not laid beside one* | - | - |
| [Running bytecode](#running-bytecode) | [MIR optimised](compilation-lowering-pipeline.md#mir-optimised) | differs in kind | rustc interprets only at compile time, for constants; the JVM begins every run of every method in its interpreter, and compiles only what turns hot. |
| [Profiles](#profiles) | - | no counterpart | rustc compiles before the program runs and knows nothing of how it will run; profile-guided optimisation (a separate build with -Cprofile-generate, a run, a rebuild with -Cprofile-use) is the nearest it comes, and it is outside the ordinary pipeline. The JVM profiles every run and compiles on that run's own profile. |
| [The JIT: compiled in tiers, while it runs](#the-jit-compiled-in-tiers-while-it-runs) | *not laid beside one* | - | - |
| [The compilation policy and its tiers](#the-compilation-policy-and-its-tiers) | - | no counterpart | rustc compiles every function once, at the level the build asks for (opt-level); there are no tiers, no queue, and nothing is compiled twice. The JVM chooses per method, at run time, how hard to compile it, and raises it as it stays hot. |
| [C1: the quick compiler](#c1-the-quick-compiler) | [LLVM's optimisation passes](compilation-lowering-pipeline.md#llvms-optimisation-passes) | alike | C1 compiles one hot method while the program runs, in milliseconds; LLVM at opt-level 0 compiles every function of a crate before it runs. |
| [C2: the optimizing compiler](#c2-the-optimizing-compiler) | [Instruction selection](compilation-lowering-pipeline.md#instruction-selection) | alike | C2's patterns are its .ad architecture descriptions, made into C++ by adlc when HotSpot is built; LLVM's are TableGen files made into SelectionDAG and GlobalISel tables. |
| [C2: the optimizing compiler](#c2-the-optimizing-compiler) | [LLVM's optimisation passes](compilation-lowering-pipeline.md#llvms-optimisation-passes) | alike | C2 speculates: it inlines along the one target this run has seen and leaves out branches never taken, guarded by checks that deoptimize if wrong. LLVM must be right for every possible run, so it cannot guess - it inlines what it can prove. |
| [The code cache](#the-code-cache) | [The executable](compilation-lowering-pipeline.md#the-executable) | differs in kind | A Rust executable is the machine code, fixed before the run; the code cache is filled during the run, method by method, and differs from one run to the next. |
| [The code cache](#the-code-cache) | [Machine code](compilation-lowering-pipeline.md#machine-code) | alike | LLVM's MC writes bytes into an object file, kept; HotSpot installs them in the code cache in memory, replaces them when a better tier is ready, and throws them away at exit - unless Leyden's AOT cache keeps them. |
| [Deoptimization](#deoptimization) | - | no counterpart | A Rust binary has no layer above it at run time to go back to: what was compiled is what runs. The JVM can throw a method's machine code away mid-call and rebuild its frames for the interpreter, because it keeps the bytecode and the debug info to do it. |
| [A JIT written in Java: JVMCI and Graal, until JDK 26](#a-jit-written-in-java-jvmci-and-graal-until-jdk-26) | [The back end: code generation and LLVM](compilation-lowering-pipeline.md#the-back-end-code-generation-and-llvm) | alike | rustc's codegen backend stays a published choice (Cranelift as a component, GCC experimental); JVMCI was removed from OpenJDK for JDK 27, so the JVM's back end is no longer swappable there. |
| [The runtime under every stage: heap and collector](#the-runtime-under-every-stage-heap-and-collector) | [Borrow checking](compilation-lowering-pipeline.md#borrow-checking) | differs in kind | Rust answers at compile time: ownership and borrows, checked in MIR, free each value when its owner goes out of scope, and no runtime is needed. The JVM answers at run time: a collector finds what nothing reaches, at the cost of a runtime under every stage, barriers compiled into the code, and pauses. |
| [Allocation](#allocation) | - | no counterpart | Rust has no allocator in its pipeline: a value lives on the stack unless the program asks for the heap (Box, Vec), through a global allocator the program can choose. On the JVM every Clojure value is a heap object, and only C2's escape analysis keeps some off the heap. |
| [Collection](#collection) | - | no counterpart | No stage of Rust's chain collects garbage; what the collector does at run time, ownership and the borrow checker settled at compile time - see the heap and its collector, above. |
| [Safepoints](#safepoints) | - | no counterpart | A Rust program is never stopped by its runtime: there is no VM to ask its threads to halt at known points. The JVM compiles polls into every loop so it can. |
| [Beside the compiler: Clojure analysed in Clojure](#beside-the-compiler-clojure-analysed-in-clojure) | [Beside rustc: rust-analyzer, the front end for editors](compilation-lowering-pipeline.md#beside-rustc-rust-analyzer-the-front-end-for-editors) | alike | rust-analyzer is one project holding the whole crate graph incrementally; Clojure has two that do part of it each - tools.analyzer.jvm analyses as the compiler does, clj-kondo reads without running - and in a running Clojure program the definitions are already live (all-ns). |
| [tools.analyzer.jvm: the analysis as maps](#toolsanalyzerjvm-the-analysis-as-maps) | [Semantics: definitions, references, types](compilation-lowering-pipeline.md#semantics-definitions-references-types) | alike | tools.analyzer's AST is plain maps any Clojure function can walk and rewrite; rust-analyzer's semantics are Rust types behind an unstable API (ra_ap_hir). |
| [clj-kondo: reading without running](#clj-kondo-reading-without-running) | [Name resolution: item trees and DefMaps](compilation-lowering-pipeline.md#name-resolution-item-trees-and-defmaps) | alike | clj-kondo exports its definitions and uses as data; rust-analyzer's DefMap stays inside its database. |

*What to see: the top half pairs off - reading, macros, analysis, bytecode, the object - each alike with a difference of degree. The middle of Rust's chain, MIR and its borrow checker, has no Clojure stage: Clojure goes from its analysis straight to bytecode. And the bottom half of the JVM's chain - profiles, tiers, deoptimization, the collector, safepoints - has nothing in Rust's at all: it is work Rust does once before the run, or proves unneeded, done again in every run.*

## Side by side: where the chains differ in kind

The stages whose Rust counterpart is of another kind, or missing: the JIT's tiers and profiles, deoptimization, the heap and its collector. Each row says what the JVM does at that point, and how Rust settles the same question - or why it never has it.

| The JVM does | When | Rust instead | What differs |
|---|---|---|---|
| [Parsing the class file](#parsing-the-class-file) | at run time, in every run | *nothing: no counterpart* | A Rust binary is loaded by the kernel and the dynamic loader without being read for meaning; the JVM parses every class it is given, at run time, into its own metadata. |
| [Verification](#verification) | at run time, in every run | [Borrow checking](compilation-lowering-pipeline.md#borrow-checking), before the run | The verifier checks types on the operand stack and in the locals - that bytecode cannot forge a pointer - at load time, in the VM, for code from anyone; the borrow checker proves aliasing and lifetimes at compile time, which is what lets Rust have no collector. Bytecode can still leak, race and be freed only by the GC. |
| [Running bytecode](#running-bytecode) | at run time, in every run | [MIR optimised](compilation-lowering-pipeline.md#mir-optimised), before the run | rustc interprets only at compile time, for constants; the JVM begins every run of every method in its interpreter, and compiles only what turns hot. |
| [Profiles](#profiles) | at run time, in every run | *nothing: no counterpart* | rustc compiles before the program runs and knows nothing of how it will run; profile-guided optimisation (a separate build with -Cprofile-generate, a run, a rebuild with -Cprofile-use) is the nearest it comes, and it is outside the ordinary pipeline. The JVM profiles every run and compiles on that run's own profile. |
| [The compilation policy and its tiers](#the-compilation-policy-and-its-tiers) | at run time, in every run | *nothing: no counterpart* | rustc compiles every function once, at the level the build asks for (opt-level); there are no tiers, no queue, and nothing is compiled twice. The JVM chooses per method, at run time, how hard to compile it, and raises it as it stays hot. |
| [The code cache](#the-code-cache) | at run time, in every run | [The executable](compilation-lowering-pipeline.md#the-executable), before the run | A Rust executable is the machine code, fixed before the run; the code cache is filled during the run, method by method, and differs from one run to the next. |
| [Deoptimization](#deoptimization) | at run time, in every run | *nothing: no counterpart* | A Rust binary has no layer above it at run time to go back to: what was compiled is what runs. The JVM can throw a method's machine code away mid-call and rebuild its frames for the interpreter, because it keeps the bytecode and the debug info to do it. |
| [The runtime under every stage: heap and collector](#the-runtime-under-every-stage-heap-and-collector) | at run time, in every run | [Borrow checking](compilation-lowering-pipeline.md#borrow-checking), before the run | Rust answers at compile time: ownership and borrows, checked in MIR, free each value when its owner goes out of scope, and no runtime is needed. The JVM answers at run time: a collector finds what nothing reaches, at the cost of a runtime under every stage, barriers compiled into the code, and pauses. |
| [Allocation](#allocation) | at run time, in every run | *nothing: no counterpart* | Rust has no allocator in its pipeline: a value lives on the stack unless the program asks for the heap (Box, Vec), through a global allocator the program can choose. On the JVM every Clojure value is a heap object, and only C2's escape analysis keeps some off the heap. |
| [Collection](#collection) | at run time, in every run | *nothing: no counterpart* | No stage of Rust's chain collects garbage; what the collector does at run time, ownership and the borrow checker settled at compile time - see the heap and its collector, above. |
| [Safepoints](#safepoints) | at run time, in every run | *nothing: no counterpart* | A Rust program is never stopped by its runtime: there is no VM to ask its threads to halt at known points. The JVM compiles polls into every loop so it can. |

## The stages at a glance

| Stage | What lives there | What comes in | What goes out | Done by | Put on the chain by |
|---|---|---|---|---|---|
| [Loading a namespace: require and RT.load](#loading-a-namespace-require-and-rtload) | The classpath - folders and jars the JVM was started with - holding each namespace twice at most: its source (a .clj file) and, if it was compiled ahead of time, its classes (an __init.class with one class per fn). And the running program's own table of namespaces, which require consults first. | a require (or load, or the -m of clojure.main) naming a namespace | the namespace's source text, form after form, to the compiler; or its ahead-of-time classes, straight to the JVM | [clojure.lang.RT.load (Java), called by clojure.core/require and load](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/RT.java#L450) | the program itself: (require 'probe.sumsq), or clojure.main -m at start |
| [Clojure's compiler: text to an Expr graph](#clojures-compiler-text-to-an-expr-graph) | One top-level form at a time: first as text, then as Clojure data, then as the same data with every macro expanded, then as a graph of Java objects the compiler can emit. | one top-level form's text | an Expr graph, rooted at an FnExpr or a DefExpr, ready to emit | [clojure.lang.LispReader, clojure.core's macros, clojure.lang.Compiler.analyze](https://github.com/clojure/clojure/tree/clojure-1.12.8/src/jvm/clojure/lang) | Compiler.load, eval, or the REPL |
| [Emitting bytecode: one class per fn](#emitting-bytecode-one-class-per-fn) | Class files being written: one per fn, with its constant pool, fields for the vars and constants it uses, and its methods - invoke, invokeStatic, the static initialiser. | an Expr graph | class files as bytes: one per fn, plus a namespace's __init class when compiled ahead of time | [ObjExpr.compile and each Expr's emit, through clojure.asm (10,411 lines, vendored)](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/Compiler.java#L4874) | eval (a form at a time) or compile (a namespace at once) |
| [The JVM takes a class: load, verify, link](#the-jvm-takes-a-class-load-verify-link) | The VM's own metadata for every class: an InstanceKlass with its Method objects, its constant pool, its fields' layout - outside the Java heap, in the space HotSpot calls metaspace. | the bytes of a class file | a class the VM can run, its methods ready for the interpreter | [HotSpot's class loading and linking (src/hotspot/share/classfile, 35,121 lines; oops)](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/classfile) | a class loader's defineClass - Clojure's DynamicClassLoader, or the application class loader for files |
| [The interpreter, with profiles](#the-interpreter-with-profiles) | Each method's bytecode, run as it is; and beside it the method's profile, built while it runs. | a linked class's methods | results, and profiles for the JIT | [HotSpot's template interpreter (src/hotspot/share/interpreter, 12,606 lines; cpu/x86/templateInterpreterGenerator_x86.cpp)](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/interpreter) | the first call of every method |
| [The JIT: compiled in tiers, while it runs](#the-jit-compiled-in-tiers-while-it-runs) | A queue of methods to compile, compiler threads, and each compiler's own IR: C1's HIR and LIR, C2's Sea of Nodes. | a hot method, its bytecode and profile | machine code installed in the code cache | [CompileBroker and CompilationPolicy, with C1 and C2](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/compiler) | counters crossing thresholds, asked of the compilation policy |
| [The runtime under every stage: heap and collector](#the-runtime-under-every-stage-heap-and-collector) | The Java heap - every Clojure value is an object there: each vector node, each closure, each boxed number - and the collector's own structures: regions, card tables, marking bitmaps, barriers compiled into the code. | every allocation, from the interpreter and from compiled code | memory reused | [HotSpot's collectors (src/hotspot/share/gc, 124,660 lines)](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/gc) | the VM at start (-XX:+UseG1GC and the others); an allocation that finds no room |
| [Beside the compiler: Clojure analysed in Clojure](#beside-the-compiler-clojure-analysed-in-clojure) | The same source, read again by tools written in Clojure, whose analysis is plain data rather than Java objects. | source, or forms | an analysis as data: an AST of maps, findings, definitions and uses | [tools.analyzer.jvm; clj-kondo](https://github.com/clojure/tools.analyzer.jvm) | a library (core.async's go), a linter, an editor |

## Loading a namespace: require and RT.load

**ns** - namespace: a named map from symbols to vars - the unit Clojure loads, as a crate is the unit Cargo builds.

*What lives there.* The classpath - folders and jars the JVM was started with - holding each namespace twice at most: its source (a .clj file) and, if it was compiled ahead of time, its classes (an __init.class with one class per fn). And the running program's own table of namespaces, which require consults first.

*What happens.* A require names a namespace. If it is already loaded, nothing happens. If not, RT.load finds it on the classpath, takes the compiled classes when they are newer than the source and the source otherwise, and hands the source to the compiler one form at a time. Unlike Cargo, this happens while the program runs: loading is compiling, on demand, namespace by namespace.

*Done by* [clojure.lang.RT.load (Java), called by clojure.core/require and load](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/RT.java#L450). *Explained in* [https://clojure.org/reference/compilation](https://clojure.org/reference/compilation). *Put on the chain by* the program itself: (require 'probe.sumsq), or clojure.main -m at start.

*Beside Rust:* alike - [Cargo: the build plan](compilation-lowering-pipeline.md#cargo-the-build-plan). Both decide what to compile and in what order, one unit at a time: a namespace for Clojure, a crate for Cargo. Cargo plans the whole build before anything runs and starts rustc once per crate; Clojure loads a namespace while the program runs, when a require first names it - loading is compiling, on demand.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_cj_load(["`a require (or load, or the -m of clojure.main) naming a namespace`"])
    cj_load_find["`**Finding it, and deciding source or classes**`"]
    cj_load_forms["`**One form at a time: read, compile, run**`"]
    in_cj_load --> cj_load_find
    cj_load_find -- "`the source to compile, or the __init class to load`" --> cj_load_forms
    out_cj_load(["`the namespace's source text, form after form, to the compiler, or its ahead-of-time classes, straight to the JVM`"])
    cj_load_forms --> out_cj_load
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class cj_load_find,cj_load_forms step
```

### Finding it, and deciding source or classes

*What lives there.* Two resources looked up on the classpath: probe/sumsq.clj and probe/sumsq__init.class, each with its last-modified time.

*What happens.* RT.load asks the class loader for both. When the class exists and is newer than the source, the namespace is loaded from its classes; otherwise the source is compiled. That one timestamp comparison is all of Clojure's freshness: no fingerprints, no dependency graph.

*Comes in:* the namespace's name turned into a path. *Goes out:* the source to compile, or the __init class to load.

*Done by* [RT.load (lines 450-470: lastModified of the class against the source)](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/RT.java#L450). *Put on the chain by* require.

*Beside Rust:* alike - [The unit graph and freshness](compilation-lowering-pipeline.md#the-unit-graph-and-freshness). Both ask whether a unit's compiled form is fresh, to skip compiling it again. Cargo's fingerprint covers a unit's inputs and its dependencies' fingerprints; Clojure compares one timestamp - the __init class against the .clj - and knows nothing of what the namespace depends on.

### One form at a time: read, compile, run

*What lives there.* A reader over the file, and the namespace as it grows: each def adds a var before the next form is read.

*What happens.* Compiler.load reads one top-level form, compiles it, runs it, and only then reads the next. So a macro defined on line 10 is used on line 20 of the same file, and a namespace's later forms see what its earlier ones did - the program shapes its own compiler while it is being compiled.

*Comes in:* the source text. *Goes out:* each top-level form, one by one, to the reader and the compiler; each run for its effect.

*Done by* [clojure.lang.Compiler.load](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/Compiler.java#L8188). *Explained in* [https://clojure.org/reference/evaluation](https://clojure.org/reference/evaluation). *Put on the chain by* RT.load.

*The graph it holds:* **The namespaces and their vars, held by the running program** - nodes: namespaces and vars; edges: a namespace interns a var, refers to another namespace's var, aliases another namespace. The definitions half of the rhizome's graph, live; the uses are not kept here but in each fn class's constants. *Reached:* stable, in-process - all-ns, ns-interns, ns-refers, ns-aliases, ns-publics and a var's metadata (:file, :line, :arglists) - ordinary functions of clojure.core. Counted here: 1181 nodes, 10351 edges.

*Beside Rust:* differs in kind - [Queries and the incremental cache](compilation-lowering-pipeline.md#queries-and-the-incremental-cache). Both are what drives the compiler through one unit. rustc's driver asks queries over the whole crate before any of it runs; Clojure reads, compiles and runs one top-level form before reading the next, so a macro defined earlier in a file shapes how later forms compile.

## Clojure's compiler: text to an Expr graph

*What lives there.* One top-level form at a time: first as text, then as Clojure data, then as the same data with every macro expanded, then as a graph of Java objects the compiler can emit.

*What happens.* The reader turns text into data; macros - Clojure functions - rewrite the data until only special forms are left; the analyzer turns special forms into Expr objects with every name bound to a local, a var or a Java member. No types are checked: where the Java type is unknown, the call goes through reflection at run time, with a warning if asked for.

*Done by* [clojure.lang.LispReader, clojure.core's macros, clojure.lang.Compiler.analyze](https://github.com/clojure/clojure/tree/clojure-1.12.8/src/jvm/clojure/lang). *Explained in* [https://clojure.org/reference/evaluation](https://clojure.org/reference/evaluation). *Put on the chain by* Compiler.load, eval, or the REPL.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_cj_front(["`one top-level form's text`"])
    cj_read["`**Reading: text to data**<br/>EDN`"]
    cj_macroexpand["`**Macro expansion**`"]
    cj_analyze["`**Analysis: special forms to Expr objects**<br/>Expr`"]
    in_cj_front --> cj_read
    cj_read -- "`one form: Clojure data`" --> cj_macroexpand
    cj_macroexpand -- "`a form of special forms and function calls only`" --> cj_analyze
    out_cj_front(["`an Expr graph, rooted at an FnExpr or a DefExpr, ready to emit`"])
    cj_analyze --> out_cj_front
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class cj_read,cj_macroexpand,cj_analyze step
```

### Reading: text to data

**EDN** - extensible data notation: the reader's syntax for data alone - lists, vectors, maps, sets, keywords, tagged literals - read by clojure.edn without running anything.

*What lives there.* Characters, and what they become: PersistentList, PersistentVector, Symbol, Keyword, String, numbers - with the line and column kept as metadata on each form.

*What happens.* LispReader reads one form, dispatching on its first character: ( a list, [ a vector, { a map, : a keyword, # a dispatch (sets, regexes, #(...) fns, reader conditionals, tagged literals). Comments and layout are dropped. The result is a value any Clojure program holds and changes - code is data from here on.

*Comes in:* text. *Goes out:* one form: Clojure data.

*Done by* [clojure.lang.LispReader (1,702 lines, Java); clojure.tools.reader is the same reader written in Clojure](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/LispReader.java). *Explained in* [https://clojure.org/reference/reader](https://clojure.org/reference/reader). *Put on the chain by* Compiler.load, read, read-string, the REPL.

*The form it makes:* Read forms: the program as data - `a PersistentList of Symbol, Symbol, String, PersistentVector, PersistentList, with {:line 4 :column 1} as metadata` (`tad q row --id clj-read-forms`)

*The graph it holds:* **The read forms** - a tree of Clojure data - lists, vectors, maps, symbols, literals - with line and column as metadata; no comments, no layout *Reached:* stable, in-process - read, read-string, clojure.edn/read; tools.reader for a reader in Clojure that keeps more positions.

*A program reaches in:* tagged literals and *data-readers* (#inst, #uuid, one's own #my/tag); reader conditionals (#?(:clj ...)); read and read-string as functions - stable, reads yes, writes own-copy. Counted here: layers.txt section 2: LispReader/read gave the form as data with its line and column.

*Beside Rust:* alike - [Lexing](compilation-lowering-pipeline.md#lexing). Both turn characters into the first units of the program. rustc makes tokens - not yet a tree, and private to the compiler; Clojure's reader goes straight to a tree, and that tree is ordinary data the program itself holds.

*Beside Rust:* differs in kind - [The lossless syntax tree](compilation-lowering-pipeline.md#the-lossless-syntax-tree). Both are the program's text as a tree. rust-analyzer's tree keeps every character and gives the text back exactly; Clojure's reader keeps only line and column, so text does not come back from forms - an editor or clj-kondo parses again for that.

*Beside Rust:* alike - [Parsing](compilation-lowering-pipeline.md#parsing). Both make the program's tree from text, dropping comments and layout. Rust's AST has a type per construct (an item, an expression, a pattern) and exists only inside rustc; Clojure's forms are lists, vectors and symbols, the same values any program uses - code as data, which is why its macros need no syntax library.

### Macro expansion

*What lives there.* The form, and every macro it calls: a macro is a var holding a Clojure function marked :macro, given the form (&form) and the locals in scope (&env).

*What happens.* Before analysing a list whose head names a macro, the compiler calls that macro with the unevaluated arguments and analyses what it returns instead, again and again, until the head is a special form or a function. defn becomes def and fn, fn becomes fn*, let becomes let*. Clojure has no hygiene of its own: syntax-quote qualifies symbols with their namespace and foo# makes fresh names.

*Comes in:* a form whose head may be a macro. *Goes out:* a form of special forms and function calls only.

*Done by* [Compiler.macroexpand1 (Java) calling the macros of clojure.core (71 in core.clj) and the program's own](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/Compiler.java#L7566). *Explained in* [https://clojure.org/reference/macros](https://clojure.org/reference/macros). *Put on the chain by* Compiler.analyze, on each list it meets.

*The form it makes:* Macroexpanded forms - `(def sum-sq (fn* ([xs] (let* [sq (fn* ([x] (* x x)))] (reduce + (map sq xs))))))` (`tad q row --id clj-macroexpanded`)

*A program reaches in:* defmacro: a Clojure function from forms to forms, run by the compiler on the program's own code; macroexpand to see it - stable, reads yes, writes yes. Counted here: layers.txt section 3: defn expanded to def and fn, then fn* and let*.

*Beside Rust:* alike - [Macro expansion and name resolution](compilation-lowering-pipeline.md#macro-expansion-and-name-resolution). Both rewrite the program before its meaning is fixed, by running code the program brings: macros. Rust's procedural macros are separate compiled crates loaded into rustc, working on tokens, with hygiene; Clojure's macros are functions in the same running program, working on its data, with no hygiene beyond qualified symbols and gensyms - and expansion is interleaved with analysis, form by form.

### Analysis: special forms to Expr objects

**Expr** - the compiler's node interface: a Java object that can evaluate itself (eval) and emit its own bytecode (emit) - 43 kinds, package-private.

*What lives there.* The Expr graph: FnExpr, FnMethod, LetExpr, InvokeExpr, StaticMethodExpr, VarExpr, LocalBindingExpr ... A graph, not a tree - a method points back to its fn and its enclosing method, every use of a local to its one LocalBinding - and the compiler's dynamic vars: the namespace, the locals in scope, the loop's recur target.

*What happens.* Compiler.analyze reads each special form with its parser (DefExpr.Parser, LetExpr.Parser, the 24 of the specials map), resolves every symbol to a local, a var (by the namespace's map) or a Java class and member (by reflection, when the types are known), inlines what core marks :inline - (* x x) becomes a static call to Numbers.multiply - and records which locals each fn closes over and where each can be cleared. No type checking beyond Java's own members.

*Comes in:* a macroexpanded form. *Goes out:* an Expr graph.

*Done by* [Compiler.analyze and the Expr classes (Compiler.java, 9,681 lines)](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/Compiler.java#L7333). *Put on the chain by* eval, load, compile.

*The form it makes:* Analyzed Expr graph - `FnExpr -> FnMethod -> BodyExpr -> LetExpr [BindingInit sq = FnExpr ...] -> InvokeExpr reduce (VarExpr +, InvokeExpr map ...)` (`tad q row --id clj-analyzed-exprs`)

*The graph it holds:* **The compiler's Expr graph** - nodes: Expr objects (FnExpr, LetExpr, InvokeExpr, VarExpr, LocalBindingExpr ...); edges: child expressions, and back edges - a method to its fn (objx) and enclosing method (parent), every use of a local to its one LocalBinding *Reached:* internal, in-process - Compiler/analyze is public, but its result's interface Compiler$Expr is package-private: instance? on it throws IllegalAccessError from outside clojure.lang; the probe walked it by reflection, leaving the back edges out.

*A program reaches in:* Compiler/analyze called from Clojure, its Expr graph read by reflection (the interface is package-private) - none, reads yes, writes no. Counted here: layers.txt section 4: instance? on Compiler$Expr threw IllegalAccessError; walked by reflection, 9 levels, back edges left out.

*Beside Rust:* alike - [Lowering to HIR](compilation-lowering-pipeline.md#lowering-to-hir). Both take the expanded program to a form with sugar removed and every name bound to what it means. HIR is one form among several in rustc (then THIR, then MIR); Clojure's Expr graph is its only one - it evaluates or emits itself directly.

*Beside Rust:* differs in kind - [Type checking and trait solving](compilation-lowering-pipeline.md#type-checking-and-trait-solving). Both look up what a call refers to. rustc proves every expression's type and every trait bound and refuses a program that fails; Clojure checks no types: where a Java type is unknown it emits a reflective call made at run time, warned of only if *warn-on-reflection* is set.

## Emitting bytecode: one class per fn

**ASM** - a name, not an acronym (after the asm keyword of C): the Java library for reading and writing class files, vendored inside Clojure as clojure.asm.

*What lives there.* Class files being written: one per fn, with its constant pool, fields for the vars and constants it uses, and its methods - invoke, invokeStatic, the static initialiser.

*What happens.* Each fn's ObjExpr asks ASM for a class, then each Expr in it emits its own bytecode through a GeneratorAdapter: a var used becomes a static field filled in the static initialiser by RT.var and read with getRawRoot at each call; a call becomes invokeinterface IFn.invoke; a static Java call is emitted directly. There is no middle step: no IR between the Expr graph and bytecode, no optimisation here - the JIT does that later.

*Done by* [ObjExpr.compile and each Expr's emit, through clojure.asm (10,411 lines, vendored)](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/Compiler.java#L4874). *Explained in* [https://clojure.org/reference/compilation](https://clojure.org/reference/compilation). *Put on the chain by* eval (a form at a time) or compile (a namespace at once).

*Beside Rust:* differs in kind - [The middle: MIR](compilation-lowering-pipeline.md#the-middle-mir). Both stand between the checked program and the code generator. Rust has a middle of its own - MIR, a control-flow graph where borrows are checked and the program optimised; Clojure has none: the Expr graph emits bytecode at once, and every optimisation is left to the JVM's JIT.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_cj_emit(["`an Expr graph`"])
    cj_emit_asm["`**Bytecode for each fn**`"]
    cj_define["`**Handing the class to the JVM, or to a file**`"]
    in_cj_emit --> cj_emit_asm
    cj_emit_asm -- "`the bytes of one class file`" --> cj_define
    out_cj_emit(["`class files as bytes: one per fn, plus a namespace's __init class when compiled ahead of time`"])
    cj_define --> out_cj_emit
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class cj_emit_asm,cj_define step
```

### Bytecode for each fn

*What lives there.* For sum-sq: the class probe.sumsq$sum_sq extending AFunction, three static Var fields (reduce, +, map), invokeStatic (49 bytes) and invoke (7 bytes) calling it.

*What happens.* ASM writes the instructions each Expr emits, works out the stack sizes and the stack-map frames the verifier will need, and lays out the constant pool - the class's table of every name and literal it refers to.

*Comes in:* the Expr graph of one fn. *Goes out:* the bytes of one class file.

*Done by* [clojure.asm.ClassWriter and commons.GeneratorAdapter, driven by Compiler.java](https://github.com/clojure/clojure/tree/clojure-1.12.8/src/jvm/clojure/asm). *Put on the chain by* ObjExpr.compile.

*The form it makes:* JVM bytecode: one class per fn - `probe.sumsq$sum_sq.invokeStatic: new sq; getstatic const__0 (#'reduce); Var.getRawRoot; ... invokeinterface IFn.invoke` (`tad q row --id clj-bytecode`)

*The graph it holds:* **The uses, in each fn class's constants** - edges from a fn to every var it uses: sum-sq's class holds reduce, + and map as static Var constants filled by RT.var; with the namespaces' vars, the rhizome's graph whole *Reached:* file, written-out - read the class files compile writes, with javap or the ClassFile API (java.lang.classfile, stable since JDK 24); classes defined in memory are reached only by an agent.

*A program reaches in:* the ClassFile API (java.lang.classfile) or ASM: a program reads, writes and transforms class files itself, and defines them through a class loader - stable, reads yes, writes yes.

*Beside Rust:* alike - [LLVM IR](compilation-lowering-pipeline.md#llvm-ir). Both are where the language hands its program to someone else's back end, in a form many languages share: JVM bytecode as LLVM IR is for Rust, Clang, Swift. Bytecode is specified and stable (the JVM specification), and checked by the VM before it runs; LLVM IR changes with each LLVM release and is trusted. Bytecode is a stack machine with names; LLVM IR is SSA with registers.

### Handing the class to the JVM, or to a file

*What lives there.* Clojure's DynamicClassLoader - one per eval or load, keeping the classes it defined - or the folder *compile-path* names.

*What happens.* At eval or load, the bytes go straight to DynamicClassLoader.defineClass: the class exists only in memory (the JVM logs its source as __JVM_DefineClass__). Under compile, the same bytes are written to .class files, which a later run loads like any Java class. Either way, Clojure's work ends here and the JVM's begins.

*Comes in:* the bytes of a class. *Goes out:* a class defined in the running JVM, or a .class file.

*Done by* [clojure.lang.DynamicClassLoader.defineClass; Compiler.writeClassFile under compile](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/DynamicClassLoader.java#L44). *Put on the chain by* eval, load, compile.

*Beside Rust:* alike - [Object files and Rust libraries](compilation-lowering-pipeline.md#object-files-and-rust-libraries). Both are bytes with holes: symbolic references to be filled in later - a constant pool, relocations. An object file is written to disk once per crate for the linker; a Clojure class is one per fn, usually never written anywhere - defined in memory, straight into the running VM.

## The JVM takes a class: load, verify, link

**JVM** - Java Virtual Machine: the machine the class file is written for - here HotSpot, OpenJDK's, in C++.

*What lives there.* The VM's own metadata for every class: an InstanceKlass with its Method objects, its constant pool, its fields' layout - outside the Java heap, in the space HotSpot calls metaspace.

*What happens.* A class loader hands the VM a class's bytes; the VM parses them into its metadata, checks that the bytecode is type-safe, and links it: its symbolic references are resolved to real classes, methods and fields - lazily, the first time each is used - and its static initialiser runs before first use. Every language on the JVM meets the VM here, as class files.

*Done by* [HotSpot's class loading and linking (src/hotspot/share/classfile, 35,121 lines; oops)](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/classfile). *Explained in* [https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-5.html](https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-5.html). *Put on the chain by* a class loader's defineClass - Clojure's DynamicClassLoader, or the application class loader for files.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_jvm_load(["`the bytes of a class file`"])
    jvm_parse["`**Parsing the class file**`"]
    jvm_verify["`**Verification**`"]
    jvm_link["`**Linking, resolution and initialisation**`"]
    in_jvm_load --> jvm_parse
    jvm_parse -- "`an InstanceKlass, loaded`" --> jvm_verify
    jvm_verify -- "`a verified class`" --> jvm_link
    out_jvm_load(["`a class the VM can run, its methods ready for the interpreter`"])
    jvm_link --> out_jvm_load
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class jvm_parse,jvm_verify,jvm_link step
```

### Parsing the class file

*What lives there.* The class file's parts: magic number, version, constant pool, access flags, fields, methods with their Code attributes, stack-map tables.

*What happens.* ClassFileParser reads the bytes, checks the format, and builds the InstanceKlass and its Methods; an agent's transformer, if one is attached, sees the bytes first and may hand back others.

*Comes in:* bytes. *Goes out:* an InstanceKlass, loaded.

*Done by* [ClassFileParser (5,913 lines)](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/classfile/classFileParser.cpp). *Explained in* [https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-4.html](https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-4.html). *Put on the chain by* ClassLoader.defineClass.

*A program reaches in:* a java.lang.instrument agent: its ClassFileTransformer sees every class's bytes before they are parsed, and may re-transform loaded classes - stable, reads yes, writes yes.

*Beside Rust:* no counterpart - -. A Rust binary is loaded by the kernel and the dynamic loader without being read for meaning; the JVM parses every class it is given, at run time, into its own metadata.

### Verification

*What lives there.* Each method's bytecode with its stack-map frames: the types on the operand stack and in the locals at every branch target.

*What happens.* The verifier checks, method by method, that every instruction gets values of the types it needs, that the stack never over- or underflows, and that jumps land on instructions - by checking the frames the compiler (here ASM) wrote, in one pass. A class that fails is refused; nothing unsafe reaches the interpreter. This is the JVM's only static check, and it is about memory safety of the bytecode, not about the program's meaning.

*Comes in:* a loaded class. *Goes out:* a verified class.

*Done by* [Verifier (2,957 lines)](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/classfile/verifier.cpp). *Explained in* [https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-4.html](https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-4.html). *Put on the chain by* linking, before the class is first initialised.

*Beside Rust:* differs in kind - [Borrow checking](compilation-lowering-pipeline.md#borrow-checking). Both are a check on the program's lowered form that refuses what would be unsafe for memory. The verifier checks types on the operand stack and in the locals - that bytecode cannot forge a pointer - at load time, in the VM, for code from anyone; the borrow checker proves aliasing and lifetimes at compile time, which is what lets Rust have no collector. Bytecode can still leak, race and be freed only by the GC.

### Linking, resolution and initialisation

*What lives there.* The constant pool's symbolic references - class probe/sumsq$sum_sq$sq, method clojure/lang/IFn.invoke - and, once resolved, what each points at; the class's static initialiser.

*What happens.* Each symbolic reference is resolved the first time an instruction uses it: the class is found (loading it if needed), the method or field looked up, access checked, the result cached in the constant pool. An invokedynamic call site is linked by the program's own bootstrap method. Then the static initialiser runs once - for a Clojure fn class, the one that fills its Var fields with RT.var.

*Comes in:* a verified class. *Goes out:* a class ready to run, its references resolved as they are used.

*Done by* [LinkResolver, ConstantPool, InstanceKlass::initialize](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/interpreter/linkResolver.cpp). *Explained in* [https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-5.html](https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-5.html). *Put on the chain by* the first use of a reference, by the interpreter or compiled code.

*A program reaches in:* invokedynamic and MethodHandles: the program's own bootstrap method links a call site at run time, and may relink it - stable, reads yes, writes yes.

*Beside Rust:* alike - [Linking](compilation-lowering-pipeline.md#linking). Both resolve symbolic references to real definitions - a call to a method, a name to its address. The linker resolves every symbol of the program once, before it runs, into one file; the JVM resolves each reference lazily, the first time it is used, and a class can arrive later and be linked then - so the program's graph of calls is never closed.

## The interpreter, with profiles

*What lives there.* Each method's bytecode, run as it is; and beside it the method's profile, built while it runs.

*What happens.* Every method starts here. The template interpreter runs bytecode through machine-code templates HotSpot made for each instruction when it started, and counts: how often each method is called, each loop goes round, each branch is taken, which classes each call sees. Those counts decide what the JIT compiles and how it guesses.

*Done by* [HotSpot's template interpreter (src/hotspot/share/interpreter, 12,606 lines; cpu/x86/templateInterpreterGenerator_x86.cpp)](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/interpreter). *Explained in* [https://openjdk.org/groups/hotspot/docs/RuntimeOverview.html](https://openjdk.org/groups/hotspot/docs/RuntimeOverview.html). *Put on the chain by* the first call of every method.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_jvm_run(["`a linked class's methods`"])
    jvm_interp["`**Running bytecode**`"]
    jvm_profile["`**Profiles**<br/>MDO`"]
    in_jvm_run --> jvm_interp
    in_jvm_run -. "`asks`" .-> jvm_profile
    out_jvm_run(["`results, and profiles for the JIT`"])
    jvm_interp --> out_jvm_run
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class jvm_interp step
    class jvm_profile under
```

### Running bytecode

*What lives there.* A frame per call: the locals, the operand stack, the bytecode index.

*What happens.* Each instruction jumps to its template; the template does the work in machine code and jumps to the next. Slow next to compiled code, but ready at once - no method waits to be compiled before it runs.

*Comes in:* a method's bytecode. *Goes out:* the method's effect.

*Done by* [TemplateInterpreter](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/interpreter/templateInterpreter.cpp). *Put on the chain by* a call of a method not yet compiled.

*A program reaches in:* -Xint and -XX:CompileCommand=exclude: keep methods in the interpreter - stable, reads no, writes chooses.

*Beside Rust:* differs in kind - [MIR optimised](compilation-lowering-pipeline.md#mir-optimised). Both interpret the program's IR: HotSpot's interpreter runs bytecode, rustc's CTFE runs MIR to compute constants (Miri runs whole programs on the same engine). rustc interprets only at compile time, for constants; the JVM begins every run of every method in its interpreter, and compiles only what turns hot.

### Profiles

**MDO** - MethodData object: one method's profile - counts per call, branch and loop, and the receiver classes seen at each call site.

*What lives there.* Invocation and back-edge counters, and the MethodData of each warm method.

*What happens.* Counters cross thresholds and the compilation policy is asked whether to compile; the MethodData records what this run actually does, so C2 can speculate on it - inline the one IFn.invoke target ever seen at a call site, leave out a branch never taken.

*Comes in:* every call and branch. *Goes out:* counts and types for the compilation policy and C2.

*Done by* [MethodData, MethodCounters](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/oops/methodData.hpp). *Put on the chain by* the interpreter and C1's tier-3 code.

*Beside Rust:* no counterpart - -. rustc compiles before the program runs and knows nothing of how it will run; profile-guided optimisation (a separate build with -Cprofile-generate, a run, a rebuild with -Cprofile-use) is the nearest it comes, and it is outside the ordinary pipeline. The JVM profiles every run and compiles on that run's own profile.

## The JIT: compiled in tiers, while it runs

**JIT, C1, C2** - JIT: just-in-time compiler, compiling while the program runs; C1: HotSpot's client compiler, quick; C2: its server compiler, optimizing.

*What lives there.* A queue of methods to compile, compiler threads, and each compiler's own IR: C1's HIR and LIR, C2's Sea of Nodes.

*What happens.* A method that gets hot is compiled in the background while the program goes on in the interpreter. Tiered: level 0 the interpreter; 1-3 C1, quickly, with or without counting; 4 C2, slowly and well, on the profile. sum-sq went to tier 3 after about 1.7 s and to tier 4 at 1.87 s, its tier-3 code then made not entrant. The lowering to machine code happens here, on this run, and again on the next.

*Done by* [CompileBroker and CompilationPolicy, with C1 and C2](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/compiler). *Explained in* [https://openjdk.org/groups/hotspot/docs/HotSpotGlossary.html](https://openjdk.org/groups/hotspot/docs/HotSpotGlossary.html). *Put on the chain by* counters crossing thresholds, asked of the compilation policy.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_jvm_jit(["`a hot method, its bytecode and profile`"])
    jvm_policy["`**The compilation policy and its tiers**`"]
    jvm_c1["`**C1: the quick compiler**<br/>HIR, LIR`"]
    jvm_c2["`**C2: the optimizing compiler**<br/>Sea of Nodes`"]
    jvm_codecache["`**The code cache**<br/>nmethod`"]
    jvm_deopt["`**Deoptimization**`"]
    jvm_graal["`**A JIT written in Java: JVMCI and Graal, until JDK 26**<br/>JVMCI`"]
    in_jvm_jit --> jvm_c1
    jvm_c1 -- "`machine code (tiers 1-3)`" --> jvm_c2
    jvm_c2 -- "`machine code (tier 4) with debug info for deoptimization`" --> jvm_codecache
    jvm_codecache -- "`code the CPU runs`" --> jvm_deopt
    in_jvm_jit -. "`asks`" .-> jvm_policy
    in_jvm_jit -. "`asks`" .-> jvm_graal
    out_jvm_jit(["`machine code installed in the code cache`"])
    jvm_deopt --> out_jvm_jit
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class jvm_c1,jvm_c2,jvm_codecache,jvm_deopt step
    class jvm_policy,jvm_graal under
```

### The compilation policy and its tiers

*What lives there.* Tiers 0 to 4 (compilerDefinitions.hpp: CompLevel_none 0 the interpreter, simple 1, limited_profile 2, full_profile 3 for C1, full_optimization 4 for C2), thresholds, the compile queue's length.

*What happens.* Decides, per method, when to compile and at which tier, and moves it up as it stays hot; a method whose speculation failed too often is compiled again without it.

*Comes in:* counters crossing thresholds. *Goes out:* compile tasks for C1 or C2.

*Done by* [CompilationPolicy (1,498 lines)](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/compiler/compilationPolicy.cpp). *Put on the chain by* the interpreter and tier-2/3 code.

*A program reaches in:* -XX:TieredStopAtLevel, -XX:CompileCommand (inline, dontinline, compileonly), -XX:+PrintCompilation: choose and watch what is compiled, at which tier - stable, reads text, writes chooses. Counted here: layers.txt section 8: PrintCompilation showed sum-sq at tiers 2, 3, then 4.

*Beside Rust:* no counterpart - -. rustc compiles every function once, at the level the build asks for (opt-level); there are no tiers, no queue, and nothing is compiled twice. The JVM chooses per method, at run time, how hard to compile it, and raises it as it stays hot.

### C1: the quick compiler

**HIR, LIR** - C1's high-level IR (an SSA graph of basic blocks built from the bytecode) and low-level IR (close to machine instructions).

*What lives there.* For one method: HIR - basic blocks in SSA form, with small methods inlined - then LIR and a linear-scan register allocation.

*What happens.* Bytecode to HIR with a few cheap optimisations, HIR to LIR, registers, machine code - fast, so warm code leaves the interpreter soon; at tier 3 it also keeps counting for C2.

*Comes in:* bytecode and a little profile. *Goes out:* machine code (tiers 1-3).

*Done by* [C1 (src/hotspot/share/c1, 29,486 lines)](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/c1). *Put on the chain by* the compilation policy.

*The form it makes:* C1: HIR and LIR, the quick JIT - `1732 3809 3 probe.sumsq$sum_sq::invoke (7 bytes) - compiled at tier 3, later 'made not entrant'` (`tad q row --id jvm-c1-ir`)

*The graph it holds:* **C1's HIR** - basic blocks in SSA form; edges: control flow between blocks, uses of each value *Reached:* none, none - not on a product build: printing C1's graphs (PrintCFGToFile, for the c1visualizer) needs a debug build of HotSpot.

*Beside Rust:* alike - [LLVM's optimisation passes](compilation-lowering-pipeline.md#llvms-optimisation-passes). Both compile from an SSA graph of basic blocks to machine code, choosing speed of compiling over speed of the result - as a Rust debug build (opt-level 0) does. C1 compiles one hot method while the program runs, in milliseconds; LLVM at opt-level 0 compiles every function of a crate before it runs.

### C2: the optimizing compiler

**Sea of Nodes** - C2's IR: one graph where data and control are both edges and nodes float until scheduled - Click and Paleczny's design (1995).

*What lives there.* For one method and all it inlines: the ideal graph, its loops, its type facts from the profile; then machine nodes chosen by rules from the architecture description (x86.ad), scheduled, given registers.

*What happens.* Parses the bytecode into the graph, inlining deep along the profile (through Clojure's IFn.invoke to the one target seen), speculates on types and untaken branches with guards that deoptimize if wrong, optimises - global value numbering, loop opts, escape analysis that can remove allocations - then selects instructions, schedules, allocates registers and emits.

*Comes in:* bytecode and the full profile. *Goes out:* machine code (tier 4) with debug info for deoptimization.

*Done by* [C2 (src/hotspot/share/opto, 127,363 lines); adlc turns the .ad files into C++](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/opto). *Put on the chain by* the compilation policy.

*The form it makes:* C2: the Sea of Nodes, the optimizing JIT - `1871 3836 4 probe.sumsq$sum_sq::invoke (7 bytes)` (`tad q row --id jvm-c2-sea-of-nodes`)

*The graph it holds:* **C2's Sea of Nodes** - one graph: nodes are operations and control points; edges are data and control dependences; nodes float until scheduled *Reached:* none, none - not on a product build: -XX:PrintIdealGraphFile and the IdealGraphVisualizer need a debug build of HotSpot.

*Beside Rust:* alike - [Instruction selection](compilation-lowering-pipeline.md#instruction-selection). Both turn a graph of generic operations into the CPU's instructions by patterns written per architecture. C2's patterns are its .ad architecture descriptions, made into C++ by adlc when HotSpot is built; LLVM's are TableGen files made into SelectionDAG and GlobalISel tables.

*Beside Rust:* alike - [LLVM's optimisation passes](compilation-lowering-pipeline.md#llvms-optimisation-passes). Both optimise an SSA graph hard - inlining, value numbering, loop work, escape analysis or its equal - and pick instructions by rules written per CPU (C2's .ad files, LLVM's TableGen). C2 speculates: it inlines along the one target this run has seen and leaves out branches never taken, guarded by checks that deoptimize if wrong. LLVM must be right for every possible run, so it cannot guess - it inlines what it can prove.

### The code cache

**nmethod** - native method: HotSpot's name for one compiled method in the code cache, with its relocations, oops and debug info.

*What lives there.* nmethods in an executable region of memory, with what ties them to the VM: the objects they embed, the assumptions they rest on (this class has no subclass), and debug info to rebuild interpreter frames.

*What happens.* A compiled method is installed and calls go to it; when a better tier replaces it, or an assumption breaks, it is made not entrant and later freed. Nothing is written to a file - unless Leyden's AOT cache keeps it for the next run.

*Comes in:* machine code from C1 or C2. *Goes out:* code the CPU runs.

*Done by* [nmethod, CodeCache (src/hotspot/share/code, 18,903 lines)](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/code/nmethod.cpp). *Put on the chain by* a finished compilation.

*The form it makes:* Machine code in the code cache, and deoptimization - `x86-64 bytes of an nmethod; 'made not entrant: not used' when a higher tier replaces it` (`tad q row --id jvm-machine-code`)

*A program reaches in:* -XX:+PrintAssembly with the hsdis plugin: the machine code of each compiled method, printed - stable, reads text, writes no. Counted here: layers.txt section 9: hsdis absent here, so only raw bytes.

*A program reaches in:* Leyden's AOT cache (-XX:AOTCache): a training run's loaded classes, profiles and (JDK 28) code kept for later runs - stable, reads no, writes chooses.

*Beside Rust:* differs in kind - [The executable](compilation-lowering-pipeline.md#the-executable). Both are where the program's machine code lives while it runs. A Rust executable is the machine code, fixed before the run; the code cache is filled during the run, method by method, and differs from one run to the next.

*Beside Rust:* alike - [Machine code](compilation-lowering-pipeline.md#machine-code). Both end in machine code for the CPU, with the relocations it needs. LLVM's MC writes bytes into an object file, kept; HotSpot installs them in the code cache in memory, replaces them when a better tier is ready, and throws them away at exit - unless Leyden's AOT cache keeps them.

### Deoptimization

*What lives there.* A compiled frame whose guess failed, and the debug info that says how to rebuild it as interpreter frames.

*What happens.* When a guard fails - a class never seen arrives, a branch never taken is taken, a class loaded breaks a no-subclass assumption, or a class is redefined - the compiled frame is turned back into interpreter frames at that very point and the program goes on in the interpreter; the method may be compiled again with the new knowledge. The lowest layer is thrown away and remade while the program runs.

*Comes in:* a failed guard or a broken assumption. *Goes out:* interpreter frames, and later a new compilation.

*Done by* [Deoptimization (2,576 lines)](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/runtime/deoptimization.cpp). *Put on the chain by* compiled code reaching an uncommon trap, or the VM invalidating dependencies.

*Beside Rust:* no counterpart - -. A Rust binary has no layer above it at run time to go back to: what was compiled is what runs. The JVM can throw a method's machine code away mid-call and rebuild its frames for the interpreter, because it keeps the bytecode and the debug info to do it.

### A JIT written in Java: JVMCI and Graal, until JDK 26

**JVMCI** - JVM Compiler Interface: the Java API through which a compiler written in Java read HotSpot's bytecode and profiles and installed machine code.

*What lives there.* Nothing in OpenJDK 27: the interface was removed on 2026-05-26 (JDK-8382582). Until then, a jar holding Graal, and HotSpot's side of JVMCI.

*What happens.* From JDK 9 a compiler written in Java could replace C2 through JVMCI; Graal was that compiler, and Truffle's partial evaluator drove it to compile whole languages written as interpreters. JDK 17 took Graal out of the JDK, Oracle detached GraalVM from the Java SE train in 2025, Project Galahad was dissolved in March 2026, and JVMCI itself went for JDK 27.

*Comes in:* (until JDK 26) bytecode and profiles, through JVMCI. *Goes out:* (until JDK 26) machine code, installed through JVMCI.

*Done by* [Graal, in GraalVM - outside OpenJDK](https://github.com/openjdk/jdk/commit/2acf0dc98a8caacbdae72e801d500def9efbeabc). *Explained in* [https://openjdk.org/jeps/243](https://openjdk.org/jeps/243). *Put on the chain by* -XX:+EnableJVMCI -XX:+UseJVMCICompiler, until JDK 26.

*A program reaches in:* JVMCI: a JIT written in Java (Graal) replacing C2, reading bytecode and profiles and installing machine code - none, reads yes, writes yes. Counted here: jdk-27-ga: removed (commit 2acf0dc98a, 2026-05-26); no file under src/hotspot or make names JVMCI.

*Beside Rust:* alike - [The back end: code generation and LLVM](compilation-lowering-pipeline.md#the-back-end-code-generation-and-llvm). Both were a back end that can be swapped: Graal for C2 through JVMCI, as Cranelift or GCC for LLVM through rustc's codegen backend. rustc's codegen backend stays a published choice (Cranelift as a component, GCC experimental); JVMCI was removed from OpenJDK for JDK 27, so the JVM's back end is no longer swappable there.

## The runtime under every stage: heap and collector

**GC** - garbage collector: the part of the runtime that finds the objects nothing reaches any more and frees their memory.

*What lives there.* The Java heap - every Clojure value is an object there: each vector node, each closure, each boxed number - and the collector's own structures: regions, card tables, marking bitmaps, barriers compiled into the code.

*What happens.* Allocation is a pointer bump in the thread's own buffer; when space runs out, the collector finds what is still reachable from the threads' stacks and the VM's roots and frees the rest - concurrently, or briefly stopping the program at a safepoint. G1 by default; ZGC, Shenandoah, Parallel, Serial and Epsilon by flag. No stage above removes it: it is the platform Clojure chose.

*Done by* [HotSpot's collectors (src/hotspot/share/gc, 124,660 lines)](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/gc). *Explained in* [https://openjdk.org/groups/hotspot/docs/StorageManagement.html](https://openjdk.org/groups/hotspot/docs/StorageManagement.html). *Put on the chain by* the VM at start (-XX:+UseG1GC and the others); an allocation that finds no room.

*Beside Rust:* differs in kind - [Borrow checking](compilation-lowering-pipeline.md#borrow-checking). Both answer when memory may be freed. Rust answers at compile time: ownership and borrows, checked in MIR, free each value when its owner goes out of scope, and no runtime is needed. The JVM answers at run time: a collector finds what nothing reaches, at the cost of a runtime under every stage, barriers compiled into the code, and pauses.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_jvm_runtime(["`every allocation, from the interpreter and from compiled code`"])
    jvm_alloc["`**Allocation**<br/>TLAB`"]
    jvm_gc["`**Collection**`"]
    jvm_safepoint["`**Safepoints**`"]
    in_jvm_runtime --> jvm_alloc
    jvm_alloc -- "`an object on the heap`" --> jvm_gc
    in_jvm_runtime -. "`asks`" .-> jvm_safepoint
    out_jvm_runtime(["`memory reused`"])
    jvm_gc --> out_jvm_runtime
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class jvm_alloc,jvm_gc step
    class jvm_safepoint under
```

### Allocation

**TLAB** - thread-local allocation buffer: a piece of the heap one thread allocates in alone, by bumping a pointer.

*What lives there.* Each thread's TLAB; the object headers and class pointers of what is allocated.

*What happens.* new, and every persistent collection operation that makes a node, bumps the pointer in the thread's TLAB; C2's escape analysis can remove an allocation that never leaves its method.

*Comes in:* a request for an object. *Goes out:* an object on the heap.

*Done by* [ThreadLocalAllocBuffer and the collector's allocation path](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/gc/shared/threadLocalAllocBuffer.hpp). *Put on the chain by* new, in bytecode or compiled code.

*Beside Rust:* no counterpart - -. Rust has no allocator in its pipeline: a value lives on the stack unless the program asks for the heap (Box, Vec), through a global allocator the program can choose. On the JVM every Clojure value is a heap object, and only C2's escape analysis keeps some off the heap.

### Collection

*What lives there.* The roots (thread stacks, globals, the VM's own), the object graph, and per collector its regions and phases: G1 33,455 lines, Shenandoah 32,571, ZGC 26,645, shared 19,964, Parallel 7,972, Serial 3,342, Epsilon (allocates, never collects) 711.

*What happens.* The collector marks what is reachable from the roots and frees or compacts the rest; barriers the JIT compiled into the code tell it of pointer writes while it works alongside the program.

*Comes in:* a heap that is filling. *Goes out:* free space.

*Done by* [the chosen collector](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/gc/g1). *Put on the chain by* an allocation that finds no room, or the collector's own threads.

*The graph it holds:* **The object graph on the heap** - nodes: objects; edges: references between them, from the roots (thread stacks, globals) *Reached:* stable, written-out - a heap dump written to a file by HotSpotDiagnosticMXBean.dumpHeap (jdk.management) or jcmd GC.heap_dump, read by a heap analyser.

*A program reaches in:* -XX:+UseG1GC, UseZGC, UseShenandoahGC, UseParallelGC, UseSerialGC, UseEpsilonGC and their tuning; heap dumps to read the object graph - stable, reads yes, writes chooses.

*Beside Rust:* no counterpart - -. No stage of Rust's chain collects garbage; what the collector does at run time, ownership and the borrow checker settled at compile time - see the heap and its collector, above.

### Safepoints

*What lives there.* Polls compiled into loops and returns; the VM's request to stop.

*What happens.* When the VM needs every thread still - for some collection phases, for deoptimizing many methods, for redefining a class - each thread stops at its next poll, where its frames are known exactly. The stages below the bytecode meet here.

*Comes in:* the VM's request. *Goes out:* threads stopped at known points, then resumed.

*Done by* [SafepointSynchronize](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/runtime/safepoint.cpp). *Put on the chain by* the collector, deoptimization, class redefinition.

*Beside Rust:* no counterpart - -. A Rust program is never stopped by its runtime: there is no VM to ask its threads to halt at known points. The JVM compiles polls into every loop so it can.

## Beside the compiler: Clojure analysed in Clojure

*What lives there.* The same source, read again by tools written in Clojure, whose analysis is plain data rather than Java objects.

*What happens.* The compiler's Expr graph is closed to programs, so the tools that need an analysis make their own: tools.analyzer.jvm does the compiler's analysis again in Clojure as maps, and clj-kondo reads and analyses code without running it. They emit no code (tools.emitter.jvm, which does, stayed in beta).

*Done by* [tools.analyzer.jvm; clj-kondo](https://github.com/clojure/tools.analyzer.jvm). *Put on the chain by* a library (core.async's go), a linter, an editor.

*Beside Rust:* alike - [Beside rustc: rust-analyzer, the front end for editors](compilation-lowering-pipeline.md#beside-rustc-rust-analyzer-the-front-end-for-editors). Both do the front end's work again, apart from the compiler, for tools and editors. rust-analyzer is one project holding the whole crate graph incrementally; Clojure has two that do part of it each - tools.analyzer.jvm analyses as the compiler does, clj-kondo reads without running - and in a running Clojure program the definitions are already live (all-ns).

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_cj_beside(["`source, or forms`"])
    cj_beside_tana["`**tools.analyzer.jvm: the analysis as maps**`"]
    cj_beside_kondo["`**clj-kondo: reading without running**`"]
    in_cj_beside --> cj_beside_tana
    cj_beside_tana -- "`an AST of maps`" --> cj_beside_kondo
    out_cj_beside(["`an analysis as data: an AST of maps, findings, definitions and uses`"])
    cj_beside_kondo --> out_cj_beside
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class cj_beside_tana,cj_beside_kondo step
```

### tools.analyzer.jvm: the analysis as maps

*What lives there.* An AST of plain maps - {:op :invoke :fn {...} :args [...]} - with every symbol resolved, each node a value a program can walk and rewrite.

*What happens.* Macroexpands and analyses like Compiler.analyze, written in Clojure; passes annotate the tree (tags, locals, closed-overs). core.async's go macro takes this tree and rewrites the body into a state machine.

*Comes in:* forms. *Goes out:* an AST of maps.

*Done by* [tools.analyzer and tools.analyzer.jvm (1.4.0-beta2, 2026-12-07)](https://github.com/clojure/tools.analyzer.jvm). *Put on the chain by* a library or a tool calling analyze.

*The graph it holds:* **tools.analyzer's AST** - a tree of maps, {:op :invoke :fn ... :args [...]}, with :children naming each node's child keys; locals resolved to their binding nodes *Reached:* crate, in-process - a library from Maven Central or git (org.clojure/tools.analyzer.jvm), called as analyze.

*A program reaches in:* tools.analyzer.jvm's analyze: the same analysis as maps, a program may rewrite and hand to its own emitter - crate, reads yes, writes own-copy.

*Beside Rust:* alike - [Semantics: definitions, references, types](compilation-lowering-pipeline.md#semantics-definitions-references-types). Both give a program the analysed form of the code, names resolved, as an API. tools.analyzer's AST is plain maps any Clojure function can walk and rewrite; rust-analyzer's semantics are Rust types behind an unstable API (ra_ap_hir).

### clj-kondo: reading without running

*What lives there.* Its own parse of the source, and an analysis it can export as data: namespaces, var definitions, var usages, locals.

*What happens.* Reads Clojure without loading it - so without running a macro - and lints it; its analysis export is the definitions-and-uses graph an editor needs, the role rust-analyzer plays for Rust.

*Comes in:* source text. *Goes out:* findings, and an analysis of definitions and uses.

*Done by* [clj-kondo (a native binary made with GraalVM native-image)](https://github.com/clj-kondo/clj-kondo). *Put on the chain by* an editor, CI, a person.

*Beside Rust:* alike - [Name resolution: item trees and DefMaps](compilation-lowering-pipeline.md#name-resolution-item-trees-and-defmaps). Both resolve what each name means without compiling the code, to serve an editor. clj-kondo exports its definitions and uses as data; rust-analyzer's DefMap stays inside its database.

## The abbreviations and short names

| Short | Stands for | Where it lives |
|---|---|---|
| **ns** | namespace: a named map from symbols to vars - the unit Clojure loads, as a crate is the unit Cargo builds | [Loading a namespace: require and RT.load](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/RT.java#L450) |
| **EDN** | extensible data notation: the reader's syntax for data alone - lists, vectors, maps, sets, keywords, tagged literals - read by clojure.edn without running anything | [Reading: text to data](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/LispReader.java) |
| **Expr** | the compiler's node interface: a Java object that can evaluate itself (eval) and emit its own bytecode (emit) - 43 kinds, package-private | [Analysis: special forms to Expr objects](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/Compiler.java#L7333) |
| **ASM** | a name, not an acronym (after the asm keyword of C): the Java library for reading and writing class files, vendored inside Clojure as clojure.asm | [Emitting bytecode: one class per fn](https://github.com/clojure/clojure/blob/clojure-1.12.8/src/jvm/clojure/lang/Compiler.java#L4874) |
| **JVM** | Java Virtual Machine: the machine the class file is written for - here HotSpot, OpenJDK's, in C++ | [The JVM takes a class: load, verify, link](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/classfile) |
| **MDO** | MethodData object: one method's profile - counts per call, branch and loop, and the receiver classes seen at each call site | [Profiles](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/oops/methodData.hpp) |
| **JIT, C1, C2** | JIT: just-in-time compiler, compiling while the program runs; C1: HotSpot's client compiler, quick; C2: its server compiler, optimizing | [The JIT: compiled in tiers, while it runs](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/compiler) |
| **HIR, LIR** | C1's high-level IR (an SSA graph of basic blocks built from the bytecode) and low-level IR (close to machine instructions) | [C1: the quick compiler](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/c1) |
| **Sea of Nodes** | C2's IR: one graph where data and control are both edges and nodes float until scheduled - Click and Paleczny's design (1995) | [C2: the optimizing compiler](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/opto) |
| **nmethod** | native method: HotSpot's name for one compiled method in the code cache, with its relocations, oops and debug info | [The code cache](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/code/nmethod.cpp) |
| **JVMCI** | JVM Compiler Interface: the Java API through which a compiler written in Java read HotSpot's bytecode and profiles and installed machine code | [A JIT written in Java: JVMCI and Graal, until JDK 26](https://github.com/openjdk/jdk/commit/2acf0dc98a8caacbdae72e801d500def9efbeabc) |
| **GC** | garbage collector: the part of the runtime that finds the objects nothing reaches any more and frees their memory | [The runtime under every stage: heap and collector](https://github.com/openjdk/jdk/tree/jdk-27-ga/src/hotspot/share/gc) |
| **TLAB** | thread-local allocation buffer: a piece of the heap one thread allocates in alone, by bumping a pointer | [Allocation](https://github.com/openjdk/jdk/blob/jdk-27-ga/src/hotspot/share/gc/shared/threadLocalAllocBuffer.hpp) |

<details><summary>The 26 sources, each with what was taken and the day it was read</summary>

- [clj-kondo: a linter for Clojure code](https://github.com/clj-kondo/clj-kondo) - read 2026-12-09: a static analyzer and linter for Clojure that reads code without running it, built as a native binary with GraalVM native-image; it exports its analysis (definitions, usages) as data
- [Clojure reference: Macros](https://clojure.org/reference/macros) - read 2026-12-09: macros are functions the compiler calls with unevaluated forms; syntax-quote qualifies symbols, foo# makes fresh ones
- [Clojure: Rationale](https://clojure.org/about/rationale) - read 2026-12-09: 'VMs, not OSes, are the platforms of the future'; 'GC is platform, not language, facility'
- [Clojure reference: The Reader](https://clojure.org/reference/reader) - read 2026-12-09: the reader turns text into data structures; reader macros (dispatch on # and others) are fixed, reader conditionals and tagged literals extend it
- [clojure/clojure at clojure-1.12.8](https://github.com/clojure/clojure/tree/clojure-1.12.8) - read 2026-12-09, counted with tokei 15.0.0: Java 43,245 code lines (ASM 10,411, clojure.lang 32,775, of it the compiler and readers 10,531), Clojure 19,423; Compiler.java 9,681 lines, 43 Expr classes behind a package-private interface; 71 macros in core.clj; the probe's layers printed (research/clojure-lowering-chain/2026-12-09)
- [Clojure reference: special forms](https://clojure.org/reference/special_forms) - Read 2026-12-07: no tail-call optimization; recur is the only non-stack-consuming looping construct
- [Detaching GraalVM from the Java Ecosystem Train](https://inside.java/2025/09/17/detaching-graalvm-java-ecosystem/) - read 2026-12-09, from the teaser and search excerpts (the Oracle blog answered 403): GraalVM leaves the Java SE release train, its focus GraalPy and GraalJS; Oracle JDK 24 the last with the Graal JIT; users pointed to C2
- [HotSpot Glossary of Terms](https://openjdk.org/groups/hotspot/docs/HotSpotGlossary.html) - read 2026-12-09: HotSpot's words - nmethod, deoptimization, safepoint, uncommon trap, C1, C2, TLAB, klass
- [HotSpot Runtime Overview](https://openjdk.org/groups/hotspot/docs/RuntimeOverview.html) - read 2026-12-09: HotSpot's runtime - the interpreter, class loading, linking and verification, the object model, threads and safepoints - as its makers describe it
- [HotSpot Storage Management](https://openjdk.org/groups/hotspot/docs/StorageManagement.html) - read 2026-12-09: how HotSpot lays out the heap and collects it, objects found from roots
- [java.lang.instrument (Java SE 25)](https://docs.oracle.com/en/java/javase/25/docs/api/java.instrument/java/lang/instrument/package-summary.html) - read 2026-12-09: an agent (premain or agentmain) receives class bytes as they load and can re-transform loaded classes; stable API
- [JEP 243: Java-Level JVM Compiler Interface](https://openjdk.org/jeps/243) - read 2026-12-09: JVMCI, JDK 9: a compiler written in Java reads HotSpot's bytecode and profiles and installs machine code; experimental, enabled by flags; removed in JDK 27 (openjdk-jvmci-removed)
- [JEP 410: Remove the Experimental AOT and JIT Compiler](https://openjdk.org/jeps/410) - read 2026-12-09: JDK 17 removed the Java-based Graal AOT and JIT compiler from the JDK as they had 'seen little use', keeping JVMCI for compilers built outside
- [JEP 451: Prepare to Disallow the Dynamic Loading of Agents](https://openjdk.org/jeps/451) - read 2026-12-09: JDK 21 warns when an agent is loaded into a running JVM; agents given at startup are unaffected
- [JEP 484: Class-File API](https://openjdk.org/jeps/484) - read 2026-12-09: java.lang.classfile parses, generates and transforms class files; final in JDK 24; made so the JDK can drop its internal copy of ASM
- [JSR 292: Supporting Dynamically Typed Languages on the Java Platform](https://jcp.org/en/jsr/detail?id=292) - read 2026-12-09: invokedynamic and method handles, Java SE 7: a call site linked by the program's own bootstrap method at run time; stable
- [The Java Virtual Machine Specification, Java SE 25, chapter 1](https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-1.html) - read 2026-12-09: 'The Java Virtual Machine knows nothing of the Java programming language, only of a particular binary format, the class file format'
- [The Java Virtual Machine Specification, Java SE 25, chapter 4: The class File Format](https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-4.html) - read 2026-12-09: the class file's structure, its constant pool, and verification by type checking against StackMapTable frames (4.10)
- [The Java Virtual Machine Specification, Java SE 25, chapter 5: Loading, Linking, and Initializing](https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-5.html) - read 2026-12-09: a class is loaded by a class loader, linked (verified, prepared, its symbolic references resolved - lazily allowed) and initialised before first use; invokedynamic call sites linked by a bootstrap method
- [One VM to Rule Them All](https://doi.org/10.1145/2509578.2509581) - read 2026-12-09: a language is written as a self-specialising AST interpreter; partial evaluation of that interpreter (Futamura's first projection) gives compiled code; many languages share one VM and compiler
- [openjdk/jdk at jdk-27-ga](https://github.com/openjdk/jdk/tree/jdk-27-ga) - read 2026-12-09, counted with tokei 15.0.0: 9,621,253 code lines (Java 5,787,396, C++ 984,507 plus headers 318,053); src 4.36M in hotspot and 66 modules, test 3.85M, make 1.41M (1.35M of it data); HotSpot 966,963 (C2 127,363, GC 124,660, C1 29,486, interpreter 12,606); no JVMCI
- [8382582: Remove the experimental JVMCI feature](https://github.com/openjdk/jdk/commit/2acf0dc98a8caacbdae72e801d500def9efbeabc) - read 2026-12-09: committed 2026-05-26, 300 files, 82,292 lines deleted: JVMCI, the interface through which a JIT written in Java plugged into HotSpot, is gone from JDK 27
- [Project Galahad](https://openjdk.org/projects/galahad/) - read 2026-12-09: the project to bring Graal's JIT and native-image into OpenJDK 'was dissolved March 2026'
- [Project Leyden: JEP 483, 514, 515, 544](https://openjdk.org/jeps/483) - read 2026-12-09: a training run is recorded into an AOT cache later runs start from: loaded and linked classes (483, JDK 24), a simpler command line (514, JDK 25), method profiles (515, JDK 25), native code (544, completed for JDK 28)
- [tools.analyzer and tools.analyzer.jvm](https://github.com/clojure/tools.analyzer.jvm) - read 2026-12-09: a Clojure analyzer written in Clojure, its AST plain maps; tools.analyzer 1.2.3 and tools.analyzer.jvm 1.4.0-beta2 released 2026-12-07; core.async's go macro and the Eastwood linter depend on it
- [tools.emitter.jvm](https://github.com/clojure/tools.emitter.jvm) - read 2026-12-09: emits bytecode from tools.analyzer's AST; still 0.1.0-beta5; README: eval 'between 5x and 8x slower than clojure.core/eval'; last commit a dependency bump 2026-01-02

</details>

