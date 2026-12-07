<!-- Generated from data/ by tad. Do not edit by hand. -->

# Hardware Ways

<a id="theseus-os"></a>
### Theseus

Family
: system

Layer
: whole-system

Chosen at
: run

Unit
: a cell: one crate, one object file, loaded and linked into memory

Fallback
: partly

Linux
: replaces

Status
: dormant

What
: Rust OS whose cells are loaded and relinked while running, dependencies tracked per ELF section; live evolution and fault recovery

Limits
: no Linux ABI; own drivers for a few x86 PCs; last commit 2024-09

Sources
: theseus-book-design, theseus-osdi20

Checked on
: 2026-12-07


<a id="hubris-os"></a>
### Hubris

Family
: system

Layer
: whole-system

Chosen at
: build-of-whole

Unit
: a task, driver tasks included, named in app.toml

Fallback
: no

Linux
: replaces

Status
: active

What
: Oxide's microcontroller OS: one app.toml fixes tasks, drivers, priorities and memory, and one build makes the whole image

Limits
: STM32 and LPC55 only; nothing created at run time; no Linux ABI

Sources
: hubris-repo

Checked on
: 2026-12-07


<a id="asterinas-os"></a>
### Asterinas

Family
: system

Layer
: whole-system

Chosen at
: build-of-whole

Unit
: a kernel service in safe Rust over the small unsafe OSTD

Fallback
: partly

Linux
: runs-its-programs

Status
: active

What
: Rust framekernel with 240+ Linux syscalls, LMbench near 1.08x Linux, unsafe code held in OSTD (about 14% of the code); an experimental NixOS on it

Limits
: drivers: virtio, a USB controller and HID, DRM since 0.19; evaluated in QEMU; x86-64 VMs its 2026 target

Sources
: asterinas-repo, asterinas-atc25

Checked on
: 2026-12-07


<a id="moss-kernel"></a>
### moss

Family
: system

Layer
: whole-system

Chosen at
: build-of-whole

Unit
: a syscall as an async Rust function

Fallback
: no

Linux
: runs-its-programs

Status
: active

What
: Rust AArch64 kernel with 109 Linux syscalls that runs an Arch Linux ARM userspace; the compiler refuses a spinlock held across a sleep

Limits
: AArch64 only; production hardening a stated non-goal

Sources
: moss-repo

Checked on
: 2026-12-07


<a id="redox-os"></a>
### Redox

Family
: system

Layer
: whole-system

Chosen at
: build-of-whole

Unit
: a recipe: one program or driver daemon built from source

Fallback
: no

Linux
: replaces

Status
: active

What
: Rust microkernel, drivers as user-space daemons, relibc as its C library; rustc and Cargo self-hosted in 2026

Limits
: no Linux binaries; few drivers

Sources
: redox-phoronix-2026-08, redox-book-hardware

Checked on
: 2026-12-07


<a id="tock-os"></a>
### Tock

Family
: system

Layer
: whole-system

Chosen at
: build-of-whole

Unit
: a capsule: a driver isolated by Rust's types, chosen in the board's main.rs

Fallback
: no

Linux
: replaces

Status
: active

What
: Rust kernel for Cortex-M and RISC-V microcontrollers; each board's main.rs is its recipe of capsules

Limits
: microcontrollers only

Sources
: tock-repo

Checked on
: 2026-12-07


<a id="hermit-unikernel"></a>
### Hermit

Family
: system

Layer
: whole-system

Chosen at
: build-of-whole

Unit
: a cargo feature of the hermit crate (virtio-net, ...)

Fallback
: no

Linux
: replaces

Status
: active

What
: Rust unikernel linked into the application as a crate; cargo features choose its parts

Limits
: virtio devices only, under a hypervisor; no Linux ABI

Sources
: hermit-repo

Checked on
: 2026-12-07


<a id="rust-for-linux"></a>
### Rust for Linux

Family
: system

Layer
: kernel

Chosen at
: build-of-whole

Unit
: a driver in Rust, chosen by Kconfig

Fallback
: no

Linux
: inside

Status
: active

What
: Rust drivers inside mainline: Binder, the Nova and Tyr GPU drivers, null block, PHY drivers; the experiment declared over in 2025-12

Limits
: drivers only; the kernel's C core stays

Sources
: rust-for-linux-site, rfl-experiment-concluded

Checked on
: 2026-12-07


<a id="mirageos-libos"></a>
### MirageOS

Family
: system

Layer
: whole-system

Chosen at
: build-of-whole

