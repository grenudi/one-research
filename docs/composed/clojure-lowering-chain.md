# Clojure and the JVM, seen through our lowering chain

**The question.** The author asks how Clojure and the JVM look beside what we found about Rust's lowering chain and its graphs: does Clojure write itself, what are its stages and the JVM's, can a program change them from inside, are different syntaxes only dialects there too, how big is OpenJDK, did Clojure's creator want it all in Clojure and who did it. Behind it, a pasted claim: Clojure with EDN and Datalog gives one language, one data format and one query model - at the cost of the JVM's garbage collector, the opposite of The ONE's zero-GC native stack.

**The answer.** Clojure writes its surface (macros, the library: 19,423 lines) and not its middle (reader, analyzer, emitter, runtime: 43,245 lines of Java). Its chain has five layers, the JVM's six; a Clojure program can write the top and the shared bytecode, can only peek at its own analyzer, and can only choose the JIT - whose one door, JVMCI, OpenJDK removed in 2026. Rich Hickey wanted the compiler in Clojure and left it to ClojureScript; the VM he never meant to own. Every Clojure-in-Clojure borrows its collector. The unity of code, data and query lives in one layer, the read forms - not in the JVM - so it carries over: queries as EDN data, answered by Rust over the graphs Rust holds, without a JVM.

