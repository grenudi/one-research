# Event Lisps and the shared layers

**The question.** The author asked two things. First: is there a Lisp whose way of handling events goes down to the hardware - where a change is told to whoever it affects, not found by checking - and that also shares the compiler's middle layers (the forms a program takes between source and machine code, such as LLVM IR) in a way one can read? Second: if the hardware for that is missing, could it be made - a circuit board ordered from JLCPCB, plugged into a PCIe slot - or does such a card already exist?

**The answer.** No Lisp alive today is event-based below its own runtime. Every one we compiled checks for events in its own code - a counter at each function entry, an instruction in each function - and at the bottom waits on the operating system's loop. The old Lisp Machines went further, but only with one interrupt bit and a memory check for the garbage collector. Two Lisps reach LLVM IR, jank and Clasp, but their runtime fills it: one addition became 3904 lines. The clearest compilers, SBCL and Racket, show every layer but share none. No card for it exists that does useful work. And a trip across PCIe costs about a microsecond, while the checks a Lisp Machine did in hardware take two or three instructions on today's CPU. Sending them over the slot loses about a thousand to one. So no Lisp is taken, and nothing is built: the events stay in one's own design in Rust, and the CPU's own event hardware is measured first.

**What comes next.** First, measure what the CPU already does: one thread writes to a piece of memory, and the CPU's own instruction wakes the one waiting on it (MONITORX/MWAITX on this machine). The test is written and fails today. Only if a task then remains that crosses the slot once and works for a long while - tracing a whole heap, or a batch of events - is an FPGA board worth buying (about 109 USD), to measure it against the CPU. Only after that board shows a gain would a custom board from JLCPCB make sense. Every board is the author's decision and his purchase.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q event-lisps-and-layers`, 2026-12-07) - 14 Lisps by event model and by layer, 8 of them compiled on the author's desktop with every layer printed, 8 paths to the missing hardware, 36 sources each read on the day it names. It builds on [a Lisp for one](lisp.md) (no Lisp for logic; Steel inside crius' shell the one opening), [a program's composition](a-program-composition.md) (the layers, measured for Rust) and the event-based model (a change told by whoever writes it, sharing chosen from a view of all actors).*

## 1. Two questions, one picture

Across: how deep a Lisp's events go - the lowest layer that tells a change to whoever waits for it, without being asked. Up: the first layer its compiler shares with other languages. The author asked for the top right corner.

```mermaid
quadrantChart
    title Lisps by how deep their events go and which layer they share
    x-axis Events in the runtime --> Events in the hardware
    y-axis Shares nothing --> Shares a common layer
    quadrant-1 Both: asked for
    quadrant-2 Shared layer, runtime events
    quadrant-3 Its own world
    quadrant-4 Hardware events, its own layers
    Carp: [0.080, 0.68]
    CHICKEN Scheme: [0.450, 0.68]
    Clasp: [0.450, 0.88]
    Clojure: [0.450, 0.50]
    ECL: [0.495, 0.64]
    Gambit Scheme: [0.540, 0.60]
    Symbolics Genera: [0.900, 0.95]
    GNU Guile: [0.450, 0.12]
    Janet: [0.450, 0.30]
    jank: [0.080, 0.88]
    LFE: [0.495, 0.46]
    Racket: [0.495, 0.08]
    SBCL: [0.540, 0.04]
    Steel: [0.495, 0.26]