Unit
: a device module, chosen for a target by a functor in config.ml

Fallback
: yes

Linux
: beside

Status
: active

What
: OCaml: one typed config.ml rendered per target - a Linux process (unix) or a bare hypervisor guest (hvt, xen) - linking only the libraries used

Limits
: OCaml; a hypervisor stands in for drivers

Sources
: mirage-hello, mirage-overview

Checked on
: 2026-12-07


<a id="unikraft-libos"></a>
### Unikraft

Family
: system

Layer
: whole-system

Chosen at
: build-of-whole

Unit
: a micro-library chosen by Kconfig, scheduler and allocator included

Fallback
: partly

Linux
: runs-its-programs

Status
: active

What
: C unikernel built per application from Kconfig; a Linux ABI layer of 160+ syscalls runs PIE binaries, a missing call returning ENOSYS

Limits
: KVM guests on x86-64; AArch64 in progress

Sources
: unikraft-concepts, unikraft-compat

Checked on
: 2026-12-07


<a id="ukl-linux"></a>
### Unikernel Linux (UKL)

Family
: system

Layer
: kernel

Chosen at
: build-of-whole

Unit
: the application, linked into vmlinuz

Fallback
: no

Linux
: inside

Status
: dormant

What
: a 1250-line patch to Linux and glibc that links one application into the kernel to run in kernel mode, keeping every driver; Redis up to 26% faster

Limits
: built against Linux 6.3; quiet since 2025-08

Sources
: ukl-repo

Checked on
: 2026-12-07


<a id="lkl-library"></a>
### Linux Kernel Library (LKL)

Family
: system

Layer
: program

Chosen at
: build-of-whole

Unit
: Linux itself, as a library linked into a program

Fallback
: no

Linux
: on

Status
: active

What
: Linux built as an arch port to be linked into programs: its filesystems or network stack used from user space

Limits
: never merged upstream

Sources
: lkl-repo

Checked on
: 2026-12-07


<a id="gvisor-sentry"></a>
### gVisor

Family
: system

Layer
: beside-kernel

Chosen at
: run

Unit
: a syscall implemented by the Sentry, a kernel in user space

Fallback
: partly

Linux
: runs-its-programs

Status
: active

What
: a Go application kernel in user space that serves Linux programs' syscalls itself, files through a separate Gofer

Limits
: lower compatibility and higher cost per syscall, its own words; still on its host kernel

Sources
: gvisor-docs, gvisor-platforms

Checked on
: 2026-12-07


<a id="starnix-fuchsia"></a>
### Starnix

Family
: system

Layer
: whole-system

Chosen at
: run

Unit
: a Linux syscall implemented in Rust on Zircon

Fallback
: partly

Linux
: runs-its-programs

Status
: active

What
: Fuchsia's Rust runner of the Linux UAPI, its syscall definitions generated by bindgen from Linux's headers

Limits
: futexes, async signals and an ext4-class filesystem named as costs - the WSL1 lesson

Sources
: starnix-rfc

Checked on
: 2026-12-07


<a id="demikernel-libos"></a>
### Demikernel

Family
: bypass

Layer
: beside-kernel

Chosen at
: build-of-whole

Unit
: a backend behind one queue API: catnap (POSIX), catnip (DPDK), catpowder (XDP)

Fallback
: yes

Linux
: beside

Status
: research

What
: Rust library OS: one API over kernel-bypass network backends, with POSIX sockets as the fallback - ports and adapters over network hardware

Limits
: a prototype, its own word; last release 2024

Sources
: demikernel-repo

Checked on
: 2026-12-07


<a id="junction-libos"></a>
### Junction

Family
: bypass

Layer
: beside-kernel

Chosen at
: run

Unit
: a library OS instance per container on Caladan's iokernel

Fallback
: no

Linux
: runs-its-programs

Status
: research

What
: runs unmodified Linux binaries with the host Linux only handing out cores and memory; 19-62x more instances than other bypass systems

Limits
: ConnectX-5 or newer NICs, Linux 6.2+

Sources
: junction-repo, junction-nsdi24

Checked on
: 2026-12-07


<a id="dpdk-vfio"></a>
### DPDK and SPDK over VFIO

Family
: bypass

Layer
: beside-kernel

Chosen at
: run

Unit
: a poll-mode driver in user space for one device family

Fallback
: no

Linux
: beside

Status
: active

What
: a NIC or NVMe drive given to one program, polled with no kernel on the path

Limits
: the bound device is gone from Linux and its other programs; a second driver per device family; VFIO needs an IOMMU

