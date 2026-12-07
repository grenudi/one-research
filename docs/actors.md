# Every program an actor with declared inputs

**The question.** Every program on a computer sees the whole machine and takes whatever it finds there: the libraries installed, the files in /etc, the services running. Nothing says what it actually needs from whom, so you cannot hand it a fake to test it, hold one library at an old version for it alone, or change what it uses while it runs. The author asked: could every program run in its own box that looks like an ordinary Linux system, declare what it takes from other programs, and be fed the real thing, a fake, a fixed version, or a change while it runs - one way for all software? And has someone built it?

**The answer.** Nobody has built it for any program as it is. Systems that have the whole idea - Google's Fuchsia, Genode, Plan 9, Sandstorm - make every program be rewritten for them. Linux has the boxes (each program's own view of the files, made in milliseconds) but no list of what goes in. Our answer: a program already declares what it needs (decided earlier). Add one row per need saying who answers it - the real one, a fake, a pinned version, another program - and let systemd, which already starts the programs, build each one's view from those rows. Changing the row changes what the program gets; systemd can even slip a file into a program that is running.

**What comes next.** First, a way to ask what a running program actually sees (no tool answers that today). Then the row that binds each need to its provider. Then systemd building each program's view from those rows and changing it live - proven by a test that swaps a file under a running program and checks it saw the change without restarting. On the phone, first read whether its kernel has the pieces.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q actors`, 2026-12-07) - 25 systems in 6 groups, 33 sources each read on the day it names. It builds on [what a script needs](needs.md) and [the OS described as data](os-data.md).*

## 1. The shape

A container per program, but made by the system's own service manager from a list of what each program needs and who gives it - not a new container system. A program declares what it needs (already decided). One new row per need says who answers it. systemd, which already runs the program, builds what the program sees from those rows - and can change it while the program runs.

```mermaid
flowchart LR
    needs["needs, declared once in Rust<br/>(argenv grown)<br/>/etc/app.conf, libfoo, a D-Bus name"]
    subgraph rows["tad rows"]
        bind[("binding: actor · need · provider")]
    end
    needs --> bind
    real["the real one"] -.-> bind
    mock["a mock"] -.-> bind
    pinned["a pinned version<br/>(an extension image)"] -.-> bind
    other["another actor<br/>(a socket, a varlink interface)"] -.-> bind
    subgraph sd["the systemd crate: render, read, check"]
        render["render the view<br/>BindReadOnlyPaths, TemporaryFileSystem,<br/>ExtensionImages, DynamicUser, sockets"]
        read[["read: what the actor sees<br/>(actor_view - nobody answers it yet)"]]
    end
    bind --> render --> actor["the actor: a program that sees<br/>an ordinary FHS, only what is bound"]
    actor --> read --> drift{{"drift: bound vs seen"}}
    bind --> drift
    live["change a binding live:<br/>systemctl bind, socket activation"] --> actor
    classDef gap fill:#fef3c7,stroke:#b45309,color:#111827
    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827
    class read gap
    class bind new
```

*What to see: the blue row is the one new thing; the amber box is what no tool answers today, so it is the first step. A mock and a pinned version are not two features - they are two values of the same row.*

## 2. The field, by what keeps a program from the others

Each system answers five things: what it isolates, where a program says what it takes, whether a dependency can be swapped for a mock or a pinned version while it runs, what it costs, and where it broke for the people who used it.

```mermaid
flowchart TB
    vm["A virtual machine per program<br/>2 systems<br/><i>leave</i>"]
    own_kernel["An OS of its own<br/>4 systems<br/><i>learn</i>"]
    linux_namespaces["Its own view of Linux<br/>12 systems<br/><i>adopt</i>"]
    policy_only["A filter on the one tree<br/>2 systems<br/><i>learn</i>"]
    language_runtime["Inside one runtime<br/>2 systems<br/><i>learn</i>"]
    none["No boundary<br/>3 systems<br/><i>leave</i>"]
    classDef adopt fill:#dcfce7,stroke:#15803d,color:#111827
    classDef learn fill:#dbeafe,stroke:#1d4ed8,color:#111827
    classDef leave fill:#f3f4f6,stroke:#6b7280,color:#111827
    class linux_namespaces adopt
    class own_kernel,policy_only,language_runtime learn
    class vm,none leave
```

### 2.1 A virtual machine per program (2)

*a hypervisor keeps each program or group in a machine of its own.* **Ruled: leave.** A VM per actor costs memory per actor (Qubes: 6 GB official, 8 GB still poor) and needs hardware virtualisation; walleye has 4 GB and Qualcomm's hypervisor at EL2 (reported, not measured). The lab machine has /dev/kvm, but a VM per program buys nothing the view of a unit does not, for programs we run ourselves.

