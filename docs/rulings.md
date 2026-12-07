<!-- Generated from data/ by tad. Do not edit by hand. -->

# Rulings

### Row 1

Question
: a-lisp-for-one

Dimension
: memory

Value
: no-gc

Stance
: learn

Why
: Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Decided
: 2026-12-07


### Row 2

Question
: a-lisp-for-one

Dimension
: memory

Value
: gc-native

Stance
: leave

Why
: A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Decided
: 2026-12-07


### Row 3

Question
: a-lisp-for-one

Dimension
: memory

Value
: own-vm

Stance
: leave

Why
: A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Decided
: 2026-12-07


### Row 4

Question
: a-lisp-for-one

Dimension
: memory

Value
: host-runtime

Stance
: leave

Why
: Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Decided
: 2026-12-07


### Row 5

Question
: a-lisp-for-one

Dimension
: memory

Value
: interpreter

Stance
: leave

Why
: A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Decided
: 2026-12-07


### Row 6

Question
: a-lisp-for-one

Dimension
: purpose

Value
: embedded-in-host

Stance
: learn

Why
: The one place a Lisp may earn its keep in one: a REPL inside crius' Rust shell over live typed values - if a host is Rust, the Lisp shares its values

Decided
: 2026-12-07


### Row 7

Question
: a-lisp-for-one

Dimension
: purpose

Value
: configuration-and-os

Stance
: learn

Why
: Guix shows a whole system as one declared value in one language; learn the model (desired state, extensions, generations); do not adopt the language: it replaces the distro's owners instead of joining them, and leaves /var to hand steps like every model

Decided
: 2026-12-07


### Row 8

Question
: a-lisp-for-one

Dimension
: purpose

Value
: data-and-facts

Stance
: learn

Why
: Facts, history, Datalog and pull are the model the author asks for instead of an ORM; take it into tad and Rust (question a-store-of-facts-for-one)

Decided
: 2026-12-07


### Row 9

Question
: a-lisp-for-one

Dimension
: purpose

Value
: systems

Stance
: learn

Why
: Systems Lisps (Carp, Pre-Scheme, Scopes) prove a Lisp can be low-level; Rust already is ours there, with the users and the tools

Decided
: 2026-12-07


### Row 10

Question
: a-lisp-for-one

Dimension
: purpose

Value
: proof-and-types

Stance
: learn

Why
: Static types inside a live Lisp (Coalton, Typed Racket, Shen) is the idea a Rust REPL lacks; learn, no runtime of theirs

Decided
: 2026-12-07


### Row 11

Question
: a-lisp-for-one

Dimension
: purpose

Value
: scripting

Stance
: leave

Why
: A script is not at home because no language is: the need it cannot declare is answered by declared needs and their owners (question a-script-that-declares-its-needs), not by a scripting Lisp

Decided
: 2026-12-07


### Row 12

Question
: a-lisp-for-one

Dimension
: purpose

Value
: general

Stance
: leave

Why
: A second general-purpose language beside Rust splits our code, tools and reviewers in two (practice 21)

Decided
: 2026-12-07


### Row 13

Question
: a-lisp-for-one

Dimension
: purpose

Value
: teaching-and-research

Stance
: leave

Why
: Teaching and research systems: read when an idea needs them, never a dependency

Decided
: 2026-12-07


### Row 14

Question
: a-script-that-declares-its-needs

Dimension
: satisfied_by

Value
: own-store

Stance
: learn

Why
: Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Decided
: 2026-12-07


### Row 15

Question
: a-script-that-declares-its-needs

Dimension
: satisfied_by

Value
: distro-manager

Stance
: learn

Why
: Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Decided
: 2026-12-07


### Row 16

Question
: a-script-that-declares-its-needs

Dimension
: satisfied_by

Value
: distro-package

Stance
: adopt

Why
: The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Decided
: 2026-12-07


### Row 17

Question
: a-script-that-declares-its-needs

Dimension
: satisfied_by

Value
: container-or-image

Stance
: learn

Why
: Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Decided
: 2026-12-07


### Row 18

Question
: a-script-that-declares-its-needs

Dimension
: satisfied_by

Value
: checks-only

Stance
: adopt