Sources
: dpdk-linux-drivers, spdk-about

Checked on
: 2026-12-07


<a id="af-xdp-io-uring"></a>
### AF_XDP and io_uring

Family
: bypass

Layer
: kernel

Chosen at
: run

Unit
: a fast path inside the kernel's own driver

Fallback
: yes

Linux
: on

Status
: active

What
: most of the bypass gain while the kernel keeps the driver and the device stays shared with ordinary sockets

Limits
: zero-copy depends on the driver

Sources
: redhat-hybrid-stack, dpdk-af-xdp

Checked on
: 2026-12-07


<a id="cachyos-levels"></a>
### CachyOS x86-64-v3 repositories

Family
: distro

Layer
: distro

Chosen at
: build-of-whole

Unit
: a package built for one x86-64 level

Fallback
: yes

Linux
: on

Status
: active

What
: the distro builds its packages per CPU level and the installer picks the repositories; here 1134 of 1821 installed names are offered at v3

Limits
: a level is coarse: v3 has no sha_ni or aes, v4 all of AVX-512

Checked on
: 2026-12-07


<a id="rust-target-feature"></a>
### #[target_feature] and -C target-cpu

Family
: rust-mechanism

Layer
: toolchain

Chosen at
: compile

Unit
: a function with features enabled, or the whole crate graph for a CPU or an x86-64 level

Fallback
: no

Linux
: any

Status
: stable

What
: turns instruction-set extensions on for one function or the whole build; safe #[target_feature] functions since 1.86; -C target-cpu=x86-64-v3 or native

Limits
: running it on a CPU without the feature is undefined behaviour; the prebuilt std stays at baseline (3 features here against 28 native) unless -Zbuild-std, nightly

Sources
: rust-ref-codegen, rust-1-86, rfc-2396, rustc-codegen-options

Checked on
: 2026-12-07


<a id="rust-cfg-features"></a>
### cfg and Cargo features

Family
: rust-mechanism

Layer
: toolchain

Chosen at
: compile

Unit
: a crate or module compiled in by a feature or a cfg

Fallback
: no

Linux
: any

Status
: stable

What
: code chosen by target, enabled features and Cargo features; embassy-stm32 has 1712 chip features, one picked

Limits
: features are additive and global to the crate graph; nothing checks them against the hardware

Sources
: cargo-config, embassy-repo

Checked on
: 2026-12-07


<a id="rust-build-rs-proc-macro"></a>
### build.rs and proc macros

Family
: rust-mechanism

Layer
: toolchain

Chosen at
: compile

Unit
: code generated before or during compilation

Fallback
: partly

Linux
: any

Status
: stable

What
: Rust's code that writes code: build.rs probes and generates (autocfg probes the compiler), proc macros rewrite token streams (multiversion and dynasm! are proc macros)

Limits
: probes the build host, not the machine it will run on; nothing standard asks the CPU

Sources
: autocfg-docs, cargo-config

Checked on
: 2026-12-07


<a id="rust-runtime-detect"></a>
### is_x86_feature_detected! and std::arch

Family
: rust-mechanism

Layer
: program

Chosen at
: run

Unit
: a branch or a function pointer per capability

Fallback
: yes

Linux
: any

Status
: stable