```

*What to see: the top right holds only the Lisp Machine (Symbolics Genera), and it is gone - and even it polled its waiters. Every living Lisp stands in the runtime column; the ones that share LLVM IR (top) have no events below it.*

## 2. By event model

How each tells or waits, whether a program can see who acts beside it, what it waits on at the bottom, and how its compiled code notices an event - read off its own output where it was compiled.

| Lisp | Event model | Goes down to | Sees its actors | Rests on | How its code notices |
|---|---|---|:-:|---|---|
| **Symbolics Genera** | processes as stack groups; process-wait gives the scheduler a predicate it keeps testing; the clock, keyboard and network raise a sequence break | in the hardware | yes | the CADR's sequence-break bit tested by microcode; the 3600 checks every stored word in hardware and marks pages for the collector | the scheduler polls every waiting process's predicate after a break: a waiter is found by asking, not told |
| **CHICKEN Scheme** | SRFI-18 green threads on continuations; no events of its own | in its runtime | no | its own scheduler on one core; blocking I/O blocks every thread | C_check_for_interrupt at the top of every generated C function |
| **Clasp** | mp package over pthreads; no events of its own | in its runtime | no | OS threads | none seen in its LLVM IR |
| **Clojure** | core.async: CSP channels and go blocks; core.async.flow (alpha) holds the whole process graph as one value | in its runtime | partly | JVM threads and virtual threads | not measured |
| **ECL (Embeddable Common Lisp)** | native threads (mp) | in its runtime | no | OS threads | ecl_cs_check, a stack check, not an event check; interrupts by signal |
| **Gambit Scheme** | green threads; Termite adds Erlang-style processes, links and supervisors | in its runtime | partly | its own scheduler on one OS thread | jump/poll in the GVM code: a jump that also checks for a pending interrupt |
| **GNU Guile** | Fibers: Concurrent ML operations (wrap, choice, perform), channels, conditions | in its runtime | no | one scheduler per kernel thread on epoll | a handle-interrupts instruction in the bytecode of every function |
| **Janet** | fibers as tasks in an implicit event loop; channels; supervisor channels report each child's status | in its runtime | partly | epoll, kqueue, IOCP or poll (src/core/ev.c) | not measured |
| **LFE (Lisp Flavoured Erlang)** | BEAM processes: messages, links, monitors, a name registry | in its runtime | yes | BEAM's schedulers, one per core, on epoll | not measured |
| **Racket** | Concurrent ML events: sync, choice-evt, wrap-evt, nack-guard-evt; green threads; custodians own threads and ports | in its runtime | partly | its own scheduler over rktio: epoll or kqueue, else poll | Chez's timer counter at every procedure entry: subi 1 $trap; on zero jump to event-detour |
| **SBCL (Steel Bank Common Lisp)** | native threads; serve-event loop for I/O | in its runtime | no | OS threads | none in the code: interrupts come by signal or safepoint |
| **Steel** | Rust futures registered and awaited on the host's tokio runtime; native threads and channels; no async run of its own | in its runtime | no | the host program's tokio or OS threads | not measured |
| **Carp** | none: no concurrency in the language guide | none | no | C and OS threads through its FFI | not measured |
| **jank** | none yet: no core.async; green threads asked in an open issue | none | no | C++ threads | none seen in its output |

## 3. By layer

Each Lisp's own forms, from text down, for one function `(add a b)`, as its toolchain printed them on 2026-12-07, and the first layer it shares.

```mermaid
flowchart LR
    clasp(["Clasp"]) --> j_llvm
    racket(["Racket"]) --> j_own
    chicken(["CHICKEN Scheme"]) --> j_c
    janet(["Janet"]) --> j_byte
    steel(["Steel"]) --> j_byte
    genera(["Symbolics Genera"]) --> j_hw
    ecl(["ECL (Embeddable Common Lisp)"]) --> j_c
    sbcl(["SBCL (Steel Bank Common Lisp)"]) --> j_own
    lfe(["LFE (Lisp Flavoured Erlang)"]) --> j_vm
    jank(["jank"]) --> j_llvm
    guile(["GNU Guile"]) --> j_own
    gambit(["Gambit Scheme"]) --> j_c
    clojure(["Clojure"]) --> j_vm
    carp(["Carp"]) --> j_c
    j_c["C"] --> j_cc["GCC or clang"] --> j_llvm
    j_llvm["LLVM IR<br/>shared with C++, Rust, Swift"] --> mc[["machine code"]]
    j_own["its own native compiler or JIT<br/>shares nothing"] --> mc
    j_byte["its own bytecode VM"] --> mc
    j_vm["another VM: BEAM, JVM"] --> mc
    j_hw["microcode, tagged hardware"]
