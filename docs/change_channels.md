<!-- Generated from data/ by tad. Do not edit by hand. -->

# Change Channels

<a id="msi-interrupt"></a>
### MSI/MSI-X interrupt

Layer
: hardware

Watches
: a device's event (data arrived, work done)

Tells
: told

Who
: partly

At
: discarded

Why
: discarded

Carries
: the vector says which device and queue; the PCIe requester id (bus/device/function) travels in the write; no time, no reason

Orders
: none

Misses
: masked or coalesced under load; at high rates the kernel switches to polling (NAPI) to escape receive livelock

Sources
: kernel-msi-howto, mogul-livelock, kernel-napi

Checked on
: 2026-12-07


<a id="doorbell-completion"></a>
### Doorbell and completion queue (NVMe, virtio)

Layer
: hardware

Watches
: work handed to a device and its completion

Tells
: both

Who
: discarded

At
: partly

Why
: discarded

Carries
: a write tells the device; a completion entry with a flipping phase bit (order, not time) tells the host, by interrupt or by being polled

Orders
: order

Misses
: either side may suppress the other's notifications; fast paths (SPDK, io_uring IOPOLL) poll instead

Sources
: virtio-1-2, spdk-nvme

Checked on
: 2026-12-07


<a id="cache-coherence"></a>
### Cache coherence (MESI and kin)

Layer
: hardware

Watches
: a cache line written by one core

Tells
: told

Who
: partly

At
: discarded

Why
: discarded

Carries
: an invalidation to every other copy; the line's state or a directory names the owner and sharers, never the program or instruction

Orders
: order

Misses
: nothing escapes it within one coherence domain; the cost is contention - false sharing reloads a line over and over

Sources
: papamarcos-mesi

Checked on
: 2026-12-07


<a id="monitor-mwait"></a>
### MONITOR/MWAIT, UMWAIT, ARM WFE

Layer
: hardware

Watches
: a store to one memory range

Tells
: told

Who
: discarded

At
: discarded

Why
: discarded

Carries
: only that the range was written: the waiting core wakes and must read what changed

Orders
: none

Misses
: one range per waiter; wakes also on interrupts; a lost wake-up on arm64 reported in 2026, not known yet if settled

Sources
: x86-mwait

Checked on
: 2026-12-07


<a id="clockless-logic"></a>
### Clockless and neuromorphic circuits

Layer
: hardware

Watches
: a signal transition between stages

Tells
: told

Who
: discarded

At
: discarded

Why
: discarded

Carries
: a request and acknowledge handshake per transfer, or a spike; no global clock within the circuit

Orders
: order

Misses
: rare: the tools and schools assume clocks; even Loihi keeps synchronized time steps by barrier messages

Sources
: sutherland-micropipelines, sutherland-tyranny-clock, davies-loihi

Checked on
: 2026-12-07


<a id="inotify"></a>
### inotify

Layer
: kernel

Watches
: a file or directory's inode

Tells
: told

Who
: discarded

At
: discarded

Why
: partly

Carries
: an event kind bit and a name; a cookie pairs the two halves of a rename; nothing of the process or user, so a program cannot tell its own change from another's

Orders
: none

Misses
: mmap writes, network filesystems, /proc and /sys; a full queue drops events (IN_Q_OVERFLOW) and the remedy is to rescan

Sources
: man-inotify

Checked on
: 2026-12-07


<a id="fanotify"></a>
### fanotify

Layer
: kernel

Watches
: files, directories, mounts or whole filesystems

Tells
: told

Who
: partly

At
: discarded

Why
: partly

Carries
: the pid, tid or a pidfd of the process - to a privileged listener only; an event mask and, for pre-access, the byte range; no uid, no time

Orders
: veto

Misses
: mmap writes and network filesystems; access through a bind mount escapes a mount mark; a full queue drops (FAN_Q_OVERFLOW)

Sources
: man-fanotify

Checked on
: 2026-12-07


<a id="epoll"></a>
### epoll

Layer
: kernel

Watches
: a descriptor's readiness for I/O

Tells
: told

Who
: discarded

At
: discarded

Why
: discarded

Carries
: only that the descriptor is ready: readiness, not a change of state

Orders
: none

Misses
: not a change channel at all

Sources
: man-epoll

Checked on
: 2026-12-07


<a id="io-uring"></a>
### io_uring

Layer
: kernel

Watches
: the program's own submitted requests

Tells
: both

Who
: discarded

At
: discarded

Why
: partly

Carries
: the program's own cookie (user_data) handed back; nothing of anyone else's change

Orders
: order

Misses
: its operations pass around monitors that hook system calls; completions may come out of order unless linked