Why
: A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Decided
: 2026-12-07


### Row 19

Question
: a-script-that-declares-its-needs

Dimension
: satisfied_by

Value
: reads-only

Stance
: adopt

Why
: The read side of the join: osquery, pacman -Q/-F, pkgfile, nix-locate answer what is, from its owner

Decided
: 2026-12-07


### Row 20

Question
: the-os-described-as-data

Dimension
: with_rust

Value
: inside

Stance
: adopt

Why
: the only group whose values stay Rust's own, in our process, with no second runtime: the stack is chosen from here - tad on DuckDB for rows and queries, ascent for the fixed recursive checks; within it, a dormant engine (CozoDB) or a second store (IndraDB, Oxigraph) is still left by its own row

Decided
: 2026-12-07


### Row 21

Question
: the-os-described-as-data

Dimension
: with_rust

Value
: beside

Stance
: leave

Why
: a JVM, a Go runtime, a server or another language's evaluator owns the values beside Rust's, so every fact crosses a boundary and gets a second shape - the translator the author wants gone (the same reason as the Lisp decision). Their ideas are taken without the runtime: Datomic's facts and pull, Nix's typed options, Guix's service graph, osquery's table per owner, mgmt's watching

Decided
: 2026-12-07


### Row 22

Question
: the-os-described-as-data

Dimension
: with_rust

Value
: through-c

Stance
: learn

Why
: held through C inside DuckDB or linked in: DuckPGQ would give graph patterns over tad's own tables, Souffle full Datalog; both wait until a question needs them that a recursive query or ascent cannot answer plainly

Decided
: 2026-12-07


### Row 23

Question
: every-program-an-actor-with-declared-inputs

Dimension
: boundary

Value
: vm

Stance
: leave

Why
: A VM per actor costs memory per actor (Qubes: 6 GB official, 8 GB still poor) and needs hardware virtualisation; walleye has 4 GB and Qualcomm's hypervisor at EL2 (reported, not measured). The lab machine has /dev/kvm, but a VM per program buys nothing the view of a unit does not, for programs we run ourselves.

Decided
: 2026-12-07


### Row 24

Question
: every-program-an-actor-with-declared-inputs

Dimension
: boundary

Value
: own-kernel

Stance
: learn

Why
: Fuchsia, Genode, Plan 9 and the Hurd hold the idea whole - a parent routes each declared need to a provider - and each asks every program to be ported or rewritten; none runs on Qualcomm. We take the routing model, not the kernel (decision 2026-12-02-one-is-the-join-among-owners: over mainline Linux).

Decided
: 2026-12-07


### Row 25

Question
: every-program-an-actor-with-declared-inputs

Dimension
: boundary

Value
: linux-namespaces

Stance
: adopt

Why
: Each program's own view of the one tree, built from binds, costs milliseconds and no copies (measured: +3.4 ms bubblewrap, +10 ms systemd). Adopted through the owner already chosen for units - systemd - not through a second launcher or store (Flatpak, Snap, Nix, Guix each bring one).

Decided
: 2026-12-07


### Row 26

Question
: every-program-an-actor-with-declared-inputs

Dimension
: boundary

Value
: policy-only

Stance
: learn

Why
: A filter on the one tree (Landlock, a UID, SELinux) narrows and never swaps; Landlock is the fence a program of ours adds inside its view. Android's VINTF is the model to learn: needs declared with versions against provisions declared, matched both ways before an update.

Decided
: 2026-12-07


### Row 27

Question
: every-program-an-actor-with-declared-inputs

Dimension
: boundary

Value
: language-runtime

Stance
: learn

Why
: Inside one runtime (wasm components, BEAM) inputs are typed and swappable - by composition, by hot loading - but only for programs written for that runtime. It is the model for crius' typed channels between programs, not a way to wrap any program.

Decided
: 2026-12-07


### Row 28

Question
: every-program-an-actor-with-declared-inputs

Dimension
: boundary

Value
: none

Stance
: leave

Why
: Without a boundary a declared input is a promise nobody holds: GoboLinux's versions side by side serve everyone the same symlink. Varlink keeps its own adoption for what it is - the typed interface an input is asked through - and needs a boundary to be the only way in.

