<!-- Generated from data/ by tad. Do not edit by hand. -->

# Surfaces

<a id="argv"></a>
### argv

Group
: copied

Phase
: birth

Defined
: Strings placed on the new stack by execve, the program's arguments

Mediator
: kernel (execve)

Timing
: sync

Reach
: tree

Contract
: convention

Contract how
: getopt habits, a man page; argenv declares it in Rust and emits a JSON contract

Lifetime
: the process; readable by others in /proc/PID/cmdline

Fits
: yes

Beyond
: nothing - a value copied once and never changed

Sources
: man-execve

Checked on
: 2026-12-07


<a id="envp"></a>
### environment (envp)

Group
: copied

Phase
: birth

Defined
: NAME=VALUE strings on the new stack, inherited by every child unless removed

Mediator
: kernel (execve)

Timing
: sync

Reach
: tree

Contract
: convention

Contract how
: each variable documented on its own, if at all; argenv declares it

Lifetime
: the process

Fits
: yes

Beyond
: flows to every descendant: an ambient channel nobody declared

Sources
: man-execve

Checked on
: 2026-12-07


<a id="auxv"></a>
### auxiliary vector

Group
: copied

Phase
: birth

Defined
: Key/value pairs from the kernel at exec: hardware capabilities, page size, 16 random bytes, the vDSO's address

Mediator
: kernel (execve)

Timing
: sync

Reach
: process

Contract
: abi

Contract how
: AT_* constants in the uapi headers

Lifetime
: the process

Fits
: yes

Sources
: man-execve

Checked on
: 2026-12-07


<a id="inherited-fds"></a>
### inherited descriptor table (stdin, stdout, stderr and the rest)

Group
: authority

Phase
: birth

Defined
: Every descriptor opened without close-on-exec passes to the new program; 0, 1 and 2 by convention are its input, output and errors

Mediator
: kernel

Reach
: tree

Contract
: convention

Contract how
: fd 0, 1, 2 by habit; socket activation names the rest (LISTEN_FDNAMES)

Lifetime
: the descriptor

Fits
: no

Beyond
: a right to an object, not bytes; what it points to is decided by the parent

Sources
: man-execve,man-sd-notify

Checked on
: 2026-12-07


<a id="credentials"></a>
### credentials and capabilities

Group
: ambient

Phase
: birth

Defined
: User and group ids, supplementary groups and capability sets the process runs with

Mediator
: kernel

Reach
: tree

Contract
: abi

Lifetime
: the process

Fits
: no

Beyond
: authority: decides what every other surface may do

Sources
: man-credentials

Checked on
: 2026-12-07


<a id="namespaces-cgroup"></a>
### namespaces and cgroup

Group
: ambient

Phase
: birth

Defined
: Which mount, pid, net, ipc, uts, user, cgroup and time namespace the process sees, and the cgroup that limits it

Mediator
: kernel

Reach
: tree

Contract
: abi

Lifetime
: the namespace, the cgroup

Fits
: no

Beyond
: changes what a name means: the same path is another file in another mount namespace

Sources
: man-credentials

Checked on
: 2026-12-07


<a id="process-context"></a>
### cwd, root, umask, rlimits, scheduling, signal mask, personality

Group
: ambient

Phase
: birth

Defined
: Attributes inherited across fork and exec that shape how the program's calls behave

Mediator
: kernel

Reach
: tree

Contract
: abi

Lifetime
: the process

Fits
: no

Beyond
: context, not content

Sources
: man-execve,man-signal

Checked on
: 2026-12-07


<a id="seccomp-lsm"></a>
### seccomp filter, Landlock domain, LSM label

Group
: code

Phase
: birth

Defined
: A BPF program judging every syscall, sandbox rules and a security label, inherited and irremovable

Mediator
: kernel, LSM

Reach
: tree

Contract
: abi

Lifetime
: the process

Fits
: no

Beyond
: behaviour and authority, not data

Sources
: man-pidfd-getfd,man-keyrings

Checked on
: 2026-12-07


<a id="executable-image"></a>
### the executable image

Group
: code

Phase
: birth

Defined
: The ELF file (or script with a shebang) execve loads: headers, interpreter, segments

Mediator
: kernel (execve, binfmt)

Timing
: sync

Reach
: machine

Contract
: abi

Contract how
: ELF

