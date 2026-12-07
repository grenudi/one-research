# The Lisps and their neighbours, as read on 2026-12-07

Each candidate: what it is and how it runs, how a Rust program of ours would hold it, how alive it is (with the
date of what was seen), and the risk its own pages name. Read from the repositories (GitHub API), crates.io,
Repology and the projects' pages, all on 2026-12-07.

| Candidate | Runtime, written in | How it reaches Rust | State seen | Types, REPL | Risk |
|---|---|---|---|---|---|
| Carp (carp-lang/Carp) | compiled to C; no GC, no VM; compiler in Haskell | through C: Carp emits C symbols, Rust links them over FFI | v0.6.0 2026-03-28 (v0.5.5 before it, 2022-04); last commit on master 2026-11-04; few commits a week; 6.1k stars | inferred static types (Hindley-Milner), ownership tracking, macros, REPL | its README: "a research project ... Don't use it for anything important just yet!" |
| MetaCarp (cyberwitchery/metacarp) | a Carp compiler written in Carp, ~42,000 lines; emits C, and in the `metacarp` binary also LLVM and a JIT REPL | through C: `--library` emits a C unit without `main` | created 2026-07-22; v0.0.1 2026-10-02 to v0.0.3 2026-10-24; last push 2026-11-18; MIT; 21 stars; contributors hellerve 407 commits, then 9, 7, 5 | self-hosting (rebuilds itself to byte-identical C, passes the 154 reference tests); `--annotate` prints inferred types, `--ownership` the move/borrow/delete plan as JSON | its README: "not a drop-in replacement" for the reference compiler; one author |
| Steel (mattwparas/steel) | Scheme, bytecode VM, written in Rust | inside: embedded in a Rust process, Rust functions and types registered | steel-core 0.8.3 on crates.io 2026-08-20 (~30k recent downloads); last push 2026-11-21; 2.7k stars | dynamic; REPL; s-expressions are data | pre-1.0; Helix PR #8675 (Steel as Helix's plugin system) open, not merged, updated 2026-12-04 |
| tulisp, scheme-rs | Lisp interpreters in Rust | inside | tulisp 0.32.0 2026-10-09; scheme-rs 0.2.0 2026-05-06 | dynamic | tiny use (hundreds of downloads) |
| Ketos, rust_lisp, glisp | Lisps in Rust | inside | last versions 2019-12, 2022-12, 2019-03 | dynamic | dormant |
| Janet | bytecode VM with GC, written in C; PEG grammars built in | through C: its C API | v1.43.1 2026-11-23; commit 2026-12-06; MIT | dynamic; REPL | low, but its own runtime and GC |
| GNU Guile (and Guix) | Scheme, bytecode VM with JIT, written in C and Scheme | through C | Guile 3.0.12 2026-12-01; Guix 1.5.0 2026-01-22; Repology: Guix 33,659 packages | dynamic; REPL | mature; its own runtime and GC |
| Clojure, EDN, Babashka, jank | Clojure on the JVM; Babashka a GraalVM native binary; jank Clojure on LLVM with C++ interop | beside (JVM, or a separate process); EDN is a data notation any language reads | Babashka v1.13.230 2026-11-19; jank alpha since 2026-01, no releases, last commit 2026-11-27 | dynamic; REPL; persistent immutable collections | JVM; jank's own blog (2026-03) names a startup regression |
| Racket | on Chez Scheme | beside, or FFI | v9.3 2026-08-13 | dynamic (Typed Racket optional); REPL | its own runtime |
| SBCL with Coalton | Common Lisp, native code with GC; Coalton a statically typed language inside it | beside, or FFI | Coalton commits through 2026-12-03, no main release | Coalton: Hindley-Milner with type classes; REPL | pre-1.0 |
| Pre-Scheme restoration (Andrew Whatson, NLnet) | statically typed Scheme subset compiled to C, being ported to R7RS and Guile | through C | prescheme.org lists only the announcement and the first report (2024); a Guile IRC log of 2026-02-14 says it is quiet | static | state not known yet |

## The neighbours that answer the same themes without a Lisp

| Neighbour | What it holds | State seen |
|---|---|---|
| Datomic | datoms (entity, attribute, value, transaction), Datalog, pull | binaries free under Apache-2.0 since 2023-04-27, source closed; JVM |
| DataScript, Datahike | Datomic's model in Clojure, in memory / durable | DataScript 1.8.1 2026-08-15; Datahike tag 2026-12-07 |
| XTDB 2 | "an immutable SQL database", bitemporal; XTQL still documented | 2.2.1 2026-11-26; JVM |
| ascent, datafrog, crepe, differential-dataflow | Datalog in Rust, as crates | ascent push 2026-11-26; differential-dataflow push 2026-12-07; datafrog 2.0.1 2026-10; crepe 0.2.0 2025-12 |
| CozoDB | Datalog database in Rust | last commit 2024-12-04: dormant |
| Mozilla Mentat | Datomic-like store in Rust | archived, last push 2018 |
| Unison | code as an AST database keyed by hash | release 2.0.2 2026-11-22 |
| difftastic | structural diff over tree-sitter syntax trees | 0.72.0 2026-10-29 |

No maintained version-control or diff tool specific to s-expressions was found in this pass.
