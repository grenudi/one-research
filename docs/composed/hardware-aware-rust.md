# Hardware-aware Rust

**The question.** The author asked whether a Rust program can be written like a socket with plugs: a core that runs on any computer, small adapters that use the best a given computer has (wider vector units, cipher instructions, a faster network card), and a slower stand-in where something is missing - chosen per machine, even by the program rewriting itself. He asked where that sits from the hardware up through the kernel and the OS, whether going around the OS gets easier, and whether one such program, composed from other programs per machine and per output, could stand on Linux until it replaced it - and whether anyone did. He then asked what the whole chain from source text to the running CPU is called, and whether a Rust program can work on its own layers with what Rust already has.

**The answer.** Yes for the plugs: Rust picks an adapter when compiling, when loading and while running, and on this desktop the right adapter for one sum was 16.8 times faster than the stand-in - while a default build uses 3 of the 28 processor features available. What nobody has is a list of a program's plugs, the providers of each on this machine and the stand-in, that a tool can ask, and a program that says which it chose and why; that is the one thing to add. The processor's features need no going around the OS - nothing stands between a program and them. Devices do, and going around the kernel takes the device from every other program. No one has a program that stands on Linux and later replaces it; everyone who replaced Linux stopped at drivers (5172 here). So Linux stays. The chain has no single name in the world; we call it the lowering chain, each layer with its binding time. A Rust program reaches its tokens, objects, linking, loader and processor with stable tools; the compiler's middle layers only on nightly.

**What comes next.** First, the os-data reader answers which adapters this machine gets for each processor capability, the stand-in always last, and says why (capability-providers-asked, its failing test capability_ports.rs, after providers-of-a-need). Then count how many of our crates ask the processor on their own (cpu-probes-counted), measure whether a build per machine pays beside choosing at run time (per-level-build-measured), and give a-program-composition its name for the chain (lowering-chain-named).

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q hardware-aware-rust`, 2026-12-11) - 33 ways a program meets its hardware (14 in Rust, 19 systems, distros and ways around the kernel), 4 CPU capabilities as needs of the tree, measured on the author's desktop, 100 sources each read on the day it names. It builds on [the tree of needs](the-tree-of-needs.md) (a capability is a need with providers), [a program's composition](a-program-composition.md) (Rust's layers, measured), [a program's surface](a-programs-surface.md) (doors declared once in Rust), [every program an actor](actors.md) (needs bound to providers) and [event Lisps and layers](event-lisps-and-layers.md) (the CPU's own events first).*

## 1. The stack, bottom up, and where the adapters sit

Each box is a layer of the machine, the hardware at the bottom; inside it, the ways found there. An arrow is a capability passed up. The CPU's extensions reach a program without the kernel in between; a device does not.

```mermaid
flowchart BT
    subgraph hardware["The hardware: CPU extensions, devices"]
      hardware_w["the CPU answers cpuid and runs its extensions<br/>devices answer only their drivers"]
    end
    subgraph kernel["The Linux kernel"]
      kernel_w["AF_XDP and io_uring<br/>Rust for Linux<br/>Unikernel Linux (UKL)"]
    end
    subgraph beside_kernel["Beside the kernel: a device given to one program"]
      beside_kernel_w["Demikernel<br/>DPDK and SPDK over VFIO<br/>gVisor<br/>Junction"]
    end
    subgraph distro["The distribution's builds"]
      distro_w["CachyOS x86-64-v3 repositories"]
    end
    subgraph link_load["Linking and loading"]
      link_load_w["glibc-hwcaps and ifunc"]
    end
    subgraph toolchain["Rust's toolchain: compile time"]
      toolchain_w["PGO and BOLT<br/>std::simd (portable SIMD)<br/>build.rs and proc macros<br/>cfg and Cargo features<br/>rust-gpu<br/>[target_feature] and -C target-cpu"]
    end
    subgraph program["The program: ports as traits, adapters as impls"]
      program_w["Cranelift and dynasm at run time<br/>embedded-hal 1.0<br/>Linux Kernel Library (LKL)<br/>multiversion crate<br/>pulp, cpufeatures, memchr's own dispatch<br/>is_x86_feature_detected! and std::arch<br/>Tock HILs<br/>wgpu"]
    end
    subgraph whole_system["A program and its OS built as one"]
      whole_system_w["Asterinas<br/>Hermit<br/>Hubris<br/>MirageOS<br/>moss<br/>Redox<br/>Starnix<br/>Theseus<br/>Tock<br/>Unikraft"]
    end
    hardware -->|"instruction-set extensions, asked by cpuid: no kernel in the way"| toolchain
    hardware -->|"devices: through drivers"| kernel
    hardware -.->|"a device handed over by VFIO, outside the kernel's sharing"| beside_kernel
    kernel -->|"syscalls, the auxv HWCAP on ARM"| distro
    beside_kernel --> program
    distro --> link_load
    link_load --> toolchain
    toolchain --> program
    program -.->|"the program and its OS built as one"| whole_system