Lifetime
: the file

Fits
: partly

Beyond
: it is executed, not read: the schema is the CPU

Sources
: man-execve

Checked on
: 2026-12-07


<a id="dynamic-linker"></a>
### dynamic linker and loaded libraries

Group
: code

Phase
: birth

Defined
: ld.so loads shared libraries into the process from paths the environment can change (LD_PRELOAD, LD_LIBRARY_PATH), and dlopen loads plugins later (NSS, PAM, modules)

Mediator
: ld.so, libc

Timing
: sync

Reach
: machine

Contract
: abi

Contract how
: ELF symbols and versions

Lifetime
: the process

Fits
: no

Beyond
: behaviour injected into the program

Sources
: man-ld-so

Checked on
: 2026-12-07


<a id="systemd-exec"></a>
### service environment: socket activation, notify socket, credentials directory

Group
: authority

Phase
: birth

Defined
: systemd hands a service ready sockets (LISTEN_FDS), a socket to report state (NOTIFY_SOCKET), a read-only directory of secrets and settings, and its directories

Mediator
: systemd (pid 1)

Timing
: sync

Reach
: machine

Contract
: convention

Contract how
: documented variables and keys in systemd's man pages

Lifetime
: the service's run

Fits
: partly

Beyond
: transport set up by the OS - the program gets a descriptor, not an address

Sources
: man-sd-notify,systemd-credentials

Checked on
: 2026-12-07


<a id="regular-files"></a>
### regular files and directories

Group
: copied

Phase
: life

Defined
: read, write and directory listing on a filesystem inode, through the page cache

Mediator
: kernel VFS and the filesystem

Timing
: both

Reach
: machine

Contract
: none

Contract how
: at best a MIME type or a magic number

Lifetime
: a name on disk

Fits
: yes

Beyond
: a name in a shared tree (ambient authority); over NFS a read can hang or fail

Sources
: man-mmap

Checked on
: 2026-12-07


<a id="config-files"></a>
### configuration files

Group
: copied

Phase
: birth

Defined
: Files under /etc, XDG directories and drop-ins a program reads at start or on reload

Mediator
: convention over files

Timing
: sync

Reach
: machine

Contract
: convention

Contract how
: a few formal grammars (systemd units, TOML); JSON Schema for some; argenv plans a Cfg binding

Lifetime
: disk

Fits
: yes

Beyond
: which file wins, and in what order, is a convention of each program

Sources
: man-execve

Checked on
: 2026-12-07


<a id="synthetic-fs"></a>
### /proc, /sys and other kernel filesystems

Group
: copied

Phase
: life

Defined
: Files the kernel answers on read: process state, devices, cgroups, tracing

Mediator
: kernel

Timing
: sync

Reach
: machine

Contract
: convention

Contract how
: sysfs: one value per file; procfs: ad hoc text; netlink YAML for some

Lifetime
: boot

Fits
: partly

Beyond
: a read is a question asked now; the answer can change between two reads

Sources
: man-proc

Checked on
: 2026-12-07


<a id="fuse"></a>
### FUSE (a filesystem served by a program)

Group
: copied

Phase
: life

Defined
: File operations on a mount answered by a userspace daemon through /dev/fuse

Mediator
: kernel and a daemon

Rides on
: regular-files

Timing
: sync

Reach
: machine

Contract
: abi

Contract how
: FUSE opcodes

Lifetime
: the mount

Fits
: partly

Beyond
: any file read may block on another program

Sources
: man-proc

Checked on
: 2026-12-07


<a id="xattrs"></a>
### extended attributes

Group
: copied

Phase
: life

Defined
: Name/value pairs attached to an inode

Mediator
: VFS

Timing
: sync

Reach
: machine

Contract
: convention

Lifetime
: the inode

Fits
: yes

Sources
: man-keyrings

Checked on
: 2026-12-07


<a id="pipes"></a>
### pipes and FIFOs

Group
: copied

Phase
: life

Defined
: An ordered byte stream through a kernel buffer, one end writes, the other reads; a FIFO is one with a name

Mediator
: kernel (pipefs)

Timing
: both

Reach
: tree

Contract
: none

Contract how
: none - except where a shell gives it one (PowerShell, nushell)

Lifetime
: the descriptors; a FIFO's name

Fits
: partly