What
: asks the CPU through cpuid (on ARM, the kernel's auxv HWCAP) at run time; here an AVX2 sum is chosen and runs 16.8x the scalar one

Limits
: needs std; detection in core is RFC 2725, still open; each crate asks on its own

Sources
: std-arch, rfc-2725

Checked on
: 2026-12-07


<a id="multiversion-crate"></a>
### multiversion crate

Family
: rust-mechanism

Layer
: program

Chosen at
: run

Unit
: one clone of a function per target, behind a dispatcher

Fallback
: yes

Linux
: any

Status
: crate

What
: #[multiversion(targets(...))] clones a function per target and dispatches once through an atomic pointer; the dispatcher vanishes when the features are on at compile time

Limits
: no self or impl Trait; target_clones in the language (RFC 3525) still open

Sources
: multiversion-docs, rfc-3525

Checked on
: 2026-12-07


<a id="pulp-cpufeatures"></a>
### pulp, cpufeatures, memchr's own dispatch

Family
: rust-mechanism

Layer
: program

Chosen at
: run

Unit
: a typed token proving the CPU has a level (pulp's V3::try_new), or a cached probe

Fallback
: yes

Linux
: any

Status
: crate

What
: write once over a Simd trait and dispatch per CPU (pulp); RustCrypto's sha2 and aes ask through cpufeatures; memchr swaps an atomic pointer from detect to AVX2, SSE2 or generic

Limits
: each crate keeps its own probe and its own list; none says what it chose or why

Sources
: pulp-docs, cpufeatures-docs, memchr-repo

Checked on
: 2026-12-07


<a id="portable-simd"></a>
### std::simd (portable SIMD)

Family
: rust-mechanism

Layer
: toolchain

Chosen at
: compile

Unit
: vector types lowered to whatever the enabled features give

Fallback
: yes

Linux
: any

Status
: nightly

What
: one vector code for every architecture, the compiler choosing instructions from the enabled features

Limits
: nightly only (portable_simd, #86656); chooses at compile time only

Sources
: std-simd

Checked on
: 2026-12-07


<a id="glibc-hwcaps"></a>
### glibc-hwcaps and ifunc

Family
: rust-mechanism

Layer
: link-load

Chosen at
: load

Unit
: a whole shared library per x86-64 level, or an ifunc resolver per function

Fallback
: yes

Linux
: on

Status
: stable

What
: ld.so searches glibc-hwcaps/x86-64-v4, v3, v2, then the plain directory; here v3 and v2 are searched; a Rust cdylib built per level can sit there

Limits
: executables not covered; Rust has no ifunc attribute

Sources
: ld-so-man

Checked on
: 2026-12-07


<a id="cranelift-jit"></a>
### Cranelift and dynasm at run time

Family
: rust-mechanism

Layer
: program

Chosen at
: run

Unit
: machine code generated on the running machine

Fallback
: yes

Linux
: any

Status
: crate

What
: cranelift-native sets an ISA for the host; wasmtime detects the host's features the same way; dynasm-rs checks assembly at compile time and emits it at run time

Limits
: a second compiler to carry; W^X and JIT policy on phones; startup time

Sources
: cranelift-native-docs, wasmtime-config, dynasm-repo

Checked on
: 2026-12-07


<a id="pgo-bolt"></a>
### PGO and BOLT

Family
: rust-mechanism

Layer
: toolchain

Chosen at
: compile

Unit
: a build shaped by a profile of a workload

Fallback
: yes

Linux
: any

Status
: stable

What
: -Cprofile-generate and -Cprofile-use stable; cargo-pgo runs instrument, gather, optimise; BOLT experimental

Limits
: profiles are of workloads, not machines; whether they carry across CPUs is not known yet

Sources
: cargo-pgo-repo

Checked on
: 2026-12-07


<a id="embedded-hal-port"></a>
### embedded-hal 1.0

Family
: rust-port

Layer
: program

Chosen at
: compile

Unit
: a chip's HAL implementing the traits (embassy-stm32 and others)

Fallback
: no

Linux
: any

Status
: stable

What
: hardware ports as traits - delay, digital, i2c, pwm, spi; drivers written once against them, the chip chosen at compile time

Limits
: microcontroller peripherals; no fallback when a chip lacks one

Sources
: embedded-hal-docs, embassy-repo

Checked on
: 2026-12-07


<a id="wgpu-port"></a>
### wgpu

Family
: rust-port

Layer
: program

Chosen at
: run

Unit
: a backend: Vulkan, Metal, DX12, GL, WebGPU, or a software adapter

Fallback
: yes

Linux
: any

Status
: crate

What
: one GPU API; backends compiled in by features, the adapter picked at run time, GL as the secondary and a software adapter on request; Features, Limits and Downlevel say what the adapter can

Limits
: its port list is its own, not askable by another tool

Sources
: wgpu-backends, wgpu-adapter-options

Checked on
: 2026-12-07


<a id="tock-hil-port"></a>
### Tock HILs

Family
: rust-port

Layer
: program

Chosen at
: compile

Unit
: a chip's implementation of a HIL trait, used by capsules

Fallback
: partly

Linux
: any

Status
: active

What
: hardware interfaces as traits, every one virtualisable, split-phase calls; capsules written against them, not a chip

Limits
: inside Tock only

Sources
: tock-trd3

Checked on
: 2026-12-07


<a id="rust-gpu-backend"></a>
### rust-gpu

Family
: rust-mechanism

Layer
: toolchain

Chosen at
: compile

Unit
: Rust compiled to SPIR-V by a codegen backend

Fallback
: no

Linux
: any

Status
: research

What
: Rust for the GPU through -Z codegen-backend: the same language on another processor

Limits
: early stage, latest main only

Sources
: rust-gpu-repo

Checked on
: 2026-12-07
