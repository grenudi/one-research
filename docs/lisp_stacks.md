<!-- Generated from data/ by tad. Do not edit by hand. -->

# Lisp Stacks

<a id="racket"></a>
### racket

Event model
: Concurrent ML events: sync, choice-evt, wrap-evt, nack-guard-evt; green threads; custodians own threads and ports

Event depth
: runtime

Sees actors
: partly

Rests on
: its own scheduler over rktio: epoll or kqueue, else poll

Polls
: Chez's timer counter at every procedure entry: subi 1 $trap; on zero jump to event-detour

Layers
: fully expanded program (#%app + a b) -> schemified linklet -> Chez cp0 output (#2%+ a b) -> Chez machine-independent assembly -> x86-64 (fixnum tag test, add, overflow branch)

Joins at
: own-native

Printable
: every

Excerpt
: research/event-lisps-and-layers/2026-12-07/racket

Observed on
: 2026-12-07

Observed from
: Racket 9.3 [cs] (nixpkgs racket-minimal): expand; PLT_LINKLET_SHOW, PLT_LINKLET_SHOW_CP0, PLT_LINKLET_SHOW_ASSEMBLY

Sources
: racket-events, racket-custodians, racket-rktio

Checked on
: 2026-12-07


<a id="guile"></a>
### guile

Event model
: Fibers: Concurrent ML operations (wrap, choice, perform), channels, conditions

Event depth
: runtime

Sees actors
: no

Rests on
: one scheduler per kernel thread on epoll

Polls
: a handle-interrupts instruction in the bytecode of every function

Layers
: Tree-IL (after expansion and partial evaluation) -> CPS (dumped by (language cps dump)) -> Guile VM bytecode -> x86-64 by its own JIT (lightening) at run time, which no flag prints

Joins at
: own-native

Printable
: some

Excerpt
: research/event-lisps-and-layers/2026-12-07/guile

Observed on
: 2026-12-07

Observed from
: Guile 3.0.12 (CachyOS): compile #:to tree-il and cps; guild compile; guild disassemble

Sources
: guile-fibers-manual

Checked on
: 2026-12-07


<a id="chicken"></a>
### chicken

Event model
: SRFI-18 green threads on continuations; no events of its own

Event depth
: runtime

Sees actors
: no

Rests on
: its own scheduler on one core; blocking I/O blocks every thread

Polls
: C_check_for_interrupt at the top of every generated C function

Layers
: canonicalized Scheme -> CPS (csc -debug 23) -> C (csc -t) -> the C compiler's own layers (GCC or clang: LLVM IR)

Joins at
: c

Printable
: every

Excerpt
: research/event-lisps-and-layers/2026-12-07/chicken

Observed on
: 2026-12-07

Observed from
: CHICKEN 5.4.0 (nixpkgs): csc -debug 23; csc -t -O2

Sources
: chicken-srfi-18

Checked on
: 2026-12-07


<a id="gambit"></a>
### gambit

Event model
: green threads; Termite adds Erlang-style processes, links and supervisors

Event depth
: runtime

Sees actors
: partly

Rests on
: its own scheduler on one OS thread

Polls
: jump/poll in the GVM code: a jump that also checks for a pending interrupt

Layers
: expanded Scheme with inlined fixnum and flonum checks -> GVM, Gambit's virtual machine code -> C -> the C compiler's layers

Joins at
: c

Printable
: every

Excerpt
: research/event-lisps-and-layers/2026-12-07/gambit

Observed on
: 2026-12-07

Observed from
: Gambit 4.9.5 (nixpkgs): gsc -c -expansion -gvm

Sources
: gambit-manual, termite-scheme-2006

Checked on
: 2026-12-07


<a id="lfe"></a>
### lfe

Event model
: BEAM processes: messages, links, monitors, a name registry

Event depth
: runtime

Sees actors
: yes

Rests on
: BEAM's schedulers, one per core, on epoll

Layers
: LFE forms -> Core Erlang -> BEAM bytecode -> the BEAM JIT (not printed here)

Joins at
: host-vm

Printable
: not-measured

Sources
: lfe-home, erlang-processes

Checked on
: 2026-12-07


<a id="clojure"></a>
### clojure

Event model
: core.async: CSP channels and go blocks; core.async.flow (alpha) holds the whole process graph as one value

Event depth
: runtime

Sees actors
: partly

Rests on
: JVM threads and virtual threads

Layers
: Clojure forms -> JVM bytecode -> the JVM's JIT tiers

Joins at
: host-vm

Printable
: not-measured

Sources
: core-async-flow

Checked on
: 2026-12-07


<a id="jank"></a>
### jank

Event model
: none yet: no core.async; green threads asked in an open issue

Event depth
: none

Sees actors
: no

Rests on
: C++ threads

Polls
: none seen in its output

Layers
: Clojure forms -> C++ (compile-module --output-target cpp: one function per fn, calls through vars) -> LLVM IR from jank's own clang 23 (one (+ a b) became 3904 lines: the runtime's whole add for integers, ratios and bignums inlined) -> x86-64 (1870 lines, 136 calls)

