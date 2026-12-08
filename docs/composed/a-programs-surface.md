# A program's surface

**The question.** A running program takes and gives in dozens of ways: its arguments and environment, files, pipes, sockets, shared memory, signals, buses. Each has its own rules, and almost none says what its bytes mean - on the author's machine 3,635 shared memory mappings and 730 pipes are open, and nothing can be asked what is in them. The author asks whether all of it is one thing - a piece of memory plus how to read it - and whether reaching another machine should be a part of the OS rather than of every program.

**The answer.** Half right, and the half that holds is enough. Underneath, the kernel does move pieces of memory around, and most of that is unlabelled. So a program should say, once in its own code, what it offers and takes - a value, a stream of values, or a reference it lets others call - and also what happens when the other side fails, who may read it and who frees it. On one machine the kernel already hands a sealed piece of memory to another program; nothing new is needed. Reaching another machine is a separate, explicit choice, because a network can fail halfway and memory cannot. And the command line, the surface every program has today, stops being the definition: it becomes one rendering of that declaration, kept because people, scripts and agents use it, never again the only contract.

**What comes next.** argenv, the crate that already declares a program's arguments and environment, grows a door a program offers, with its kind and its semantics; a test written today fails until it does. Then the command line becomes one rendering of that declaration - beside a typed varlink door and a description an agent reads door by door - so it can no longer drift. Then a program's real open surfaces are read as a table and compared with what it declares; then our own programs' surfaces are counted, and only if some must cross machines is the network plug measured.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q a-programs-surface`, 2026-12-08) - 62 surfaces, 45 systems, 152 sources, each read on the day it names. It builds on [what a script needs](needs.md), [the OS described as data](os-data.md) and [every program an actor](actors.md).*

## 1. The thesis, and what survives of it

The author's picture: every surface is a piece of memory plus how to read it, and reaching another machine is a plug of the OS, not of the program. Left, as he drew it; right, what holds after the field was read.

```mermaid
flowchart LR
    subgraph thesis["The thesis"]
        direction TB
        p1["a program"] --> r1[("a region of memory<br/>+ how to read it")]
        r1 --> plug1{{"one plug of the OS<br/>local or network,<br/>the program never knows"}}
        plug1 --> o1["any other program,<br/>here or far"]
    end
    subgraph kept["What survives"]
        direction TB
        p2["a program declares once, in Rust<br/>(argenv grown)"] --> doors["doors of one key"]
        doors --> v["value<br/>sealed region"]
        doors --> st["stream<br/>order + backpressure + end"]
        doors --> cap["capability<br/>a reference you call"]
        sem[["semantics on every door:<br/>order · on failure · who releases · who may read"]]
        v & st & cap --- sem
        sem --> loc["locally: sealed memfd, descriptor,<br/>varlink call - the kernel's own plug"]
        sem --> rem["remotely: an explicit binding<br/>that says how it fails"]
        other["events, context, code<br/>(not data)"] -.-> needs["declared as needs,<br/>bound as actors"]
    end
    thesis ==>|"tested against<br/>62 surfaces, 32 systems"| kept
    classDef broke fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827
    classDef gap fill:#fef3c7,stroke:#b45309,color:#111827
    class plug1 broke
    class sem,doors new
    class rem gap
```

*What to see: the red plug is where the thesis breaks - a network can fail halfway, be slow, and lose who is asking, and memory cannot. The blue part is new: the semantics a region alone does not carry. The amber binding is decided later, by a measure.*

## 2. Every surface of a program, on two axes

Rows: what crosses between the program and the rest. Columns: when. 62 surfaces as Linux has them, families merged; each lands in about one cell. Two axes rather than one list because the cells say what to do: the birth column is what can be bound before a program starts; the rows below the first two are not data, so a region cannot carry them.

| what crosses \ when | at birth (exec) | while it runs | at death | done to it |
|---|---|---|---|---|
| **Bytes copied** | argv · auxiliary vector · configuration files · environment (envp) | /proc, /sys and other kernel filesystems · D-Bus · FUSE (a filesystem served by a program) · IP sockets (TCP, UDP, SCTP, MPTCP; QUIC in userspace) · System V and POSIX message queues · Wayland · X11 · another process's memory · binder · clipboard and drag-and-drop · extended attributes · ioctl on device nodes · kernel keyrings · logs (journald, syslog, kmsg) · netlink · perf events, ptrace, audit · pipes and FIFOs · regular files and directories · splice, vmsplice, sendfile, copy_file_range · terminal (tty, pty) · unix sockets · varlink · vsock, packet, AF_XDP, AF_ALG, CAN, Bluetooth, qrtr | core dump | - |
| **Pages shared** | - | CXL memory · PipeWire · RDMA memory regions · System V and POSIX shared memory · device registers and DMA (VFIO, UIO, /dev/mem) · dma-buf and GPU buffers · io_uring and other kernel rings · memfd and seals · rseq, vDSO data, robust futex list · shared file mapping (mmap MAP_SHARED) · userfaultfd | - | - |
| **Rights passed** | inherited descriptor table (stdin, stdout, stderr and the rest) · service environment: socket activation, notify socket, credentials directory | descriptor passing (SCM_RIGHTS) · detached mounts and file handles · peer credentials (SO_PEERCRED, SCM_PIDFD) · pidfd · portals, polkit, logind, accessibility · ptrace and seccomp user notification | - | - |
| **Events and synchronisation** | - | eventfd, timerfd, signalfd, epoll, pressure triggers · futex, locks, semaphores, fences · inotify, fanotify · sd_notify · signals · syscall results and errno · watch_queue | exit status | - |
| **Context** | credentials and capabilities · cwd, root, umask, rlimits, scheduling, signal mask, personality · namespaces and cgroup | - | - | scheduling, faults, OOM kill, freezing, clock steps |
| **Code loaded** | dynamic linker and loaded libraries · seccomp filter, Landlock domain, LSM label · the executable image | - | - | - |

### Is each a region plus how to read it?

```mermaid
pie showData title The thesis, surface by surface
    "yes - a region and a schema say it all" : 12
    "partly - order, failure or authority left out" : 29
    "no - not data at all" : 21
```

| what crosses | yes | partly | no | contract today: none / a convention / a kernel C struct / a schema that can be asked |
|---|---|---|---|---|
| Bytes copied | 10 | 18 | 0 | 7 / 9 / 6 / 6 |
| Pages shared | 2 | 9 | 0 | 6 / 1 / 3 / 1 |
| Rights passed | 0 | 1 | 7 | 1 / 2 / 4 / 1 |
| Events and synchronisation | 0 | 0 | 8 | 0 / 3 / 5 / 0 |
| Context | 0 | 0 | 4 | 1 / 0 / 3 / 0 |
| Code loaded | 0 | 1 | 2 | 0 / 0 / 3 / 0 |

*What to see: only the first two rows are data; of those, most surfaces leave something out - order, failure, who may read. And only 8 of 62 carry a shape a tool can ask; arguments, environment, files, pipes, sockets and shared memory carry none.*

<details><summary><b>Bytes copied</b> (28) - read, write, send: the bytes are copied in or out</summary>