```

*What to see: an instruction-set extension is the one capability a program can take with no one between it and the hardware, so its adapters are the cheapest to have. Every device capability passes the kernel, which also shares it among programs; going beside the kernel gives it to one program only.*

## 2. What Rust's toolchain gives, by when it chooses

A port is a trait or a function signature; an adapter is one implementation for one capability. The question for each mechanism is when the adapter is picked, and what happens where the capability is missing.

| Way | Chosen | One adapter is | Missing capability | Status | What it does | Its limits |
|---|---|---|:-:|---|---|---|
| **Cranelift and dynasm at run time** | at run time | machine code generated on the running machine | stood in for | crate | cranelift-native sets an ISA for the host; wasmtime detects the host's features the same way; dynasm-rs checks assembly at compile time and emits it at run time | a second compiler to carry; W^X and JIT policy on phones; startup time |
| **multiversion crate** | at run time | one clone of a function per target, behind a dispatcher | stood in for | crate | #[multiversion(targets(...))] clones a function per target and dispatches once through an atomic pointer; the dispatcher vanishes when the features are on at compile time | no self or impl Trait; target_clones in the language (RFC 3525) still open |
| **pulp, cpufeatures, memchr's own dispatch** | at run time | a typed token proving the CPU has a level (pulp's V3::try_new), or a cached probe | stood in for | crate | write once over a Simd trait and dispatch per CPU (pulp); RustCrypto's sha2 and aes ask through cpufeatures; memchr swaps an atomic pointer from detect to AVX2, SSE2 or generic | each crate keeps its own probe and its own list; none says what it chose or why |
| **is_x86_feature_detected! and std::arch** | at run time | a branch or a function pointer per capability | stood in for | stable | asks the CPU through cpuid (on ARM, the kernel's auxv HWCAP) at run time; here an AVX2 sum is chosen and runs 16.8x the scalar one | needs std; detection in core is RFC 2725, still open; each crate asks on its own |
| **wgpu** | at run time | a backend: Vulkan, Metal, DX12, GL, WebGPU, or a software adapter | stood in for | crate | one GPU API; backends compiled in by features, the adapter picked at run time, GL as the secondary and a software adapter on request; Features, Limits and Downlevel say what the adapter can | its port list is its own, not askable by another tool |
| **glibc-hwcaps and ifunc** | at load time | a whole shared library per x86-64 level, or an ifunc resolver per function | stood in for | stable | ld.so searches glibc-hwcaps/x86-64-v4, v3, v2, then the plain directory; here v3 and v2 are searched; a Rust cdylib built per level can sit there | executables not covered; Rust has no ifunc attribute |
| **PGO and BOLT** | at compile time | a build shaped by a profile of a workload | stood in for | stable | -Cprofile-generate and -Cprofile-use stable; cargo-pgo runs instrument, gather, optimise; BOLT experimental | profiles are of workloads, not machines; whether they carry across CPUs is not known yet |
| **std::simd (portable SIMD)** | at compile time | vector types lowered to whatever the enabled features give | stood in for | nightly | one vector code for every architecture, the compiler choosing instructions from the enabled features | nightly only (portable_simd, #86656); chooses at compile time only |
| **build.rs and proc macros** | at compile time | code generated before or during compilation | partly | stable | Rust's code that writes code: build.rs probes and generates (autocfg probes the compiler), proc macros rewrite token streams (multiversion and dynasm! are proc macros) | probes the build host, not the machine it will run on; nothing standard asks the CPU |
| **cfg and Cargo features** | at compile time | a crate or module compiled in by a feature or a cfg | refused | stable | code chosen by target, enabled features and Cargo features; embassy-stm32 has 1712 chip features, one picked | features are additive and global to the crate graph; nothing checks them against the hardware |
| **rust-gpu** | at compile time | Rust compiled to SPIR-V by a codegen backend | refused | research | Rust for the GPU through -Z codegen-backend: the same language on another processor | early stage, latest main only |
| **#[target_feature] and -C target-cpu** | at compile time | a function with features enabled, or the whole crate graph for a CPU or an x86-64 level | refused | stable | turns instruction-set extensions on for one function or the whole build; safe #[target_feature] functions since 1.86; -C target-cpu=x86-64-v3 or native | running it on a CPU without the feature is undefined behaviour; the prebuilt std stays at baseline (3 features here against 28 native) unless -Zbuild-std, nightly |
| **embedded-hal 1.0** | at compile time | a chip's HAL implementing the traits (embassy-stm32 and others) | refused | stable | hardware ports as traits - delay, digital, i2c, pwm, spi; drivers written once against them, the chip chosen at compile time | microcontroller peripherals; no fallback when a chip lacks one |
| **Tock HILs** | at compile time | a chip's implementation of a HIL trait, used by capsules | partly | active | hardware interfaces as traits, every one virtualisable, split-phase calls; capsules written against them, not a chip | inside Tock only |

## 3. A program on its own layers: the lowering chain

The 21 layers of [a program's composition](a-program-composition.md), from the text the author writes to the bytes the CPU runs, with the two other backends beside LLVM. The world has no one word for the whole: *toolchain* and *compiler pipeline* stop at the linker, *lowering* names each step down to the object file, *binding time* names when each is fixed, through run time. This page calls it **the lowering chain**. For each layer: how a Rust program, as a Rust program, reads or acts on it with what exists, and whether that is stable.

| Layer | Toolchain | How a Rust program reaches it | With | Stable | Who does it already |
|---|---|---|---|:-:|---|
| 0. Source text | rustc-llvm | read and write its own files; std::fs, include_str! | std | stable | every build script |
| 1. Tokens and token trees | rustc-llvm | a proc macro receives and returns a TokenStream; proc-macro2 the same outside rustc | proc_macro, proc-macro2 | stable | serde and every derive macro; multiversion and dynasm! |
| 2. AST | rustc-llvm | a parallel syntax tree parsed and printed beside rustc's own (syn), or rust-analyzer's lossless tree with names and types (ra_ap_syntax, ra_ap_hir) | syn, quote; ra_ap_syntax, ra_ap_hir 0.0.370 | a stable crate | derive macros; rust-analyzer and its assists (ra_ap_* break weekly: 0.0.x) |
| 3. Expanded AST, names resolved | rustc-llvm | text only: rustc -Z unpretty=expanded; as data only inside rustc_driver | rustc, cargo expand | nightly only | cargo-expand |
| 4. HIR | rustc-llvm | text: -Z unpretty=hir (works on this stable rustc with RUSTC_BOOTSTRAP=1); data: rustc_private with rustc_driver Callbacks - which Arch's rustc cannot link, only a metadata stub | rustc -Z unpretty; rustc_driver, rustc_interface | nightly only | clippy, Prusti, Creusot, Flux |
| 5. THIR | rustc-llvm | text: -Z unpretty=thir-tree (139 lines for one add here); data: rustc_driver only | rustc -Z unpretty; rustc_driver | nightly only | Charon, Creusot |
| 6. MIR, as built | rustc-llvm | text: -Z unpretty=mir or stable-mir; data: rustc_driver, or rustc_public inside the compiler - not on crates.io on 2026-12-07, its publishing a 2026-27 goal | rustc -Z unpretty; rustc_public; rustc_driver | nightly only | miri, Kani (moving to rustc_public), Charon |
| 7. MIR, optimised and made monomorphic | rustc-llvm | text: -O -Z unpretty=mir; another backend takes it with -Z codegen-backend (cranelift, gcc) | rustc; rustc_codegen_cranelift (rustup preview component), rustc_codegen_gcc | nightly only | Kani's own backend, rust-gpu |
| 8. Cranelift: CLIF to machine code | rustc-cranelift | a program builds its own CLIF and compiles it into memory, the ISA set for the host by cranelift-native; rustc's own CLIF only through -Z codegen-backend | cranelift-frontend, cranelift-jit, cranelift-native; wasmtime | a stable crate | wasmtime, cg_clif's JIT mode |
| 8. GCC: libgccjit to GIMPLE and RTL | rustc-gcc | only through -Z codegen-backend=gcc with a patched libgccjit built from git | rustc_codegen_gcc | nightly only | - |
| 8. LLVM IR, as rustc hands it over | rustc-llvm | rustc --emit=llvm-ir (stable flag; the text is not a contract) | rustc | stable | cargo-show-asm |
| 9. LLVM optimisation passes | rustc-llvm | only -C llvm-args or -C passes on rustc's LLVM; a program's own IR optimised by its own LLVM through inkwell | rustc -C llvm-args; inkwell, llvm-sys | a stable crate | language projects on inkwell |
| 10. LLVM IR, optimised | rustc-llvm | rustc -O --emit=llvm-ir; or build, optimise and JIT one's own IR through inkwell against a separate system LLVM | rustc; inkwell 0.11, llvm-sys | a stable crate | language projects |
| 11. GlobalISel (generic machine IR) | rustc-llvm | only by LLVM's printing flags (-C llvm-args=-print-after=...); no program reaches rustc's | rustc -C llvm-args | no way | - |
| 12. SelectionDAG to machine instructions | rustc-llvm | only by LLVM's printing flags; no program reaches rustc's | rustc -C llvm-args | no way | - |
| 13. MachineInstr after register allocation | rustc-llvm | only by LLVM's printing flags; a program generating its own code holds the same stage in Cranelift (regalloc2) | rustc -C llvm-args; cranelift-codegen | no way | - |
| 14. MC: instructions as bytes | rustc-llvm | --emit=asm; a program emits its own machine code at run time with dynasm-rs, or Cranelift through cranelift-jit | rustc --emit=asm; dynasmrt 5.1, cranelift-jit 0.138 | a stable crate | wasmtime, emulators, JITs |
| 15. Object file | rustc-llvm | --emit=obj; read and write objects and DWARF | object 0.41, goblin, gimli | a stable crate | std's backtrace (gimli), cg_clif (object), linkers |
| 16. Linking | rustc-llvm | build.rs says cargo::rustc-link-arg or gives a linker script; -C link-arg; --print link-args | cargo, rustc | stable | embedded crates (cortex-m-rt's memory.x) |
| 17. ELF executable | rustc-llvm | read its own executable with object; shape it by a workload's profile (-Cprofile-generate, -Cprofile-use); BOLT outside rustc, experimental | object; rustc PGO; cargo-pgo | stable | rustc's own release builds |
| 18. execve: the kernel maps the file | linux | read what the kernel handed over at execve: getauxval(AT_HWCAP, AT_HWCAP2, AT_EXECFN) | rustix param::linux_hwcap, libc | a stable crate | std_detect on ARM, cpufeatures |
| 19. ld.so: libraries, relocations, start | linux | load a library at run time (dlopen, dlsym); install one per x86-64 level under glibc-hwcaps for ld.so to pick; no Rust ifunc attribute | libloading 0.9; glibc-hwcaps | a stable crate | evcxr, hot-lib-reloader, Dioxus subsecond |
| 20. The CPU runs the bytes | linux | ask it (is_x86_feature_detected!, cpuid), use it (std::arch intrinsics, safe #[target_feature] since 1.86, asm! since 1.59), and pick per function at run time (multiversion) or per binary (cargo-multivers) | std::arch; multiversion; cargo-multivers | stable | memchr, RustCrypto, pulp |

*What to see: the top (tokens, a syntax tree) and the bottom (objects, linking, the loader, the CPU) are open to a stable Rust program; the middle - expanded AST, HIR, THIR, MIR - is open only to nightly, and rustc's own instruction selection to nobody. Ask: `tad q row --id lowering-chain-2026-12-07`.*

### Other languages as dialects of it

The author's further idea: if Rust could shape itself, any other language could be written as a dialect of it, so that syntax becomes a matter of taste. It holds for notation, not for meaning. A dialect enters where the program is still exactly as written - a reader of its own that turns another notation into Rust, or a macro inside a file - and the Rust compiler then checks it as it checks any Rust. The compiler's middle layers are closed, and a dialect entering there would skip the checks that make Rust what it is. So a Lisp-looking or Haskell-looking Rust is possible; a Rust that collects garbage or evaluates lazily is another language. Racket, the one system that lets dialects change meaning, pays for it at every boundary between them. The test is whether a program comes back byte for byte through the other notation; an existing project, Oxur, is tried first.

*Where a dialect enters, by layer: a reader of its own over the lossless tree (source text, any notation, rustc still checks all) or a proc macro over tokens (inside one file, inside Rust's lexer); never HIR, THIR or MIR (closed, and below type and borrow checking). What no notation changes: ownership, strict evaluation, static types, Result and panic. The test is [a program's composition](a-program-composition.md)'s skin round trip, tried first on Oxur. Ask: `tad q row --id dialects-over-rust-2026-12-07`.*

## 4. Measured on the author's desktop

The CPU's capabilities as needs of the tree, under *run instructions*, each with what provides it here and its fallback. Ask: `tad q program-needs --under run-instructions`.

| Need | What the program needs | Provided here | Observed |
|---|---|---|---|
| 🧮 **Compute in vectors** | one instruction on many numbers at once (SIMD), with plain scalar code as the fallback every CPU runs | the CPU's SSE2 to AVX2 and FMA (Zen 2, no AVX-512): an AVX2 sum 16.8x the scalar one, 4.1x SSE2's (dispatch-run.txt) | 2026-12-07 |
| 🔐 **Hash, cipher and draw chance in hardware** | AES rounds, SHA steps, carry-less multiply and a hardware random source as instructions, with table-driven code as the fallback | the CPU's aes, sha_ni, pclmulqdq, rdrand, rdseed | 2026-12-07 |
| 🔢 **Count and move bits** | population count, leading zeros, bit extract and deposit, add with carry as one instruction each, with loops as the fallback | the CPU's popcnt, lzcnt, bmi1, bmi2, adx | 2026-12-07 |
| ⏰ **Sleep until a write** | a core sleeps until another writes a watched cache line, with a futex or a spin as the fallback | the CPU's monitor and mwaitx (MONITORX/MWAITX on AMD); the kernel's futex | 2026-12-07 |

## 5. Who composed a program and its OS per machine

Across: how it stands to Linux, from running on it to replacing it. Up: when the parts are chosen, from at run time to when the whole is built. The author's picture is a program that moves from the left to the right over time, with its parts chosen when the whole is built.

```mermaid
quadrantChart
    title Who composed a program with its OS
    x-axis Runs on Linux --> Replaces Linux
    y-axis Chosen at run time --> Chosen when the whole is built
    quadrant-1 One build that replaces the kernel
    quadrant-2 One build on Linux
    quadrant-3 Adapters at run time on Linux
    quadrant-4 Replaces it, picks at run time
    AFXDP and iouring: [0.10, 0.05]
    Asterinas: [0.68, 0.87]
    CachyOS x86-64-v3: [0.10, 0.95]
    Demikernel: [0.45, 0.63]
    DPDK and SPDK over VFIO: [0.45, 0.13]
    gVisor: [0.68, 0.21]
    Hermit: [0.88, 0.63]
    Hubris: [0.91, 0.95]
    Junction: [0.71, 0.29]
    Linux Kernel Library: [0.13, 0.87]
    MirageOS: [0.48, 0.95]
    moss: [0.71, 0.79]
    Redox: [0.94, 0.87]
    Rust for Linux: [0.25, 0.79]
    Starnix: [0.74, 0.37]
    Theseus: [0.88, 0.05]
    Tock: [0.95, 0.79]
    Unikernel Linux: [0.28, 0.71]
    Unikraft: [0.74, 0.71]