| Name | What it isolates and relates | Where needs are declared | Swap | Cost | Where it broke | Stance |
|---|---|---|---|---|---|---|
| [Qubes OS](https://www.qubes-os.org) | a VM per domain of trust, templates shared, qrexec calls between them under a policy | qrexec policy files and the template each qube is based on | on restart | officially 6 GB of memory; users say 8 GB is still a bad experience and 4 GB unusable | memory, hardware support, copy and paste between qubes as a chore | **leave** isolation by VMs costs memory per actor; the swap (another template) takes a qube restart |
| Spectrum | not verified on 2026-12-02 | Nix-built compartments, each a VM on crosvm with virtio devices it is given | on restart | hardware support not stated | needs hardware virtualisation and memory per VM; still experimental after five years | **unknown** typed-model aspects not verified from the page read |

### 2.2 An OS of its own (4)

*a microkernel or Plan 9: programs are written or ported for it, and a parent routes what each gets.* **Ruled: learn.** Fuchsia, Genode, Plan 9 and the Hurd hold the idea whole - a parent routes each declared need to a provider - and each asks every program to be ported or rewritten; none runs on Qualcomm. We take the routing model, not the kernel (decision 2026-12-02-one-is-the-join-among-owners: over mainline Linux).

| Name | What it isolates and relates | Where needs are declared | Swap | Cost | Where it broke | Stance |
|---|---|---|---|---|---|---|
| Fuchsia component framework and FIDL | component manifests with typed capabilities routed by use/offer/expose along an instance tree; FIDL typed IPC with generated bindings incl. Rust | a component manifest (CML): use, offer, expose of typed capabilities - protocols, directories, services - routed by the parent along the instance tree | in tests only | own kernel and driver framework; single-vendor direction | every program is rewritten as a component; Linux programs come in through Starnix; on a running product the routes are fixed in manifests, so a mock or another version means a rebuild - Realm Builder swaps them only inside a test | **learn** best documented vocabulary for manifests, capability routing and typed IPC |
| GNU Hurd translators | a user-space server (translator) attached to any node of the tree, by its owner, while others use it | settrans on a node names the program that answers it | live | not measured | after decades, still not a daily system; drivers and hardware lag | **learn** per-node providers swapped live by an ordinary user: a mock filesystem is one settrans away (from the known record, not re-read) |
| Genode and Sculpt OS | component tree with parent-routed sessions; system configuration as one tree (XML until 26.11, now HID format) | each component asks for sessions by service name; its parent routes every session to a provider in the deploy configuration | on restart | own driver ports per SoC; C++; not Rust | every program is ported to Genode; few machines run it (PinePhone, no Qualcomm); editing a route restarts the child that holds it | **learn** only component system verified on a real ARM64 phone; method of reusing Linux drivers is instructive; porting to Qualcomm would duplicate mainline work |
| Plan 9 / 9front | per-process namespaces of file trees over 9P; content is bytes with per-file conventions, no type system | nothing: the parent or the profile builds the namespace with bind and mount | live | untyped by its own papers | never left research; Linux took per-process mount namespaces, but setting one up stays a privileged act, so ordinary programs never got their own view | **learn** namespaces as per-program views |

### 2.3 Its own view of Linux (12)

*mount, user and pid namespaces: the program sees a tree built for it from binds of the one tree.* **Ruled: adopt.** Each program's own view of the one tree, built from binds, costs milliseconds and no copies (measured: +3.4 ms bubblewrap, +10 ms systemd). Adopted through the owner already chosen for units - systemd - not through a second launcher or store (Flatpak, Snap, Nix, Guix each bring one).

| Name | What it isolates and relates | Where needs are declared | Swap | Cost | Where it broke | Stance |
|---|---|---|---|---|---|---|
| [Dapr](https://dapr.io) | a sidecar beside each service offering state, pub-sub and bindings through one API; the backing store is a component chosen by config | component YAML: which store or broker answers each building block | on restart | not measured | another runtime beside every service; the API is the lowest common denominator of its backends | **leave** declared inputs swapped by config - a real store, an in-memory one for tests - but for cloud services in containers, through a sidecar of its own (from the known record, not re-read) |
| [Flatpak (manifests, runtimes)](https://github.com/flatpak/flatpak) | Manifest declares runtime, SDK, modules and finish-args permissions; for desktop apps, not system state | finish-args in the manifest (filesystems, sockets, D-Bus names) and portals asked at run time | on restart | not measured | many apps ask for the whole home or host, so the sandbox is nominal; portals cover only what was designed for; a flatpak override or a pinned runtime commit takes effect on the next start | **learn** by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit |
| Nix buildFHSEnv | a program sees an ordinary FHS built by bubblewrap from a Nix closure: every library at the version the lock pins | a Nix expression listing the packages; a flake lock pins them | on rebuild | not measured | a store beside the distro; a change of version is a rebuild; used mostly to run binaries that expect FHS on NixOS | **learn** the nearest to the author's picture - ordinary FHS, pinned versions per program - but Nix is the second owner of programs our needs decision rejected (from the known record, not re-read) |
| NixOS declarative containers | nspawn containers declared as NixOS options, sharing the host's store read-only | containers.NAME in the system configuration: binds, network, the config inside | on restart | not measured | weak isolation by default (shared store, privileged); only on NixOS | **learn** the whole-OS declaration reaching each container; a swap is a rebuild-switch that restarts it (from the known record, not re-read) |
| [Sandstorm](https://sandstorm.org) | a grain: one instance of an app per document, in its own sandbox, reaching others only through capabilities | the app's manifest, and powerbox requests by descriptor at run time; the user picks which grain answers | live | not measured | every app had to be packaged for it; the company stopped in 2017 and the catalogue thinned; a community keeps it alive | **learn** the cleanest 'declared input, provider chosen live' for apps: a request names a type, a person or policy picks the provider; but it is a server for web apps, not an OS |
| [Snapcraft (snapcraft.yaml)](https://github.com/canonical/snapcraft) | Declares build-packages and stage-packages (from apt), plugs and daemons; tied to snapd and the Snap Store | plugs and slots in snap.yaml, by interface name; connected automatically when one candidate slot exists, else by snap connect | live | not measured | forced auto-refresh until holds came; slow first start from squashfs; one store run by Canonical; a connect or disconnect hook runs live, but the app must cope with losing access while it runs | **learn** by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit |
| Vanilla OS | an A/B image (ABRoot) and packages of any distro in containers (apx over distrobox) | apx stacks: which distro's manager a container uses | on restart | not measured | each container is a distro to update; desktop integration through exported launchers | **leave** containers per package manager, not per program; changed its base between releases (from the known record, not re-read) |
| [bubblewrap](https://github.com/containers/bubblewrap) | an unprivileged launcher that builds one process's mount, pid, user and network namespaces from its arguments | nothing: the caller passes each bind on the command line | on restart | measured 2026-12-07: 3.95 ms a start against 0.55 ms (+3.4 ms); a shell inside held 3 MB resident, nothing copied | policy is all on the caller: it is a tool to build sandboxes, not one | **learn** the primitive under Flatpak and Nix's FHS environments; for programs systemd runs, systemd's own directives do the same as the owner, so a second launcher is not needed |
| [guix shell (shebang, manifest.scm)](https://codeberg.org/guix/guix) | Declares packages per script or manifest, pinned with time-machine. Limits: the kernel's 127-byte shebang; the first time-machine run is slow | a manifest of packages; --container gives the process only their closure, --emulate-fhs an ordinary FHS | on restart | not measured | a second owner of programs beside the distro (decision 2026-12-07-needs-declared-once-made-true-by-their-owners); pinned by channels or time-machine, swapped on the next start | **learn** by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system |
| systemd portable services | an image carrying a service and its own /usr, attached to the host's systemd with a profile (default, strict, trusted) | the image and the profile; extensions layered on it | on restart | not measured | little uptake outside systemd's own circles; images built by hand | **learn** pinned versions per service as images, run by the one owner; heavier than ExtensionImages on a unit (from the known record, not re-read) |
| [systemd unit sandboxing and live bind](https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html) | each unit's own view of the one tree: RootImage, BindReadOnlyPaths, TemporaryFileSystem, ProtectSystem; ExtensionImages pins a version per unit; DynamicUser a user; RestrictFileSystems and syscall filters; socket activation holds the socket while the provider behind it changes | the unit file, which our decision already renders from rows: what the unit binds, which image or extension, which user | live | measured on the lab machine 2026-12-07: a sandboxed transient unit starts in 27.5 ms against 17.5 ms unsandboxed (+10 ms); nothing is copied - the actor sees host files bound read-only; a pinned version costs the disk of its image | on this desktop 29 of 57 system units score UNSAFE in systemd-analyze security: the directives exist and the units shipped do not use them; what a running unit sees is not answered as data by anyone (no osquery table) | **adopt** it is the owner we already chose for units (decision 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges): the actor's view is fields of the unit it already renders, and systemctl bind changes a running unit's view without a restart - the author's 'change access realtime' for files |
| systemd-nspawn and machinectl | a whole OS tree per container, booted with its own init | .nspawn files: binds, network, the image | on restart | not measured | a tree per container to keep up to date; more an OS than a program's view | **learn** the same owner's heavier form: a full tree for each actor duplicates what a unit's view shares; machinectl bind changes a running container's view (from the known record, not re-read) |

### 2.4 A filter on the one tree (2)

*a UID, SELinux, Landlock: the program sees everything and may touch less.* **Ruled: learn.** A filter on the one tree (Landlock, a UID, SELinux) narrows and never swaps; Landlock is the fence a program of ours adds inside its view. Android's VINTF is the model to learn: needs declared with versions against provisions declared, matched both ways before an update.

| Name | What it isolates and relates | Where needs are declared | Swap | Cost | Where it broke | Stance |
|---|---|---|---|---|---|---|
| [Android: per-app sandbox, binder, VINTF, APEX](https://source.android.com/docs/core/architecture/vintf) | a UID and SELinux domain per app, binder services by name, HALs matched by version, system modules (APEX) at pinned versions | the app's manifest (permissions, intents, services); for the platform, the framework's compatibility matrix against the device manifest, both ways, with version ranges | on restart | not measured | permission prompts people click through; an app's inputs cannot be swapped by the user; VINTF covers HALs only; APEX swaps at reboot | **learn** the one mass success of 'every program isolated, needs declared': VINTF is declared needs against declared provisions with versions, checked before an update - our needs-and-owners shape on a phone; but it is Android's own userland |
| [Landlock](https://landlock.io) | a process restricts its own access to files and ports, unprivileged, and its children inherit it | in the program itself, at run time, as a ruleset (a Rust crate exists) | never | not measured | the program must opt in; what it can say grows with each kernel's ABI version | **learn** a second fence inside an actor that already has its view; it can only narrow, so it never swaps anything (in the lab machine's LSM list, 2026-12-07) |

### 2.5 Inside one runtime (2)

*wasm or the BEAM: programs written for it, inputs typed by it.* **Ruled: learn.** Inside one runtime (wasm components, BEAM) inputs are typed and swappable - by composition, by hot loading - but only for programs written for that runtime. It is the model for crius' typed channels between programs, not a way to wrap any program.

| Name | What it isolates and relates | Where needs are declared | Swap | Cost | Where it broke | Stance |
|---|---|---|---|---|---|---|
| [Erlang/OTP](https://www.erlang.org) | the actor model itself: processes with mailboxes, supervisors that restart them, two versions of a module loaded at once | nothing typed: processes find each other by registered names | live | not measured | untyped messages; live upgrades are hard enough that most teams restart instead | **learn** where 'actor' and 'swap live' come from: hot code loading replaces a provider while callers run; it holds only inside one BEAM (from the known record, not re-read) |
| [WASI and the WebAssembly component model](https://component-model.bytecodealliance.org) | a component's typed imports and exports in WIT; the host or another component supplies each import | a WIT world per component | on restart | not measured | only wasm code; toolchain and runtime must target the same WIT version or instantiation fails with wrong-type errors (WASI 0.3 notes) | **learn** typed inputs that a mock or another version can fill by composition, linked at instantiation; the model for crius' typed channels, but only for code compiled to wasm |

### 2.6 No boundary (3)

*what a program takes is declared or typed, but nothing keeps it to that.* **Ruled: leave.** Without a boundary a declared input is a promise nobody holds: GoboLinux's versions side by side serve everyone the same symlink. Varlink keeps its own adoption for what it is - the typed interface an input is asked through - and needs a boundary to be the only way in.

| Name | What it isolates and relates | Where needs are declared | Swap | Cost | Where it broke | Stance |
|---|---|---|---|---|---|---|
| Fedora Silverblue (and Atomic desktops) | the OS as one image (ostree), apps outside it in Flatpak and Toolbox containers | the image's package list; apps their Flatpak manifests | on rebuild | not measured | layering a package means a new image and a reboot; two worlds - host and toolbox - to keep apart | **learn** splits the OS from apps and rolls the whole image back, but each app gets no declared inputs of its own (from the known record, not re-read) |
| [GoboLinux Recipes / Dependencies](https://github.com/gobolinux/Scripts) | Recipes carry a Dependencies file per program version in /Programs; a separate distro, little release activity | a Dependencies file per program version | on restart | not measured | no isolation: versions sit side by side in /Programs and a symlink chooses the current one for everyone | **adopt** by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| systemd Varlink interfaces (io.systemd.*) | IDL-described methods and typed JSON; 52 interface definitions; introspection with varlinkctl; enums in io.systemd.Unit since 261 | an interface definition per service, typed methods and errors | on restart | only on systemd images; D-Bus still present beside it; unit files remain INI text | nothing here: another service answering the same interface at the same socket is a mock or another version, picked up when the caller next connects | **adopt** ready typed query surface on our Debian and systemd images, usable from Rust as JSON over a socket |

## 3. Can an input be swapped - and when?

Rows: what isolates the program. Columns: when a dependency can be replaced by a mock, a pinned version or another provider. Each cell names the systems.

| | live | on restart | on rebuild | in tests only | never |
|---|---|---|---|---|---|
| **A virtual machine per program** | - | Qubes OS, Spectrum | - | - | - |
| **An OS of its own** | GNU Hurd translators, Plan 9 / 9front | Genode and Sculpt OS | - | Fuchsia component framework and FIDL | - |
| **Its own view of Linux** | Sandstorm, Snapcraft (snapcraft.yaml), systemd unit sandboxing and live bind | Dapr, Flatpak (manifests, runtimes), NixOS declarative containers, Vanilla OS, bubblewrap, guix shell (shebang, manifest.scm), systemd portable services, systemd-nspawn and machinectl | Nix buildFHSEnv | - | - |
| **A filter on the one tree** | - | Android: per-app sandbox, binder, VINTF, APEX | - | - | Landlock |
| **Inside one runtime** | Erlang/OTP | WASI and the WebAssembly component model | - | - | - |
| **No boundary** | - | GoboLinux Recipes / Dependencies, systemd Varlink interfaces (io.systemd.*) | Fedora Silverblue (and Atomic desktops) | - | - |

- **live** - adopt: Where the owner already does it: systemctl bind puts a file into a running unit's view; Snap's connect hooks and Plan 9's bind show it works when the program is told. Not a new mechanism of ours.
- **on restart** - adopt: The default: a need rebound takes effect on the actor's next start; socket activation keeps callers waiting on the socket while the provider behind it is replaced (Genode, Flatpak, Guix, varlink all sit here).
- **on rebuild** - leave: A swap that needs a new image or closure (Silverblue, Nix) belongs to packaging, already the distro package's (decision 2026-12-07-needs-declared-once-made-true-by-their-owners).
- **in tests only** - learn: Fuchsia's Realm Builder: the test harness builds the realm with mocks. Our mock is the same binding row pointed at a mock provider, on a running system as in a test.

Ask: `tad q candidates`, `tad q rulings --question every-program-an-actor-with-declared-inputs`

## 4. What was found

1. **On Arch an actor's view costs +3.4 ms (bubblewrap) or +10 ms (systemd) a start and no copies; on walleye VMs are out, namespaces and Landlock not known yet**
2. **25 systems by boundary and swap: nobody wraps any unmodified program with declared, swappable inputs; whole ideas need ported programs, Linux pieces lack the declaration**
3. **An actor with declared inputs is the needs declaration seen from the running side plus one row - the binding of each need to a provider; isolation enforces it**

<details><summary>On Arch an actor's view costs +3.4 ms (bubblewrap) or +10 ms (systemd) a start and no copies; on walleye VMs are out, namespaces and Landlock not known yet</summary>

*Asked:* What would every program as an actor cost on Arch, and on a phone like walleye?

Counted on the lab machine 2026-12-07 (measure.txt): systemd 262, bubblewrap 0.13.1, Landlock in the LSM list, user namespaces on, /dev/kvm present. A bubblewrap start costs 3.95 ms against 0.55 ms for the bare program (+3.4 ms); a transient systemd unit with PrivateTmp, ProtectSystem=strict and NoNewPrivileges 27.5 ms against 17.5 ms unsandboxed (+10 ms). Memory: a shell inside held 3 MB resident - the actor sees the host's files bound read-only, nothing is copied. A pinned version costs the disk of its image or extension (not measured). What a running unit sees is answered by nobody: osquery has process_namespaces (ids only) and the host's mounts, not one process's mount table.

walleye (Snapdragon 835, 4 GB): a VM per actor is out - memory, and Qualcomm's hypervisor holds EL2 on Snapdragon platforms (Qualcomm's guide and an HN report; not measured on walleye). Namespaces and Landlock cost the same few milliseconds where the kernel has them; whether our walleye kernel config enables user namespaces and Landlock is not known yet - a read for the walleye lane, no device change. Android on the same phone ran every app isolated, so the hardware is not the limit.

*Material:* [research/every-program-an-actor-with-declared-inputs/2026-12-07/](../research/every-program-an-actor-with-declared-inputs/2026-12-07/)

Ask: `tad q row --id actors-cost-arch-walleye-2026-12-07`

</details>

<details><summary>25 systems by boundary and swap: nobody wraps any unmodified program with declared, swappable inputs; whole ideas need ported programs, Linux pieces lack the declaration</summary>

*Asked:* Has someone built every program as an isolated actor that sees an ordinary FHS and declares its inputs - real, mock, pinned or changed live?

Not as one system. The field splits two ways.

**The idea whole, for ported programs only.** Fuchsia (a component manifest uses, offers and exposes typed capabilities; the parent routes them; Realm Builder swaps in mocks, but only in tests - a running product's routes are fixed in manifests), Genode Sculpt (each component asks for sessions by name, the deploy configuration routes each to a provider; changing a route restarts the child), Plan 9 and the Hurd (a per-process namespace or a per-node translator, swapped live), Sandstorm (a grain asks the powerbox by type, a person picks the provider live), WASI components (typed imports in WIT, filled by composition at instantiation). Each asks every program to be rewritten, ported or compiled for it; none runs on Qualcomm.

**Any program, but no declaration of inputs.** bubblewrap, systemd-nspawn, portable services and systemd's unit sandboxing give each program its own view of an ordinary FHS from binds, at a few milliseconds; Landlock narrows from inside. Nix buildFHSEnv and guix shell --emulate-fhs come nearest to the author's picture - an ordinary FHS, every library pinned - by being a second owner of programs. Snap is the only Linux system with declared inputs (plugs and slots) connected and disconnected live, and Flatpak declares finish-args and asks portals - each through its own store. Qubes and Spectrum isolate by VM per domain, at gigabytes.

**On a phone, one success.** Android runs every app in its own UID and SELinux domain, its needs declared in a manifest, and VINTF matches the framework's declared needs (with version ranges) against the device's declared provisions both ways before an update - the needs-and-owners shape, inside Android's own userland.

**Swap.** live: 6 (systemctl bind, Snap hooks, Plan 9, Hurd, Sandstorm, Erlang); restart: 15; rebuild: 2; test-only: 1 (Fuchsia). A mock is the same mechanism as a pinned version or another provider everywhere it exists: a binding pointed elsewhere.

**Where it broke.** Rewriting the world (Fuchsia, Genode, Sandstorm); a second store with its own update policy (Snap's forced refresh, Flatpak's runtimes, Nix); declarations widened until nominal (Flatpak apps asking for the whole home); memory (Qubes: 6 GB official, 8 GB poor); and directives nobody uses (29 of 57 units UNSAFE on the lab machine).

*Material:* [research/every-program-an-actor-with-declared-inputs/2026-12-07/](../research/every-program-an-actor-with-declared-inputs/2026-12-07/)

Ask: `tad q row --id actors-field-2026-12-07`

</details>

<details><summary>An actor with declared inputs is the needs declaration seen from the running side plus one row - the binding of each need to a provider; isolation enforces it</summary>

*Asked:* Does an actor with declared inputs fit what the base decided - the join among owners, needs declared once in Rust, the OS in tad with a crate per owner, crius - or is it another axis?

It is the same declaration, seen running, plus one relation nobody has yet:

- **Needs** (decision 2026-12-07-needs-declared-once-made-true-by-their-owners): a program says once, in Rust, what it takes - commands, libraries, files, users, services. That is the actor's input list.
- **Binding** (new): for each need, which provider answers it - the real one, a mock, a pinned version, another actor. One row per need: (actor, need, provider). Swapping is changing that row; a mock and a pinned version are not two features but two values of one field.
- **View** (the isolation): what the actor sees is rendered from its bindings by the owner of running programs - systemd: BindReadOnlyPaths and TemporaryFileSystem for files, ExtensionImages for pinned versions, DynamicUser for its user, sockets for services. That is one more face of the systemd crate the OS decision already has (render, read, check): render the view, read it back from the running process, check drift. An unbound need is a check failing before start.
- **Live change**: systemd already does it for files (systemctl bind into a running namespace) and for services through socket activation (the caller waits on the socket while the provider changes). Changing a binding row live is drift corrected by the owner.
- **crius**: where an input is typed live data rather than a file - a varlink interface, later crius' channel - the binding names an interface, and a mock is any provider answering it. crius is the content of an input; the actor's view is its wiring. Two axes that meet in the binding row.

What does not fit: a container runtime or store of our own (a second owner of programs and of their views); a VM per actor; a new manifest format beside the Rust declaration and the tad rows. Android's VINTF confirms the shape on a phone: needs with versions against provisions declared, matched both ways - a query, before an update.

Ask: `tad q row --id actors-fit-with-one-2026-12-07`

</details>

## 5. The decision

**Every program becomes an actor by its needs bound to providers - real, mock, pinned, another actor - and its view rendered by systemd from the bindings; no runtime, store or VM of ours** (`2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd`, 2026-12-07)

Yes to the author's idea, as one more face of what is already decided - not as a container system of its own:

- **An actor is a program with its needs bound.** Its needs are the ones it declares once in Rust (argenv grown). Each need gets a **binding row**: (actor, need, provider), the provider being the real one, a mock, a pinned version, or another actor. Swapping is changing the row. An unbound need fails a check before the program starts.
- **Its view is rendered by the owner of running programs, systemd,** from the bindings: an ordinary FHS made of read-only binds of the host's own files, TemporaryFileSystem over what it may not see, ExtensionImages for a pinned version, DynamicUser for its user, sockets for the services it takes. It is the systemd crate's render face, read back by its read face (a new table: what a running actor sees at a path), and drift is the same query.
- **Live change goes through the owner:** systemctl bind for a file into a running unit; socket activation for a service provider (the caller waits on the socket while the provider changes); anything else on the next start.
- **Where an input is typed data**, the binding names an interface (varlink now, crius' channel later), and a mock is any provider answering it.

Order: the table that answers what a running actor sees (actor-view-is-a-table) and the binding row (needs-bound-to-providers) first; then the systemd crate renders and rebinds (systemd-renders-the-actor-view), proven by research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs, which fails today; walleye's kernel config is read before actors are planned there (walleye-kernel-has-actor-views).

*Why.* The author's turn (2026-12-07) asked whether every actor could be an isolated container seeing an ordinary FHS, declaring what it takes from other actors, fed mocks, pinned versions or changed live - and whether someone did it. On 25 systems (actors-field-2026-12-07): nobody wraps any unmodified program this way. The systems that hold the idea whole - Fuchsia, Genode, Plan 9, the Hurd, Sandstorm, WASI components - require every program to be rewritten or ported, and none runs on Qualcomm; the Linux pieces that wrap any program - bubblewrap, nspawn, systemd's sandboxing - have no declaration of inputs; Snap and Flatpak declare inputs, each through a store of its own. Android shows on walleye's own hardware that every program can run isolated with declared needs, matched to declared provisions (VINTF). Measured on the lab machine (actors-cost-arch-walleye-2026-12-07): a view costs +3.4 ms (bubblewrap) to +10 ms (systemd) a start and copies nothing. Fit (actors-fit-with-one-2026-12-07): the needs declaration already lists an actor's inputs and systemd is already the owner we render units for; the only new thing is the binding row - and a mock and a pinned version are two values of it. systemd already changes a running unit's view (systemctl bind).

<details><summary>What was weighed and not chosen</summary>

A container runtime or manager of our own (Podman, a new one): a second owner of programs and of their views, beside systemd. Snap or Flatpak as the way to wrap everything: each brings its own store and update policy - rejected for the same reason as own stores in 2026-12-07-needs-declared-once-made-true-by-their-owners; Snap's live connect is learned. Nix buildFHSEnv or guix shell --emulate-fhs: closest to "ordinary FHS, pinned versions", but Nix or Guix becomes the owner of programs. A VM per actor (Qubes, Spectrum): gigabytes of memory, and walleye has 4 GB and no EL2 for KVM (reported). Fuchsia, Genode or Sandstorm as the base: every program ported or rewritten, no Qualcomm - their routing model is learned. WASI components: typed and swappable, only for code compiled to wasm - learned for crius. A new manifest format for actors: the needs are declared in Rust and the OS in tad rows already. Landlock alone: it narrows and never swaps; it stays a fence a program adds inside its view.

</details>

*Binds:* one-research; argenv (the binding beside each need); lab-tools (the systemd crate's view face and actor_view table); the walleye lane (a kernel config read); crius (the typed input a binding names).

*Not now.* No virtual machine per program (too much memory, and the phone cannot run them); no Snap, Flatpak or Nix as the way to wrap everything (each brings a second package store); no rewriting programs for a new OS.

## 6. Next, and what proves each done

```mermaid
flowchart LR
    actor_view_is_a_table["actor view is a table"]
    needs_bound_to_providers["needs bound to providers"]
    systemd_renders_the_actor_view["systemd renders the actor view"]
    walleye_kernel_has_actor_views["walleye kernel has actor views"]
    systemd_answers_as_a_table --> actor_view_is_a_table
    argenv_declares_needs --> needs_bound_to_providers
    os_declared_rows_rendered_by_their_owner --> systemd_renders_the_actor_view
    needs_bound_to_providers --> systemd_renders_the_actor_view
    actor_view_is_a_table --> systemd_renders_the_actor_view
```

| Step | For | Proof |
|---|---|---|
| lab-tools: what a running actor sees is answered as rows - (actor, path, provider) from the unit's main PID and its own mount table, never parsed from text output; osquery has no such table | lab-tools | the read half of research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs: actor.view().provider_of(path) gives the provider bound at start |
| argenv and the OS description: each declared need gets a binding row (actor, need, provider: real, mock, pinned version, another actor); an unbound need is a check failing before start | argenv | a tad probe base with needs and bindings where tad check refuses a binding to a need no actor declared, and a named query lists unbound needs |
| lab-tools: the systemd crate renders each actor's bindings into its unit's view (BindReadOnlyPaths, TemporaryFileSystem, ExtensionImages, DynamicUser, sockets) and rebinds live with systemctl bind | lab-tools | research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs passes on the lab machine, run by its keeper as root: a need rebound while the actor runs changes what it sees, same PID |
| walleye: does our mainline kernel config enable user namespaces, Landlock and KVM - read from the kernel pack's config, no device change | walleye lane | the three CONFIG values read from the built config and recorded with the day and the build they came from |

The failing test: [actor_view.rs](../research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs). Ask: `tad q next --about every-program-an-actor-with-declared-inputs`

## 7. Where it came from

*The author, 2026-12-07T08:31:39+01:00:* "what about linux containers ? what if every actor on the system is an isolated container who sees surroundings as if they were normal fhs , and actor-package can define what is passed to it from other actors-packages , with ability to feed it mocks or change access realtime, or feed pinned versions. that way any package, any software can be wrapped and the os have one consolidated way of managing them. is there already such systems, someone did that already ? for a research" (`tad q row --id 2026-12-07-083139`)

<details><summary>The 33 sources, each with what was taken and the day it was read</summary>

- [Android: Vendor interface object (VINTF)](https://source.android.com/docs/core/architecture/vintf) - read 2026-12-02: a manifest describes what is provided and a compatibility matrix what is required, for device and framework, in XML, reconciled at build and OTA time and queryable at runtime.
- [Android VINTF: compatibility matrices and match rules](https://source.android.com/docs/core/architecture/vintf/comp-matrices) - the framework declares the HALs it needs with version ranges, the device manifest the HALs it provides; an update installs only when both match both ways; kernel config and sepolicy versions are matched too (read 2026-12-07, with the match-rules page)
- [awesome-sysadmin](https://github.com/awesome-foss/awesome-sysadmin) - Read 2026-12-07: configuration management, build and packaging sections; gave CINC, OpenVox, Rudder, Lmod, EasyBuild
- [The WebAssembly Component Model: Introduction](https://component-model.bytecodealliance.org/introduction.html) - read 2026-12-02: an architecture for interoperable Wasm libraries, applications and environments; current stable WASI is 0.3.2 with native async via future and stream.
- [Fuchsia: Capabilities](https://fuchsia.dev/fuchsia-src/concepts/components/v2/capabilities) - read 2026-12-02: capability types protocol, service, directory, storage, dictionary, resolver, runner; routed with use, offer, expose; routes checked on request, cycles rejected.
- [Fuchsia: Introduction to components](https://fuchsia.dev/fuchsia-src/concepts/components/v2/introduction) - read 2026-12-02: a component is a URL plus a manifest describing launch and capability routes; the instance tree plus routes is the topology; framework APIs are FIDL.
- [Fuchsia: FIDL overview](https://fuchsia.dev/fuchsia-src/concepts/fidl/overview) - read 2026-12-02: typed IPC protocol language, fidlc generates bindings for C, C++, Dart, Rust; wire format of native aligned data plus handles over Zircon channels.
- [Fuchsia governance](https://fuchsia.dev/fuchsia-src/contribute/governance/governance) - read 2026-12-02: Google directs Fuchsia; the Fuchsia Eng Council maintains the roadmap and approves or rejects RFCs; multiple licences.
- [Fuchsia supported system configurations](https://fuchsia.dev/fuchsia-src/reference/hardware/support-system-config) - read 2026-12-02: Astro and VIM3 (Amlogic ARM) and two Intel NUCs; no Qualcomm, no phones.
- [Fuchsia: Realm Builder](https://fuchsia.dev/fuchsia-src/development/testing/components/realm_builder) - Realm Builder constructs realms at run time with mocked components, for integration tests; suites should call a test realm factory over FIDL instead (read 2026-12-07, search excerpts of the doc and of the test-realm-factory page)
- [Fuchsia release notes](https://fuchsia.dev/whats-new/release-notes) - read 2026-12-02: F31 is the newest release listed; no dates on the page.
- [Release notes for the Genode OS Framework 23.08](https://genode.org/documentation/release-notes/23.08) - read 2026-12-02: PinePhone buttons and screensaver, 1.1 W blanked against 2.8 W; mobile Sculpt user-visible side not wrapped up.
- [Release notes for the Genode OS Framework 26.05](https://genode.org/documentation/release-notes/26.05) - Sculpt reshaped into reusable building blocks; mixed deployment from boot image and installable packages; configured as a dynamic init runtime; Sculpt 24.04's routing rules live in the deploy configuration, parameterisable per launcher (read 2026-12-07, search excerpts of both)
- [Release notes for the Genode OS Framework 26.11](https://genode.org/documentation/release-notes/26.11) - read 2026-12-02: completed transition from XML to the HID format; XML removed from the base framework; no phone mention.
- [Sculpt OS 25.10 - PinePhone (genode issue 5714)](https://api.github.com/repos/genodelabs/genode/issues/5714) - read 2026-12-02: issue documenting the Sculpt 25.10 PinePhone release, opened 2025-10-13, closed 2025-11-21.
- [Genode licensing](https://genode.org/about/licenses) - read 2026-12-02: AGPLv3 as primary licence; Genode Labs offers commercial licensing.
- [Genode release notes index](https://genode.org/documentation/release-notes/index) - read 2026-12-02: latest release listed is 26.11; PinePhone work appears in 21.11 to 23.08 notes; no Qualcomm mention.
- [First system image of mobile Sculpt OS](https://genodians.org/nfeske/2023-02-01-mobile-sculpt) - read 2026-12-02: PinePhone image with voice calls, mobile data, Chromium-based browser, camera, later Wi-Fi; History and Contacts tabs are mock-ups; SMS not mentioned.
- [Census of tools that let a script or a machine declare what it needs (133 rows, JSON Lines)](https://github.com/grenudi/one-research/blob/main/research/scripts-and-os-state/2026-12-07/census.jsonl) - Read 2026-12-07: 133 tools with who satisfies the need (own store, distro manager, distro package, image, checks only, reads only), purpose, maturity, last release; from the GitHub, Codeberg, salsa, gitlab.archlinux, Alpine GitLab, Hackage APIs
- [The Use of Name Spaces in Plan 9](https://9p.io/sys/doc/names.html) - read 2026-12-02: every resource is a file tree; per-process namespaces via mount, bind, rfork; 9P has 17 messages and moves bytes; file formats are per-service convention, mostly text.
- [Qubes OS 4.3 release notes, and users on 4 GB RAM](https://doc.qubes-os.org/en/latest/developer/releases/4_3/release-notes.html) - 4.3: dom0 Fedora 41, Xen 4.19; users on the forum: officially 6 GB of memory, 8 GB still a bad experience, 4 GB unusable (read 2026-12-07, search excerpts)
- [Sandstorm: connecting grains via the powerbox](https://docs.sandstorm.io/en/latest/developing/powerbox/) - a grain asks the powerbox with a descriptor query; the user picks which grain or service answers it; news page shows the community still deprecating and maintaining apps (read 2026-12-07, search excerpts)
- [Snap: interface hooks and auto-connection](https://snapcraft.io/docs/explanation/interfaces/interface-hooks/) - plugs and slots connect automatically when exactly one candidate slot exists, else by snap connect; connect and disconnect hooks run on manual connection or removal, on a running system (read 2026-12-07, search excerpts of the hooks, auto-connection and connect-interfaces pages)
- [Qualcomm Linux Kernel Guide: Enable virtualization; HN on Snapdragon EL2](https://docs.qualcomm.com/bundle/publicresource/topics/80-70020-3/virtualization.html) - the Gunyah hypervisor holds the kernel's stage-2 tables in the default boot; KVM needs a firmware switch on Qualcomm's own Linux boards; an HN commenter says EL2 runs Qualcomm's hypervisor on all Snapdragon platforms, so no native KVM - a claim, not measured on walleye (read 2026-12-07, search excerpts)
- [Spectrum OS repository log](https://spectrum-os.org/git/spectrum/log/vm/sys) - commits through 2026-07 (crosvm networking, NixOS hardware API) and a tree indexed 2026-12-05: alive, built with Nix, one VM per compartment on crosvm (read 2026-12-07, search excerpts)
- [Spectrum OS home page](https://spectrum-os.org/) - read 2026-12-02: security by compartmentalisation with each application in its own VM; upstream-first; funded by donations and NGI Zero; hardware support not stated.
- [systemctl(1): bind](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html) - systemctl bind UNIT PATH [PATH] bind-mounts a host file or directory into a running unit's mount namespace, --read-only and --mkdir; read from the installed man page of systemd 262 on the lab machine, 2026-12-07
- [systemd.exec(5): sandboxing](https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html) - per-unit RootImage, MountImages, ExtensionImages, ExtensionDirectories, BindReadOnlyPaths, TemporaryFileSystem, ProtectSystem, PrivateUsers, DynamicUser, RestrictFileSystems, and a Landlock row in its table; read from the installed man page of systemd 262, 2026-12-07
- [systemd NEWS (main) and src/shared varlink interface list](https://raw.githubusercontent.com/systemd/systemd/main/NEWS) - read 2026-12-02: 262 released, 263 in preparation; 261 turned io.systemd.Unit string fields into enums, added StartTransient and ListUnitsByNames, networkctl prefers Varlink over D-Bus; 52 varlink-io.systemd.* definition files in src/shared.
- [systemd: Varlink API style guide](https://systemd.io/VARLINK/) - read 2026-12-02: rules for io.systemd interfaces: camelCase fields, context versus runtime split, context output reusable as input, enums as strings with normalised output.
- [varlinkctl(1), systemd 262](https://www.freedesktop.org/software/systemd/man/latest/varlinkctl.html) - read 2026-12-02: commands info, list-interfaces, list-methods, introspect, call, list-registry, list-sockets, validate-idl; replies as JSON with --json=pretty|short.
- [WASI 0.3](https://wasi.dev/releases/wasi-p3) - WASI 0.3.0 released 2026-06-11, 0.3.1 2026-08-11; Wasmtime 46+ runs it by default; native async in the component model; toolchain and runtime must target the same WIT version or instantiation fails with wrong-type errors (read 2026-12-07)
- [Comparison of open-source configuration management software](https://en.wikipedia.org/wiki/Comparison_of_open-source_configuration_management_software) - Read 2026-12-07: gave cdist, Consfigurator, Rex, Bcfg2 and others

</details>