| Surface | What it is | Held by | Reach | Contract today | Region + schema? | What it carries beyond |
|---|---|---|---|---|---|---|
| **argv** | Strings placed on the new stack by execve, the program's arguments | kernel (execve) | tree | convention: getopt habits, a man page; argenv declares it in Rust and emits a JSON contract | yes | nothing - a value copied once and never changed |
| **auxiliary vector** | Key/value pairs from the kernel at exec: hardware capabilities, page size, 16 random bytes, the vDSO's address | kernel (execve) | process | abi: AT_* constants in the uapi headers | yes |  |
| **configuration files** | Files under /etc, XDG directories and drop-ins a program reads at start or on reload | convention over files | machine | convention: a few formal grammars (systemd units, TOML); JSON Schema for some; argenv plans a Cfg binding | yes | which file wins, and in what order, is a convention of each program |
| **environment (envp)** | NAME=VALUE strings on the new stack, inherited by every child unless removed | kernel (execve) | tree | convention: each variable documented on its own, if at all; argenv declares it | yes | flows to every descendant: an ambient channel nobody declared |
| **/proc, /sys and other kernel filesystems** | Files the kernel answers on read: process state, devices, cgroups, tracing | kernel | machine | convention: sysfs: one value per file; procfs: ad hoc text; netlink YAML for some | partly | a read is a question asked now; the answer can change between two reads |
| **D-Bus** | A message bus over unix sockets: method calls, signals and properties on named objects, through a broker | dbus-broker or dbus-daemon | machine | schema: type signatures; introspection XML each object serves | partly | calls, signals over time, descriptors passed, a broker that decides who may talk |
| **FUSE (a filesystem served by a program)** | File operations on a mount answered by a userspace daemon through /dev/fuse | kernel and a daemon | machine | abi: FUSE opcodes | partly | any file read may block on another program |
| **IP sockets (TCP, UDP, SCTP, MPTCP; QUIC in userspace)** | Connections and datagrams to another machine; TLS in the program or offloaded to the kernel (kTLS) | kernel network stack | network | none: none at this layer; the protocol above may have one (OpenAPI, protobuf, AsyncAPI) | partly | partial failure, latency, order per connection only, backpressure (TCP window), identity by address - ambient |
| **System V and POSIX message queues** | Discrete messages with a type or a priority, kept by the kernel until read | kernel | machine | none: the type is an integer | partly | messages with order and a bound |
| **Wayland** | An object protocol between a program and the compositor over a unix socket; pixels in shared memory or GPU buffers passed as descriptors | compositor | machine | schema: protocol XML | partly | objects with lifetimes, events, frames timed by the compositor |
| **X11** | A request/reply protocol to the X server, local or over the network, with shared pages for pixels | X server | network | schema: XCB XML | partly | any client may read any other's input (no authority between clients) |
| **another process's memory** | Reading or writing another process's memory with ptrace, process_vm_readv or /proc/PID/mem | kernel, gated by ptrace access | machine | none: raw memory; debug info (DWARF, BTF) at best | yes | the region thesis taken literally - and why it is gated: it needs full authority over the other |
| **binder** | Typed calls between processes with object references and descriptor passing, the receiver's buffer mapped by the kernel | kernel binder, servicemanager | machine | schema: AIDL / HIDL | partly | object references (capabilities) and death notices |
| **clipboard and drag-and-drop** | A selection offered by MIME type; the data moved through a pipe from the owner when asked | compositor or X server | machine | convention: MIME types | partly | an offer first, bytes later, only while the owner lives |
| **extended attributes** | Name/value pairs attached to an inode | VFS | machine | convention | yes |  |
| **ioctl on device nodes** | A command per driver on a /dev node, its argument a C struct: terminals, input, GPU, KVM, sound, video | drivers | machine | abi: per driver, in the uapi headers | partly | a call with effects on hardware |
| **kernel keyrings** | Secrets held by the kernel, found and read by id | kernel | process | convention | partly | who may read is the point |
| **logs (journald, syslog, kmsg)** | Lines or KEY=VALUE fields sent to the logging daemon | systemd-journald | machine | convention: journal fields, MESSAGE_ID | yes |  |
| **netlink** | Type-length-value messages between the kernel and processes: routing, uevents, audit | kernel | machine | schema: netlink YAML specs (kernel-ynl) for newer families | partly | messages, async, multicast groups |
| **perf events, ptrace, audit** | What a program does, observed from outside: counters, samples in a shared ring, syscalls | kernel | machine | abi | partly |  |
| **pipes and FIFOs** | An ordered byte stream through a kernel buffer, one end writes, the other reads; a FIFO is one with a name | kernel (pipefs) | tree | none: none - except where a shell gives it one (PowerShell, nushell) | partly | a stream: ordered, unbounded, blocks when full (backpressure), ends with EOF or SIGPIPE |
| **regular files and directories** | read, write and directory listing on a filesystem inode, through the page cache | kernel VFS and the filesystem | machine | none: at best a MIME type or a magic number | yes | a name in a shared tree (ambient authority); over NFS a read can hang or fail |
| **splice, vmsplice, sendfile, copy_file_range** | Moving pages between descriptors inside the kernel, without copying through the program | kernel | machine | none | yes | proof the kernel already moves regions, not bytes |
| **terminal (tty, pty)** | A device pair with a line discipline; modes and window size by ioctl, colours and queries as escape codes inside the bytes | kernel tty | machine | convention: ECMA-48 escapes, termios | partly | a protocol inside a stream, a state machine, not a layout |
| **unix sockets** | Stream, datagram or seqpacket connections between processes on one machine, by path, abstract name or as an unnamed pair | kernel (af_unix) | machine | none: none at this layer: D-Bus, varlink, Wayland ride on it | partly | a stream or messages, with order and backpressure; also carries rights (descriptors, credentials) |
| **varlink** | JSON method calls over a unix socket, the interface declared in an IDL the service serves | the service itself (systemd's daemons) | machine | schema: varlink IDL, served by GetInterfaceDescription; a registry under /run/varlink | partly | calls; streams only as 'more' replies; no rights passed in the IDL |
| **vsock, packet, AF_XDP, AF_ALG, CAN, Bluetooth, qrtr** | Socket families for a VM's host, raw frames, kernel crypto, buses and modems | kernel | vm | abi | partly | each a transport of its own with its own failure and order |
| **core dump** | The memory image written on a crash, to a file or to systemd-coredump | kernel, systemd-coredump | machine | abi: ELF core | yes | the program's whole memory as a region - read with its debug info as the schema |

</details>

<details><summary><b>Pages shared</b> (11) - the same pages mapped in both: mmap, memfd, rings, device buffers</summary>

| Surface | What it is | Held by | Reach | Contract today | Region + schema? | What it carries beyond |
|---|---|---|---|---|---|---|
| **CXL memory** | Memory shared or pooled across hosts, seen as DAX devices or NUMA nodes | cxl driver | network | none | partly | coherence across hosts is specified (CXL 3) but not in devices reported so far |
| **PipeWire** | A graph of audio and video nodes: control over a unix socket, the media in shared buffers | pipewire daemon | machine | schema: SPA POD types | partly | real time: buffers by deadline |
| **RDMA memory regions** | Registered memory another machine reads or writes without this CPU | rdma-core, ib_uverbs | network | none | partly | one-sided reads within a rack; completions and failures on queues |
| **System V and POSIX shared memory** | Named shared segments in the ipc namespace or /dev/shm | kernel | machine | none | partly | who writes when, who removes it |
| **device registers and DMA (VFIO, UIO, /dev/mem)** | A device's memory or physical memory mapped into the program | vfio, kernel | machine | convention: the device's datasheet | partly | a write is an action on hardware |
| **dma-buf and GPU buffers** | Device buffers shared between drivers and processes as descriptors, guarded by fences | kernel dma-buf, DRM | machine | none: format and modifier said elsewhere (Wayland) | partly | a handle and a fence come with the pages |
| **io_uring and other kernel rings** | Submission and completion rings shared with the kernel; perf, packet and XDP rings likewise | kernel | process | abi | partly | order and completion, read by both sides |
| **memfd and seals** | An anonymous file passed as a descriptor and mapped by the receiver; seals forbid growing, shrinking or writing | kernel shmem | machine | none: seals promise the bytes stay still, not what they mean | yes | nothing once sealed: the thesis's own primitive - a sealed region plus a schema |
| **rseq, vDSO data, robust futex list** | Words in the program's memory the kernel writes or reads on its own | kernel | process | abi | yes |  |
| **shared file mapping (mmap MAP_SHARED)** | The page cache of a file mapped into several processes at once | kernel mm | machine | none | partly | no order (needs a futex or a lock), torn reads, SIGBUS when the file shrinks or its server goes |
| **userfaultfd** | A process fills its own page faults from a handler | kernel | process | abi | partly | a region filled on demand - lazy, may fail |

</details>

<details><summary><b>Rights passed</b> (8) - a descriptor, a credential, a capability: what the receiver may then do</summary>

| Surface | What it is | Held by | Reach | Contract today | Region + schema? | What it carries beyond |
|---|---|---|---|---|---|---|
| **inherited descriptor table (stdin, stdout, stderr and the rest)** | Every descriptor opened without close-on-exec passes to the new program; 0, 1 and 2 by convention are its input, output and errors | kernel | tree | convention: fd 0, 1, 2 by habit; socket activation names the rest (LISTEN_FDNAMES) | no | a right to an object, not bytes; what it points to is decided by the parent |
| **service environment: socket activation, notify socket, credentials directory** | systemd hands a service ready sockets (LISTEN_FDS), a socket to report state (NOTIFY_SOCKET), a read-only directory of secrets and settings, and its directories | systemd (pid 1) | machine | convention: documented variables and keys in systemd's man pages | partly | transport set up by the OS - the program gets a descriptor, not an address |
| **descriptor passing (SCM_RIGHTS)** | A descriptor duplicated into the peer over a unix socket | af_unix | machine | none | no | a capability: the right to an object, unforgeable |
| **detached mounts and file handles** | A mount or a file reference handed to another process as a descriptor or bytes | kernel | machine | abi | no |  |
| **peer credentials (SO_PEERCRED, SCM_PIDFD)** | The kernel vouches for who is at the other end of a unix socket | af_unix | machine | abi | no | identity, which no region can carry |
| **pidfd** | A stable handle to a process: signal it, wait for it, take a descriptor from it, enter its namespaces | kernel (pidfs) | machine | abi | no | a reference to a living thing |
| **portals, polkit, logind, accessibility** | Desktop daemons over D-Bus that grant files, devices and rights to a program | daemons over D-Bus | machine | schema: D-Bus interfaces | no | authority granted, often as a descriptor |
| **ptrace and seccomp user notification** | One process controls another, or answers its syscalls and injects descriptors | kernel | machine | abi | no | control |

</details>

<details><summary><b>Events and synchronisation</b> (8) - that something happened, or wait until it does: no payload, or one word</summary>

| Surface | What it is | Held by | Reach | Contract today | Region + schema? | What it carries beyond |
|---|---|---|---|---|---|---|
| **eventfd, timerfd, signalfd, epoll, pressure triggers** | Counters, timer expiries, signals and readiness made into descriptors a program can wait on | kernel | machine | abi | no | time and readiness |
| **futex, locks, semaphores, fences** | Waiting and waking on a word in shared memory, advisory and mandatory locks, counters, GPU fences | kernel | machine | abi | no | order and time over a shared region: the protocol a region lacks |
| **inotify, fanotify** | Filesystem changes delivered as reads; fanotify can also allow or deny an access | kernel | machine | abi | no | that something changed, and when; fanotify a decision |
| **sd_notify** | Datagrams to the service manager: ready, status, watchdog, store these descriptors | systemd | machine | convention: documented keys | no | a report of state at a time, and a liveness signal |
| **signals** | Asynchronous notices to a process; standard ones coalesce and carry nothing, realtime ones queue with one word | kernel | machine | convention: the meaning of each signal by habit (SIGHUP: reload) | no | that and when something happened; interrupts the program |
| **syscall results and errno** | Each call's return value and error number - including denials by seccomp or an LSM | kernel | process | abi | no | failure, as a value |
| **watch_queue** | Kernel notifications (key changes) read from a special pipe | kernel | machine | abi | no |  |
| **exit status** | Eight bits, or the signal that killed it, reported to the parent or a pidfd when the process ends | kernel | tree | convention: 0 is success; sysexits.h; argenv can list exit statuses | no | the end of a program, and its outcome |

</details>

<details><summary><b>Context</b> (4) - inherited or imposed state that changes what the other surfaces mean</summary>

| Surface | What it is | Held by | Reach | Contract today | Region + schema? | What it carries beyond |
|---|---|---|---|---|---|---|
| **credentials and capabilities** | User and group ids, supplementary groups and capability sets the process runs with | kernel | tree | abi | no | authority: decides what every other surface may do |
| **cwd, root, umask, rlimits, scheduling, signal mask, personality** | Attributes inherited across fork and exec that shape how the program's calls behave | kernel | tree | abi | no | context, not content |
| **namespaces and cgroup** | Which mount, pid, net, ipc, uts, user, cgroup and time namespace the process sees, and the cgroup that limits it | kernel | tree | abi | no | changes what a name means: the same path is another file in another mount namespace |
| **scheduling, faults, OOM kill, freezing, clock steps** | What the kernel or the machine does to a running program: preempt, fault, kill, freeze, step its clock | kernel, machine | process | none | no | seen only as time passing or a fault |

</details>

<details><summary><b>Code loaded</b> (3) - behaviour put into the program: the loader, libraries, filters</summary>

| Surface | What it is | Held by | Reach | Contract today | Region + schema? | What it carries beyond |
|---|---|---|---|---|---|---|
| **dynamic linker and loaded libraries** | ld.so loads shared libraries into the process from paths the environment can change (LD_PRELOAD, LD_LIBRARY_PATH), and dlopen loads plugins later (NSS, PAM, modules) | ld.so, libc | machine | abi: ELF symbols and versions | no | behaviour injected into the program |
| **seccomp filter, Landlock domain, LSM label** | A BPF program judging every syscall, sandbox rules and a security label, inherited and irremovable | kernel, LSM | tree | abi | no | behaviour and authority, not data |
| **the executable image** | The ELF file (or script with a shebang) execve loads: headers, interpreter, segments | kernel (execve, binfmt) | machine | abi: ELF | partly | it is executed, not read: the schema is the CPU |

</details>

## 3. Few transports, many protocols - and where the schemas live

The kernel gives a handful of ways to move bytes; every protocol with a declared shape rides on top of one, in userspace. Arrows: rides on.

```mermaid
flowchart BT
    dbus["D-Bus<br/><i>schema</i>"]
    ioctl["ioctl on device nodes<br/><i>abi</i>"]
    regular_files["regular files and directories<br/><i>none</i>"]
    unix_sockets["unix sockets<br/><i>none</i>"]
    wayland["Wayland<br/><i>schema</i>"]
    desktop_services["portals, polkit, logind, accessibility<br/><i>schema</i>"] --> dbus
    terminal["terminal (tty, pty)<br/><i>convention</i>"] --> ioctl
    fuse["FUSE (a filesystem served by a program)<br/><i>abi</i>"] --> regular_files
    dbus["D-Bus<br/><i>schema</i>"] --> unix_sockets
    fd_passing["descriptor passing (SCM_RIGHTS)<br/><i>none</i>"] --> unix_sockets
    journald_syslog["logs (journald, syslog, kmsg)<br/><i>convention</i>"] --> unix_sockets
    peer_credentials["peer credentials (SO_PEERCRED, SCM_PIDFD)<br/><i>abi</i>"] --> unix_sockets
    pipewire["PipeWire<br/><i>schema</i>"] --> unix_sockets
    sd_notify["sd_notify<br/><i>convention</i>"] --> unix_sockets
    varlink["varlink<br/><i>schema</i>"] --> unix_sockets
    wayland["Wayland<br/><i>schema</i>"] --> unix_sockets
    x11["X11<br/><i>schema</i>"] --> unix_sockets
    clipboard["clipboard and drag-and-drop<br/><i>convention</i>"] --> wayland
    classDef schema fill:#dcfce7,stroke:#15803d,color:#111827
    classDef bare fill:#f3f4f6,stroke:#6b7280,color:#111827
    class dbus,desktop_services,pipewire,varlink,wayland,x11 schema
    class clipboard,fd_passing,fuse,ioctl,journald_syslog,peer_credentials,regular_files,sd_notify,terminal,unix_sockets bare
```

*What to see: green has a schema that can be asked, grey has none. The schemas are all above the line; the transports under them carry bytes nobody declared.*

## 4. What a running machine holds

**Measured: a running desktop holds more shared mappings (3,635) than sockets and pipes together (2,445), and almost none of what it holds carries a contract anyone can ask**

On the author's machine (CachyOS, kernel 7.3.7, systemd 262.2), 637 processes, the user's own readable: 7,341 descriptors - 1,715 sockets, 730 pipes, 672 memfds, 166 in /dev/shm (133 already unlinked, alive only by the descriptor), 849 device nodes, 454 eventfds, 118 pidfds, 21 io_urings; 3,635 shared mappings (1,341 memfd). Contracts that can be asked: 172 well-known D-Bus names (introspection), 30 varlink sockets and a 24-entry varlink registry. The author is right that the region is already the common case and that most of it is uncontracted; root's daemons and what flows through each socket were not counted.

The counts and the commands: [measure.txt](../../research/a-programs-surface/2026-12-07/measure.txt). Ask: `tad q row --id a-desktop-holds-regions-uncontracted`

## 5. The thesis tested, dimension by dimension

**The author's thesis holds for sealed values and breaks on partial failure, backpressure, authority and lifetime; contracts exist beyond HTTP but almost none states those semantics**

Holds: the kernel moves buffers (splice, sendfile); the descriptor is already the uniform handle; transport has been an OS plug (Plan 9, QNX Qnet, Mach netmsgserver, Amoeba, Erlang) and is being pulled out of programs now (socket activation, kTLS, sidecars, Dapr); the end-to-end argument favours a dumb transport. Breaks, by dimension: order (a region has none), latency (3-6 orders; fixes change the interface), partial failure (decisive: mmap over NFS gives SIGBUS, Overnet lost its errors), backpressure (streams need it), authority (a descriptor is a capability only on one machine), lifetime (who releases), value vs stream, mutability (torn reads, TOCTOU), evolution. Already so, uncontracted: partly - contracts exist for D-Bus, varlink, gRPC, AsyncAPI, WIT, Wayland, not only HTTP; what lacks them is argv, env, files, pipes and shared memory, and what nearly every contract lacks is failure, order, lifetime and authority. Survives: a surface is a value, a stream or a capability, each with a schema and declared semantics; transport is a plug for what keeps those semantics; local made to behave like remote, never the reverse.

Ask: `tad q row --id the-region-thesis-tested`

## 6. Who tried, by where the network lives and what crosses

Rows: where reaching another machine lives. Columns: what crosses between programs. Each cell names the systems; each row and column carries the ruling on its whole group.

| | a copy *(adopt)* | a shared region *(adopt)* | a handle (capability) *(adopt)* | a stream *(learn)* |
|---|---|---|---|---|
| **A part of the OS** *(learn)* | Amoeba · Erlang / BEAM distribution · QNX Neutrino and Qnet | RDMA and CXL shared memory | Fuchsia component framework and FIDL · Mach ports and the netmsgserver · Socket activation and kTLS (transport handed to the program) | Plan 9 / 9front |
| **A library in each program** *(learn)* | Cap'n Proto · DDS and ROS 2 · Eclipse Zenoh · gRPC and protobuf · systemd Varlink interfaces (io.systemd.*) | Apache Arrow IPC, Flight and Dissociated IPC · iceoryx2 | - | - |
| **A broker between programs** *(leave)* | D-Bus (dbus-broker) · Dapr · Service meshes (Envoy, Linkerd, Istio ambient) | - | - | - |
| **Local only** *(adopt)* | Nushell · OpenAPI and AsyncAPI · WebAssembly Component Model, WIT, WASI | Android Binder, AIDL and Fast Message Queue · Flow-IPC · Genode and Sculpt OS · MMCaps · Multics single-level store · Singularity and Midori · Twizzler · seL4 with Microkit / CAmkES | Chromium Mojo and ipcz · Unix descriptors: sealed memfd passed by SCM_RIGHTS | Redox OS |

```mermaid
flowchart LR
    q(["these bytes, with this schema,<br/>served here or far"])
    q --> zen["Zenoh + iceoryx2<br/>one API, shm or network<br/><i>a library, no schema</i>"]
    q --> fu["Fuchsia FIDL + VMO + Overnet<br/><i>an OS; VMOs could not cross,<br/>replaced by an explicit remote end</i>"]
    q --> ar["Arrow IPC / Dissociated IPC<br/><i>schema travels with the bytes;<br/>a draft</i>"]
    q --> an["Android Binder + FMQ<br/><i>typed call sets up a shared ring;<br/>local only</i>"]
    q --> si["Singularity<br/><i>typed channels, one owner;<br/>a safe language, no network</i>"]
    q --> p9["Plan 9, QNX, Mach, Erlang<br/><i>the OS plug - on trusted<br/>machines, or hiding failure</i>"]
    classDef near fill:#dbeafe,stroke:#1d4ed8,color:#111827
    class zen,fu,ar,an,si near
```

*What to see: none of the 32 made schema'd regions plus a network plug part of an OS. The ones that came nearest are drawn above, each with the piece it lacked.*

- **A broker between programs** (transport) - leave: Sidecars and buses between programs: transport pulled out, at 1.4-2.1 ms a call (Dapr) and up to 185% latency (meshes); remote D-Bus never matured. A broker in every path is the cost the thesis wants to avoid.
- **A library in each program** (transport) - learn: Zenoh, iceoryx2's tunnel, DDS, gRPC, Cap'n Proto, varlink over ssh: one library in each program, local or remote by configuration - the nearest working form of the thesis. None carries the schema and the semantics together (Zenoh carries an encoding tag). The remote binding is chosen among them by a measure, not now.
- **Local only** (transport) - adopt: The local half needs no transport of ours: Android's FMQ, seL4's LionsOS, Singularity and sealed memfd over SCM_RIGHTS show a region set up once by a typed call and then read in place. This is where one starts.
- **A part of the OS** (transport) - learn: Plan 9, QNX, Mach, Amoeba, Erlang, Fuchsia's Overnet: transport as a part of the OS worked each time, and each time only for trusted machines or by hiding failure - Overnet was replaced by an explicit remote endpoint, Qnet does not authenticate, Erlang's nodes trust each other fully. We take the shape (the program never sees the wire) and leave the transparency. Socket activation is the plug that holds today, for binding.
- **a copy** (passes) - adopt: Copying is what crosses machines, what WASI chose at every boundary and what varlink and nushell do; for small values it costs less than setting up a region.
- **a handle (capability)** (passes) - adopt: A descriptor passed is a capability: Fuchsia, Mojo, Binder and Unix fds carry authority with the reference - the answer to who may read, which no region can carry.
- **a shared region** (passes) - adopt: Adopted for values that are sealed (memfd seals, single ownership as in Singularity) and set up by a typed call (Android FMQ); a shared mutable region stays inside one program's failure domain - TOCTOU (Varda, MMCaps) and DSM's history say so.
- **a stream** (passes) - learn: Plan 9 and Redox made everything a stream of file operations and lost the shape: each service's format was its own convention. A stream door must declare its schema and backpressure.
- **idl** (contract) - learn: An IDL written first (FIDL, .capnp, .proto, AIDL, WIT) gives the best evolution rules but is a second artifact beside the code; argenv's rule is one artifact. Emit an IDL from the Rust declaration (as zlink and zbus do), never write one by hand.
- **language-types** (contract) - adopt: The Rust type is the contract, as in iceoryx2, Singularity, zlink and argenv - emitted as a document other languages can check.
- **Local only** (contract) - leave: Plan 9, Redox, Zenoh, Twizzler, raw memfd: bytes without a declared shape is the mess the author names.
- **self-describing** (contract) - learn: Arrow carries the schema with the data: the reader needs no prior contract, at a size and parse cost; useful for a remote value, not needed locally.

Ask: `tad q candidates --family ipc-and-transport`, `tad q rulings --question a-programs-surface`

<details><summary><b>A part of the OS</b> (8) - the program never sees the wire: Plan 9, QNX, Mach, Erlang, Fuchsia's Overnet, socket activation</summary>

| Name | What it passes and types | Crosses | Contract | Where it broke, or what was learned | Stance |
|---|---|---|---|---|---|
| Amoeba | location-transparent RPC, objects named by sparse capabilities | copy | idl | Point-to-point RPC was not enough, they needed multicast; stayed a research system | **learn** Authority carried with the name across machines |
| [Erlang / BEAM distribution](https://www.erlang.org/) | terms copied between processes, pids location-transparent | copy | none | Ambient total trust: the cookie is not security, a connected node has full access; full mesh by default | **learn** Works because local behaves like remote: async sends, links, monitors, nodedown - never remote like local |
| Fuchsia component framework and FIDL | component manifests with typed capabilities routed by use/offer/expose along an instance tree; FIDL typed IPC with generated bindings incl. Rust | handle | idl | Overnet proxied channels over QUIC but could not carry VMOs; errors collapsed to PEER_CLOSED; replaced by FDomain, an explicit remote endpoint with rich errors (fuchsia-fdomain) | **learn** best documented vocabulary for manifests, capability routing and typed IPC |
| Mach ports and the netmsgserver | messages, out-of-line memory as copy-on-write, port rights | handle | idl | Transparency in the IPC path cost speed; L3 was about ten times faster (Liedtke); services moved back into the kernel | **learn** Literally the transport plug: a user-level server proxied ports between machines, protocol-independent |
| Plan 9 / 9front | per-process namespaces of file trees over 9P; content is bytes with per-file conventions, no type system | stream | none | 9P moves bytes, never maps memory; file formats are each service's convention; dropped links needed aan(8); on slow links users ran their work on the CPU server (plan9-net, plan9-aan) | **learn** namespaces as per-program views |
| [QNX Neutrino and Qnet](https://www.qnx.com/) | synchronous send-receive-reply messages, remote nodes under /net | copy | none | Remote requests are not authenticated; one Qnet per node; transparency holds only on a trusted local network | **learn** Shipping network transparency as an OS plug - for trusted machines |
| RDMA and CXL shared memory | remote memory regions read without the CPU (RDMA); pooled memory by load and store (CXL) | shared | none | One failure domain only; CXL slower than local NUMA, cross-host coherence not in shipping devices | **leave** The region thesis in hardware, inside one rack; not our machines |
| Socket activation and kTLS (transport handed to the program) | the OS opens and holds the socket; the program receives a descriptor; record crypto in the kernel | handle | none | Hands over a descriptor, not a contract: the bytes on it are still unsaid | **adopt** Already the OS plug for local binding; it is how the actor decision binds a service |

</details>

<details><summary><b>A library in each program</b> (7) - one API, local or remote by configuration</summary>

| Name | What it passes and types | Crosses | Contract | Where it broke, or what was learned | Stance |
|---|---|---|---|---|---|
| [Apache Arrow IPC, Flight and Dissociated IPC](https://arrow.apache.org/) | schema plus columnar buffers readable in place; Flight over gRPC | shared | self-describing | No way to use Flight with shared memory (Topol 2024); Dissociated IPC a draft; no backpressure specified | **learn** Literally 'these bytes, with this schema'; Dissociated IPC splits metadata from body so each takes its own transport |
| Cap'n Proto | schema-defined structs and interfaces; interface references are capabilities; promise pipelining | copy | idl | No shared-memory transport in the core; a third party built one (Flow-IPC); TOCTOU with untrusted peers even with seals (capnp-shm-thread, flow-ipc) | **learn** typed references between programs that carry permission |
| [DDS and ROS 2](https://www.ros.org/) | typed samples by IDL, QoS; the middleware layer switches transport | copy | idl | Loaning works only for fixed-size types; discovery pain is part of why Zenoh became Tier 1 | **learn** Same typed code over shared memory or network, at production scale |
| [Eclipse Zenoh](https://zenoh.io/) | put, get, subscribe on key expressions; shared memory for large payloads on one host | copy | none | No schema, only an encoding tag; shared-memory classes marked unstable; discovery wants a router | **learn** The nearest working instance of the thesis: one API, shared memory or network by configuration |
| [gRPC and protobuf](https://grpc.io/) | serialized messages over HTTP/2 by .proto | copy | idl | Always serializes; a shared-memory transport waits for a volunteer | **learn** The strongest schema evolution of the RPC kind |
| [iceoryx2](https://github.com/eclipse-iceoryx/iceoryx2) | loaned samples in shared memory; services named by a string and typed by a Rust payload | shared | language-types | Zero-copy only for fixed-size self-contained types; the tunnel carries pub-sub and events only | **learn** Rust-native zero-copy with typed services; a tunnel (zenoh) for other hosts |
| systemd Varlink interfaces (io.systemd.*) | IDL-described methods and typed JSON; 52 interface definitions; introspection with varlinkctl; enums in io.systemd.Unit since 261 | copy | idl | Same call local or over ssh: addresses, but descriptors - and so shared memory - pass on unix sockets only (varlink-push-fd) | **adopt** ready typed query surface on our Debian and systemd images, usable from Rust as JSON over a socket |

</details>

<details><summary><b>A broker between programs</b> (3) - a daemon or sidecar in the path</summary>

| Name | What it passes and types | Crosses | Contract | Where it broke, or what was learned | Stance |
|---|---|---|---|---|---|
| [D-Bus (dbus-broker)](https://www.freedesktop.org/wiki/Software/dbus/) | messages on named objects through a broker, descriptors passed | copy | idl | Remote D-Bus never matured (unencrypted TCP, 'behind a firewall'); kdbus and bus1 never merged | **learn** Local IPC with introspection; already the desktop's bus |
| [Dapr](https://dapr.io) | a sidecar beside each service offering state, pub-sub and bindings through one API; the backing store is a component chosen by config | copy | idl | The sidecar adds about 1.4 ms p90, 2.1 ms p99 (dapr-perf); meshes up to 185% latency (mesh-overheads) | **leave** declared inputs swapped by config - a real store, an in-memory one for tests - but for cloud services in containers, through a sidecar of its own (from the known record, not re-read) |
| [Service meshes (Envoy, Linkerd, Istio ambient)](https://www.envoyproxy.io/) | retries, TLS and routing in a proxy beside or under the program | copy | none | Up to 185% more latency (mesh-overheads) | **leave** Evidence transport is already pulled out of programs - at a latency price |

</details>

<details><summary><b>Local only</b> (14) - no network at all</summary>

| Name | What it passes and types | Crosses | Contract | Where it broke, or what was learned | Stance |
|---|---|---|---|---|---|
| [Android Binder, AIDL and Fast Message Queue](https://source.android.com/) | typed calls with object references; a shared ring handed over by its descriptor | shared | idl | Local only; ashmem left mainline, the move to memfd is slowed by vendor code | **learn** The pattern proven at scale: a typed call sets up, a shared ring carries the data, readers cannot write |
| [Chromium Mojo and ipcz](https://chromium.googlesource.com/chromium/src/+/main/mojo/) | message pipes, shared buffers, handles, mojom IDL | handle | idl | Not intended for use outside Chromium | **learn** Typed pipes with a private shared-memory pool per pair of nodes |
| [Flow-IPC](https://flow-ipc.github.io/) | Cap'n Proto structures in shared memory, end-to-end zero-copy | shared | idl | Local only, C++ | **learn** Shows a schema'd region over shared memory works - and that its owner had to build it |
| Genode and Sculpt OS | component tree with parent-routed sessions; system configuration as one tree (XML until 26.11, now HID format) | shared | language-types | Local only; shared memory is a quota-bounded session resource (genode-core-26-05) | **learn** only component system verified on a real ARM64 phone; method of reusing Linux drivers is instructive; porting to Qualcomm would duplicate mainline work |
| [MMCaps](https://www.ibr.cs.tu-bs.de/) | a page granted by an MMU-checked capability, remapped on send | shared | none | A prototype (EuroSec 2026) | **learn** Answers the TOCTOU of shared memory by remapping on send |
| [Multics single-level store](https://multicians.org/) | segments as the one unit of stored information, named the same in every process | shared | none | One machine; segments are raw words with no schema | **learn** The region thesis on one machine: no files, only segments; nothing about networks |
| Nushell | typed values and tables in pipelines; plugin protocol with signatures over JSON or MsgPack | copy | language-types | Plugin values copied as JSON or MsgPack over stdio; a custom value is a handle the plugin keeps; streams with Ack flow control (nushell-plugin-protocol) | **learn** its plugin protocol is a worked example of typed tool output |
| [OpenAPI and AsyncAPI](https://www.asyncapi.com/) | contracts for HTTP calls (OpenAPI) and for messages and channels (AsyncAPI), with protocol bindings | copy | idl | Describes, carries nothing; semantics (failure, order) mostly prose | **learn** AsyncAPI keeps the protocol out of the contract as bindings - the shape of a transport plug |
| Redox OS | scheme-rooted paths as one naming and interface for resources; namespace and cwd moving to capabilities | stream | none | 'Everything is a URL' only names a scheme; each scheme interprets its own paths - no common shape (redox-everything-url) | **learn** active Rust OS, but nothing for msm8998 or sm7150 today |
| Singularity and Midori | software-isolated processes, contract-based channels, manifest-based programs; Midori: strongly typed async interfaces with generated stubs | shared | language-types | Zero-copy channels safe only with a verified safe language end to end; never reached a network; Midori went 'asynchronous everything' (singularity-channels) | **learn** typed IPC design; Duffy states one production workload served Bing speech recognition traffic |
| Twizzler | persistent objects with invariant pointers in a global object space | shared | none | Location-independent object references; distribution left as future work, 'a rendezvous problem' (twizzler-atc20) | **learn** active Rust system where data, not the process, is primary |
| Unix descriptors: sealed memfd passed by SCM_RIGHTS | a handle to a sealed region or a stream, passed as a capability | handle | none | Nothing carries the schema; descriptors do not cross the network | **adopt** Every piece of the local half is in the kernel today: seal, pass, map; Android converges on it |
| WebAssembly Component Model, WIT, WASI | interfaces, worlds, versioned packages, records, variants, resources with own and borrow handles; async streams and futures in 0.3 | copy | idl | Values copied at every component boundary by the canonical ABI, chosen over shared memory; streams and futures only in WASI 0.3 | **learn** nearest thing to programs as typed functions composed in one system |
| seL4 with Microkit / CAmkES | static system description (XML): protection domains, memory regions, channels, scheduling domains | shared | none | Payload layout untyped; shared memory plus notifications set up once from a system description is the fast and the simple path (lionsos) | **learn** clear example of the system description as single source of truth |

</details>

## 7. The command line: the first door, or a rendering?

The author's second point: putting arguments and environment first is a remnant of weak computers, and adds more friction than it gives. Tested the same way.

**The CLI's form was made by teletypes and kilobytes; what keeps it - composition, automation, a record, thin links, agents - is not weakness; the friction is argv being the only declared contract**

History right on the form: Unix was written when 150 baud was fast and terminals used paper, in 24K bytes of core (Ritchie, Pike & Kernighan); Snover: the text model reflects the technology of its time. Cause not all weakness: pipes, 'expect the output to become another program's input' and 'don't insist on interactive input' (McIlroy 1978) were design for composition, and hold on fast machines. What the CLI gives today: composition, automation, a record a command line is, thin remote links, CI and containers, and agents (Claude Code: CLIs are the most context-efficient; Scale 2026: frontier agents about equal through CLI or MCP, CLI 20-40% slower). Where it rubs, with evidence: printed text becomes a contract nobody signed (Hyrum, Snover), so machine twins get bolted on (git --porcelain, --json, jc's 200 parsers, libxo); precedence of flags, env and files re-coded by every program (clig.dev); secrets visible in ps and /proc; ARG_MAX; one sealed value at start, so no streams, live state or capabilities. Measured here: 4,002 executables, 39% without a man page, 87% without completion, none with a checkable declaration. Verdict: right that the CLI must not be first, wrong that it is friction to remove - the friction is its being the only declared contract.

**Measured: of 4,002 executables, 39% have no man page and 87% no completion, none declares its command line checkably; the typed surfaces (253 D-Bus, 24 varlink) are few and declared** The counts: [measure-cli.txt](../../research/a-programs-surface/2026-12-07/measure-cli.txt).

```mermaid
flowchart LR
    decl[("one declaration, in Rust<br/>key · type · domain · doors · semantics")]
    decl --> argv["argument and variable<br/>--help · man · completion"]
    decl --> vl["varlink interface<br/>same keys, typed"]
    decl --> agent["one door read alone<br/>by an agent"]
    decl --> verbs["hand-written verbs<br/>checked against the doors"]
    argv --> people["people, scripts, CI,<br/>ssh, strangers"]
    vl --> progs["programs, crius"]
    agent --> agents["agents"]
    text["printed text"] -.->|"a rendering, never the contract"| people
    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827
    class decl new
```

*What to see: the command line stays - it is what most callers use - but it is drawn from the declaration like every other door, so it cannot drift from it.*

| How the command line stands | Systems | Ruled |
|---|---|---|
| **first - the CLI is the surface** | Nushell · The Unix command line (argv, env, text streams) · git porcelain and plumbing · jc and libxo | leave: The CLI as the declaration is where the drift comes from: printed text a contract nobody signed, precedence re-coded per program, a machine twin bolted on (git porcelain, jc). Kept as a door, never as the source. |
| **rendered from a typed surface** | Apple App Intents · CLIs generated from types (clap derive, AWS CLI, kubectl explain, gh api) · D-Bus (dbus-broker) · Lisp machines (Genera) and Mezzano · PowerShell · systemd Varlink interfaces (io.systemd.*) | adopt: What lasted at scale: systemd's ctl tools as clients of varlink, PowerShell's parameters from the cmdlet's type, CLIM's command line from typed commands, App Intents, clap derive, AWS from service models. One declaration, the command line one rendering of it. |
| **beside a typed surface, declared apart** | Android intents and content providers · AppleScript scripting dictionaries and Apple Events · Jupyter kernels and notebooks · LSP, DAP and MCP · Plan 9 / 9front · Windows COM and OLE automation | learn: LSP, MCP, Jupyter, AppleScript, COM: a typed surface declared apart from the command line works, but two declarations drift - AppleScript dictionaries written beside the code were thin or wrong. |
| **none - no command line** | Pharo / Squeak images | leave: Smalltalk images, Genera as a whole, notebooks: no command line only inside one closed world, at the cost of text, diffs and reproducibility - each added files or a command line back. |

**What lasted made a typed surface primary and the command line one rendered client - systemd's ctl tools over varlink, PowerShell, CLIM, App Intents, AWS; no-CLI worlds added one back**

Three patterns. (a) CLI first survives at the boundary between programs that know nothing of each other, and for agents, because it is cheap to discover lazily. (b) Typed surface first, CLI rendered: systemd's resolvectl, udevadm, networkctl moved onto their own varlink (261-263), PowerShell renders its parameters from the cmdlet's .NET type, Genera's CLIM generated its command line from typed commands also invoked by menu or click, Apple's App Intents are Swift types rendered by Shortcuts and Siri, the AWS CLI is generated from service models. (c) No CLI - Smalltalk images, Genera as a whole, notebooks - worked only in one closed world and lost text and reproducibility (about 4% of notebooks reproduce); each added a command line back. Lessons: a generated CLI is complete but not humane, so hand-written verbs go on top (AWS s3 over s3api); a typed surface declared beside the code drifts (AppleScript dictionaries); a typed surface loses for agents only when loaded all at once - lazily read, door by door, it wins (Anthropic code execution: 150k to 2k tokens).

Ask: `tad q rulings --question a-programs-surface`, `tad q candidates --family interaction-surface`

## 8. What was found

1. **Measured: a running desktop holds more shared mappings (3,635) than sockets and pipes together (2,445), and almost none of what it holds carries a contract anyone can ask**
2. **Measured: of 4,002 executables, 39% have no man page and 87% no completion, none declares its command line checkably; the typed surfaces (253 D-Bus, 24 varlink) are few and declared**
3. **argenv already is the thesis in small - one transport-free key, independent doors, parsing in adapters; Rust has every piece to grow it except the declaration of offered doors with semantics**
4. **A Linux program has about 130 surfaces in six kinds by what crosses - bytes, pages, rights, events, context, code - placed by when; the kernel gives ~8 transports, schemas live only above them**
5. **32 systems tried a piece; none made schema'd regions plus a network plug part of an OS: Zenoh comes nearest as a library, Fuchsia tried in an OS and pulled back to an explicit remote end**
6. **The CLI's form was made by teletypes and kilobytes; what keeps it - composition, automation, a record, thin links, agents - is not weakness; the friction is argv being the only declared contract**
7. **The author's thesis holds for sealed values and breaks on partial failure, backpressure, authority and lifetime; contracts exist beyond HTTP but almost none states those semantics**
8. **What lasted made a typed surface primary and the command line one rendered client - systemd's ctl tools over varlink, PowerShell, CLIM, App Intents, AWS; no-CLI worlds added one back**

<details><summary>Measured: a running desktop holds more shared mappings (3,635) than sockets and pipes together (2,445), and almost none of what it holds carries a contract anyone can ask</summary>

*Asked:* What surfaces does a real machine's running software actually hold, and how much of it is contracted?

On the author's machine (CachyOS, kernel 7.3.7, systemd 262.2), 637 processes, the user's own readable: 7,341 descriptors - 1,715 sockets, 730 pipes, 672 memfds, 166 in /dev/shm (133 already unlinked, alive only by the descriptor), 849 device nodes, 454 eventfds, 118 pidfds, 21 io_urings; 3,635 shared mappings (1,341 memfd). Contracts that can be asked: 172 well-known D-Bus names (introspection), 30 varlink sockets and a 24-entry varlink registry. The author is right that the region is already the common case and that most of it is uncontracted; root's daemons and what flows through each socket were not counted.

*Material:* [research/a-programs-surface/2026-12-07/](../../research/a-programs-surface/2026-12-07/)

Ask: `tad q row --id a-desktop-holds-regions-uncontracted`

</details>

<details><summary>Measured: of 4,002 executables, 39% have no man page and 87% no completion, none declares its command line checkably; the typed surfaces (253 D-Bus, 24 varlink) are few and declared</summary>

*Asked:* How much of the installed command line is written down, beside the typed surfaces?

On the author's machine (1,798 packages): 4,002 executables in /usr/bin; 2,430 with a man page in sections 1 or 8, 1,572 (39%) with none; 525 (13%) with a completion for bash, zsh or fish, 12 of 295 bash completions naming a command not installed; none ships a checkable declaration of its arguments. Typed surfaces: 253 D-Bus interface descriptions, 108 activatable D-Bus services, 24 varlink interfaces, 202 desktop entries (14 with actions), 3 language servers. Not measured: drift between --help and the man page per program.

*Material:* [research/a-programs-surface/2026-12-07/](../../research/a-programs-surface/2026-12-07/)

Ask: `tad q row --id a-machines-cli-is-undeclared`

</details>

<details><summary>argenv already is the thesis in small - one transport-free key, independent doors, parsing in adapters; Rust has every piece to grow it except the declaration of offered doors with semantics</summary>

*Asked:* Can argenv grow into one declared surface for all of a program's surfaces, and what does Rust offer to build it?

argenv's input has a transport-free key and doors (Arg, Env; Cfg designed), and keeps locating and parsing in adapters - the author's 'memory is the adapter, transport the plug' at the scale of argv and env. Grown: each door gets a direction (given or offered), a kind (value, stream, capability) and semantics (order, failure, release, authority), emitted in the same contract document. Served by what exists: zlink emits varlink IDL from Rust and serves it; the memfd crate seals a region; iceoryx2 types shared-memory services by Rust payloads; zenoh carries values local or remote. Hardest: layout and evolution together (zero-copy layouts have no evolution, evolvable formats want an IDL first), a live region's life and trust, one naming rule across the transports.

*Material:* [research/a-programs-surface/2026-12-07/](../../research/a-programs-surface/2026-12-07/)

Ask: `tad q row --id argenv-is-the-thesis-in-small`

</details>

<details><summary>A Linux program has about 130 surfaces in six kinds by what crosses - bytes, pages, rights, events, context, code - placed by when; the kernel gives ~8 transports, schemas live only above them</summary>

*Asked:* What are all the surfaces of a program - every way bytes enter, leave or are shared with it - and how are they best presented?

Recorded as 62 rows of the surfaces table (families merged), each with what crosses, when, who mediates it, reach, how its shape is declared today and whether a region plus a schema describes it. Presented on two axes, what crosses by when, because each surface lands in about one cell and the cells say what can be bound before start (birth) and what needs another kind of check (events, rights, context, code); a second view by layer shows that schema lives almost only in userspace protocols (D-Bus, varlink, Wayland, netlink YAML, AIDL) riding on few kernel transports. Of 62: contract none 15, convention 15, abi 24 (a kernel C struct, fixed but not askable), schema 8 - argv, env, files, pipes, sockets and shared memory have none.

*Material:* [research/a-programs-surface/2026-12-07/](../../research/a-programs-surface/2026-12-07/)

Ask: `tad q row --id surfaces-of-a-linux-program`

</details>

<details><summary>32 systems tried a piece; none made schema'd regions plus a network plug part of an OS: Zenoh comes nearest as a library, Fuchsia tried in an OS and pulled back to an explicit remote end</summary>

*Asked:* Who has already built 'these bytes, with this schema, served locally or remotely by the OS', and what did they learn?

Recorded as candidates (family ipc-and-transport, and the fields passes, contract, transport on those already here), ruled by group. Nearest: Zenoh with iceoryx2 (one API, no schema), Fuchsia (FIDL + VMOs; Overnet could not carry VMOs, replaced by FDomain), Arrow (schema travels with the bytes; metadata and body by separate transports, a draft), Android Binder + FMQ (typed call sets up a shared ring; local), Singularity (typed channels, zero-copy by single ownership; local). Lessons: a remote end must be explicit with its errors (Waldo, CORBA, FDomain); shared memory with untrusted peers is TOCTOU unless sealed or remapped (Varda, MMCaps); zero-copy wants self-contained layouts (ROS 2); transparency came with total trust (Qnet, Erlang); brokers cost 1.4-2.1 ms a call (Dapr).

*Material:* [research/a-programs-surface/2026-12-07/](../../research/a-programs-surface/2026-12-07/)

Ask: `tad q row --id systems-that-tried-the-surface`

</details>

<details><summary>The CLI's form was made by teletypes and kilobytes; what keeps it - composition, automation, a record, thin links, agents - is not weakness; the friction is argv being the only declared contract</summary>

*Asked:* Is putting the invocation surface (argv, env, the CLI) first a remnant of weak computers, adding more friction than benefit to modern software?

History right on the form: Unix was written when 150 baud was fast and terminals used paper, in 24K bytes of core (Ritchie, Pike & Kernighan); Snover: the text model reflects the technology of its time. Cause not all weakness: pipes, 'expect the output to become another program's input' and 'don't insist on interactive input' (McIlroy 1978) were design for composition, and hold on fast machines. What the CLI gives today: composition, automation, a record a command line is, thin remote links, CI and containers, and agents (Claude Code: CLIs are the most context-efficient; Scale 2026: frontier agents about equal through CLI or MCP, CLI 20-40% slower). Where it rubs, with evidence: printed text becomes a contract nobody signed (Hyrum, Snover), so machine twins get bolted on (git --porcelain, --json, jc's 200 parsers, libxo); precedence of flags, env and files re-coded by every program (clig.dev); secrets visible in ps and /proc; ARG_MAX; one sealed value at start, so no streams, live state or capabilities. Measured here: 4,002 executables, 39% without a man page, 87% without completion, none with a checkable declaration. Verdict: right that the CLI must not be first, wrong that it is friction to remove - the friction is its being the only declared contract.

*Material:* [research/a-programs-surface/2026-12-07/](../../research/a-programs-surface/2026-12-07/)

Ask: `tad q row --id the-cli-claim-tested`

</details>

<details><summary>The author's thesis holds for sealed values and breaks on partial failure, backpressure, authority and lifetime; contracts exist beyond HTTP but almost none states those semantics</summary>

*Asked:* Is every surface a region of memory plus how to read it, with network transport a pluggable piece of the OS - already so, only uncontracted?

Holds: the kernel moves buffers (splice, sendfile); the descriptor is already the uniform handle; transport has been an OS plug (Plan 9, QNX Qnet, Mach netmsgserver, Amoeba, Erlang) and is being pulled out of programs now (socket activation, kTLS, sidecars, Dapr); the end-to-end argument favours a dumb transport. Breaks, by dimension: order (a region has none), latency (3-6 orders; fixes change the interface), partial failure (decisive: mmap over NFS gives SIGBUS, Overnet lost its errors), backpressure (streams need it), authority (a descriptor is a capability only on one machine), lifetime (who releases), value vs stream, mutability (torn reads, TOCTOU), evolution. Already so, uncontracted: partly - contracts exist for D-Bus, varlink, gRPC, AsyncAPI, WIT, Wayland, not only HTTP; what lacks them is argv, env, files, pipes and shared memory, and what nearly every contract lacks is failure, order, lifetime and authority. Survives: a surface is a value, a stream or a capability, each with a schema and declared semantics; transport is a plug for what keeps those semantics; local made to behave like remote, never the reverse.

*Material:* [research/a-programs-surface/2026-12-07/](../../research/a-programs-surface/2026-12-07/)

Ask: `tad q row --id the-region-thesis-tested`

</details>

<details><summary>What lasted made a typed surface primary and the command line one rendered client - systemd's ctl tools over varlink, PowerShell, CLIM, App Intents, AWS; no-CLI worlds added one back</summary>

*Asked:* Who made something other than the command line a program's primary declared surface, and what did they learn?

Three patterns. (a) CLI first survives at the boundary between programs that know nothing of each other, and for agents, because it is cheap to discover lazily. (b) Typed surface first, CLI rendered: systemd's resolvectl, udevadm, networkctl moved onto their own varlink (261-263), PowerShell renders its parameters from the cmdlet's .NET type, Genera's CLIM generated its command line from typed commands also invoked by menu or click, Apple's App Intents are Swift types rendered by Shortcuts and Siri, the AWS CLI is generated from service models. (c) No CLI - Smalltalk images, Genera as a whole, notebooks - worked only in one closed world and lost text and reproducibility (about 4% of notebooks reproduce); each added a command line back. Lessons: a generated CLI is complete but not humane, so hand-written verbs go on top (AWS s3 over s3api); a typed surface declared beside the code drifts (AppleScript dictionaries); a typed surface loses for agents only when loaded all at once - lazily read, door by door, it wins (Anthropic code execution: 150k to 2k tokens).

*Material:* [research/a-programs-surface/2026-12-07/](../../research/a-programs-surface/2026-12-07/)

Ask: `tad q row --id typed-surface-first-cli-rendered`

</details>

## 9. The decision

2 records: the decision, then what amends it in part.

### Decided: Declared once in Rust as doors of argenv's inputs - value, stream or capability, with semantics; locally a sealed region by a typed call; the network an explicit binding, never transparent

(`2026-12-07-a-surface-is-declared-doors-transport-a-binding`, 2026-12-07)

Yes to the author's thesis where it holds, and a narrower form where it breaks:

- **A surface is declared, once, in Rust, as a door.** argenv's input already has a transport-free key and doors (arg, env; cfg designed). It grows a door a program *offers* beside the ones it is *given*. Each door says its **kind** - a value (bounded, sealed, readable in place), a stream (ordered, with backpressure and an end) or a capability (a live reference whose use is a call) - and its **semantics**: what order it keeps, what a reader sees when the provider fails, who releases it, who may read it. The contract document carries it all, so any language and the OS description can check it.
- **Locally, the region is the plug the kernel already has.** A value is a sealed memfd handed over a unix socket by a typed varlink call (zlink emits the IDL from the Rust declaration); a capability is a descriptor passed; a stream is a varlink call with more replies or a socket. No broker, no new transport, no runtime of ours. Who may read is the actors decision's binding row: an offered door is a provider.
- **The network is a binding of its own, never transparent.** A remote door must say what failure looks like or it does not pass check. Which plug serves it - zenoh, varlink over ssh, nothing - is decided by a measure, after our own programs' surfaces are counted.
- **What is not data stays out of the region.** Events, synchronisation, ambient context and loaded code (21 of 62 surfaces) are declared as needs (the needs decision) or bound (the actors decision), not as regions.
- **crius' channel is a stream door,** its values value doors: the shell reads the same declaration.

Order: argenv's offered door with its failing test (research/a-programs-surface/2026-12-07/surface_doors.rs); the surfaces a running program holds, as a table (lab-tools, osquery first); the count of our programs' surfaces; then, only if the count asks, the remote measure.

*Why.* Measured on the author's machine: 3,635 shared mappings and 672 memfds held, almost none contracted - the region is already the common case, the contract missing (a-desktop-holds-regions-uncontracted). Of 62 surfaces, 12 are a region plus a schema whole, 29 partly, 21 not at all (surfaces-of-a-linux-program). Every OS that made the network transparent pulled back or kept to trusted machines: Fuchsia replaced Overnet with an explicit remote end, Qnet does not authenticate, Erlang trusts its nodes fully; Waldo's partial failure is the decisive break (the-region-thesis-tested, systems-that-tried-the-surface). argenv already has the shape - key and doors, parsing in adapters - so growing it keeps one artifact (argenv-is-the-thesis-in-small). The author's words, 2026-12-07T13:17Z.

<details><summary>What was weighed and not chosen</summary>

- **A transparent network plug for every surface** (the thesis whole): partial failure, latency, authority and lifetime cannot be hidden - Waldo 1994, CORBA, Overnet, Qnet; mmap over NFS gives SIGBUS.
- **A memory-centric OS of our own** (Twizzler, Multics, Singularity): no new kernel, store or language (2026-12-02-one-is-the-join-among-owners); each needs ported programs.
- **Zenoh as the OS transport now**: the nearest working form, but a library and a router, no schema, shared memory unstable; learned, measured later for the remote door.
- **iceoryx2 for every local door**: zero-copy only for fixed-size self-contained types, a runtime beside systemd's; a sealed memfd covers values with what the kernel has.
- **An IDL written first** (Cap'n Proto, FlatBuffers, protobuf, FIDL): a second artifact beside the code; argenv's rule is one, so an IDL is emitted from Rust, never written.
- **A broker in every path** (sidecars, Dapr, a bus): 1.4-2.1 ms a call, up to 185% latency.
- **Shared mutable regions between programs**: torn reads and TOCTOU (Varda, MMCaps); DSM lost to message passing. Only sealed values are shared.
- **Waiting for HTTP/OpenAPI-style contracts to spread**: contracts already exist for D-Bus, varlink, gRPC, AsyncAPI; what none states is failure, order, lifetime and authority - the gap this closes.

</details>

*Binds:* one-research; argenv (offered doors, raised to its owner through the Top); lab-tools (surfaces held as a table); crius when it starts (its channel is a stream door); the actors decision's binding row (an offered door is a provider).

*Not now.* Not now: choosing a network transport (zenoh, varlink over ssh), shared memory that two programs both write, and any memory-centric OS of our own. Each waits on a measure or was ruled out.

### Amended: The command line stops being first: it is one rendering of the declared surface, beside a varlink door and an agent's per-door reading - kept, rendered well, never the source

(`2026-12-07-the-command-line-is-a-rendering`, 2026-12-07; amends `2026-12-07-a-surface-is-declared-doors-transport-a-binding`)

The author's second point, amending 2026-12-07-a-surface-is-declared-doors-transport-a-binding in part:

- **The declaration is the surface; the command line is rendered from it.** argenv keeps arg and env as doors, but no longer as the first or the defining ones. From the one Rust declaration are rendered: the argument and the variable, --help, the man page, completions, a varlink interface of the same keys (the typed door systemd's own tools moved to), and a description of each door an agent can read alone. Printed text is a rendering for people and is never the contract; a script or another program takes the typed door.
- **The command line is kept, and rendered well.** It is what strangers, scripts, CI, thin remote links and agents use; dropping it repeats what Smalltalk images and notebooks had to undo. A program may add hand-written verbs over the generated ones (the AWS lesson); a verb passes check only over declared doors.
- **Precedence is declared once.** Which of flag, variable, file or a live call wins for a key is part of the declaration, no longer re-coded by each program.
- **crius calls doors, not command lines.** Its shell reads the declarations, calls a program's typed doors directly and passes typed values between them; text is its last rendering, and argv only the way it reaches a program that declares nothing.

Order: argenv's offered doors first (argenv-declares-offered-doors), then the renderings (argenv-renders-its-doors, failing test research/a-programs-surface/2026-12-07/render_doors.rs).

*Why.* The CLI's form was made by teletypes and small memory, but what keeps it - composition, automation, a record, thin links, agents - is not weakness (the-cli-claim-tested). Its friction comes from being the only declared contract: printed text depended on by scripts, machine twins bolted on, precedence re-coded per program; on the author's machine 39% of executables have no man page and none declares its arguments checkably (a-machines-cli-is-undeclared). What lasted made a typed surface first and the command line one rendered client - systemd's ctl over varlink, PowerShell, CLIM, App Intents, the AWS CLI (typed-surface-first-cli-rendered). The author's words, 2026-12-07T14:00Z.

<details><summary>What was weighed and not chosen</summary>

- **The command line stays first, the rest derived from it** (today's practice): keeps the drift - printed text as contract, a --json twin per tool, precedence per program.
- **No command line at all, typed calls only** (varlink, MCP): Smalltalk images, Genera and notebooks lived only in closed worlds and each added files or a command line back; it loses strangers, scripts, CI and thin links; exec still needs a start value.
- **A typed surface declared beside the command line** (AppleScript dictionaries, COM type libraries, MCP servers written apart): two declarations drift.
- **A fully generated command line with nothing hand-written**: complete but not humane (AWS s3api needed s3 on top).
- **One schema of the whole surface loaded at once for agents**: costs context; read door by door instead (Anthropic code execution, 150k to 2k tokens).

</details>

*Binds:* one-research; argenv (renders its doors, raised to its owner through the Top); crius when it starts (calls doors, renders text last); every program of ours with a command line.


## 10. Next, and what proves each done

```mermaid
flowchart LR
    argenv_declares_offered_doors["argenv declares offered doors"]
    argenv_renders_its_doors["argenv renders its doors"]
    surfaces_held_is_a_table["surfaces held is a table"]
    our_programs_surfaces_counted["our programs surfaces counted"]
    remote_door_measured["remote door measured"]
    argenv_declares_offered_doors --> argenv_renders_its_doors
    argenv_declares_offered_doors --> remote_door_measured
    our_programs_surfaces_counted --> remote_door_measured
```

| Step | For | Proof |
|---|---|---|
| argenv: an input gets an offered door - direction, kind (value, stream, capability), a local binding (a sealed memfd handed by a typed varlink call) and semantics (order, failure, release, authority) - emitted in the contract; a remote door must declare its failure | argenv | research/a-programs-surface/2026-12-07/surface_doors.rs passes in argenv's tests |
| argenv: the command line becomes a rendering - argument, variable, --help, man page, completion, a varlink IDL and one door an agent reads alone, all rendered from the one declaration; hand-written verbs on top pass check only over declared doors | argenv | research/a-programs-surface/2026-12-07/render_doors.rs passes in argenv's tests |
| lab-tools: what a running program holds - its descriptors, sockets, shared mappings and memfds - read as rows (program, surface, kind, target) first through osquery's process_open_files, process_open_sockets and process_memory_map, Rust only where it lacks; drift against declared doors is a query | lab-tools | tad q on one lab machine lists a service's held surfaces beside its declared doors, and names one held but undeclared |
| Measure: the surfaces our own programs (tad, ikb, conveyor, lab-tools, osctrl) give and offer, each as value, stream or capability - how much a value door covers, and whether any needs to reach another machine | one-research | a measures row: counts by kind and by reach, read from the programs' code and their running descriptors |
| Measure the network plug: one declared value door served to another machine by zenoh and by varlink over ssh, the far end killed mid-read - latency, what the reader sees, what the contract had to say | one-research | a measures row for both, and a decision choosing the remote binding or none |

The failing test: [surface_doors.rs](../../research/a-programs-surface/2026-12-07/surface_doors.rs). Ask: `tad q next --about a-programs-surface`

## 11. Where it came from

*The author, 2026-12-07T13:17:16+00:00:* "another research with a composed .md result. a-programs-surface . what are all the programs surfaces (like ipc, memory buffers, ip , argenv and so on(need to actually find out and define them on in the research, presented in the most appropriate way)), and am i right to resume that basically any programs surface is memory - ram/disk and all that was build on top is messed up understanding of it, where people bring args envs ip , sockets, ipc and so on into a program when in reality its just different ways to pass a region of memmory around (over internet, between processes(and bigillion ways to do it between processes because of no proper alignment of abstractions)) where passing over ip should be a separate pluggable protocol, like a plug, where memory is adapter, and a plug can be used by any program, its just a way to pass a region of memory, bites and say how to read them, and it should not be a piece of a program or its libs, where every program redefines how to work with ip,internet, sockets and so on, its a piece of os, where say if it was written in rust every program just says that these bites are awailable to other processes and defines common scheme of what they are(like argenv contract but more detailed as a memmory contract) and uses one rust lib to serve it over internet protocols. basically it is how it already works ? just unorganized , not contracted mess, where we have http api contracting like swagger and the rest is neglected . again, all to research" (`tad q row --id 2026-12-07-131716`)

*The author, 2026-12-07T14:00:11+00:00:* "and another point to research and add (if it isnt done already) that prioritizing one programs surface - the invocation surface - argenv is actually a remnant of past, where computers were too weak to actually have more complex interface surfaces like 2d interface and not to mention 3d interface of interacting with a program or multiple programms including ide , and so the whole world mostly settled on cli as a main interface surface for programms , when with advancment of technologies, growth of complexity of programs that surface actully introduces more friction than benefits, it lags behind, drifts, it cannot reflect all the complexity involved in interaction with modern software. for research consideration and enchancment" (`tad q row --id 2026-12-07-140011`)

<details><summary>The 152 sources, each with what was taken and the day it was read</summary>

- [Experiences with the Amoeba Distributed Operating System](https://www.cs.fsu.edu/~awang/courses/cop5611_s2020/amoeba.pdf) - read 2026-12-07: location-transparent RPC named by sparse capabilities; point-to-point RPC was not always enough - they needed multicast
- [Code execution with MCP](https://www.anthropic.com/engineering/code-execution-with-mcp) - read 2026-12-07: tools presented as files an agent reads on demand cut 150k tokens to 2k - a typed surface loses only when loaded all at once
- [Fast Message Queue with AIDL](https://source.android.com/docs/core/architecture/aidl/fmq) - read 2026-12-07: a typed call over binder hands over a queue's descriptor; data then flows through shared memory with no kernel involvement; readers' write permission stripped
- [App Intents](https://developer.apple.com/documentation/appintents) - from the known record, not re-read 2026-12-07: intents declared as Swift types, metadata extracted at build time, rendered by Shortcuts, Siri, Spotlight and widgets
- [argenv ARCHITECTURE.md and README.md](https://github.com/argenv-opencommons/argenv) - read 2026-12-07 in the local checkout: an input has a transport-free key and independent bindings (Arg, Env; Cfg designed as the third); locating and parsing stays in adapters - the thesis in small
- [Dissociated IPC Protocol (Apache Arrow)](https://arrow.apache.org/docs/format/DissociatedIPC.html) - read 2026-12-07: a schema-carrying message whose metadata and body buffers travel by separate transports (shared memory, UCX); a draft; no backpressure specified
- [Arrow dev list: Flight and shared memory](https://mail-archive.com/dev@arrow.apache.org/msg31274.html) - read 2026-12-07: there is no real way to use Flight with shared memory - why the body was split from the metadata
- [AsyncAPI Specification 3.0.0](https://www.asyncapi.com/docs/reference/specification/v3.0.0) - read 2026-12-07: messages and channels described in a contract; the protocol kept out of it as bindings - the contract's shape when transport is a plug
- [AWS CLI](https://github.com/aws/aws-cli) - from the known record, not re-read 2026-12-07: commands generated from JSON service models (s3api), with hand-written verbs (s3 cp, sync) on top because the generated ones are complete but not humane
- [Cap'n Proto: RPC Protocol](https://capnproto.org/rpc.html) - read 2026-12-02: interface references are first-class capabilities that designate an object and confer permission; promise pipelining collapses chained calls into one round trip; protocol levels 1 to 4.
- [Shared memory transport (Cap'n Proto list)](https://groups.google.com/g/capnproto/c/pD6X53pkUOM) - read 2026-12-07: shared memory should be switched on automatically over unix sockets; even with memfd seals, time-of-check-to-time-of-use stays a big problem with untrusted peers
- [clap derive reference (4.6.10)](https://docs.rs/clap/latest/clap/_derive/index.html) - read 2026-12-07: the command line derived from a Rust struct; doc comments become --help; an env attribute binds a variable
- [Command Line Interface Guidelines](https://clig.dev/) - read 2026-12-07: precedence flags > env > project > user > system config, re-coded by every program; secrets leak from flags (ps, history) and env (children, logs); offer --json and --plain; humans first
- [CLIM: commands and presentation types (McCLIM)](https://mcclim.common-lisp.dev/) - from the known record of the CLIM 2 specification, not re-read 2026-12-07; McCLIM's home reached that day: a command declared once with typed arguments, invoked from a generated command line, a menu or by clicking an output of the right type
- [crates.io API: versions, dates and licences of Rust crates](https://crates.io/api/v1/crates/trustfall) - read 2026-12-02: ra_ap_hir 0.0.369 (2026-11-30), salsa 0.28.7, trustfall 0.8.2, rustdoc-types 0.61.0, cozo 0.7.6 (2023-12-11), ascent 0.8.1, crepe 0.2.0, datafrog 2.0.1, dbsp 0.394.0, automerge 0.12.0, loro 1.19.1, yrs 0.28.2, wasmtime 51.0.0, capnp 0.28.3, adapton 0.3.31 (2019).
- [The WebAssembly Component Model: Introduction](https://component-model.bytecodealliance.org/introduction.html) - read 2026-12-02: an architecture for interoperable Wasm libraries, applications and environments; current stable WASI is 0.3.2 with native async via future and stream.
- [PowerShell Crescendo](https://github.com/PowerShell/Crescendo) - read 2026-12-07: wrapping native CLIs in typed cmdlets from JSON descriptions is 'considered archived from an engineering standpoint'; last release December 2022
- [CXL shared memory measured across hosts](https://arxiv.org/abs/2503.23611) - searched 2026-12-07: CXL 3 specifies coherence across hosts, but pool devices reported so far are not coherent across hosts
- [Dapr service invocation performance](https://docs.dapr.io/operations/performance-and-scalability/perf-service-invocation) - read 2026-12-07: the sidecar adds about 1.4 ms at p90 and 2.1 ms at p99
- [D-Bus Specification](https://dbus.freedesktop.org/doc/dbus-specification.html) - a message bus over unix sockets; values typed by signatures, descriptors passed as UNIX_FD, each object answers Introspect with an XML interface description
- [15 Years of Concurrency](https://joeduffyblog.com/2016/11/30/15-years-of-concurrency/) - read 2026-12-02: states our one production workload - taking Speech Recognition traffic for Bing.com - saw latency and throughput gains.
- [Asynchronous Everything](https://joeduffyblog.com/2015/11/19/asynchronous-everything/) - read 2026-12-02: processes connected through strongly typed message passing interfaces; stubs generated from async interface declarations; only marshalable types cross processes.
- [The Error Model](https://joeduffyblog.com/2016/02/07/the-error-model/) - read 2026-12-02: describes porting Microsoft's Speech Server to Midori and finding a silently swallowed HRESULT.
- [Blogging about Midori](https://joeduffyblog.com/2015/11/03/blogging-about-midori/) - read 2026-12-02: Midori was a research/incubation project; this post itself makes no production claim.
- [ECMA-48: Control Functions for Coded Character Sets](https://ecma-international.org/publications-and-standards/standards/ecma-48/) - the escape sequences inside a terminal's bytes - a protocol carried in-band, described as a state machine, not a layout
- [End-to-End Arguments in System Design](https://web.mit.edu/Saltzer/www/publications/endtoend/endtoend.txt) - searched 2026-12-07: correctness belongs at the endpoints; a lower layer only adds performance - the case for a dumb, pluggable transport
- [What is Envoy](https://www.envoyproxy.io/docs/envoy/latest/intro/what_is_envoy) - from the known record, not re-read 2026-12-07: retries, TLS and routing moved out of the program into a sidecar
- [Distributed Erlang](https://www.erlang.org/doc/system/distributed.md) - read 2026-12-07: Pid ! Msg works across nodes; failure is explicit (monitor, nodedown); the cookie is not cryptographic security and a connected node has full access
- [facet](https://github.com/facet-rs/facet) - from the known record, version read on crates.io 2026-12-07 (0.46.5): a derive produces a const SHAPE - a type's reflection as const data, like argenv's
- [Fallacies of Distributed Computing Explained](https://lasr.cs.ucla.edu/classes/188_winter15/readings/fallacies.pdf) - searched 2026-12-07: the network is not reliable, not zero-latency, not secure - exactly what a transparent plug assumes
- [FaRM: Fast Remote Memory](https://www.usenix.org/conference/nsdi14/technical-sessions/dragojevi%C4%87) - from the known record, not re-read 2026-12-07: one-sided RDMA reads make shared memory viable within one rack-sized failure domain
- [Flow-IPC introduction](https://www.akamai.com/blog/developers/flow-ipc-introduction-low-latency-cpp-toolkit) - read 2026-12-07: Cap'n Proto structures in shared memory end to end - a third party built the shared-memory transport Cap'n Proto lacks
- [Fuchsia: Capabilities](https://fuchsia.dev/fuchsia-src/concepts/components/v2/capabilities) - read 2026-12-02: capability types protocol, service, directory, storage, dictionary, resolver, runner; routed with use, offer, expose; routes checked on request, cycles rejected.
- [Fuchsia: Introduction to components](https://fuchsia.dev/fuchsia-src/concepts/components/v2/introduction) - read 2026-12-02: a component is a URL plus a manifest describing launch and capability routes; the instance tree plus routes is the topology; framework APIs are FIDL.
- [RFC-0228: FDomain](https://fuchsia.dev/docs/contribute/governance/rfcs/0228_fdomain) - read 2026-12-07: Overnet's handle emulation was necessarily imperfect, VMOs over the network almost impossible, errors collapsed to PEER_CLOSED; FDomain makes the remote end explicit with rich errors
- [Fuchsia: FIDL overview](https://fuchsia.dev/fuchsia-src/concepts/fidl/overview) - read 2026-12-02: typed IPC protocol language, fidlc generates bindings for C, C++, Dart, Rust; wire format of native aligned data plus handles over Zircon channels.
- [Fuchsia governance](https://fuchsia.dev/fuchsia-src/contribute/governance/governance) - read 2026-12-02: Google directs Fuchsia; the Fuchsia Eng Council maintains the roadmap and approves or rejects RFCs; multiple licences.
- [Fuchsia supported system configurations](https://fuchsia.dev/fuchsia-src/reference/hardware/support-system-config) - read 2026-12-02: Astro and VIM3 (Amlogic ARM) and two Intel NUCs; no Qualcomm, no phones.
- [Overnet architecture](https://fuchsia.googlesource.com/fuchsia/+/main/src/connectivity/overnet/docs/architecture.md) - read 2026-12-07: channels, sockets and events proxied over QUIC between devices - a transport plug in an OS
- [Fuchsia release notes](https://fuchsia.dev/whats-new/release-notes) - read 2026-12-02: F31 is the newest release listed; no dates on the page.
- [Release notes for the Genode OS Framework 26.11](https://genode.org/documentation/release-notes/26.11) - read 2026-12-02: completed transition from XML to the HID format; XML removed from the base framework; no phone mention.
- [Genode Foundations 26.05: Core](https://genode.org/documentation/genode-foundations/26.05/architecture/Core_-_the_root_of_the_component_tree.html) - read 2026-12-07: a dataspace is memory delegated by capability, accounted by quota per session
- [Sculpt OS 25.10 - PinePhone (genode issue 5714)](https://api.github.com/repos/genodelabs/genode/issues/5714) - read 2026-12-02: issue documenting the Sculpt 25.10 PinePhone release, opened 2025-10-13, closed 2025-11-21.
- [Genode licensing](https://genode.org/about/licenses) - read 2026-12-02: AGPLv3 as primary licence; Genode Labs offers commercial licensing.
- [Genode release notes index](https://genode.org/documentation/release-notes/index) - read 2026-12-02: latest release listed is 26.11; PinePhone work appears in 21.11 to 23.08 notes; no Qualcomm mention.
- [First system image of mobile Sculpt OS](https://genodians.org/nfeske/2023-02-01-mobile-sculpt) - read 2026-12-02: PinePhone image with voice calls, mobile data, Chromium-based browser, camera, later Wi-Fi; History and Contacts tabs are mock-ups; SMS not mentioned.
- [GitHub repository metadata (pushed_at, licence, description) for the listed projects](https://api.github.com/repos/oxidecomputer/hubris) - read 2026-12-02: last-push dates and detected licences for Theseus, RedLeaf, Tock, Hubris, seL4, Microkit, Mirage, Irmin, Barrelfish mirror, Redox mirror, Mezzano, Twizzler, Phantom, Urbit, CapROS, Arcan, Nanos, Unikraft, Pharo, osquery, Genode (archived, moved to Codeberg).
- [gh api](https://cli.github.com/manual/gh_api) - read 2026-12-07: the API exposed raw under a hand-written CLI, with --jq and --paginate - the typed surface as the escape hatch
- [git-status(1)](https://git-scm.com/docs/git-status) - read 2026-12-07: --porcelain is guaranteed stable for scripts, the default long format may change at any time - a second output added for machines
- [grpc-io: in-process and shared-memory transport](https://groups.google.com/g/grpc-io/c/eaxWjgDAOBc/m/FlnAEmFKBAAJ) - read 2026-12-07: a shared-memory transport for gRPC waits for someone to sign up; in-process works only inside one process
- [The Confused Deputy](https://pdos.csail.mit.edu/6.1810/2004/readings/hardy88confused.pdf) - searched 2026-12-07: authority taken from names in a global namespace gets misused; capabilities carried with the request prevent it
- [The Rise and Fall of CORBA](https://queue.acm.org/detail.cfm?id=1142044) - read 2026-12-07: location transparency was among CORBA's failures
- [Hyrum's Law](https://www.hyrumslaw.com/) - read 2026-12-07: with enough users, every observable behaviour is depended on by somebody - printed text becomes a contract nobody signed
- [iceoryx2 (docs.rs) and ZeroCopySend](https://docs.rs/iceoryx2/latest/iceoryx2/) - read 2026-12-07: a service is a name plus a pattern (publish-subscribe, request-response, event, blackboard); its payload a repr(C) self-contained Rust type with a type_name across languages; 0.10.1 on 2026-11-20
- [iceoryx2: Gateways and Tunnels](https://ekxide.github.io/iceoryx2-book/main/fundamentals/gateways-and-tunnels.html) - read 2026-12-07: a tunnel forwards raw payload bytes between hosts (zenoh backend, pub-sub and events only), a gateway translates to other middleware
- [ipcz](https://chromium.googlesource.com/chromium/src.git/+/main/third_party/ipcz) - read 2026-12-07: Mojo's core gives each pair of nodes a private shared-memory pool; not intended for use outside Chromium
- [jc](https://github.com/kellyjonbrazil/jc) - read 2026-12-07: about 200 parsers turning other tools' printed text into JSON - structure recovered after the fact
- [Native Journal Protocol](https://systemd.io/JOURNAL_NATIVE_PROTOCOL/) - a program's log is KEY=VALUE fields as datagrams to journald, MESSAGE_ID naming a kind of message - a convention, not a schema (canonical page, not re-read 2026-12-07)
- [A Large-Scale Study About Quality and Reproducibility of Jupyter Notebooks](https://doi.org/10.1109/MSR.2019.00077) - from the known record, not re-read 2026-12-07: of 1.4M notebooks about 24% ran without error and about 4% gave the same results - the cost of a stateful surface with no record
- [The Android binderfs Filesystem](https://docs.kernel.org/admin-guide/binderfs.html) - binder devices on mainline Linux: typed RPC between processes, with object references and descriptor passing, the receiver's buffer mapped by the kernel
- [Compute Express Link (driver API)](https://docs.kernel.org/driver-api/cxl/index.html) - CXL memory appears as DAX devices or NUMA nodes; regions can be shared or pooled across hosts
- [Buffer Sharing and Synchronization (dma-buf)](https://docs.kernel.org/driver-api/dma-buf.html) - device buffers shared between drivers and processes as descriptors, synchronised by fences (sync_file) - pages, a handle and an event in one
- [Kernel TLS](https://docs.kernel.org/networking/tls.html) - from the known record, not re-read 2026-12-07: TLS record crypto moved into the kernel, the handshake left in userspace
- [Linux kernel docs: Netlink protocol specifications (YAML) and tools/net/ynl](https://docs.kernel.org/userspace-api/netlink/specs.html) - read 2026-12-02: machine-readable YAML descriptions of netlink families, attribute sets and operations with JSON Schema; used to generate uAPI headers, policy tables and docs; 36 spec files in mainline today, ynltool and pyynl in tools/net/ynl.
- [General notification mechanism (watch_queue)](https://docs.kernel.org/core-api/watch_queue.html) - read 2026-12-07: kernel notifications (key changes) delivered into a special pipe
- [Time, Clocks, and the Ordering of Events in a Distributed System](https://lamport.azurewebsites.net/pubs/time-clocks.pdf) - from the known record: across machines there is only happened-before, no global order
- [On µ-Kernel Construction](https://cgi.cse.unsw.edu.au/~cs9242/22/papers/Liedtke_95.pdf) - read 2026-12-07: slow IPC held microkernels back; L3 about ten times faster than Mach - transparency in the IPC path cost speed
- [LionsOS: a static, verifiable OS on seL4](https://arxiv.org/pdf/2501.06234) - read 2026-12-07: shared memory plus notifications, set up once from a declarative system description, is both the fast path and the simple one
- [Transitioning Android from ashmem to memfd (LPC 2025)](https://lpc.events/event/19/contributions/2117/) - read 2026-12-07: Android moves its shared memory to memfd; vendor code that cannot move in step slows it
- [LSP implementations: servers](https://microsoft.github.io/language-server-protocol/implementors/servers/) - from the known record, not re-read 2026-12-07: hundreds of servers; editor plugins went from M x N to M + N; compilers kept their command lines
- [Kdbus meets linux-kernel](https://lwn.net/Articles/619068/) - read 2026-12-07: a typed bus in the kernel was proposed and never merged (kdbus, later bus1)
- [Mach NetMsgServer design document](https://discmaster.textfiles.com/view/32596/THE_SOURCE_CODE_CD_ROM.iso/mach/doc/unpublished/netmsgserver.doc.Z/netmsgserver.doc) - searched 2026-12-07 (full text not read): a user-level server proxied Mach ports across machines, independent of protocol - the transport plug, built in the 1980s
- [credentials(7), capabilities(7), namespaces(7), cgroups(7)](https://man7.org/linux/man-pages/man7/credentials.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: the ambient context a process inherits - uids and groups, capability sets, eight namespaces, cgroup membership - which changes what every other surface means
- [execve(2), getauxval(3), vdso(7), environ(7)](https://man7.org/linux/man-pages/man2/execve.2.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: what a program is given at exec - argv and envp copied onto the new stack, the auxiliary vector (AT_* keys, AT_RANDOM, the vDSO's address), which attributes survive exec and which are reset
- [futex(2), eventfd(2), timerfd_create(2), signalfd(2), epoll(7), flock(2)](https://man7.org/linux/man-pages/man2/futex.2.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: synchronisation and events - waiting on a word in shared memory, a 64-bit counter, timer expiries, signals as reads, readiness of other descriptors, advisory locks: protocols about a region, not regions
- [inotify(7), fanotify(7)](https://man7.org/linux/man-pages/man7/inotify.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: filesystem events delivered as reads; fanotify can also grant or deny access and hands over a descriptor of the file
- [io_uring(7)](https://man7.org/linux/man-pages/man7/io_uring.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: submission and completion rings shared between the process and the kernel - the kernel's own interface reached as shared memory plus an ABI
- [keyrings(7), xattr(7), bpf(2)](https://man7.org/linux/man-pages/man7/keyrings.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: kernel-held secrets by id, name/value pairs on an inode, and eBPF programs and maps attached to processes
- [ld.so(8), core(5)](https://man7.org/linux/man-pages/man8/ld.so.8.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: the dynamic linker loads code into the program from paths the environment can change (LD_PRELOAD, LD_LIBRARY_PATH); on a crash the kernel writes the memory image to a file or a pipe (core_pattern)
- [memfd_create(2), memfd_secret(2), fcntl(2) file seals](https://man7.org/linux/man-pages/man2/memfd_create.2.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: an anonymous file that lives only while a descriptor or mapping holds it; seals (no grow, shrink, write, future write) exist so a receiver can trust a shared region will not change under it
- [mmap(2), userfaultfd(2), process_vm_readv(2), ptrace(2)](https://man7.org/linux/man-pages/man2/mmap.2.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: MAP_SHARED maps the same pages in several processes, and a truncated file mapping raises SIGBUS - a region cannot say it failed; userfaultfd lets a process fill its own faults; another's memory can be read only with ptrace access
- [netlink(7)](https://man7.org/linux/man-pages/man7/netlink.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: a socket family between the kernel and userspace for routing, uevents, audit; messages are type-length-value records
- [pidfd_getfd(2), seccomp_unotify(2), open_tree(2), landlock(7)](https://man7.org/linux/man-pages/man2/pidfd_getfd.2.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: rights passed between processes - taking a descriptor out of another process, a supervisor answering a process's syscalls and injecting descriptors, detached mounts, a sandbox ruleset
- [pipe(7), fifo(7), splice(2), sendfile(2)](https://man7.org/linux/man-pages/man7/pipe.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: a pipe is a kernel buffer with one reader end and one writer end, blocking when full (backpressure) and giving EOF/SIGPIPE when an end closes; splice and sendfile move pages between descriptors without user copies
- [proc(5), sysfs(5), ioctl(2)](https://man7.org/linux/man-pages/man5/proc.5.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: synthetic filesystems the kernel answers - procfs ad hoc text, sysfs one value per file by convention - and ioctl, a command per driver on a device node, its argument a C struct
- [pty(7), termios(3)](https://man7.org/linux/man-pages/man7/pty.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: the terminal is a pair of devices with a line discipline; its window size and modes are ioctls, and the escape codes in its bytes are a protocol inside the stream
- [sd_notify(3), sd_listen_fds(3), systemd.exec(5)](https://www.freedesktop.org/software/systemd/man/latest/sd_listen_fds.html) - read 2026-12-07 in the local pages of systemd 262.2: socket activation hands the program ready descriptors (LISTEN_FDS) - transport set up by the OS; NOTIFY_SOCKET takes READY=1, STATUS=, WATCHDOG=1, FDSTORE=1; the exec environment sets credentials, directories, namespaces
- [sysvipc(7), shm_overview(7), mq_overview(7)](https://man7.org/linux/man-pages/man7/shm_overview.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: System V and POSIX shared memory, message queues and semaphores - named regions and queues that outlive the process until removed
- [signal(7), sigqueue(3), wait(2), pidfd_open(2)](https://man7.org/linux/man-pages/man7/signal.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: standard signals coalesce and carry nothing, realtime signals queue with one word (sigval); the exit status is 8 bits or the killing signal; a pidfd is a stable handle to a process
- [unix(7), socket(7), vsock(7), packet(7)](https://man7.org/linux/man-pages/man7/unix.7.html) - read 2026-12-07 in the local Linux man-pages 6.20 for kernel 7.3.7: unix sockets (stream, datagram, seqpacket; path, abstract or unnamed), passing descriptors (SCM_RIGHTS) and the peer's credentials (SO_PEERCRED, SCM_CREDENTIALS) - authority, not bytes; the socket families beside it
- [UNIX Time-Sharing System: Foreword (BSTJ 57:6)](https://danluu.com/mcilroy-unix/) - read 2026-12-07 (transcription): do one thing well; expect the output of every program to become the input to another, as yet unknown, program; don't insist on interactive input
- [Dissecting Overheads of Service Mesh Sidecars](https://arxiv.org/pdf/2207.00592.pdf) - read 2026-12-07: sidecar meshes add up to 185% latency
- [Microkit manual](https://raw.githubusercontent.com/seL4/microkit/main/docs/manual.md) - read 2026-12-02: system description is an XML file with protection_domain, memory_region, channel, domains; board list has i.MX8, Odroid, Raspberry Pi 4B/5B, ROCKPro64, ROCK 3B, STM32MP2, ZCU102, x86-64, RISC-V boards; no Qualcomm.
- [Microkit releases](https://github.com/seL4/microkit/releases) - read 2026-12-02: latest release 2.4.0 dated 30 Oct, year not shown on the page.
- [MMCaps: MMU-checked capabilities for shared-memory IPC](https://www.ibr.cs.tu-bs.de/vss/Publications/2026/gollenstede_26_mmcaps.pdf) - read 2026-12-07: shared-memory IPC pays either synchronisation or time-of-check-to-time-of-use; remapping the page on send fixes both, 63% to 221% faster than pipes
- [Monad Manifesto](https://mail.jsnover.com/Docs/MonadManifesto.pdf) - read 2026-12-07: the text model 'reflects the state of the technology available when it emerged'; prayer-based parsing of output; the parser driven by the request object's attributes, the same cmdlets driving GUI consoles
- [MSG_ZEROCOPY](https://docs.kernel.org/networking/msg_zerocopy.html) - from the known record, not re-read 2026-12-07: a zero-copy send needs a completion notice before its buffer may be reused - lifetime leaks into the API
- [Virtual Memory, Processes, and Sharing in Multics](https://multicians.org/daley-dennis.html) - read 2026-12-07: segments replace files as the one unit of stored information, named the same in every process - one machine, no network
- [Nushell blog index](https://www.nushell.sh/blog/) - read 2026-12-02: latest release post is 0.117.0 on 2026-11-09; the only 1.0 roadmap post is from 2023-06-27.
- [Nushell Book: Externs and Running externals](https://www.nushell.sh/book/externs.html) - read 2026-12-07: external commands stay text; an extern declares a foreign command's flags, and @structured adds its machine-format flag and a parse block
- [Nushell contributor book: Plugin protocol reference](https://www.nushell.sh/contributor-book/plugin_protocol_reference.html) - read 2026-12-02: plugins speak JSON or MsgPack over stdio (optional local socket), exchange Hello, Call, CallResponse and PipelineData with signatures; protocol versions must be semver-compatible.
- [Program design in the UNIX environment](https://www.ratfactor.com/papers/unix_prog_design.pdf) - read 2026-12-07: Unix was written when 150 baud was fast and terminals used paper; options should not pile onto a program (cat -v); a program that checks for a terminal behaves two ways
- [PipeWire documentation](https://docs.pipewire.org/) - a graph of media nodes: control over a unix socket, typed by SPA POD; the media itself in memfd or dmabuf buffers - control copied, data shared
- [aan(8) - always available network (Plan 9)](https://9p.io/magic/man2html/8/aan) - from the known record, not re-read 2026-12-07: 9P over the network needed a separate tool to survive dropped links
- [acme(4)](https://9fans.github.io/plan9port/man/man4/acme.html) - from the known record, not re-read 2026-12-07: the editor's windows served as 9P files (body, tag, ctl, event), so any program drives it - uniform reach, no types
- [The Use of Name Spaces in Plan 9](https://9p.io/sys/doc/names.html) - read 2026-12-02: every resource is a file tree; per-process namespaces via mount, bind, rfork; 9P has 17 messages and moves bytes; file formats are per-service convention, mostly text.
- [The Organization of Networks in Plan 9](https://src.rcs.uwaterloo.ca/xref/plan9/sys/doc/net/net.ms) - read 2026-12-07: networks are file trees mounted into a namespace; on slow links users run their work on the CPU server
- [Pond: CXL-Based Memory Pooling Systems for Cloud Platforms](https://arxiv.org/abs/2203.00241) - searched 2026-12-07: pooling across 8-16 sockets gets most of the gain; CXL is slower than local NUMA, so placement is predicted and corrected
- [MCP vs CLI context window cost](https://www.pubnub.com/blog/mcp-vs-cli-context-window-cost-blocks-ai) - read 2026-12-07: the real axis is eager versus lazy loading of the interface, not protocol versus command line
- [Using Qnet for Transparent Distributed Processing (QNX 7.1)](https://www.qnx.com/developers/docs/7.1/com.qnx.doc.neutrino.user_guide/topic/qnet.html) - read 2026-12-07: remote nodes under /net, the same message-passing code local and remote; for trusted machines only - remote requests are not authenticated
- [rdma-core](https://github.com/linux-rdma/rdma-core) - the verbs API: registered memory regions another machine reads or writes without this CPU (one-sided), completions on queues
- [Reactive Streams](https://www.reactive-streams.org/) - from the known record, not re-read 2026-12-07: a stream across a boundary needs backpressure, an explicit request(n)
- [The Redox Book: Hardware Support](https://doc.redox-os.org/book/hardware-support.html) - read 2026-12-02: ARM 64-bit supported with limitations; hardware list is ACPI, PCI, USB, AHCI, NVMe, Intel and Realtek devices.
- [The Redox Book: Schemes and Resources](https://doc.redox-os.org/book/schemes-resources.html) - read 2026-12-02: resources are referred to by scheme-rooted paths, giving a common interface, namespace-based sandboxing, and one mechanism for drivers and programs.
- [Everything is a URL (Redox book)](https://doc.redox-os.org/book/ch05-04-everything-is-a-url.html) - read 2026-12-07: a URL names a scheme plus a reference; each scheme interprets its own paths - no common shape
- [Redox OS news index](https://www.redox-os.org/news/) - read 2026-12-02: newest post 2026-11-08; monthly reports through October 2026; capability post Namespace and CWD as capabilities on 2026-03-17.
- [This Month in Redox - October 2026](https://www.redox-os.org/news/this-month-261031/) - read 2026-12-02: ARM64 and RISC-V boot in QEMU needs the livedisk image; x86-64, ARM64, RISC-V and i586 package lists exist.
- [The Evolution of the Unix Time-sharing System](https://pdos.csail.mit.edu/6.828/2005/readings/ritchie79evolution.html) - read 2026-12-07: the first PDP-11 Unix had 24K bytes of core, 8K for user programs; its users typed on Model 37 teletypes; pipes went in in 1972 at McIlroy's urging, and quoting was a problem from the first syntax
- [rkyv and its FAQ](https://rkyv.org/faq.html) - read 2026-12-07: zero-copy reads of archived Rust values, validated by bytecheck; nothing on schema evolution
- [ROS 2 Kilted Kaiju release](https://discourse.ros.org/t/ros-2-kilted-kaiju-release/43902) - read 2026-12-07: Zenoh became a Tier 1 middleware beside DDS
- [Zero Copy via Loaned Messages (ROS 2 design)](https://design.ros2.org/articles/zero_copy.html) - read 2026-12-07: loaned shared-memory samples; users report only fixed-size types can use it (Image, PointCloud2 cannot)
- [MCP vs. CLI](https://labs.scale.com/blog/mcp-vs-cli) - read 2026-12-07: 50 long tasks; frontier models did about equally well through a CLI or MCP, CLI runs 20-40% slower; no universal CLI advantage
- [[PATCH net-next v7 0/4] Add SCM_PIDFD and SO_PEERPIDFD](https://lore.kernel.org/lkml/20230901205145.10640-A-hca@linux.ibm.com/T/) - read 2026-12-07: the peer of a unix socket named by a pidfd, so a reused PID cannot be mistaken for it - identity as a handle
- [seL4 Foundation](https://sel4.systems/Foundation/) - read 2026-12-02: Swiss association with a Governing Board and a Technical Steering Committee; seL4 Project a Series of LF Projects, LLC.
- [seL4 supported hardware](https://docs.sel4.systems/Hardware/) - read 2026-12-02: AArch64 boards include i.MX8, Odroid C2/C4, Raspberry Pi 4/5, ROCKPro64, Rock3b, TX1/TX2, ZCU102, STM32MP25; no Qualcomm and no phones.
- [seL4 licensing](https://sel4.systems/Legal/license.html) - read 2026-12-02: kernel under GPL version 2; the GPL stops at the kernel/user boundary so user code can have any licence.
- [Singularity: Rethinking the Software Stack](https://www.microsoft.com/en-us/research/publication/singularity-rethinking-the-software-stack/) - read 2026-12-02: abstract names three features: software-isolated processes, contract-based channels, manifest-based programs.
- [Language Support for Fast and Reliable Message-based Communication in Singularity OS](https://www.read.seas.harvard.edu/~kohler/class/aosref/fahndrich06language.pdf) - read 2026-12-07: channel contracts as typed state machines checked statically; zero-copy on the exchange heap safe because a block has one owner at a time
- [Text Output Is Not a Contract](https://devblogs.microsoft.com/powershell/?p=5531) - read 2026-12-07: what a command prints for people is not a contract; scripts must take objects
- [In the Beginning... Was the Command Line](https://web.stanford.edu/class/cs81n/command.txt) - read 2026-12-07 (first half): the command line descends from the telegraph's teletype - an interface a century older than computers
- [System and Service Credentials](https://systemd.io/CREDENTIALS/) - secrets and settings handed to a service as read-only files in $CREDENTIALS_DIRECTORY, by convention (cited from the canonical page, not re-read 2026-12-07)
- [systemd NEWS (main) and src/shared varlink interface list](https://raw.githubusercontent.com/systemd/systemd/main/NEWS) - read 2026-12-02: 262 released, 263 in preparation; 261 turned io.systemd.Unit string fields into enums, added StartTransient and ListUnitsByNames, networkctl prefers Varlink over D-Bus; 52 varlink-io.systemd.* definition files in src/shared.
- [systemd NEWS (260-263)](https://raw.githubusercontent.com/systemd/systemd/main/NEWS) - read 2026-12-07: resolvectl uses Varlink throughout and udevadm unconditionally (262), networkctl prefers it (261), updatectl to follow (263); /run/varlink/registry (260) - the hand-written ctl tools kept, their body a typed IPC client
- [systemd: Varlink API style guide](https://systemd.io/VARLINK/) - read 2026-12-02: rules for io.systemd interfaces: camelCase fields, context versus runtime split, context output reusable as input, enums as strings with normalised output.
- [varlinkctl(1), systemd 262](https://www.freedesktop.org/software/systemd/man/latest/varlinkctl.html) - read 2026-12-02: commands info, list-interfaces, list-methods, introspect, call, list-registry, list-sockets, validate-idl; replies as JSON with --json=pretty|short.
- [The Art of Unix Programming, chapter 11: Interfaces](https://www.catb.org/~esr/writings/taoup/html/ch11s06.html) - read 2026-12-07 in part: the cantrip (start conditions and an exit status) is the most scriptable interface; a GUI is best a front end over a scriptable engine
- [TreadMarks: Distributed Shared Memory on Standard Workstations](https://infoscience.epfl.ch/record/55805/files/keleher94treadmark.pdf) - searched 2026-12-07: shared memory across machines needs release consistency and multiple writers against false sharing - consistency leaks into the program; message passing won
- [The Twelve-Factor App: Config](https://12factor.net/config) - read 2026-12-07: configuration in the environment because it changes between deploys without code and is language- and OS-agnostic
- [Twizzler: About](https://twizzler.io/about/) - read 2026-12-02: data-centric model where persistent data is the primary citizen; persistent objects shared via invariant pointers in a global address space.
- [Twizzler: a Data-Centric OS for Non-Volatile Memory](https://par.nsf.gov/servlets/purl/10222952) - read 2026-12-07: pointers as (object table index, offset) mean the same in every address space; distribution left as future work, 'a rendezvous problem'
- [Twizzler README](https://raw.githubusercontent.com/twizzler-operating-system/twizzler/main/README.md) - read 2026-12-02: research OS around invariant data references and long-lived pointers; kernel rebuilt in pure Rust; not quite production ready.
- [varlink](https://varlink.org/) - read 2026-12-02: interface description format and protocol, plain-text, type-safe, discoverable, self-documenting; bindings include Rust.
- [sd_varlink_push_fd(3), sd_varlink_connect_address(3)](https://www.man7.org/linux/man-pages/man3/sd_varlink_push_fd.3.html) - read 2026-12-07: varlink passes descriptors on unix sockets only; the same call reaches another machine through ssh: addresses - values cross, descriptors and shared memory do not
- [Convenience Over Correctness](https://steve.vinoski.net/blog/?p=77) - searched 2026-12-07: RPC persists because it is convenient, not because it handles partial failure
- [A Note on Distributed Computing](https://waldo.scholars.harvard.edu/publications/note-distributed-computing) - searched 2026-12-07: latency, memory access, partial failure and concurrency make a remote call a different thing from a local one; interfaces that hide the difference fail
- [WASI roadmap](https://wasi.dev/roadmap) - read 2026-12-02: WASI 0.2.0 shipped January 2024; 0.3.0 on 2026-06-11 with async func, stream and future; 0.3.2 on 2026-10-13; Wasmtime 46 and later enable 0.3 by default; no date for 1.0.
- [Wayland protocol documentation](https://wayland.freedesktop.org/docs/html/) - an object protocol over a unix socket, declared in protocol XML; pixel buffers are shared memory (wl_shm, memfd) or GPU buffers (linux-dmabuf) passed as descriptors; the clipboard offers MIME types and moves the data through a pipe
- [The WebAssembly Component Model: WIT reference](https://component-model.bytecodealliance.org/design/wit.html) - read 2026-12-02: WIT defines only contracts: interfaces, worlds with imports and exports, versioned packages, records, variants, flags, resources with own and borrow handles; no user-defined generics, no package resolution.
- [X Window System protocol and XCB](https://www.x.org/releases/current/doc/) - a request/reply protocol declared in XCB XML, local or over the network; MIT-SHM and DRI3 share pages; selections per ICCCM
- [Zenoh abstractions](https://zenoh.io/docs/manual/abstractions/) - read 2026-12-07: put, get and subscribe on key expressions; a value is bytes plus an encoding tag - no schema
- [zenoh-cpp: Shared Memory](https://zenoh-cpp.readthedocs.io/en/1.9.0/shared_memory.html) - read 2026-12-07: shared memory between peers on one host under the same API; the classes are marked unstable
- [zlink](https://github.com/z-galaxy/zlink) - read 2026-12-07: varlink in Rust declared on an impl block (#[interface]); the IDL generated at compile time and served by GetInterfaceDescription; streams as 'more' replies; 0.9.1 on 2026-11-20

</details>