```

| System | Kind | Stands to Linux | Parts chosen | Missing capability | Status | What it does | Its limits |
|---|---|---|---|:-:|---|---|---|
| **Hermit** | system | replaces | when the whole is built | refused | active | Rust unikernel linked into the application as a crate; cargo features choose its parts | virtio devices only, under a hypervisor; no Linux ABI |
| **Hubris** | system | replaces | when the whole is built | refused | active | Oxide's microcontroller OS: one app.toml fixes tasks, drivers, priorities and memory, and one build makes the whole image | STM32 and LPC55 only; nothing created at run time; no Linux ABI |
| **Redox** | system | replaces | when the whole is built | refused | active | Rust microkernel, drivers as user-space daemons, relibc as its C library; rustc and Cargo self-hosted in 2026 | no Linux binaries; few drivers |
| **Theseus** | system | replaces | at run time | partly | dormant | Rust OS whose cells are loaded and relinked while running, dependencies tracked per ELF section; live evolution and fault recovery | no Linux ABI; own drivers for a few x86 PCs; last commit 2024-09 |
| **Tock** | system | replaces | when the whole is built | refused | active | Rust kernel for Cortex-M and RISC-V microcontrollers; each board's main.rs is its recipe of capsules | microcontrollers only |
| **Asterinas** | system | runs its programs | when the whole is built | partly | active | Rust framekernel with 240+ Linux syscalls, LMbench near 1.08x Linux, unsafe code held in OSTD (about 14% of the code); an experimental NixOS on it | drivers: virtio, a USB controller and HID, DRM since 0.19; evaluated in QEMU; x86-64 VMs its 2026 target |
| **gVisor** | system | runs its programs | at run time | partly | active | a Go application kernel in user space that serves Linux programs' syscalls itself, files through a separate Gofer | lower compatibility and higher cost per syscall, its own words; still on its host kernel |
| **Junction** | bypass | runs its programs | at run time | refused | research | runs unmodified Linux binaries with the host Linux only handing out cores and memory; 19-62x more instances than other bypass systems | ConnectX-5 or newer NICs, Linux 6.2+ |
| **moss** | system | runs its programs | when the whole is built | refused | active | Rust AArch64 kernel with 109 Linux syscalls that runs an Arch Linux ARM userspace; the compiler refuses a spinlock held across a sleep | AArch64 only; production hardening a stated non-goal |
| **Starnix** | system | runs its programs | at run time | partly | active | Fuchsia's Rust runner of the Linux UAPI, its syscall definitions generated by bindgen from Linux's headers | futexes, async signals and an ext4-class filesystem named as costs - the WSL1 lesson |
| **Unikraft** | system | runs its programs | when the whole is built | partly | active | C unikernel built per application from Kconfig; a Linux ABI layer of 160+ syscalls runs PIE binaries, a missing call returning ENOSYS | KVM guests on x86-64; AArch64 in progress |
| **Demikernel** | bypass | beside | when the whole is built | stood in for | research | Rust library OS: one API over kernel-bypass network backends, with POSIX sockets as the fallback - ports and adapters over network hardware | a prototype, its own word; last release 2024 |
| **DPDK and SPDK over VFIO** | bypass | beside | at run time | refused | active | a NIC or NVMe drive given to one program, polled with no kernel on the path | the bound device is gone from Linux and its other programs; a second driver per device family; VFIO needs an IOMMU |
| **MirageOS** | system | beside | when the whole is built | stood in for | active | OCaml: one typed config.ml rendered per target - a Linux process (unix) or a bare hypervisor guest (hvt, xen) - linking only the libraries used | OCaml; a hypervisor stands in for drivers |
| **Rust for Linux** | system | inside | when the whole is built | refused | active | Rust drivers inside mainline: Binder, the Nova and Tyr GPU drivers, null block, PHY drivers; the experiment declared over in 2025-12 | drivers only; the kernel's C core stays |
| **Unikernel Linux (UKL)** | system | inside | when the whole is built | refused | dormant | a 1250-line patch to Linux and glibc that links one application into the kernel to run in kernel mode, keeping every driver; Redis up to 26% faster | built against Linux 6.3; quiet since 2025-08 |
| **AF_XDP and io_uring** | bypass | on | at run time | stood in for | active | most of the bypass gain while the kernel keeps the driver and the device stays shared with ordinary sockets | zero-copy depends on the driver |
| **CachyOS x86-64-v3 repositories** | distro | on | when the whole is built | stood in for | active | the distro builds its packages per CPU level and the installer picks the repositories; here 1134 of 1821 installed names are offered at v3 | a level is coarse: v3 has no sha_ni or aes, v4 all of AVX-512 |
| **Linux Kernel Library (LKL)** | system | on | when the whole is built | refused | active | Linux built as an arch port to be linked into programs: its filesystems or network stack used from user space | never merged upstream |

## 6. What was found

1. **A dialect over Rust joins at source text or tokens; HIR and MIR are closed. Racket's #lang alone changes meaning, paid at module edges; ownership, strictness, static types stay**
2. **Here a default Rust build uses 3 of 28 CPU features rustc knows; one sum runs 736 us scalar, 181 SSE2, 44 AVX2 - an adapter is worth 16.8x, and must be written, not only enabled**
3. **No word covers source to CPU; lowering and binding time come closest. A Rust program reaches its tokens, objects, link, loader and CPU stably; HIR, THIR, MIR only on nightly**
4. **Nobody has one recipe that stands on Linux and later replaces it; MirageOS, Unikraft, Hubris compose per target, Asterinas runs Linux's programs, all stop at drivers - 5172 modules here**
5. **Rust chooses adapters at compile, load and run time and every ecosystem has ports and adapters; none declares its ports, providers and fallbacks as data, or says why it chose**

<details><summary>A dialect over Rust joins at source text or tokens; HIR and MIR are closed. Racket's #lang alone changes meaning, paid at module edges; ownership, strictness, static types stay</summary>

*Asked:* If Rust's layers were one self-shaping toolset, could any language be a dialect on it - which layer would a dialect lower into, who has done it, and what stays out of reach?

The author's turn 2026-12-07-222042: one Rust that shapes itself would be the ground on which any language is a dialect - syntax a matter of taste, not interop with existing code. Weighed against 20 systems where languages were built as dialects over one meaning.

Where a dialect joins decides what it may change. At the reader or source text, syntax only, and the host's meaning untouched in their own words: Hy ("at run time essentially Python code"), Fennel (Lua's semantics, a subset), Coconut, Wisp and sweet-expressions (a preprocessor that does not understand the code), Reason over OCaml's Parsetree, LFE over BEAM, and over Rust Oxur ("Rust semantics, Lisp syntax": s-expressions to Rust AST to Rust source, its two-way converter about 80% done) and rlisp (did not build as posted). At the expander, more: Racket's #lang swaps the reader and the expander's starting point, so a dialect may change evaluation order (Lazy Racket) and typing (Typed Racket) - paid where modules meet, strict code forcing promises, contracts at each typed-untyped boundary; Lean 4's elaborators may add notation and inference, never the kernel's type theory; Elixir and Template Haskell macros shape code, not special forms or Core. Sharing only a VM or an IR - Scala, Kotlin, Clojure on the JVM, Truffle, MLIR, LLVM - is not a skin: each is its own semantics, meeting by interop.

Over Rust, by layer (layer_reach): source text through a reader of our own is the most room - any token, comment and layout kept, rustc still checking everything - at the cost of mapping spans back for errors and rust-analyzer; proc macros give an in-file dialect inside Rust's lexer (balanced delimiters, Rust literals, operators split, no types); syn's AST the same room with structure; HIR, THIR and MIR are closed to dialects - no stable hook, nightly only to read, nothing takes MIR in from outside. Lowering a dialect into MIR would also skip type and borrow checking, which run before it.

What no skin changes, at any layer, because it is meaning: ownership and borrows (no GC), strict evaluation (laziness only as explicit thunks), static types, Result and panic rather than exceptions, no first-class continuations, monomorphisation - as the-front-end-thesis-tested and syntax-as-a-view-systems already found: one structure under semantically different languages nobody has shown.

Ask: `tad q row --id dialects-over-rust-2026-12-07`

</details>

<details><summary>Here a default Rust build uses 3 of 28 CPU features rustc knows; one sum runs 736 us scalar, 181 SSE2, 44 AVX2 - an adapter is worth 16.8x, and must be written, not only enabled</summary>

*Asked:* What does this machine offer, what does a Rust build take of it by default, and what is an adapter worth?

On the author's desktop (AMD Ryzen 5 3600, Zen 2; CachyOS; rustc 1.100.1, LLVM 23.1.5), 2026-12-07. The kernel lists 131 CPU flags; rustc enables 3 target features by default (fxsr, sse, sse2) and 28 with -C target-cpu=native - a default build uses the floor every x86-64 has. ld.so searches glibc-hwcaps x86-64-v3 and v2 here, not v4 (no AVX-512 on Zen 2). The distro already builds per CPU level: CachyOS offers 1134 of the 1821 installed package names built for x86-64-v3, glibc among them.

One port, three adapters (dispatch.rs): a sum of a million floats, chosen at run time from cpuid and told. Best of 50: AVX2+FMA 44 us, SSE2 181 us, scalar 736 us - the adapter is worth 16.8x over the fallback and 4.1x over the baseline. Built with -C target-cpu=native the scalar sum stays at 735 us: a float sum may not be reordered, so the compiler never vectorises it; the adapter has to be written, not only enabled.

The CPU's capabilities were missing from the tree of needs: run-instructions had no children. Four were added, each with its fallback - compute-in-vectors, cipher-in-hardware (aes, sha_ni, pclmulqdq, rdrand, rdseed), bit-instructions (popcnt, lzcnt, bmi1, bmi2, adx), wait-on-a-write (monitor, mwaitx; futex as the fallback).

*Material:* [research/hardware-aware-rust/2026-12-07/](../../research/hardware-aware-rust/2026-12-07/)

Ask: `tad q row --id hw-rust-measured-2026-12-07`

</details>

<details><summary>No word covers source to CPU; lowering and binding time come closest. A Rust program reaches its tokens, objects, link, loader and CPU stably; HIR, THIR, MIR only on nightly</summary>

*Asked:* What is the whole stack of 21 layers called, and can a Rust program act on its own layers, as a Rust program, with what exists - layer by layer, stable or not?

The name. No word in common use covers source text to the running CPU. Toolchain and compiler pipeline stop at the linker; lowering - the compiler world's word for each step that turns one representation into the next, progressive lowering in MLIR - stops at the object file; binding time (Scott's ladder: design, implementation, compile, link, load, run) is the one textbook ladder that reaches run time, but names times, not forms; LLVM's own paper aimed at "lifelong" analysis, compile to run. For a program acting on its own levels the words are reflection (introspection reads, intercession changes), Smith's reflective tower (3-Lisp, levels that are interpreters) and Kiczales' open implementation (a client given control over how its implementation is chosen - the exact word for choosing one's own lower layers per machine).

The reach, layer by layer (table layer_reach, 23 rows). Stable for a Rust program: its source and tokens (proc_macro), a parallel syntax tree (syn), LLVM IR as text (--emit=llvm-ir), assembly and objects (--emit, object, gimli), linking (build.rs: cargo::rustc-link-arg, linker scripts), PGO, what execve handed over (getauxval through rustix: HWCAP), the loader (libloading; glibc-hwcaps), the CPU (std::arch, safe #[target_feature], asm!). Stable crates with their own code generation: inkwell over a separate LLVM, Cranelift JIT, dynasm-rs, wasmtime. Published but unstable: rust-analyzer's ra_ap_* crates (0.0.370, weekly). Nightly only: expanded AST, HIR, THIR and MIR, as text (-Z unpretty) or as data (rustc_private with rustc_driver, as clippy, miri, Kani, Prusti, Creusot, Flux and Charon do); rustc_public, the stable MIR, is not on crates.io on 2026-12-07; other backends by -Z codegen-backend. Nobody: rustc's own instruction selection and register allocation. Measured here: on Arch's stable rustc, RUSTC_BOOTSTRAP=1 gives every -Z unpretty view (HIR 4 lines, THIR 139, MIR 19, stable MIR 16 for one add), but rustc_private cannot be linked at all - only a metadata stub ships without the rustc-dev component.

A program that rebuilds itself: evcxr calls rustc per snippet and loads the cdylib; Dioxus subsecond recompiles changed functions and swaps a jump table in the running process (a changed struct layout crashes it); cargo-multivers embeds one build per CPU-feature set and runs the matching one. None rebuilds itself for the machine it finds itself on.

*Material:* [research/hardware-aware-rust/2026-12-07/](../../research/hardware-aware-rust/2026-12-07/)

Ask: `tad q row --id lowering-chain-2026-12-07`

</details>

<details><summary>Nobody has one recipe that stands on Linux and later replaces it; MirageOS, Unikraft, Hubris compose per target, Asterinas runs Linux's programs, all stop at drivers - 5172 modules here</summary>

*Asked:* Has anyone composed one program with its OS per hardware and per outlet, standing on Linux until it consumes it, and what does taking over the kernel's work cost?

Nobody has the author's whole picture - one definition that is at once the build recipe per hardware and per output, parts linked only when needed, standing on Linux first and becoming the kernel later without a rewrite. Each piece is held by someone:

A recipe per target, only what is used: MirageOS (one typed config.ml rendered per target, from a Linux process to a bare hypervisor guest, only the libraries used linked), Unikraft (Kconfig over micro-libraries, scheduler and allocator included), Hubris (app.toml fixes a whole microcontroller image, nothing added at run time), Tock (a board's main.rs chooses its capsules), Hermit (cargo features of a unikernel crate).

Parts that change while running: only Theseus (cells - one crate, one object - relinked in memory, dependencies per ELF section), dormant since 2024-09.

Linux's programs on a Rust kernel: Asterinas (240+ syscalls, near Linux speed in LMbench, unsafe code held in OSTD, about 14%), moss (AArch64, 109 syscalls, an Arch Linux ARM userspace), Starnix (the Linux UAPI in Rust on Fuchsia), and gVisor (a Go kernel in user space that never left its host kernel).

The other road keeps Linux and folds the program into it: UKL links one application into vmlinuz (Redis up to 26% faster, every driver kept; dormant since 2025-08); LKL links Linux into a program as a library.

Bypass: DPDK and SPDK over VFIO give one program a device with no kernel on the path - and take it from every other program, add a second driver per device family, and need an IOMMU to stay safe. AF_XDP and io_uring keep most of the gain inside the kernel's own driver, the device still shared. Junction runs Linux binaries on a library OS per container, with ConnectX-5 NICs only.

The wall every replacement stops at is drivers: this kernel ships 6593 modules, 5172 of them drivers, beside 4184 firmware files (605 MB) - Asterinas has virtio, one USB controller, HID and a DRM subsystem; none reaches a phone's SoC. An instruction-set extension needs no bypass at all: the CPU answers cpuid and runs the instruction with no kernel between, so the cheapest adapters are the ones that need nothing taken from the OS.

*Material:* [research/hardware-aware-rust/2026-12-07/](../../research/hardware-aware-rust/2026-12-07/)

Ask: `tad q row --id os-from-parts-2026-12-07`

</details>

<details><summary>Rust chooses adapters at compile, load and run time and every ecosystem has ports and adapters; none declares its ports, providers and fallbacks as data, or says why it chose</summary>

*Asked:* What does Rust's toolchain give for ports and adapters over hardware capabilities, when does each choose, and what is missing?

Rust picks an adapter at three moments of four. Compile time: cfg, #[target_feature] (safe functions since 1.86), -C target-cpu and the x86-64 levels, Cargo features, build.rs and proc macros as code that writes code. Run time: is_x86_feature_detected! and is_aarch64_feature_detected! (stable), with the dispatch in crates - multiversion clones a function per target behind an atomic pointer, pulp gives typed tokens that prove a level, cpufeatures serves RustCrypto, memchr swaps its own pointer from detect to AVX2, SSE2 or generic; Cranelift (cranelift-native sets the host ISA) and dynasm-rs generate code on the machine. Load time belongs to glibc: hwcaps directories per x86-64 level, ifunc resolvers, neither in Rust's hands. Link time gives nothing of its own.

Not settled in the toolchain: multiversioning in the language (RFC 3525 open), detection in core for no_std (RFC 2725 open), a std built for the chosen CPU (-Zbuild-std, nightly; RFCs 3874-3875 in progress), portable SIMD (std::simd, nightly). Nix's hostPlatform.gcc.arch does not reach buildRustPackage.

Ports and adapters over hardware are everywhere in Rust: embedded-hal 1.0 (traits per peripheral, a chip HAL per chip, chosen at compile time), Tock's HILs (every HIL virtualisable), wgpu (backends compiled by features, the adapter picked at run time, GL secondary, a software adapter on request), Demikernel (POSIX, DPDK, XDP backends behind one queue API, picked by LIBOS - it panics on one not compiled in rather than falling back), Hubris (app.toml as the recipe of one whole image).

What nobody gives: a declaration of capability ports as data a tool can ask - each port's providers, what each needs of the hardware, the order, the fallback, when the choice is made - and a word on why a provider was chosen on a run. Each system keeps that list inside its own boundary; every crate probes the CPU on its own.

*Material:* [research/hardware-aware-rust/2026-12-07/](../../research/hardware-aware-rust/2026-12-07/)

Ask: `tad q row --id rust-hw-ways-2026-12-07`

</details>

## 7. The decision

**A hardware capability is a need with providers; Rust's own mechanisms pick the adapter; we add only the asking and the told choice; a program reaches its layers by stable means; Linux stays** (`2026-12-07-capabilities-are-needs-adapters-asked`, 2026-12-07)

1. A hardware capability is a need of the tree, and an adapter is a provider of it. The CPU's capabilities stand under run-instructions (compute-in-vectors, cipher-in-hardware, bit-instructions, wait-on-a-write), each with a fallback every machine has. The core of a program is written against the fallback; an adapter is a function or crate for one provider; a missing capability is never a refusal, only a slower provider.

2. Rust's own mechanisms are taken as they are, nothing beside them: ports as traits, adapters as impls or #[target_feature] functions; the choice at run time by std::arch detection with multiversion or pulp where one function is cloned per target; at compile time by cfg, Cargo features and -C target-cpu where a whole build is made for one machine; at load time by the distro's per-level builds (glibc-hwcaps, CachyOS's v3 repositories). No JIT and no program that recompiles itself: Cranelift and dynasm stay for code that is data (wasm, a query plan), not for our own functions.

3. The one gap we fill: the ports a program has, the providers each has here, their order and the fallback are asked of their owners - the CPU through cpuid (auxv HWCAP on ARM), the kernel for a device - by the os-data reader, as providers(need) already does for the tree; and the choice is told, with who said the capability is there and why the better ones were passed over (capability-providers-asked; failing test capability_ports.rs). A program declares its ports as needs once, in Rust, as the needs and doors decisions say.

4. A program reaches its own layers only through what is stable: its tokens (proc_macro), a syntax tree (syn; rust-analyzer's ra_ap_* as rust-ide-one already does), rustc run as a tool for the text of HIR, MIR and LLVM IR (asked, never stored), objects and DWARF (object, gimli), linking (build.rs), what execve handed over (rustix: HWCAP), the loader (libloading), the CPU (std::arch). Nothing of ours depends on rustc_private; MIR as data waits on rustc_public on crates.io (rustc-public-read-on-stable).

5. Linux stays the floor and is not consumed. An instruction-set extension needs no bypass - no kernel stands between a program and cpuid. A device is taken past the kernel only where a measure asks for it, and then by AF_XDP or io_uring, which keep the kernel's driver and its sharing; never DPDK or VFIO for a shared device. The recipe per machine and per outlet is the os-data rows rendered per target - MirageOS's config.ml shape over mainline Linux and our crates - not one address space holding every program: programs stay actors with their own boundaries.

6. The words. The whole of a-program-composition's layers is the lowering chain: each layer lowers the one above into a form nearer the machine, down to the CPU lowering instructions into micro-operations; when each is fixed is its binding time (compile, link, load, run). A program acting on its own layers is reflection (reading is introspection, changing is intercession); choosing how its own lower layers are made, per machine, is an open implementation (Kiczales). a-program-composition adopts the lowering chain (lowering-chain-named).

*Why.* Measured on the author's desktop: a default Rust build uses 3 of the 28 CPU features rustc knows here, and the right adapter for one sum is worth 16.8x over the fallback - and must be written, since the compiler may not reorder a float sum (hw-rust-measured-2026-12-07). Rust already chooses at compile, load and run time, and every Rust ecosystem has ports and adapters; what none has is the ports and providers as data that can be asked, and a told choice (rust-hw-ways-2026-12-07) - the same gap the tree of needs found for all needs (2026-12-07-needs-are-rows-providers-are-asked). Nobody stands on Linux until consuming it; everyone who replaced it stopped at drivers (5172 modules here), and bypass takes a device from every other program (os-from-parts-2026-12-07). The layers below syntax are nightly-only as data, and Arch's rustc cannot link rustc_private at all (lowering-chain-2026-12-07). The author's turns 2026-12-07-220615 and 2026-12-07-221112.

<details><summary>What was weighed and not chosen</summary>

A program that recompiles its own functions per machine at run time (rustc as a library or Cranelift over our own code): no precedent (evcxr and Dioxus subsecond rebuild for a person's edit, not for a machine; subsecond crashes on a changed struct layout), a compiler carried on every machine, and multiversion already gives the same choice with no compiler at run time.
Depending on rustc_private and rustc_driver for the middle layers: nightly only, internal APIs promised to stay unstable, and the rustc on the author's machine cannot link it.
One composed program consuming Linux, kernel included: drivers are the wall every Rust kernel stops at (Asterinas: virtio, USB, HID, DRM; moss: AArch64 only, hardening a non-goal), against 5172 driver modules and 605 MB of firmware here; and it contradicts 2026-12-02-one-is-the-join-among-owners (not a new kernel). Asterinas and moss are watched as later targets: our programs stay ordinary Linux binaries so they could move.
UKL-style linking of our program into the kernel: dormant since 2025-08, carried against every kernel version, and it removes the isolation the actors decision keeps.
Kernel bypass by DPDK or VFIO: the device leaves every other program and a second driver is carried per device family; AF_XDP and io_uring keep most of the gain.
All programs as parts of one address space: Theseus showed it can be done and is dormant; it removes the boundaries 2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd decided to keep. The recipe is composed from rows and rendered per target instead.
A table of ports of our own beside each ecosystem's (multiversion's targets, wgpu's Backends): it would be one more list; the ports are needs of the tree, already rows, and the providers are asked of their owners.
Names rejected: toolchain and compiler pipeline (stop at the linker), IR stack (files, mappings and the CPU are not IRs), reflective tower (its levels are interpreters), composition for the chain (in this question it already means the recipe of parts; one meaning per word), a new coined word (lowering is the world's own word, extended by one step it already fits).

</details>

*Binds:* one-research; lab-tools (the os-data reader); rust-ide-one and every Rust tool of ours that dispatches on the CPU; a-program-composition's words.

*Amended by:* **A dialect is a notation over Rust's one meaning, entering at the lossless tree or tokens, never HIR or MIR; ownership, strictness, types stay; the skin round-trip decides** (`2026-12-07-a-dialect-is-a-notation-over-rusts-meaning`, 2026-12-07)

Amends point 4 and adds a seventh, from the author's turn 2026-12-07-222042: one Rust that shapes itself as the ground on which any language is a dialect, syntax a matter of taste.

7. Yes, within one meaning: Rust's semantics are the ground, and a dialect is a notation over them - not a second language. A dialect lowers at the top of the lowering chain, where nothing has been lost yet: a reader of its own over rust-analyzer's lossless tree, printing and parsing Rust (the skin of 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured), or, inside a file, a proc macro over Rust's tokens. It never lowers into HIR, THIR or MIR: they are closed to a program, and a dialect entering below them would skip the type and borrow checks that make Rust's meaning. Rust's layers below the tree are the self-shaping part - per machine, as points 1 to 3 say - not the place dialects enter.

What a dialect may not change, because it is meaning, not syntax: ownership and borrows, strict evaluation, static types, Result and panic, monomorphisation. A Haskell-like dialect has Haskell's look, not its laziness; a Lisp-like one has s-expressions and macros over Rust, not a GC or dynamic types. A dialect that needs those is another language, and the JVM's and Truffle's languages show such languages meet only by interop - which the author ruled out as the aim.

The honest test stays a-program-composition's skin-round-trip-measured (its failing test skin_round_trip.rs), run first against Oxur, which already turns s-expressions into Rust (oxur-weighed): whether a program comes back byte for byte, comments included, and what cannot be spelled. Until it counts, carrying skins is not decided.

*Why.* dialects-over-rust-2026-12-07: every system that kept one meaning under many notations joined at the reader or the source text (Hy, Fennel, Wisp, Reason, LFE, Oxur over Rust); the one that let dialects change meaning, Racket's #lang, pays at every module edge (forcing promises, contracts at typed-untyped boundaries) and opens its expander - which rustc does not. layer_reach (lowering-chain-2026-12-07): HIR to MIR are nightly-only to read and take nothing in. the-front-end-thesis-tested and syntax-as-a-view-systems had already found that one structure under semantically different languages nobody has shown. The author's turn 2026-12-07-222042.

<details><summary>What was weighed and not chosen</summary>

Dialects lowered into HIR or MIR (a Rust with another front end): closed to programs, nightly-only even to read, and below type and borrow checking - a dialect there would have to redo both or bypass Rust's meaning.
A Racket-style #lang for Rust that changes evaluation or typing: rustc has no open expander, and Racket shows the price at every module edge; that is a new language, not taste.
Proc macros as the general ground: inside Rust's lexer (balanced delimiters, Rust literals, split operators), blind to types - good for a dialect inside one file (html!, query!), too narrow for a whole notation.
A shared VM or IR as the ground (the JVM, Truffle, MLIR, LLVM): each language keeps its own meaning and they meet by interop, which the author said is not the aim.
Writing our own skin before trying Oxur: practice 13, build on what exists first.

</details>

*Binds:* one-research; a-program-composition's skin (skin-round-trip-measured); rust-ide-one, where a skin would live.

*Amended by:* **Oxur is not our skin: it round-trips none of our 204 files; ours is written over rust-analyzer's lossless tree, sized by Oxur's gaps, under the same law; Oxur gets an offer, not a fork** (`2026-12-08-oxur-is-not-our-skin-ours-is-on-the-tree`, 2026-12-08)

Point 7's honest test ran against Oxur first, as decided: Oxur's two-way converter (oxur-ast 0.2.0) is not taken as the skin. The skin of skin-round-trip-measured is written by us, over rust-analyzer's lossless tree, and must pass skin_round_trip.rs and the count oxur-round-trip-counted made, over the same 204 files.

Oxur's gaps are the skin's first requirements: spell let, & and &mut, macro_rules as tokens, and every literal; keep every comment and the layout; print a notation people read, not rustc's AST node by node.

What the round trip counted is offered to Oxur's maintainer as an issue, only on the author's go (oxur-gaps-told); we do not fork Oxur or build on it.

*Why.* oxur-round-trip-counted, 2026-12-08: of 204 files of our own, 0 came back byte for byte, 0 with the same token trees, 0 of 1083 comments; reading its own s-expressions back stops at let in 123 files; the 11 that came back changed meaning (parameters as param: i32). Its base, syn, holds no plain comments or layout, so passing the law would mean replacing its base - at which point it is our skin, not Oxur. retree showed rust-analyzer's tree keeps every byte and comment through an edit. The author's turn 2026-12-08-073605 asked for this test project.

<details><summary>What was weighed and not chosen</summary>

Taking Oxur and fixing it: its base is syn, which drops comments and layout by design; the fix is a new base, and its s-expressions are rustc's AST dumped (58 times the bytes), not a notation - two rewrites of its core, not patches.
Forking Oxur: a second copy of a work in progress, against practice 13's contribute-back; an offer of what was counted serves it better.
Sending the issue now: a message on the author's behalf; proposed only (oxur-gaps-told).
Dropping the skin altogether: the law has not been tried on a lossless base yet; Oxur failing says nothing of it.

</details>

*Binds:* one-research; a-program-composition's skin (skin-round-trip-measured) and whoever builds it; Oxur only by an offer the author sends (oxur-gaps-told).

## 8. Next, and what proves each done

| Step | Waits on | Proof |
|---|---|---|
| lab-tools: the os-data reader answers the CPU's capability needs - providers(need) asked of cpuid (auxv HWCAP on ARM), best first, the fallback every machine has last, and choose(need) saying which adapter, who said so and why the better ones were passed over | providers-of-a-need | research/hardware-aware-rust/2026-12-07/capability_ports.rs |
| Count the CPU probes in our own crates' dependency trees - std_detect, cpufeatures, memchr's, pulp's, each crate asking cpuid on its own - and the adapters each keeps; a measure per lane | - | a measure row per lane: kind cpu-probes |
| Build one of our Rust tools at the baseline, at x86-64-v3, and with multiversion on its hot path; measure time, size and what each run chose, to say whether a recipe per machine pays beside run-time dispatch | - | measure rows per build: kind build-per-level |
| a-program-composition calls the whole of its layers the lowering chain, each layer with its binding time (compile, link, load, run) and how a Rust program reaches it (layer_reach), on its page and in tad q layers | - | tad q layers shows binding time and reach for all 21 layers |
| Offer Oxur's maintainer what the round trip counted - let, & and &mut, macro_rules and bool, char, float literals not read back; parameters and return types lost; comments dropped by syn - as an issue on oxur/oxur | the author's go: a message to Oxur's maintainer is sent on his behalf | an upstream item in tad q upstream, sent, with its state moved on as replies come |

Ask: `tad q next --about hardware-aware-rust`

## 9. Where it came from

*The author, 2026-12-07T22:06:15+01:00:* "another research hardware-aware-rust . does rust toolset supports writing programs like plugs and adapters, hexagonal and so on, but regarding hardware capabilities . so that the core logic could utilize parts that almost all modern hardware has , and small adapters could be made for hardware speciffics where best alternatives are used per hardware, and were no alternatives exists a tradoff "simulation" can be used where a program is just better with those capabilities but their absense is not a hard blocker. basically does rust toolset supports altering its own toolset, like a program that writes itself, so that a program can be compiled where those adapters compiled on demand per hardware capabilities. and where will it fit in the whole system view bottom up from hardware, kernel, os, and rust composition, how it will use those hardware capabilities, will it be easier to bypass os abstractions and consuming os responsibilities with such a way of writing rust programs, where basically if rust can be used such way, we can define one program, and compile it as a recepy composition on demand depending on hardware and demanded outlets (other programs written in rust become just parts of that big program, and compiled into it only if needed) , so that basically this compositive rust could be able to stand on linux kernel until even that is consumed by this one rust compositive program. and maybe already someone did, does that." (`tad q row --id 2026-12-07-220615`)

*The author, 2026-12-07T22:11:12+01:00:* ""A program that writes itself: adapters compiled on demand per machine." yes, but can it be done without reimplementing a wheel but manipulating the [the 21-layer table from a-program-composition, pasted] whats a proper name for all that ? can we compose one if there is none telling names ? so i meant that can rust program itself manipulate its own capabilities interacting with these layers as a rust program itself, and does rust ecosystem already has a proper way for that" (`tad q row --id 2026-12-07-221112`)

*The author, 2026-12-07T22:20:42+01:00:* "basically if all that could be consolidated in one toolset, one rust that shapes itself, it is itself will be a ground for that composition that we were researching before, through it any other language could be constructed as a dialect, doesnt mean interop with existing code, just that syntax could be a matter of taste and not pl's hardwired requirement." (`tad q row --id 2026-12-07-222042`)

<details><summary>The 100 sources, each with what was taken and the day it was read</summary>

- [Asterinas: A Linux ABI-Compatible, Rust-Based Framekernel OS (USENIX ATC'25)](https://arxiv.org/html/2506.03876v1) - over 210 Linux syscalls, LMbench near 1.08x Linux, OSTD about 14% of the code; drivers virtio, USB controller and HID, in QEMU (read 2026-12-07)
- [asterinas/asterinas on GitHub](https://github.com/asterinas/asterinas) - 240+ syscalls, v0.19.0 2026-10-12 with a DRM subsystem; Asterinas NixOS experimental; x86-64 Tier 1 (read 2026-12-07)
- [autocfg crate documentation](https://docs.rs/autocfg/latest/autocfg/) - build.rs probes whether rustc accepts code and emits cfg flags: it probes the compiler, not the CPU (read 2026-12-07)
- [Programming Language Pragmatics, ch. 3: names, scopes and bindings (course notes)](https://www.cs.rochester.edu/u/scott/courses/254/notes/03-names) - binding time: design, implementation, compile, link, load and run time - the one textbook ladder that reaches run (read 2026-12-07)
- [Camlp5: the revised syntax](https://camlp5.readthedocs.io/en/latest/revsynt.html) - Read 2026-12-07 (by a researcher): a second OCaml syntax; pr_o and pr_r print one program in either
- [Cargo: build scripts](https://doc.rust-lang.org/cargo/reference/build-scripts.html) - cargo::rustc-link-arg and the other instructions a build.rs gives (read 2026-12-07)
- [Cargo configuration](https://doc.rust-lang.org/cargo/reference/config.html) - rustflags per target or cfg (-C target-cpu=native); Cargo has no target-cpu key of its own (read 2026-12-07)
- [ronnychevalier/cargo-multivers](https://github.com/ronnychevalier/cargo-multivers) - the whole binary built per CPU-feature set, embedded, and the matching one run (read 2026-12-07)
- [Kobzol/cargo-pgo](https://github.com/Kobzol/cargo-pgo) - instrument, gather, optimise; BOLT experimental; profiles are of workloads (read 2026-12-07)
- [rust-lang/rustc_codegen_cranelift](https://github.com/rust-lang/rustc_codegen_cranelift) - the Cranelift backend as a nightly rustup preview component; a JIT mode (read 2026-12-07)
- [rust-lang/rustc_codegen_gcc](https://github.com/rust-lang/rustc_codegen_gcc) - a GCC backend through a patched libgccjit, work in progress (read 2026-12-07)
- [Coconut documentation](https://coconut.readthedocs.io/en/latest/DOCS.html) - a superset of Python 3 compiled to Python; laziness as a library (read 2026-12-07)
- [cpufeatures crate documentation](https://docs.rs/cpufeatures/latest/cpufeatures/) - RustCrypto's runtime probe, no_std on x86, a constant when features are on at compile time; a stopgap until RFC 2725 (read 2026-12-07)
- [cranelift-jit on crates.io](https://crates.io/crates/cranelift-jit) - compile Cranelift IR into memory and run it; 0.138.1 (read 2026-12-07)
- [cranelift-native documentation](https://docs.rs/cranelift-native/latest/cranelift_native/) - builder() gives an ISA builder set up for the host (read 2026-12-07)
- [microsoft/demikernel](https://github.com/microsoft/demikernel) - Rust libOS: catnap (POSIX), catnip (DPDK), catpowder (XDP) compiled by features, picked by LIBOS; panics on one not compiled in; a prototype (read 2026-12-07)
- [DPDK AF_XDP poll mode driver](https://doc.dpdk.org/guides/nics/af_xdp.html) - AF_XDP keeps the kernel driver; zero-copy depends on it (read 2026-12-07)
- [DPDK: Linux drivers](https://doc.dpdk.org/guides/linux_gsg/linux_drivers.html) - a bound NIC is ignored by Linux; VFIO needs an IOMMU, UIO inherently unsafe (read 2026-12-07)
- [CensoredUsername/dynasm-rs](https://github.com/CensoredUsername/dynasm-rs) - assembly checked at compile time by a proc macro, emitted at run time; x64, aarch64, riscv (read 2026-12-07)
- [Elixir: macros](https://elixir.hexdocs.pm/macros.html) - hygienic, lexical AST transforms; special forms cannot be overridden (read 2026-12-07)
- [embassy-rs/embassy](https://github.com/embassy-rs/embassy) - embassy-stm32 implements embedded-hal 0.2 and 1.0 and async; one chip feature of many picked (read 2026-12-07)
- [embedded-hal 1.0 documentation](https://docs.rs/embedded-hal/latest/embedded_hal/) - hardware ports as traits: delay, digital, i2c, pwm, spi; drivers generic over them (read 2026-12-07)
- [evcxr/evcxr](https://github.com/evcxr/evcxr) - calls rustc on each snippet, builds a cdylib, loads it with libloading (read 2026-12-07)
- [Fennel rationale](https://fennel-lang.org/rationale) - an alternate notation for Lua; its runtime semantics a subset of Lua's (read 2026-12-07)
- [GHC User's Guide: Template Haskell](https://downloads.haskell.org/ghc/latest/docs/users_guide/exts/template_haskell.html) - quasi-quoters parse any concrete syntax from a string, then into Core (read 2026-12-07)
- [GraalVM polyglot programming](https://docs.oracle.com/en/graalvm/jdk/25/docs/reference-manual/polyglot-programming) - Read 2026-12-07 (by a researcher): Truffle languages share one memory space and pass values through an interop protocol
- [gVisor documentation](https://gvisor.dev/docs/) - a Go application kernel in user space; reduced compatibility and higher cost per syscall, its own words (read 2026-12-07)
- [gVisor platforms](https://gvisor.dev/docs/architecture_guide/platforms/) - systrap the default, KVM, ptrace no longer supported (read 2026-12-07)
- [hermit-os/kernel](https://github.com/hermit-os/kernel) - Rust unikernel linked into the app as a crate; cargo features choose parts; virtio only (read 2026-12-07)
- [oxidecomputer/hubris](https://github.com/oxidecomputer/hubris) - app.toml fixes tasks, drivers, priorities and memory; one build makes the image; release 2026-11-30 (read 2026-12-07)
- [Hy 1.0: Why Hy](https://hylang.org/hy/doc/v1.0.0/whyhy) - Lisp forms compiled to Python AST; at run time essentially Python code (read 2026-12-07)
- [inkwell on crates.io](https://crates.io/crates/inkwell) - LLVM IR built, optimised and JITted from Rust against a system LLVM (read 2026-12-07)
- [Making Kernel Bypass Practical for the Cloud with Junction (NSDI'24)](https://www.usenix.org/conference/nsdi24/presentation/fried) - unmodified Linux binaries on a libOS per container; 19-62x more instances than other bypass systems (read 2026-12-07)
- [JunctionOS/junction](https://github.com/JunctionOS/junction) - needs ConnectX-5 or newer and Linux 6.2+ (read 2026-12-07)
- [Kani: Stable MIR](https://model-checking.github.io/kani/stable-mir.html) - Kani moving its MIR reading to rustc_public (read 2026-12-07)
- [Beyond the Black Box: Open Implementation (Kiczales, IEEE Software 1996)](https://www.eecg.utoronto.ca/~jacobsen/courses/ece1770/reader/p481-kiczales.pdf) - clients given control over the selection of their implementation strategy (read 2026-12-07)
- [Lazy Racket](https://docs.racket-lang.org/lazy/index.html) - a #lang that changes evaluation order; strict code forces promises with ! and !! (read 2026-12-07)
- [ld.so(8)](https://www.man7.org/linux/man-pages/man8/ld.so.8.html) - glibc-hwcaps: x86-64-v4, v3, v2 searched before the plain directory, for shared libraries (read 2026-12-07)
- [Lean reference: elaborators](https://lean-lang.org/doc/reference/latest/Notations-and-Macros/Elaborators/) - notation as parser, macro and pretty printer; elaborators return Lean.Expr, the core type theory (read 2026-12-07)
- [LFE: Lisp Flavoured Erlang](https://lfe.io/) - read 2026-12-07: a Lisp on BEAM; the Erlang ecosystem fully reachable - processes, links, monitors
- [libloading on crates.io](https://crates.io/crates/libloading) - dlopen and dlsym from Rust (read 2026-12-07)
- [lkl/linux](https://github.com/lkl/linux) - Linux as a library linked into programs; not merged upstream (read 2026-12-07)
- [LLVM: A Compilation Framework for Lifelong Program Analysis and Transformation (CGO 2004)](https://llvm.org/pubs/2004-01-30-CGO-LLVM.html) - lifelong: compile-time, link-time, run-time and idle time between runs (read 2026-12-07)
- [BurntSushi/memchr](https://github.com/BurntSushi/memchr) - an atomic pointer swapped from detect to AVX2, SSE2 or generic on first call (read 2026-12-07)
- [MirageOS: Hello MirageOS World](https://mirage.io/docs/hello-world) - read 2026-12-02: config.ml registers jobs; unikernel is a functor over devices combined with @-> and bound with $; mirage configure generates main.ml; targets unix, hvt, spt, virtio, muen.
- [Overview of MirageOS](https://mirage.io/docs/overview-of-mirage) - read 2026-12-02: a library operating system compiling only needed components into a unikernel, in OCaml, originally on Xen.
- [MLIR Language Reference](https://mlir.llvm.org/docs/LangRef/) - dialects mix in one module and convert step by step (read 2026-12-07)
- [MLIR Toy tutorial, chapter 5: partial lowering](https://mlir.llvm.org/docs/Tutorials/Toy/Ch-5/) - progressive lowering through dialects; it stops at the object file (read 2026-12-07)
- [hexagonal-sun/moss-kernel](https://github.com/hexagonal-sun/moss-kernel) - Rust AArch64 kernel, 109 Linux syscalls, Arch Linux ARM userspace; syscalls as async fns (read 2026-12-07)
- [multiversion attribute documentation](https://docs.rs/multiversion/latest/multiversion/attr.multiversion.html) - clones per target, static, indirect or direct dispatch; dispatcher removed when features are on at compile time (read 2026-12-07)
- [object (crates.io)](https://crates.io/crates/object) - Used 2026-12-08 (0.37): reads an ELF object's symbols, sections and relocations; our count: 13213 symbols defined, 569 undefined, 215147 relocations, 15937 symbol-to-symbol edges in rust-ide-one's library object.
- [oxur (oubiwann, 2026)](https://docs.rs/crate/oxur/0.1.0) - Rust semantics, Lisp syntax: s-expressions to Rust AST to Rust source; oxur-ast two-way, about 80% (read 2026-12-07)
- [proc_macro](https://doc.rust-lang.org/proc_macro/) - TokenStream in and out of a macro: the stable reach into tokens (read 2026-12-07)
- [pulp crate documentation](https://docs.rs/pulp/latest/pulp/) - code written once over a Simd trait; typed tokens (V3::try_new) prove the CPU has a level (read 2026-12-07)
- [ra_ap_syntax on crates.io](https://crates.io/crates/ra_ap_syntax) - rust-analyzer's crates published weekly as 0.0.x, 0.0.370 that day (read 2026-12-07)
- [Racket Guide: Creating Languages](https://docs.racket-lang.org/guide/languages.html) - a macro only extends a language; a #lang swaps the reader and the expander's starting point (read 2026-12-07)
- [The Racket Manifesto (Felleisen et al., SNAPL 2015)](https://www2.ccs.neu.edu/racket/pubs/manifesto.pdf) - a language for creating languages; each protects its own invariants (read 2026-12-07)
- [Reason: what and why](https://reasonml.github.io/docs/en/what-and-why) - a syntax over OCaml's type system and compilers (read 2026-12-07)
- [The hybrid networking stack (Red Hat)](https://next.redhat.com/2022/12/07/the-hybrid-networking-stack) - AF_XDP and io_uring keep the kernel's driver and sharing; from a search, secondary (read 2026-12-07)
- [The Redox Book: Hardware Support](https://doc.redox-os.org/book/hardware-support.html) - read 2026-12-02: ARM 64-bit supported with limitations; hardware list is ACPI, PCI, USB, AHCI, NVMe, Intel and Realtek devices.
- [Redox OS August 2026 (Phoronix)](https://www.phoronix.com/news/Redox-OS-August-2026) - 2026 progress: rustc and Cargo self-hosted, an io_uring-like API; from a search result, redox-os.org refused the fetch (read 2026-12-07)
- [RFC 2396: target_feature 1.1](https://rust-lang.github.io/rfcs/2396-target-feature-1.1.html) - safe #[target_feature] functions, callable without unsafe from functions with the same features (read 2026-12-07)
- [RFC 2725: target feature runtime (open PR)](https://github.com/rust-lang/rfcs/pull/2725) - detection in core with a pluggable runtime; still open (read 2026-12-07)
- [RFC 3525: struct target features (open PR)](https://github.com/rust-lang/rfcs/pull/3525) - multiversioning work in the language; open, last updated 2026-10-02 (read 2026-12-07)
- [rust: conclude the Rust experiment (LKML, 2025-12-12)](https://lkml.iu.edu/hypermail/linux/kernel/2512.1/06411.html) - Rust in the kernel no longer an experiment; from search results (read 2026-12-07)
- [Show HN: Rust but Lisp (rlisp)](https://hn.svelte.dev/item/48078575) - s-expressions emitted as .rs files; reviewers found it did not build as posted (read 2026-12-07)
- [Announcing Rust 1.86.0](https://blog.rust-lang.org/2025/04/03/Rust-1.86.0/) - target_feature 1.1 stable: safe #[target_feature] functions (read 2026-12-07)
- [Rust for Linux](https://rust-for-linux.com/) - in mainline: Binder, Nova and Tyr GPU drivers, null block, PHY drivers; outside: AGX, NVMe (read 2026-12-07)
- [Rust-GPU/rust-gpu](https://github.com/Rust-GPU/rust-gpu) - Rust to SPIR-V through -Z codegen-backend; early stage (read 2026-12-07)
- [The Rust Reference: code generation attributes](https://doc.rust-lang.org/reference/attributes/codegen.html) - target_feature per function; calling it without the feature is undefined behaviour (read 2026-12-07)
- [The Rust Reference: procedural macros](https://doc.rust-lang.org/reference/procedural-macros.html) - token streams in and out, unhygienic, operators split, no types or names (read 2026-12-07)
- [rustc codegen options](https://doc.rust-lang.org/rustc/codegen-options/index.html) - -C target-cpu and target-feature apply to the whole crate (read 2026-12-07)
- [rustc-dev-guide: debugging the compiler](https://rustc-dev-guide.rust-lang.org/compiler-debugging.html) - -Z unpretty forms: expanded, hir, thir-tree, mir, stable-mir (read 2026-12-07)
- [rustc-dev-guide: rustc_driver and rustc_interface](https://rustc-dev-guide.rust-lang.org/rustc-driver/intro.html) - Callbacks after each phase through rustc_private; internal APIs always unstable (read 2026-12-07)
- [rustc: profile-guided optimization](https://doc.rust-lang.org/rustc/profile-guided-optimization.html) - -Cprofile-generate and -Cprofile-use stable (read 2026-12-07)
- [Publish first version of rustc_public on crates.io - Rust Project Goals 2026](https://goals.rust-lang.org/2026/rustc-public.html) - Read 2026-12-07: rustc_public (formerly Stable MIR) is a SemVer-minded API over MIR for tools, still imported with extern crate, no version, not on crates.io; publishing it is a 2026 goal; rustc_private breaks without notice and needs nightly
- [rustix::param](https://docs.rs/rustix/latest/rustix/param/index.html) - linux_hwcap reads AT_HWCAP and AT_HWCAP2 from the auxiliary vector (read 2026-12-07)
- [Scala 3 syntax rewriting](https://docs.scala-lang.org/scala3/guides/migration/tooling-syntax-rewriting.html) - Read 2026-12-07 (by a researcher): -rewrite with -indent / -no-indent converts a codebase between braces and indentation, two passes each way
- [Reflection and Semantics in Lisp (Smith, POPL 1984)](https://www.ics.uci.edu/~jajones/INF102-S18/readings/17_Smith84.pdf) - the reflective tower: a program reaching its own levels, each an interpreter (read 2026-12-07)
- [SPDK: about](https://spdk.io/doc/about.html) - a user-space polled lockless NVMe driver; what is given up not said there (read 2026-12-07)
- [SRFI 110: sweet-expressions (Wheeler, Gloria, 2013)](https://srfi.schemers.org/srfi-110/srfi-110.html) - additional abbreviations at the reader, nothing else (read 2026-12-07)
- [SRFI 119: wisp (Babenhauserheide, 2015)](https://srfi.schemers.org/srfi-119/srfi-119.html) - indentation read as s-expressions by a preprocessor that does not understand the code (read 2026-12-07)
- [RFC 0082: Starnix](https://fuchsia.dev/fuchsia-src/contribute/governance/rfcs/0082_starnix) - the Linux UAPI in Rust on Zircon, defined by bindgen from Linux's headers; futexes, signals, an ext4-class filesystem as costs (read 2026-12-07)
- [std::arch](https://doc.rust-lang.org/std/arch/index.html) - is_x86_feature_detected! and is_aarch64_feature_detected! stable; arm, mips, powerpc experimental (read 2026-12-07)
- [std::simd](https://doc.rust-lang.org/std/simd/index.html) - portable SIMD, nightly only (#86656) (read 2026-12-07)
- [subsecond (Dioxus)](https://docs.rs/subsecond) - recompiles changed functions into a patch library and swaps a jump table in the running process; a changed struct layout crashes it (read 2026-12-07)
- [syn](https://docs.rs/syn) - a parallel syntax tree, parsed and printed (read 2026-12-07)
- [The Theseus OS Book: design](https://www.theseus-os.com/Theseus/book/design/design.html) - read 2026-12-02: a cell is one crate built to one object file; dependencies tracked per section, derived from .rela relocation entries, to facilitate live evolution and fault recovery.
- [Theseus: an Experiment in Operating System Structure and State Management](https://www.usenix.org/conference/osdi20/presentation/boos) - read 2026-12-02: abstract says structure, intralingual design and state management realize live evolution and fault recovery for core OS components.
- [Tock repository README](https://github.com/tock/tock) - read 2026-12-02: embedded OS for mutually distrustful applications on Cortex-M and RISC-V; MPU isolates apps, Rust isolates drivers; Apache-2.0 or MIT.
- [Tock TRD3: HIL design](https://book.tockos.org/trd/trd3-hil-design.html) - HILs are traits, every one virtualisable; capsules written against them (read 2026-12-07)
- [Toolchain (Wikipedia)](https://en.wikipedia.org/wiki/Toolchain) - compiler, linker, debugger: it stops at the linker (read 2026-12-07)
- [GraalVM: Truffle language implementation framework](https://www.graalvm.org/latest/graalvm-as-a-platform/language-implementation-framework/) - a language as an AST interpreter compiled by partial evaluation (read 2026-12-07)
- [The Typed Racket Guide](https://docs.racket-lang.org/ts-guide/) - deep, shallow and optional types; contracts paid at each typed-untyped boundary (read 2026-12-07)
- [unikernelLinux/ukl](https://github.com/unikernelLinux/ukl) - a small patch links one application into vmlinuz; every driver kept; EuroSys'23; quiet since 2025-08 (read 2026-12-07)
- [Unikraft: compatibility](https://unikraft.org/docs/concepts/compatibility) - 160+ Linux syscalls, a missing one ENOSYS; PIE binaries on KVM (read 2026-12-07)
- [Unikraft: concepts](https://unikraft.org/docs/concepts) - micro-libraries chosen per app by Kconfig (read 2026-12-07)
- [wasmtime Config](https://docs.wasmtime.dev/api/wasmtime/struct.Config.html) - host features detected at run time with std; a module built only when the target matches the host (read 2026-12-07)
- [wgpu RequestAdapterOptions](https://docs.rs/wgpu/latest/wgpu/struct.RequestAdapterOptionsBase.html) - force_fallback_adapter asks for a software adapter (read 2026-12-07)
- [wgpu Backends](https://docs.rs/wgpu/latest/wgpu/struct.Backends.html) - backends compiled in by features, chosen at run time; PRIMARY and SECONDARY (GL) (read 2026-12-07)

</details>