Beyond
: a stream: ordered, unbounded, blocks when full (backpressure), ends with EOF or SIGPIPE

Sources
: man-pipe

Checked on
: 2026-12-07


<a id="splice-sendfile"></a>
### splice, vmsplice, sendfile, copy_file_range

Group
: copied

Phase
: life

Defined
: Moving pages between descriptors inside the kernel, without copying through the program

Mediator
: kernel

Timing
: sync

Reach
: machine

Contract
: none

Lifetime
: the call

Fits
: yes

Beyond
: proof the kernel already moves regions, not bytes

Sources
: man-pipe

Checked on
: 2026-12-07


<a id="unix-sockets"></a>
### unix sockets

Group
: copied

Phase
: life

Defined
: Stream, datagram or seqpacket connections between processes on one machine, by path, abstract name or as an unnamed pair

Mediator
: kernel (af_unix)

Timing
: both

Reach
: machine

Contract
: none

Contract how
: none at this layer: D-Bus, varlink, Wayland ride on it

Lifetime
: the descriptor; a path

Fits
: partly

Beyond
: a stream or messages, with order and backpressure; also carries rights (descriptors, credentials)

Sources
: man-unix

Checked on
: 2026-12-07


<a id="ip-sockets"></a>
### IP sockets (TCP, UDP, SCTP, MPTCP; QUIC in userspace)

Group
: copied

Phase
: life

Defined
: Connections and datagrams to another machine; TLS in the program or offloaded to the kernel (kTLS)

Mediator
: kernel network stack

Timing
: both

Reach
: network

Contract
: none

Contract how
: none at this layer; the protocol above may have one (OpenAPI, protobuf, AsyncAPI)

Lifetime
: the descriptor

Fits
: partly

Beyond
: partial failure, latency, order per connection only, backpressure (TCP window), identity by address - ambient

Sources
: man-unix

Checked on
: 2026-12-07


<a id="other-socket-families"></a>
### vsock, packet, AF_XDP, AF_ALG, CAN, Bluetooth, qrtr

Group
: copied

Phase
: life

Defined
: Socket families for a VM's host, raw frames, kernel crypto, buses and modems

Mediator
: kernel

Timing
: both

Reach
: vm

Contract
: abi

Lifetime
: the descriptor

Fits
: partly

Beyond
: each a transport of its own with its own failure and order

Sources
: man-unix

Checked on
: 2026-12-07


<a id="netlink"></a>
### netlink

Group
: copied

Phase
: life

Defined
: Type-length-value messages between the kernel and processes: routing, uevents, audit

Mediator
: kernel

Timing
: async

Reach
: machine

Contract
: schema

Contract how
: netlink YAML specs (kernel-ynl) for newer families

Lifetime
: the descriptor

Fits
: partly

Beyond
: messages, async, multicast groups

Sources
: man-netlink,kernel-netlink-specs

Checked on
: 2026-12-07


<a id="message-queues"></a>
### System V and POSIX message queues

Group
: copied

Phase
: life

Defined
: Discrete messages with a type or a priority, kept by the kernel until read

Mediator
: kernel

Timing
: both

Reach
: machine

Contract
: none

Contract how
: the type is an integer

Lifetime
: until removed

Fits
: partly

Beyond
: messages with order and a bound

Sources
: man-shm

Checked on
: 2026-12-07


<a id="ioctl"></a>
### ioctl on device nodes

Group
: copied

Phase
: life

Defined
: A command per driver on a /dev node, its argument a C struct: terminals, input, GPU, KVM, sound, video

Mediator
: drivers

Timing
: sync

Reach
: machine

Contract
: abi

Contract how
: per driver, in the uapi headers

Lifetime
: the descriptor

Fits
: partly

Beyond
: a call with effects on hardware

Sources
: man-proc

Checked on
: 2026-12-07


<a id="binder"></a>
### binder

Group
: copied

Phase
: life

Defined
: Typed calls between processes with object references and descriptor passing, the receiver's buffer mapped by the kernel

Mediator
: kernel binder, servicemanager

Timing
: sync

Reach
: machine

Contract
: schema

Contract how
: AIDL / HIDL

Lifetime
: the node

Fits
: partly

Beyond
: object references (capabilities) and death notices

Sources
: kernel-binderfs

Checked on
: 2026-12-07