```

| Lisp | Its layers, as printed | Joins at | Printed | Output |
|---|---|---|:-:|---|
| **Clasp** | bytecode (on defun) -> LLVM IR (on compile: 224 lines, 6 functions for one add) -> the machine code LLVM makes | LLVM IR, shared with C++, Rust, Swift | every | [clasp](../research/event-lisps-and-layers/2026-12-07/clasp/) |
| **jank** | Clojure forms -> C++ (compile-module --output-target cpp: one function per fn, calls through vars) -> LLVM IR from jank's own clang 23 (one (+ a b) became 3904 lines: the runtime's whole add for integers, ratios and bignums inlined) -> x86-64 (1870 lines, 136 calls) | LLVM IR, shared with C++, Rust, Swift | every | [jank](../research/event-lisps-and-layers/2026-12-07/jank/) |
| **Carp** | Carp forms -> C -> the C compiler's layers (clang: LLVM IR) | C, then GCC or clang | not-measured | - |
| **CHICKEN Scheme** | canonicalized Scheme -> CPS (csc -debug 23) -> C (csc -t) -> the C compiler's own layers (GCC or clang: LLVM IR) | C, then GCC or clang | every | [chicken](../research/event-lisps-and-layers/2026-12-07/chicken/) |
| **ECL (Embeddable Common Lisp)** | Lisp -> C (ecl_plus called for +) -> the C compiler's layers | C, then GCC or clang | every | [ecl](../research/event-lisps-and-layers/2026-12-07/ecl/) |
| **Gambit Scheme** | expanded Scheme with inlined fixnum and flonum checks -> GVM, Gambit's virtual machine code -> C -> the C compiler's layers | C, then GCC or clang | every | [gambit](../research/event-lisps-and-layers/2026-12-07/gambit/) |
| **Clojure** | Clojure forms -> JVM bytecode -> the JVM's JIT tiers | another language's VM (BEAM, JVM) | not-measured | - |
| **LFE (Lisp Flavoured Erlang)** | LFE forms -> Core Erlang -> BEAM bytecode -> the BEAM JIT (not printed here) | another language's VM (BEAM, JVM) | not-measured | - |
| **Janet** | Janet forms -> its bytecode, run by its C VM | its own bytecode VM | not-measured | - |
| **Steel** | Steel forms -> its bytecode, run by its VM written in Rust; only the VM itself goes through rustc's layers | its own bytecode VM | not-measured | - |
| **GNU Guile** | Tree-IL (after expansion and partial evaluation) -> CPS (dumped by (language cps dump)) -> Guile VM bytecode -> x86-64 by its own JIT (lightening) at run time, which no flag prints | its own native compiler, shares nothing | some | [guile](../research/event-lisps-and-layers/2026-12-07/guile/) |
| **Racket** | fully expanded program (#%app + a b) -> schemified linklet -> Chez cp0 output (#2%+ a b) -> Chez machine-independent assembly -> x86-64 (fixnum tag test, add, overflow branch) | its own native compiler, shares nothing | every | [racket](../research/event-lisps-and-layers/2026-12-07/racket/) |
| **SBCL (Steel Bank Common Lisp)** | IR1 (blocks of combinations, derived types) -> IR2 (VOPs, virtual operations on registers) -> assembly -> x86-64 (a generic add: 61 bytes calling the + routine; with fixnum declarations: 12 bytes, one ADD) | its own native compiler, shares nothing | every | [sbcl](../research/event-lisps-and-layers/2026-12-07/sbcl/) |
| **Symbolics Genera** | Lisp -> macroinstructions -> microcode -> the hardware (tags checked by it) | microcode and its own hardware | not-measured | - |

*Observed with:* Clasp - Clasp 3.0.1 (nixpkgs): disassemble; compile; disassemble :type :ir; Racket - Racket 9.3 [cs] (nixpkgs racket-minimal): expand; PLT_LINKLET_SHOW, PLT_LINKLET_SHOW_CP0, PLT_LINKLET_SHOW_ASSEMBLY; SBCL (Steel Bank Common Lisp) - SBCL 2.6.9 (nixpkgs): compile-file :trace-file; jank - jank 20261127 (CachyOS), its clang 23.1.2: jank compile-module --output-target cpp; clang++ $(jank print-cflags) -O2 -S -emit-llvm; CHICKEN Scheme - CHICKEN 5.4.0 (nixpkgs): csc -debug 23; csc -t -O2; Gambit Scheme - Gambit 4.9.5 (nixpkgs): gsc -c -expansion -gvm; GNU Guile - Guile 3.0.12 (CachyOS): compile #:to tree-il and cps; guild compile; guild disassemble; ECL (Embeddable Common Lisp) - ECL 26.5.5 (nixpkgs): compile-file :c-file.

## 4. Where an event can live in the machine

What the Lisp Machine did in hardware, and what each place costs to reach, from the rows' sources and the output above.

```mermaid
flowchart LR
    subgraph core["Inside the CPU"]
      tag["a tag check: 2-3 instructions, about 1 ns<br/>(Chez: test, add, branch on overflow)"]
      mw["MONITORX/MWAITX, UMWAIT<br/>a write wakes its waiter: 0.2-1 us"]
    end
    subgraph chip["On the chip, beside memory"]
      gc["a GC unit by the memory controller<br/>marking 4.2x faster (ISCA 2018)"]
    end
    subgraph slot["Across the PCIe slot: about 1 us a round trip"]
      fpga["an FPGA board<br/>LiteFury, 109 USD"]
      pcb["a custom board<br/>from JLCPCB"]
    end
    core -->|"~1000x farther"| slot
    core --> chip
