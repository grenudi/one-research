# Clojure 1.12.8 and OpenJDK jdk-27-ga, counted 2026-12-09

Lines of code (no blanks, no comments) as tokei 15.0.0 counts them, in shallow clones at the named tags:
`git clone --depth 1 --branch clojure-1.12.8 https://github.com/clojure/clojure` (commit 252cd3d4, 2026-12-02) and
`git clone --depth 1 --branch jdk-27-ga https://github.com/openjdk/jdk` (commit 815ff4dc, 2026-08-19). The commands
are given beside each figure; the clones are not kept here.

## Clojure, clojure-1.12.8

| Part | Where | Language | Code lines |
|---|---|---|--:|
| All of src/ | `tokei src/jvm src/clj` | Java 43,245 + Clojure 19,423 | 62,668 |
| ASM, the bytecode library, vendored | `src/jvm/clojure/asm` | Java | 10,411 |
| clojure.lang: compiler, reader, runtime, data structures | `src/jvm/clojure/lang` (140 files) | Java | 32,775 |
| the compiler and readers | `Compiler.java`, `LispReader.java`, `EdnReader.java`, `Compile.java` | Java | 10,531 |
| the persistent data structures | `Persistent*.java`, `APersistent*.java`, `ATransient*.java` | Java | 5,035 |
| the library, macros included | `src/clj/clojure` (49 files) | Clojure | 19,423 |

- `Compiler.java` is 9,681 lines whole (`wc -l`), `LispReader.java` 1,702, `RT.java` 2,417, `core.clj` 8,252.
- The compiler's special forms (`Compiler.specials`, line 110): `def loop* recur if case* let* letfn* do fn* quote
  var import* . set! deftype* reify* try throw monitor-enter monitor-exit catch finally new &` - parsed in Java.
- `Compiler.java` holds 43 `...Expr` classes behind one package-private interface `Expr` (line 354:
  `eval()`, `emit(C, ObjExpr, GeneratorAdapter)`, `hasJavaClass()`, `getJavaClass()`): analysis and emission
  are one object, in Java. `analyze` is at line 7333, `macroexpand1` 7566, `eval` 7711, `compile` 8327.
- `core.clj` defines 71 macros (`grep -c '^(defmacro'`) and 525 functions (`^(defn`); its first lines build
  `let`, `loop`, `fn` as macros over the Java special forms `let*`, `loop*`, `fn*` (core.clj lines 29-40).
- So Clojure writes its surface - every macro, `defn`, destructuring, the library - and the Java writes the
  reader, the analyzer, the emitter, the runtime and the data structures. Of the code that turns text into
  bytecode, only the macros are Clojure.

## OpenJDK, jdk-27-ga

All: 9,621,253 lines of code (15,384,255 lines with blanks and comments), in 52,280 Java files and 3,470 C++
files among others (`tokei .`).

| Language | Code lines |
|---|--:|
| Java | 5,787,396 |
| XML | 1,401,711 |
| C++ (.cpp) | 984,507 |
| C | 405,678 |
| GNU-style assembly | 405,015 |
| C++ headers | 318,053 |
| C headers | 147,710 |

| Top folder | Code lines |
|---|--:|
| src/ | 4,360,490 |
| test/ (hotspot 1,212,572; jdk 2,062,603; langtools 344,205) | 3,846,531 |
| make/ (of which make/data, the inputs for generated sources, 1,352,195; the build itself 54,964) | 1,407,200 |
| doc/ | 6,054 |

src/ is 69 folders: `hotspot` (the virtual machine) and 66 modules, each with a `module-info.java`
(`java.base`, `java.desktop`, `jdk.compiler` ...), plus `demo` and `utils`. The largest:

| Folder | All code | of it Java |
|---|--:|--:|
| src/java.desktop (AWT, Swing, Java 2D; bundled C libraries) | 1,089,951 | 596,011 |
| src/hotspot (the JVM: C++ 935,821, Java 318, assembly 2,337) | 966,963 | 318 |
| src/java.base (java.lang, util, io, nio, invoke, classfile ...) | 634,761 | 566,897 |
| src/jdk.incubator.vector | 551,864 | 41,604 |
| src/java.xml | 250,148 | 249,333 |
| src/jdk.compiler (javac; plus 40,176 comment lines) | 106,129 | 106,129 |
| src/jdk.hotspot.agent (the serviceability agent) | 72,191 | 64,626 |

HotSpot by folder (`src/hotspot/share/X`, all code): opto (C2, the optimizing JIT) 127,363; gc 124,660 (g1
33,455, shenandoah 32,571, z 26,645, shared 19,964, parallel 7,972, serial 3,342, epsilon 711); runtime 56,227;
prims (JNI, JVMTI, Unsafe, method handles) 56,159; jfr 36,692; classfile (loading, parsing, verifying) 35,121;
oops (the object model) 30,798; c1 (the quick JIT) 29,486; cds 21,334; code (the code cache) 18,903; adlc 17,858;
ci (the compiler interface) 14,517; compiler 13,074; interpreter 12,606. Per processor: cpu/x86 81,857, aarch64
51,262, riscv 37,636, ppc 35,339, s390 34,050, arm 22,606, zero 4,152. The architecture descriptions C2 reads
(`*.ad`) are 113,413 lines more, which tokei does not count.

- No JVMCI: `src/hotspot/share/jvmci` and the module `jdk.internal.vm.ci` are absent at jdk-27-ga, and no file
  under src/hotspot or make/ names JVMCI. Commit 2acf0dc98a, "8382582: Remove the experimental JVMCI feature"
  (2026-05-26, 300 files, 82,292 lines deleted), removed it.
- The ClassFile API (`java.lang.classfile` and its implementation in `jdk.internal.classfile`): 27,311 lines of Java;
  `java.lang.invoke` holds 57 files; the module `java.instrument` 4,127 lines.