Sources
: man-io-uring

Checked on
: 2026-12-07


<a id="ebpf-tracing"></a>
### eBPF tracing (opensnoop, filetop)

Layer
: kernel

Watches
: any kernel hook a tracer attaches to

Tells
: told

Who
: carried

At
: carried

Why
: discarded

Carries
: pid, command, uid and a nanosecond time for each call; the flags and mode, never a reason

Orders
: none

Misses
: what is not on the hooked path (io_uring when only system calls are hooked); buffers can lose events

Sources
: bcc-opensnoop

Checked on
: 2026-12-07


<a id="linux-audit"></a>
### Linux audit

Layer
: kernel

Watches
: system calls and watched paths

Tells
: told

Who
: carried

At
: carried

Why
: partly

Carries
: uid, auid (the login), pid, exe, comm, session; host, time and serial name one event; the only why is the key an admin wrote on the rule

Orders
: order

Misses
: inactive on the author's desktop (measures-cachyos.txt); whether it sees io_uring is not known yet

Sources
: linux-audit-events

Checked on
: 2026-12-07


<a id="posix-file-locks"></a>
### Linux file locks (flock, POSIX, OFD)

Layer
: kernel

Watches
: a file or byte range someone holds

Tells
: asked

Who
: partly

At
: discarded

Why
: discarded

Carries
: /proc/locks and lslocks give the holder's pid and command (OFD locks pid -1) and who waits; nothing of since when or why

Orders
: none

Misses
: advisory: a program that does not ask ignores it; mandatory locking was removed in 5.15

Sources
: man-proc-locks, mandatory-locking-removed

Checked on
: 2026-12-07


<a id="futex"></a>
### Futex and the mutexes built on it

Layer
: kernel

Watches
: a word in memory used as a lock

Tells
: told

Who
: partly

At
: discarded

Why
: discarded

Carries
: a waiter is woken; only a priority-inheritance futex keeps the owner's thread id in the word; an uncontended one leaves no trace in the kernel

Orders
: none

Misses
: a deadlock is invisible to the OS

Sources
: man-futex

Checked on
: 2026-12-07


<a id="lockdep"></a>
### Kernel lockdep

Layer
: kernel

Watches
: every lock taken inside the kernel

Tells
: told

Who
: partly

At
: partly

Why
: discarded

Carries
: which lock class is taken while holding which - the order of taking, so a possible deadlock is reported before it happens

Orders
: order

Misses
: a debug build only; checked once per lock chain, too slow to keep every event

Sources
: kernel-lockdep

Checked on
: 2026-12-07


<a id="rcu"></a>
### RCU

Layer
: kernel

Watches
: a pointer to shared data

Tells
: none

Who
: discarded

At
: partly

Why
: discarded

Carries
: nothing: readers never block, writers publish a new version and wait a grace period before freeing the old

Orders
: order

Misses
: writers still lock among themselves

Sources
: kernel-rcu

Checked on
: 2026-12-07


<a id="watch-queue"></a>
### Linux watch_queue

Layer
: kernel

Watches
: keys (and planned: mounts, superblocks)

Tells
: told

Who
: discarded

At
: discarded

Why
: partly

Carries
: a typed notice through a pipe: which object and what kind of change

Orders
: order

Misses
: few sources use it; whether mount notices landed is not known yet

Sources
: kernel-watch-queue

Checked on
: 2026-12-07


<a id="fuchsia-signals"></a>
### Fuchsia handle signals and ports

Layer
: kernel

Watches
: a kernel object's signals (readable, peer closed, user signals)

Tells
: told

Who
: discarded

At
: partly

Why
: partly

Carries
: trigger, observed signals and count, optionally a timestamp; nothing of who caused it

Orders
: none

Misses
: edge mode can miss a transition before the wait is armed

Sources
: fuchsia-wait-async

Checked on
: 2026-12-07


<a id="sel4-notification"></a>
### seL4 notifications

Layer
: kernel

Watches
: a notification object

Tells
: told

Who
: partly

At
: discarded

Why
: discarded

Carries
: the OR of the senders' badges: who, if each sender was given its own bit

Orders
: none

Misses
: repeated signals collapse into one bit; no count, no time

Sources
: sel4-notifications

Checked on
: 2026-12-07


<a id="plan9-9p"></a>
### Plan 9 9P

Layer
: kernel

Watches
: a file served over 9P

Tells
: asked

Who
: discarded

At
: partly

Why
: discarded

Carries
: a qid version typically raised on each change; a server may answer a read only when something happens

Orders
: none

Misses
: no watch message in the protocol

Sources
: plan9-9p-intro

Checked on
: 2026-12-07