```

*What to see: what a Lisp Machine sped up lives in the left box, and today's CPU already does it in a few instructions. Across the slot, each crossing costs a thousand of them; only work that crosses once and then runs for long could gain there.*

## 5. The paths to the missing hardware

In the decided order; the paths not taken follow. Costs are as quoted, on the day named; nothing is bought or ordered.

| Step | Path | Cost | Effort | Per crossing | What trying it proves |
|:-:|---|---|---|---|---|
| 1 | **The CPU's own event hardware: MONITORX/MWAITX (AMD, on this desktop) or UMONITOR/UMWAIT (Intel) on a cache line, MSI-X interrupts, io_uring, eventfd; DLB queues on recent Xeons** | 0 USD on the machine we have; DLB only on recent Xeons (2026-12-07) | days: a Rust measure on this desktop | UMWAIT wakes in about 0.2-1 us (wult); a queue entry between cores about 50 ns (DLB) | whether a write can wake its waiter in hardware, already, with nothing to make |
| 2 | **LiteFury: M.2 PCIe Gen2 x4 board with an Artix-7 XC7A100T, run with LiteX and LitePCIe** | 109 USD (SpecPicks, April 2026) (2026-12-07) | weeks to months: a soft core or an event block in LiteX, a Rust driver, a CPU baseline | about 1 us per round trip; above 2 us for an uncached MMIO read | whether a task that crosses the link once per batch (a whole heap trace, a queue of events) gets faster than on the CPU |
| 3 | **A custom PCIe board made at JLCPCB: 6-layer impedance-controlled PCB, BGA Artix-7, gold fingers** | no quote taken; the FPGA alone 197 USD (Avnet); a first batch of five estimated at 300-800 USD, not a quote (2026-12-07) | months of layout, bring-up and re-spins; the one open attempt found (PCIeDMA) was never ordered | the same PCIe as the bought board | only that we can make a board: it adds nothing a bought FPGA board would not show |
| not taken | **A datacenter card (AMD Alveo U55C) or a CXL FPGA kit, a coherent peer to the CPU's caches** | 4747 USD, 24 weeks lead time (Alveo U55C); CXL kits: price not found (2026-12-07) | months; needs a server CPU for CXL | PCIe as above; CXL can be cache-coherent | whether cache coherence can carry events to a device; no consumer board with CXL was found |
| not taken | **The MIT CADR Lisp Machine in Verilog (cpus-caddr) on a Spartan-6 board** | a Pipistrello-class board, price not found | days to boot what exists; no PCIe version | none to the host: it is a whole machine, not a coprocessor | that the Lisp Machine runs again - as a museum piece, not as help to a modern CPU |
| not taken | **A tracing-GC unit beside the memory controller** | not buyable: research silicon on FPGA, needs the CPU's own chip | a chip design | on the chip, beside memory: no link to cross | already measured: marking 4.2x faster than an in-order CPU in 18.5% of its area - the one modern gain for Lisp hardware, and it is inside the CPU |
| not taken | **The Lisp Machine as software: Portable Genera, the CADR emulator** | 0 USD for the emulators; Genera's licence is proprietary | days | native calls, nanoseconds | that what the Lisp Machine gave - the whole system live and inspectable - was software, not its chip |
| not taken | **Reduceron: graph reduction for a lazy functional language on an FPGA** | 0 USD for the code; a Virtex-5-class board | months: dormant since 2010 | - | already measured: 4.1x slower than GHC -O2 on a PC across 16 programs |

## 6. What was found

1. **No living Lisp is event-based below its runtime; each measured one polls in its compiled code; the Lisp Machines reached hardware only with an interrupt bit and GC store checks**
2. **No plug-in Lisp or event coprocessor exists; a PCIe crossing costs about 1 us, a tag check 2-3 instructions; the CPU's own events first, an FPGA board before any JLCPCB board**
3. **Eight Lisps' layers printed for one add: Clasp and jank reach LLVM IR, CHICKEN, Gambit, ECL reach C; SBCL and Racket print every layer of their own native compilers**

<details><summary>No living Lisp is event-based below its runtime; each measured one polls in its compiled code; the Lisp Machines reached hardware only with an interrupt bit and GC store checks</summary>

*Asked:* Which Lisps are event-based in event-based-model's sense (a change told with who, when, why; sharing chosen from a view of all actors), and how deep does each go: language, runtime, OS, hardware?

Every living Lisp's events stop at its runtime or a borrowed one: Racket and Guile Fibers have Concurrent ML events (first-class, composable, a rendezvous - not a told change); Gambit+Termite and LFE have Erlang-style processes, and only LFE, on BEAM, sees its actors fully (registry, links, monitors, trace); Clojure's core.async.flow holds the whole graph as one value (alpha); Janet's supervisors report children's status; jank has none yet; SBCL, Clasp, ECL have OS threads; Carp none; Steel borrows tokio. At the bottom: epoll, kqueue, libuv or OS threads. Measured in their compiled output (lisp-layers-measured-2026-12-07), each notices an event by polling: Chez (Racket) decrements $trap at every procedure entry and jumps to event-detour, Guile emits handle-interrupts, CHICKEN C_check_for_interrupt, Gambit jump/poll; SBCL and ECL take signals. No Lisp records why. The Lisp Machines went deepest: the CADR's sequence-break bit tested by microcode, the 3600's hardware check of every stored word for the collector - where, not who or why - and a scheduler that polled each waiter's predicate. The stacks that put events in hardware are not Lisps: occam on the Transputer, XMOS xC. The leads given (Racket, Guile Fibers, LFE, core.async as event models) hold; 'none down to the hardware' holds, with the Lisp Machine as a partial exception.

*Material:* [research/event-lisps-and-layers/2026-12-07/](../research/event-lisps-and-layers/2026-12-07/)

Ask: `tad q row --id event-lisps-field-2026-12-07`

</details>

<details><summary>No plug-in Lisp or event coprocessor exists; a PCIe crossing costs about 1 us, a tag check 2-3 instructions; the CPU's own events first, an FPGA board before any JLCPCB board</summary>

*Asked:* What if the missing hardware were designed and made - a PCB from JLCPCB in a PCIe slot - or does a working plug-in already exist?

Nothing buyable does useful work: the CADR runs again on Spartan-6 boards (cpus-caddr) as a whole machine, not a coprocessor; Reduceron was 4.1x slower than GHC -O2; Portable Genera is software. A PCIe round trip is about 0.5-2 us (547-1213 ns median DMA read, 5.7 us at the 99th percentile; near 1 us for a decade), while what a Lisp machine did in hardware costs 2-3 instructions on a stock CPU, measured here (Chez's tag test, SBCL's 12-byte fixnum add): across the link it loses about a thousand to one. The one modern gain is a GC unit beside the memory controller (4.2x on marking, ISCA 2018) - on the chip, not across a link. The CPU already has event hardware: MONITOR/MWAIT, AMD MONITORX/MWAITX (present on the author's Ryzen 5 3600), Intel UMWAIT (0.2-1 us wake; absent here), MSI-X, DLB queues on Xeons. Costs: LiteFury M.2 FPGA board 109 USD (April 2026), Alveo U55C 4747 USD and 24 weeks, a custom JLCPCB 6-layer BGA board unquoted (FPGA alone 197 USD; 300-800 USD for five, an estimate) with months of layout; the one open PCIe FPGA board with a JLCPCB stackup found was never ordered. Sequence: the CPU's own events measured; a bought FPGA board only for a named batch task with a CPU baseline; a custom board only after an FPGA proof.

*Material:* [research/event-lisps-and-layers/2026-12-07/](../research/event-lisps-and-layers/2026-12-07/)

Ask: `tad q row --id lisp-hardware-paths-2026-12-07`

</details>

<details><summary>Eight Lisps' layers printed for one add: Clasp and jank reach LLVM IR, CHICKEN, Gambit, ECL reach C; SBCL and Racket print every layer of their own native compilers</summary>

*Asked:* Which Lisps have a solid, transparent part in the shared composition layers (HIR, MIR, LLVM IR, machine code) - measured by printing each one's layers on the author's machine, as was done for Rust?

Printed on the author's CachyOS desktop for (add a b), Lisps from the Nix store (material per Lisp). Join LLVM IR: Clasp (bytecode on defun, LLVM IR after compile, 224 lines, 6 functions) and jank (C++ per fn, then LLVM IR from jank's own clang 23: one (+ a b) became 3904 lines with the runtime's add for integers, ratios and bignums inlined; 1870 lines of x86-64, 136 calls) - shared in name, not readable as one's own program. Join C, then GCC or clang: CHICKEN (canonical, CPS, C), Gambit (expansion, GVM, C), ECL (C), Carp (not measured: removed from nixpkgs). Own native compiler, every layer printable, none shared: SBCL (IR1, IR2 as VOPs, assembly; a generic add 61 bytes calling +, a fixnum add 12 bytes, one ADD) and Racket CS (expanded, schemified, Chez cp0, Chez assembly: a fixnum tag test, add, overflow branch). Guile: Tree-IL, CPS, bytecode printable; its JIT's machine code is not. Steel and Janet: bytecode VMs, Steel's VM goes through rustc. The most transparent stacks (SBCL, Racket) share nothing; the ones that share LLVM (jank, Clasp) bring a runtime whose generic arithmetic fills the shared layer. None has both an event model below its runtime and a shared readable layer.

*Material:* [research/event-lisps-and-layers/2026-12-07/](../research/event-lisps-and-layers/2026-12-07/)

Ask: `tad q row --id lisp-layers-measured-2026-12-07`

</details>

## 7. The decision

**No Lisp is taken for events or layers: none is event-based below its runtime and the readable shared layer is rustc's; no hardware now - the CPU's own events first, an FPGA before any PCB** (`2026-12-07-no-event-lisp-the-cpu-first`, 2026-12-07)

1. No Lisp is taken for its events. None is event-based below its runtime, and each one measured polls in its compiled code (event-lisps-field-2026-12-07). One's event model stays event-based-model's: a change told by whoever writes it, with who, when and why; sharing chosen from a view of all actors. From the Lisps one learns three things: Concurrent ML's composable events with a negative acknowledgement (Racket, Guile Fibers), BEAM's view of its actors (registry, links, monitors, trace - through LFE), and core.async.flow's process graph held as one value.



2. No Lisp is taken for its layers. The shared layer one reads is rustc's, as a-program-composition decided. jank and Clasp reach LLVM IR, but their runtime's generic arithmetic fills it: one add became 3904 lines in jank. SBCL and Racket print every layer, but share none (lisp-layers-measured-2026-12-07). No Lisp with both is made. Adding CML events to jank or Clasp would still poll on epoll. The Lisp decision 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius stands unchanged: Steel inside crius' shell is the one opening.



3. Nothing is bought or made now. The order is: (1) the CPU's own events, measured - cpu-told-measured, the failing test told_by_the_cpu.rs; (2) a bought FPGA board, only when one task that crosses the link once per batch is named and its CPU baseline leaves room (fpga-batch-task-named; a LiteFury at 109 USD); (3) a custom board from JLCPCB, only after the FPGA proof measured a gain. Any board is the author's decision and his purchase.

*Why.* Measured on the author's desktop on 2026-12-07: a tag check, the Lisp Machine's chief work in hardware, is 2-3 instructions on a stock CPU, and SBCL's fixnum add is one ADD. A PCIe round trip is about 1 us (Neugebauer 2018; Rethinking PIO 2024), so offloading such fine-grained work loses about a thousand to one. Reduceron on an FPGA was 4.1x slower than GHC -O2. The one modern gain for Lisp hardware, a GC unit, sits beside the memory controller, on the chip (Maas et al. 2018). The CPU already has event hardware: MONITORX/MWAITX is on this Ryzen; UMWAIT wakes in 0.2-1 us on Intel. The author asked for the research (turns 2026-12-07-193648 and its follow-up); the Top's leads held, except that the Lisp Machine reached hardware only with an interrupt bit and store checks, and still polled its waiters.

<details><summary>What was weighed and not chosen</summary>

jank or Clasp plus a CML event library: an event model at the runtime level, still polling on epoll, over an LLVM IR its runtime fills. LFE: BEAM sees its actors best, but it is a second runtime beside Rust, ruled out in the Lisp field (lisp-field-2026-12-07). Steel as an event Lisp: it borrows tokio and has no async run of its own. Reviving the Lisp Machine on an FPGA (cpus-caddr): a whole machine, a museum piece, no help to a modern CPU. A custom JLCPCB PCIe board first: months of layout and re-spins that prove only that a board can be made, which a 109 USD board already shows. An Alveo card or a CXL kit: 4747 USD, a server, and no consumer CXL board found. A Reduceron-style reduction core: measured slower than a PC.

</details>

*Binds:* one-research; the author (any board is his decision and purchase); crius' shell (Steel stays the one Lisp opening).

## 8. Next, and what proves each done

| Step | Waits on | Proof |
|---|---|---|
| Measure the CPU's own events: a write to a shared cell wakes its waiter in hardware (MONITORX/MWAITX here, UMWAIT on Intel) within 2 us at the median, the change saying who wrote it and why | - | research/event-lisps-and-layers/2026-12-07/told_by_the_cpu.rs |
| Before any FPGA board is bought: name one task that crosses PCIe once per batch (a whole heap trace, a queue of events), with its CPU baseline measured and the gain it would need | the author's word: a board is his decision and his purchase | not said |

Ask: `tad q next --about event-lisps-and-layers`

## 9. Where it came from

*The author, 2026-12-07T19:36:48.737Z:* "what lisps are naturally event based(with hardware event basedness) and have solid transparent part in the common (llvm, HIR, THIR, IR and all that composition) ? can you answer from memory for sure or should we launch another research composition for lisps-event-based-hir-thir-ir-llvm(write a proper composition sequence from the research please) ?" (`tad q row --id 2026-12-07-193648`)

*The author, 2026-12-07T19:43:45.526Z:* "yes, launch the research. "The historical exception is the Lisp Machines (Symbolics, LMI), where the hardware itself was built for Lisp. They're long gone."  and with a research of what if we project and manufacture (with jlcpcb) a missing hardware and connect it through pcie slot ? or maybe even there is already working hardware plug-ins solutions for that that can be used ." (`tad q row --id 2026-12-07-194345`)

*He proposed the name lisps-event-based-hir-thir-ir-llvm; a purpose's name is held to 24 characters, so it was handed on as event-lisps-and-layers.*

<details><summary>The 36 sources, each with what was taken and the day it was read</summary>

- [AMD Alveo U55C](https://www.amd.com/en/products/accelerators/alveo/u55c/a-u55c-p00g-pq-g.html) - read 2026-12-07: 4747 USD, 24 weeks lead time; a datacenter card needing a server
- [CADR (AI Memo 528)](https://unlambda.com/lispm/memo528.html) - read 2026-12-07: a sequence-break bit in the interrupt-control register, tested by microcode - the hardware's one event
- [CHICKEN srfi-18 egg](https://wiki.call-cc.org/eggref/5/srfi-18) - read 2026-12-07: green threads on first-class continuations, one core; blocking I/O blocks all threads
- [Clasp](https://github.com/clasp-developers/clasp) - read 2026-12-07: Common Lisp with a bytecode compiler and a native compiler to LLVM IR; mp package over pthreads
- [core.async and core.async.flow](https://clojure.github.io/core.async/flow.html) - read 2026-12-07: CSP channels and go blocks on (virtual) JVM threads; flow (alpha, 2026-04-06) holds the whole process graph as one value and can ask each process its state
- [cpus-caddr: the MIT CADR in Verilog](https://github.com/lisper/cpus-caddr) - read 2026-12-07: a CADR rewrite that boots a load band on Spartan-6 boards (Pipistrello); no PCIe version
- [Queue management and load balancing on Intel architecture](https://builders.intel.com/docs/networkbuilders/SKU-343247-001US-queue-management-and-load-balancing-on-intel-architecture.pdf) - read 2026-12-07: DLB, a hardware queue manager in recent Xeons; passing a queue entry between cores about 50 ns
- [PCIeDMA: a KiCad Artix-7 PCIe board](https://github.com/eggsampler/PCIeDMA) - read 2026-12-07: an open PCIe FPGA board with a JLCPCB 6-layer stackup, largely complete, never ordered, archived 2025-08-23
- [Erlang reference manual: Processes; kernel trace](https://www.erlang.org/doc/system/ref_man_processes.html) - read 2026-12-07: register/2, links, monitors with DOWN; trace sessions over send, receive, spawn, link, scheduling
- [Gambit manual: Threads](https://raw.githubusercontent.com/gambit/gambit/master/doc/gambit.txi) - read 2026-12-07: green threads managed by Gambit's runtime, at most one running
- [Fibers manual](https://github.com/wingo/fibers/wiki/Manual) - read 2026-12-07: CML operations (wrap-operation, choice-operation, perform-operation), channels, conditions; one scheduler per kernel thread; epoll by default
- [Janet docs: Event Loop; src/core/ev.c](https://janet-lang.org/docs/event_loop.html) - read 2026-12-07: fibers as tasks in an implicit loop on epoll, kqueue, IOCP or poll; supervisor channels get each child's status
- [jank issue 323: green threads / core.async](https://github.com/jank-lang/jank/issues/323) - read 2026-12-07: no core.async in jank yet; green threads in C++ called immature; open
- [JLCPCB 6-layer PCB and BGA assembly](https://jlcpcb.com/6-layer-pcb) - read 2026-12-07: 6-layer impedance control (+-10%), X-ray on BGA assembly, ENIG for edge connectors; no quote taken
- [LFE: Lisp Flavoured Erlang](https://lfe.io/) - read 2026-12-07: a Lisp on BEAM; the Erlang ecosystem fully reachable - processes, links, monitors
- [Lisp Machine Manual: Processes](https://unlambda.com/lmman/lmman_38.html) - read 2026-12-07: processes as stack groups; process-wait takes a predicate the scheduler keeps testing; sys:all-processes and the who-line show every process
- [LiteFury (M.2 Artix-7 XC7A100T)](https://boards.fpgadeveloper.com/boards/LiteFury) - read 2026-12-07: an M.2 PCIe Gen2 x4 FPGA board; listed at 109 USD (SpecPicks, April 2026); LiteX and LitePCIe run on it
- [LiteX cores ecosystem; LitePCIe](https://github.com/enjoy-digital/litex/wiki/Cores-Ecosystem) - read 2026-12-07: an open SoC builder; LitePCIe on Xilinx 7-series and UltraScale
- [A Hardware Accelerator for Tracing Garbage Collection](https://people.eecs.berkeley.edu/~krste/papers/maas-isca18-hwgc.pdf) - read 2026-12-07: a GC unit beside the memory controller marked 4.2x faster than an in-order CPU in 18.5% of its area - the gain comes from sitting on the chip
- [Garbage Collection in a Large Lisp System](https://bernsteinbear.com/assets/img/moon-gc.pdf) - read 2026-12-07: the 3600 examines every stored word in hardware and marks the page that received a reference to a young object - where, for the collector, not who or why
- [Understanding PCIe performance for end host networking](https://www.cl.cam.ac.uk/research/srg/netos/projects/pcie-bench/neugebauer2018understanding-slides.pdf) - read 2026-12-07: 64-byte DMA read median 547 ns (Xeon E5) to 1213 ns (E3), 99th percentile 5.7 us
- [openXC7 (NLnet)](https://nlnet.nl/project/openXC7/) - read 2026-12-07: an open toolchain for Xilinx 7-series, funded 2023-06 to 2025-04
- [Rethinking Programmed I/O](https://arxiv.org/html/2409.08141v2) - read 2026-12-07: a PCIe round trip has stayed near 1 us while bandwidth grew; reads cannot be pipelined
- [Genera (operating system)](https://en.wikipedia.org/wiki/Genera_(operating_system)) - read 2026-12-07: Portable Genera 2.0 (2021) emulates the Ivory on x86-64 and Arm64; proprietary
- [Racket Reference: Custodians](https://docs.racket-lang.org/reference/custodians.html) - read 2026-12-07: custodian-managed-list lists the threads and ports a custodian holds; custodian-shutdown-all
- [Racket Reference: Events](https://docs.racket-lang.org/reference/sync.html) - read 2026-12-07: CML-style first-class events - sync, choice-evt, wrap-evt, handle-evt, nack-guard-evt
- [rktio, Racket's I/O layer](https://github.com/racket/racket/tree/master/racket/src/rktio) - read 2026-12-07: the scheduler waits on epoll or kqueue, else poll or select
- [The Reduceron reconfigured and re-evaluated](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/9818E081664ADAFE9F61F1AEDAD0B043/S0956796812000214a.pdf/the-reduceron-reconfigured-and-re-evaluated.pdf) - read 2026-12-07: graph reduction on a Virtex-5 at 96 MHz averaged 4.1x slower than GHC -O2 over 16 programs; the project ran 2008-2010
- [SBCL User Manual](https://www.sbcl.org/manual/index.html) - read 2026-12-07: native threads; serve-event loop for non-blocking I/O; compile-file :trace-file prints IR1, IR2 and the assembly
- [Steel docs: async and threads](https://github.com/mattwparas/steel/blob/master/docs/src/patterns/async.md) - read 2026-12-07: Rust async fns registered as futures awaited on a host tokio runtime; no async run of its own; native threads and channels
- [Concurrency Oriented Programming in Termite Scheme](https://www.cs.tufts.edu/~nr/cs257/archive/marc-feeley/09-germain.pdf) - read 2026-12-07: Erlang-style processes, links and supervisors on Gambit; now in Gambit's lib/termite
- [Transputer](https://en.wikipedia.org/wiki/Transputer) - read 2026-12-07: scheduler and link channels in hardware, occam channels as virtual links (secondary source)
- [Sapphire Rapids C0.x idle states (UMWAIT) patch series](https://lore.kernel.org/all/20230310122110.895093-1-dedekind1@gmail.com/T/) - read 2026-12-07: UMWAIT's light sleep wakes in about 0.2-1 us, measured with wult
- [Lisp machine](https://en.wikipedia.org/wiki/Lisp_machine) - read 2026-12-03: extra word bits held type tags checked in hardware and the whole operating system was written in Lisp; cheaper PCs ran Lisp faster without special hardware and most makers were gone by the early 1990s.
- [XC7A100T-2FGG484C at Avnet](https://www.avnet.com/americas/product/amd/xc7a100t-2fgg484c/evolve-5755245) - read 2026-12-07: 197 USD for the FPGA alone, commercial grade
- [XMOS programming model](https://xmos.com/documentation/XM-014363-PC/html/prog-guide/quick-start/prog-model.html) - read 2026-12-07: channels, ports and timers raise events that wake hardware threads; select waits on several (vendor material)

</details>

