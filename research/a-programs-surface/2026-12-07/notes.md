Notes of the four read-only researches behind a-programs-surface, 2026-12-07, condensed. The rows hold the
findings (tad q about --subject a-programs-surface); this keeps what the rows were taken from.

## 1. The surfaces of a Linux program
About 130 surfaces, in six kinds by what crosses: bytes copied; pages shared; handles and authorities; events and
synchronisation; ambient state; code loaded. When: at birth (exec), in life, at death, imposed from outside.
The kernel offers few transports (files, pipes, sockets, shared memory, ioctl, signals, ~8 kernel objects); every
protocol with a declared schema rides on top in userspace (D-Bus signatures, varlink IDL, Wayland XML, XCB,
SPA POD, AIDL, netlink YAML). Below it the uapi C structs are the only types. Not "a region plus how to read
it": events (signals, exit status, eventfd, inotify), synchronisation (futex, locks, fences), authorities (fd
passing, pidfd, peer credentials, capabilities), ambient context (cwd, namespaces, credentials), code (ld.so,
seccomp, BPF), imposed state (scheduling, faults, OOM), and in-band protocols (terminal escapes). 62 rows
recorded, families merged; the rest named in the researcher's table, sources man-pages 6.20 read locally.
Open: exact kernel releases of SCM_PIDFD, PIDFD_GET_INFO, the core-dump socket; whether the list is closed
(grep a kernel tree for anon_inode_getfd would make it checkable).

## 2. The thesis tested
Holds: underneath everything is buffers moved (splice/sendfile move pages; argv is a copied region); the fd is
already the uniform handle; transport has been an OS piece before (Plan 9 import/exportfs, QNX Qnet, Mach
netmsgserver, Amoeba, Erlang) and is being pulled out of programs today (socket activation, kTLS, sidecars, Dapr);
the end-to-end argument favours a dumb pluggable transport. Breaks: ordering (a region has none; Lamport),
latency (3-6 orders of magnitude; fixes change the interface - Waldo), partial failure (decisive: mmap over NFS
gives SIGBUS or hangs; Overnet collapsed errors to PEER_CLOSED), backpressure (a stream needs it, a region has
no flow), identity and authority (an fd is a capability locally, does not cross the network; Qnet does not
authenticate; confused deputy), lifetime (MSG_ZEROCOPY completions, leases, Release), value vs stream, mutability
(torn reads, TOCTOU; memfd seals exist for this; DSM lost to message passing), schema evolution (field numbers,
Hyrum's law). "Only HTTP got contracts": no - D-Bus, varlink, protobuf, AsyncAPI, WIT, Wayland XML have them;
argv, env, files, pipes and shared memory do not, and almost no contract states failure, order, lifetime or
authority. Refined: a surface is a value (sealed region), a stream, or a capability, each with a schema with
evolution rules and declared semantics; transport is a plug for what keeps its semantics; transparent only for
immutable values - make local behave like remote (Erlang), never the reverse.

## 3. The systems that tried
Built in pieces, never whole. Closest: Zenoh with iceoryx2 under it (one API, shm or network by configuration, a
library, no schema); Fuchsia (FIDL + VMOs + Overnet, which could not carry VMOs and was replaced by FDomain);
Arrow IPC + Dissociated IPC ("these bytes, with this schema", metadata and body by separate transports, a draft);
Android Binder + FMQ (typed call sets up, shared ring carries, readers cannot write; local only); Singularity
(contract-typed channels, zero-copy safe by single ownership, a safe language end to end, no network). Lessons:
shared memory with an untrusted peer is TOCTOU (Varda; MMCaps 2026 remaps on send); remote is not local (Waldo,
CORBA); zero-copy wants fixed or self-contained layouts (ROS 2, iceoryx); transparency came with total trust
(Qnet, Erlang) or with lost errors (Overnet); brokers cost 1.4-2.1 ms a call (Dapr) and up to 185% (meshes).

## 4. The Rust building blocks
Every piece exists except the one argenv would add: layout (zerocopy, bytemuck, rkyv - no evolution), evolvable
formats wanting an IDL first (capnp, flatbuffers, protobuf), schema emitted from Rust (zbus introspection, zlink
varlink IDL at compile time, facet's const SHAPE), shared memory (iceoryx2 typed services, memfd crate with seals),
one API local and remote (zenoh, no schema). argenv's ARCHITECTURE already holds the shape: a binding says where an
input may arrive, an adapter resolves it. A declaration: one key, doors arg / env / cfg / region / stream /
method / socket / remote, each with direction (given or offered) and semantics. Hardest: layout and evolution
together; a live region's life and trust; transparency only partly real (naming across iceoryx2, zenoh, varlink,
systemd must be one rule). Versions read on crates.io 2026-12-07: iceoryx2 0.10.1, zenoh 1.10.2, zlink 0.9.1,
zbus 6.6.0, capnp 0.28.4, rkyv 0.8.18, zerocopy 0.8.66, memfd 0.6.6, nu-plugin 0.117.0.

## 5. The author's second turn: the command line as a remnant (two more researches, same day)
History: the line-at-a-time, text-on-paper form came from 150-baud teletypes and kilobytes of core (Ritchie;
Pike & Kernighan 1984; Stephenson); Snover 2002: the text model reflects the technology of its time. But pipes and
McIlroy's maxims were a design for composition, not a limit. What the CLI gives now: composition, automation, a
record, thin links, CI, agents (Scale 2026: frontier agents about equal via CLI or MCP). Where it rubs: printed
text as an unsigned contract (Hyrum; Snover 2008) - git porcelain, --json, jc, libxo bolted on; precedence re-coded
per program (clig.dev); secrets in ps and /proc; ARG_MAX; one sealed value at start. Verdict: history right on the
form, wrong that the surface is friction to remove; right that it must not be first or the source of truth.
Who moved past it: (b) typed surface first, CLI rendered, is what lasted - systemd *ctl over varlink (NEWS
261-263), PowerShell, CLIM, App Intents, AWS CLI, clap derive; (c) no CLI (Smalltalk, Genera, notebooks) lived only
in closed worlds and added one back; (a) CLI first holds at the boundary between strangers. Lessons: generated is
complete but not humane (AWS s3 over s3api); declared beside the code drifts (AppleScript); a typed surface loses
for agents only when loaded eagerly (Anthropic code execution: 150k to 2k tokens).