**What comes next.** Choose the engine that answers an EDN query over a graph Rust holds - datafrog, ascent or tad's DuckDB - and make the failing test pass (backlog item edn-query-over-rust-graph), then ask the same of the uses graph rust-analyzer holds for one of our crates. It waits on the author's go, as all work does today.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q clojure-lowering-chain`, 2026-12-09) - 5 layers of Clojure's and 6 of the JVM's, printed for one function on the author's desktop; 8 findings; 40 sources, each read on the day it names. The chain stage by stage, beside Rust's, is on its own page: [How Clojure runs on the JVM](how-is/clojure-jvm-lowering-pipeline.md). It builds on [how Rust compiles](how-is/compilation-lowering-pipeline.md),[altering the lowering chain](altering-lowering-chain.md) (a Rust program alters its chain only at the ends), [graphs in the lowering chain](graph-in-lowering-chain.md) (the rhizome's graph held at rust-analyzer), [a program's composition](a-program-composition.md) (languages meet below their meaning) and [a Lisp for one](lisp.md) (not yet). The rows are `tad q layers --toolchain clojure` and `--toolchain hotspot`; the counts are in [counts.md](../../research/clojure-lowering-chain/2026-12-09/counts.md).*

## 1. Three chains, and where a program enters its own

Left, Rust's chain as rustc and LLVM have it; right, Clojure's own layers handing over to the JVM's at bytecode. Each layer is coloured by how a program of that chain reaches it from inside: green on stable (or a stable crate), yellow only through an internal class by reflection or an unstable API, orange on nightly, red not at all - at most chosen by a flag at launch.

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
    subgraph C["Clojure 1.12.8"]
        clj_source_text["Source text"]
        clj_read_forms["Read forms: the program as data"]
        clj_macroexpanded["Macroexpanded forms"]
        clj_analyzed_exprs["Analyzed Expr graph"]
        clj_bytecode["JVM bytecode: one class per fn"]
        clj_source_text --> clj_read_forms --> clj_macroexpanded --> clj_analyzed_exprs --> clj_bytecode
    end
    subgraph J["the JVM: HotSpot, OpenJDK 27"]
        jvm_loaded_classes["Loaded, verified, linked classes"]
        jvm_interpreted["Interpreted, with profiles"]
        jvm_c1_ir["C1: HIR and LIR, the quick JIT"]
        jvm_c2_sea_of_nodes["C2: the Sea of Nodes, the optimizing JIT"]
        jvm_machine_code["Machine code in the code cache, and deoptimization"]
        jvm_heap_gc["The heap and its collector"]
        jvm_loaded_classes --> jvm_interpreted --> jvm_c1_ir --> jvm_c2_sea_of_nodes --> jvm_machine_code --> jvm_heap_gc
    end
    clj_bytecode ==> jvm_loaded_classes
    others(["Java, Kotlin, Scala: their own front layers"]) ==> jvm_loaded_classes
    classDef open fill:#cdeccd,stroke:#2e7d32
    classDef peek fill:#fff1bf,stroke:#b58900
    classDef nightly fill:#ffd8b0,stroke:#e65100
    classDef closed fill:#f6d0d0,stroke:#b71c1c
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

*What to see: the colours are mirrored. Rust is open at the top, nightly through its own middle (expanded AST to MIR), open again at the shared LLVM IR and at the bottom (objects, the linker, the binary), closed only inside LLVM's instruction selection. Clojure and the JVM are open at the top and at the shared middle - bytecode and class loading, which anyone may write - and closed at the whole bottom: the interpreter, the JIT, the code cache and the collector, made anew in every run and only chosen by flags. Clojure's own analyzer is yellow: Java behind a package-private interface.*

## 2. Clojure's layers and the JVM's, one function through them

The function: `(defn sum-sq [xs] (let [sq (fn [x] (* x x))] (reduce + (map sq xs))))`, printed at each layer by [run.sh](../../research/clojure-lowering-chain/2026-12-09/layers/run.sh) into [layers.txt](../../research/clojure-lowering-chain/2026-12-09/layers/layers.txt). Back: whether the layer above can be had back from it. Reached: how a Clojure program reaches the layer from inside, and with what.

| Layer | What it is | Seen as | Defined in | Back | Reached from inside | With | Who does it |
|---|---|---|---|:-:|---|---|---|
| Clojure 0. **Source text** | The program as the author wrote it: characters in a .clj file, with layout and comments. | `(defn sum-sq [xs] (let [sq (fn [x] (* x x))] (reduce + (map sq xs))))` | the .clj file, found on the classpath by RT.load | yes | stable: reads and writes its own files; load-string and load-file compile text at run time | slurp, spit, load-string, load-file | every REPL, nREPL, editors |
| Clojure 1. **Read forms: the program as data** | The reader turns text into Clojure's own data - lists, vectors, maps, symbols, keywords - the same values any program holds, EDN's literals among them. Code is data from here on. | `a PersistentList of Symbol, Symbol, String, PersistentVector, PersistentList, with {:line 4 :column 1} as metadata` | src/jvm/clojure/lang/LispReader.java (1,702 lines, Java); EdnReader.java reads EDN alone | partly | stable: reads any text into data and back; a reader conditional or a tagged literal (#inst, data readers) extends the reader; the reader itself is Java and closed to a new syntax (no reader macros) | read, read-string, clojure.edn/read, *data-readers*, tools.reader (the reader in Clojure) | every Clojure program reading EDN; tools.reader in ClojureScript |
| Clojure 2. **Macroexpanded forms** | Macros - ordinary Clojure functions run at compile time on the data - rewrite each form until only the 24 special forms the compiler knows are left. | `(def sum-sq (fn* ([xs] (let* [sq (fn* ([x] (* x x)))] (reduce + (map sq xs))))))` | src/clj/clojure/core.clj (71 macros: let, fn, loop, defn ... over let*, fn*, loop*); Compiler.macroexpand1 (Java) calls them | partly | stable: writes this layer: a macro is a Clojure function from forms to forms, run by the compiler; any program can expand forms and walk them | defmacro, macroexpand, clojure.walk, &form and &env | all of clojure.core (71 macros), core.async's go, every DSL |
| Clojure 3. **Analyzed Expr graph** | Compiler.analyze turns each special form into a Java object - FnExpr, LetExpr, InvokeExpr, StaticMethodExpr - with names resolved to vars and locals, Java methods found by reflection, (* x x) inlined to a static call. A graph, not a tree: methods point back to their fn and parent, every use of a local to its one LocalBinding. | `FnExpr -> FnMethod -> BodyExpr -> LetExpr [BindingInit sq = FnExpr ...] -> InvokeExpr reduce (VarExpr +, InvokeExpr map ...)` | src/jvm/clojure/lang/Compiler.java (9,681 lines; 43 Expr classes behind the package-private interface Expr, line 354; analyze at line 7333) | partly | by reflection only: the compiler's own graph is Java behind a package-private interface: readable only by reflection, changeable by nobody; the Clojure-written analyzer gives the same layer as plain maps instead | reflection on clojure.lang.Compiler; tools.analyzer.jvm's analyze (an AST of maps, in Clojure) | core.async's go (rewrites the analyzer's AST into a state machine), Eastwood |
| Clojure 4. **JVM bytecode: one class per fn** | Each Expr emits itself through ASM into a class file: every fn a class extending AFunction, with invoke and invokeStatic methods; vars reached by getRawRoot; a namespace's __init class. The JVM's one shared format - Java, Kotlin, Scala and Clojure meet here. | `probe.sumsq$sum_sq.invokeStatic: new sq; getstatic const__0 (#'reduce); Var.getRawRoot; ... invokeinterface IFn.invoke` | Compiler.java's emit methods; src/jvm/clojure/asm (ASM, vendored, 10,411 lines); written to disk by clojure.lang.Compile (compile) | partly | stable: writes it: eval defines new classes at run time; a program can emit its own bytes with ASM or the ClassFile API and define them through a class loader; invokedynamic lets its own code link a call site | eval, gen-class, deftype, DynamicClassLoader, java.lang.classfile (JEP 484), tools.emitter.jvm, MethodHandles and invokedynamic | every Clojure REPL (each eval is a class); tools.emitter.jvm (beta) |
| JVM 0. **Loaded, verified, linked classes** | A class loader hands the bytes to the VM, which parses them into its own metadata (Klass, Method, constant pool), verifies the bytecode is type-safe, and links it. Clojure defines most of its classes in memory through its own DynamicClassLoader. | `[class,load] probe.sumsq$sum_sq source: __JVM_DefineClass__ (from source) or a file (ahead of time)` | src/hotspot/share/classfile (35,121 lines: classFileParser.cpp, verifier.cpp); src/hotspot/share/oops (the object model) | yes | stable: a Java agent sees every class's bytes as it loads and can transform or re-transform them, at start or attached later (warned since JDK 21); a class loader decides where bytes come from | java.lang.instrument (premain, agentmain, ClassFileTransformer), ClassLoader, JVMTI from native code | profilers, tracers (OpenTelemetry's agent), coverage tools, hot reloaders |
| JVM 1. **Interpreted, with profiles** | The template interpreter runs each method's bytecode at once, through machine-code templates made at VM start, and counts calls, branches and receiver types into a MethodData profile for the compilers. | `a method's bytecode run instruction by instruction; its MethodData: invocation counts, branch taken/not, types seen` | src/hotspot/share/interpreter (12,606 lines; templateInterpreter.cpp); cpu/x86/templateInterpreterGenerator_x86.cpp; oops/methodData.hpp | yes | no: not reached from inside; chosen at launch: flags keep a method in the interpreter or exclude it from compiling; the profile is the VM's own | -Xint, -XX:CompileCommand=exclude | debugging, benchmarks |
| JVM 2. **C1: HIR and LIR, the quick JIT** | A hot method (tiers 2 and 3) is compiled quickly: bytecode to C1's high-level SSA graph (HIR), then a low-level IR (LIR) and machine code that keeps counting for the next tier. | `1732 3809 3 probe.sumsq$sum_sq::invoke (7 bytes) - compiled at tier 3, later 'made not entrant'` | src/hotspot/share/c1 (29,486 lines; c1_IR.hpp, c1_LIR.hpp) | no | no: not reached from inside; chosen at launch: tiers and thresholds by flags; no program reads or writes C1's IR | -XX:TieredStopAtLevel, -XX:CompileCommand | - |
| JVM 3. **C2: the Sea of Nodes, the optimizing JIT** | The hottest methods (tier 4) become one graph of data and control nodes, optimised on the run's own profile - inlining across Clojure's IFn.invoke, speculating on types seen - then scheduled and given registers by rules from the .ad architecture files. | `1871 3836 4 probe.sumsq$sum_sq::invoke (7 bytes)` | src/hotspot/share/opto (127,363 lines; node.hpp, compile.cpp); cpu/x86/x86.ad; adlc (17,858 lines) turns .ad files into C++ | no | no: not reached from inside in OpenJDK 27; chosen at launch: inlining and compile commands by flags. Until JDK 26 JVMCI let a JIT written in Java replace C2 (Graal), and Truffle's partial evaluator drove it; JVMCI was removed on 2026-05-26; whether GraalVM's own JDK builds keep it is not known yet | -XX:CompileCommand=inline/dontinline; until JDK 26, -XX:+EnableJVMCI with Graal; Truffle | GraalVM users (Truffle languages, native-image) |
| JVM 4. **Machine code in the code cache, and deoptimization** | Compiled methods live as nmethods in the code cache. When a speculation fails or a class is redefined, the code is made not entrant and the frame goes back to the interpreter (deoptimization) - so the bottom layer can be thrown away and remade while the program runs. | `x86-64 bytes of an nmethod; 'made not entrant: not used' when a higher tier replaces it` | src/hotspot/share/code (18,903 lines; nmethod.cpp); runtime/deoptimization.cpp | no | no: not reached from inside; chosen at launch: Leyden's AOT cache keeps classes, profiles and (JDK 28) code from a training run; deoptimization is the VM's own | -XX:AOTCache (JEP 483, 514, 515, 544) | faster start of services; Clojure's own use not known yet |
| JVM 5. **The heap and its collector** | Every Clojure value - each persistent vector node, each closure - is an object on the managed heap; a garbage collector (G1 by default; ZGC, Shenandoah, Parallel, Serial, Epsilon) finds the unreachable and frees it. The runtime under every layer, which no lowering removes. | `objects with headers and Klass pointers; regions, barriers, safepoints` | src/hotspot/share/gc (124,660 lines: g1 33,455, shenandoah 32,571, z 26,645, shared 19,964, parallel 7,972, serial 3,342, epsilon 711) | no | no: not reached from inside; chosen at launch among six collectors; tuned, never removed: every Clojure value is a heap object | -XX:+UseZGC and the others; java.lang.ref; System.gc as a hint | every JVM service |

*Observed on:* Clojure 1.12.8 built from source with javac, OpenJDK 27.0.1.1 (HotSpot, G1), x86_64 CachyOS, 2026-12-09; OpenJDK 27.0.1.1, HotSpot server VM, G1, x86_64 CachyOS, 2026-12-09.

## 3. What was found

1. **Clojure writes its surface, not its middle: 19,423 lines of Clojure (71 macros, the library) over 43,245 of Java - the reader, analyzer, emitter, runtime and data structures**
2. **One fn printed through 11 layers, 5 Clojure's and 6 the JVM's; a Clojure program writes the top and the shared bytecode, reads its analyzer only by reflection, only chooses the JIT**
3. **The JVM is open to writing at bytecode and class loading (eval, agents, ClassFile API, invokedynamic) and closed at the JIT: JVMCI, its one door, was removed for JDK 27**
4. **The JVM mirrors Rust's chain: its shared layer is published and open, its bottom made per run and undone by deoptimization, its GC never lowered away; the uses graph lives in the running program**
5. **The JVM world shows our finding from both sides: languages meet below meaning at bytecode; Clojure is one meaning over six chains, shared at its read forms; only Truffle and MLIR share above**
6. **OpenJDK 27 is 9.6M code lines: 4.4M in src (HotSpot 0.97M of C++, 66 Java modules), 3.8M of tests, 1.4M build; one folder per module and per VM subsystem**
7. **Hickey wanted the compiler in Clojure and deferred it to ClojureScript; the VM beneath he never meant to own. CinC, ClojureScript, ClojureDart and SCI did it; all borrow their GC**
8. **Clojure's unity of code, data and query lives in one layer, the read forms, not the JVM: EDN, Datalog-as-data and datoms carry to Rust; one language over all three does not**

<details><summary>Clojure writes its surface, not its middle: 19,423 lines of Clojure (71 macros, the library) over 43,245 of Java - the reader, analyzer, emitter, runtime and data structures</summary>

*Asked:* Does Clojure write itself - how much of the compiler is Clojure and how much Java, at a named tag?

Counted at clojure-1.12.8 (commit 252cd3d4, 2026-12-02) with tokei 15.0.0 (research/clojure-lowering-chain/2026-12-09/counts.md): 62,668 code lines, Java 43,245 and Clojure 19,423. The Java is the vendored ASM bytecode library (10,411) and clojure.lang (32,775): the compiler and readers (10,531 - Compiler.java alone is 9,681 lines), the persistent data structures (5,035), the runtime (RT, Var, Namespace, the seq and fn classes). The Clojure is the library: core.clj's 71 macros and 525 functions, and the namespaces beside it.

So Clojure writes its surface and not its middle. Every macro - let, fn, loop, defn, destructuring - is Clojure, built in core.clj's first lines over the Java special forms let*, fn*, loop* (lines 29-40); the reader (LispReader), the analyzer (Compiler.analyze, 43 Expr classes behind a package-private interface), the emitter (each Expr's emit, through ASM), the runtime and the data structures are Java. Of the code that turns text into bytecode, only the macros are Clojure.

It bootstraps from Java, not from itself: javac compiles src/jvm, then the Java compiler loads core.clj. Our probe built it so - javac over the 173 Java files, then clojure.main loading core.clj from source in about 1.6 s.

*Material:* [research/clojure-lowering-chain/2026-12-09/](../../research/clojure-lowering-chain/2026-12-09/)

Ask: `tad q row --id clojure-writes-itself`

</details>

<details><summary>One fn printed through 11 layers, 5 Clojure's and 6 the JVM's; a Clojure program writes the top and the shared bytecode, reads its analyzer only by reflection, only chooses the JIT</summary>

*Asked:* Clojure's lowering chain and the JVM's, stage by stage: what graph or tree each holds, and can a Clojure program see or change it from inside?

One function, sum-sq (a local fn squaring, reduce + over map), printed at every layer (research/clojure-lowering-chain/2026-12-09/layers: run.sh, layers.txt), on Clojure 1.12.8 built here and OpenJDK 27.0.1.1. Eleven layers in two toolchains (tad q layers --toolchain clojure, --toolchain hotspot):

Clojure's own: text; read forms (LispReader: a PersistentList of Symbol, Symbol, String, PersistentVector, PersistentList, line and column kept as metadata); macroexpanded forms (defn -> def + fn -> fn*, let -> let*; 24 special forms left); the analyzed Expr graph (FnExpr -> FnMethod -> BodyExpr -> LetExpr -> InvokeExpr; (* x x) already a StaticMethodExpr); bytecode (one class per fn: probe.sumsq$sum_sq extends AFunction, invokeStatic of 49 bytes, the vars it uses - reduce, +, map - held as static Var constants).

The JVM's: loaded classes (from source each class is defined in memory, source __JVM_DefineClass__; ahead of time the same classes come from the files compile wrote); interpreted with profiles; C1 (sum-sq's invoke at tier 3 after about 1.7 s); C2 (tier 4 at 1.87 s, the tier-3 code then 'made not entrant'); machine code in the code cache (PrintAssembly needs hsdis, absent here: raw hex only); the heap and its collector.

Graphs held: the read forms are a tree of data any program holds; the analyzer's result is a graph (a method points back to its fn and parent, every use of a local to its one LocalBinding) that the probe could reach only by reflection - instance? on Compiler$Expr is refused from outside clojure.lang (IllegalAccessError), the interface being package-private; C1 holds an SSA graph, C2 the Sea of Nodes.

Reached from inside a Clojure program (tad q row --id per layer in layer_reach): written on stable - text (load-string), read forms (data readers, tagged literals; no reader macros), macroexpansion (defmacro), bytecode (eval, deftype, the ClassFile API, invokedynamic), loaded classes (a java.lang.instrument agent); read by reflection only - the analyzer's graph, with a twin in Clojure (tools.analyzer.jvm) that core.async's go uses; chosen by flags only - the interpreter, C1, C2, machine code (an AOT cache), the collector. The open band is the top and the shared bytecode; the closed one is the bottom, the JIT.

*Material:* [research/clojure-lowering-chain/2026-12-09/](../../research/clojure-lowering-chain/2026-12-09/)

Ask: `tad q row --id clojure-chain-printed`

</details>

<details><summary>The JVM is open to writing at bytecode and class loading (eval, agents, ClassFile API, invokedynamic) and closed at the JIT: JVMCI, its one door, was removed for JDK 27</summary>

*Asked:* How can a program affect the JVM's layers from inside: macros, eval and class loaders, agents, invokedynamic, JVMCI, Graal and Truffle, Espresso?

Ways a program on the JVM alters layers below it, each read 2026-12-09:

- Macros (forms to forms, in Clojure) and eval (each eval defines a class in memory through Clojure's DynamicClassLoader): stable, the everyday way.

- java.lang.instrument: an agent given at start (premain) or attached later (agentmain) sees every class's bytes as they load and can re-transform loaded classes; stable; attaching to a running JVM warns since JDK 21 (JEP 451), on the way to being off by default.

- The ClassFile API (JEP 484, final in JDK 24): parse, generate and transform class files in the JDK itself, made so the JDK can drop its internal ASM. Clojure still vendors ASM (10,411 lines).

- invokedynamic and method handles (JSR 292, Java SE 7): the program's own bootstrap method links a call site at run time; stable.

- JVMCI (JEP 243, JDK 9): a JIT written in Java read HotSpot's bytecode and profiles and installed machine code - the one door into the JIT layer. Always experimental; JDK 17 removed Graal from the JDK (JEP 410) and kept JVMCI; in 2025 Oracle detached GraalVM from the Java SE train; Project Galahad was dissolved in March 2026; on 2026-05-26 commit 2acf0dc98a (JDK-8382582) removed JVMCI itself, 82,292 lines in 300 files. At jdk-27-ga no file under src/hotspot or make/ names it.

- Graal and Truffle: a language written as a self-specialising AST interpreter, compiled by partial evaluation of that interpreter (Futamura's first projection; Würthinger et al. 2013, PLDI 2017); Espresso is a full JVM written in Java on Truffle. They now live in GraalVM, outside OpenJDK.

- Project Leyden (JEP 483, 514, 515; 544 for JDK 28): a training run's loaded classes, profiles and code cached for later runs - choosing, not writing, the bottom layers.

So the JVM is open to writing at bytecode and class loading - its shared middle - and, in OpenJDK 27, closed at the JIT, which flags only choose among. Rust is the mirror: open at its ends, closed in its middle (decision 2026-12-08-rust-alters-the-chain-at-its-ends).

*Material:* [research/clojure-lowering-chain/2026-12-09/](../../research/clojure-lowering-chain/2026-12-09/)

Ask: `tad q row --id jvm-layers-from-inside`

</details>

<details><summary>The JVM mirrors Rust's chain: its shared layer is published and open, its bottom made per run and undone by deoptimization, its GC never lowered away; the uses graph lives in the running program</summary>

*Asked:* What is the JVM beside our lowering chain - bytecode against MIR and LLVM IR, the JIT as a late lowering, the GC as a runtime the chain cannot remove?

The JVM laid against Rust's lowering chain (docs/composed/how-is/compilation-lowering-pipeline.md, tad q layers):

The same idea: a chain of forms from text to machine code, each lower one losing something; a shared layer where languages meet (bytecode as LLVM IR is for Rust, C, Swift); a graph at each optimising stage (C1's SSA, C2's Sea of Nodes, as MIR's control-flow graph and LLVM's SSA).

What differs, five ways. (1) Where the shared layer is published: bytecode has a specification (JVMS, 'knows nothing of the Java programming language, only of ... the class file format') and is stable; MIR is rustc's private, unstable layer, and LLVM IR changes per release. So bytecode is less like MIR than like a stable LLVM IR. (2) When the bottom is made: the JIT lowers bytecode to machine code at run time, per run, on that run's own profile, in tiers (observed: tier 3 then tier 4, the earlier code made not entrant); rustc lowers once per build, PGO being the nearest it comes to a profile. (3) The bottom can be undone: deoptimization throws machine code away and returns a frame to the interpreter when a guess fails or a class is redefined; a Rust binary has no layer above it at run time. (4) The runtime stays: every Clojure value is a heap object under a collector (G1 by default, six to choose); no lowering removes it - Hickey took the GC as the host's on purpose ('GC is platform, not language, facility'); Rust removes the need at MIR, where ownership is checked. (5) The definitions graph lives in the running program: a Clojure namespace is a live object (ns-publics, a var's metadata), and the uses are in the bytecode (sum-sq's class holds reduce, + and map as Var constants) - where Rust holds that graph beside the compiler, in rust-analyzer (decision 2026-12-08-the-rhizome-graph-is-held-at-rust-analyzer).

Open and closed are mirrored: a Rust program alters its chain at the ends (tokens, the tree, LLVM IR outside rustc, machine code, the linker); a Clojure program at its top (forms, macros) and at the shared middle (bytecode, class loading), not at the JIT.

*Material:* [research/clojure-lowering-chain/2026-12-09/](../../research/clojure-lowering-chain/2026-12-09/)

Ask: `tad q row --id jvm-beside-rust-chain`

</details>

<details><summary>The JVM world shows our finding from both sides: languages meet below meaning at bytecode; Clojure is one meaning over six chains, shared at its read forms; only Truffle and MLIR share above</summary>

*Asked:* Are syntaxes dialects of one thing in the Clojure and JVM world, as found for Rust's chain - Kotlin, Scala, Java and Clojure on bytecode, Truffle's languages, Clojure on other chains, against Racket's #lang and MLIR?

One-research found that a language is a front end over shared structures only below its meaning, and a dialect over Rust enters at the lossless tree or tokens, never HIR or MIR (the-front-end-thesis-tested, dialects-over-rust-2026-12-07, decision 2026-12-07-a-dialect-is-a-notation-over-rusts-meaning). The JVM world shows the same shape from both sides.

Many languages, one lower layer: Java, Kotlin, Scala and Clojure each keep their own front layers and meet at bytecode, which 'knows nothing of the Java programming language' (JVMS 25, chapter 1). They meet below their meaning: Clojure's persistent collections, Kotlin's nullability and Scala's implicits reach bytecode only as library calls, annotations or metadata - as Rust's ownership reaches LLVM only as noalias. The JVM Language Summit is where those front ends meet the VM's makers.

One language, many lower layers: Clojure itself is one meaning over many chains - the JVM (Java compiler), JavaScript (ClojureScript, a compiler written in Clojure, self-hosted since 2015), .NET (ClojureCLR in C#, a rewrite in F# under way), Dart (ClojureDart, its compiler in Clojure), LLVM (jank, C++, alpha), and an interpreter (SCI, in Clojure, inside babashka). They share the read forms and the macros: .cljc files with reader conditionals are read by each. So Clojure's dialect point is the read forms - data - exactly where our decision puts a dialect over Rust: at the top, above meaning.

In between, a shared layer above bytecode: Truffle (GraalJS, TruffleRuby, GraalPy) shares one partial evaluator - a language is an AST interpreter and its compiler is derived - the nearest the JVM came to MLIR's many dialects in one module, or to Racket's #lang choosing reader and expander per module (Racket CS keeps that front and swapped the bottom for Chez Scheme). It lives now in GraalVM, outside OpenJDK, and its door into HotSpot, JVMCI, is gone at JDK 27.

So: shared above meaning at the forms (Clojure's hosts, Racket's #lang, our notation over Rust's tree), shared below meaning at bytecode (as at LLVM IR); a shared layer that keeps meaning across languages exists only where a framework owns the interpreter (Truffle) or the IR family (MLIR).

*Material:* [research/clojure-lowering-chain/2026-12-09/](../../research/clojure-lowering-chain/2026-12-09/)

Ask: `tad q row --id dialects-on-the-jvm`

</details>

<details><summary>OpenJDK 27 is 9.6M code lines: 4.4M in src (HotSpot 0.97M of C++, 66 Java modules), 3.8M of tests, 1.4M build; one folder per module and per VM subsystem</summary>

*Asked:* How big is OpenJDK's source and how is it organised - HotSpot, the class library, the build - at a named tag?

Counted at jdk-27-ga (commit 815ff4dc, 2026-08-19) with tokei 15.0.0 (research/clojure-lowering-chain/2026-12-09/counts.md): 9,621,253 code lines (15,384,255 with blanks and comments) - Java 5,787,396, XML 1,401,711, C++ 984,507 plus 318,053 in headers, C 405,678, assembly 405,015. By folder: src 4,360,490, test 3,846,531 (hotspot 1.21M, jdk 2.06M, langtools 0.34M), make 1,407,200 of which 1,352,195 are make/data (the inputs generated sources are made from) and 54,964 the build itself.

Organised by module: src/ holds hotspot and 66 Java modules, each a folder with a module-info.java and per-OS subfolders (share, unix, linux, windows, macosx) - java.base (634,761: java.lang, util, io, nio, invoke, classfile), java.desktop (1,089,951 with its bundled C libraries), java.xml, jdk.compiler (javac, 106,129 code lines and 40,176 of comments), jdk.hotspot.agent, and the rest; one module per concern, the module graph declared in Java.

HotSpot is 966,963 lines of C++ in src/hotspot: share/ by subsystem - opto (C2) 127,363, gc 124,660 (G1 33,455, Shenandoah 32,571, ZGC 26,645, shared 19,964, Parallel, Serial, Epsilon), runtime 56,227, prims (JNI, JVMTI, method handles) 56,159, jfr 36,692, classfile 35,121, oops 30,798, c1 29,486, cds 21,334, code 18,903, adlc 17,858, ci 14,517, interpreter 12,606 - then cpu/ per processor (x86 81,857, aarch64 51,262, riscv 37,636, ppc, s390, arm, zero), os/ and os_cpu/; the .ad architecture descriptions C2 reads are 113,413 lines more. Readability: each folder is one subsystem with a plain name, so where a stage lives is found by its name (the interpreter in interpreter/, C2 in opto/); against that, a stage is big - C2 alone is larger than all of Clojure twice over - and the C++ is spread over share and cpu by design.

Against Clojure: Clojure's whole source (62,668) is 0.65% of OpenJDK's code and 1.4% of its src/; its compiler (10,531 lines) is a twelfth of C2. The JVMCI removal took 82,292 lines out in 2026.

*Material:* [research/clojure-lowering-chain/2026-12-09/](../../research/clojure-lowering-chain/2026-12-09/)

Ask: `tad q row --id openjdk-counted`

</details>

<details><summary>Hickey wanted the compiler in Clojure and deferred it to ClojureScript; the VM beneath he never meant to own. CinC, ClojureScript, ClojureDart and SCI did it; all borrow their GC</summary>

*Asked:* Did Rich Hickey consider Clojure in Clojure, the compiler and the layer beneath, and why was it not done; who did it anyway, and which Lisps own their layers?

Rich Hickey wanted it and put it off. In 2011 (Code Quarterly, Michael Fogus) he named the compiler the first thing to move, being 'a lot of Java, and no fun to maintain', then interfaces as protocols; a full bootstrap would make ports easier and prove the language can write its own data structures. In A History of Clojure (HOPL IV, 2020) he gives the order of reasons: Clojure 1.0 'lacked a sufficient polymorphic dispatch system' to define Clojure in Clojure (3.6); after protocols (1.2) the rewrite 'would still wait, until ClojureScript' (4.3), which 'was to be Clojure-in-Clojure' (4.4). Why the JVM compiler then stayed Java he does not say in any source read: not known yet (the old dev.clojure.org design page was not reachable).

The layer beneath he rejected on purpose, from the start: Clojure is hosted, 'tissue rather than parasite' (3.5); a host must give GC and fast polymorphic dispatch (3.5.1); the JVM spared him 'machine code, portability, garbage collection, optimization', HotSpot inlining so his compiler need not (3.5.10); 'VMs, not OSes, are the platforms of the future', 'GC is platform, not language, facility' (Rationale). So: the compiler in Clojure - wanted, deferred; the VM in Clojure - never meant.

Who did it: Nicola Mometto ported the compiler to Clojure (CinC, GSoC 2013), sponsored then by Cognitect as tools.analyzer.jvm (maintained, released 2026-12-07, used by core.async's go and Eastwood) and tools.emitter.jvm (still 0.1.0-beta5, eval 5-8x slower than clojure.core/eval, idle). ClojureScript compiles itself since 2015 (cljs.js), within about 2x of the JVM compiler, its FAQ saying removing the JVM is not the goal. ClojureDart's compiler is Clojure; SCI is an interpreter in Clojure, made native by GraalVM in babashka; jank is C++ on LLVM with the Boehm GC, alpha. Every one of them takes its GC from a host (JVM, JS, Dart, CLR) or from Boehm; none owns one.

The nearest Lisps that own their layers: SBCL - its native compiler and VOPs in Lisp, built from any ANSI Common Lisp (Rhodes 2008), its collectors still C; Racket CS - its C core replaced by Chez Scheme, 'as long as we're allowed a few patches'. A JVM written in a Lisp exists: OpenLDK (Anthony Green, Common Lisp on SBCL, targets JDK 25, active), after CLOAK (2003-2007, unfinished); the other way, ABCL is Common Lisp on the JVM.

*Material:* [research/clojure-lowering-chain/2026-12-09/](../../research/clojure-lowering-chain/2026-12-09/)

Ask: `tad q row --id clojure-in-clojure`

</details>

<details><summary>Clojure's unity of code, data and query lives in one layer, the read forms, not the JVM: EDN, Datalog-as-data and datoms carry to Rust; one language over all three does not</summary>

*Asked:* What of Clojure/EDN/Datalog's unity carries over to The ONE - zero GC, native Rust plus perhaps a Lisp - without a JVM, and what is lost?

The pasted claim (the author's turn): Clojure, EDN and Datalog give one language, one data format and one query model with zero translation, at the cost of the JVM's GC and runtime. Read against the chain: that unity lives in one layer, the read forms (clj-read-forms) - code, data and queries are the same persistent lists, vectors and maps, made by one reader and changed by the same functions and macros. Nothing of it is in the JVM's layers; the JVM is where Clojure runs, not where the unity is.

Carries over without a JVM: EDN, a notation with readers in many languages - in Rust edn-rs is now deprecated for clojure-reader (0.7.2, 2026-11-17), and nini already keeps its vocabulary as nini.edn (decision 2026-12-08-nini-vocabulary-is-nini-edn), where the crates were found the weakest (nini-vocabulary-format); Datalog as data - a query {:find [...] :where [[?e :attr ?v]]} is a value, answerable by a Rust engine (datafrog, embedded in rustc's Polonius; ascent; crepe; differential-dataflow - candidate rust-datalog-macros, adopt); DataScript's model - datoms (entity, attribute, value, transaction) with EAVT, AEVT, AVET indexes - which tad's rows on DuckDB and the rhizome's graph already are in shape (decision 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges).

Lost: one language over code, data and queries. In Rust a query can be data, but code is not: a macro works on tokens or ra_ap_syntax's tree, not on the values a program holds; there is no eval of a new form at run time; no REPL over live values (the one opening the Lisp decision kept for crius' shell, Steel first). Also lost, on purpose: a runtime that recompiles itself per run (the JIT) and a heap under a collector.

Tried before: Mozilla Mentat, a DataScript-like store rewritten from ClojureScript into Rust for smaller output, speed and type safety, abandoned in 2018 - the model carried over, the project did not live.

*Material:* [research/clojure-lowering-chain/2026-12-09/](../../research/clojure-lowering-chain/2026-12-09/)

Ask: `tad q row --id clojure-unity-for-one`

</details>

## 4. The decision

**Clojure's unity is taken at its read forms, not its runtime: queries as EDN data answered by Rust over the graphs Rust holds, datoms as DataScript keeps them; no JVM, no hosted Lisp** (`2026-12-09-clojures-unity-taken-at-the-read-forms`, 2026-12-09)

Clojure's unity of code, data and query is taken where it lives - at its read forms - and not with its runtime. For The ONE: (1) a query is EDN data, {:find [...] :where [[e a v] ...]}, read in Rust by clojure-reader and answered by a Rust engine over the graphs Rust already holds - the rhizome's uses graph at rust-analyzer, tad's rows - each fact a datom (entity, attribute, value) as DataScript keeps it; (2) EDN stays the notation where a person reads and writes data (nini.edn already); (3) no JVM, no hosted Clojure, no second runtime, and the Lisp decision stands as it is (not yet; Steel first inside crius' shell). (4) A Lisp of ours, if one comes, would follow the path Clojure's own history points to - its reader and analyzer in itself, its backend borrowed from Rust's chain, entering at the tree as a notation - and never own a JIT or a collector. The engine that answers (datafrog, ascent, or DuckDB under tad) is chosen by the backlog item edn-query-over-rust-graph against its failing test.

*Why.* Counted and read 2026-12-09: the unity the author's paste names is made by one reader - code, data and queries are the same read forms (clojure-chain-printed, clojure-unity-for-one); nothing of it is in the JVM, which is where Clojure runs. The JVM brings what The ONE refuses: a heap under a collector no lowering removes, a JIT made per run (jvm-beside-rust-chain), and in OpenJDK 27 no door into the JIT at all (JVMCI removed, jvm-layers-from-inside). Clojure itself does not write its middle - 43,245 lines of Java under 19,423 of Clojure (clojure-writes-itself) - and Hickey chose the host's GC and JIT on purpose (clojure-in-clojure): borrowing the bottom is Clojure's own design, which is what we do with Rust's chain. Every Clojure-in-Clojure that exists borrowed its GC; the notation and the model carried to six chains (dialects-on-the-jvm). In Rust the pieces exist: clojure-reader (0.7.2, 2026-11), datafrog in rustc's Polonius, ascent and crepe (candidate rust-datalog-macros, adopt).

<details><summary>What was weighed and not chosen</summary>

Clojure on the JVM with DataScript or XTDB, as the paste proposes: the unity at the price of a GC, a JIT and a 9.6-million-line runtime whose bottom is now closed to us; against zero GC and native code.

Babashka or SCI made native by GraalVM: a Clojure interpreter in one binary, but GraalVM's native image carries its own collector, and GraalVM has left the Java SE train (2025), its future outside OpenJDK not known yet.

jank: Clojure on LLVM, the nearest to our chain, but alpha, its compiler C++ and its collector Boehm's.

ClojureScript or ClojureDart: Clojure in Clojure, onto JavaScript's or Dart's runtime and GC.

Writing Clojure in Rust ourselves (a reader, an analyzer, persistent structures, an emitter): Mozilla Mentat carried DataScript's model to Rust and was abandoned in 2018; the decision not-yet on Lisps stands until crius asks for a REPL.

The Truffle way - a language as an interpreter, its compiler derived by partial evaluation: none is known in Rust (not known yet whether one exists), and Truffle's own door into HotSpot is gone.

Owning every layer as SBCL does: its compiler is Lisp, but even SBCL keeps its collector in C; a team-sized runtime for one person.

</details>

*Binds:* one-research's design of The ONE; the Lisp decision 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius left as it stands; nini's EDN vocabulary.

## 5. Next, and what proves it done

| Step | Status | Waits on | Proof |
|---|---|---|---|
| An EDN Datalog query answered by Rust over a graph Rust holds: choose the engine (datafrog, ascent, or tad's DuckDB), then answer over the rhizome's uses graph at rust-analyzer | open | the author's go: all other work is on hold at his word (2026-12-09); one-research holds no code, so the engine lands in the tool that owns the graph | research/clojure-lowering-chain/2026-12-09/edn-query: cargo test - the_query_answers_over_the_uses_graph passes; then the same query over the uses graph rust-analyzer holds for one of our crates |

The failing test is [edn-query](../../research/clojure-lowering-chain/2026-12-09/edn-query/): `cargo test` passes `the_query_is_data` and fails `the_query_answers_over_the_uses_graph`. Ask: `tad q next --about clojure-lowering-chain`

## 6. Where it came from

*The author, 2026-12-09T19:06:00+01:00:* "archive all agents we dont use, beside one-research direction. including schedules. Lets do a composed research in this direction in one-research [pasted] If you want one cohesive ecosystem, one Lisp family, and one data/query model—with zero translation between your language, your data format, and your queries—the closest real-world match to "Datalog/EDN databases keeping queries and data in Lisp data structures directly" is the Clojure / EDN / Datalog ecosystem (specifically DataScript or XTDB). However, there is a fundamental trade-off here against your earlier goals for The ONE: Clojure runs on the JVM (or JS via ClojureScript), which brings a garbage collector and VM runtime—the exact opposite of a zero-GC, native Rust + Lisp/Scheme stack. 1. The Best "Single Lisp Family + Data/Query" Stack: Clojure + EDN + Datalog If you prioritize one unified language, data format, and query model above everything else: * Language & Data Format: Clojure (and ClojureScript) + EDN (Extensible Data Notation). Data literals ({...}, [...], #{...}, :keywords), code forms, and database queries are all native data structures—no string parsing into SQL or ORM mapping. * Database / Query Engine:    * DataScript: An in-memory immutable EAV/Datalog database that runs in Clojure and ClojureScript with a single query model across backend and UI/client.    * XTDB: A bitemporal / document-graph database supporting EDN Datalog and pull queries, backed by disk/object/log storage engines (such as RocksDB/LMDB or cloud/object stores). * Why it feels so unified: A query is literally a Clojure map/vector containing logic variables and pattern vectors ({:find [...] :where [[?e :attr ?v]]}), manipulated with the same sequence and map functions as any other value. [end of paste] " from perspective of graphs in rust and compilation-lowering-pipeline. where we look at clojure, does it writes itself, has a way of affecting layers in the jvm, and what is jvm in comparison to compilation-lowering-pipeline, and how possibly like we discovered different syntaxes could all just be dialects of the same in the lowering-pipeline, how the same could be true on the clojure compilation-lowering-pipeline-vm-stuff ? how big is open jvm source and how well is it organized, have the creator of clojure considered making the underlying part in clojure, and have anyone done it, and if he rejected it , then why. do you understand it ? have i forgot something, do you see how fruitfully detail it even more ?" (`tad q row --id 2026-12-09-190600`)

*The author, 2026-12-09T19:20:00+01:00:* "in in how-is the full detailed explained chain like we did for compilation-lowering-pipeline but for clojure/jvm/machine code etc. with mentions and parallels to the compilation-lowering-pipeline, maybe even side-by-sides" (`tad q row --id 2026-12-09-192000`)

*The author, 2026-12-09T19:25:00+01:00:* "just to be clear, they will not link to eachother by .md which is just a presentation, they will use the same structures underneath ?" (`tad q row --id 2026-12-09-192500`)

<details><summary>The 40 sources, each with what was taken and the day it was read</summary>

- [Armed Bear Common Lisp](https://abcl.org/) - read 2026-12-09: Common Lisp on the JVM with an interpreter and a compiler to bytecode; 1.9.2; about 3.8 MB Lisp and 2.8 MB Java
- [GSoC Report: CinC, port of the clojure compiler in clojure](https://groups.google.com/g/clojure/c/cC1yC9zrS1s/m/W0ducjm0uQYJ) - read 2026-12-09: the Clojure compiler ported to Clojure as a Google Summer of Code project; Cognitect then sponsored it as tools.analyzer.jvm and tools.emitter.jvm (https://groups.google.com/g/clojure/c/iaP16MHpX0E/m/EMtnGmOz-rgJ)
- [ClojureScript: Bootstrapping the Compiler](https://clojurescript.org/reference/bootstrapping) - read 2026-12-09: since 1.7 (2015) ClojureScript compiles its own analyzer and compiler; cljs.js gives analyze, compile and eval; within about 2x of the JVM compiler; the FAQ says removing the JVM is not a goal (https://github.com/clojure/clojurescript/wiki/Bootstrapped-ClojureScript-FAQ)
- [ClojureCLR and ClojureCLR.Next](https://github.com/dmiller/clojure-clr-next) - read 2026-12-09: ClojureCLR is written in C# 'and Clojure itself'; a rewrite in F# under way (pushed 2026-11-14) because code generation needs redoing for .NET
- [Clojure: Rationale](https://clojure.org/about/rationale) - read 2026-12-09: 'VMs, not OSes, are the platforms of the future'; 'GC is platform, not language, facility'
- [clojure-reader and edn-rs](https://github.com/Grinkers/clojure-reader) - read 2026-12-09: edn-rs marked deprecated on crates.io (0.19.0, 2025-12-26), pointing to clojure-reader, a zero-copy EDN reader (0.7.2, 2026-11-17), 2.4x faster by its own benchmark
- [clojure/clojure at clojure-1.12.8](https://github.com/clojure/clojure/tree/clojure-1.12.8) - read 2026-12-09, counted with tokei 15.0.0: Java 43,245 code lines (ASM 10,411, clojure.lang 32,775, of it the compiler and readers 10,531), Clojure 19,423; Compiler.java 9,681 lines, 43 Expr classes behind a package-private interface; 71 macros in core.clj; the probe's layers printed (research/clojure-lowering-chain/2026-12-09)
- [Clojure reference: special forms](https://clojure.org/reference/special_forms) - Read 2026-12-07: no tail-call optimization; recur is the only non-stack-consuming looping construct
- [ClojureDart](https://github.com/Tensegritics/ClojureDart) - read 2026-12-09: its compiler compiler.cljc is Clojure, run on the JVM, emitting Dart; runtime and GC are Dart's; the README calls it production-ready
- [Code Quarterly interview with Rich Hickey](https://gigamonkeys.com/code-quarterly/2011/rich-hickey/) - read 2026-12-09: Clojure in Clojure shows the language can write its own data structures; the compiler first, being 'a lot of Java, and no fun to maintain'; then interfaces as protocols; a full bootstrap would make ports easier
- [DataScript and Datahike](https://github.com/tonsky/datascript) - Read 2026-12-07: DataScript 1.8.1 2026-08-15; Datahike (github.com/replikativ/datahike) tagged 2026-12-07
- [Datomic: the data model](https://docs.datomic.com/whatis/data-model.html) - read 2026-12-09: a datom is 'an immutable atomic fact': entity, attribute, value, transaction, added or retracted
- [Espresso: a JVM written in Java on Truffle](https://github.com/oracle/graal/blob/master/espresso/README.md) - read 2026-12-09: 'a full JVM capable of dynamic bytecode loading, written in Java using the Truffle framework'; passes the JCK, runs Java 8 to 25; meta-circularity named as a goal
- [Detaching GraalVM from the Java Ecosystem Train](https://inside.java/2025/09/17/detaching-graalvm-java-ecosystem/) - read 2026-12-09, from the teaser and search excerpts (the Oracle blog answered 403): GraalVM leaves the Java SE release train, its focus GraalPy and GraalJS; Oracle JDK 24 the last with the Graal JIT; users pointed to C2
- [A History of Clojure (HOPL IV)](https://download.clojure.org/papers/clojure-hopl-iv-final.pdf) - read 2026-12-09: hosting chosen on purpose ('tissue rather than parasite', 3.5); a host must give GC and fast polymorphic dispatch (3.5.1); the JVM gave machine code, portability, GC and optimisation for free, HotSpot inlines so the compiler does not (3.5.10); the compiler 'a simple hand-rolled recursive descent compiler, written in Java' (3.5.10); 1.0 lacked the dispatch to write Clojure in Clojure (3.6); after protocols the rewrite 'would still wait, until ClojureScript' (4.3); ClojureScript was to be Clojure-in-Clojure (4.4). ACM DOI 10.1145/3386321
- [jank: repository and blog](https://jank-lang.org/blog/) - read 2026-12-09: Clojure dialect on LLVM with C++ interop; reader and compiler in C++, about 0.77 MB of Clojure; alpha since 2026-01; its own IR since 2026-05; Boehm GC; production use not known yet (https://github.com/jank-lang/jank)
- [java.lang.instrument (Java SE 25)](https://docs.oracle.com/en/java/javase/25/docs/api/java.instrument/java/lang/instrument/package-summary.html) - read 2026-12-09: an agent (premain or agentmain) receives class bytes as they load and can re-transform loaded classes; stable API
- [JEP 243: Java-Level JVM Compiler Interface](https://openjdk.org/jeps/243) - read 2026-12-09: JVMCI, JDK 9: a compiler written in Java reads HotSpot's bytecode and profiles and installs machine code; experimental, enabled by flags; removed in JDK 27 (openjdk-jvmci-removed)
- [JEP 410: Remove the Experimental AOT and JIT Compiler](https://openjdk.org/jeps/410) - read 2026-12-09: JDK 17 removed the Java-based Graal AOT and JIT compiler from the JDK as they had 'seen little use', keeping JVMCI for compilers built outside
- [JEP 451: Prepare to Disallow the Dynamic Loading of Agents](https://openjdk.org/jeps/451) - read 2026-12-09: JDK 21 warns when an agent is loaded into a running JVM; agents given at startup are unaffected
- [JEP 484: Class-File API](https://openjdk.org/jeps/484) - read 2026-12-09: java.lang.classfile parses, generates and transforms class files; final in JDK 24; made so the JDK can drop its internal copy of ASM
- [JSR 292: Supporting Dynamically Typed Languages on the Java Platform](https://jcp.org/en/jsr/detail?id=292) - read 2026-12-09: invokedynamic and method handles, Java SE 7: a call site linked by the program's own bootstrap method at run time; stable
- [JVM Language Summit](https://openjdk.org/projects/mlvm/jvmlangsummit/) - read 2026-12-09: an open collaboration of language designers, compiler writers and VM architects on the JVM; the next 2027-02-03 to 05 in Dublin
- [The Java Virtual Machine Specification, Java SE 25, chapter 1](https://docs.oracle.com/javase/specs/jvms/se25/html/jvms-1.html) - read 2026-12-09: 'The Java Virtual Machine knows nothing of the Java programming language, only of a particular binary format, the class file format'
- [MLIR Language Reference](https://mlir.llvm.org/docs/LangRef/) - dialects mix in one module and convert step by step (read 2026-12-07)
- [Mozilla Mentat](https://github.com/mozilla/mentat) - read 2026-12-09: an embedded store in Rust 'inspired by Datomic and DataScript'; began as Datomish in ClojureScript, rewritten in Rust for smaller output, speed and type safety; abandoned 2018, archived
- [One VM to Rule Them All](https://doi.org/10.1145/2509578.2509581) - read 2026-12-09: a language is written as a self-specialising AST interpreter; partial evaluation of that interpreter (Futamura's first projection) gives compiled code; many languages share one VM and compiler
- [openjdk/jdk at jdk-27-ga](https://github.com/openjdk/jdk/tree/jdk-27-ga) - read 2026-12-09, counted with tokei 15.0.0: 9,621,253 code lines (Java 5,787,396, C++ 984,507 plus headers 318,053); src 4.36M in hotspot and 66 modules, test 3.85M, make 1.41M (1.35M of it data); HotSpot 966,963 (C2 127,363, GC 124,660, C1 29,486, interpreter 12,606); no JVMCI
- [8382582: Remove the experimental JVMCI feature](https://github.com/openjdk/jdk/commit/2acf0dc98a8caacbdae72e801d500def9efbeabc) - read 2026-12-09: committed 2026-05-26, 300 files, 82,292 lines deleted: JVMCI, the interface through which a JIT written in Java plugged into HotSpot, is gone from JDK 27
- [OpenLDK: a JIT compiler and Java runtime in Common Lisp](https://github.com/atgreen/openldk) - read 2026-12-09: Java bytecode translated to Lisp that SBCL compiles natively, Java classes as CLOS classes; targets JDK 25; pushed 2026-11-03. Before it CLOAK (David Lichteblau, 2003-2007), unfinished (https://github.com/lisp-mirror/cloak)
- [Practical Partial Evaluation for High-Performance Dynamic Language Runtimes](https://doi.org/10.1145/3062341.3062381) - read 2026-12-09: one partial evaluator gives production speed to JavaScript, Ruby and R written as Truffle interpreters
- [Project Galahad](https://openjdk.org/projects/galahad/) - read 2026-12-09: the project to bring Graal's JIT and native-image into OpenJDK 'was dissolved March 2026'
- [Project Leyden: JEP 483, 514, 515, 544](https://openjdk.org/jeps/483) - read 2026-12-09: a training run is recorded into an AOT cache later runs start from: loaded and linked classes (483, JDK 24), a simpler command line (514, JDK 25), method profiles (515, JDK 25), native code (544, completed for JDK 28)
- [Rebuilding Racket on Chez Scheme (Experience Report)](https://doi.org/10.1145/3341642) - read 2026-12-09: Racket's C core replaced by Chez Scheme, the expander and I/O rewritten in Racket; it 'works well - as long as we're allowed a few patches to Chez Scheme'
- [Racket Guide: Creating Languages](https://docs.racket-lang.org/guide/languages.html) - a macro only extends a language; a #lang swaps the reader and the expander's starting point (read 2026-12-07)
- [Datalog in Rust: ascent, datafrog, crepe, differential-dataflow](https://github.com/s-arash/ascent) - Read 2026-12-07: ascent push 2026-11-26 (0.8.1); datafrog 2.0.1 2026-10; crepe 0.2.0 2025-12; differential-dataflow push 2026-12-07
- [SBCL: A Sanely-Bootstrappable Common Lisp](https://doi.org/10.1007/978-3-540-89275-5_5) - read 2026-12-09: SBCL builds from any ANSI Common Lisp; its native compiler and VOPs are Lisp (283 define-vop in src/compiler/x86-64/arith.lisp), its collectors C in src/runtime (gencgc.c, mark-region.c) (https://github.com/sbcl/sbcl)
- [SCI and babashka](https://github.com/babashka/sci) - read 2026-12-09: SCI is a Clojure interpreter written in Clojure, on the JVM, JS and Dart, used by babashka, clj-kondo, nbb, Clerk; babashka is SCI compiled to a native binary by GraalVM native-image, whose GC it carries
- [tools.analyzer and tools.analyzer.jvm](https://github.com/clojure/tools.analyzer.jvm) - read 2026-12-09: a Clojure analyzer written in Clojure, its AST plain maps; tools.analyzer 1.2.3 and tools.analyzer.jvm 1.4.0-beta2 released 2026-12-07; core.async's go macro and the Eastwood linter depend on it
- [tools.emitter.jvm](https://github.com/clojure/tools.emitter.jvm) - read 2026-12-09: emits bytecode from tools.analyzer's AST; still 0.1.0-beta5; README: eval 'between 5x and 8x slower than clojure.core/eval'; last commit a dependency bump 2026-01-02

</details>