Decided
: 2026-12-07


### Row 29

Question
: every-program-an-actor-with-declared-inputs

Dimension
: swap

Value
: live

Stance
: adopt

Why
: Where the owner already does it: systemctl bind puts a file into a running unit's view; Snap's connect hooks and Plan 9's bind show it works when the program is told. Not a new mechanism of ours.

Decided
: 2026-12-07


### Row 30

Question
: every-program-an-actor-with-declared-inputs

Dimension
: swap

Value
: restart

Stance
: adopt

Why
: The default: a need rebound takes effect on the actor's next start; socket activation keeps callers waiting on the socket while the provider behind it is replaced (Genode, Flatpak, Guix, varlink all sit here).

Decided
: 2026-12-07


### Row 31

Question
: every-program-an-actor-with-declared-inputs

Dimension
: swap

Value
: rebuild

Stance
: leave

Why
: A swap that needs a new image or closure (Silverblue, Nix) belongs to packaging, already the distro package's (decision 2026-12-07-needs-declared-once-made-true-by-their-owners).

Decided
: 2026-12-07


### Row 32

Question
: every-program-an-actor-with-declared-inputs

Dimension
: swap

Value
: test-only

Stance
: learn

Why
: Fuchsia's Realm Builder: the test harness builds the realm with mocks. Our mock is the same binding row pointed at a mock provider, on a running system as in a test.

Decided
: 2026-12-07


### Row 33

Question
: a-programs-surface

Dimension
: transport

Value
: os-plug

Stance
: learn

Why
: Plan 9, QNX, Mach, Amoeba, Erlang, Fuchsia's Overnet: transport as a part of the OS worked each time, and each time only for trusted machines or by hiding failure - Overnet was replaced by an explicit remote endpoint, Qnet does not authenticate, Erlang's nodes trust each other fully. We take the shape (the program never sees the wire) and leave the transparency. Socket activation is the plug that holds today, for binding.

Decided
: 2026-12-07


### Row 34

Question
: a-programs-surface

Dimension
: transport

Value
: library

Stance
: learn

Why
: Zenoh, iceoryx2's tunnel, DDS, gRPC, Cap'n Proto, varlink over ssh: one library in each program, local or remote by configuration - the nearest working form of the thesis. None carries the schema and the semantics together (Zenoh carries an encoding tag). The remote binding is chosen among them by a measure, not now.

Decided
: 2026-12-07


### Row 35

Question
: a-programs-surface

Dimension
: transport

Value
: broker

Stance
: leave

Why
: Sidecars and buses between programs: transport pulled out, at 1.4-2.1 ms a call (Dapr) and up to 185% latency (meshes); remote D-Bus never matured. A broker in every path is the cost the thesis wants to avoid.

Decided
: 2026-12-07


### Row 36

Question
: a-programs-surface

Dimension
: transport

Value
: none

Stance
: adopt

Why
: The local half needs no transport of ours: Android's FMQ, seL4's LionsOS, Singularity and sealed memfd over SCM_RIGHTS show a region set up once by a typed call and then read in place. This is where one starts.

Decided
: 2026-12-07


### Row 37

Question
: a-programs-surface

Dimension
: passes

Value
: shared

Stance
: adopt

Why
: Adopted for values that are sealed (memfd seals, single ownership as in Singularity) and set up by a typed call (Android FMQ); a shared mutable region stays inside one program's failure domain - TOCTOU (Varda, MMCaps) and DSM's history say so.

Decided
: 2026-12-07


### Row 38

Question
: a-programs-surface

Dimension
: passes

Value
: copy

Stance
: adopt

Why
: Copying is what crosses machines, what WASI chose at every boundary and what varlink and nushell do; for small values it costs less than setting up a region.

Decided
: 2026-12-07


### Row 39

Question
: a-programs-surface

Dimension
: passes

Value
: handle

Stance
: adopt

Why
: A descriptor passed is a capability: Fuchsia, Mojo, Binder and Unix fds carry authority with the reference - the answer to who may read, which no region can carry.

Decided
: 2026-12-07


### Row 40

Question
: a-programs-surface

Dimension
: passes