<a id="windows-share-modes"></a>
### Windows share modes ('file is in use')

Layer
: kernel

Watches
: a file opened by one process

Tells
: none

Who
: discarded

At
: discarded

Why
: discarded

Carries
: a refusal (ERROR_SHARING_VIOLATION) to everyone after the first opener; the refusal names no holder

Orders
: veto

Misses
: the person refused is not told who holds it nor until when

Sources
: ms-createfile-share

Checked on
: 2026-12-07


<a id="restart-manager"></a>
### Windows Restart Manager

Layer
: service

Watches
: who holds a set of files

Tells
: asked

Who
: carried

At
: partly

Why
: discarded

Carries
: each holder's pid, process start time, app name and whether it can be restarted; no why, no since-when

Orders
: none

Misses
: built for installers; rarely shown to the person who met 'file in use'

Sources
: ms-restart-manager

Checked on
: 2026-12-07


<a id="usn-journal"></a>
### Windows USN change journal

Layer
: kernel

Watches
: every file on an NTFS volume

Tells
: asked

Who
: discarded

At
: carried

Why
: partly

Carries
: a UTC time and reason bits gathered since the file was opened; SourceInfo the writer may set; no process or user

Orders
: order

Misses
: read after, from a position: it is a log, not a notice

Sources
: ms-usn-record

Checked on
: 2026-12-07


<a id="readdirectorychanges"></a>
### Windows ReadDirectoryChangesW

Layer
: kernel

Watches
: a directory tree

Tells
: told

Who
: discarded

At
: discarded

Why
: partly

Carries
: an action and a name

Orders
: none

Misses
: on overflow the whole buffer is discarded and the directory must be rescanned

Sources
: ms-readdirectorychanges

Checked on
: 2026-12-07


<a id="fsevents"></a>
### macOS FSEvents

Layer
: service

Watches
: directory trees

Tells
: told

Who
: discarded

At
: partly

Why
: partly

Carries
: that something in a directory changed, with flags and an ordered event id that can be replayed

Orders
: order

Misses
: not what or who; dropped events mean rescan

Sources
: apple-fsevents

Checked on
: 2026-12-07


<a id="endpoint-security"></a>
### macOS Endpoint Security

Layer
: kernel

Watches
: process, file and other security events

Tells
: told

Who
: carried

At
: carried

Why
: partly

Carries
: the process (pid, euid, signing id), thread, time and a global sequence number; the event type

Orders
: veto

Misses
: for security clients with an entitlement, not for programs that share a file

Sources
: apple-es-message

Checked on
: 2026-12-07


<a id="dbus-signals"></a>
### D-Bus signals

Layer
: service

Watches
: whatever a service chooses to announce

Tells
: told

Who
: carried

At
: discarded

Why
: carried

Carries
: the sender's unique name, set by the bus so it cannot be forged; the signal's name and arguments are the sender's why

Orders
: none

Misses
: only what a service declares; a change made around the service is not announced

Sources
: dbus-spec

Checked on
: 2026-12-07


<a id="pg-listen-notify"></a>
### PostgreSQL LISTEN/NOTIFY

Layer
: database

Watches
: whatever a transaction announces

Tells
: told

Who
: partly

At
: partly

Why
: carried

Carries
: the sending backend's pid and a payload; delivered only if the transaction commits, in commit order

Orders
: order

Misses
: no role, no time; a full queue fails the commit

Sources
: pg-notify

Checked on
: 2026-12-07


<a id="pg-logical-replication"></a>
### PostgreSQL logical replication

Layer
: database

Watches
: every row change in published tables

Tells
: told

Who
: partly

At
: carried

Why
: partly

Carries
: xid, LSN and commit timestamp; rows grouped by their transaction; an origin name

Orders
: order

Misses
: no role or client of the change

Sources
: pg-logical-messages

Checked on
: 2026-12-07


<a id="pg-mvcc"></a>
### PostgreSQL MVCC

Layer
: database

Watches
: each row version

Tells
: none

Who
: partly

At
: partly

Why
: discarded

Carries
: xmin and xmax: the transactions that made and ended each version - who as a transaction, and order

Orders
: order

Misses
: conflicts end in a serialization failure and the program retries

Sources
: pg-system-columns, pg-isolation

Checked on
: 2026-12-07


<a id="rust-borrow-checker"></a>
### Rust's borrow checker

Layer
: language

Watches
: every place in a program's memory, at compile time

Tells
: none

Who
: carried

At
: carried

Why
: discarded

Carries
: nothing at run time: before the program runs it proves one writer or many readers per place, so no one needs telling; the loans (who, from which point to which) exist only in the compiler

