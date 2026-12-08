# The event-based model

**The question.** When a program changes something others depend on - a file, a database record, a piece of shared memory - should everyone affected be told, with who changed it, when and why, instead of finding out afterwards behind locks that say nothing? And who decides how several programs share one thing: one of them, by claiming it, or all of them together, seen at once? The author also asked whether Rust's borrow checker is that same idea inside one program. He said his knowledge is shallow, so every claim of his was tested and corrected where it was wrong.

**The answer.** Changes are mostly told today - 29 of 40 mechanisms tell - but who made a change is lost by most and why by nearly all; only the one who writes can say why. And how programs share a state should not be one program's claim ('it is mine, wait'). See every program acting on it, with what each needs, and choose each one's way: one that needs speed does not wait at all and reads a snapshot, one subscribes and is told each change, one gets a hold window for a set time. Where two must write the same thing, one writes at a time - but chosen, for a term, and the others know when. Everyone follows one protocol, and the system enforces it. That works fully on one machine we control; across a network, known limits apply. The borrow checker is a compile-time proof, not an event model.

**What comes next.** First, see who acts on a state now: who has a file open, locked, watched or mapped - asked of what the kernel already keeps; its test is written and fails today. Then each program declares how it acts on what it needs (reads or writes, how often, how fresh, how long it can wait), so every actor on a state is seen before anything runs. Then each actor's way is chosen from that view and checked against what runs; changes are told by whoever writes them, with who, when and why; and the kernel's watchers catch anything that goes around. Open: whether our own single owners - one owner per fact, one keeper per device - are the workaround the author means.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q event-based-model`, 2026-12-08) - 40 ways a change reaches others, 7 findings, 86 sources each read on the day it names, and read-only counts on the author's desktop. It builds on [a program's surface](a-programs-surface.md) (doors), [Koyaanisqatsi](idea-koyaanisqatsi.md) (state and action, sending by default, the missing contract at a seam), [no one-offs](there-is-no-one-offs.md) (killing a process is one) and [the tree of needs](the-tree-of-needs.md), where sharing state is now a need of its own.*

## 1. A change discovered after, and a change told

Above, how a shared file changes on Linux today. Below, as decided here: every actor on the state is seen, each one's way was chosen from that view, and whoever writes tells.

```mermaid
sequenceDiagram
    autonumber
    participant W as Program A (writes)
    participant K as Kernel (the file)
    participant R as Program B (depends on it)
    participant V as The state's protocol (chosen from the view of all)
    rect rgb(254, 226, 226)
    Note over W,R: today - discovered after
    W->>K: write(fd, bytes)
    K-->>R: inotify: IN_MODIFY, a name - no who, no when, no why
    Note over R: queue full? IN_Q_OVERFLOW - rescan everything
    R->>K: read the whole file again, compare, guess what changed
    W->>K: mmap write - nobody is told at all
    end
    rect rgb(220, 252, 231)
    Note over W,V: decided - every actor seen, each way chosen, the writer tells
    Note over V: A writes in a hold window until 20:05, B subscribes, C reads a snapshot and never waits
    W->>V: change "rename-key", why: "migrating to v2"
    V->>V: change row: who = A, when = change 812 at 20:03, why = migrating to v2
    V-->>R: changed: rename-key, by A, change 812, migrating to v2
    Note over R,V: fell behind? told it missed changes 790 to 811, asks for them
    end
