Survey of the Lisps' event models, read-only, 2026-12-07, by a researcher for event-lisps-and-layers: which Lisp is
event-based, how deep it goes, whether it can see its actors, and what it rests on. Sources were read 2026-12-07;
"unverified" marks what was said from memory. The rows are in `tad q row --id ID` (table lisp_stacks).

## Finding

No living Lisp is event-based below its runtime. Every one stops at its own scheduler or a borrowed one (BEAM, JVM,
Lua, Python, tokio), and at the bottom there is an epoll/kqueue/libuv loop or plain OS threads. The Lisp Machines
went deepest, and only part of the way: the CADR had a sequence-break bit the microcode tests (AI Memo 528); the
3600 checked every stored word in hardware and marked the page that received a reference to a young object (Moon
1984) - where, for the collector, not who or why. Their scheduler was Lisp code that kept testing each waiting
process's predicate (Lisp Machine Manual): a waiter found by asking, not told.

The stacks that took events into hardware are not Lisps: occam on the Transputer (scheduler and channel links in
hardware) and XMOS xC (channels, ports and timers raise events that wake hardware threads).

Against the two tests of event-based-model:
- a change told with who, when and why: no Lisp records why; BEAM's tracing (LFE) and supervisor channels (Janet,
  Termite, core.async.flow) tell about a process's life, not about a change to data;
- sharing chosen from a view of all actors: core.async.flow comes nearest (the whole graph as one value); Pony
  decides sharing without locks, at compile time from types.

The cleanest event vocabulary in Lisp is Concurrent ML (Reppy): Racket's events and Guile Fibers' operations,
first-class and composable, with a negative acknowledgement when a choice loses - a rendezvous, not a told change.

## Per Lisp (condensed)

| Lisp | Model | Sees its actors | Bottom |
|---|---|---|---|
| Racket | CML events (sync, choice-evt, nack-guard-evt), green threads, custodians | partly: custodian-managed-list | own scheduler over rktio: epoll/kqueue, else poll |
| Guile Fibers | CML operations, channels, conditions | not found | a scheduler per kernel thread, epoll |
| CHICKEN | SRFI-18 green threads on continuations | thread-state only | own scheduler, one core; blocking I/O blocks all |
| Gambit + Termite | green threads; Termite: Erlang-style processes, links, supervisors | Termite: links, supervisors | own scheduler, one OS thread |
| LFE, Clojerl | BEAM processes | yes, as BEAM: registry, links, monitors, trace | BEAM |
| Clojure | core.async CSP; flow (alpha 2026-04-06) | flow: the graph as one value | JVM (virtual) threads |
| jank | none yet (issue 323 open) | not known yet | C++ |
| SBCL, Clasp, ECL | native threads; SBCL serve-event | thread list (unverified) | OS threads |
| Carp | none in the language guide | - | C, OS threads by FFI |
| Steel | Rust futures awaited on the host's tokio; native threads, channels | no | tokio, OS threads |
| Janet | fibers in an implicit loop; channels; supervisor channels | partly | epoll/kqueue/IOCP/poll |
| Fennel, Hy, Kawa | Lua coroutines; Python asyncio; JVM threads (unverified) | no | the host's |
| Lisp Machines | stack groups; process-wait predicates polled | yes: all-processes, who-line | sequence-break bit in hardware; 3600 store checks |

## Not known yet

Whether any Lisp records why with a change; whether Genera's patch registry recorded who; whether CADR stack-group
switching was microcoded; jank's plan for core.async beyond issue 323; whether Clojerl is still active.

## Sources

racket-events, racket-custodians, racket-rktio, guile-fibers-manual, chicken-srfi-18, gambit-manual,
termite-scheme-2006, lfe-home, erlang-processes, core-async-flow, jank-issue-323, sbcl-manual, clasp-repo,
steel-async, janet-event-loop, lisp-machine-manual-processes, cadr-memo-528, moon-gc-1984, xmos-prog-model,
transputer (each in tad q row --id ID, with its URL and what was taken).