Orders
: veto

Misses
: stops at the process: files, shared mappings and other processes (memmap2 is unsafe); deadlocks are safe Rust

Sources
: rfc-2094-nll, matsakis-polonius, rustbelt, nomicon-races, memmap2-mmap

Checked on
: 2026-12-07


<a id="tree-borrows"></a>
### Tree Borrows (Rust's aliasing model, in Miri)

Layer
: language

Watches
: every memory access through a reference

Tells
: told

Who
: carried

At
: carried

Why
: discarded

Carries
: every access informs every reference, each a state machine over local and foreign reads and writes

Orders
: veto

Misses
: a specification run by a checker; shipped programs carry none of it

Sources
: tree-borrows

Checked on
: 2026-12-07


<a id="pony-capabilities"></a>
### Pony reference capabilities

Layer
: language

Watches
: every reference between actors

Tells
: none

Who
: carried

At
: discarded

Why
: discarded

Carries
: only immutable or isolated values cross between actors: a shared mutable change cannot be written

Orders
: veto

Misses
: inside one language

Sources
: pony-refcaps

Checked on
: 2026-12-07


<a id="singularity-channels"></a>
### Singularity channel contracts

Layer
: kernel

Watches
: every message between processes

Tells
: told

Who
: carried

At
: partly

Why
: carried

Carries
: messages are the only way processes share; ownership of a message moves with it; each channel's contract (the protocol) is checked at compile time

Orders
: order

Misses
: a research OS; every program in Sing#

Sources
: singularity-channels

Checked on
: 2026-12-07


<a id="erlang-actors"></a>
### Erlang processes, links and monitors

Layer
: language

Watches
: a process's mailbox, and the life of processes it monitors

Tells
: told

Who
: partly

At
: discarded

Why
: partly

Carries
: a message carries its sender only if the sender puts it in; a monitor's DOWN carries the pid and the reason of a death

Orders
: order

Misses
: order holds per pair only; an earlier signal may be lost

Sources
: erlang-processes

Checked on
: 2026-12-07


<a id="stm"></a>
### Software transactional memory

Layer
: language

Watches
: variables read and written in a transaction

Tells
: both

Who
: discarded

At
: partly

Why
: discarded

Carries
: retry blocks until a variable read changes; conflicts abort and re-run

Orders
: order

Misses
: hardware TM was withdrawn (TSX, POWER10)

Sources
: harris-stm, kernel-tsx-taa

Checked on
: 2026-12-07


<a id="event-sourcing"></a>
### Event sourcing and CQRS

Layer
: model

Watches
: every change an application makes, as an event

Tells
: told

Who
: carried

At
: carried

Why
: carried

Carries
: each change is an event named by its intent, stored in order; state is read from the events - who and when if the application records them

Orders
: order

Misses
: only the writes that go through the application

Sources
: fowler-event-sourcing, young-cqrs

Checked on
: 2026-12-07


<a id="crdt-automerge"></a>
### CRDTs (Automerge)

Layer
: model

Watches
: every change to a shared document

Tells
: both

Who
: carried

At
: carried

Why
: carried

Carries
: each change holds actor, sequence, time, an optional message and its dependencies

Orders
: order

Misses
: only data types designed to merge

Sources
: automerge-format, shapiro-crdts

Checked on
: 2026-12-07


<a id="provenance-capture"></a>
### Whole-system provenance (PASS, CamFlow)

Layer
: kernel

Watches
: every file and process

Tells
: asked

Who
: carried

At
: carried

Why
: discarded

Carries
: a graph of which process, from which inputs, made each file

Orders
: none

Misses
: history to ask later, nobody told; why needs provenance-aware programs; out of tree

Sources
: pass-2006, camflow

Checked on
: 2026-12-07


<a id="txos"></a>
### OS transactions (TxOS, Windows TxF)

Layer
: kernel

Watches
: system calls inside a transaction

Tells
: both

Who
: discarded

At
: partly

Why
: partly

Carries
: changes published to the rest of the system at commit, together

Orders
: order

Misses
: TxOS covered 150 of 303 calls and stayed a prototype; TxF deprecated for its complexity

Sources
: txos-2009, ms-txf-deprecated

Checked on
: 2026-12-07


<a id="git-history"></a>
### Git history (as this base keeps it)

Layer
: model

Watches
: every change to a repository

Tells
: asked

Who
: carried

At
: carried

Why
: carried

Carries
: author, committer, time and message on every commit; in this base also Landed-by: 32 of 33 commits on main (our-own-case.md)

Orders
: order

Misses
: nobody is told: others fetch

Sources
: fowler-event-sourcing

Checked on
: 2026-12-07