```

*What to see: the kernel does tell B - but only a kind of change and a name, and when its queue fills, or the write is a mapping, B is back to finding out after. Below, nobody owns the state: A's hold window was chosen from the view of A, B and C, and ends; the writer can say who, when and why because it made the change - no one watching from outside can recover why.*

## 2. The author's claims, tested

He said his knowledge here is shallow and asked for every claim to be tested and corrected plainly. Each claim, as read from his words, beside what the research found.

| # | The claim | What was found | Row |
|---:|---|---|---|
| 1 | Hardware supports an event model at a low level: propagated calls and subscribers, not loops and clocks. | Hardware does tell - an interrupt is a memory write, a core can sleep until a store, coherence invalidates copies - but on clocks, polls at volume, and never says why | `hardware-tells-on-clocks-2026-12-07` |
| 2 | A change to machine state is ignored as information and investigated after, instead of everyone affected being told. | Of 40 ways a change reaches others, 29 tell; who is carried by 13, why by 6 - each time stated by the writer, never recovered by an observer; all three only in event logs | `changes-told-who-why-lost-2026-12-07` |
| 3 | Rust's borrow checker is a local application of the event model, turned inside out. | The borrow checker is a static exclusion proof, not an event model: one writer or many readers proved before running, so no one need be told; the event-shaped part is Tree Borrows, a spec | `borrow-checker-is-a-proof-2026-12-07` |
| 4 | The OS offers locks that say nothing of who reads or writes, when or why: deadlocks, stalls, "file in use". | No lock records why it was taken, few when; who is often kept (/proc/locks, Restart Manager, xmin) but rarely shown; 'file in use' is Windows share modes; here 77 locks, 0 waiting | `locks-know-who-never-why-2026-12-07` |
| 5 | Kernel developers guess sharing defaults that fit no one; developers are excused from it and wrap the mess in containers. | Each kernel picks a sharing default - Windows refuses, Linux advises - and neither fits all; but the one contract that would replace them stalled on breadth: a missing contract, not only who decides | `the-split-at-sharing-2026-12-07` |
| 6 | The need is one - shared state acted on in order; with one sharing system nobody bypasses, no locks are needed. | One owner per shared state, changes through it in order, moves the lock inside one place where it has a name; our keeper and practice 47 measure it - but owners are asked, not told | `one-owner-moves-the-lock-2026-12-07` |
| 7 | Ownership itself is a workaround for not seeing the whole: with every actor visible, their sharing is chosen by consensus, not by one owner's ultimatum. | Seeing every actor lets each one's way of sharing be chosen - none, subscribe, a hold window - but where writes conflict one writes at a time: chosen and bounded, not owned; all follow one protocol | `sharing-chosen-from-all-2026-12-07` |

## 3. 40 ways a change reaches others, and what each carries

**Told** - those affected are sent the change; **asked** - they must poll or read a log after; **none** - the conflict is prevented, so nobody needs telling. Who, when, why: ✅ carried, ◐ partly, ✖ discarded. **Before** - what those affected can do before the change lands: refuse it (veto), receive it in a shared order (order), or nothing.

*Counted:* 29 tell, 6 must be asked, 5 prevent the conflict. Who is carried by 13, when by 11, why by 6 - and all three by 3: CRDTs (Automerge), Event sourcing and CQRS, Git history (as this base keeps it).

| Way | Layer | Tells | Who | When | Why | Before | What it carries | What escapes it |
|---|---|---|:-:|:-:|:-:|---|---|---|
| Cache coherence (MESI and kin) | hardware | told | ◐ | ✖ | ✖ | order | an invalidation to every other copy; the line's state or a directory names the owner and sharers, never the program or instruction | nothing escapes it within one coherence domain; the cost is contention - false sharing reloads a line over and over |
| Clockless and neuromorphic circuits | hardware | told | ✖ | ✖ | ✖ | order | a request and acknowledge handshake per transfer, or a spike; no global clock within the circuit | rare: the tools and schools assume clocks; even Loihi keeps synchronized time steps by barrier messages |
| Doorbell and completion queue (NVMe, virtio) | hardware | both | ✖ | ◐ | ✖ | order | a write tells the device; a completion entry with a flipping phase bit (order, not time) tells the host, by interrupt or by being polled | either side may suppress the other's notifications; fast paths (SPDK, io_uring IOPOLL) poll instead |
| MONITOR/MWAIT, UMWAIT, ARM WFE | hardware | told | ✖ | ✖ | ✖ | none | only that the range was written: the waiting core wakes and must read what changed | one range per waiter; wakes also on interrupts; a lost wake-up on arm64 reported in 2026, not known yet if settled |
| MSI/MSI-X interrupt | hardware | told | ◐ | ✖ | ✖ | none | the vector says which device and queue; the PCIe requester id (bus/device/function) travels in the write; no time, no reason | masked or coalesced under load; at high rates the kernel switches to polling (NAPI) to escape receive livelock |
| eBPF tracing (opensnoop, filetop) | kernel | told | ✅ | ✅ | ✖ | none | pid, command, uid and a nanosecond time for each call; the flags and mode, never a reason | what is not on the hooked path (io_uring when only system calls are hooked); buffers can lose events |
| epoll | kernel | told | ✖ | ✖ | ✖ | none | only that the descriptor is ready: readiness, not a change of state | not a change channel at all |
| fanotify | kernel | told | ◐ | ✖ | ◐ | veto | the pid, tid or a pidfd of the process - to a privileged listener only; an event mask and, for pre-access, the byte range; no uid, no time | mmap writes and network filesystems; access through a bind mount escapes a mount mark; a full queue drops (FAN_Q_OVERFLOW) |
| Fuchsia handle signals and ports | kernel | told | ✖ | ◐ | ◐ | none | trigger, observed signals and count, optionally a timestamp; nothing of who caused it | edge mode can miss a transition before the wait is armed |
| Futex and the mutexes built on it | kernel | told | ◐ | ✖ | ✖ | none | a waiter is woken; only a priority-inheritance futex keeps the owner's thread id in the word; an uncontended one leaves no trace in the kernel | a deadlock is invisible to the OS |
| inotify | kernel | told | ✖ | ✖ | ◐ | none | an event kind bit and a name; a cookie pairs the two halves of a rename; nothing of the process or user, so a program cannot tell its own change from another's | mmap writes, network filesystems, /proc and /sys; a full queue drops events (IN_Q_OVERFLOW) and the remedy is to rescan |
| io_uring | kernel | both | ✖ | ✖ | ◐ | order | the program's own cookie (user_data) handed back; nothing of anyone else's change | its operations pass around monitors that hook system calls; completions may come out of order unless linked |
| Kernel lockdep | kernel | told | ◐ | ◐ | ✖ | order | which lock class is taken while holding which - the order of taking, so a possible deadlock is reported before it happens | a debug build only; checked once per lock chain, too slow to keep every event |
| Linux audit | kernel | told | ✅ | ✅ | ◐ | order | uid, auid (the login), pid, exe, comm, session; host, time and serial name one event; the only why is the key an admin wrote on the rule | inactive on the author's desktop (measures-cachyos.txt); whether it sees io_uring is not known yet |
| Linux file locks (flock, POSIX, OFD) | kernel | asked | ◐ | ✖ | ✖ | none | /proc/locks and lslocks give the holder's pid and command (OFD locks pid -1) and who waits; nothing of since when or why | advisory: a program that does not ask ignores it; mandatory locking was removed in 5.15 |
| Linux watch_queue | kernel | told | ✖ | ✖ | ◐ | order | a typed notice through a pipe: which object and what kind of change | few sources use it; whether mount notices landed is not known yet |
| macOS Endpoint Security | kernel | told | ✅ | ✅ | ◐ | veto | the process (pid, euid, signing id), thread, time and a global sequence number; the event type | for security clients with an entitlement, not for programs that share a file |
| OS transactions (TxOS, Windows TxF) | kernel | both | ✖ | ◐ | ◐ | order | changes published to the rest of the system at commit, together | TxOS covered 150 of 303 calls and stayed a prototype; TxF deprecated for its complexity |
| Plan 9 9P | kernel | asked | ✖ | ◐ | ✖ | none | a qid version typically raised on each change; a server may answer a read only when something happens | no watch message in the protocol |
| RCU | kernel | none | ✖ | ◐ | ✖ | order | nothing: readers never block, writers publish a new version and wait a grace period before freeing the old | writers still lock among themselves |
| seL4 notifications | kernel | told | ◐ | ✖ | ✖ | none | the OR of the senders' badges: who, if each sender was given its own bit | repeated signals collapse into one bit; no count, no time |
| Singularity channel contracts | kernel | told | ✅ | ◐ | ✅ | order | messages are the only way processes share; ownership of a message moves with it; each channel's contract (the protocol) is checked at compile time | a research OS; every program in Sing# |
| Whole-system provenance (PASS, CamFlow) | kernel | asked | ✅ | ✅ | ✖ | none | a graph of which process, from which inputs, made each file | history to ask later, nobody told; why needs provenance-aware programs; out of tree |
| Windows ReadDirectoryChangesW | kernel | told | ✖ | ✖ | ◐ | none | an action and a name | on overflow the whole buffer is discarded and the directory must be rescanned |
| Windows share modes ('file is in use') | kernel | none | ✖ | ✖ | ✖ | veto | a refusal (ERROR_SHARING_VIOLATION) to everyone after the first opener; the refusal names no holder | the person refused is not told who holds it nor until when |
| Windows USN change journal | kernel | asked | ✖ | ✅ | ◐ | order | a UTC time and reason bits gathered since the file was opened; SourceInfo the writer may set; no process or user | read after, from a position: it is a log, not a notice |
| D-Bus signals | service | told | ✅ | ✖ | ✅ | none | the sender's unique name, set by the bus so it cannot be forged; the signal's name and arguments are the sender's why | only what a service declares; a change made around the service is not announced |
| macOS FSEvents | service | told | ✖ | ◐ | ◐ | order | that something in a directory changed, with flags and an ordered event id that can be replayed | not what or who; dropped events mean rescan |
| Windows Restart Manager | service | asked | ✅ | ◐ | ✖ | none | each holder's pid, process start time, app name and whether it can be restarted; no why, no since-when | built for installers; rarely shown to the person who met 'file in use' |
| PostgreSQL LISTEN/NOTIFY | database | told | ◐ | ◐ | ✅ | order | the sending backend's pid and a payload; delivered only if the transaction commits, in commit order | no role, no time; a full queue fails the commit |
| PostgreSQL logical replication | database | told | ◐ | ✅ | ◐ | order | xid, LSN and commit timestamp; rows grouped by their transaction; an origin name | no role or client of the change |
| PostgreSQL MVCC | database | none | ◐ | ◐ | ✖ | order | xmin and xmax: the transactions that made and ended each version - who as a transaction, and order | conflicts end in a serialization failure and the program retries |
| Erlang processes, links and monitors | language | told | ◐ | ✖ | ◐ | order | a message carries its sender only if the sender puts it in; a monitor's DOWN carries the pid and the reason of a death | order holds per pair only; an earlier signal may be lost |
| Pony reference capabilities | language | none | ✅ | ✖ | ✖ | veto | only immutable or isolated values cross between actors: a shared mutable change cannot be written | inside one language |
| Rust's borrow checker | language | none | ✅ | ✅ | ✖ | veto | nothing at run time: before the program runs it proves one writer or many readers per place, so no one needs telling; the loans (who, from which point to which) exist only in the compiler | stops at the process: files, shared mappings and other processes (memmap2 is unsafe); deadlocks are safe Rust |
| Software transactional memory | language | both | ✖ | ◐ | ✖ | order | retry blocks until a variable read changes; conflicts abort and re-run | hardware TM was withdrawn (TSX, POWER10) |
| Tree Borrows (Rust's aliasing model, in Miri) | language | told | ✅ | ✅ | ✖ | veto | every access informs every reference, each a state machine over local and foreign reads and writes | a specification run by a checker; shipped programs carry none of it |
| CRDTs (Automerge) | model | both | ✅ | ✅ | ✅ | order | each change holds actor, sequence, time, an optional message and its dependencies | only data types designed to merge |
| Event sourcing and CQRS | model | told | ✅ | ✅ | ✅ | order | each change is an event named by its intent, stored in order; state is read from the events - who and when if the application records them | only the writes that go through the application |
| Git history (as this base keeps it) | model | asked | ✅ | ✅ | ✅ | order | author, committer, time and message on every commit; in this base also Landed-by: 32 of 33 commits on main (our-own-case.md) | nobody is told: others fetch |

*What to see: the ticks for why gather at the bottom, where a writer states it - a signal's name, a payload, an event, a commit message. No row that watches from outside carries why.*

Ask: `tad q change-channels` (`--layer kernel`, `--tells asked`)

## 4. Locks, beside every actor seen

```mermaid
flowchart LR
    subgraph today["Locks between parties"]
        direction TB
        a1(["program A"]) -->|"flock(LOCK_EX)"| f1[("shared file")]:::bad
        b1(["program B"]) -.->|"blocked, or<br/>file in use - by whom? since when? why?"| f1
        c1(["program C ignores the lock<br/>(Linux locks are advisory)"]) -.->|"writes anyway"| f1
        p1(["the person"]) -.->|"kills a process:<br/>a one-off"| a1
    end
    subgraph seen["Every actor seen, each one's way chosen"]
        direction TB
        v2["the view of all actors on the state<br/>declared needs + who acts on it now"]:::good
        a2(["program A: writes"]) -->|"hold window, until 20:05"| s2[("the state")]:::good
        b2(["program B: follows it"]) -->|"subscribes: told who, when, why"| s2
        c2(["program C: needs speed"]) -->|"reads a snapshot, never waits"| s2
        v2 -.->|"chooses each way"| a2 & b2 & c2
        p2(["the person"]) -->|"who acts on it, how, until when?"| v2
        x2(["a write outside the choice"]) -.->|"refused, or seen by fanotify<br/>with who"| s2
    end
    classDef good fill:#dcfce7,stroke:#15803d,color:#111827
    classDef some fill:#fef9c3,stroke:#a16207,color:#111827
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef none fill:#f3f4f6,stroke:#9ca3af,color:#6b7280,stroke-dasharray:4 3
```

*What to see: on the right nobody claims the state. A single writer remains where writes conflict - A, in its window - but chosen from the view of all, bounded in time, and known to the others; the rest do not wait. On the author's desktop today: 77 file locks, each named by lslocks with its holder, none waiting; 10670 files held open, 679 for writing, none of which tells anyone of its writes (measures-cachyos.txt).*

## 5. What was found

1. **The borrow checker is a static exclusion proof, not an event model: one writer or many readers proved before running, so no one need be told; the event-shaped part is Tree Borrows, a spec**
2. **Of 40 ways a change reaches others, 29 tell; who is carried by 13, why by 6 - each time stated by the writer, never recovered by an observer; all three only in event logs**
3. **Hardware does tell - an interrupt is a memory write, a core can sleep until a store, coherence invalidates copies - but on clocks, polls at volume, and never says why**
4. **No lock records why it was taken, few when; who is often kept (/proc/locks, Restart Manager, xmin) but rarely shown; 'file in use' is Windows share modes; here 77 locks, 0 waiting**
5. **One owner per shared state, changes through it in order, moves the lock inside one place where it has a name; our keeper and practice 47 measure it - but owners are asked, not told**
6. **Seeing every actor lets each one's way of sharing be chosen - none, subscribe, a hold window - but where writes conflict one writes at a time: chosen and bounded, not owned; all follow one protocol**
7. **Each kernel picks a sharing default - Windows refuses, Linux advises - and neither fits all; but the one contract that would replace them stalled on breadth: a missing contract, not only who decides**

<details><summary>The borrow checker is a static exclusion proof, not an event model: one writer or many readers proved before running, so no one need be told; the event-shaped part is Tree Borrows, a spec</summary>

*Asked:* The author's claim 3: Rust's borrow checker is a local application of the event model, turned inside out; it works, but the state Rust runs in is left to the OS.

Right in substance, wrong in name. What holds: the borrow checker enforces one writer or many readers for each place (aliasing XOR mutation); a loan behaves like a subscription that a write invalidates - since NLL (RFC 2094) a lifetime is a set of points in the control-flow graph, and in Polonius a region is a set of loans and an error is a point that invalidates a loan still live (Matsakis 2018); RustBelt (2018) proves safe Rust sound. And it stops at the process: mapping a file is unsafe because another process may change it (memmap2), deadlocks are safe Rust (the Nomicon), a Mutex cannot say who holds it.

What is wrong: it is not an event model, and nothing is turned inside out. It is a proof made once, at compile time; the compiled program carries no loans and tells no one, because the proof made telling unnecessary. The event-shaped model exists, but as the specification: Tree Borrows (PLDI 2025) 'informs' every reference of every access, each reference a state machine over local and foreign reads and writes - run in Miri to judge unsafe code, never in shipped programs. The closest kin in hardware is cache coherence, whose invariant is the same single writer, many readers; DRust (2024) builds distributed shared memory on Rust ownership and drops explicit invalidation. No paper maps &mut and & onto MESI states line for line: folklore.

The better words: a static exclusion proof (aliasing XOR mutation, ownership). Its run-time twin across parties is ownership passed with a message - Singularity's exchange heap and channel contracts (2006), session types - which is the form one can carry across processes.

*Material:* [research/event-based-model/2026-12-07/](../../research/event-based-model/2026-12-07/)

Ask: `tad q row --id borrow-checker-is-a-proof-2026-12-07`

</details>

<details><summary>Of 40 ways a change reaches others, 29 tell; who is carried by 13, why by 6 - each time stated by the writer, never recovered by an observer; all three only in event logs</summary>

*Asked:* The author's claim 2: a change to machine state (a file, a record, a memory region) is ignored as information and investigated after, instead of everyone affected being told. Which systems tell, and which carry who, when and why?

40 ways surveyed, from hardware to models (table change_channels, tad q change-channels). The claim needs a correction: changes are mostly not ignored - 29 of 40 tell those who subscribe (inotify, fanotify, FSEvents, ReadDirectoryChangesW, D-Bus signals, LISTEN/NOTIFY, logical replication, Endpoint Security, Fuchsia ports), 6 must be asked (file locks, USN journal, 9P, Restart Manager, provenance graphs, git), 5 prevent the conflict so nobody needs telling (Rust's borrow checker, Pony, RCU, MVCC, Windows share modes, which refuse).

What holds is the sharper half: what is thrown away is who and why. Who is carried by 13 of 40, and on Linux the common file watchers give it to nobody (inotify) or only to a privileged listener (fanotify's pid); when by 11; why by 6 - D-Bus signal names, NOTIFY payloads, Singularity's contracts, event sourcing, Automerge's change message, git's commit message - and in every one the writer states it. No observer recovers why afterwards: PASS (2006) recorded provenance at 1.65% overhead and still said a complete answer needs provenance-aware applications. Only 3 carry all three, all logs a writer keeps: event sourcing, CRDTs (Automerge), git.

And what tells still drops: every queue overflows (IN_Q_OVERFLOW, FAN_Q_OVERFLOW, a discarded buffer, MustScanSubDirs, lost eBPF events) and the documented remedy each time is to rescan - discovering after. mmap writes, network filesystems and io_uring pass around the watchers or system-call monitors. Whole-system attempts stalled on breadth: TxOS covered 150 of 303 calls, TxF was deprecated for complexity, WinFS never shipped.

On this desktop: 64 inotify instances with 192 watches among the user's processes, 0 fanotify, audit inactive (measures-cachyos.txt).

*Material:* [research/event-based-model/2026-12-07/](../../research/event-based-model/2026-12-07/)

Ask: `tad q row --id changes-told-who-why-lost-2026-12-07`

</details>

<details><summary>Hardware does tell - an interrupt is a memory write, a core can sleep until a store, coherence invalidates copies - but on clocks, polls at volume, and never says why</summary>

*Asked:* The author's claim 1: modern hardware supports an event model at a low level - propagated calls and subscribers, not loops and clocks. What is true?

Half right. What holds: an MSI interrupt is a write from the device to an address (MSI-X up to 2048 per device); MONITOR/MWAIT (and UMWAIT from user space, ARM WFE) put a core to sleep until a store to one address range - literally subscribing to a memory write; virtio and NVMe tell a device with a doorbell write and are told back by a completion entry; cache coherence (MESI, 1984) tells every other cache that a line changed by invalidating its copy; clockless circuits shipped (Sutherland's micropipelines 1989, Caltech 1989, ARM996HS at about 35% of the clocked core's power, Fulcrum's switches) and neuromorphic chips (Loihi, TrueNorth) are event-driven; every out-of-order core fires an instruction when its operands arrive (Tomasulo 1967).

What is wrong: 'not on clocks' - almost all logic is clocked, because the tools and schools assume it (Sutherland 2012), even Loihi advances synchronized time steps, and the common compromise is clocked islands talking asynchronously (GALS). At high rates being told loses to asking: interrupt-only kernels fall into receive livelock (Mogul 1996), so Linux NAPI masks interrupts and polls, and io_uring IOPOLL and SPDK busy-poll. Being told costs: false sharing reloads a line over and over. Dataflow machines lost on matching cost and locality; hardware transactional memory was withdrawn (TSX off by default, POWER10 removed it). Clocks stay where time is the point: a tick on one CPU at least (NO_HZ), DRAM refresh.

Who, when, why: who only as a bus address (the PCIe requester id) or a line's owner state; no hardware event carries a time; none carries a why. On this machine: NO_HZ_FULL=y, HZ=1000, 30 of 53 interrupt lines are MSI, NVMe poll queues 0, busy_poll 0, the CPU has monitor (measures-cachyos.txt).

So: hardware tells where receiving is cheap and asks where volume is high - the same rule the base already decided for sending (2026-12-07-state-and-action-the-floor-sending-the-default). Who and why are software's to add.

*Material:* [research/event-based-model/2026-12-07/](../../research/event-based-model/2026-12-07/)

Ask: `tad q row --id hardware-tells-on-clocks-2026-12-07`

</details>

<details><summary>No lock records why it was taken, few when; who is often kept (/proc/locks, Restart Manager, xmin) but rarely shown; 'file in use' is Windows share modes; here 77 locks, 0 waiting</summary>

*Asked:* The author's claim 4: the OS offers locks that say nothing of who reads or writes, when or why, causing deadlocks, stalls and 'file in use' with nothing the user can do. And what replaced locks where they were replaced?

Locks exist for mutual exclusion (Dijkstra, EWD123, with the 'deadly embrace'); their costs are named: deadlock needs four conditions (Coffman 1971), convoys (1979), priority inversion (Mars Pathfinder 1997, inheritance off by default).

Who, when, why: no lock anywhere records why. When is kept only as a holder's process start time (Windows Restart Manager). Who is kept more than the claim says: /proc/locks and lslocks give each holder's pid and the waiters; a priority-inheritance futex keeps its owner's thread id; Restart Manager's RmGetList names every process holding a file; kernel lockdep keeps the order locks are taken in and reports a deadlock before it happens, in debug builds only. So the corrected claim: who is often known and rarely shown to the person who needs it; why is never kept.

'File is in use' is Windows: a file opened with share mode 0 refuses every later open (ERROR_SHARING_VIOLATION) without naming the holder, though Restart Manager could. Linux locks are advisory - mandatory locking was removed in 5.15 - and a file unlinked while open lives on, so Linux rarely refuses; the program that ignores a lock is the risk there.

Measured on the author's desktop (measures-cachyos.txt, read-only): 77 file locks (61 POSIX, 16 flock), every one named by lslocks with its holder, 31 on SQLite files; 0 processes waiting on a lock; 0 in uninterruptible sleep; 10670 regular files held open by the user's processes, 679 of them for writing - none of which tells anyone of its writes.

What replaced locks moved them, not removed them: RCU readers never block but writers still lock among themselves; MVCC keeps who as transaction ids (xmin, xmax) and makes writers retry on conflict (40001); STM aborts and re-runs; CRDTs converge without coordination only for types designed to merge; Go moves ownership by convention and still advises a mutex in places; lock-free structures rest on compare-and-swap (Herlihy 1991), coordination done in hardware.

*Material:* [research/event-based-model/2026-12-07/](../../research/event-based-model/2026-12-07/)

Ask: `tad q row --id locks-know-who-never-why-2026-12-07`

</details>

<details><summary>One owner per shared state, changes through it in order, moves the lock inside one place where it has a name; our keeper and practice 47 measure it - but owners are asked, not told</summary>

*Asked:* The author's claim 6: the need is one - shared state acted on in order; with one sharing system nobody bypasses, no locks are needed. Does it hold, and does our own work show it?

It holds in part. Where one owner holds a state and every change goes through it in order - an actor (Hewitt 1973, Erlang), Pony's isolated values, Singularity's channels with ownership moved in the message - there is no lock between parties, and the owner can tell others with who and why because it made the change. But the lock does not vanish: the owner's mailbox serialises, which is a lock with a queue and a name; RCU writers, MVCC retries and STM aborts show coordination remains wherever two act on one thing. Corrected: no lock between parties; one place that orders, which can be named, shown and asked.

Our own work measures it (our-own-case.md). Practice 47 - one owner per fact, others ask it - and the keeper role - the only session that changes a shared resource, serving its queue under a lease, enforced by a guard hook - are the actor model applied to agents: across many sessions on one device and one base there is no lock between sessions, a lease names who holds the queue and until when, and nothing bypasses it. Our records as a log: 32 of 33 commits on main carry Landed-by, with time and a message saying why; 12 of 24 decisions are changed only by later decisions (1 superseded, 11 amended) - event sourcing for decisions; 35 turns are appended, 20 linked to the one before. Where we are weaker: an owner's change is not told to those who depend on it - they ask again, and git, which carries who, when and why on every change, is fetched, not pushed; backlog rows are replaced in place (8 earlier versions gone but in git).

*Material:* [research/event-based-model/2026-12-07/](../../research/event-based-model/2026-12-07/)

Ask: `tad q row --id one-owner-moves-the-lock-2026-12-07`

</details>

<details><summary>Seeing every actor lets each one's way of sharing be chosen - none, subscribe, a hold window - but where writes conflict one writes at a time: chosen and bounded, not owned; all follow one protocol</summary>

*Asked:* The author's turn 2026-12-07-202032: ownership (actors, one owner, passing ownership) is itself a workaround for not seeing the whole; with every actor on a state visible, at design time and running, their way of sharing is chosen by consensus among all - no dependence for one that needs speed, a subscription for another, a hold window for a third - no ultimatum by one of many. Does it hold?

Mostly it holds, with one correction and one condition.

What holds: seeing every participant is a known way to correctness. A choreography - one description of all participants' interactions, projected to each - is deadlock-free by construction (Carbone and Montesi 2013; HasChor, Choral). Agreeing first removes contention: Calvin orders every transaction before any lock and needs no distributed commit. The modes he names exist and are chosen per actor today: no dependence (RCU readers use no synchronisation), a subscription, a hold window (a lease: write control for a term, Gray and Cheriton 1989). And the whole view shows where no coordination is needed at all: monotonic programs need none (CALM, 2020); 10 of TPC-C's 12 invariants need none, run 25 times faster (Bailis 2015). In a closed world it is certified practice: schedulability with every task known (Liu and Layland 1973), the priority ceiling protocol, the time-triggered architecture.

The correction: where two actors' writes conflict, every system that sees everything still has one writer at a time - one owner of a cache block at any moment, moving on demand; one mutable reference in Rust; Calvin's exclusive locks in the agreed order; one Raft leader per term. Seeing the whole changes who chooses the writer and for how long; it does not remove the single writer. So the author is right against an owner fixed in advance and for good by one party - that is a workaround, and it is the ultimatum he names - and wrong that a single writer disappears: it becomes an outcome of the choice, bounded to a block, a term or a lease, and chosen again.

Ownership also has reasons other than not seeing: local reasoning keeps proofs small though the whole is visible (O'Hearn, Reynolds, Yang 2001), failure isolation (Armstrong 2003), authority against untrusted parts (Miller 2006), and code that arrives later (an analysis cannot assume it saw the whole program).

The condition: the choice needs a protocol every actor follows - Raft, coherence, the priority ceiling, the time-triggered guardian that cuts off a node sending outside its slot. That protocol is the 'one sharing system nobody bypasses' he asked for. It holds fully in a closed world: one host we control, where the kernel sees every process and knows when one dies, so FLP's premise fails there. Across machines FLP (consensus may not terminate), CAP and Byzantine faults bound it; and roles must be known in advance - choreographies handle failures and newcomers poorly (Scalas and Yoshida 2019; Graversen et al.).

*Material:* [research/event-based-model/2026-12-07/](../../research/event-based-model/2026-12-07/)

Ask: `tad q row --id sharing-chosen-from-all-2026-12-07`

</details>

<details><summary>Each kernel picks a sharing default - Windows refuses, Linux advises - and neither fits all; but the one contract that would replace them stalled on breadth: a missing contract, not only who decides</summary>

*Asked:* The author's claim 5: kernel developers guess default sharing policies that cannot fit everyone; developers are excused from 'low level stuff', write unstable software and work around it with containers.

The first half holds: the default is chosen per kernel and differs. Windows opens with share modes that refuse later openers ('file is in use'); Linux makes locks advisory - a program that does not ask ignores them - removed mandatory locking in 5.15, and lets a file unlinked while open live on. Neither fits every program: refusing stalls the person, advising trusts every program to ask.

But the evidence does not point only at who decides. Each attempt to give one contract for sharing across the whole system stalled on breadth: TxOS made system calls transactional and covered 150 of 303; Windows' TxF shipped and was deprecated for its complexity; PASS showed provenance can be recorded but needs provenance-aware applications to say why. That is the counter-thesis of idea-koyaanisqatsi again - a seam without a contract, crossed opt-in - rather than a split between kernel and application developers alone.

Not tested here: that developers are excused from syscalls and locks and so write unstable software, and that containers are a workaround for sharing. Containers isolate a file tree and a set of processes; whether that is chosen to avoid sharing state is not known yet.

*Material:* [research/event-based-model/2026-12-07/](../../research/event-based-model/2026-12-07/)

Ask: `tad q row --id the-split-at-sharing-2026-12-07`

</details>

## 6. The decision, and how the author's second turn amended it

The first decision answered his first turn; his second turn (ownership is a workaround for not seeing the whole) was tested and amends it. Read the amendment as standing where they differ.

### As first decided: A shared state has one owner; a change goes through it and is told by it - who, when and why, the why in the writer's words; locks stay inside one owner; first, ask who acts on a state now (`2026-12-07-a-change-is-told-by-its-owner`, 2026-12-07)

1. Who acts on a state is a question one answers now, from what the kernel already keeps: each open with its mode, each lock and waiter, each watch and mapping of a path, with pid and program, read from /proc - never from lsof's printout; since and why said not known (who-acts-on, its failing test who_acts_on.rs).

2. Shared state has one owner (practice 47; 2026-12-02-one-is-the-join-among-owners). Every change goes through it as a declared action - a door - and the owner records it as a change row: who made it, when, and why in the writer's words, because only the writer can state why. Our base does it first (a-change-says-who-and-why).

3. The owner tells: a change is sent to those who subscribed, with who, when and the action's name, and a subscriber that falls behind is told it lost changes - never silently dropped. Asked instead of told only where volume is high, as the hardware does (owners-tell-by-default; 2026-12-07-state-and-action-the-floor-sending-the-default).

4. Locks stay, inside one owner, as how it orders its own work; between parties the contract is the owner's queue, which has a name, a holder and an order that can be shown. A lock with no owner to ask is a finding.

5. The kernel's watchers are the check, not the contract: fanotify with the writer named, or audit, shows a write that went around the owner, as drift (bypass-seen-by-fanotify).

6. Within one program, Rust's borrow checker stays the model - a static exclusion proof; across programs, ownership moves with a message (Singularity's exchange heap and contracts), not a new language or kernel.

*Why.* The author's turn 2026-12-07-190112, tested claim by claim. Changes are mostly told (29 of 40 ways), but who is carried by 13 and why by 6, each time stated by the writer; no observer recovers why (PASS, 2006); only logs a writer keeps carry all three - event sourcing, Automerge, git (changes-told-who-why-lost-2026-12-07). Locks keep who in places, never why, and rarely show it; 'file in use' is Windows share modes (locks-know-who-never-why-2026-12-07). The borrow checker is a proof that makes telling unnecessary within a process and stops at its edge (borrow-checker-is-a-proof-2026-12-07). Hardware tells where receiving is cheap and polls at volume (hardware-tells-on-clocks-2026-12-07). One owner moves the lock to one named place, and our keeper and practice 47 work so, measured; our gap is that owners are asked, not told (one-owner-moves-the-lock-2026-12-07).

<details><summary>What was weighed and not chosen</summary>

A kernel that tells everyone every change with why: why is not observable from outside the writer (PASS needed provenance-aware applications), and whole-system attempts stalled on breadth - TxOS 150 of 303 calls, TxF deprecated, WinFS never shipped. Mandatory locks everywhere: that is Windows' share modes, the very 'file in use' the author names; Linux removed mandatory locking in 5.15. File watchers (inotify, fanotify) as the sharing contract: inotify gives no who, fanotify gives it only to privileged listeners, every queue overflows into a rescan, and mmap and io_uring writes pass around them - kept as the drift check only. Telling everything always: at volume being told loses to asking (receive livelock, NAPI, SPDK). A new language or OS where shared change cannot be written (Pony, Singularity, Erlang-only): one is the join among owners on mainline Linux, not a new kernel or language (2026-12-02-one-is-the-join-among-owners). 'No locks are needed': an owner's queue is a lock with a name; RCU writers, MVCC retries and STM aborts show coordination remains.

</details>

*Binds:* one-research's ways for one; the os-data reader (lab-tools), argenv's doors, tad-engine and ikb; binds no program or kernel outside ours.

### Amended: No owner by ultimatum: every actor on a state is seen, and each one's way of sharing is chosen from that view - none, subscribe, a hold window - a single writer only where writes conflict, for a term (`2026-12-07-sharing-is-chosen-from-a-view-of-all`, 2026-12-07)

Amends 2026-12-07-a-change-is-told-by-its-owner after the author's turn 2026-12-07-202032; points 1 (ask who acts on a state now), 5 (the kernel's watchers are the check) and 6 (the borrow checker within a program) stand.

2'. The ground is a view of every actor on a state: each one, with how it acts on it - read or write, how often, how fresh it must be, how long it may wait - declared with its needs (accesses-declared) and observed running (who-acts-on). Nothing is given to one party in advance.

3'. Each actor's way is chosen from that view, and the choice is the record: no dependence on the state (a snapshot) for one that needs speed, a subscription for one that must follow it, a hold window (a lease, with its term) for one that must act on it whole, and a single writer only where writes conflict - chosen, bounded to a term, chosen again; monotonic operations first, with no coordination at all (sharing-chosen-from-the-view).

4'. Whoever writes tells: each change goes to those subscribed with who, when and why in the writer's words, and a subscriber that falls behind is told what it missed (owners-tell-by-default, a-change-says-who-and-why stand, read as 'the writer' for 'the owner').

4''. The choice is made by one protocol every actor follows, and the kernel enforces it - an access outside what was chosen is refused or reported (2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd; bypass-seen-by-fanotify). On one host we control this is a closed world and holds fully; across machines it meets FLP, CAP and faults, and is said so where it is used.

Our own owners - practice 47 and the keeper - are an open question to the author (our-owners-workarounds).

*Why.* The author's turn 2026-12-07-202032: ownership is a workaround for not seeing the whole; with all actors visible, their sharing is chosen by consensus, not by one owner's ultimatum. Tested (sharing-chosen-from-all-2026-12-07): choreographies are deadlock-free by construction when every participant is seen; Calvin agrees first and then needs no distributed commit; RCU, leases and CALM are his modes - none, a hold window, no coordination for monotonic work; closed worlds are certified (Liu and Layland, priority ceiling, the time-triggered architecture). Corrected: where writes conflict every such system still has one writer at a time - coherence, Rust, Calvin's ordered locks, Raft's leader per term - so the single writer stays, but as the outcome of the choice, bounded, never an owner fixed by one party.

<details><summary>What was weighed and not chosen</summary>

Keeping one owner per state fixed in advance (the decision as first written): it is the ultimatum the author names - those waiting do not know what or when - and the evidence shows a view of all often chooses no coordination, a subscription or a lease instead. No single writer ever: wrong wherever writes conflict - every system that sees the whole keeps one writer at a time. Consensus without a protocol all follow: no source achieves it; the protocol is the one sharing system nobody bypasses. Choreographies as the whole answer: roles must be known in advance, projection is restrictive and failures are handled poorly; kept as the model for protocols among known actors. Claiming it for the open world as for one host: FLP, CAP and Byzantine faults bound it there.

</details>

*Binds:* one-research's ways for one; the os-data reader (lab-tools), argenv's declarations and doors, tad-engine and ikb; replaces points 2 to 4 of the decision it amends; binds no program or kernel outside ours.

## 7. Next, and what proves each done

| Step | Waits on | Proof |
|---|---|---|
| tad-engine and ikb: every change to a row is kept as a change row - which row, who made it (the session's name), when, and why in the writer's words - so the base's owner tells its changes instead of leaving them to git's diffs | - | test still to write: after ikb set or a replacing record, tad q changes --key K shows the change with who made it, when and the stated why |
| argenv: each need a program declares says how it acts on its state - read or write, rate, how fresh, how long it may wait - so every actor on one state is seen before any runs | argenv-declares-offered-doors | a program's declaration names each state it touches with its access - read or write, how often, how fresh it must be, how long it may wait - and tad q lists every actor on one state from the declarations alone |
| Measure fanotify as the check for writes that go around a state's owner: what it sees with the writer named (write, mmap, io_uring, another mount namespace) and when its queue overflows | root on a lab machine (not a test device) | a measure: of writes to a watched tree by write(2), mmap, io_uring and another mount namespace, how many fanotify (FAN_REPORT_FID, pidfd) reports with the writer, and the rate at which it overflows |
| argenv: a door's owner sends each change of its state to those who subscribed - who, when, the action's name and the caller's stated why - and says when a subscriber fell behind; asked instead of told only where volume is high | argenv-declares-offered-doors | a declared door's change reaches a subscribed second program with who, when and the action's name, and a subscriber that falls behind is told it lost changes, not silently dropped |
| Choose each actor's way of sharing a state from the view of all of them - no dependence, a subscription, a hold window, or the single writer for a term only where writes conflict - computed from declarations, checked against the running system | accesses-declared,who-acts-on | given the declared accesses of every actor on one state, a query or solver gives each actor its way - none (a snapshot), subscribe, a hold window (lease) or the single writer for a term - monotonic operations first with no coordination, and the choice is checked against what who-acts-on observes |
| Measure how many states on this machine have more than one actor, and more than one writer, at once - the size of what a view of all would have to choose for | - | a measure on the author's desktop: how many files and shared mappings have more than one process acting on them at once, how many with more than one writer, read from /proc, with the command |
| lab-tools: the os-data reader answers who acts on a state now - each open with its mode, each lock and waiter, each watch and mapping of one path, with pid and program, read from /proc/locks and /proc/PID/fd, fdinfo and maps; since and why said not known, never parsed from lsof | surfaces-held-is-a-table | research/event-based-model/2026-12-07/who_acts_on.rs |

Ask: `tad q next --about event-based-model`

**Open, for the author.** (event-based-model) Are our own owners - practice 47 (one owner per fact, others ask it) and the keeper (the only session that changes a device, serving its queue under a lease) - the workaround the author names, made because no one could see the whole, or the outcome a view of all would choose? Weighed 2026-12-07 (sharing-chosen-from-all-2026-12-07): the keeper is a single writer where writes conflict (a reboot, a flash), bounded by a lease and with a visible queue - closer to a chosen outcome - but fixed in advance, never re-chosen, and those waiting are not told when their turn comes; practice 47 guards against copies that drift (17 of 47 pains), which is about one truth, not about who may act, yet others ask the owner rather than being told. Not settled: the author's word on whether he means these too. (`our-owners-workarounds`)

## 8. Where it came from

*The author, 2026-12-07T19:01:12.966+00:00:* "and another point to compose research event-based-model. event based model exist, and modern hardware even supports(as i know. i may be wrong) in low level (so its based not on loops and clocks but actual propagated calls and subscibers and so on). yet most of what we have discovered ignors it. a change made to a machine state(a file, a record, etc) is ignored, and investigated after effect instead of changes being event based and all effected by them having a way to be aware of a change. as i see it rust borrow checker is actually exactly that, a local application of event based model, turned inside out, and it works great, but system states in which rust runs left to a system and most systems ignore event based models, and instead introduce read-write locks that say nothing about who read/write, when, why and so on, and that solution is itself introduces a whole platera of bugs, all with the same shared causes we discovered before, where information is discarded by system and not to mention presenting it and giving a way of interacting with it, as system could know what changed a state (a file, a record, a region of memory) but it ignores that information and instead introduces locks , which again doesnt satisfy the underlying need and hence present more warp and cruft, bugs, bloat layers and so on, where the need is the same - shared states and acting upon them in intelligent organized manner. if a programmer could see what acts upon states, files, memory regions that his program depends upon, he could inteliggably que his interaction with them in ordely manner, instead its all left to chance and locks, and there are enough bugs and stalls and crashes because of it , where a program stalls, or displays (a file is being used) and a user can do almost nothing about it (he can drop the process who uses the program but again it all falls out of intelligent and orderly way, not to mention no proper interactive interface for it, and that act of dropping a process is itself a one-off that messes things in who know what ways) . no need to lock a file or a thread if there is a proper system of sharing it in place that is used and bypassed by no one no exceptions, and today its again split, os/kernel devs gamble what are best defaults for sharing resources is, instead of providing one shared contract/system (probably event based is the best) , that doesnt work for all and cant possible work for all, so people make workarounds mess, again, and devs considered ok without bothering with such "low level stuf" abstracted away from syscalls , interrupts, locks of threads and resources, they cant make stable software, and again do work arounds, fix states by wrapping the whole thing in containers, dockers, and so on. again, my knowledge is shallow, so all for reasearch" (`tad q row --id 2026-12-07-190112`)

*The author, 2026-12-07T20:20:32+01:00:* "[He pasted the Top's table: "Event sourcing: state isn't stored; the log of changes is... / Actors / Erlang: no shared memory at all. Each actor owns its state... / CRDTs: data types built so that concurrent edits always merge..."]
all these are workarounds where writing a program that cant know system states actors is considered normal, and people do workarounds that. having intelligence that we speak of, during writing a program developer can already see how a state lives(a file, a memory region) what effects it, and how to fit into its lifecycle and at what cost and consider the best way of to fit in or figure something else if costs are not acceptable. im not talking about owner per something, again its work arounds for when someone cant see the whole, and when one can see it no work arounds needed. where we see a need for multiple something acting on one state, we have full controll of these something and the system, and we can make the best way for those multiple something to act upon one something(probably event based is the best way) we dont need to privilage anything to an owner or pass ownership , its warped mindset, where needs of these multiple something not taken into accound and instead an ultimatum by one of many is made that "I OWN THAT. THAT IS MINE! I DO WHATEVER I WANT, however long, and others wait not knowing what and when" , instead we see all actors and find consensus for all of them, where for some it will be not depending on that state at all if they need speed, for others a subscription model, hold windows, or whatever will work for that case, the ground requirement is that we see all actors and can find consensus for all of them, we control the software  both its processes and the whole system and we have all of them in harmony instead of leaving it off to a chance, good will, "safe defaults" guess work and so on" (`tad q row --id 2026-12-07-202032`)

<details><summary>The 86 sources, each with what was taken and the day it was read</summary>

- [es_message_t (Endpoint Security)](https://developer.apple.com/documentation/endpointsecurity/es_message_t) - Endpoint Security tells with the process (audit token: pid, euid, signing id), thread, time and a global sequence number; AUTH events must be allowed or denied before a deadline. Read 2026-12-07.
- [File System Events Programming Guide](https://developer.apple.com/library/archive/documentation/Darwin/Conceptual/FSEvents_ProgGuide/TechnologyOverview/TechnologyOverview.html) - FSEvents tells per directory that something changed, not what or who; events have ordered ids and can be replayed since an id; dropped events mean rescan. Read 2026-12-07.
- [Making reliable distributed systems in the presence of software errors](https://erlang.org/download/armstrong_thesis_2003.pdf) - Processes share no data, to bound the consequences of an error: ownership for failure isolation. Read 2026-12-07.
- [Executing a program on the MIT tagged-token dataflow architecture](https://csg.csail.mit.edu/pubs/memos/Memo-271/Memo271IEEE.pdf) - Dataflow machines fired instructions on operand arrival; they lost on the matching store, per-instruction overhead and lack of locality. Read 2026-12-07.
- [Automerge binary format](https://automerge.org/automerge-binary-format-spec/) - Every change holds actor, seq, time, an optional message and its dependencies: who, when and why kept with the data. Read 2026-12-07.
- [Coordination avoidance in database systems](https://arxiv.org/pdf/1402.2237) - 10 of TPC-C's 12 invariants need no coordination; run so, 25 times faster; uniqueness on insert does need it. Read 2026-12-07.
- [bcc opensnoop example](https://github.com/iovisor/bcc/blob/master/tools/opensnoop_example.txt) - eBPF tracing of opens gives pid, command, uid (-U) and a nanosecond time (-T) for every open, but no why; perf buffers can lose events (lost_cb). Read 2026-12-07.
- [The Byzantine generals problem](https://lamport.azurewebsites.net/pubs/byz.pdf) - With traitors, agreement needs more than two-thirds loyal. Read 2026-12-07.
- [Keeping CALM: when distributed consistency is easy](https://arxiv.org/pdf/1901.01930) - A program has a consistent, coordination-free implementation if and only if it is monotonic: a full view shows where no coordination is needed. Read 2026-12-07.
- [Calvin: fast distributed transactions for partitioned database systems](https://www.cs.umd.edu/~abadi/papers/calvin-sigmod12.pdf) - Agree on the order of all transactions before taking locks, and distributed commit is no longer needed; it still takes exclusive locks in that order and needs read/write sets in advance. Read 2026-12-07.
- [CamFlow: practical whole-system provenance capture](https://camflow.org/) - A Linux security module writes a provenance graph of the whole system: who and when, never why; out of tree, academic. Read 2026-12-07.
- [Deadlock-freedom-by-design: multiparty asynchronous global programming](https://www.fabriziomontesi.com/files/cm13.pdf) - A choreography - one description of all participants' interactions - is projected to each endpoint, and the result is deadlock-free by construction: seeing all actors works for known participants. Read 2026-12-07.
- [A promising future: omission failures in choreographic programming](https://arxiv.org/pdf/1712.05465v4) - Choreographies that handle realistic communication failures remain elusive; two-phase commit has eluded choreographic programming. Read 2026-12-07.
- [Deadlock (reading on Coffman, Elphick, Shoshani 1971)](https://www.cs.virginia.edu/~cr4bd/3130/F2023/readings/deadlock.html) - Four conditions for deadlock: mutual exclusion, hold and wait, no preemption, circular wait (read from a secondary source). Read 2026-12-07.
- [A primer on memory consistency and cache coherence, 2nd ed.](https://pages.cs.wisc.edu/~markhill/papers/primer2020_2nd_edition.pdf) - Coherence is the single-writer multiple-reader invariant; in most protocols exactly one owner of a block at all times, moving on demand. Read 2026-12-07.
- [Loihi: a neuromorphic manycore processor with on-chip learning](https://www.gwern.net/doc/ai/scaling/hardware/2018-davies.pdf) - Loihi is fully asynchronous, event-driven spikes, yet keeps synchronized time steps advanced by barrier messages. Read 2026-12-07.
- [D-Bus Specification](https://dbus.freedesktop.org/doc/dbus-specification.html) - a message bus over unix sockets; values typed by signatures, descriptors passed as UNIX_FD, each object answers Introspect with an XML interface description
- [DRust: language-guided distributed shared memory with fine granularity, full transparency, and ultra efficiency](https://arxiv.org/html/2406.02803v2) - Ownership is single-writer multiple-reader, the invariant of cache coherence; built on Rust ownership, DRust drops explicit invalidation. Read 2026-12-07.
- [Erlang reference manual: Processes; kernel trace](https://www.erlang.org/doc/system/ref_man_processes.html) - read 2026-12-07: register/2, links, monitors with DOWN; trace sessions over send, receive, spawn, link, scheduling. A monitor delivers DOWN with the pid and the reason of a death; signals between one pair of processes keep their order, but an earlier signal may be lost (event-based-model, read 2026-12-07).
- [Cooperating sequential processes (EWD123)](https://www.cs.utexas.edu/~EWD/transcriptions/EWD01xx/EWD123.html) - Semaphores for mutual exclusion, and the deadly embrace. Read 2026-12-07.
- [Impossibility of distributed consensus with one faulty process](https://groups.csail.mit.edu/tds/papers/Lynch/jacm85.pdf) - With asynchronous messages every consensus protocol may not terminate with one faulty process; rests on not detecting a death, which one host's kernel can. Read 2026-12-07.
- [Event Sourcing](https://martinfowler.com/eaaDev/EventSourcing.html) - Read 2026-12-07: the actions are stored and the state is a fold over them.
- [zx_object_wait_async](https://fuchsia.dev/reference/syscalls/object_wait_async) - A signal change is delivered as a packet on a port with trigger, observed signals, count and optionally a timestamp; nothing of who caused it; edge mode can miss an early transition. Read 2026-12-07.
- [Brewer's conjecture and the feasibility of consistent, available, partition-tolerant web services](https://www.comp.nus.edu.sg/~gilbert/pubs/BrewersConjecture-SigAct.pdf) - Consistency, availability and partition tolerance cannot all be had. Read 2026-12-07.
- [Effective Go: concurrency](https://go.dev/doc/effective_go#sharing) - Share memory by communicating: ownership moves with the value on a channel, by convention, not enforced. Read 2026-12-07.
- [Leases: an efficient fault-tolerant mechanism for distributed file cache consistency](https://courses.cs.duke.edu/spring15/cps210/readings/leases-sosp89.pdf) - A lease gives its holder control over writes for a term: a hold window, an owner bounded in time. Read 2026-12-07.
- [The Be Book: The Node Monitor](https://haiku-os.org/legacy-docs/bebook/The_Node_Monitor.html) - Node monitor messages carry opcode, device, node, directory and name, no team or user; B_STAT_CHANGED does not say which field. Read 2026-12-07.
- [Composable Memory Transactions](https://www.microsoft.com/en-us/research/publication/composable-memory-transactions/) - STM transactions compose where locks do not; retry blocks until a variable read changes; conflicts abort and re-run. Read 2026-12-07.
- [HasChor: functional choreographic programming for all](https://arxiv.org/abs/2303.00924) - One program for the whole system, projected per node, as a library. Read 2026-12-07.
- [Wait-free synchronization](https://cs.brown.edu/~mph/Herlihy91/p124-herlihy.pdf) - Compare-and-swap is universal: any object can be made wait-free with it. Read 2026-12-07.
- [Pointer analysis in the presence of dynamic class loading](https://link.springer.com/chapter/10.1007/978-3-540-24851-4_5) - An analysis cannot assume it has seen the whole program when code may be loaded later. Read 2026-12-07.
- [Runtime locking correctness validator](https://docs.kernel.org/locking/lockdep-design.html) - lockdep records which lock class is taken while holding which, and proves lock order; a debug tool, too slow to check every event. Read 2026-12-07.
- [The MSI Driver Guide HOWTO](https://docs.kernel.org/PCI/msi-howto.html) - An MSI is a write from the device to a special address that raises an interrupt; MSI-X allows up to 2048 per device. Read 2026-12-07.
- [NAPI](https://docs.kernel.org/networking/napi.html) - Linux networking masks interrupts and polls while traffic is heavy; busy polling checks before the device interrupt fires. Read 2026-12-07.
- [NO_HZ: Reducing Scheduling-Clock Ticks](https://docs.kernel.org/timers/no_hz.html) - The tick can be stopped on idle or single-task CPUs, but at least one CPU keeps it for timekeeping: clocks stay where time is the point. Read 2026-12-07.
- [What is RCU?](https://docs.kernel.org/RCU/whatisRCU.html) - RCU readers record almost nothing and never block; writers publish new versions but must still lock among themselves. Read 2026-12-07.
- [TSX Async Abort (TAA) mitigation](https://docs.kernel.org/admin-guide/hw-vuln/tsx_async_abort.html) - Hardware transactional memory (Intel TSX) is off by default after a security flaw; POWER10 removed HTM too. Read 2026-12-07.
- [General notification mechanism (watch_queue)](https://docs.kernel.org/core-api/watch_queue.html) - read 2026-12-07: kernel notifications (key changes) delivered into a special pipe
- [The time-triggered architecture](https://softwareresearch.net/fileadmin/user_upload/Teaching/SS03/ESC_kopetz_TTA.pdf) - Every node runs an a priori TDMA schedule; a guardian cuts off a node that sends outside its slot - the protocol nobody bypasses, enforced. Read 2026-12-07.
- [Linux audit: Writing Good Events](https://github.com/linux-audit/audit-documentation/wiki/SPEC-Writing-Good-Events) - An audit record carries uid, auid (the login), pid, exe, comm and session; host, time and serial identify one event; a watch rule's key is the only why, chosen by the admin. Read 2026-12-07.
- [Scheduling algorithms for multiprogramming in a hard-real-time environment](https://www.cis.upenn.edu/~lee/07cis505/Lec/liu73scheduling.pdf) - With every task known in advance (periodic, independent), a schedule meeting every deadline is proved; utilisation bound near 70%. Read 2026-12-07.
- [Local reasoning about programs that alter data structures](https://doi.org/10.1007/3-540-44802-0_1) - Reasoning confined to the cells a program touches: ownership keeps proofs small even when the whole is visible. Read 2026-12-07 (the page itself at http://www0.cs.ucl.ac.uk/staff/p.ohearn/papers/localreasoning.pdf, which serves no TLS).
- [epoll(7)](https://man7.org/linux/man-pages/man7/epoll.7.html) - epoll tells that a descriptor is ready for I/O, not that state changed; it carries nothing of who, when or why. Read 2026-12-07.
- [fanotify(7) - monitoring filesystem events](https://man7.org/linux/man-pages/man7/fanotify.7.html) - fanotify tells with the pid (or tid, or a pidfd) of the process that caused the event, but an unprivileged listener does not get the pid; permission events (FAN_OPEN_PERM, FAN_ACCESS_PERM) let the listener allow or deny before the access; queue overflows with FAN_Q_OVERFLOW; misses mmap writes and network filesystems. Read 2026-12-07.
- [futex(2), eventfd(2), timerfd_create(2), signalfd(2), epoll(7), flock(2)](https://man7.org/linux/man-pages/man2/futex.2.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: synchronisation and events - waiting on a word in shared memory, a 64-bit counter, timer expiries, signals as reads, readiness of other descriptors, advisory locks: protocols about a region, not regions
- [inotify(7), fanotify(7)](https://man7.org/linux/man-pages/man7/inotify.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: filesystem events delivered as reads; fanotify can also grant or deny access and hands over a descriptor of the file
- [io_uring(7)](https://man7.org/linux/man-pages/man7/io_uring.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: submission and completion rings shared between the process and the kernel - the kernel's own interface reached as shared memory plus an ABI
- [proc_locks(5)](https://man7.org/linux/man-pages/man5/proc_locks.5.html) - /proc/locks lists every file lock with the holder's pid (OFD locks show -1) and blocked waiters; no time, no why. Read 2026-12-07.
- [unlink(2)](https://man7.org/linux/man-pages/man2/unlink.2.html) - A file unlinked while open lives until its last descriptor closes, so 'file in use' is rare on Linux. Read 2026-12-07.
- [Removal of mandatory locking (Linux 5.15)](https://lore.kernel.org/linux-man/6cde9f13-cb35-375d-377e-7730452a1ef4@gmail.com/T/) - Linux file locks are advisory; mandatory locking was removed in 5.15. Read 2026-12-07.
- [An alias-based formulation of the borrow checker](https://smallcultfollowing.com/babysteps/blog/2018/04/27/an-alias-based-formulation-of-the-borrow-checker/) - A region is a set of loans; a point that invalidates a loan still live there is an error - a loan behaves like a subscription a write invalidates, checked before the program runs. Read 2026-12-07.
- [memmap2::Mmap](https://docs.rs/memmap2/latest/memmap2/struct.Mmap.html) - Mapping a file is unsafe: undefined behaviour if the file is modified in or out of process - where the borrow checker stops seeing. Read 2026-12-07.
- [Robust composition](https://web.archive.org/web/2024/http://www.erights.org/talks/thesis/markm-thesis.pdf) - Separately written components may destructively interfere in unanticipated ways; least authority bounds them: ownership against untrusted parts. Read 2026-12-07 (erights.org serves no TLS; the archived copy is cited).
- [Eliminating receive livelock in an interrupt-driven kernel](https://pdos.csail.mit.edu/6.828/2019/readings/mogul96usenix.pdf) - A purely interrupt-driven system falls into receive livelock under overload; the cure is to poll when load is high. Read 2026-12-07.
- [CreateFileW](https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-createfilew) - Opening with share mode 0 makes later opens fail with ERROR_SHARING_VIOLATION until the handle closes: the origin of 'file is in use'. Read 2026-12-07.
- [ReadDirectoryChangesW](https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-readdirectorychangesw) - Tells an action and a name, no who or when; on overflow the whole buffer is discarded and the directory must be rescanned. Read 2026-12-07.
- [RM_PROCESS_INFO (Restart Manager)](https://learn.microsoft.com/en-us/windows/win32/api/restartmanager/ns-restartmanager-rm_process_info) - RmGetList tells who holds a file: pid, process start time, app name, whether restartable; no why and no since-when; built for installers. Read 2026-12-07.
- [Alternatives to using Transactional NTFS](https://learn.microsoft.com/en-us/windows/win32/fileio/deprecation-of-txf) - TxF shipped in Vista and is deprecated for extremely limited developer interest, due to its complexity. Read 2026-12-07.
- [USN_RECORD_V2 structure](https://learn.microsoft.com/en-us/windows/win32/api/winioctl/ns-winioctl-usn_record_v2) - The NTFS change journal is read from a position (asked, not told); each record has a UTC time and Reason bits but no process or user; SourceInfo is a why the writer may set. Read 2026-12-07.
- [The Rustonomicon: data races and race conditions](https://doc.rust-lang.org/nomicon/races.html) - Safe Rust has no data races, but does not prevent general race conditions, and deadlocking is safe. Read 2026-12-07.
- [A low-overhead coherence solution for multiprocessors with private cache memories](https://www.csl.cornell.edu/courses/ece5750/papamarcos.isca84.pdf) - MESI: two status bits per cache block, no global tables; a write invalidates the others' copies by message - the hardware tells, but names no writer. Read 2026-12-07.
- [Provenance-Aware Storage Systems](https://www.usenix.org/legacy/event/usenix06/tech/full_papers/muniswamy-reddy/muniswamy-reddy.pdf) - The storage system can record each file's process, environment and inputs automatically at 1.65% overhead on a real workload; a complete solution needs provenance-aware applications; it records history to be asked, it tells no one. Read 2026-12-07.
- [PostgreSQL transaction isolation](https://www.postgresql.org/docs/current/transaction-iso.html) - Serializable conflicts end in SQLSTATE 40001 and the application must retry the whole transaction. Read 2026-12-07.
- [PostgreSQL logical replication message formats](https://www.postgresql.org/docs/current/protocol-logicalrep-message-formats.html) - Logical replication streams changes grouped by transaction with xid, LSN and commit timestamp, and an origin name; no role or client. Read 2026-12-07.
- [PostgreSQL NOTIFY](https://www.postgresql.org/docs/current/sql-notify.html) - NOTIFY is delivered only if the transaction commits, in commit order, with the sending backend's pid and a payload under 8000 bytes; no role, no time. Read 2026-12-07.
- [PostgreSQL system columns](https://www.postgresql.org/docs/current/ddl-system-columns.html) - Every row version keeps xmin and xmax, the transactions that made and ended it, and cmin/cmax: MVCC keeps who (as a transaction) and order for sharing. Read 2026-12-07.
- [intro(9P)](https://9fans.github.io/plan9port/man/man9/intro.html) - 9P has no watch or notify message; a file's qid version is typically incremented on every change, so a client must ask. Read 2026-12-07.
- [Pony reference capabilities](https://tutorial.ponylang.io/reference-capabilities/reference-capabilities.html) - Only iso, val and tag may be sent to another actor: a shared mutable change cannot happen, so there is no one to tell. Read 2026-12-07.
- [Priority inheritance protocols: an approach to real-time synchronization](https://www.math.unipd.it/~tullio/RTS/2009/SRL-1990.pdf) - With all tasks and resources known, the priority ceiling protocol prevents deadlock and bounds blocking to one critical section. Read 2026-12-07.
- [In search of an understandable consensus algorithm (Raft)](https://raft.github.io/raft.pdf) - Raft elects one leader per term and gives it complete responsibility: an owner chosen by consensus, for a term; EPaxos needs no leader when commands commute. Read 2026-12-07.
- [What really happened on Mars?](https://www.cs.unc.edu/~anderson/teach/comp790/papers/mars_pathfinder_long_version.html) - Priority inversion reset Pathfinder; priority inheritance was off by default and turned on to fix it. Read 2026-12-07.
- [RFC 2094: non-lexical lifetimes](https://rust-lang.github.io/rfcs/2094-nll.html) - A lifetime is a set of points in the control-flow graph; a variable is live if its value may be used later. Read 2026-12-07.
- [RustBelt: securing the foundations of the Rust programming language](https://plv.mpi-sws.org/rustbelt/popl18/) - A machine-checked proof that safe Rust, including libraries built on unsafe, is sound. Read 2026-12-07.
- [Less is more: multiparty session types revisited](https://www.doc.ic.ac.uk/research/technicalreports/2018/DTRS18-6.pdf) - Classic multiparty session types rest on a consistency condition that does not hold for many protocols; projection from a global description is restrictive (disputed in part by Yoshida and Hou 2024). Read 2026-12-07.
- [seL4 notifications tutorial](https://docs.sel4.systems/Tutorials/notifications.html) - A notification delivers the OR of the senders' badges: who, if each sender has its own bit; repeated signals collapse into one bit, no time. Read 2026-12-07.
- [Conflict-free replicated data types](https://www.cs.tufts.edu/~nr/cs257/archive/marc-shapiro/CRDTs_SSS-2011.pdf) - Replicas converge without coordination, only for data types designed to merge. Read 2026-12-07.
- [Language Support for Fast and Reliable Message-based Communication in Singularity OS](https://www.read.seas.harvard.edu/~kohler/class/aosref/fahndrich06language.pdf) - read 2026-12-07: channel contracts as typed state machines checked statically; zero-copy on the exchange heap safe because a block has one owner at a time
- [SPDK NVMe driver](https://spdk.io/doc/nvme.html) - The host writes an NVMe doorbell; completions are written with a flipping phase bit, interrupts optional; SPDK's application must poll for completion. Read 2026-12-07.
- [Micropipelines](https://cacm.acm.org/research/micropipelines) - Event-driven elastic pipelines with transition signalling: clockless logic is real. Read 2026-12-07.
- [The Tyranny of the Clock](https://eng.auburn.edu/~uguin/teaching/READING/E6200/Sutherland_Tyranny_o_Clock.pdf) - Clocked design dominates because every commercial tool and every school assumes it, not because events cannot work. Read 2026-12-07.
- [An efficient algorithm for exploiting multiple arithmetic units](https://www.cs.virginia.edu/evans/greatworks/tomasulo.pdf) - An instruction fires when its operands arrive on a common data bus: dataflow inside every out-of-order core, within a clocked pipeline. Read 2026-12-07.
- [Tree Borrows](https://iris-project.org/pdfs/2025-pldi-treeborrows.pdf) - Every memory access informs all references, each a state machine over local and foreign reads and writes - the event model exists as Rust's aliasing specification, run in Miri, never in shipped programs. Read 2026-12-07.
- [Operating System Transactions (TxOS)](https://www.cs.utexas.edu/~witchel/pubs/porter09sosp-txos.pdf) - ACID transactions over Linux system calls, changes published to the rest of the system at commit; covered 150 of 303 system calls; stayed a prototype. Read 2026-12-07.
- [Virtual I/O Device (VIRTIO) Version 1.2](https://docs.oasis-open.org/virtio/virtio/v1.2/csd01/virtio-v1.2-csd01.html) - The driver notifies the device of available buffers and the device notifies back, mostly by interrupt; either side can suppress the other's notifications (NO_INTERRUPT, EVENT_IDX). Read 2026-12-07.
- [MWAIT - Monitor Wait](https://www.felixcloutier.com/x86/mwait) - MONITOR arms an address range and MWAIT sleeps until a store to it (or an interrupt): a core subscribes to a memory write. UMONITOR/UMWAIT do it from user level. Read 2026-12-07.
- [CQRS Documents](https://cqrs.wordpress.com/wp-content/uploads/2010/11/cqrs_documents.pdf) - In a DTO-based design the intention of the user is lost; commands and events should carry it - the why is the writer's to state. Read 2026-12-07.

</details>