Joins at
: llvm-ir

Printable
: every

Excerpt
: research/event-lisps-and-layers/2026-12-07/jank

Observed on
: 2026-12-07

Observed from
: jank 20261127 (CachyOS), its clang 23.1.2: jank compile-module --output-target cpp; clang++ $(jank print-cflags) -O2 -S -emit-llvm

Sources
: jank-issue-323

Checked on
: 2026-12-07


<a id="sbcl"></a>
### sbcl

Event model
: native threads; serve-event loop for I/O

Event depth
: runtime

Sees actors
: no

Rests on
: OS threads

Polls
: none in the code: interrupts come by signal or safepoint

Layers
: IR1 (blocks of combinations, derived types) -> IR2 (VOPs, virtual operations on registers) -> assembly -> x86-64 (a generic add: 61 bytes calling the + routine; with fixnum declarations: 12 bytes, one ADD)

Joins at
: own-native

Printable
: every

Excerpt
: research/event-lisps-and-layers/2026-12-07/sbcl

Observed on
: 2026-12-07

Observed from
: SBCL 2.6.9 (nixpkgs): compile-file :trace-file

Sources
: sbcl-manual

Checked on
: 2026-12-07


<a id="clasp"></a>
### clasp

Event model
: mp package over pthreads; no events of its own

Event depth
: runtime

Sees actors
: no

Rests on
: OS threads

Polls
: none seen in its LLVM IR

Layers
: bytecode (on defun) -> LLVM IR (on compile: 224 lines, 6 functions for one add) -> the machine code LLVM makes

Joins at
: llvm-ir

Printable
: every

Excerpt
: research/event-lisps-and-layers/2026-12-07/clasp

Observed on
: 2026-12-07

Observed from
: Clasp 3.0.1 (nixpkgs): disassemble; compile; disassemble :type :ir

Sources
: clasp-repo

Checked on
: 2026-12-07


<a id="ecl"></a>
### ecl

Event model
: native threads (mp)

Event depth
: runtime

Sees actors
: no

Rests on
: OS threads

Polls
: ecl_cs_check, a stack check, not an event check; interrupts by signal

Layers
: Lisp -> C (ecl_plus called for +) -> the C compiler's layers

Joins at
: c

Printable
: every

Excerpt
: research/event-lisps-and-layers/2026-12-07/ecl

Observed on
: 2026-12-07

Observed from
: ECL 26.5.5 (nixpkgs): compile-file :c-file

Checked on
: 2026-12-07


<a id="carp"></a>
### carp

Event model
: none: no concurrency in the language guide

Event depth
: none

Sees actors
: no

Rests on
: C and OS threads through its FFI

Layers
: Carp forms -> C -> the C compiler's layers (clang: LLVM IR)

Joins at
: c

Printable
: not-measured

Observed from
: not measured: carp was removed from nixpkgs as broken; no package here

Checked on
: 2026-12-07


<a id="steel"></a>
### steel

Event model
: Rust futures registered and awaited on the host's tokio runtime; native threads and channels; no async run of its own

Event depth
: runtime

Sees actors
: no

Rests on
: the host program's tokio or OS threads

Layers
: Steel forms -> its bytecode, run by its VM written in Rust; only the VM itself goes through rustc's layers

Joins at
: bytecode

Printable
: not-measured

Sources
: steel-async

Checked on
: 2026-12-07


<a id="janet"></a>
### janet

Event model
: fibers as tasks in an implicit event loop; channels; supervisor channels report each child's status

Event depth
: runtime

Sees actors
: partly

Rests on
: epoll, kqueue, IOCP or poll (src/core/ev.c)

Layers
: Janet forms -> its bytecode, run by its C VM

Joins at
: bytecode

Printable
: not-measured

Sources
: janet-event-loop

Checked on
: 2026-12-07


<a id="genera"></a>
### genera

Event model
: processes as stack groups; process-wait gives the scheduler a predicate it keeps testing; the clock, keyboard and network raise a sequence break

Event depth
: hardware

Sees actors
: yes

Rests on
: the CADR's sequence-break bit tested by microcode; the 3600 checks every stored word in hardware and marks pages for the collector

Polls
: the scheduler polls every waiting process's predicate after a break: a waiter is found by asking, not told

Layers
: Lisp -> macroinstructions -> microcode -> the hardware (tags checked by it)

Joins at
: hardware

Printable
: not-measured

Observed from
: historical; not measured

Sources
: lisp-machine-manual-processes, cadr-memo-528, moon-gc-1984, portable-genera

Checked on
: 2026-12-07