Value
: stream

Stance
: learn

Why
: Plan 9 and Redox made everything a stream of file operations and lost the shape: each service's format was its own convention. A stream door must declare its schema and backpressure.

Decided
: 2026-12-07


### Row 41

Question
: a-programs-surface

Dimension
: contract

Value
: idl

Stance
: learn

Why
: An IDL written first (FIDL, .capnp, .proto, AIDL, WIT) gives the best evolution rules but is a second artifact beside the code; argenv's rule is one artifact. Emit an IDL from the Rust declaration (as zlink and zbus do), never write one by hand.

Decided
: 2026-12-07


### Row 42

Question
: a-programs-surface

Dimension
: contract

Value
: language-types

Stance
: adopt

Why
: The Rust type is the contract, as in iceoryx2, Singularity, zlink and argenv - emitted as a document other languages can check.

Decided
: 2026-12-07


### Row 43

Question
: a-programs-surface

Dimension
: contract

Value
: self-describing

Stance
: learn

Why
: Arrow carries the schema with the data: the reader needs no prior contract, at a size and parse cost; useful for a remote value, not needed locally.

Decided
: 2026-12-07


### Row 44

Question
: a-programs-surface

Dimension
: contract

Value
: none

Stance
: leave

Why
: Plan 9, Redox, Zenoh, Twizzler, raw memfd: bytes without a declared shape is the mess the author names.

Decided
: 2026-12-07


### Row 45

Question
: a-program-composition

Dimension
: views

Value
: round-trip

Stance
: learn

Why
: Two or more syntaxes printed and parsed back into one structure work - but only over one semantics (OCaml under Reason and camlp5, Scala under its two layouts, Lean under notations, a typed model under MPS). The pattern a skin of ours would follow; none of them is a tool for Rust.

Decided
: 2026-12-07


### Row 46

Question
: a-program-composition

Dimension
: views

Value
: one-way

Stance
: learn

Why
: Many surfaces lowered into one core (Racket's #lang, Rhombus, Elixir on BEAM, decompilers to C): proves a language can be a front end, but nothing prints the core back as another surface, so it is not a view one could switch.

Decided
: 2026-12-07


### Row 47

Question
: a-program-composition

Dimension
: views

Value
: read-only

Stance
: leave

Why
: One structure read across languages - universal ASTs (Babelfish, Semantic), one interpreter framework (Truffle), interface types (WIT): the semantics do not line up, so they stayed analysis or boundaries, and two of them are archived.

Decided
: 2026-12-07


### Row 48

Question
: a-program-composition

Dimension
: views

Value
: one

Stance
: learn

Why
: A single surface kept exact - lossless trees (Roslyn, rowan, tree-sitter) and Unison's names as metadata: the base every skin would print from, and the proof that names and layout can sit beside the structure rather than in it.

Decided
: 2026-12-07


### Row 49

Question
: a-programs-surface

Dimension
: cli

Value
: first

Stance
: leave

Why
: The CLI as the declaration is where the drift comes from: printed text a contract nobody signed, precedence re-coded per program, a machine twin bolted on (git porcelain, jc). Kept as a door, never as the source.

Decided
: 2026-12-07


### Row 50

Question
: a-programs-surface

Dimension
: cli

Value
: beside

Stance
: learn

Why
: LSP, MCP, Jupyter, AppleScript, COM: a typed surface declared apart from the command line works, but two declarations drift - AppleScript dictionaries written beside the code were thin or wrong.

Decided
: 2026-12-07


### Row 51

Question
: a-programs-surface

Dimension
: cli

Value
: none

Stance
: leave

Why
: Smalltalk images, Genera as a whole, notebooks: no command line only inside one closed world, at the cost of text, diffs and reproducibility - each added files or a command line back.

Decided
: 2026-12-07


### Row 52

Question
: a-programs-surface

Dimension
: cli

Value
: rendered

Stance
: adopt

Why
: What lasted at scale: systemd's ctl tools as clients of varlink, PowerShell's parameters from the cmdlet's type, CLIM's command line from typed commands, App Intents, clap derive, AWS from service models. One declaration, the command line one rendering of it.

Decided
: 2026-12-07