<a id="terminal"></a>
### terminal (tty, pty)

Group
: copied

Phase
: life

Defined
: A device pair with a line discipline; modes and window size by ioctl, colours and queries as escape codes inside the bytes

Mediator
: kernel tty

Rides on
: ioctl

Timing
: both

Reach
: machine

Contract
: convention

Contract how
: ECMA-48 escapes, termios

Lifetime
: the session

Fits
: partly

Beyond
: a protocol inside a stream, a state machine, not a layout

Sources
: man-pty,ecma-48

Checked on
: 2026-12-07


<a id="journald-syslog"></a>
### logs (journald, syslog, kmsg)

Group
: copied

Phase
: life

Defined
: Lines or KEY=VALUE fields sent to the logging daemon

Mediator
: systemd-journald

Rides on
: unix-sockets

Timing
: async

Reach
: machine

Contract
: convention

Contract how
: journal fields, MESSAGE_ID

Lifetime
: the journal on disk

Fits
: yes

Sources
: journal-native-protocol

Checked on
: 2026-12-07


<a id="sd-notify"></a>
### sd_notify

Group
: event

Phase
: life

Defined
: Datagrams to the service manager: ready, status, watchdog, store these descriptors

Mediator
: systemd

Rides on
: unix-sockets

Timing
: async

Reach
: machine

Contract
: convention

Contract how
: documented keys

Lifetime
: the service

Fits
: no

Beyond
: a report of state at a time, and a liveness signal

Sources
: man-sd-notify

Checked on
: 2026-12-07


<a id="dbus"></a>
### D-Bus

Group
: copied

Phase
: life

Defined
: A message bus over unix sockets: method calls, signals and properties on named objects, through a broker

Mediator
: dbus-broker or dbus-daemon

Rides on
: unix-sockets

Timing
: both

Reach
: machine

Contract
: schema

Contract how
: type signatures; introspection XML each object serves

Lifetime
: the bus name

Fits
: partly

Beyond
: calls, signals over time, descriptors passed, a broker that decides who may talk

Sources
: dbus-spec

Checked on
: 2026-12-07


<a id="varlink"></a>
### varlink

Group
: copied

Phase
: life

Defined
: JSON method calls over a unix socket, the interface declared in an IDL the service serves

Mediator
: the service itself (systemd's daemons)

Rides on
: unix-sockets

Timing
: sync

Reach
: machine

Contract
: schema

Contract how
: varlink IDL, served by GetInterfaceDescription; a registry under /run/varlink

Lifetime
: the socket

Fits
: partly

Beyond
: calls; streams only as 'more' replies; no rights passed in the IDL

Sources
: varlink,systemd-varlink-style

Checked on
: 2026-12-07


<a id="wayland"></a>
### Wayland

Group
: copied

Phase
: life

Defined
: An object protocol between a program and the compositor over a unix socket; pixels in shared memory or GPU buffers passed as descriptors

Mediator
: compositor

Rides on
: unix-sockets

Timing
: async

Reach
: machine

Contract
: schema

Contract how
: protocol XML

Lifetime
: the connection

Fits
: partly

Beyond
: objects with lifetimes, events, frames timed by the compositor

Sources
: wayland-protocol

Checked on
: 2026-12-07


<a id="x11"></a>
### X11

Group
: copied

Phase
: life

Defined
: A request/reply protocol to the X server, local or over the network, with shared pages for pixels

Mediator
: X server

Rides on
: unix-sockets

Timing
: async

Reach
: network

Contract
: schema

Contract how
: XCB XML

Lifetime
: the connection

Fits
: partly

Beyond
: any client may read any other's input (no authority between clients)

Sources
: x11-xcb

Checked on
: 2026-12-07


<a id="clipboard"></a>
### clipboard and drag-and-drop

Group
: copied

Phase
: life

Defined
: A selection offered by MIME type; the data moved through a pipe from the owner when asked

Mediator
: compositor or X server

Rides on
: wayland

Timing
: async

Reach
: machine

Contract
: convention

Contract how
: MIME types

Lifetime
: while the owner lives

Fits
: partly

Beyond
: an offer first, bytes later, only while the owner lives

Sources
: wayland-protocol,x11-xcb

Checked on
: 2026-12-07


<a id="pipewire"></a>
### PipeWire

Group
: shared

Phase
: life

Defined
: A graph of audio and video nodes: control over a unix socket, the media in shared buffers

Mediator
: pipewire daemon

Rides on
: unix-sockets

Timing
: async

Reach
: machine

Contract
: schema

Contract how
: SPA POD types

Lifetime
: the daemon

Fits
: partly

Beyond
: real time: buffers by deadline

Sources
: pipewire-docs

Checked on
: 2026-12-07


<a id="desktop-services"></a>
### portals, polkit, logind, accessibility

Group
: authority

Phase
: life

Defined
: Desktop daemons over D-Bus that grant files, devices and rights to a program

Mediator
: daemons over D-Bus

Rides on
: dbus

Timing
: async

Reach
: machine

Contract
: schema

Contract how
: D-Bus interfaces

Lifetime
: the daemon

Fits
: no

Beyond
: authority granted, often as a descriptor

Sources
: dbus-spec

Checked on
: 2026-12-07


<a id="keyrings"></a>
### kernel keyrings

Group
: copied

Phase
: life

Defined
: Secrets held by the kernel, found and read by id

Mediator
: kernel

Timing
: sync

Reach
: process

Contract
: convention

Lifetime
: the keyring

Fits
: partly

Beyond
: who may read is the point

Sources
: man-keyrings

Checked on
: 2026-12-07


<a id="foreign-memory"></a>
### another process's memory

Group
: copied

Phase
: life

Defined
: Reading or writing another process's memory with ptrace, process_vm_readv or /proc/PID/mem

Mediator
: kernel, gated by ptrace access

Timing
: sync

Reach
: machine

Contract
: none

Contract how
: raw memory; debug info (DWARF, BTF) at best

Lifetime
: the call

Fits
: yes

Beyond
: the region thesis taken literally - and why it is gated: it needs full authority over the other

Sources
: man-mmap

Checked on
: 2026-12-07


<a id="tracing"></a>
### perf events, ptrace, audit

Group
: copied

Phase
: life

Defined
: What a program does, observed from outside: counters, samples in a shared ring, syscalls

Mediator
: kernel

Timing
: async

Reach
: machine

Contract
: abi

Lifetime
: the descriptor

Fits
: partly

Sources
: man-mmap

Checked on
: 2026-12-07


<a id="fs-notify"></a>
### inotify, fanotify

Group
: event

Phase
: life

Defined
: Filesystem changes delivered as reads; fanotify can also allow or deny an access

Mediator
: kernel

Timing
: async

Reach
: machine

Contract
: abi

Lifetime
: the descriptor

Fits
: no

Beyond
: that something changed, and when; fanotify a decision

Sources
: man-inotify

Checked on
: 2026-12-07


<a id="watch-queue"></a>
### watch_queue

Group
: event

Phase
: life

Defined
: Kernel notifications (key changes) read from a special pipe

Mediator
: kernel

Timing
: async

Reach
: machine

Contract
: abi

Lifetime
: the descriptor

Fits
: no

Sources
: kernel-watch-queue

Checked on
: 2026-12-07


<a id="mmap-shared"></a>
### shared file mapping (mmap MAP_SHARED)

Group
: shared

Phase
: life

Defined
: The page cache of a file mapped into several processes at once

Mediator
: kernel mm

Reach
: machine

Contract
: none

Lifetime
: the mapping and the inode

Fits
: partly

Beyond
: no order (needs a futex or a lock), torn reads, SIGBUS when the file shrinks or its server goes

Sources
: man-mmap

Checked on
: 2026-12-07


<a id="shm"></a>
### System V and POSIX shared memory

Group
: shared

Phase
: life

Defined
: Named shared segments in the ipc namespace or /dev/shm

Mediator
: kernel

Reach
: machine

Contract
: none

Lifetime
: until removed

Fits
: partly

Beyond
: who writes when, who removes it

Sources
: man-shm

Checked on
: 2026-12-07


<a id="memfd"></a>
### memfd and seals

Group
: shared

Phase
: life

Defined
: An anonymous file passed as a descriptor and mapped by the receiver; seals forbid growing, shrinking or writing

Mediator
: kernel shmem

Reach
: machine

Contract
: none

Contract how
: seals promise the bytes stay still, not what they mean

Lifetime
: the last descriptor or mapping

Fits
: yes

Beyond
: nothing once sealed: the thesis's own primitive - a sealed region plus a schema

Sources
: man-memfd

Checked on
: 2026-12-07


<a id="io-uring"></a>
### io_uring and other kernel rings

Group
: shared

Phase
: life

Defined
: Submission and completion rings shared with the kernel; perf, packet and XDP rings likewise

Mediator
: kernel

Timing
: async

Reach
: process

Contract
: abi

Lifetime
: the descriptor

Fits
: partly

Beyond
: order and completion, read by both sides

Sources
: man-io-uring

Checked on
: 2026-12-07


<a id="dma-buf"></a>
### dma-buf and GPU buffers

Group
: shared

Phase
: life

Defined
: Device buffers shared between drivers and processes as descriptors, guarded by fences

Mediator
: kernel dma-buf, DRM

Timing
: async

Reach
: machine

Contract
: none

Contract how
: format and modifier said elsewhere (Wayland)

Lifetime
: the descriptor

Fits
: partly

Beyond
: a handle and a fence come with the pages

Sources
: kernel-dma-buf

Checked on
: 2026-12-07


<a id="userfaultfd"></a>
### userfaultfd

Group
: shared

Phase
: life

Defined
: A process fills its own page faults from a handler

Mediator
: kernel

Timing
: async

Reach
: process

Contract
: abi

Lifetime
: the descriptor

Fits
: partly

Beyond
: a region filled on demand - lazy, may fail

Sources
: man-mmap

Checked on
: 2026-12-07


<a id="device-memory"></a>
### device registers and DMA (VFIO, UIO, /dev/mem)

Group
: shared

Phase
: life

Defined
: A device's memory or physical memory mapped into the program

Mediator
: vfio, kernel

Reach
: machine

Contract
: convention

Contract how
: the device's datasheet

Lifetime
: the descriptor

Fits
: partly

Beyond
: a write is an action on hardware

Sources
: kernel-cxl

Checked on
: 2026-12-07


<a id="cxl-memory"></a>
### CXL memory

Group
: shared

Phase
: life

Defined
: Memory shared or pooled across hosts, seen as DAX devices or NUMA nodes

Mediator
: cxl driver

Reach
: network

Contract
: none

Lifetime
: the region

Fits
: partly

Beyond
: coherence across hosts is specified (CXL 3) but not in devices reported so far

Sources
: kernel-cxl

Checked on
: 2026-12-07


<a id="rdma"></a>
### RDMA memory regions

Group
: shared

Phase
: life

Defined
: Registered memory another machine reads or writes without this CPU

Mediator
: rdma-core, ib_uverbs

Timing
: async

Reach
: network

Contract
: none

Lifetime
: the registration

Fits
: partly

Beyond
: one-sided reads within a rack; completions and failures on queues

Sources
: rdma-core

Checked on
: 2026-12-07


<a id="kernel-written-words"></a>
### rseq, vDSO data, robust futex list

Group
: shared

Phase
: life

Defined
: Words in the program's memory the kernel writes or reads on its own

Mediator
: kernel

Reach
: process

Contract
: abi

Lifetime
: the thread

Fits
: yes

Sources
: man-execve

Checked on
: 2026-12-07


<a id="fd-passing"></a>
### descriptor passing (SCM_RIGHTS)

Group
: authority

Phase
: life

Defined
: A descriptor duplicated into the peer over a unix socket

Mediator
: af_unix

Rides on
: unix-sockets

Timing
: sync

Reach
: machine

Contract
: none

Lifetime
: the descriptor

Fits
: no

Beyond
: a capability: the right to an object, unforgeable

Sources
: man-unix

Checked on
: 2026-12-07


<a id="peer-credentials"></a>
### peer credentials (SO_PEERCRED, SCM_PIDFD)

Group
: authority

Phase
: life

Defined
: The kernel vouches for who is at the other end of a unix socket

Mediator
: af_unix

Rides on
: unix-sockets

Timing
: sync

Reach
: machine

Contract
: abi

Lifetime
: the connection

Fits
: no

Beyond
: identity, which no region can carry

Sources
: man-unix,scm-pidfd-patch

Checked on
: 2026-12-07


<a id="pidfd"></a>
### pidfd

Group
: authority

Phase
: life

Defined
: A stable handle to a process: signal it, wait for it, take a descriptor from it, enter its namespaces

Mediator
: kernel (pidfs)

Timing
: both

Reach
: machine

Contract
: abi

Lifetime
: the descriptor

Fits
: no

Beyond
: a reference to a living thing

Sources
: man-signal,man-pidfd-getfd

Checked on
: 2026-12-07


<a id="ptrace-seccomp-notify"></a>
### ptrace and seccomp user notification

Group
: authority

Phase
: life

Defined
: One process controls another, or answers its syscalls and injects descriptors

Mediator
: kernel

Timing
: sync

Reach
: machine

Contract
: abi

Lifetime
: the attach

Fits
: no

Beyond
: control

Sources
: man-pidfd-getfd

Checked on
: 2026-12-07


<a id="mount-fds"></a>
### detached mounts and file handles

Group
: authority

Phase
: life

Defined
: A mount or a file reference handed to another process as a descriptor or bytes

Mediator
: kernel

Timing
: sync

Reach
: machine

Contract
: abi

Lifetime
: the descriptor

Fits
: no

Sources
: man-pidfd-getfd

Checked on
: 2026-12-07


<a id="signals"></a>
### signals

Group
: event

Phase
: life

Defined
: Asynchronous notices to a process; standard ones coalesce and carry nothing, realtime ones queue with one word

Mediator
: kernel

Timing
: async

Reach
: machine

Contract
: convention

Contract how
: the meaning of each signal by habit (SIGHUP: reload)

Lifetime
: pending until delivered

Fits
: no

Beyond
: that and when something happened; interrupts the program

Sources
: man-signal

Checked on
: 2026-12-07


<a id="exit-status"></a>
### exit status

Group
: event

Phase
: death

Defined
: Eight bits, or the signal that killed it, reported to the parent or a pidfd when the process ends

Mediator
: kernel

Timing
: async

Reach
: tree

Contract
: convention

Contract how
: 0 is success; sysexits.h; argenv can list exit statuses

Lifetime
: until reaped

Fits
: no

Beyond
: the end of a program, and its outcome

Sources
: man-signal

Checked on
: 2026-12-07


<a id="core-dump"></a>
### core dump

Group
: copied

Phase
: death

Defined
: The memory image written on a crash, to a file or to systemd-coredump

Mediator
: kernel, systemd-coredump

Timing
: async

Reach
: machine

Contract
: abi

Contract how
: ELF core

Lifetime
: disk

Fits
: yes

Beyond
: the program's whole memory as a region - read with its debug info as the schema

Sources
: man-ld-so

Checked on
: 2026-12-07


<a id="sync-primitives"></a>
### futex, locks, semaphores, fences

Group
: event

Phase
: life

Defined
: Waiting and waking on a word in shared memory, advisory and mandatory locks, counters, GPU fences

Mediator
: kernel

Timing
: sync

Reach
: machine

Contract
: abi

Lifetime
: none, or the descriptor

Fits
: no

Beyond
: order and time over a shared region: the protocol a region lacks

Sources
: man-futex,kernel-dma-buf

Checked on
: 2026-12-07


<a id="event-fds"></a>
### eventfd, timerfd, signalfd, epoll, pressure triggers

Group
: event

Phase
: life

Defined
: Counters, timer expiries, signals and readiness made into descriptors a program can wait on

Mediator
: kernel

Timing
: async

Reach
: machine

Contract
: abi

Lifetime
: the descriptor

Fits
: no

Beyond
: time and readiness

Sources
: man-futex

Checked on
: 2026-12-07


<a id="imposed"></a>
### scheduling, faults, OOM kill, freezing, clock steps

Group
: ambient

Phase
: imposed

Defined
: What the kernel or the machine does to a running program: preempt, fault, kill, freeze, step its clock

Mediator
: kernel, machine

Reach
: process

Contract
: none

Lifetime
: -

Fits
: no

Beyond
: seen only as time passing or a fault

Sources
: man-mmap,man-signal

Checked on
: 2026-12-07


<a id="errno"></a>
### syscall results and errno

Group
: event

Phase
: life

Defined
: Each call's return value and error number - including denials by seccomp or an LSM

Mediator
: kernel

Timing
: sync

Reach
: process

Contract
: abi

Lifetime
: the call

Fits
: no

Beyond
: failure, as a value

Sources
: man-signal

Checked on
: 2026-12-07
