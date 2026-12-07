<!-- Generated from data/ by tad. Do not edit by hand. -->

# Candidates

<a id="genode-sculpt"></a>
### Genode and Sculpt OS

Family
: capability-os

Types
: component tree with parent-routed sessions; system configuration as one tree (XML until 26.11, now HID format)

Kernel
: base-hw, NOVA, seL4, Fiasco.OC, Linux; drivers via DDE-Linux

Phone fit
: PinePhone (Allwinner A64): calls, mobile data, browser, camera, Wi-Fi in 2023 image; Sculpt 25.10 PinePhone issue closed 2025-11-21; no Qualcomm seen

Licence
: AGPLv3 or commercial

Governance
: Genode Labs

Activity
: release 26.11, 2026-11 (seen 2026-12-02)

Cost
: own driver ports per SoC; C++; not Rust

Stance
: learn

Why
: only component system verified on a real ARM64 phone; method of reusing Linux drivers is instructive; porting to Qualcomm would duplicate mainline work

Sources
: genode-release-index, genode-26-11, genodians-mobile-sculpt, genode-issue-5714, genode-licenses

Checked on
: 2026-12-02

Boundary
: own-kernel

Declares
: each component asks for sessions by service name; its parent routes every session to a provider in the deploy configuration

Swap
: restart

Broke
: Local only; shared memory is a quota-bounded session resource (genode-core-26-05)

Passes
: shared

Contract
: language-types

Transport
: none


<a id="sel4-microkit"></a>
### seL4 with Microkit / CAmkES

Family
: capability-os

Types
: static system description (XML): protection domains, memory regions, channels, scheduling domains

Kernel
: seL4 microkernel; AArch64 boards i.MX8, Odroid, Raspberry Pi 4/5, Rockchip, STM32MP2, ZCU102

Phone fit
: no Qualcomm and no phone in the lists read

Licence
: kernel GPLv2; user code any licence

Governance
: seL4 Foundation: Governing Board and Technical Steering Committee

Activity
: Microkit 2.4.0; repo pushed 2026-11-27 (seen 2026-12-02)

Cost
: every driver written anew

Stance
: learn

Why
: clear example of the system description as single source of truth

Sources
: sel4-hardware, microkit-manual, microkit-releases, sel4-licence, sel4-foundation

Checked on
: 2026-12-02

Broke
: Payload layout untyped; shared memory plus notifications set up once from a system description is the fast and the simple path (lionsos)

Passes
: shared

Contract
: none

Transport
: none


<a id="fuchsia"></a>
### Fuchsia component framework and FIDL

Family
: component-model

Types
: component manifests with typed capabilities routed by use/offer/expose along an instance tree; FIDL typed IPC with generated bindings incl. Rust

Kernel
: Zircon; Amlogic ARM boards and Intel NUC listed

Phone fit
: no Qualcomm and no phone in the hardware page read

Governance
: Google; Fuchsia Eng Council approves RFCs

Activity
: F31 newest release listed, date not shown (seen 2026-12-02)

Cost
: own kernel and driver framework; single-vendor direction

Stance
: learn

Why
: best documented vocabulary for manifests, capability routing and typed IPC

Sources
: fuchsia-components, fuchsia-capabilities, fuchsia-fidl, fuchsia-hardware, fuchsia-governance, fuchsia-release-notes

Checked on
: 2026-12-02

Boundary
: own-kernel

Declares
: a component manifest (CML): use, offer, expose of typed capabilities - protocols, directories, services - routed by the parent along the instance tree

Swap
: test-only

Broke
: Overnet proxied channels over QUIC but could not carry VMOs; errors collapsed to PEER_CLOSED; replaced by FDomain, an explicit remote endpoint with rich errors (fuchsia-fdomain)

Passes
: handle

Contract
: idl

Transport
: os-plug


<a id="theseus"></a>
### Theseus OS

Family
: language-os

Types
: cells (one Rust crate per object file) with per-section dependency metadata derived from ELF relocations; goal of runtime replacement of any component

Kernel
: own; x86_64, aarch64 in progress

Phone fit
: none seen

Licence
: MIT

Activity
: last push 2024-09-22 (seen 2026-12-02)

Cost
: research system; quiet since 2024

Stance
: learn

Why
: relocation-derived dependency graph is a concrete, reusable idea for our Rust binaries

Sources
: theseus-book-design, theseus-book-intro, theseus-osdi20, theseus-repo, gh-api

Checked on
: 2026-12-02


<a id="redleaf"></a>
### RedLeaf

Family
: language-os

Types
: language-based isolation domains without hardware address spaces; dynamic load and clean termination

Kernel
: own, Rust

Phone fit
: none seen

Activity
: last push 2022-05-09 (seen 2026-12-02)

Cost
: research prototype, inactive

Stance
: learn

Why
: fault isolation by language; RRef details not verified today

Sources
: redleaf-osdi20, gh-api

Checked on
: 2026-12-02


<a id="tock"></a>
### Tock

Family
: language-os

Types
: Rust type system isolates kernel drivers; MPU isolates applications

Kernel
: own; Cortex-M and RISC-V microcontrollers

Phone fit
: microcontroller class only

Licence
: Apache-2.0 or MIT

Activity
: pushed 2026-12-01 (seen 2026-12-02)

Cost
: not applicable to application processors

Stance
: learn

Why
: active Rust kernel; has an OpenTitan board port

Sources
: tock-repo, tock-opentitan-board, gh-api

Checked on
: 2026-12-02


<a id="hubris"></a>
### Hubris (Oxide)

Family
: system-model

Types
: app.toml declares every task, priority, memory region and interrupt binding; no runtime task creation; static IPC mask

Kernel
: own; 32-bit ARM M-profile, RISC-V TBD

Phone fit
: microcontroller class only

Licence
: MPL-2.0

Governance
: Oxide Computer Company

Activity
: pushed 2026-12-02 (seen 2026-12-02)

Cost
: kernel itself not usable on phone SoCs

Stance
: learn

Why
: closest Rust example of a whole system known at build time; the declaration idea transfers to a phone image

Sources
: hubris-reference, gh-api

Checked on
: 2026-12-02


<a id="redox"></a>
### Redox OS

Family
: namespace-os

Types
: scheme-rooted paths as one naming and interface for resources; namespace and cwd moving to capabilities

Kernel
: own Rust microkernel; x86_64 main, ARM64 with limitations

Phone fit
: none seen; PC-class hardware list

Licence
: MIT

Activity
: news 2026-11-08; monthly reports to 2026-10 (seen 2026-12-02)

Cost
: no phone drivers; content behind schemes not shown as typed

Stance
: learn

Why
: active Rust OS, but nothing for msm8998 or sm7150 today

Sources
: redox-news, redox-oct-2026, redox-book-schemes, redox-book-hardware, gh-api

Checked on
: 2026-12-02

Broke
: 'Everything is a URL' only names a scheme; each scheme interprets its own paths - no common shape (redox-everything-url)

Passes
: stream

Contract
: none

Transport
: none


<a id="singularity-midori"></a>
### Singularity and Midori

Family
: language-os

Types
: software-isolated processes, contract-based channels, manifest-based programs; Midori: strongly typed async interfaces with generated stubs

Kernel
: own, Microsoft research

Phone fit
: none

Licence
: proprietary (Midori)

Governance
: Microsoft

Activity
: ended; blog series 2015-2016 (seen 2026-12-02)

Cost
: no code to adopt

Stance
: learn

Why
: typed IPC design; Duffy states one production workload served Bing speech recognition traffic

Sources
: singularity-2007, duffy-async, duffy-15-years, duffy-error-model, duffy-midori-intro

Checked on
: 2026-12-02

Broke
: Zero-copy channels safe only with a verified safe language end to end; never reached a network; Midori went 'asynchronous everything' (singularity-channels)

Passes
: shared

Contract
: language-types

Transport
: none


<a id="oberon-a2"></a>
### Oberon / A2

Family
: language-os

Types
: not verified on 2026-12-02

Activity
: Project Oberon 2013 edition index read only (seen 2026-12-02)

Stance
: unknown

Why
: no descriptive primary text read today

Sources
: project-oberon

Checked on
: 2026-12-02


<a id="mirageos"></a>
### MirageOS

Family
: system-model

Types
: config.ml: unikernel as a functor over typed devices, checked at configure time, main.ml generated; Irmin as a Git-like store

Kernel
: library OS on unix, hvt, spt, virtio, muen targets

Phone fit
: arm64 not mentioned in pages read

Licence
: ISC

Activity
: mirage pushed 2026-11-01, irmin 2026-11-25 (seen 2026-12-02)

Cost
: OCaml; unikernel scope, not a device OS

Stance
: learn

Why
: typed configuration that generates the system

Sources
: mirage-hello, mirage-overview, gh-api

Checked on
: 2026-12-02


<a id="barrelfish-skb"></a>
### Barrelfish System Knowledge Base

Family
: fact-database

Types
: hardware and system facts in ECLiPSe Prolog with constraints; PCI, resource and interrupt configuration as queries; Sockeye decoding nets compiled to facts

Kernel
: Barrelfish research OS

Phone fit
: none

Licence
: MIT

Governance
: ETH Zurich Systems Group

Activity
: project no longer active; last release 2020-03-23 (seen 2026-12-02)

Cost
: ended; idea only

Stance
: learn

Why
: nearest precedent for an OS that asks a fact base about its own hardware

Sources
: barrelfish-home, barrelfish-asplos11, barrelfish-sockeye, gh-api

Checked on
: 2026-12-02


<a id="dbos"></a>
### DBOS

Family
: fact-database

Types
: research claim: all OS state as relational tables, services as queries; today: durable workflow library

Kernel
: prototype in user code on Linux over VoltDB

Phone fit
: none

Licence
: MIT (library)

Governance
: DBOS, Inc.

Activity
: library pushed 2026-12-01; research repo apiary 2023-10-13 (seen 2026-12-02)

Cost
: the OS was not built; product is a library

Stance
: learn

Why
: states our claim plainly; what exists does not implement it at OS level

Sources
: dbos-vldb22, dbos-docs, gh-api

Checked on
: 2026-12-02


<a id="plan9-9front"></a>
### Plan 9 / 9front

Family
: namespace-os

Types
: per-process namespaces of file trees over 9P; content is bytes with per-file conventions, no type system

Kernel
: Plan 9

Activity
: 9front pages could not be opened (seen 2026-12-02)

Cost
: untyped by its own papers

Stance
: learn

Why
: namespaces as per-program views

Sources
: plan9-names

Checked on
: 2026-12-02

Boundary
: own-kernel

Declares
: nothing: the parent or the profile builds the namespace with bind and mount

Swap
: live

Broke
: 9P moves bytes, never maps memory; file formats are each service's convention; dropped links needed aan(8); on slow links users ran their work on the CPU server (plan9-net, plan9-aan)

Passes
: stream

Contract
: none

Transport
: os-plug

Cli
: beside


<a id="inferno"></a>
### Inferno (Styx, Limbo)

Family
: namespace-os

Types
: Styx file protocol for all resources; Limbo typed channels (chan of T)

Kernel
: Inferno

Stance
: learn

Why
: pairs untyped file naming with typed channels inside the language

Sources
: inferno-styx, inferno-limbo

Checked on
: 2026-12-02


<a id="ibm-i"></a>
### IBM i

Family
: single-level-store

Types
: objects with a fixed type that decides allowed operations; single-level store; integrated Db2 (secondary source)

Kernel
: SLIC on IBM Power

Phone fit
: none

Licence
: proprietary

Governance
: IBM

Activity
: 7.6 released 2025-04-18 per secondary source (seen 2026-12-02)

Cost
: closed, single vendor hardware

Stance
: learn

Why
: longest-lived typed-object OS; primary documentation not read today

Sources
: wikipedia-ibm-i

Checked on
: 2026-12-02


<a id="phantom"></a>
### Phantom OS

Family
: single-level-store

Types
: persistent environment where programs survive reboot

Kernel
: own; IA32 most complete, ARM unstable

Phone fit
: none

Licence
: LGPL-3.0

Activity
: last push 2024-12-01 (seen 2026-12-02)

Cost
: incomplete ports

Stance
: leave

Why
: little to take beyond the persistence idea

Sources
: phantom-readme, gh-api

Checked on
: 2026-12-02


<a id="twizzler"></a>
### Twizzler

Family
: single-level-store

Types
: persistent objects with invariant pointers in a global object space

Kernel
: own, pure Rust

Licence
: BSD-3-Clause

Governance
: research group (Bittman, Alvaro, Miller)

Activity
: pushed 2026-11-12 (seen 2026-12-02)

Cost
: research; not production ready by its own README

Stance
: learn

Why
: active Rust system where data, not the process, is primary

Sources
: twizzler-about, twizzler-readme, gh-api

Checked on
: 2026-12-02

Broke
: Location-independent object references; distribution left as future work, 'a rendezvous problem' (twizzler-atc20)

Passes
: shared

Contract
: none

Transport
: none


<a id="eros-capros"></a>
### EROS / CapROS / KeyKOS

Family
: capability-os

Types
: object capabilities (repository description only)

Kernel
: CapROS on IA-32 and ARM9

Phone fit
: none

Activity
: CapROS last push 2022-07-25 (seen 2026-12-02)

Cost
: inactive

Stance
: learn

Why
: papers not read today

Sources
: gh-api

Checked on
: 2026-12-02


<a id="pharo-squeak"></a>
### Pharo / Squeak images

Family
: image-system

Types
: everything is an object, reflective

Kernel
: VM on a host OS

Licence
: MIT (Pharo)

Governance
: Pharo consortium, association, six-member board

Activity
: pushed 2026-12-02 (seen 2026-12-02)

Cost
: lives above an OS, not as one

Stance
: learn

Why
: a live, inspectable object world; Squeak not read

Sources
: pharo-about, gh-api

Checked on
: 2026-12-02

Cli
: none


<a id="genera-mezzano"></a>
### Lisp machines (Genera) and Mezzano

Family
: image-system

Types
: OS written in Common Lisp (Mezzano); Genera not read

Kernel
: Mezzano own; x86-64, AArch64 on some hardware

Phone fit
: none

Licence
: MIT (Mezzano)

Activity
: Mezzano pushed 2026-11-23 (seen 2026-12-02)

Cost
: hardware support needs digging into the code

Stance
: learn

Why
: one-language system; Genera not verified

Sources
: mezzano-readme, gh-api

Checked on
: 2026-12-02

Cli
: rendered


<a id="urbit-arvo"></a>
### Urbit Arvo

Family
: other

Types
: state as a pure function of the event log; typed Hoon kernel; typed transactional pokes

Kernel
: runs as a VM on macOS or Linux

Licence
: MIT

Activity
: pushed 2026-12-01 (seen 2026-12-02)

Cost
: own language stack; not a hardware OS

Stance
: learn

Why
: event log as the single source of state

Sources
: urbit-arvo, gh-api

Checked on
: 2026-12-02


<a id="arcan"></a>
### Arcan

Family
: other

Types
: one IPC system (SHMIF) between engine and clients; A12 network protocol

Activity
: 0.7.1 dated 2025-12-27; pushed 2026-07-29 (seen 2026-12-02)

Cost
: scope is display and desktop

Stance
: learn

Why
: aims at a networked overlay OS, not typed system state

Sources
: arcan-about, gh-api

Checked on
: 2026-12-02


<a id="spritely-goblins"></a>
### Spritely Goblins

Family
: capability-os

Types
: distributed objects with local transactions, persistence and upgrade

Kernel
: library on Guile and Racket

Governance
: Spritely Institute

Activity
: version 0.18.0 (seen 2026-12-02)

Cost
: Scheme stack

Stance
: learn

Why
: object-capability programming model, not an OS

Sources
: goblins

Checked on
: 2026-12-02


<a id="openharmony"></a>
### OpenHarmony

Family
: component-model

Types
: DSoftBus and distributed data management across devices

Kernel
: Linux or LiteOS

Governance
: OpenAtom Foundation

Activity
: docs mirror pushed 2026-08-22 (seen 2026-12-02)

Cost
: large vendor stack

Stance
: leave

Why
: distributed bus, not typed whole-system state

Sources
: openharmony-overview, gh-api

Checked on
: 2026-12-02


<a id="nanos-unikraft"></a>
### Nanos and Unikraft

Family
: other

Types
: not verified on 2026-12-02

Kernel
: unikernels for virtualized environments

Phone fit
: none

Licence
: Apache-2.0 (Nanos)

Activity
: both pushed 2026-12-02 (seen 2026-12-02)

Cost
: cloud scope

Stance
: leave

Why
: no typed whole-system aim in what was read

Sources
: gh-api

Checked on
: 2026-12-02


<a id="nix-store"></a>
### Nix (store and derivations)

Family
: store-and-build

Types
: store paths and derivations as a reference DAG; nix derivation show gives JSON; nix why-depends gives reference paths

Kernel
: Linux (any)

Phone fit
: aarch64 capable; phone use only through Mobile NixOS

Licence
: LGPL-2.1

Activity
: tag 2.36.0, repository pushed 2026-12-02 (seen 2026-12-02)

Cost
: builders are bash; new CLI, flakes and content-addressed derivations still experimental

Stance
: learn

Why
: clear model of a queryable build and reference graph, but adopting it replaces apk and deb underneath osfact

Sources
: nix-derivation-show, nix-why-depends, nix-experimental, gh-repo-metadata

Checked on
: 2026-12-02


<a id="nixos-modules"></a>
### NixOS module system and modular services

Family
: system-model

Types
: declared options with types, merged definitions, nixos-option; system.services.<name> with portable process.argv plus a systemd-specific module

Kernel
: Linux

Phone fit
: via Mobile NixOS only

Licence
: MIT

Activity
: NixOS manual 26.05; nixpkgs pushed 2026-12-02 (seen 2026-12-02)

Cost
: activation is a bash script built from string snippets; modular services marked in development with significant changes expected

Stance
: learn

Why
: the only typed init-neutral service core found; matches osfact's init adapter

Sources
: nixos-manual, nixos-modular-services, nixpkgs-service-readme, nixos-activation

Checked on
: 2026-12-02

Runtime
: Nix

With rust
: beside

Purpose
: configuration-and-os

Maturity
: production

Home
: https://github.com/NixOS/nixpkgs

Satisfied by
: own-store


<a id="mobile-nixos"></a>
### Mobile NixOS

Family
: system-model

Types
: NixOS options per device

Kernel
: Linux, mainline or vendor per device

Phone fit
: 12 device directories; Qualcomm sdm845, sc7180, msm8953 (broken); no msm8998 or sm7150

Licence
: MIT

Activity
: last commit 2026-11-15 (seen 2026-12-02)

Cost
: a port per device; expected to build only against nixpkgs unstable

Stance
: leave

Why
: our SoCs are not covered and it presupposes Nix

Sources
: mobile-nixos-devices, gh-repo-metadata

Checked on
: 2026-12-02


<a id="nix-non-systemd-variants"></a>
### finix, NixNG, sixos, not-os

Family
: system-model

Types
: NixOS-style typed options rendered for finit, runit or s6 instead of systemd

Kernel
: Linux

Phone fit
: none verified; NixNG runs only as containers

Licence
: finix MIT, sixos GPLv3, not-os MIT, NixNG null

Governance
: small community or single-author projects

Activity
: finix commit 2026-11-29; sixos updated 2026-10-28; NixNG commit 2026-08-01; not-os commit 2026-07-06 (seen 2026-12-02)

Cost
: experimental; each defines its own service option set

Stance
: learn

Why
: shows one module tree rendered for several inits

Sources
: finix-readme, nixng-readme, sixos-repo, gh-repo-metadata

Checked on
: 2026-12-02


<a id="guix-system"></a>
### GNU Guix and Guix System

Family
: system-model

Types
: operating-system declaration; service types connected by extensions into a DAG; G-expressions stage build code; extension-graph and shepherd-graph in Dot, queries in recutils

Kernel
: Linux-libre; Hurd experimental

Phone fit
: aarch64-linux supported; image types for Pine64, Pinebook Pro, Rock64, Novena; no phone or Qualcomm work found

Governance
: consensus documents (GCD 001 accepted 2025); moved to Codeberg by GCD 002

Activity
: master commit 2026-12-02; tag v1.5.0 dated 2026-01-21 (seen 2026-12-02)

Cost
: Guile only; libre-kernel policy excludes vendor firmware; little JSON output

Stance
: learn

Why
: cleanest model of one part contributing typed data to several others

Sources
: guix-manual-src, guix-gcd, guix-codeberg-api

Checked on
: 2026-12-02

Runtime
: Guile Scheme

With rust
: beside

Purpose
: configuration-and-os

Maturity
: production

Home
: https://codeberg.org/guix/guix

Satisfied by
: own-store


<a id="varlink"></a>
### systemd Varlink interfaces (io.systemd.*)

Family
: component-model

Types
: IDL-described methods and typed JSON; 52 interface definitions; introspection with varlinkctl; enums in io.systemd.Unit since 261

Kernel
: Linux with systemd

Phone fit
: any systemd image on arm64; nothing Qualcomm-specific

Licence
: systemd repository labelled GPL-2.0 on GitHub

Governance
: systemd project

Activity
: systemd v262.2 on 2026-11-05; 263 in preparation (seen 2026-12-02)

Cost
: only on systemd images; D-Bus still present beside it; unit files remain INI text

Stance
: adopt

Why
: ready typed query surface on our Debian and systemd images, usable from Rust as JSON over a socket

Sources
: systemd-varlinkctl, systemd-varlink-style, systemd-news

Checked on
: 2026-12-02

Boundary
: none

Declares
: an interface definition per service, typed methods and errors

Swap
: restart

Broke
: Same call local or over ssh: addresses, but descriptors - and so shared memory - pass on unix sockets only (varlink-push-fd)

Passes
: copy

Contract
: idl

Transport
: library

Cli
: rendered


<a id="systemd-typed-tools"></a>
### systemd analyze, udev database, sysext and confext, repart, mkosi

Family
: fact-database

Types
: systemd-analyze verify, security and dot; udevadm info --export-db --json; extension-release matching; repart.d partition declarations; mkosi summary --json

Kernel
: Linux with systemd

Phone fit
: arm64 generic

Licence
: systemd repository labelled GPL-2.0 on GitHub; mkosi null

Governance
: systemd project

Activity
: systemd v262.2 on 2026-11-05; mkosi v27.1 on 2026-09-28 (seen 2026-12-02)

Cost
: JSON output is per verb, not uniform; Exec lines and unit files are strings

Stance
: adopt

Why
: verify and the udev JSON export can replace grep-based tests on systemd images

Sources
: systemd-analyze, udevadm, systemd-sysext, repart-d, mkosi-man

Checked on
: 2026-12-02


<a id="osbuild"></a>
### osbuild

Family
: store-and-build

Types
: machine-generated JSON manifest of pipelines and stages; a schema file per stage (179 .meta.json)

Kernel
: Linux build host

Licence
: Apache-2.0

Governance
: osbuild organisation

Activity
: v197 on 2026-12-02 (seen 2026-12-02)

Cost
: Python; built-in stages need rpm, bash, qemu-img and others

Stance
: learn

Why
: the shape of a schema-checked image manifest that osfact could emit

Sources
: osbuild-readme, osbuild-dev-guide, gh-repo-metadata

Checked on
: 2026-12-02


<a id="bootc"></a>
### bootc

Family
: system-model

Types
: OS as an OCI image; bootc status as versioned YAML or JSON

Kernel
: Linux, kernel inside the image

Licence
: MIT and Apache licence files present

Governance
: CNCF Sandbox with maintainers and voting

Activity
: v1.17.5 on 2026-11-20 (seen 2026-12-02)

Cost
: systemd as pid 1 assumed; ostree or composefs storage

Stance
: leave

Why
: solves image delivery, not relating facts

Sources
: bootc-site, bootc-status-gov

Checked on
: 2026-12-02

Runtime
: Rust

Purpose
: configuration-and-os

Maturity
: stable

Users
: Fedora/RHEL image mode

Home
: https://github.com/bootc-dev/bootc

Satisfied by
: container-or-image


<a id="ostree-composefs"></a>
### ostree and composefs

Family
: store-and-build

Types
: content-addressed OS trees; composefs as EROFS metadata plus fs-verity data over overlayfs

Kernel
: Linux with overlayfs, EROFS, fs-verity

Activity
: ostree v2026.7 on 2026-11-13; composefs-rs commit 2026-12-02 (seen 2026-12-02)

Cost
: needs kernel options and a boot integration per device

Stance
: learn

Why
: reference for verified read-only roots if images go that way

Sources
: composefs-readme, gh-repo-metadata

Checked on
: 2026-12-02


<a id="dt-schema"></a>
### Devicetree bindings and dt-schema

Family
: fact-database

Types
: hardware nodes validated against JSON Schema bindings in YAML; make dt_binding_check and dtbs_check

Kernel
: Linux mainline

Phone fit
: applies directly to mainline Qualcomm work

Licence
: BSD-2-Clause

Governance
: devicetree.org with kernel DT maintainers

Activity
: tag v2026.09; pushed 2026-11-20 (seen 2026-12-02)

Cost
: Python tool; validates but does not relate hardware to userspace facts

Stance
: adopt

Why
: already required for upstreaming and is the typed base of hardware facts

Sources
: kernel-dt-schema, gh-repo-metadata

Checked on
: 2026-12-02


<a id="zephyr-devicetree"></a>
### Zephyr devicetree to generated macros

Family
: fact-database

Types
: dts plus binding YAML through edtlib to devicetree_generated.h at build time

Kernel
: Zephyr RTOS

Phone fit
: none

Licence
: Apache-2.0

Governance
: Zephyr Project

Activity
: v4.5.0 on 2026-10-28 (seen 2026-12-02)

Cost
: C macros; build-time only

Stance
: learn

Why
: shows hardware description turned into typed code a program cannot misspell

Sources
: zephyr-dts, gh-repo-metadata

Checked on
: 2026-12-02


<a id="android-vintf-aidl"></a>
### Android VINTF and AIDL HALs

Family
: component-model

Types
: manifests of provided HALs and matrices of required ones in XML; stable AIDL interfaces frozen by version

Kernel
: Android Linux

Phone fit
: every Android phone, including ours as shipped

Governance
: Google / AOSP

Activity
: documentation current (seen 2026-12-02)

Cost
: tied to Android build and binder

Stance
: learn

Why
: provided-versus-required pairing checked at build and update is a model for parts in osfact

Sources
: android-vintf, android-aidl-hals

Checked on
: 2026-12-02


<a id="nura-postmarketos"></a>
### Nura (formerly postmarketOS): pmaports, deviceinfo, pmbootstrap

Family
: system-model

Types
: deviceinfo as shell-sourced key=value with a TOML schema (datatype, enum, interval, mandatory); kconfigcheck.toml; APKBUILD subpackages per init

Kernel
: Linux mainline and downstream

Phone fit
: generic device-qcom-sm7150 in community with kernel, firmware, UCM; no msm8998 device package found at probed paths

Governance
: renamed Nura on 2026-09-27; core team not read

Activity
: pmaports commit 2026-12-02 (seen 2026-12-02)

Cost
: facts live in shell files and APKBUILDs; services written once per init

Stance
: contribute

Why
: nearest project to our work; the deviceinfo schema is a small, concrete place to add typed export and our device facts

Sources
: nura-rename, pmaports-tree, pmaports-deviceinfo-schema, pmaports-systemd-services, pmbootstrap-usage

Checked on
: 2026-12-02


<a id="apk-v3-adb"></a>
### Alpine apk-tools v3 (ADB format)

Family
: store-and-build

Types
: packages and indexes as a schema-conforming binary object tree; adbdump, adbgen and query applets

Kernel
: Linux

Phone fit
: base of Alpine and Nura on arm64

Governance
: Alpine Linux

Activity
: v3.0.11 on 2026-11-24 (seen 2026-12-02)

Cost
: Alpine 3.23 still used the v2 index and package format; later state not known

Stance
: adopt

Why
: osfact's apk adapter can read package facts from a typed dump instead of text

Sources
: apk-v3-format, alpine-3-23

Checked on
: 2026-12-02


<a id="cue"></a>
### CUE

Family
: other

Types
: types and values in one lattice; order-independent unification; converts JSON Schema, OpenAPI, Protobuf

Kernel
: n/a

Phone fit
: n/a

Licence
: Apache-2.0

Activity
: v0.18.0 on 2026-11-24 (seen 2026-12-02)

Cost
: Go implementation; no Rust embedding verified

Stance
: learn

Why
: strongest merge guarantees, but not native to our Rust tools

Sources
: cue-intro, config-lang-readmes, gh-repo-metadata

Checked on
: 2026-12-02

With rust
: beside

Purpose
: configuration-and-os


<a id="nickel"></a>
### Nickel

Family
: other

Types
: gradual static types, contracts as schemas, record merge

Kernel
: n/a

Phone fit
: n/a

Licence
: MIT

Activity
: 1.18.0 on 2026-09-19; crate nickel-lang 2.2.0 (seen 2026-12-02)

Cost
: another language beside TOML; contracts checked at evaluation

Stance
: learn

Why
: written in Rust with a library crate, so the one candidate if TOML plus Rust types stops sufficing

Sources
: nickel-site, config-lang-readmes, crates-io, gh-repo-metadata

Checked on
: 2026-12-02

With rust
: inside

Purpose
: configuration-and-os


<a id="kcl"></a>
### KCL

Family
: other

Types
: schemas, constraints and rules with a static type system

Kernel
: n/a

Phone fit
: n/a

Licence
: Apache-2.0

Activity
: v0.13.3 on 2026-11-17 (seen 2026-12-02)

Cost
: aimed at cloud configuration

Stance
: leave

Why
: no advantage over Nickel for us

Sources
: config-lang-readmes, gh-repo-metadata

Checked on
: 2026-12-02


<a id="dhall"></a>
### Dhall

Family
: other

Types
: total, non-Turing-complete typed configuration with a formal standard

Kernel
: n/a

Phone fit
: n/a

Licence
: BSD-3-Clause

Activity
: standard v23.1.0 and Haskell 1.42.2 both January 2025; serde_dhall 0.13.0 in 2025-09 (seen 2026-12-02)

Cost
: slow release pace

Stance
: leave

Why
: low activity

Sources
: config-lang-readmes, crates-io, gh-repo-metadata

Checked on
: 2026-12-02

With rust
: inside

Purpose
: configuration-and-os


<a id="pkl"></a>
### Pkl

Family
: other

Types
: configuration as code with validation

Kernel
: n/a

Phone fit
: n/a

Licence
: Apache-2.0

Governance
: Apple

Activity
: 0.33.1 on 2026-11-18 (seen 2026-12-02)

Cost
: Java implementation; Rust bindings not verified

Stance
: leave

Why
: JVM toolchain does not fit our stack

Sources
: config-lang-readmes, gh-repo-metadata

Checked on
: 2026-12-02

With rust
: beside

Purpose
: configuration-and-os


<a id="s6-rc"></a>
### s6-rc

Family
: component-model

Types
: longrun, oneshot and bundle definitions compiled into a service database; s6-rc-db queries; s6-rc-update swaps live

Kernel
: Linux and other Unix

Licence
: ISC

Governance
: single maintainer (skarnet)

Activity
: tag v0.8.0.2; pushed 2026-10-30 (seen 2026-12-02)

Cost
: run scripts are still scripts; own ecosystem

Stance
: learn

Why
: a service set compiled and checked before boot, with a source format meant to be generated

Sources
: s6-rc-overview, gh-repo-metadata

Checked on
: 2026-12-02


<a id="dinit-chimera"></a>
### dinit and Chimera Linux services

Family
: component-model

Types
: service files with depends-on, waits-for, before; targets; per-user instances via turnstile

Kernel
: Linux

Licence
: dinit Apache-2.0; dinit-chimera BSD-2-Clause

Governance
: dinit single maintainer; Chimera project

Activity
: dinit tag v0.23.0, pushed 2026-12-01; dinit-chimera commit 2026-11-09 (seen 2026-12-02)

Cost
: one init only

Stance
: leave

Why
: a third init format, not a neutral one

Sources
: chimera-services, gh-repo-metadata

Checked on
: 2026-12-02


<a id="utrans"></a>
### utrans / unit-translator (Debian)

Family
: other

Types
: translates systemd service, socket and timer units to openrc-run scripts, xinetd and cron

Kernel
: Linux

Phone fit
: n/a

Licence
: BSD-2-Clause

Governance
: Debian init-diversity contributors

Activity
: 0.8-1 in Debian testing; manual page dated 2024-09 (seen 2026-12-02)

Cost
: shell; lossy; systemd unit is the source of truth

Stance
: learn

Why
: shows what survives translation from units; the opposite direction of a neutral description

Sources
: utrans-man, debian-policy-9-3, gentoo-systemd

Checked on
: 2026-12-02


<a id="bazel-buck2-query"></a>
### Bazel and Buck2 query languages

Family
: store-and-build

Types
: target, configured-target and action graphs asked with deps, rdeps, somepath, allpaths; proto, Dot and Starlark output

Kernel
: n/a

Phone fit
: n/a

Licence
: Apache-2.0

Governance
: Google; Meta

Activity
: Bazel 9.3.3 on 2026-11-19; Buck2 commit 2026-12-02 (seen 2026-12-02)

Cost
: requires moving the whole build into their rules

Stance
: learn

Why
: the query vocabulary is worth copying for tad views over our graphs

Sources
: bazel-cquery, buck2-cquery, gh-repo-metadata

Checked on
: 2026-12-02


<a id="cargo-metadata"></a>
### cargo metadata

Family
: fact-database

Types
: packages, targets, features and resolve graph as versioned JSON; typed crate cargo_metadata

Kernel
: n/a

Phone fit
: n/a

Governance
: Rust project

Activity
: cargo_metadata 0.23.1 (seen 2026-12-02)

Cost
: none; source ids are opaque

Stance
: adopt

Why
: versions and crate lists of our own tools become facts instead of copies

Sources
: cargo-metadata, crates-io

Checked on
: 2026-12-02


<a id="bitbake"></a>
### Yocto / BitBake

Family
: store-and-build

Types
: task dependency graph (bitbake -g), variable environment with provenance (-e), task signatures

Kernel
: Linux build host

Governance
: Yocto Project / OpenEmbedded

Activity
: BitBake manual 2.20 (seen 2026-12-02)

Cost
: variables and tasks are shell and Python text

Stance
: leave

Why
: graph is askable but the data model is strings

Sources
: bitbake-intro

Checked on
: 2026-12-02


<a id="sbom-and-archives"></a>
### SPDX 3, CycloneDX, Software Heritage graph, Repology

Family
: fact-database

Types
: SPDX elements and typed relationships in profiles; SWH compressed Merkle DAG; Repology per-repository package versions and status

Kernel
: n/a

Phone fit
: n/a

Licence
: swh-graph GPL-3.0; Repology code GPLv3+; SPDX and CycloneDX null

Governance
: Linux Foundation (SPDX); Software Heritage; Repology maintainer

Activity
: SPDX model 3.0.1 (2024-12); CycloneDX 1.7.2 (2026-09-17); swh-graph pushed 2026-12-02 (seen 2026-12-02)

Cost
: export formats and services, not live models; Repology API limited to 1 request per second

Stance
: learn

Why
: SPDX relationship types are a ready vocabulary for artifact relations; Repology answers which version is where

Sources
: spdx-3, swh-graph-readme, repology-api, gh-repo-metadata

Checked on
: 2026-12-02


<a id="osquery"></a>
### osquery

Family
: fact-database

Types
: system state as SQL tables declared in .table specs (46 Linux, 57 POSIX, 56 cross-platform); extensions add tables over Thrift

Kernel
: Linux, macOS, Windows

Phone fit
: AArch64 CI exists; no phone-specific tables found

Licence
: Apache-2.0 OR GPL-2.0-only

Governance
: osquery foundation charter repository exists; Linux Foundation affiliation null

Activity
: 5.25.0 of 2026-12-03 upstream; Arch packages 5.23.1; pacman_packages since 5.24.0 (seen 2026-12-07)

Cost
: C++ daemon; tables are flat with joins by value; Rust bindings are third-party (osquery-rust-ng 2.0.0)

Stance
: adopt

Why
: its table per owner, filled when asked and read-only, is the adapter pattern the OS description needs; used as the first reader of the owners it has tables for, never as the place questions are joined (research osquery-as-the-read-side-2026-12-07)

Sources
: osquery-sdk,osquery-specs,crates-io,gh-repo-metadata,osquery-creating-tables,osquery-pr-9035-pacman-packages,osquery-rust-ng,osctrl-arch-readme

Checked on
: 2026-12-07

Runtime
: C++

With rust
: beside

Purpose
: systems

Maturity
: production

Home
: https://github.com/osquery/osquery

Satisfied by
: reads-only


<a id="kernel-ynl"></a>
### YAML netlink specs (YNL)

Family
: fact-database

Types
: netlink families, attribute sets and operations in YAML with JSON Schema; generates uAPI headers, policies and docs

Kernel
: Linux mainline

Phone fit
: applies to any mainline kernel

Licence
: specs GPL-2.0 with syscall note or BSD-3-Clause

Governance
: kernel netdev maintainers

Activity
: 36 spec files in mainline (seen 2026-12-02)

Cost
: covers netlink only; tooling in Python and C

Stance
: learn

Why
: a kernel API described once as data and generated everywhere

Sources
: kernel-netlink-specs

Checked on
: 2026-12-02


<a id="kernel-btf-drgn"></a>
### BTF and drgn

Family
: fact-database

Types
: kernel types as data in 22 BTF kinds; drgn exposes types and variables of a running kernel to Python

Kernel
: Linux

Phone fit
: needs BTF enabled in our kernel configs; arm64 support of drgn null

Licence
: drgn LGPL-2.1-or-later; libbpf null

Governance
: kernel BPF maintainers; Meta (drgn)

Activity
: drgn 0.3.0 on 2026-10-09; bpftrace v0.27.1 on 2026-10-24 (seen 2026-12-02)

Cost
: structure only, not meaning; drgn is Python

Stance
: learn

Why
: the kernel already exports its own types as data

Sources
: kernel-btf, drgn-docs, gh-repo-metadata

Checked on
: 2026-12-02


<a id="talos-linux"></a>
### Talos Linux

Family
: system-model

Types
: node state as typed resources (namespace, type, id, version); controllers with one output type; talosctl get as JSON or YAML with watch; dependency graph

Kernel
: Linux

Phone fit
: arm64 SBC overlays (Rockchip, Raspberry Pi, Allwinner, Jetson, Freescale); no phones

Licence
: MPL-2.0

Governance
: Sidero Labs (company)

Activity
: v1.14.7 on 2026-11-24 (seen 2026-12-02)

Cost
: Go; built for Kubernetes nodes; no general userspace

Stance
: learn

Why
: nearest working OS with no shell where state is typed and askable

Sources
: talos-resources, talos-readme, gh-repo-metadata

Checked on
: 2026-12-02


<a id="aerynos"></a>
### AerynOS (moss, boulder, stone)

Family
: store-and-build

Types
: typed metadata and layout payloads in .stone; content-addressed store; system state per transaction; SystemModel struct

Kernel
: Linux

Phone fit
: no aarch64 manifest found

Licence
: MPL-2.0

Governance
: community project, no formal model described

Activity
: os-tools commit 2026-11-26, release v0.26.1 on 2026-01-21; recipes pushed 2026-12-02 (seen 2026-12-02)

Cost
: alpha; its own package format and distribution

Stance
: learn

Why
: Rust code for typed state transactions; architecture plans not known

Sources
: aerynos-site, aerynos-os-tools, gh-repo-metadata

Checked on
: 2026-12-02


<a id="ignition-butane"></a>
### Ignition and Butane

Family
: system-model

Types
: versioned JSON config for disks, files, units and users applied once in the initramfs; Butane YAML transpiles to it

Kernel
: Linux

Licence
: Apache-2.0

Governance
: CoreOS / Fedora

Activity
: v2.28.0 on 2026-10-15 (seen 2026-12-02)

Cost
: first boot only; unit contents are strings inside the config

Stance
: leave

Why
: provisioning format, not a system model

Sources
: ignition-readme, gh-repo-metadata

Checked on
: 2026-12-02

Runtime
: Go

Purpose
: configuration-and-os

Maturity
: production

Users
: Fedora CoreOS, Flatcar

Home
: https://github.com/coreos/ignition

Satisfied by
: checks-only


<a id="snapd-assertions"></a>
### Ubuntu Core / snapd assertions

Family
: fact-database

Types
: signed documents with typed headers, primary key and revision; snap known <type> queries

Kernel
: Linux

Licence
: GPL-3.0

Governance
: Canonical

Activity
: snapd 2.78 on 2026-10-07 (seen 2026-12-02)

Cost
: tied to the Snap Store trust chain

Stance
: learn

Why
: an example of facts that carry who asserted them

Sources
: snap-assertions, gh-repo-metadata

Checked on
: 2026-12-02


<a id="spectrum-os"></a>
### Spectrum

Family
: system-model

Types
: not verified on 2026-12-02

Kernel
: Linux with per-application VMs

Governance
: small project funded by donations and NGI Zero

Activity
: commits through 2026-07, tree indexed 2026-12-05 (read 2026-12-07)

Cost
: hardware support not stated

Stance
: unknown

Why
: typed-model aspects not verified from the page read

Sources
: spectrum-site

Checked on
: 2026-12-02

Maturity
: experimental

Boundary
: vm

Declares
: Nix-built compartments, each a VM on crosvm with virtio devices it is given

Swap
: restart

Broke
: needs hardware virtualisation and memory per VM; still experimental after five years


<a id="unison"></a>
### Unison

Family
: code-database

Types
: terms, types, abilities; identity = SHA3-512 of syntax tree with dependency hashes; names as metadata; SQLite codebase; update/upgrade/merge open affected dependents

Phone fit
: not Rust-embeddable; own runtime; arm64 Linux not verified

Licence
: MIT (LICENSE text)

Governance
: Unison Computing, public benefit corp

Activity
: 1.0.0 2025-11-25, 2.0.2 2026-11-22 (seen 2026-12-02)

Cost
: own language and ecosystem; Cloud terms not stated

Stance
: learn

Why
: the working proof of code as a typed content-addressed database; take the hash form, names as metadata and the update flow

Sources
: unison-1-0, unison-big-idea, unison-update-docs, unison-project-workflows, unison-repoformat-v2, unison-cloud, code-data-gh-metadata

Checked on
: 2026-12-02

Holds
: content-addressed syntax trees; names and layout are metadata

Views
: one


<a id="git-object-model"></a>
### git objects

Family
: store-and-build

Types
: blobs, trees, commits keyed by SHA-1 of header plus content; blob content untyped

Phone fit
: n/a (already under tad)

Cost
: nothing inside a file is typed or addressable

Stance
: adopt

Why
: already the base; shows what plain git lacks: typed content and structural diff

Sources
: git-objects

Checked on
: 2026-12-02


<a id="ipld"></a>
### IPLD data model and schemas

Family
: store-and-build

Types
: JSON-like kinds plus bytes and hash links; structural schemas with representation strategies

Phone fit
: Rust library listed, completeness not verified

Licence
: Apache-2.0 OR MIT

Governance
: IPLD project

Activity
: spec repo pushed 2026-12-01 (seen 2026-12-02)

Cost
: migration left to the developer

Stance
: learn

Why
: clean separation of data model, codec and schema

Sources
: ipld-data-model, ipld-schemas, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="irmin"></a>
### Irmin

Family
: store-and-build

Types
: user-defined content types with custom merge functions over a git-like store

Phone fit
: OCaml, not Rust-embeddable

Licence
: ISC

Governance
: Tarides / MirageOS

Activity
: 3.11.0 2025-06-19, pushed 2026-11-25 (seen 2026-12-02)

Cost
: OCaml only

Stance
: learn

Why
: typed merge per content type on git's format

Sources
: irmin-site, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="dolt-prolly"></a>
### Dolt, Noms and Prolly trees

Family
: fact-database

Types
: SQL tables, indexes and schemas in content-addressed Prolly trees; branch, merge, diff of rows

Phone fit
: Go server with MySQL wire; not Rust-embeddable

Licence
: Apache-2.0

Governance
: DoltHub Inc.

Activity
: v2.7.8 2026-12-01; Noms archived 2021 (seen 2026-12-02)

Cost
: a second database server beside DuckDB

Stance
: learn

Why
: shows row-level diff and merge that tad gets only as text diff

Sources
: dolt-prolly-tree, code-data-gh-readmes, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="terminusdb"></a>
### TerminusDB

Family
: fact-database

Types
: schema-checked JSON-LD documents in a graph with commits, diff/patch, WOQL datalog

Phone fit
: Prolog and Rust server; not embeddable

Licence
: Apache-2.0

Governance
: README: maintained by the Gettier team; docs under dfrnt-labs

Activity
: v12.0.9 2026-10-28 (seen 2026-12-02)

Cost
: server, Prolog core

Stance
: leave

Why
: same idea as tad plus git but as a server; nothing to embed

Sources
: code-data-gh-readmes, code-data-gh-metadata

Checked on
: 2026-12-02

With rust
: beside

Purpose
: data-and-facts


<a id="jujutsu"></a>
### Jujutsu (jj)

Family
: store-and-build

Types
: operations as first-class records with repo snapshots; undo and --at-op

Phone fit
: n/a

Licence
: Apache-2.0

Governance
: jj-vcs project

Activity
: v0.47.1 2026-11-05 (seen 2026-12-02)

Cost
: pre-1.0

Stance
: learn

Why
: an operation log over writes is a model for a base's history

Sources
: jj-operation-log, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="datomic-family"></a>
### Datomic, Datalevin, DataScript, Datahike

Family
: fact-database

Types
: datoms (entity, attribute, value, transaction, op), schema as attributes, immutable db values, Datalog

Phone fit
: JVM/Clojure; not Rust-embeddable

Licence
: Datomic binaries Apache-2.0 (source closed); Datalevin EPL-2.0; DataScript and Datahike EPL-1.0

Governance
: Nubank (Datomic); community projects

Activity
: Datalevin 1.2.11 2026-11-21, Datahike pushed 2026-12-02 (seen 2026-12-02)

Cost
: JVM

Stance
: learn

Why
: the reference model for facts with time and schema as data

Sources
: datomic-free, datomic-data-model, code-data-gh-metadata, code-data-gh-readmes

Checked on
: 2026-12-02

With rust
: beside

Purpose
: data-and-facts


<a id="xtdb"></a>
### XTDB v2

Family
: fact-database

Types
: SQL rows with system time and valid time, dynamic tables, Arrow storage

Phone fit
: JVM server; not Rust-embeddable

Licence
: MPL-2.0

Governance
: JUXT

Activity
: v2.2.1 2026-11-26 (seen 2026-12-02)

Cost
: JVM, single writer thread

Stance
: leave

Why
: bitemporality is worth knowing; the runtime does not fit

Sources
: xtdb-what-is, code-data-gh-metadata

Checked on
: 2026-12-02

With rust
: beside

Purpose
: data-and-facts


<a id="cozo"></a>
### CozoDB

Family
: fact-database

Types
: stored relations with recursive Datalog, graph algorithms, time travel

Phone fit
: Rust-embeddable; README says it runs embedded on phones

Licence
: MPL-2.0

Governance
: cozodb project

Activity
: last release 0.7.6 2023-12-11, last commit 2024-12-04; issues 309, 310 and 312 unanswered (seen 2026-12-07)

Cost
: no stability or storage-compatibility promise before 1.0; quiet for two years

Stance
: leave

Why
: right shape, activity too low to build on

Sources
: code-data-gh-readmes, code-data-crates-io, code-data-gh-metadata

Checked on
: 2026-12-07

With rust
: inside

Purpose
: data-and-facts


<a id="rust-datalog-macros"></a>
### ascent, crepe, datafrog

Family
: fact-database

Types
: Datalog rules as Rust macros or library calls over in-memory relations

Phone fit
: Rust-embeddable; pure Rust

Licence
: ascent MIT; crepe MIT OR Apache-2.0; datafrog Apache-2.0/MIT

Governance
: individual authors; datafrog under rust-lang

Activity
: ascent 0.8.1 2026-08-29, crepe 0.2.0 2025-12-14, datafrog 2.0.1 2026-10-12 (seen 2026-12-02)

Cost
: rules fixed at compile time; facts must be loaded

Stance
: adopt

Why
: small way to run fixed recursive rules over rows read from tad

Sources
: code-data-crates-io, code-data-gh-readmes

Checked on
: 2026-12-02

With rust
: inside

Purpose
: data-and-facts


<a id="ddlog-souffle-egglog-mangle"></a>
### DDlog, Souffle, egglog, Mangle

Family
: fact-database

Types
: Datalog dialects: incremental (DDlog), compiled to C++ (Souffle), with equality saturation (egglog), with aggregation (Mangle)

Phone fit
: egglog is Rust; others not

Licence
: MIT (DDlog, egglog), UPL-1.0 (Souffle), Apache-2.0 (Mangle)

Governance
: VMware archive; Souffle project; egraphs-good; Google

Activity
: DDlog archived 2023-07-07; Souffle 2.5 2025-03-24; egglog 3.0.0 2026-08-19; Mangle pushed 2026-11-04 (seen 2026-12-02)

Cost
: DDlog is dead; others are separate languages

Stance
: learn

Why
: DDlog's line continues in DBSP; none is a fit to embed

Sources
: code-data-gh-metadata, code-data-gh-readmes, code-data-crates-io

Checked on
: 2026-12-02

With rust
: through-c

Purpose
: data-and-facts


<a id="oxigraph"></a>
### Oxigraph

Family
: fact-database

Types
: RDF triples, SPARQL 1.1

Phone fit
: Rust library on RocksDB

Licence
: MIT OR Apache-2.0

Governance
: oxigraph project

Activity
: 0.5.13 2026-10-22 (seen 2026-12-02)

Cost
: README: heavy development, query evaluation not optimised; RDF modelling cost

Stance
: leave

Why
: NEPOMUK's lesson on RDF applies

Sources
: code-data-gh-readmes, code-data-crates-io, nepomuk-4-13-list

Checked on
: 2026-12-02

With rust
: inside

Purpose
: data-and-facts


<a id="typedb"></a>
### TypeDB 3

Family
: fact-database

Types
: entities, relations with roles, attributes; inheritance and interfaces; TypeQL functions

Phone fit
: Rust codebase; server with drivers; in-process use not verified

Licence
: MPL-2.0

Governance
: TypeDB (company)

Activity
: 3.15.0 2026-11-16 (seen 2026-12-02)

Cost
: separate server and language

Stance
: learn

Why
: a strong schema model for relations between typed things

Sources
: code-data-gh-readmes, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="duckdb-recursion"></a>
### DuckDB recursive CTEs and DuckPGQ

Family
: fact-database

Types
: SQL tables; WITH RECURSIVE with USING KEY; SQL/PGQ property graphs via extension

Phone fit
: embeddable from Rust (duckdb crate); already under tad

Licence
: MIT

Governance
: DuckDB Foundation; DuckPGQ at CWI

Activity
: DuckDB v2.0.1 2026-11-20; DuckPGQ pushed 2026-12-02 (seen 2026-12-02)

Cost
: no mutual recursion, manual cycle handling; DuckPGQ is a research project

Stance
: adopt

Why
: answers 'everything that depends on X' with what we already run

Sources
: duckdb-with-recursive, duckpgq-site, code-data-crates-io, code-data-gh-metadata

Checked on
: 2026-12-02

With rust
: inside

Purpose
: data-and-facts


<a id="salsa"></a>
### salsa

Family
: dataflow

Types
: inputs, tracked functions, tracked and interned structs; memoised queries with red-green reuse and durability

Phone fit
: Rust-embeddable; pure Rust

Licence
: Apache-2.0 OR MIT

Governance
: salsa-rs

Activity
: 0.28.7 2026-11-28 (seen 2026-12-02)

Cost
: in-process; persistence scope not verified; 0.x API

Stance
: learn

Why
: the model for programs as functions over one database; fits a long-running tool, not a shared store

Sources
: salsa-overview, code-data-crates-io, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="dbsp-feldera"></a>
### DBSP / Feldera and differential dataflow

Family
: dataflow

Types
: SQL tables and views maintained from changes; collections with join, reduce, iterate

Phone fit
: Rust crates dbsp and differential-dataflow; embedding dbsp without the service not verified

Licence
: dbsp MIT OR Apache-2.0; differential-dataflow MIT

Governance
: Feldera Inc.; TimelyDataflow

Activity
: Feldera v0.394.0 2026-12-02; differential-dataflow 0.26.1 2026-11-22 (seen 2026-12-02)

Cost
: heavy machinery for small fact volumes

Stance
: learn

Why
: nearest to views kept true as facts change, in SQL

Sources
: feldera-docs, code-data-crates-io, code-data-gh-readmes

Checked on
: 2026-12-02


<a id="other-incremental"></a>
### Materialize, Skip, Jane Street Incremental, Adapton

Family
: dataflow

Types
: incrementally maintained views (Materialize), reactive services (Skip), self-adjusting computation (Incremental, Adapton)

Phone fit
: none Rust-embeddable in practice; Adapton Rust crate is archived

Licence
: Materialize BSL; Skip MIT; Incremental MIT; Adapton MPL-2.0

Governance
: companies and Jane Street

Activity
: Materialize v26.52.0 2026-11-26; Skip pushed 2026-12-02; Adapton archived 2022 (seen 2026-12-02)

Cost
: servers, other languages, or dead

Stance
: leave

Why
: same idea as salsa and DBSP without a fit for us

Sources
: code-data-gh-metadata, code-data-gh-readmes, build-systems-a-la-carte

Checked on
: 2026-12-02


<a id="ra-ap-and-rustdoc-json"></a>
### rust-analyzer crates and rustdoc JSON

Family
: code-database

Types
: Rust items, types and references (ra_ap_hir); API surface as JSON (rustdoc-types); SCIP export from rust-analyzer

Phone fit
: Rust-embeddable

Licence
: MIT OR Apache-2.0

Governance
: Rust project

Activity
: ra_ap_hir 0.0.369 2026-11-30; rustdoc-types 0.61.0 2026-07-29 (seen 2026-12-02)

Cost
: 0.0.x versions; rustdoc JSON experimental and API-surface only

Stance
: adopt

Why
: the only sources of typed Rust facts; rhizome already names ra_ap_hir

Sources
: code-data-crates-io, rustdoc-unstable-features, code-data-gh-readmes, code-data-gh-metadata

Checked on
: 2026-12-02

Holds
: a lossless rowan syntax tree (every token, space and comment) and the semantic model over it (ra_ap_hir: names, types, references)

Views
: one


<a id="trustfall"></a>
### Trustfall and cargo-semver-checks

Family
: code-database

Types
: a schema of vertex types, properties and edges over any source through a four-method Adapter; queries span sources

Phone fit
: Rust-embeddable; also runs as WASM

Licence
: Apache-2.0 (rustdoc adapter Apache-2.0 OR MIT)

Governance
: Predrag Gruevski and contributors

Activity
: trustfall 0.8.2 2026-11-02; cargo-semver-checks 0.52.0 2026-12-02 (seen 2026-12-02)

Cost
: pre-1.0; mainly one maintainer; recursive traversal not verified

Stance
: contribute

Why
: gives Rust code as typed facts joinable with our tables if tad gets an adapter

Sources
: trustfall-adapter-docs, trustfall-speedup-post, code-data-gh-readmes, code-data-crates-io

Checked on
: 2026-12-02


<a id="code-index-formats"></a>
### SCIP, Glean, Kythe, CodeQL, stack-graphs

Family
: code-database

Types
: cross-reference indexes (SCIP protobuf, Kythe graph), fact stores with Datalog-like queries (Glean Angle, CodeQL QL), name-resolution graphs

Phone fit
: scip and stack-graphs have Rust crates; others are servers or closed engines

Licence
: SCIP Apache-2.0; Glean BSD; Kythe Apache-2.0; CodeQL queries MIT with separately licensed CLI; stack-graphs MIT OR Apache-2.0

Governance
: scip-code; Meta; Google; GitHub

Activity
: SCIP v0.10.0 2026-09-03; Glean and Kythe pushed 2026-12-02; stack-graphs archived (seen 2026-12-02)

Cost
: Angle non-recursive; CodeQL needs a commercial licence for closed code; stack-graphs unsupported

Stance
: learn

Why
: SCIP is a usable export format; the rest show the fact-store shape

Sources
: glean-intro, codeql-cli-about, code-data-gh-readmes, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="syntax-query-tools"></a>
### tree-sitter, ast-grep, Semgrep

Family
: code-database

Types
: syntax trees and structural patterns; no types or name resolution

Phone fit
: tree-sitter and ast-grep-core are Rust crates

Licence
: MIT (tree-sitter, ast-grep); LGPL-2.1 (Semgrep)

Governance
: tree-sitter org; ast-grep; Semgrep Inc.

Activity
: tree-sitter 0.27.2 2026-11-07; ast-grep 0.51.3 2026-11-16 (seen 2026-12-02)

Cost
: syntax only

Stance
: adopt

Why
: replaces grep for shell, TOML and other non-Rust files

Sources
: code-data-gh-metadata, code-data-crates-io

Checked on
: 2026-12-02

Holds
: a concrete syntax tree (tree-sitter), every token kept

Views
: one


<a id="projectional-editors"></a>
### MPS, Hazel, Lamdu, tylr, Pantograph

Family
: structure-editor

Types
: code edited as structure; Hazel gives every editor state a type and a result through holes

Phone fit
: n/a

Licence
: MPS Apache-2.0; Hazel MIT; Lamdu GPL-3.0; tylr MIT

Governance
: JetBrains; University of Michigan; individuals

Activity
: MPS and Hazel pushed 2026-12-02; Lamdu 2026-11-23; tylr 2025-11-24; Pantograph 2024-12-03 (seen 2026-12-02)

Cost
: own editors and languages

Stance
: learn

Why
: shows text as one projection; none can sit under a Rust tool

Sources
: hazel-site, mps-site, code-data-gh-metadata, code-data-gh-readmes

Checked on
: 2026-12-02

Holds
: a typed node model (MPS), a typed AST with holes (Hazel, tylr, Pantograph), a typed AST in a database (Lamdu)

Views
: round-trip


<a id="glamorous-toolkit"></a>
### Glamorous Toolkit

Family
: live-environment

Types
: objects with contextual views and tools per object

Phone fit
: Pharo image with Rust parts; not embeddable

Licence
: MIT

Governance
: feenk

Activity
: v1.1.725 2026-12-02 (seen 2026-12-02)

Cost
: Smalltalk environment

Stance
: learn

Why
: closest practice of programs as views: a view is attached to the thing it explains

Sources
: gtoolkit-site, code-data-gh-metadata

Checked on
: 2026-12-02

Holds
: live Smalltalk objects in an image

Views
: round-trip


<a id="darklang"></a>
### Darklang

Family
: live-environment

Types
: language, editor and backend as one hosted system

Phone fit
: n/a

Licence
: Apache-2.0

Governance
: Darklang Inc. (after Dark Inc. ran out of money, June 2025)

Activity
: pushed 2026-12-02; dark-next not production ready (seen 2026-12-02)

Cost
: rewrite still open

Stance
: leave

Why
: a warning on funding and on owning the whole stack

Sources
: darklang-blog, code-data-gh-readmes

Checked on
: 2026-12-02

Holds
: a typed AST behind a structured editor, dropped in 2025 for text with an LSP

Views
: one


<a id="eve-subtext-baseline"></a>
### Eve, Subtext and Baseline

Family
: live-environment

Types
: relational live programming (Eve); unified language, database and UI (Subtext); operation-based data and schema versioning (Baseline)

Phone fit
: n/a

Licence
: Eve Apache-2.0

Governance
: Eve company ended 2018; Jonathan Edwards (research)

Activity
: Eve last push 2018-03-20; Baseline arXiv v2 2026-06-17 (seen 2026-12-02)

Cost
: research

Stance
: learn

Why
: Eve found no home; Subtext invented too many things at once; Baseline's operation-based schema change is the live part

Sources
: eve-winding-down, eve-site, subtext-retrospective, baseline-arxiv, schema-evolution-arxiv

Checked on
: 2026-12-02


<a id="hypercard-heirs"></a>
### Decker, Boxer Sunrise, Enso

Family
: live-environment

Types
: cards and scripts (Decker), boxes (Boxer), visual data workflows (Enso Analytics)

Phone fit
: n/a

Licence
: Decker MIT; Boxer Sunrise BSD-3-Clause; Enso Apache-2.0

Governance
: individuals; Boxer project; Enso company

Activity
: Decker 2026-11-27; Boxer 2026-12-02; Enso last push 2026-08-10 (seen 2026-12-02)

Cost
: unrelated runtimes

Stance
: leave

Why
: alive but not about typed shared facts

Sources
: code-data-gh-metadata, code-data-gh-readmes

Checked on
: 2026-12-02


<a id="cambria-lenses"></a>
### Cambria schema lenses

Family
: local-first

Types
: bidirectional lenses between schema versions in a graph; translate on read; lenses stored with the data

Phone fit
: TypeScript prototype; idea portable

Licence
: MIT

Governance
: Ink & Switch

Activity
: repo last push 2024-06-14 (seen 2026-12-02)

Cost
: research prototype; not all changes reversible; few lenses

Stance
: learn

Why
: the clearest answer read on evolving data that old and new tools both read

Sources
: cambria-essay, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="automerge-loro-yrs"></a>
### Automerge, Loro, Yrs

Family
: local-first

Types
: JSON-like documents with full change history merged without conflict

Phone fit
: Rust crates automerge, loro, yrs

Licence
: MIT

Governance
: Automerge project (Ink & Switch origin); loro-dev; y-crdt

Activity
: automerge 0.12.0 2026-09-16; loro 1.19.1 2026-11-24; yrs 0.28.2 2026-11-19 (seen 2026-12-02)

Cost
: no schema layer; history grows

Stance
: learn

Why
: solves many writers, which git already solves for us

Sources
: automerge-3, local-first-essay, code-data-crates-io

Checked on
: 2026-12-02


<a id="sync-engines"></a>
### Electric, cr-sqlite, Jazz, DXOS, Braid

Family
: local-first

Types
: synced relational or document state; cr-sqlite adds CRDT columns and explicit alter primitives

Phone fit
: cr-sqlite is a SQLite extension; others TypeScript or servers

Licence
: Electric Apache-2.0; cr-sqlite MIT; Jazz MIT; DXOS FSL-1.1-Apache-2.0

Governance
: companies; Braid at IETF HTTP WG

Activity
: cr-sqlite last release 2024-01-17; others pushed 2026-11/12 (seen 2026-12-02)

Cost
: web-app oriented

Stance
: leave

Why
: aimed at browser apps and Postgres

Sources
: code-data-gh-readmes, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="ink-switch-malleable"></a>
### Malleable software, Patchwork, Riffle

Family
: local-first

Types
: tools over a shared data substrate; universal version control; app state as a reactive relational database

Phone fit
: n/a

Governance
: Ink & Switch; Riffle authors

Activity
: essay June 2025; Patchwork notes to 2026-05-12 (seen 2026-12-02)

Cost
: research

Stance
: learn

Why
: states our aim from the user side and names the missing shared substrate

Sources
: malleable-software, patchwork-notebook, riffle-essay

Checked on
: 2026-12-02


<a id="nushell"></a>
### Nushell

Family
: typed-shell

Types
: typed values and tables in pipelines; plugin protocol with signatures over JSON or MsgPack

Phone fit
: Rust; nu-plugin crate

Licence
: MIT

Governance
: Nushell project

Activity
: 0.117.0 2026-11-10; no 1.0 (seen 2026-12-02)

Cost
: 0.x with breaking releases

Stance
: learn

Why
: its plugin protocol is a worked example of typed tool output

Sources
: nushell-blog, nushell-plugin-protocol, code-data-crates-io

Checked on
: 2026-12-02

Broke
: Plugin values copied as JSON or MsgPack over stdio; a custom value is a handle the plugin keeps; streams with Ack flow control (nushell-plugin-protocol)

Passes
: copy

Contract
: language-types

Transport
: none

Cli
: first


<a id="libxo-jc"></a>
### libxo and jc

Family
: typed-shell

Types
: structured output from the tool's own emit calls (libxo); JSON parsed from existing text output (jc)

Phone fit
: libxo is C; jc is Python

Licence
: libxo BSD-2-Clause; jc MIT

Governance
: Juniper; individual maintainer

Activity
: libxo 2.3.0 2026-09-18; jc v1.26.3 2026-11-29 (seen 2026-12-02)

Cost
: libxo must be built into each tool; jc trails tool output changes

Stance
: learn

Why
: same code path for text and JSON is the rule that lets agents stop parsing

Sources
: libxo-intro, code-data-gh-readmes, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="other-shells"></a>
### PowerShell, YSH/Oils, Elvish, Murex

Family
: typed-shell

Types
: objects (PowerShell) or structured values in pipelines

Phone fit
: not Rust

Licence
: PowerShell MIT; Elvish BSD-2-Clause; Murex GPL-2.0

Governance
: Microsoft; individuals

Activity
: PowerShell v7.7.0 2026-11-10; Elvish last release 2024-08-14 (seen 2026-12-02)

Cost
: another runtime on every machine

Stance
: leave

Why
: no gain over Nushell for a Rust team

Sources
: code-data-gh-metadata, code-data-gh-readmes

Checked on
: 2026-12-02


<a id="recutils"></a>
### GNU recutils

Family
: fact-database

Types
: text records with declared types, keys, constraints and foreign keys

Phone fit
: C tools; n/a

Governance
: GNU

Activity
: manual for 1.9 (seen 2026-12-02)

Cost
: no SQL, small tooling

Stance
: learn

Why
: tad's nearest ancestor: checked typed rows in plain text

Sources
: recutils-manual

Checked on
: 2026-12-02


<a id="wasm-component-model"></a>
### WebAssembly Component Model, WIT, WASI

Family
: component-model

Types
: interfaces, worlds, versioned packages, records, variants, resources with own and borrow handles; async streams and futures in 0.3

Phone fit
: wasmtime is a Rust crate; arm64 Linux not verified today

Licence
: Apache-2.0 WITH LLVM-exception

Governance
: Bytecode Alliance; W3C WASI Subgroup

Activity
: WASI 0.3.2 2026-10-13; wasmtime v51.0.0 2026-11-20 (seen 2026-12-02)

Cost
: types calls, not stored facts; no 1.0 date

Stance
: learn

Why
: nearest thing to programs as typed functions composed in one system

Sources
: wit-reference, wasi-roadmap, component-model-intro, code-data-crates-io

Checked on
: 2026-12-02

Broke
: Values copied at every component boundary by the canonical ABI, chosen over shared memory; streams and futures only in WASI 0.3

Passes
: copy

Contract
: idl

Transport
: none

Holds
: interfaces and worlds in WIT: typed edges between components of any language

Views
: read-only


<a id="capnproto"></a>
### Cap'n Proto

Family
: component-model

Types
: schema-defined structs and interfaces; interface references are capabilities; promise pipelining

Phone fit
: capnp Rust crate

Licence
: MIT

Governance
: Kenton Varda and contributors (Cloudflare)

Activity
: capnp 0.28.3 2026-11-29 (seen 2026-12-02)

Cost
: code generation step

Stance
: learn

Why
: typed references between programs that carry permission

Sources
: capnp-rpc, code-data-crates-io

Checked on
: 2026-12-02

Broke
: No shared-memory transport in the core; a third party built one (Flow-IPC); TOCTOU with untrusted peers even with seals (capnp-shm-thread, flow-ipc)

Passes
: copy

Contract
: idl

Transport
: library


<a id="schema-idl-tools"></a>
### Protobuf/Buf, TypeSpec, Smithy, JSON Schema, FlatBuffers

Family
: component-model

Types
: message and API shapes; Buf adds lint and breaking-change checks against git

Phone fit
: n/a

Licence
: Buf Apache-2.0; TypeSpec MIT; Smithy Apache-2.0; FlatBuffers Apache-2.0

Governance
: Google, Buf, Microsoft, AWS, JSON Schema org

Activity
: Buf v1.75.0 2026-10-22; TypeSpec 1.18.0 2026-11-11 (seen 2026-12-02)

Cost
: describe wire shapes, not relations

Stance
: learn

Why
: buf breaking is the check to copy for tables.toml

Sources
: code-data-gh-readmes, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="roc-platforms"></a>
### Roc platforms

Family
: component-model

Types
: not verified on 2026-12-02

Licence
: UPL-1.0

Governance
: roc-lang

Activity
: pushed 2026-12-02; tag 0.1.0 dated 2026-11-30 while README says not ready for 0.1 (seen 2026-12-02)

Stance
: unknown

Why
: platform documentation not read today

Sources
: code-data-gh-metadata, code-data-gh-readmes

Checked on
: 2026-12-02


<a id="fossil-pijul"></a>
### Fossil and Pijul

Family
: store-and-build

Types
: Fossil: versions, tickets, wiki, forum in one SQLite file; Pijul: commuting changes with first-class conflicts

Phone fit
: n/a

Governance
: Fossil project; Pijul project

Cost
: leaving git

Stance
: learn

Why
: Fossil shows project facts beside code in one queryable file

Sources
: fossil-v-git, pijul-why

Checked on
: 2026-12-02


<a id="haiku-bfs-queries"></a>
### Haiku BFS attributes and queries

Family
: other

Types
: indexed typed file attributes with live queries

Phone fit
: n/a

Licence
: MIT (mostly)

Governance
: Haiku project

Activity
: R1/beta6 2026-08-26 (seen 2026-12-02)

Cost
: own operating system

Stance
: learn

Why
: a file system that answers live queries has shipped for decades in small

Sources
: haiku-site, haiku-queries, code-data-gh-metadata

Checked on
: 2026-12-02


<a id="dynamicland-realtalk"></a>
### Dynamicland / Realtalk

Family
: live-environment

Types
: objects make statements and wishes; rules of the form when-you-see-this-say-that

Phone fit
: n/a

Governance
: Dynamicland Foundation

Activity
: Berkeley space hoped for 2027 (seen 2026-12-02)

Cost
: not distributed

Stance
: learn

Why
: programs coordinate through shared statements instead of calls

Sources
: dynamicland-site, dynamicland-faq

Checked on
: 2026-12-02


<a id="rosi-relational-os"></a>
### ROSI relational OS interface

Family
: other

Types
: operating system environment as relations, commands as relational statements

Phone fit
: n/a

Governance
: academic

Activity
: arXiv posting 2024-07-23; preliminary (seen 2026-12-02)

Cost
: paper only

Stance
: learn

Why
: states the author's idea for the OS interface

Sources
: rosi-arxiv

Checked on
: 2026-12-02


<a id="query-adapters-sql"></a>
### Steampipe and Hydro

Family
: other

Types
: APIs exposed as SQL tables through plugins (Steampipe); Rust dataflow for distributed programs (Hydro)

Phone fit
: Hydro is Rust; Steampipe is a separate binary

Licence
: Steampipe AGPL-3.0; Hydro Apache-2.0

Governance
: Turbot; hydro-project

Activity
: pushed 2026-12-02 and 2026-12-01 (seen 2026-12-02)

Cost
: Steampipe AGPL

Stance
: leave

Why
: Trustfall and DuckDB cover the same ground in our stack

Sources
: code-data-gh-metadata, code-data-gh-readmes

Checked on
: 2026-12-02


<a id="dead-substrates"></a>
### WinFS, NEPOMUK, OpenDoc

Family
: other

Types
: relational file system; RDF semantic desktop; compound-document components

Phone fit
: n/a

Governance
: Microsoft; KDE; Apple

Activity
: ended 2006, 2013-14, 1997

Cost
: n/a

Stance
: learn

Why
: each asked every program onto one general substrate before any single user was better off; performance and contributor cost fell on everyone

Sources
: winfs-update-to-update, nepomuk-4-13-list, nepomuk-4-13-kde-core-devel, tidbits-apple-97

Checked on
: 2026-12-02


<a id="carp"></a>
### Carp

Family
: lisp

Types
: a statically typed Lisp: inferred types, ownership of values tracked by the compiler, macros over s-expressions

Licence
: Apache-2.0

Governance
: Erik Svedäng and a few maintainers

Activity
: v0.6.0 2026-03-28, the first release since 2022-04; last commit 2026-11-04; a few commits a week (seen 2026-12-07)

Cost
: a second language and type system beside Rust; Rust reaches it only through a C ABI, so typed values are rebuilt at that boundary - the copy crius exists to remove

Stance
: learn

Why
: Closest Lisp to Rust's ground (no GC, ownership), and the author's lead. Learn: ownership inside a Lisp, and a compiler that answers as data. Not adopted: its own README calls it a research project not for anything important yet, it reaches Rust only through C, and logic stays in Rust (practice 21)

Sources
: carp-readme, carp-release-0-6-0

Checked on
: 2026-12-07

Runtime
: compiled to C; no garbage collector, no VM; compiler in Haskell

With rust
: through-c

Lineage
: other-lisp

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: experimental

Home
: https://github.com/carp-lang/Carp


<a id="metacarp"></a>
### Metacarp

Family
: lisp

Types
: Carp's compiler written in Carp, its phases separate libraries; the compiler's model asked as data: inferred types (--annotate) and the move/borrow/delete plan (--ownership) as JSON

Licence
: MIT

Governance
: Veit Heller (hellerve, 407 of ~430 commits)

Activity
: created 2026-07-22; v0.0.3 2026-10-24, v0.0.4 being prepared; last push 2026-11-18 (seen 2026-12-07)

Cost
: as Carp, and a one-author 0.0.x compiler

Stance
: learn

Why
: A compiler whose model - types, ownership - can be asked as data is exactly what one asks of every tool; learn that shape. Too young and single-authored to build on (its README: not a drop-in replacement)

Sources
: metacarp-readme, metacarp-announcement

Checked on
: 2026-12-07

Runtime
: self-hosting; emits C, and in its metacarp binary LLVM with a JIT REPL

With rust
: through-c

Lineage
: other-lisp

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: young

Home
: https://github.com/cyberwitchery/metacarp


<a id="steel"></a>
### Steel

Family
: lisp

Types
: a Scheme embedded in a Rust program: Rust functions and types registered into it, s-expressions as data, a REPL over the host's live values

Licence
: Apache-2.0 or MIT

Governance
: Matthew Paras

Activity
: steel-core 0.8.3 2026-08-20, ~30k recent downloads; last push 2026-11-21; Helix plugin PR #8675 open, not merged (seen 2026-12-07)

Cost
: a dependency in the Rust shell, no second runtime; pre-1.0 API; dynamic types over our typed values

Stance
: learn

Why
: The only alive Lisp that lives inside a Rust program, its values Rust values: the first to try if crius' shell wants a Lisp REPL. Not adopted now: one has no shell yet to embed it in, and the measure is not run

Sources
: steel-repo, helix-steel-pr

Checked on
: 2026-12-07

Runtime
: bytecode VM written in Rust, inside the host process

With rust
: inside

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: stable

Users
: Helix plugin system PR (open, not merged)

Home
: https://github.com/mattwparas/steel


<a id="rust-small-lisps"></a>
### Small Lisps in Rust: tulisp, scheme-rs, Ketos, rust_lisp, glisp

Family
: lisp

Types
: Lisp interpreters as Rust crates

Activity
: tulisp 0.32.0 2026-10-09, scheme-rs 0.2.0 2026-05-06, both little used; Ketos 2019, rust_lisp 2022, glisp 2019 dormant (seen 2026-12-07)

Stance
: leave

Why
: Steel covers the same place and is far more used; the others are dormant or tiny

Sources
: rust-lisp-crates

Checked on
: 2026-12-07

Runtime
: interpreters in the host process

With rust
: inside

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: dormant


<a id="janet"></a>
### Janet

Family
: lisp

Types
: a small Lisp with tables, arrays and PEG grammars; code as data

Licence
: MIT

Activity
: v1.43.1 2026-11-23, commit 2026-12-06 (seen 2026-12-07)

Cost
: a second runtime with its own GC, reached over a C API

Stance
: leave

Why
: Healthy and small, but it brings its own runtime and GC where Steel would live inside Rust

Sources
: janet-repo

Checked on
: 2026-12-07

Runtime
: bytecode VM with GC, written in C

With rust
: through-c

Lineage
: other-lisp

Memory
: own-vm

Typing
: dynamic

Purpose
: scripting

Maturity
: stable

Users
: jwno tiling window manager

Home
: https://janet-lang.org/


<a id="guile"></a>
### GNU Guile

Family
: lisp

Types
: Scheme: s-expressions, hygienic macros, GOOPS, delimited continuations; the language of Guix

Licence
: LGPL-3.0-or-later

Governance
: GNU

Activity
: Guile 3.0.12 2026-12-01; Guix 1.5.0 2026-01-22, 33,659 packages on Repology (seen 2026-12-07)

Cost
: a second runtime and GC; adopting it means two languages for logic; the reason it slipped into a key-setup script is the reason a Lisp is chosen once, by research

Stance
: leave

Why
: Learn from Guix (guix-system) how one language describes a whole system as values; leave Guile as a language for one: a GC runtime outside Rust

Sources
: guile-releases, repology-guix-nix-gentoo, guix-config

Checked on
: 2026-12-07

Runtime
: bytecode VM with JIT, GC; written in C and Scheme

With rust
: through-c

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: production

Users
: GNU Guix, GnuCash, LilyPond

Home
: https://www.gnu.org/software/guile/


<a id="clojure-edn"></a>
### Clojure, EDN, Babashka, jank

Family
: lisp

Types
: persistent immutable maps, vectors and sets as literal syntax; EDN as a data notation; the home of Datomic's model

Governance
: Rich Hickey / Cognitect (Nubank)

Activity
: Babashka v1.13.230 2026-11-19; jank alpha since 2026-01, no releases, last commit 2026-11-27 (seen 2026-12-07)

Cost
: a JVM or a separate process; no Rust interop

Stance
: learn

Why
: Learn its data: immutable values, EDN, facts with Datomic; leave the runtime

Sources
: clojure-special-forms, babashka-jank, datomic-free

Checked on
: 2026-12-07

Runtime
: the JVM; Babashka a GraalVM native binary; jank on LLVM with C++ interop (alpha)

With rust
: beside

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: data-and-facts

Maturity
: production


<a id="racket"></a>
### Racket

Family
: lisp

Types
: Scheme family, language-oriented: languages as libraries; Typed Racket optional

Activity
: v9.3 2026-08-13 (seen 2026-12-07)

Stance
: leave

Why
: Its own runtime; nothing it adds over Steel for the one place a Lisp might fit

Sources
: racket-coalton

Checked on
: 2026-12-07

Runtime
: on Chez Scheme, native code with GC

With rust
: beside

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: production

Users
: How to Design Programs courses; DrRacket

Home
: https://racket-lang.org/

Holds
: the fully expanded program in Racket's core forms

Views
: one-way


<a id="sbcl-coalton"></a>
### SBCL with Coalton

Family
: lisp

Types
: Common Lisp; Coalton adds Hindley-Milner types and type classes inside it

Licence
: MIT (Coalton)

Activity
: Coalton commits through 2026-12-03, no main release (seen 2026-12-07)

Stance
: learn

Why
: Static types inside a live Lisp image is worth learning; a second runtime, pre-1.0

Sources
: racket-coalton

Checked on
: 2026-12-07

Runtime
: native code with GC

With rust
: beside

Lineage
: common-lisp

Memory
: gc-native

Typing
: gradual

Purpose
: proof-and-types

Maturity
: production


<a id="prescheme"></a>
### Pre-Scheme restoration

Family
: lisp

Types
: a statically typed Scheme subset compiled to C, without a runtime GC

Governance
: Andrew Whatson, NLnet grant

Activity
: only the announcement and a first report (2024); quiet in 2026 per a Guile IRC log of 2026-02-14 (seen 2026-12-07)

Stance
: unknown

Why
: State not known yet

Sources
: prescheme-site

Checked on
: 2026-12-07

Runtime
: compiled to C

With rust
: through-c

Lineage
: scheme

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: experimental

Users
: Scheme 48 VM

Home
: https://prescheme.org/


<a id="rust-datalog"></a>
### Datalog in Rust: ascent, datafrog, crepe, differential-dataflow

Family
: fact-database

Types
: relations and recursive rules over facts, as Rust crates; differential-dataflow incrementally

Activity
: ascent push 2026-11-26, differential-dataflow push 2026-12-07, datafrog 2.0.1 2026-10, crepe 0.2.0 2025-12 (seen 2026-12-07); Cozo dormant since 2024-12, Mentat archived

Stance
: learn

Why
: Datomic's query model without a JVM or a Lisp: the store of facts the author asks for, in Rust

Sources
: rust-datalog-crates, cozo-mentat-state

Checked on
: 2026-12-07

Runtime
: Rust, in the host process

With rust
: inside


<a id="comtrya"></a>
### comtrya (comtrya-lib)

Family
: system-model

Types
: manifests of packages, users, groups, files and commands, applied through 14 package providers

Activity
: pushed 2026-12-01; comtrya-lib 0.13.0 (seen 2026-12-07)

Cost
: names written per OS by hand; no mapping between distros

Stance
: learn

Why
: The nearest Rust program that installs declared system state; its per-OS variants show the missing piece: a name for a need that every distro resolves

Sources
: comtrya-repo

Checked on
: 2026-12-07

Runtime
: Rust; also a library on crates.io

With rust
: inside

Purpose
: configuration-and-os

Maturity
: young

Home
: https://github.com/comtrya/comtrya

Satisfied by
: distro-manager


<a id="metapac"></a>
### metapac

Family
: system-model

Types
: TOML package lists per backend (21 backends), synced and cleaned

Activity
: pushed 2026-11-15 (seen 2026-12-07)

Stance
: learn

Why
: Declared package lists across backends, but each name per backend, and clean with empty lists would remove everything: a second owner of what is installed

Sources
: metapac-repo

Checked on
: 2026-12-07

Runtime
: Rust

With rust
: beside

Purpose
: configuration-and-os

Maturity
: young

Home
: https://github.com/ripytide/metapac

Satisfied by
: distro-manager


<a id="system-manager"></a>
### numtide system-manager

Family
: system-model

Types
: NixOS modules - packages, /etc files - applied to Ubuntu or Debian

Activity
: pushed 2026-12-07 (seen 2026-12-07)

Cost
: Nix as a second owner of programs beside the distro; other distros unsupported; existing files block activation

Stance
: learn

Why
: The OS-as-one-declared-value model carried onto a foreign distro: shows where it rubs against the distro's own owners

Sources
: system-manager-repo

Checked on
: 2026-12-07

Runtime
: Nix

With rust
: beside

Purpose
: configuration-and-os

Maturity
: young

Home
: https://github.com/numtide/system-manager

Satisfied by
: own-store


<a id="cargo-deb-rpm"></a>
### cargo-deb and cargo-generate-rpm

Family
: store-and-build

Types
: a crate made into a distro package: dependencies derived from the binary (dpkg-shlibdeps, ldd), systemd units, sysusers and tmpfiles carried

Activity
: cargo-deb 3.8.0 2026-09-01; cargo-generate-rpm 0.21.1 2026-10-17 (seen 2026-12-07)

Stance
: learn

Why
: Declared in Cargo.toml, satisfied by the distro's own owner: the way that keeps one owner per fact; the conveyor does the same for Arch from a PKGBUILD

Sources
: cargo-deb-readme, cargo-generate-rpm

Checked on
: 2026-12-07

Runtime
: cargo subcommands, Rust

With rust
: inside

Purpose
: systems

Maturity
: stable

Satisfied by
: distro-package


<a id="systemd-declared-state"></a>
### systemd drop-ins: sysusers.d, tmpfiles.d, units with conditions

Family
: system-model

Types
: users, groups, files, directories, services and one-shot steps as declared files; a step's condition asks whether it is done

Activity
: systemd v263 (seen 2026-12-07)

Stance
: adopt

Why
: Already how our packages declare state (osctrl-arch); setup steps as units that ask the fact's owner before acting replace setup scripts with no new language

Sources
: sysusers-tmpfiles, arch-no-automation, osctrl-arch-first-start

Checked on
: 2026-12-07

Runtime
: systemd, C

With rust
: beside

Purpose
: configuration-and-os

Maturity
: production

Satisfied by
: distro-package


<a id="distro-provides-query"></a>
### Asking the distro by capability: dnf5 provides, apt-get satisfy, PackageKit, AppStream, pacman -Qo/-F, pkgfile

Family
: other

Types
: a need named as a command, a file or a pkg-config name, resolved by the distro to its package

Activity
: dnf5, apt, PackageKit 1.4.1 (2026-11-20), AppStream 1.2.3 (seen 2026-12-07)

Cost
: no cross-distro table maps a need to each distro's package

Stance
: learn

Why
: The owner of 'which package gives X' already exists in every distro; on our Arch machine pacman answered 8 of 9 of osctrl's needs (measures.md)

Sources
: distro-provides, packagekit-appstream-provides, arch-no-automation

Checked on
: 2026-12-07

Runtime
: each distro's own tools

With rust
: beside

Purpose
: systems

Maturity
: production

Satisfied by
: reads-only


<a id="sbcl"></a>
### SBCL (Steel Bank Common Lisp)

Family
: lisp

Types
: the default CL; monthly releases; type inference from declarations

Activity
: sbcl-2.6.11 2026-11-29; last commit 2026-12-07 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native code, own compiler

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: production

Users
: Google Flights QPX (ex-ITA); Kandria game (2023)

Home
: https://www.sbcl.org/


<a id="ccl"></a>
### Clozure CL

Family
: lisp

Types
: fast compiler, good macOS/ObjC bridge; ACL2 often built on it

Licence
: Apache-2.0

Activity
: v1.14 2026-10-28; last commit 2026-12-05 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native code, own compiler

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/Clozure/ccl


<a id="ecl"></a>
### ECL (Embeddable Common Lisp)

Family
: lisp

Types
: CL as a C library; compiles to C; runs on Android/iOS/WASM

Activity
: 26.5.5 2026-05-05; last commit 2026-11-20 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via C, also bytecode

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: stable

Home
: https://ecl.common-lisp.dev/


<a id="abcl"></a>
### ABCL (Armed Bear Common Lisp)

Family
: lisp

Types
: full CL on the JVM with Java interop

Activity
: 1.9.2 (date not read); last commit 2026-11-28 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JVM

Lineage
: common-lisp

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://abcl.org/


<a id="clisp"></a>
### GNU CLISP

Family
: lisp

Types
: bytecode CL; commits continue but no release in 16 years

Activity
: last release 2.49 2010-07-07; last commit 2026-12-07 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own bytecode VM in C

Lineage
: common-lisp

Memory
: own-vm

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://gitlab.com/gnu-clisp/clisp


<a id="gcl"></a>
### GCL (GNU Common Lisp)

Family
: lisp

Types
: compiles through C; old Kyoto CL lineage

Activity
: 2.7.1 2025-04-11 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via C

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Users
: Maxima and ACL2 builds historically

Home
: https://www.gnu.org/software/gcl/


<a id="allegro-cl"></a>
### Allegro CL

Family
: lisp

Types
: commercial CL from Franz; ARM on Mac and Linux

Activity
: 11.0 (date not read) (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native code, commercial

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: production

Users
: AllegroGraph (Franz Inc.)

Home
: https://franz.com/products/allegro-common-lisp/


<a id="lispworks"></a>
### LispWorks

Family
: lisp

Types
: commercial CL with CAPI GUI; 8.1 adds GTK+3 and Wayland

Activity
: 8.1.2 Personal Edition 2025-12-18 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native code, commercial

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://www.lispworks.com/


<a id="clasp"></a>
### Clasp

Family
: lisp

Types
: CL on LLVM that links C++ libraries directly

Activity
: 3.0.1 2026-06-24; last commit 2026-12-02 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via LLVM, C++ interop

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Users
: Cando molecular design (Schafmeister lab)

Home
: https://github.com/clasp-developers/clasp


<a id="sicl"></a>
### SICL

Family
: lisp

Types
: fresh modular CL; its parts (Eclector, Cleavir, Trucler) reused by Clasp and others

Activity
: no release; last commit 2026-08-30 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native, bootstrapped on a host CL

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: teaching-and-research

Maturity
: experimental

Home
: https://github.com/robert-strandh/SICL


<a id="jscl"></a>
### JSCL

Family
: lisp

Types
: CL-to-JS compiler bootstrapped from CL; partial CL

Licence
: GPL-3.0

Activity
: v0.9.0-alpha.0 2026-01-21; last commit 2026-11-18 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JavaScript

Lineage
: common-lisp

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/jscl-project/jscl


<a id="coalton"></a>
### Coalton

Family
: lisp

Types
: Hindley-Milner with type classes, embedded in CL; mixes with untyped CL

Licence
: MIT

Activity
: no Coalton release (pre-1.0); last commit 2026-12-03 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: inside Common Lisp (SBCL)

Lineage
: common-lisp

Memory
: gc-native

Typing
: static

Purpose
: proof-and-types

Maturity
: stable

Users
: HRL Laboratories quantum compiler work

Home
: https://github.com/coalton-lang/coalton


<a id="acl2"></a>
### ACL2

Family
: lisp

Types
: applicative CL subset that is also a theorem prover; programs and proofs together

Activity
: tag post-8.7-for-debian-gcl 2026-05-16; last commit 2026-12-06 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: on a host CL (CCL, SBCL)

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: proof-and-types

Maturity
: production

Users
: AMD, Intel, Centaur: hardware verification

Home
: https://github.com/acl2/acl2


<a id="mezzano"></a>
### Mezzano

Family
: lisp

Types
: whole OS in CL: one address space, live objects, no Unix underneath

Licence
: MIT

Activity
: demo5 2020-07-24; last commit 2026-11-23 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: bare metal x86-64 / arm64

Lineage
: common-lisp

Memory
: gc-native

Typing
: dynamic

Purpose
: configuration-and-os

Maturity
: experimental

Home
: https://github.com/froggey/Mezzano


<a id="chez-scheme"></a>
### Chez Scheme

Family
: lisp

Types
: R6RS, among the fastest Schemes; nanopass compiler

Licence
: Apache-2.0

Activity
: v10.4.1 2026-05-12; last commit 2026-12-03 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native code, own compiler

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: production

Users
: Racket CS backend; Cisco

Home
: https://github.com/cisco/ChezScheme


<a id="typed-racket"></a>
### Typed Racket

Family
: lisp

Types
: sound gradual typing with occurrence typing; contracts at typed/untyped edges

Activity
: v9.3 2026-08-10; last commit 2026-11-12 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: on Racket

Lineage
: scheme

Memory
: gc-native

Typing
: gradual

Purpose
: proof-and-types

Maturity
: stable

Home
: https://github.com/racket/typed-racket


<a id="rhombus"></a>
### Rhombus

Family
: lisp

Types
: Racket's macro power with infix, shrubbery-notation syntax

Activity
: tag v1.0 2026-06-21; last commit 2026-12-03 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: on Racket

Lineage
: lisp-like

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/racket/rhombus

Holds
: Racket's core forms and syntax objects

Views
: one-way


<a id="zuo"></a>
### Zuo

Family
: lisp

Types
: tiny Racket for build scripts; replaces make logic

Activity
: tag v1.16 2026-08-20; last commit 2026-10-23 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: single C file

Lineage
: scheme

Memory
: interpreter

Typing
: dynamic

Purpose
: scripting

Maturity
: production

Users
: Racket's build system

Home
: https://github.com/racket/zuo


<a id="guix"></a>
### GNU Guix

Family
: lisp

Types
: package manager and OS configured as Scheme data and code

Activity
: 1.5.0 2026-01-22 (from this base's earlier read) (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Guile

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: configuration-and-os

Maturity
: production

Users
: Guix System users; HPC centres (Guix-HPC)

Home
: https://guix.gnu.org/


<a id="hoot"></a>
### Guile Hoot

Family
: lisp

Types
: Scheme to Wasm GC compiler with its own Wasm toolchain in Scheme

Activity
: v0.10.0 2026-10-28; last commit 2026-12-03 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: WebAssembly with GC

Lineage
: scheme

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: young

Users
: Spritely Goblins in the browser

Home
: https://codeberg.org/spritely/hoot


<a id="gambit"></a>
### Gambit Scheme

Family
: lisp

Types
: portable compiler to C; strong threads and FFI

Activity
: tag v4.9.8 2026-08-09; last commit 2026-11-26 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via C, also JS and others

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Users
: Gerbil; Jazz Scheme

Home
: https://github.com/gambit/gambit


<a id="gerbil"></a>
### Gerbil Scheme

Family
: lisp

Types
: Racket-style modules and macros on Gambit, aimed at systems programming

Licence
: LGPL-2.1

Activity
: v0.18.2 2026-04-03; last commit 2026-05-02 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: on Gambit, native via C

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: systems

Maturity
: stable

Home
: https://github.com/mighty-gerbils/gerbil


<a id="chicken"></a>
### CHICKEN Scheme

Family
: lisp

Types
: Cheney-on-the-MTA compile to C; large egg library; 6.x is R7RS

Activity
: 6.1.0 2026-11-05 (release directory date) (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via C

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://call-cc.org/


<a id="gauche"></a>
### Gauche

Family
: lisp

Types
: R7RS scripting engine, fast start; no release since 2024-04 but daily commits

Activity
: 0.9.15 2024-04-23; last commit 2026-12-06 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in C

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: scripting

Maturity
: stable

Home
: https://practical-scheme.net/gauche/


<a id="chibi-scheme"></a>
### Chibi-Scheme

Family
: lisp

Types
: small R7RS reference-quality implementation for embedding in C

Activity
: 0.12 2026-03-18; last commit 2026-11-30 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in C

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: stable

Home
: https://github.com/ashinn/chibi-scheme


<a id="bigloo"></a>
### Bigloo

Family
: lisp

Types
: optimising Scheme compiler with optional type annotations

Activity
: v4.7b 2026-09-30; last commit 2026-09-15 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via C, also JVM

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Users
: Hop / Hop.js (Inria)

Home
: https://github.com/manuel-serrano/bigloo


<a id="cyclone"></a>
### Cyclone

Family
: lisp

Types
: R7RS to C with Cheney-on-the-MTA and concurrent GC for native threads

Licence
: MIT

Activity
: v0.36.0 2024-02-13; last commit 2026-03-13 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via C

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/justinethier/cyclone


<a id="loko"></a>
### Loko Scheme

Family
: lisp

Types
: R6RS/R7RS compiled to machine code; can boot without an OS

Activity
: v0.13.1 2026-11-29 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native amd64, Linux or bare metal

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: systems

Maturity
: stable

Home
: https://gitlab.com/weinholt/loko


<a id="mit-scheme"></a>
### MIT/GNU Scheme

Family
: lisp

Types
: the SICP Scheme; Edwin editor

Activity
: 12.1 2023-01-07 (release directory date) (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native code, own compiler

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: teaching-and-research

Maturity
: stable

Users
: SICP / MIT courses

Home
: https://www.gnu.org/software/mit-scheme/


<a id="kawa"></a>
### Kawa

Family
: lisp

Types
: Scheme compiled to JVM bytecode with optional type declarations

Activity
: 3.1.1 2020-01-16; last commit 2026-09-19 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JVM

Lineage
: scheme

Memory
: host-runtime

Typing
: gradual

Purpose
: general

Maturity
: stable

Home
: https://www.gnu.org/software/kawa/


<a id="s7"></a>
### s7

Family
: lisp

Types
: embeddable Scheme in one C file, first-class environments

Activity
: s7.tar.gz Last-Modified 2026-12-05 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: C, one file

Lineage
: scheme

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: production

Users
: Snd sound editor; Common Music; Radium tracker

Home
: https://ccrma.stanford.edu/software/s7/


<a id="tinyscheme"></a>
### TinyScheme

Family
: lisp

Types
: tiny embeddable R5RS interpreter; lives on in forks

Activity
: 1.42 2020-05-30 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: C

Lineage
: scheme

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: dormant

Users
: GIMP Script-Fu (forked copy)

Home
: https://tinyscheme.sourceforge.net/


<a id="stklos"></a>
### STklos

Family
: lisp

Types
: R7RS with CLOS-like object system; many SRFIs

Licence
: GPL-2.0

Activity
: version-26.0 2026-02-10; last commit 2026-12-05 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in C

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/egallesio/STklos


<a id="sagittarius"></a>
### Sagittarius Scheme

Family
: lisp

Types
: R6RS/R7RS with large crypto and network library

Activity
: v0.9.15 2026-08-20; last commit 2026-12-02 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in C

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/ktakashi/sagittarius-scheme


<a id="ypsilon"></a>
### Ypsilon

Family
: lisp

Types
: R6RS/R7RS; README names LLVM-based features

Licence
: BSD-2-Clause

Activity
: v2.0.8 2022-04-16; last commit 2026-05-04 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in C++

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/fujita-y/ypsilon


<a id="larceny"></a>
### Larceny

Family
: lisp

Types
: R7RS/R6RS research compiler; GC research lineage

Activity
: v2.0.1 2026-11-29; last commit 2026-12-05 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native code (x86, ARM)

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: teaching-and-research

Maturity
: stable

Home
: https://github.com/larcenists/larceny


<a id="scheme48"></a>
### Scheme 48

Family
: lisp

Types
: VM written in Pre-Scheme; base of scsh

Activity
: 1.9.3 2024-11 (month from site) (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM written in Pre-Scheme

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: teaching-and-research

Maturity
: stable

Home
: https://s48.org/


<a id="scsh"></a>
### scsh (Scheme Shell)

Family
: lisp

Types
: Unix process and pipe notation embedded in Scheme; the classic Lisp shell

Activity
: last commit 2024-03-10 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: on Scheme 48

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: scripting

Maturity
: dormant

Home
: https://github.com/scheme/scsh


<a id="schemesh"></a>
### schemesh

Family
: lisp

Types
: interactive Unix shell and Scheme REPL fused; shell syntax and Lisp mix

Licence
: GPL-2.0

Activity
: v1.0.3 2026-11-28; last commit 2026-12-03 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: on Chez Scheme

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: scripting

Maturity
: young

Home
: https://github.com/cosmos72/schemesh


<a id="stalin"></a>
### Stalin

Family
: lisp

Types
: aggressive whole-program optimising R4RS compiler; showed how fast Scheme can be

Activity
: not read (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: whole-program compiler to C

Lineage
: scheme

Memory
: gc-native

Typing
: dynamic

Purpose
: teaching-and-research

Maturity
: historical

Home
: https://engineering.purdue.edu/~qobi/


<a id="foment"></a>
### Foment

Family
: lisp

Types
: R7RS implementation; full Unicode and threads

Licence
: MIT

Activity
: v0.4.1 tag; last commit 2022-09-07 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: C++

Lineage
: scheme

Memory
: interpreter

Typing
: dynamic

Purpose
: general

Maturity
: dormant

Home
: https://github.com/leftmike/foment


<a id="owl-lisp"></a>
### Owl Lisp

Family
: lisp

Types
: purely functional Scheme: no mutation

Activity
: v0.2.2 2023-10-28; last commit 2026-09-05 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in C, or compiled to C

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://gitlab.com/owl-lisp/owl


<a id="unsyntax"></a>
### Unsyntax

Family
: lisp

Types
: portable R7RS expander with syntax-case (Marc Nieper-Wisskirchen)

Activity
: v0.0.3 2020-10-18; last commit 2021-09-01 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: runs on an R7RS Scheme

Lineage
: scheme

Memory
: host-runtime

Typing
: dynamic

Purpose
: teaching-and-research

Maturity
: dormant

Home
: https://gitlab.com/nieper/unsyntax


<a id="ribbit"></a>
### Ribbit

Family
: lisp

Types
: R4RS in a few KB; the VM is rewritten per target

Licence
: BSD-3-Clause

Activity
: v1.0.0 2023-07-27; last commit 2026-09-29 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: tiny VM ported to ~25 host languages

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: teaching-and-research

Maturity
: stable

Home
: https://github.com/udem-dlteam/ribbit


<a id="lips"></a>
### LIPS

Family
: lisp

Types
: Scheme in the browser and Node with JS interop

Activity
: 1.0.0-beta.24 2026-11-21 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JavaScript

Lineage
: scheme

Memory
: host-runtime

Typing
: dynamic

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/jcubic/lips


<a id="biwascheme"></a>
### BiwaScheme

Family
: lisp

Types
: Scheme interpreter in JS

Licence
: MIT

Activity
: v0.8.3 2025-09-01; last commit 2026-09-10 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JavaScript

Lineage
: scheme

Memory
: host-runtime

Typing
: dynamic

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/biwascheme/biwascheme


<a id="schism"></a>
### Schism

Family
: lisp

Types
: self-hosting Scheme to Wasm compiler (Google); superseded in spirit by Hoot

Licence
: Apache-2.0

Activity
: archived; last commit 2021-08-30 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: WebAssembly

Lineage
: scheme

Memory
: host-runtime

Typing
: dynamic

Purpose
: teaching-and-research

Maturity
: dormant

Home
: https://github.com/google/schism


<a id="femtolisp"></a>
### femtolisp

Family
: lisp

Types
: small fast Scheme-like Lisp; lives on inside Julia

Licence
: BSD-3-Clause

Activity
: last commit 2019-06 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in C

Lineage
: scheme

Memory
: own-vm

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: dormant

Users
: Julia's front end (vendored copy)

Home
: https://github.com/JeffBezanson/femtolisp


<a id="scheme-rs"></a>
### scheme-rs

Family
: lisp

Types
: embedded Scheme for async Rust; tiny use (hundreds of downloads)

Licence
: MPL-2.0

Activity
: 0.2.0 2026-05-06 (crates.io); last commit 2026-11-24 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Rust process

Lineage
: scheme

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: young

Home
: https://github.com/maplant/scheme-rs


<a id="hackett"></a>
### Hackett

Family
: lisp

Types
: Haskell-like typed Lisp with macros that see types; says WIP

Licence
: ISC

Activity
: last commit 2020-08-16 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: on Racket

Lineage
: other-lisp

Memory
: gc-native

Typing
: static

Purpose
: proof-and-types

Maturity
: dormant

Home
: https://github.com/lexi-lambda/hackett


<a id="clojure"></a>
### Clojure

Family
: lisp

Types
: persistent immutable data, REPL-driven; strong Java interop

Activity
: 1.12.8 2026-12-02; 1.13.0-alpha12 2026-12-04 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JVM

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: production

Users
: Nubank

Home
: https://clojure.org/


<a id="clojurescript"></a>
### ClojureScript

Family
: lisp

Types
: Clojure compiled to JS

Licence
: EPL-1.0

Activity
: r1.12.145 2026-05-07; last commit 2026-12-06 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JavaScript (Google Closure)

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: production

Users
: Logseq

Home
: https://github.com/clojure/clojurescript


<a id="clojure-clr"></a>
### ClojureCLR

Family
: lisp

Types
: official Clojure port to .NET

Activity
: tag clojure-1.13.0-alpha8 2026-10-02; last push 2026-11-17 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: CLR (.NET)

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/clojure/clojure-clr


<a id="babashka"></a>
### Babashka

Family
: lisp

Types
: fast-starting Clojure for shell scripts

Licence
: EPL-1.0

Activity
: v1.13.230 2026-11-19 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native binary (GraalVM), SCI interpreter

Lineage
: clojure

Memory
: interpreter

Typing
: dynamic

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/babashka/babashka


<a id="sci"></a>
### SCI (Small Clojure Interpreter)

Family
: lisp

Types
: configurable Clojure interpreter for DSLs and sandboxed eval

Licence
: EPL-1.0

Activity
: v0.15.60 2026-11-17 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JVM, JS or GraalVM native

Lineage
: clojure

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: stable

Users
: Babashka, nbb, Clerk

Home
: https://github.com/babashka/sci


<a id="jank"></a>
### jank

Family
: lisp

Types
: Clojure dialect with C++ interop and JIT; alpha; startup regression named on its blog 2026-03

Licence
: MPL-2.0

Activity
: no release (alpha); last commit 2026-11-27 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via LLVM, C++ interop

Lineage
: clojure

Memory
: gc-native

Typing
: dynamic

Purpose
: general

Maturity
: experimental

Home
: https://github.com/jank-lang/jank


<a id="basilisp"></a>
### Basilisp

Family
: lisp

Types
: Clojure-compatible(-ish) on Python with Python interop

Licence
: EPL-1.0

Activity
: v0.5.1 2026-04-09; last commit 2026-11-22 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Python 3

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/basilisp-lang/basilisp


<a id="squint"></a>
### Squint

Family
: lisp

Types
: light ClojureScript dialect using native JS data structures

Licence
: EPL-1.0

Activity
: v0.16.214 2026-11-15; last commit 2026-12-03 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JavaScript (ES modules)

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/squint-cljs/squint


<a id="cherry"></a>
### Cherry

Family
: lisp

Types
: ClojureScript to ES6 modules without Closure; says experimental

Activity
: v0.6.38 2026-08-10; tag v0.6.39 2026-11-30 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JavaScript (ES modules)

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: experimental

Home
: https://github.com/squint-cljs/cherry


<a id="clojuredart"></a>
### ClojureDart

Family
: lisp

Types
: Clojure for Flutter apps

Activity
: 0.9.20261002 2026-10-02; last commit 2026-11-09 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Dart / Flutter

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/Tensegritics/ClojureDart


<a id="let-go"></a>
### let-go

Family
: lisp

Types
: almost-Clojure in Go, boots in ~7 ms (HN 2026-05)

Licence
: MIT

Activity
: v1.13.0 2026-09-20; last commit 2026-12-04 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in Go

Lineage
: clojure

Memory
: own-vm

Typing
: dynamic

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/nooga/let-go


<a id="glojure"></a>
### Glojure

Family
: lisp

Types
: Clojure interpreter hosted on Go with Go interop

Licence
: EPL-1.0

Activity
: v0.7.25 2026-11-20; last commit 2026-12-07 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Go

Lineage
: clojure

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: young

Home
: https://github.com/glojurelang/glojure


<a id="joker"></a>
### Joker

Family
: lisp

Types
: small Clojure interpreter, also a linter and formatter

Licence
: EPL-1.0

Activity
: v1.10.0 2026-08-23 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Go

Lineage
: clojure

Memory
: interpreter

Typing
: dynamic

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/candid82/joker


<a id="clojerl"></a>
### Clojerl

Family
: lisp

Types
: unofficial Clojure on the Erlang VM

Licence
: EPL-1.0

Activity
: tag 0.9.1 2026-11-07; last commit 2026-11-08 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: BEAM (Erlang VM)

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/clojerl/clojerl


<a id="phel"></a>
### Phel

Family
: lisp

Types
: Clojure-inspired Lisp compiling to PHP

Licence
: MIT

Activity
: v0.54.0 2026-10-04; tag v1.0.0-rc3 2026-11-15 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: PHP

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/phel-lang/phel-lang


<a id="ferret"></a>
### Ferret

Family
: lisp

Types
: Clojure subset for microcontrollers and real-time control

Licence
: BSD-2-Clause

Activity
: last commit 2020-01-29 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: compiles to C++ (reference counting)

Lineage
: clojure

Memory
: gc-native

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: dormant

Home
: https://github.com/nakkaya/ferret


<a id="typed-clojure"></a>
### Typed Clojure

Family
: lisp

Types
: optional type system checked over ordinary Clojure

Licence
: EPL-1.0

Activity
: tag 1.4.0 2026-07-01; last push 2026-11-15 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JVM (checker over Clojure)

Lineage
: clojure

Memory
: host-runtime

Typing
: gradual

Purpose
: proof-and-types

Maturity
: stable

Home
: https://github.com/typedclojure/typedclojure


<a id="edn"></a>
### EDN (Extensible Data Notation)

Family
: lisp

Types
: Clojure's data syntax with tagged literals; spec frozen, readers in many languages

Activity
: spec last commit 2014-01-08 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: data notation, read by many languages

With rust
: inside

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: data-and-facts

Maturity
: production

Users
: Datomic; Clojure deps.edn

Home
: https://github.com/edn-format/edn


<a id="emacs-lisp"></a>
### Emacs Lisp

Family
: lisp

Types
: the Lisp most people meet; bytecode plus native compilation; dynamic and lexical binding

Licence
: GPL-3.0

Activity
: Emacs 31.1 2026-08-24; 31.2-rc1 tag 2026-11-28 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: bytecode VM in C, native-comp via libgccjit

Lineage
: other-lisp

Memory
: own-vm

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: production

Users
: GNU Emacs and its package archives

Home
: https://www.gnu.org/software/emacs/


<a id="fennel"></a>
### Fennel

Family
: lisp

Types
: compiles to plain Lua with no runtime

Licence
: MIT

Activity
: 1.6.1 2025-12-30 (GitHub mirror tag); last commit 2026-02-08 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Lua

Lineage
: other-lisp

Memory
: host-runtime

Typing
: dynamic

Purpose
: scripting

Maturity
: production

Users
: TIC-80; LOVE games; Neovim configs

Home
: https://fennel-lang.org/


<a id="urn"></a>
### Urn

Family
: lisp

Types
: Lisp to Lua with optimiser

Licence
: BSD-3-Clause

Activity
: archived; last commit 2019-01-08 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Lua

Lineage
: other-lisp

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: dormant

Home
: https://github.com/SquidDev/urn


<a id="lfe"></a>
### LFE (Lisp Flavoured Erlang)

Family
: lisp

Types
: Lisp-2 on the Erlang VM with OTP

Licence
: Apache-2.0

Activity
: v2.2.2 2026-08-05 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: BEAM

Lineage
: other-lisp

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/lfe/lfe


<a id="hy"></a>
### Hy

Family
: lisp

Types
: Lisp that compiles to Python AST

Activity
: 1.3.1 2026-07-31; last commit 2026-11-27 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Python

Lineage
: other-lisp

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://github.com/hylang/hy


<a id="rlisp"></a>
### rlisp (Rust but Lisp)

Family
: lisp

Types
: s-expressions to Rust: Rust ownership plus Lisp macros; README: weekend project

Activity
: no release; last commit 2026-11-06 (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: generates Rust source

Lineage
: lisp-like

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: experimental

Home
: https://github.com/ThatXliner/rust-but-lisp


<a id="scopes"></a>
### Scopes

Family
: lisp

Types
: retargetable Lisp-like language with borrow checking, compiles for CPU and GPU (SPIR-V); state not read today

Activity
: not read (hg.sr.ht answered 502) (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via LLVM, also SPIR-V

Lineage
: other-lisp

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: stable

Home
: https://hg.sr.ht/~duangle/scopes


<a id="cakelisp"></a>
### Cakelisp

Family
: lisp

Types
: C++ semantics in s-expressions with compile-time code generation, no runtime; state not read today

Activity
: not read (site timed out) (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: generates C/C++

Lineage
: lisp-like

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: stable

Home
: https://macoy.me/code/macoy/cakelisp


<a id="dale"></a>
### Dale

Family
: lisp

Types
: Lisp-flavoured C: manual memory, macros, no GC

Licence
: BSD-3-Clause

Activity
: 0.3 2021-01-16; last commit 2024-10-20 (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native via LLVM

Lineage
: lisp-like

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: dormant

Home
: https://github.com/tomhrr/dale


<a id="extempore"></a>
### Extempore (xtlang)

Family
: lisp

Types
: live coding: GC-free typed xtlang plus a Scheme, hot-swapped at runtime

Activity
: v0.13.0 2026-11-27 (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: xtlang via LLVM; Scheme side interpreted

Lineage
: other-lisp

Memory
: no-gc

Typing
: static

Purpose
: general

Maturity
: stable

Users
: live-coding music performers

Home
: https://github.com/digego/extempore


<a id="opengoal"></a>
### GOAL / OpenGOAL

Family
: lisp

Types
: Naughty Dog's game Lisp revived as a compiler to run the original game code

Licence
: ISC

Activity
: v0.3.9 2026-10-15; last commit 2026-11-28 (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native x86-64 (PC port of a PS2 language)

Lineage
: other-lisp

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: production

Users
: Jak and Daxter (Naughty Dog, 2001); OpenGOAL PC port players

Home
: https://github.com/open-goal/jak-project


<a id="isle"></a>
### ISLE (Cranelift)

Family
: lisp

Types
: typed s-expression term-rewriting DSL compiled into Rust; a Lisp syntax inside a Rust compiler

Activity
: cranelift-isle 0.139.0-rc.1 2026-12-05 (crates.io) (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: generates Rust

Lineage
: lisp-like

Memory
: no-gc

Typing
: static

Purpose
: systems

Maturity
: production

Users
: Cranelift / Wasmtime instruction selection

Home
: https://github.com/bytecodealliance/wasmtime/tree/main/cranelift/isle


<a id="shen"></a>
### Shen

Family
: lisp

Types
: optional sequent-calculus type system and Prolog built in; shen-cl repo calls itself unmaintained

Licence
: BSD-3-Clause

Activity
: shen-cl v3.2.0 2026-10-16; last commit 2026-12-04 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: many hosts via KLambda (CL, Scheme, JS, ...)

Lineage
: other-lisp

Memory
: host-runtime

Typing
: gradual

Purpose
: proof-and-types

Maturity
: stable

Home
: https://shenlanguage.org/


<a id="pixie"></a>
### Pixie

Family
: lisp

Types
: small Clojure-like Lisp with a tracing JIT

Licence
: GPL-3.0

Activity
: last commit 2017-10-05 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: RPython VM with JIT

Lineage
: clojure

Memory
: own-vm

Typing
: dynamic

Purpose
: general

Maturity
: dormant

Home
: https://github.com/pixie-lang/pixie


<a id="arc"></a>
### Arc (and Anarki)

Family
: lisp

Types
: Paul Graham's terse Lisp; Anarki is the community fork

Activity
: arc3.1 2009-08-04; Anarki last commit 2025-05-26 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Racket

Lineage
: other-lisp

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: historical

Users
: Hacker News (written in Arc)

Home
: https://github.com/arclanguage/anarki


<a id="newlisp"></a>
### newLISP

Family
: lisp

Types
: scripting Lisp with ORO memory (one reference only), no GC; state not read today

Activity
: not read (newlisp.org did not resolve 2026-12-07) (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: C

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: scripting

Maturity
: dormant

Home
: http://www.newlisp.org/


<a id="picolisp"></a>
### PicoLisp

Family
: lisp

Types
: tiny interpreter with built-in database and Prolog (Pilog)

Activity
: picoLisp-26.9 release; pil21 last commit 2026-12-02 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: interpreter built via LLVM IR

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: general

Maturity
: stable

Home
: https://software-lab.de/down.html


<a id="lux"></a>
### Lux

Family
: lisp

Types
: statically typed functional Lisp with type-level macros

Licence
: Apache-2.0

Activity
: 0.9.0 2025-11-01; last commit 2026-12-04 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JVM, also JS, Python, Lua, Ruby

Lineage
: other-lisp

Memory
: host-runtime

Typing
: static

Purpose
: general

Maturity
: stable

Home
: https://github.com/LuxLang/lux


<a id="opendylan"></a>
### Open Dylan

Family
: lisp

Types
: Lisp semantics with infix syntax; multiple dispatch, optional types

Activity
: v2026.2.0 2026-07-10; last commit 2026-11-13 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: gc-native): A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: native code (own backend, LLVM)

Lineage
: lisp-like

Memory
: gc-native

Typing
: gradual

Purpose
: general

Maturity
: stable

Home
: https://opendylan.org/


<a id="lone"></a>
### Lone

Family
: lisp

Types
: Lisp interpreter making Linux system calls directly, no libc; public since 2023-02, no release

Licence
: AGPL-3.0

Activity
: no release; last commit 2026-06-17 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: freestanding on the Linux kernel, no libc

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: systems

Maturity
: experimental

Home
: https://github.com/lone-lang/lone


<a id="tulisp"></a>
### tulisp

Family
: lisp

Types
: Emacs-Lisp-like embeddable interpreter for Rust; few downloads

Licence
: GPL-3.0

Activity
: 0.32.0 2026-10-09 (crates.io) (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Rust process

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: stable

Home
: https://github.com/shsms/tulisp


<a id="ketos"></a>
### Ketos

Family
: lisp

Types
: scripting and extension Lisp for Rust programs

Licence
: Apache-2.0

Activity
: 0.12.0 2019-12-25 (crates.io); last commit 2020-01-17 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Rust process (bytecode VM)

Lineage
: other-lisp

Memory
: own-vm

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: dormant

Home
: https://github.com/murarth/ketos


<a id="rust-lisp"></a>
### rust_lisp

Family
: lisp

Types
: small Rust-embeddable Lisp; no crate release since 2022

Licence
: MIT

Activity
: 0.18.0 2022-12-24 (crates.io); last commit 2025-09-22 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Rust process

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: stable

Home
: https://github.com/brundonsmith/rust_lisp


<a id="gamelisp"></a>
### GameLisp

Family
: lisp

Types
: Lisp for scripting Rust games, GC tuned for frame budgets

Licence
: Apache-2.0

Activity
: last commit 2022-03-08 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Rust process

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: dormant

Home
: https://github.com/fleabitdev/glsp


<a id="glisp"></a>
### glisp

Family
: lisp

Types
: Lisp in Go; zygomys is its continued fork

Licence
: BSD-2-Clause

Activity
: 0.4.0 tag; last commit 2016-01-28 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in Go

Lineage
: other-lisp

Memory
: own-vm

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: dormant

Home
: https://github.com/zhemao/glisp


<a id="zygomys"></a>
### zygomys

Family
: lisp

Types
: scripting that composes Go struct trees, then calls compiled Go

Licence
: BSD-2-Clause

Activity
: tag v9.6.4 2026-10-13 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: own VM in Go

Lineage
: other-lisp

Memory
: own-vm

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: stable

Home
: https://github.com/glycerine/zygomys


<a id="ulisp"></a>
### uLisp

Family
: lisp

Types
: Lisp REPL on microcontrollers with a few KB RAM

Licence
: MIT

Activity
: last commit 2026-03-02 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: C on Arduino and other microcontrollers

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: stable

Home
: http://www.ulisp.com/


<a id="lispbm"></a>
### LispBM

Family
: lisp

Types
: concurrent Lisp for microcontrollers with message passing

Licence
: GPL-3.0

Activity
: tag 0.41.0 2026-10-16; last commit 2026-12-06 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: C, embedded (ChibiOS, Zephyr, bare metal)

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: production

Users
: VESC motor controller firmware

Home
: https://github.com/svenssonjoel/lispBM


<a id="autolisp"></a>
### AutoLISP

Family
: lisp

Types
: CAD automation Lisp since 1986

Activity
: not read (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: inside AutoCAD

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: production

Users
: AutoCAD users

Home
: https://www.autodesk.com/


<a id="cadence-skill"></a>
### Cadence SKILL

Family
: lisp

Types
: proprietary Lisp extension language of chip-design tools

Activity
: not read (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: interpreter): A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: inside Cadence EDA tools

Lineage
: other-lisp

Memory
: interpreter

Typing
: dynamic

Purpose
: embedded-in-host

Maturity
: production

Users
: Cadence Virtuoso chip design flows

Home
: https://www.cadence.com/


<a id="wisp"></a>
### Wisp

Family
: lisp

Types
: little Clojure-like Lisp compiled to JS

Activity
: 0.11.1 2018-08-24; last commit 2019-12-27 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: JavaScript

Lineage
: clojure

Memory
: host-runtime

Typing
: dynamic

Purpose
: general

Maturity
: dormant

Home
: https://github.com/wisp-lang/wisp


<a id="medley-interlisp"></a>
### Medley Interlisp

Family
: lisp

Types
: Xerox Interlisp-D environment revived; image-based residential system

Licence
: MIT

Activity
: release medley-261130 2026-12-02 (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Maiko VM in C (emulated Lisp machine)

Lineage
: other-lisp

Memory
: own-vm

Typing
: dynamic

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://github.com/Interlisp/medley


<a id="genera"></a>
### Symbolics Genera

Family
: lisp

Types
: the Lisp machine OS: every object live and inspectable; commercial, closed

Activity
: not read (seen 2026-12-07)

Stance
: leave

Why
: by its group (memory: own-vm): A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Lisp machine; Portable Genera emulates Ivory

Lineage
: other-lisp

Memory
: own-vm

Typing
: dynamic

Purpose
: configuration-and-os

Maturity
: historical

Home
: https://en.wikipedia.org/wiki/Genera_(operating_system)


<a id="lexpr"></a>
### lexpr / serde-lexpr

Family
: lisp

Types
: Lisp data values and serde mapping in Rust; ~73k recent downloads

Licence
: MIT OR Apache-2.0

Activity
: lexpr 0.2.7 2023-03-16 (crates.io); last commit 2026-10-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: Rust crates

Lineage
: lisp-like

Memory
: no-gc

Typing
: static

Purpose
: data-and-facts

Maturity
: stable

Home
: https://github.com/rotty/lexpr-rs


<a id="canonical-sexp"></a>
### Canonical S-expressions (csexp)

Family
: lisp

Types
: length-prefixed binary-safe s-expressions; one canonical byte form

Activity
: not read (seen 2026-12-07)

Stance
: learn

Why
: by its group (memory: no-gc): Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks

Checked on
: 2026-12-07

Runtime
: data notation (Rivest)

Lineage
: lisp-like

Memory
: no-gc

Typing
: dynamic

Purpose
: data-and-facts

Maturity
: production

Users
: SPKI; libgcrypt key data (gcry_sexp)

Home
: https://people.csail.mit.edu/rivest/Sexp.txt


<a id="nix-shebang"></a>
### Nix shebang (nix-shell -p / nix shell)

Family
: declared-needs

Types
: Declares programs and libraries per script; no users, files or services. Not pinned without -I; the new CLI is marked experimental

Licence
: LGPL-2.1

Activity
: Nix tag 2.36.0, commit 2026-11-18 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C++ (Nix)

Purpose
: scripting

Maturity
: production

Home
: https://github.com/NixOS/nix

Satisfied by
: own-store


<a id="guix-shell"></a>
### guix shell (shebang, manifest.scm)

Family
: declared-needs

Types
: Declares packages per script or manifest, pinned with time-machine. Limits: the kernel's 127-byte shebang; the first time-machine run is slow

Activity
: v1.5.0 tag 2026-01-21; Codeberg activity 2026-12-07 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Guile Scheme

Purpose
: scripting

Maturity
: production

Home
: https://codeberg.org/guix/guix

Satisfied by
: own-store

Boundary
: linux-namespaces

Declares
: a manifest of packages; --container gives the process only their closure, --emulate-fhs an ordinary FHS

Swap
: restart

Broke
: a second owner of programs beside the distro (decision 2026-12-07-needs-declared-once-made-true-by-their-owners); pinned by channels or time-machine, swapped on the next start


<a id="pkgx"></a>
### pkgx

Family
: declared-needs

Types
: Shebang +pkg declares programs from pkgx's own collection, not the distro's; its docs call a pkgx shebang somewhat limiting

Licence
: Apache-2.0

Activity
: v2.11.1 2026-11-20 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/pkgxdev/pkgx

Satisfied by
: own-store


<a id="pixi"></a>
### pixi

Family
: declared-needs

Types
: pixi.toml declares conda-forge programs and libraries, locked per project. [system-requirements] only constrains the solver and is deprecated

Licence
: BSD-3-Clause

Activity
: v0.86.0 2026-12-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: stable

Home
: https://github.com/prefix-dev/pixi

Satisfied by
: own-store


<a id="conda"></a>
### conda (environment.yml)

Family
: declared-needs

Types
: Declares programs and libraries per environment from conda channels. Kept beside the distro; no system state

Activity
: 26.10.0 2026-11-06 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: general

Maturity
: production

Home
: https://github.com/conda/conda

Satisfied by
: own-store


<a id="rattler"></a>
### rattler (Rust crates)

Family
: declared-needs

Types
: A library that solves and installs conda environments from Rust: the one crate that satisfies non-Rust programs from a program. conda-forge only

Licence
: BSD-3-Clause

Activity
: crate 0.55.11 2026-12-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: stable

Users
: pixi

Home
: https://github.com/conda/rattler

Satisfied by
: own-store


<a id="homebrew-brewfile"></a>
### Homebrew Brewfile (also on Linux)

Family
: declared-needs

Types
: Declares formulae, casks and services; bundle install/check/cleanup. On Linux it installs into its own prefix, not the distro's

Licence
: BSD-2-Clause

Activity
: brew 7.0.19 2026-12-02 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Ruby

Purpose
: general

Maturity
: production

Home
: https://github.com/Homebrew/brew

Satisfied by
: own-store


<a id="flox"></a>
### flox

Family
: declared-needs

Types
: manifest.toml [install] and [services] from Nixpkgs per project; needs a Nix beside the distro

Licence
: GPL-2.0

Activity
: v1.21.0 2026-12-01 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust + Nix

Purpose
: general

Maturity
: stable

Home
: https://github.com/flox/flox

Satisfied by
: own-store


<a id="devbox"></a>
### devbox

Family
: declared-needs

Types
: devbox.json declares Nixpkgs packages and init hooks per project; no system users or services

Licence
: Apache-2.0

Activity
: 0.23.0 2026-11-23 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go + Nix

Purpose
: general

Maturity
: stable

Home
: https://github.com/jetify-com/devbox

Satisfied by
: own-store


<a id="devenv"></a>
### devenv

Family
: declared-needs

Types
: devenv.nix declares packages, languages and processes/services per project; services run in a user process manager, not systemd

Licence
: Apache-2.0

Activity
: v2.4.0 2026-09-24 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Nix + Rust

Purpose
: general

Maturity
: stable

Home
: https://github.com/cachix/devenv

Satisfied by
: own-store


<a id="mise"></a>
### mise

Family
: declared-needs

Types
: mise.toml [tools] declares tool versions (asdf, aqua and ubi backends) plus env and tasks. Tools only; no system libraries or services

Licence
: MIT

Activity
: v2026.12.4 2026-12-06 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: production

Home
: https://github.com/jdx/mise

Satisfied by
: own-store


<a id="asdf"></a>
### asdf (.tool-versions)

Family
: declared-needs

Types
: .tool-versions declares runtime versions installed by plugins. Plugins often need distro build deps they do not install

Licence
: MIT

Activity
: v0.20.2 2026-09-22 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go

Purpose
: general

Maturity
: production

Home
: https://github.com/asdf-vm/asdf

Satisfied by
: own-store


<a id="aqua"></a>
### aqua

Family
: declared-needs

Types
: aqua.yaml declares CLI tools by version from its registry of prebuilt binaries; no libraries or system state

Activity
: v2.66.1 2026-11-04 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go

Purpose
: general

Maturity
: stable

Home
: https://github.com/aquaproj/aqua

Satisfied by
: own-store


<a id="proto"></a>
### proto (moonrepo)

Family
: declared-needs

Types
: .prototools declares toolchain versions. Plugins can declare system deps through system_env, which proto installs while building tools

Licence
: MIT

Activity
: v0.64.2 2026-12-02 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust (WASM plugins)

Purpose
: general

Maturity
: stable

Users
: moon

Home
: https://github.com/moonrepo/proto

Satisfied by
: own-store


<a id="system-env-crate"></a>
### system_env (moonrepo crate)

Family
: declared-needs

Types
: SystemDependency names packages per manager (apt, dnf, pacman, apk, brew, pkg, choco, scoop), with os/arch/exe_name. Names still written by hand

Licence
: MIT

Activity
: crate 0.12.0 2026-11-23 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: young

Users
: proto

Home
: https://github.com/moonrepo/proto/tree/master/crates/system-env

Satisfied by
: distro-manager


<a id="hermit"></a>
### Hermit (Cash App)

Family
: declared-needs

Types
: A bin/ of stubs declares per-repo tool versions, fetched on first use. Its own package manifests; no system libraries

Licence
: Apache-2.0

Activity
: v0.56.1 2026-11-24 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go

Purpose
: scripting

Maturity
: stable

Users
: Block/Cash App

Home
: https://github.com/cashapp/hermit

Satisfied by
: own-store


<a id="organist"></a>
### Organist (Nickel over Nix)

Family
: declared-needs

Types
: Typed Nickel declares dev-shell packages and services through Nix; no release since 0.1

Licence
: MIT

Activity
: tag v0.1 2023-11-16; last push 2025-11-21 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Nickel + Nix

Purpose
: general

Maturity
: dormant

Home
: https://github.com/nickel-lang/organist

Satisfied by
: own-store


<a id="garn"></a>
### garn

Family
: declared-needs

Types
: TypeScript declares Nix dev shells and checks; little activity since

Licence
: Apache-2.0

Activity
: no GitHub release; last push 2026-04-14 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: TypeScript + Nix

Purpose
: general

Maturity
: dormant

Home
: https://github.com/garnix-io/garn

Satisfied by
: own-store


<a id="babashka-bb-edn"></a>
### Babashka bb.edn

Family
: declared-needs

Types
: :deps and :pods declare JVM libraries and pods only; no OS programs

Licence
: EPL-1.0

Activity
: v1.13.230 2026-11-19 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Clojure (GraalVM)

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/babashka/babashka

Satisfied by
: own-store


<a id="cargo-script"></a>
### cargo script (-Zscript, frontmatter)

Family
: declared-needs

Types
: Frontmatter declares crates only, never system packages. Still nightly

Activity
: cargo#12207 open; rust#148051 open (read 2026-12-07) (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: scripting

Maturity
: experimental

Home
: https://github.com/rust-lang/cargo/issues/12207

Satisfied by
: own-store


<a id="rust-script"></a>
### rust-script

Family
: declared-needs

Types
: Declares crates in the script; a system declaration in its manifest is accepted and ignored (our measures.md)

Licence
: Apache-2.0

Activity
: 0.36.0 2025-08-16 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/fornwall/rust-script

Satisfied by
: own-store


<a id="scriptisto"></a>
### scriptisto

Family
: declared-needs

Types
: A shebang for any compiled language: the script declares its build command; the compiler and libraries are assumed present, or a Docker build is used

Licence
: Apache-2.0

Activity
: v2.2.0 2024-06-08; last push 2025-02-08 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: scripting

Maturity
: dormant

Home
: https://github.com/igor-petruk/scriptisto

Satisfied by
: checks-only


<a id="uv-pep723"></a>
### uv run with PEP 723 inline metadata

Family
: declared-needs

Types
: # /// script block declares Python version and PyPI deps; uv fetches both. Native libraries come only as wheels

Licence
: Apache-2.0

Activity
: uv 0.13.13 2026-12-04 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust (uv) / Python

Purpose
: scripting

Maturity
: production

Home
: https://github.com/astral-sh/uv

Satisfied by
: own-store


<a id="jbang"></a>
### JBang (//DEPS)

Family
: declared-needs

Types
: //DEPS and //JAVA lines declare Maven artifacts and the JDK, fetched on run; JVM world only

Licence
: MIT

Activity
: v0.144.0 2026-11-30 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Java

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/jbangdev/jbang

Satisfied by
: own-store


<a id="swift-sh"></a>
### swift-sh

Family
: declared-needs

Types
: import X // @user/repo comments declare SwiftPM deps for a script; Swift packages only

Licence
: Unlicense

Activity
: 2.5.0 2024-09-11; last push 2026-06-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Swift

Purpose
: scripting

Maturity
: dormant

Home
: https://github.com/mxcl/swift-sh

Satisfied by
: own-store


<a id="deno-specifiers"></a>
### Deno npm:/jsr: specifiers

Family
: declared-needs

Types
: Imports name packages, fetched on run; --allow-run declares which programs may be called but installs none

Licence
: MIT

Activity
: v2.9.8 2026-10-21 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust (V8)

Purpose
: scripting

Maturity
: production

Home
: https://github.com/denoland/deno

Satisfied by
: own-store


<a id="nushell-use"></a>
### Nushell use / overlay

Family
: declared-needs

Types
: use declares Nushell modules only; nothing declares external programs, which fail at call time. No package satisfaction

Licence
: MIT

Activity
: 0.117.0 2026-11-10 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: scripting

Maturity
: stable

Home
: https://github.com/nushell/nushell

Satisfied by
: checks-only


<a id="posix-command-v"></a>
### command -v / which checks in scripts

Family
: declared-needs

Types
: The common idiom: test a program on PATH, then print a hint. Package names written by hand per distro

Activity
: not read (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: POSIX sh

Purpose
: scripting

Maturity
: production

Home
: https://pubs.opengroup.org/onlinepubs/9799919799/utilities/command.html

Satisfied by
: checks-only


<a id="which-rs"></a>
### which (crate)

Family
: declared-needs

Types
: Finds an executable on PATH from a Rust program; no notion of which package provides it

Licence
: MIT

Activity
: 8.0.7 2026-12-04 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: stable

Home
: https://github.com/harryfei/which-rs

Satisfied by
: checks-only


<a id="rustup-toolchain"></a>
### rustup rust-toolchain.toml

Family
: declared-needs

Types
: Declares the toolchain channel, components and targets per repo; Rust toolchain only, not linkers or system libraries

Licence
: Apache-2.0

Activity
: tag 1.29.3, commit 2026-11-02 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: production

Home
: https://github.com/rust-lang/rustup

Satisfied by
: own-store


<a id="zero-install"></a>
### 0install (feeds)

Family
: declared-needs

Types
: XML feeds declare requires and versions; it can choose a distro package through <package-implementation>. A small feed ecosystem

Licence
: LGPL-2.1

Activity
: v2.3.17 2025-12-13 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: OCaml

Purpose
: general

Maturity
: stable

Home
: https://github.com/0install/0install

Satisfied by
: own-store


<a id="soar"></a>
### soar (pkgforge)

Family
: declared-needs

Types
: Distro-independent installs of static binaries and AppImages; programs only, no libraries or system state

Licence
: MIT

Activity
: soar-cli 0.14.2 2026-11-15 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: young

Home
: https://github.com/pkgforge/soar

Satisfied by
: own-store


<a id="pkgsrc"></a>
### pkgsrc

Family
: declared-needs

Types
: Packages into its own prefix on many OSes; DEPENDS and buildlink declare libraries. A second package tree beside the host's

Activity
: last push 2026-12-07 (GitHub mirror) (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: BSD make

Purpose
: systems

Maturity
: production

Users
: NetBSD, SmartOS

Home
: https://github.com/NetBSD/pkgsrc

Satisfied by
: own-store


<a id="spack-environments"></a>
### Spack environments (spack.yaml)

Family
: declared-needs

Types
: spack.yaml declares specs (versions, variants, compilers), concretized and locked; builds into its own store

Licence
: Apache-2.0

Activity
: v1.2.2 2026-07-20 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: systems

Maturity
: production

Users
: US DOE labs

Home
: https://github.com/spack/spack

Satisfied by
: own-store


<a id="spack-externals"></a>
### Spack externals (packages.yaml)

Family
: declared-needs

Types
: Declares system-installed packages as externals; spack external find detects them. Detection works only for packages that implement it

Licence
: Apache-2.0

Activity
: v1.2.2 2026-07-20 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: systems

Maturity
: production

Home
: https://spack.readthedocs.io/en/latest/packages_yaml.html

Satisfied by
: checks-only


<a id="easybuild"></a>
### EasyBuild

Family
: declared-needs

Types
: Easyconfigs declare dependencies and toolchains, build software and modulefiles. Sites list OS deps via osdependencies, checked only

Licence
: GPL-2.0

Activity
: framework v5.4.2 2026-10-30 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: systems

Maturity
: production

Users
: HPC sites

Home
: https://github.com/easybuilders/easybuild-framework

Satisfied by
: own-store


<a id="lmod-envmodules"></a>
### Lmod / Environment Modules

Family
: declared-needs

Types
: Modulefiles declare prereq/depends_on on other modules and load them; only from the site's software tree

Activity
: Lmod last push 2026-11-30; Modules v5.7.0 2026-09-21 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Lua / Tcl

Purpose
: systems

Maturity
: production

Users
: TACC, HPC sites

Home
: https://github.com/TACC/Lmod

Satisfied by
: own-store


<a id="conan"></a>
### Conan

Family
: declared-needs

Types
: conanfile declares C/C++ libraries; its system_requirements and package_manager tools can call apt/dnf/pacman/brew

Licence
: MIT

Activity
: 2.35.0 2026-11-30 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: general

Maturity
: production

Home
: https://github.com/conan-io/conan

Satisfied by
: own-store


<a id="vcpkg-manifest"></a>
### vcpkg manifest (vcpkg.json)

Family
: declared-needs

Types
: vcpkg.json declares C/C++ libraries and features, built from its ports; some ports still need system tools that the ports print but do not install

Licence
: MIT

Activity
: vcpkg-tool 2026-11-30 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C++

Purpose
: general

Maturity
: production

Home
: https://github.com/microsoft/vcpkg-tool

Satisfied by
: own-store


<a id="vcpkg-rs"></a>
### vcpkg (crate)

Family
: declared-needs

Types
: build.rs finds libraries in a vcpkg tree; cargo-vcpkg (0.1.7, 2022) could build the tree from Cargo.toml metadata

Licence
: Apache-2.0

Activity
: 0.2.15 2021-06-19 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: dormant

Home
: https://github.com/mcgoo/vcpkg-rs

Satisfied by
: checks-only


<a id="system-deps"></a>
### system-deps

Family
: declared-needs

Types
: [package.metadata.system-deps] declares pkg-config libraries with versions. Checks at build; can build or fetch, never calls apt/dnf/pacman

Licence
: MIT OR Apache-2.0

Activity
: 10.0.0 2026-12-04 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: stable

Users
: gtk-rs

Home
: https://github.com/gdesmott/system-deps

Satisfied by
: checks-only


<a id="metadeps"></a>
### metadeps

Family
: declared-needs

Types
: The predecessor of system-deps: pkg-config deps declared in Cargo.toml metadata

Licence
: MIT/Apache-2.0

Activity
: 1.1.2 2017-05-30 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: historical

Home
: https://github.com/joshtriplett/metadeps

Satisfied by
: checks-only


<a id="pkg-config-rs"></a>
### pkg-config (crate)

Family
: declared-needs

Types
: build.rs calls pkg-config for a library; a failure prints which .pc file is missing, never which package provides it

Licence
: MIT OR Apache-2.0

Activity
: 0.3.34 (crates.io updated 2026-11-10) (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: production

Home
: https://github.com/rust-lang/pkg-config-rs

Satisfied by
: checks-only


<a id="autoconf-pkgconf"></a>
### autoconf PKG_CHECK_MODULES / AC_CHECK_PROG, pkgconf

Family
: declared-needs

Types
: configure checks libraries and programs and stops with a message; nothing installs. Package names are left to the reader

Activity
: pkgconf-3.0.11 2026-11-14 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: m4/sh, C

Purpose
: general

Maturity
: production

Home
: https://github.com/pkgconf/pkgconf

Satisfied by
: checks-only


<a id="cmake-find-package"></a>
### CMake find_package / FetchContent

Family
: declared-needs

Types
: find_package checks system libraries; FetchContent downloads and builds sources instead. Never asks the distro

Licence
: BSD-3-Clause

Activity
: v4.5.1 2026-11-19 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: CMake

Purpose
: general

Maturity
: production

Home
: https://github.com/Kitware/CMake

Satisfied by
: checks-only


<a id="meson-dependency-wraps"></a>
### Meson dependency() with wraps/WrapDB

Family
: declared-needs

Types
: dependency() checks pkg-config/CMake, then falls back to a subproject wrap built in-tree; distros often disable the fallback

Licence
: Apache-2.0

Activity
: 1.12.1 2026-09-22 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: general

Maturity
: production

Users
: GNOME, systemd

Home
: https://github.com/mesonbuild/meson

Satisfied by
: checks-only


<a id="bazel-buck2-toolchains"></a>
### Bazel/Buck2 toolchains and modules

Family
: declared-needs

Types
: MODULE.bazel and toolchains declare hermetic tools fetched by the build; system_* toolchains in Buck2 fall back to host tools

Licence
: Apache-2.0

Activity
: Bazel 9.3.3 2026-11-19; buck2 last push 2026-12-05 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Java / Rust (Starlark)

Purpose
: general

Maturity
: production

Home
: https://github.com/bazelbuild/bazel

Satisfied by
: own-store


<a id="rules-nixpkgs"></a>
### rules_nixpkgs

Family
: declared-needs

Types
: Bazel rules declare Nixpkgs packages and toolchains; needs Nix on the build host

Licence
: Apache-2.0

Activity
: v0.14.2 2026-11-27 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Starlark + Nix

Purpose
: general

Maturity
: stable

Home
: https://github.com/tweag/rules_nixpkgs

Satisfied by
: own-store


<a id="cargo-binstall"></a>
### cargo-binstall

Family
: declared-needs

Types
: Installs prebuilt Rust binaries from release metadata; Rust programs only

Licence
: GPL-3.0

Activity
: v1.29.0 2026-11-28 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: stable

Home
: https://github.com/cargo-bins/cargo-binstall

Satisfied by
: own-store


<a id="cargo-dist"></a>
### cargo-dist (dist)

Family
: declared-needs

Types
: [dist.dependencies.apt/homebrew/chocolatey] are installed on CI build machines; at run time only the Homebrew installer carries them

Licence
: Apache-2.0

Activity
: v0.34.0 2026-11-02 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: general

Maturity
: stable

Home
: https://github.com/axodotdev/cargo-dist

Satisfied by
: distro-manager


<a id="cargo-deb"></a>
### cargo-deb

Family
: declared-needs

Types
: depends=$auto plus units, sysusers and tmpfiles become a .deb; apt satisfies. Enables and starts units by default

Licence
: MIT

Activity
: v3.8.0 2026-09-01 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: systems

Maturity
: stable

Home
: https://github.com/kornelski/cargo-deb

Satisfied by
: distro-package


<a id="cargo-generate-rpm"></a>
### cargo-generate-rpm

Family
: declared-needs

Types
: [package.metadata.generate-rpm.requires] and assets become an .rpm; dnf satisfies

Licence
: MIT

Activity
: v0.21.1 2026-10-17 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: systems

Maturity
: stable

Home
: https://github.com/cat-in-136/cargo-generate-rpm

Satisfied by
: distro-package


<a id="cargo-aur"></a>
### cargo-aur

Family
: declared-needs

Types
: Writes a PKGBUILD for a binary release; dependencies are written by hand

Licence
: MIT

Activity
: v1.7.1 2024-03-18; last push 2026-06-23 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: systems

Maturity
: dormant

Home
: https://github.com/fosskers/cargo-aur

Satisfied by
: distro-package


<a id="fpm"></a>
### fpm

Family
: declared-needs

Types
: One command turns a dir/gem/pip etc. into deb/rpm/apk/pacman with -d deps; names are per target distro

Activity
: v1.18.0 2026-08-26 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Ruby

Purpose
: systems

Maturity
: stable

Home
: https://github.com/jordansissel/fpm

Satisfied by
: distro-package


<a id="nfpm"></a>
### nFPM

Family
: declared-needs

Types
: nfpm.yaml declares depends, files and scripts and produces deb/rpm/apk/archlinux; per-format overrides for names

Licence
: MIT

Activity
: v2.49.0 2026-11-12 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go

Purpose
: systems

Maturity
: stable

Users
: GoReleaser

Home
: https://github.com/goreleaser/nfpm

Satisfied by
: distro-package


<a id="rpm-spec-requires"></a>
### RPM spec Requires/BuildRequires (pkgconfig(), file provides)

Family
: declared-needs

Types
: Declares by capability: pkgconfig(foo), /usr/bin/x, perl(Mod). Fedora guidelines prefer pkgconfig(). Only inside a package

Activity
: not read (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: RPM

Purpose
: systems

Maturity
: production

Users
: Fedora, openSUSE, RHEL

Home
: https://rpm-software-management.github.io/rpm/manual/dependencies.html

Satisfied by
: distro-package


<a id="debian-control-depends"></a>
### Debian control Depends / shlibs / virtual packages

Family
: declared-needs

Types
: Depends with alternatives and virtual Provides; ${shlibs:Depends} computed from binaries. Package names, not capabilities like pkgconfig()

Activity
: not read (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: dpkg

Purpose
: systems

Maturity
: production

Users
: Debian, Ubuntu

Home
: https://www.debian.org/doc/debian-policy/ch-relationships.html

Satisfied by
: distro-package


<a id="equivs"></a>
### equivs

Family
: declared-needs

Types
: A control file becomes a dummy .deb whose Depends express what a machine or script needs; apt satisfies and tracks it

Activity
: debian/2.3.3 tag 2026-04-22 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Perl

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://salsa.debian.org/perl-team/modules/packages/equivs

Satisfied by
: distro-package


<a id="alpm-hooks-pkgbuild"></a>
### PKGBUILD depends + ALPM hooks

Family
: declared-needs

Types
: Packages declare depends; hooks apply sysusers/tmpfiles declaratively. Arch devblog 2026 prefers hooks over install scriptlets

Activity
: pacman v7.1.0 tag 2025-11-01; devblog 2026-08-09 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: bash / pacman

Purpose
: systems

Maturity
: production

Users
: Arch Linux

Home
: https://devblog.archlinux.page/2026/on-scripts-and-hooks/

Satisfied by
: distro-package


<a id="makepkg-syncdeps"></a>
### makepkg -s

Family
: declared-needs

Types
: Installs the PKGBUILD's depends/makedepends through pacman before building; repo packages only, not AUR

Activity
: pacman v7.1.0 tag 2025-11-01 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: bash / pacman

Purpose
: systems

Maturity
: production

Users
: Arch Linux

Home
: https://gitlab.archlinux.org/pacman/pacman

Satisfied by
: distro-manager


<a id="dnf-builddep"></a>
### dnf builddep

Family
: declared-needs

Types
: Installs BuildRequires from a spec or SRPM, including pkgconfig() capabilities

Activity
: dnf5 5.4.9.0 2026-12-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C++ (dnf5)

Purpose
: systems

Maturity
: production

Users
: Fedora

Home
: https://github.com/rpm-software-management/dnf5

Satisfied by
: distro-manager


<a id="dnf5-provides"></a>
### dnf5 install by provides

Family
: declared-needs

Types
: dnf install 'pkgconfig(foo)' or /usr/bin/x resolves capabilities to packages; Fedora-family only

Activity
: 5.4.9.0 2026-12-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C++

Purpose
: systems

Maturity
: production

Users
: Fedora

Home
: https://github.com/rpm-software-management/dnf5

Satisfied by
: distro-manager


<a id="mk-build-deps"></a>
### mk-build-deps (devscripts)

Family
: declared-needs

Types
: Turns Build-Depends into a metapackage and installs it with apt; build deps only

Activity
: devscripts v2.26.18 tag 2026-12-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Perl

Purpose
: systems

Maturity
: production

Users
: Debian

Home
: https://salsa.debian.org/debian/devscripts

Satisfied by
: distro-manager


<a id="apt-get-satisfy"></a>
### apt-get satisfy

Family
: declared-needs

Types
: Takes raw dependency strings with versions and alternatives and installs; package names, no capability vocabulary

Activity
: apt 3.3.9 tag 2026-12-04 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C++

Purpose
: systems

Maturity
: production

Users
: Debian, Ubuntu

Home
: https://salsa.debian.org/apt-team/apt

Satisfied by
: distro-manager


<a id="dpkg-selections"></a>
### dpkg --set-selections / debconf-set-selections

Family
: declared-needs

Types
: A selection list is the machine's declared package set, applied with apt-get dselect-upgrade. No files, users or services

Activity
: not read (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: dpkg

Purpose
: configuration-and-os

Maturity
: production

Users
: Debian

Home
: https://manpages.debian.org/dpkg

Satisfied by
: distro-manager


<a id="apk-world"></a>
### Alpine /etc/apk/world

Family
: declared-needs

Types
: The world file IS declared state: apk fix/upgrade reconcile to it, removing the rest; packages only

Activity
: apk-tools v3.0.11 tag 2026-11-24 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C (apk-tools)

Purpose
: configuration-and-os

Maturity
: production

Users
: Alpine Linux

Home
: https://gitlab.alpinelinux.org/alpine/apk-tools

Satisfied by
: distro-manager


<a id="portage-world-sets"></a>
### Portage @world and sets

Family
: declared-needs

Types
: /var/lib/portage/world and /etc/portage/sets declare the machine's packages; emerge --depclean removes the rest

Activity
: gentoo/portage last push 2026-12-05 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: production

Users
: Gentoo

Home
: https://github.com/gentoo/portage

Satisfied by
: distro-manager


<a id="gentoo-virtuals"></a>
### Gentoo virtuals

Family
: declared-needs

Types
: virtual/editor and similar: any of several packages satisfies; capability by hand-kept list

Activity
: gentoo/gentoo last push 2026-12-07 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: ebuild (bash)

Purpose
: systems

Maturity
: production

Users
: Gentoo

Home
: https://github.com/gentoo/gentoo/tree/master/virtual

Satisfied by
: distro-package


<a id="xbps"></a>
### XBPS (Void)

Family
: declared-needs

Types
: Packages declare shlib-requires/provides and the solver uses them; no declarative machine list beyond manual-mode packages

Activity
: 0.60.7 2026-02-09 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C

Purpose
: systems

Maturity
: stable

Users
: Void Linux

Home
: https://github.com/void-linux/xbps

Satisfied by
: distro-manager


<a id="gobolinux"></a>
### GoboLinux Recipes / Dependencies

Family
: declared-needs

Types
: Recipes carry a Dependencies file per program version in /Programs; a separate distro, little release activity

Activity
: Scripts tag 016.02 2017-08-16; last push 2025-07-30 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: bash/Python

Purpose
: systems

Maturity
: dormant

Home
: https://github.com/gobolinux/Scripts

Satisfied by
: distro-package

Boundary
: none

Declares
: a Dependencies file per program version

Swap
: restart

Broke
: no isolation: versions sit side by side in /Programs and a symlink chooses the current one for everyone


<a id="packagekit"></a>
### PackageKit

Family
: declared-needs

Types
: WhatProvides and InstallProvideFiles across backends; provide values are backend-specific; desktop- and session-oriented

Licence
: GPL-2.0

Activity
: tag v1.4.1, commit 2026-11-20 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C (D-Bus)

Purpose
: systems

Maturity
: stable

Users
: GNOME Software, KDE Discover

Home
: https://github.com/PackageKit/PackageKit

Satisfied by
: distro-manager


<a id="appstream"></a>
### AppStream (provides, what-provides)

Family
: declared-needs

Types
: <provides><binary>/<library> metadata, queried with appstreamcli what-provides; only components that ship metainfo

Licence
: LGPL-2.1

Activity
: tag v1.2.3, commit 2026-11-10 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: reads-only): The read side of the join: osquery, pacman -Q/-F, pkgfile, nix-locate answer what is, from its owner

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C

Purpose
: systems

Maturity
: stable

Home
: https://github.com/ximion/appstream

Satisfied by
: reads-only


<a id="pkgfile"></a>
### pkgfile

Family
: declared-needs

Types
: Maps a command or file to the Arch package that holds it; Arch only

Licence
: MIT

Activity
: tag v27, commit 2026-10-18 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: reads-only): The read side of the join: osquery, pacman -Q/-F, pkgfile, nix-locate answer what is, from its owner

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C++

Purpose
: systems

Maturity
: stable

Users
: Arch Linux

Home
: https://github.com/falconindy/pkgfile

Satisfied by
: reads-only


<a id="nix-locate"></a>
### nix-index / nix-locate

Family
: declared-needs

Types
: Maps a file to the Nixpkgs attribute that ships it; needs a built index

Activity
: v0.1.12 2026-12-02 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: reads-only): The read side of the join: osquery, pacman -Q/-F, pkgfile, nix-locate answer what is, from its owner

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: systems

Maturity
: stable

Home
: https://github.com/nix-community/nix-index

Satisfied by
: reads-only


<a id="rust-apt"></a>
### rust-apt

Family
: declared-needs

Types
: Bindings to libapt-pkg: a Rust program can resolve and install Debian packages; no declaration format

Licence
: GPL-3.0-or-later

Activity
: crate 0.11.3 2026-09-14 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: systems

Maturity
: stable

Users
: Nala

Home
: https://gitlab.com/volian/rust-apt

Satisfied by
: distro-manager


<a id="alpm-rs"></a>
### alpm.rs

Family
: declared-needs

Types
: Bindings to libalpm: install and query pacman packages from Rust; no declaration format

Licence
: GPL-3.0

Activity
: crate 5.0.2 2026-01-08 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: systems

Maturity
: stable

Users
: paru

Home
: https://github.com/archlinux/alpm.rs

Satisfied by
: distro-manager


<a id="pacdef"></a>
### pacdef

Family
: declared-needs

Types
: Multi-backend package groups; README: archived, switch to metapac

Licence
: GPL-3.0

Activity
: v1.6.0 2024-04-13; archived (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: configuration-and-os

Maturity
: historical

Home
: https://github.com/steven-omaha/pacdef

Satisfied by
: distro-manager


<a id="decman"></a>
### decman

Family
: declared-needs

Types
: Python source declares Arch packages (incl. AUR), files and systemd units; Arch only

Licence
: GPL-3.0

Activity
: 1.2.2 2026-07-04 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: young

Home
: https://github.com/kiviktnm/decman

Satisfied by
: distro-manager


<a id="aconfmgr"></a>
### aconfmgr

Family
: declared-needs

Types
: Bash config declares Arch packages and changed files, and can save the live system into config; Arch only

Activity
: no releases; last push 2026-12-04 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: bash

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://github.com/CyberShadow/aconfmgr

Satisfied by
: distro-manager


<a id="dcli"></a>
### dcli

Family
: declared-needs

Types
: NixOS-inspired declarative package management for Arch (per its description); details not read

Activity
: v0.2.0 tag 2026-01-20; activity 2026-11-14 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: not read

Purpose
: configuration-and-os

Maturity
: young

Home
: https://gitlab.com/theblackdon/dcli

Satisfied by
: distro-manager


<a id="rebos"></a>
### rebos

Family
: declared-needs

Types
: NixOS-like repeatability for any distro: package lists per manager plus hooks; names per manager

Licence
: GPL-3.0-or-later

Activity
: crate 3.5.2 2024-11-01; GitLab activity 2025-11-12 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: configuration-and-os

Maturity
: dormant

Home
: https://gitlab.com/Oglo12/rebos

Satisfied by
: distro-manager


<a id="pacmanfile"></a>
### pacmanfile

Family
: declared-needs

Types
: A Brewfile-like package list for pacman, syncing and removing the rest

Activity
: v0.0.8 2021-07-04; last push 2024-02-10 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: bash

Purpose
: configuration-and-os

Maturity
: dormant

Home
: https://github.com/cloudlena/pacmanfile

Satisfied by
: distro-manager


<a id="cfgd"></a>
### cfgd

Family
: declared-needs

Types
: GitOps-style declarative machine configuration (packages, files) by description; 8 stars, scope not read in depth

Licence
: MIT OR Apache-2.0

Activity
: crate 0.12.0 2026-10-06 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: configuration-and-os

Maturity
: experimental

Home
: https://github.com/tj-smith47/cfgd

Satisfied by
: distro-manager


<a id="envhub"></a>
### envhub

Family
: declared-needs

Types
: Dotfiles plus packages (via Nix/devbox/Homebrew) from one config

Licence
: MIT

Activity
: crate 0.2.18 2024-04-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust + Nix

Purpose
: configuration-and-os

Maturity
: dormant

Home
: https://github.com/tsirysndr/envhub

Satisfied by
: own-store


<a id="archinstall-config"></a>
### archinstall --config

Family
: declared-needs

Types
: JSON config declares disks, packages, users and services for one install; nothing after install

Licence
: GPL-3.0

Activity
: 4.5 2026-09-29 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: stable

Users
: Arch Linux

Home
: https://github.com/archlinux/archinstall

Satisfied by
: distro-manager


<a id="home-manager"></a>
### Home Manager

Family
: declared-needs

Types
: Per-user packages, dotfiles and user services as Nix modules; no system users or root services

Licence
: MIT

Activity
: no releases; last push 2026-12-06 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Nix

Purpose
: configuration-and-os

Maturity
: production

Home
: https://github.com/nix-community/home-manager

Satisfied by
: own-store


<a id="nix-darwin"></a>
### nix-darwin

Family
: declared-needs

Types
: NixOS-style modules for macOS: packages, launchd services, defaults, Homebrew casks

Licence
: MIT

Activity
: no releases; last push 2026-12-06 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Nix

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://github.com/nix-darwin/nix-darwin

Satisfied by
: own-store


<a id="sixos"></a>
### sixos

Family
: declared-needs

Types
: A Nix-built OS without systemd, using s6 and 'infuse'; small user base (38C3 talk)

Activity
: Codeberg updated 2026-10-28 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Nix + s6

Purpose
: configuration-and-os

Maturity
: experimental

Home
: https://codeberg.org/amjoseph/sixos

Satisfied by
: own-store


<a id="systemd-sysusers-tmpfiles-units"></a>
### systemd sysusers.d / tmpfiles.d / units

Family
: declared-needs

Types
: Drop-ins declare users, groups, files, modes and services; Condition* checks; installs no packages

Licence
: GPL-2.0

Activity
: v262.2 2026-11-05 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: distro-package), moved from checks-only by the lead: sysusers and tmpfiles make users and files true, shipped inside the program's own package; they install no packages

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C

Purpose
: configuration-and-os

Maturity
: production

Home
: https://github.com/systemd/systemd

Satisfied by
: distro-package


<a id="systemd-sysext-confext"></a>
### systemd-sysext / confext

Family
: declared-needs

Types
: Overlay images onto /usr, /opt or /etc carry programs or config; images must match the host's os-release

Activity
: systemd v262.2 2026-11-05 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C

Purpose
: configuration-and-os

Maturity
: stable

Users
: Flatcar

Home
: https://www.freedesktop.org/software/systemd/man/latest/systemd-sysext.html

Satisfied by
: container-or-image


<a id="mkosi"></a>
### mkosi

Family
: declared-needs

Types
: mkosi.conf declares distro, packages, files and scripts and builds images or sysexts from distro packages

Activity
: v27.1 2026-09-28 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: stable

Users
: systemd CI

Home
: https://github.com/systemd/mkosi

Satisfied by
: container-or-image


<a id="bluebuild"></a>
### BlueBuild recipes

Family
: declared-needs

Types
: recipe.yml declares rpm packages, files, systemd units and flatpaks, compiled to a Containerfile for bootc images

Licence
: Apache-2.0

Activity
: cli v0.9.42 2026-11-08 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: configuration-and-os

Maturity
: young

Users
: Universal Blue users

Home
: https://github.com/blue-build/cli

Satisfied by
: container-or-image


<a id="rpm-ostree"></a>
### rpm-ostree (and ostree)

Family
: declared-needs

Types
: Treefiles declare an image's packages; layering adds packages to the host; each change needs a reboot or apply-live

Activity
: v2026.3 2026-09-10; ostree v2026.7 2026-11-13 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust/C++

Purpose
: configuration-and-os

Maturity
: production

Users
: Fedora Atomic, CoreOS

Home
: https://github.com/coreos/rpm-ostree

Satisfied by
: container-or-image


<a id="cloud-init"></a>
### cloud-init

Family
: declared-needs

Types
: #cloud-config declares packages, users, write_files and runcmd; mainly at first boot, no ongoing convergence

Activity
: 26.2 2026-07-29 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: production

Users
: Ubuntu, cloud images

Home
: https://github.com/canonical/cloud-init

Satisfied by
: distro-manager


<a id="kickstart"></a>
### Kickstart (pykickstart/Anaconda)

Family
: declared-needs

Types
: %packages, user, services, %post declare an install; install time only

Licence
: GPL-2.0

Activity
: pykickstart r3.78 2026-08-18 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: production

Users
: Fedora, RHEL

Home
: https://github.com/pykickstart/pykickstart

Satisfied by
: distro-manager


<a id="debian-preseed"></a>
### Debian preseed

Family
: declared-needs

Types
: debconf answers declare packages (pkgsel), users and late_command for an install; install time only

Activity
: not read (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: debian-installer

Purpose
: configuration-and-os

Maturity
: production

Users
: Debian

Home
: https://www.debian.org/releases/stable/amd64/apb.en.html

Satisfied by
: distro-manager


<a id="ubuntu-autoinstall"></a>
### Ubuntu autoinstall (subiquity)

Family
: declared-needs

Types
: autoinstall YAML declares packages, snaps, users and embeds cloud-init user-data; install time only

Activity
: subiquity 26.10 2026-10-15 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: production

Users
: Ubuntu

Home
: https://github.com/canonical/subiquity

Satisfied by
: distro-manager


<a id="osbuild-blueprints"></a>
### Image Builder blueprints (osbuild-composer)

Family
: declared-needs

Types
: TOML blueprint declares packages, users, groups, services, files and builds an image; RPM distros only

Licence
: Apache-2.0

Activity
: v184 2026-11-11 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go/Python

Purpose
: configuration-and-os

Maturity
: production

Users
: RHEL, Fedora

Home
: https://github.com/osbuild/osbuild-composer

Satisfied by
: container-or-image


<a id="kiwi"></a>
### KIWI NG

Family
: declared-needs

Types
: config.xml declares packages, users and scripts to build appliance, ISO or container images

Licence
: GPL-3.0

Activity
: tag v11.1.29, commit 2026-12-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: production

Users
: openSUSE, SUSE

Home
: https://github.com/OSInside/kiwi

Satisfied by
: container-or-image


<a id="blendos-system-yaml"></a>
### blendOS system.yaml

Family
: declared-needs

Types
: system.yaml declares Arch packages, services and containers built into an immutable image (v4, 2024)

Licence
: GPL-3.0

Activity
: blend last push 2026-02-01 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: young

Home
: https://github.com/blend-os/blend

Satisfied by
: container-or-image


<a id="distrobox-assemble"></a>
### Distrobox assemble

Family
: declared-needs

Types
: INI declares image, additional_packages and hooks; satisfied inside a container; init_hooks run on every start

Licence
: GPL-3.0

Activity
: 1.8.2.6 2026-11-23 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: POSIX sh

Purpose
: general

Maturity
: stable

Home
: https://github.com/89luca89/distrobox

Satisfied by
: container-or-image


<a id="toolbx"></a>
### Toolbx

Family
: declared-needs

Types
: No declaration file of its own; the image (a Containerfile) carries the packages

Licence
: Apache-2.0

Activity
: 0.4 2026-11-27 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go

Purpose
: general

Maturity
: stable

Users
: Fedora Atomic

Home
: https://github.com/containers/toolbox

Satisfied by
: container-or-image


<a id="containerfile"></a>
### Dockerfile/Containerfile (Docker, Podman)

Family
: declared-needs

Types
: RUN apt/dnf lines and USER declare an image's packages and users; imperative steps, not reconciled

Licence
: Apache-2.0

Activity
: docker-v29.10.1 2026-11-24; podman v6.2.1 2026-11-24 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go

Purpose
: general

Maturity
: production

Home
: https://github.com/moby/moby

Satisfied by
: container-or-image


<a id="apptainer"></a>
### Apptainer definition files

Family
: declared-needs

Types
: %post and Bootstrap declare an image's packages; also runs as the user without root

Activity
: v1.6.0 2026-12-01 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go

Purpose
: systems

Maturity
: production

Users
: HPC sites

Home
: https://github.com/apptainer/apptainer

Satisfied by
: container-or-image


<a id="devcontainer-features"></a>
### Dev Container features (devcontainer.json)

Family
: declared-needs

Types
: features declare tools installed by OCI-packaged scripts into a dev container

Licence
: MIT

Activity
: cli tag v0.92.0, commit 2026-12-04 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: TypeScript

Purpose
: general

Maturity
: stable

Users
: VS Code, Codespaces

Home
: https://github.com/devcontainers/cli

Satisfied by
: container-or-image


<a id="flatpak"></a>
### Flatpak (manifests, runtimes)

Family
: declared-needs

Types
: Manifest declares runtime, SDK, modules and finish-args permissions; for desktop apps, not system state

Licence
: LGPL-2.1

Activity
: 1.18.6 2026-11-24 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C

Purpose
: general

Maturity
: production

Users
: Flathub

Home
: https://github.com/flatpak/flatpak

Satisfied by
: container-or-image

Boundary
: linux-namespaces

Declares
: finish-args in the manifest (filesystems, sockets, D-Bus names) and portals asked at run time

Swap
: restart

Broke
: many apps ask for the whole home or host, so the sandbox is nominal; portals cover only what was designed for; a flatpak override or a pinned runtime commit takes effect on the next start


<a id="snapcraft"></a>
### Snapcraft (snapcraft.yaml)

Family
: declared-needs

Types
: Declares build-packages and stage-packages (from apt), plugs and daemons; tied to snapd and the Snap Store

Licence
: GPL-3.0

Activity
: 9.2.2 2026-11-23 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: general

Maturity
: production

Users
: Ubuntu

Home
: https://github.com/canonical/snapcraft

Satisfied by
: container-or-image

Boundary
: linux-namespaces

Declares
: plugs and slots in snap.yaml, by interface name; connected automatically when one candidate slot exists, else by snap connect

Swap
: live

Broke
: forced auto-refresh until holds came; slow first start from squashfs; one store run by Canonical; a connect or disconnect hook runs live, but the app must cope with losing access while it runs


<a id="appimage"></a>
### AppImage (appimagetool)

Family
: declared-needs

Types
: Bundles a program with its libraries into one file; no declaration format; still expects host glibc and FUSE

Activity
: continuous 2026-11-06 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: container-or-image): Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C

Purpose
: general

Maturity
: stable

Home
: https://github.com/AppImage/appimagetool

Satisfied by
: container-or-image


<a id="habitat"></a>
### Chef Habitat

Family
: declared-needs

Types
: plan.sh declares pkg_deps and pkg_build_deps from /hab packages plus service config; its own stack beside the distro

Licence
: Apache-2.0

Activity
: 2.1.23 2026-06-11 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: own-store): Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: systems

Maturity
: stable

Home
: https://github.com/habitat-sh/habitat

Satisfied by
: own-store


<a id="ansible"></a>
### Ansible

Family
: declared-needs

Types
: Playbooks declare packages, users, files and services; the package module does not translate names per distro

Licence
: GPL-3.0

Activity
: v2.22.1 2026-11-30 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: production

Home
: https://github.com/ansible/ansible

Satisfied by
: distro-manager


<a id="salt"></a>
### Salt

Family
: declared-needs

Types
: States declare pkg, user, file and service with requisites; names per distro via grains/map.jinja

Licence
: Apache-2.0

Activity
: v3008.6 2026-12-01 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: production

Users
: Uyuni/SUSE Manager

Home
: https://github.com/saltstack/salt

Satisfied by
: distro-manager


<a id="puppet"></a>
### Puppet

Family
: declared-needs

Types
: Resources (package, user, file, service) in a catalog with ordering; Perforce moved builds away from open source, hence OpenVox

Licence
: Apache-2.0

Activity
: GitHub release 7.34.0 2024-10-22; last push 2026-08-06 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Ruby

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://github.com/puppetlabs/puppet

Satisfied by
: distro-manager


<a id="openvox"></a>
### OpenVox

Family
: declared-needs

Types
: The community fork of open-source Puppet: same resource model

Licence
: Apache-2.0

Activity
: 9.5.0 2026-11-19 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Ruby

Purpose
: configuration-and-os

Maturity
: stable

Users
: Vox Pupuli

Home
: https://github.com/OpenVoxProject/openvox

Satisfied by
: distro-manager


<a id="chef-cinc"></a>
### Chef Infra / Cinc

Family
: declared-needs

Types
: Recipes declare package, user, template and service resources; Chef binaries are commercially licensed, Cinc is the free build

Licence
: Apache-2.0

Activity
: chef gem 19.4.46 2026-10-19; Cinc GitLab activity 2026-12-01 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Ruby

Purpose
: configuration-and-os

Maturity
: production

Home
: https://github.com/chef/chef

Satisfied by
: distro-manager


<a id="cfengine"></a>
### CFEngine

Family
: declared-needs

Types
: Promises declare packages, users, files and services, converged by agents; terse own language

Activity
: core last push 2026-12-07 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: C

Purpose
: configuration-and-os

Maturity
: production

Home
: https://github.com/cfengine/core

Satisfied by
: distro-manager


<a id="rudder"></a>
### Rudder

Family
: declared-needs

Types
: Web-managed techniques declare packages, users, files and services on a CFEngine-based agent; compliance reporting

Licence
: GPL-3.0

Activity
: 9.2.2 2026-12-03 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Scala/Rust (CFEngine agent)

Purpose
: configuration-and-os

Maturity
: production

Home
: https://github.com/Normation/rudder

Satisfied by
: distro-manager


<a id="mgmt"></a>
### mgmt

Family
: declared-needs

Types
: Reactive graph in its typed mcl language: pkg (via PackageKit), file, svc, user, converged continuously; small community

Licence
: GPL-3.0

Activity
: 1.1.0 2026-06-23 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go (mcl)

With rust
: beside

Purpose
: configuration-and-os

Maturity
: young

Home
: https://github.com/purpleidea/mgmt

Satisfied by
: distro-manager


<a id="pyinfra"></a>
### pyinfra

Family
: declared-needs

Types
: Python operations (apt.packages, server.user, files.put, systemd.service) over SSH; names per distro module

Licence
: MIT

Activity
: v3.11.3 2026-12-02 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://github.com/pyinfra-dev/pyinfra

Satisfied by
: distro-manager


<a id="bcfg2"></a>
### Bcfg2

Family
: declared-needs

Types
: Server-side XML bundles of packages, paths and services with client reports; no release since 2014

Activity
: v1.3.5 2014-09-05 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Python

Purpose
: configuration-and-os

Maturity
: historical

Home
: https://github.com/Bcfg2/bcfg2

Satisfied by
: distro-manager


<a id="propellor"></a>
### Propellor

Family
: declared-needs

Types
: Typed Haskell properties (Apt.installed, User.accountFor, File.hasContent) and reverts; mostly Debian

Activity
: Hackage 5.18 uploaded 2025-08-10 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Haskell

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://hackage.haskell.org/package/propellor

Satisfied by
: distro-manager


<a id="consfigurator"></a>
### Consfigurator

Family
: declared-needs

Types
: Lisp properties for packages, users, files and services, applied by pushing a Lisp image to the host; Debian-centred

Activity
: v1.5.5 (tag page 2026-10-25) (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Common Lisp

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://git.spwhitton.name/consfigurator

Satisfied by
: distro-manager


<a id="cdist"></a>
### cdist

Family
: declared-needs

Types
: Shell 'types' (__package, __user, __file) pushed over SSH; status of the primary repo not known yet

Activity
: GitHub mirror last push 2023-01-15; main repo not read (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: POSIX sh / Python

Purpose
: configuration-and-os

Maturity
: dormant

Home
: https://github.com/ungleich/cdist

Satisfied by
: distro-manager


<a id="rex"></a>
### Rex

Family
: declared-needs

Types
: Perl Rexfile tasks with pkg, account, file and service resources over SSH

Activity
: tag 1.16.1, commit 2025-07-05 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Perl

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://github.com/RexOps/Rex

Satisfied by
: distro-manager


<a id="chezmoi"></a>
### chezmoi (run_onchange scripts, .chezmoidata)

Family
: declared-needs

Types
: Dotfiles, plus package lists in data run through scripts the user writes; packages are not first-class

Licence
: MIT

Activity
: v2.74.2 2026-11-22 (seen 2026-12-07)

Stance
: learn

Why
: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Go

Purpose
: configuration-and-os

Maturity
: production

Home
: https://github.com/twpayne/chezmoi

Satisfied by
: distro-manager


<a id="dotter"></a>
### Dotter

Family
: declared-needs

Types
: Dotfile templating with 'packages' as config groups, not system packages; hooks are plain scripts

Licence
: Unlicense

Activity
: v0.13.5 2026-07-13 (seen 2026-12-07)

Stance
: adopt

Why
: by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison

Checked on
: 2026-12-07

Runtime
: Rust

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://github.com/SuperCuber/dotter

Satisfied by
: checks-only


<a id="kdl"></a>
### KDL

Family
: other

Types
: node trees with arguments and properties; no references, no types

Licence
: spec own; kdl-rs Apache-2.0

Activity
: spec 2.0.0, 2024-12; kdl crate 6.7.1, 2026-05 (seen 2026-12-07)

Stance
: leave

Why
: a nicer syntax, not a model: nothing of references, rules or owners

Sources
: gh-api-2026-12-07,crates-io-2026-12-07

Checked on
: 2026-12-07

Runtime
: a text format

With rust
: inside

Purpose
: configuration-and-os

Maturity
: stable

Users
: Zellij (prior knowledge)

Home
: https://kdl.dev


<a id="jsonnet"></a>
### Jsonnet

Family
: other

Types
: JSON with functions, imports and inheritance

Licence
: Apache-2.0

Activity
: v0.22.0, 2026-03-24 (seen 2026-12-07)

Stance
: leave

Why
: no gain over Nickel; templates of text-like data, no references

Sources
: gh-api-2026-12-07

Checked on
: 2026-12-07

Runtime
: C++ or Go; jrsonnet in Rust

With rust
: beside

Purpose
: configuration-and-os

Maturity
: stable

Home
: https://jsonnet.org


<a id="duckpgq"></a>
### DuckPGQ

Family
: fact-database

Types
: SQL/PGQ property graphs declared over existing tables: vertex and edge tables, path patterns

Licence
: MIT

Activity
: commit 2026-12-03, no tagged release; built for DuckDB 1.5.5 to 2.0.1 (seen 2026-12-07)

Stance
: learn

Why
: the graph reading the author asks for, over tad's own tables with no copy - but research-grade; revisit when a path pattern is needed that a recursive query cannot say plainly

Sources
: duckpgq-extension,gh-api-2026-12-07

Checked on
: 2026-12-07

Runtime
: a DuckDB extension in C++

With rust
: through-c

Purpose
: data-and-facts

Maturity
: young

Users
: CWI

Home
: https://github.com/cwida/duckpgq-extension


<a id="steampipe"></a>
### Steampipe

Family
: fact-database

Types
: APIs as Postgres foreign tables, one plugin per API

Licence
: AGPL-3.0

Activity
: v2.5.5, 2026-12-02 (seen 2026-12-07)

Stance
: learn

Why
: the adapter pattern again - one plugin per owner, read at query time - on Postgres and Go

Sources
: gh-api-2026-12-07

Checked on
: 2026-12-07

Runtime
: Go plugins in Postgres

With rust
: beside

Purpose
: data-and-facts

Maturity
: production

Users
: Turbot

Home
: https://steampipe.io


<a id="indradb"></a>
### IndraDB

Family
: fact-database

Types
: property graph of vertices and edges with UUIDs; traversal, no rules

Licence
: MPL-2.0

Activity
: 5.0.0, 2025-08-16; quiet (seen 2026-12-07)

Stance
: leave

Why
: a second store with less than tad already has: no rules, no schema of fields

Sources
: gh-api-2026-12-07

Checked on
: 2026-12-07

Runtime
: Rust

With rust
: inside

Purpose
: data-and-facts

Maturity
: stable

Home
: https://github.com/indradb/indradb


<a id="systemd-unit-sandboxing"></a>
### systemd unit sandboxing and live bind

Family
: system-model

Types
: each unit's own view of the one tree: RootImage, BindReadOnlyPaths, TemporaryFileSystem, ProtectSystem; ExtensionImages pins a version per unit; DynamicUser a user; RestrictFileSystems and syscall filters; socket activation holds the socket while the provider behind it changes

Cost
: measured on the lab machine 2026-12-07: a sandboxed transient unit starts in 27.5 ms against 17.5 ms unsandboxed (+10 ms); nothing is copied - the actor sees host files bound read-only; a pinned version costs the disk of its image

Stance
: adopt

Why
: it is the owner we already chose for units (decision 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges): the actor's view is fields of the unit it already renders, and systemctl bind changes a running unit's view without a restart - the author's 'change access realtime' for files

Sources
: systemd-exec-sandboxing,systemctl-bind

Checked on
: 2026-12-07

With rust
: inside

Maturity
: production

Home
: https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html

Boundary
: linux-namespaces

Declares
: the unit file, which our decision already renders from rows: what the unit binds, which image or extension, which user

Swap
: live

Broke
: on this desktop 29 of 57 system units score UNSAFE in systemd-analyze security: the directives exist and the units shipped do not use them; what a running unit sees is not answered as data by anyone (no osquery table)


<a id="bubblewrap"></a>
### bubblewrap

Family
: namespace-os

Types
: an unprivileged launcher that builds one process's mount, pid, user and network namespaces from its arguments

Cost
: measured 2026-12-07: 3.95 ms a start against 0.55 ms (+3.4 ms); a shell inside held 3 MB resident, nothing copied

Stance
: learn

Why
: the primitive under Flatpak and Nix's FHS environments; for programs systemd runs, systemd's own directives do the same as the owner, so a second launcher is not needed

Checked on
: 2026-12-07

With rust
: beside

Maturity
: production

Users
: Flatpak, Nix buildFHSEnv, GNOME thumbnailers

Home
: https://github.com/containers/bubblewrap

Boundary
: linux-namespaces

Declares
: nothing: the caller passes each bind on the command line

Swap
: restart

Broke
: policy is all on the caller: it is a tool to build sandboxes, not one


<a id="systemd-nspawn"></a>
### systemd-nspawn and machinectl

Family
: namespace-os

Types
: a whole OS tree per container, booted with its own init

Stance
: learn

Why
: the same owner's heavier form: a full tree for each actor duplicates what a unit's view shares; machinectl bind changes a running container's view (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Maturity
: production

Boundary
: linux-namespaces

Declares
: .nspawn files: binds, network, the image

Swap
: restart

Broke
: a tree per container to keep up to date; more an OS than a program's view


<a id="systemd-portable-services"></a>
### systemd portable services

Family
: image-system

Types
: an image carrying a service and its own /usr, attached to the host's systemd with a profile (default, strict, trusted)

Stance
: learn

Why
: pinned versions per service as images, run by the one owner; heavier than ExtensionImages on a unit (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Maturity
: stable

Boundary
: linux-namespaces

Declares
: the image and the profile; extensions layered on it

Swap
: restart

Broke
: little uptake outside systemd's own circles; images built by hand


<a id="landlock"></a>
### Landlock

Family
: other

Types
: a process restricts its own access to files and ports, unprivileged, and its children inherit it

Stance
: learn

Why
: a second fence inside an actor that already has its view; it can only narrow, so it never swaps anything (in the lab machine's LSM list, 2026-12-07)

Checked on
: 2026-12-07

With rust
: inside

Maturity
: production

Home
: https://landlock.io

Boundary
: policy-only

Declares
: in the program itself, at run time, as a ruleset (a Rust crate exists)

Swap
: none

Broke
: the program must opt in; what it can say grows with each kernel's ABI version


<a id="sandstorm"></a>
### Sandstorm

Family
: capability-os

Types
: a grain: one instance of an app per document, in its own sandbox, reaching others only through capabilities

Stance
: learn

Why
: the cleanest 'declared input, provider chosen live' for apps: a request names a type, a person or policy picks the provider; but it is a server for web apps, not an OS

Sources
: sandstorm-powerbox

Checked on
: 2026-12-07

With rust
: beside

Home
: https://sandstorm.org

Boundary
: linux-namespaces

Declares
: the app's manifest, and powerbox requests by descriptor at run time; the user picks which grain answers

Swap
: live

Broke
: every app had to be packaged for it; the company stopped in 2017 and the catalogue thinned; a community keeps it alive


<a id="wasi-component-model"></a>
### WASI and the WebAssembly component model

Family
: component-model

Types
: a component's typed imports and exports in WIT; the host or another component supplies each import

Stance
: learn

Why
: typed inputs that a mock or another version can fill by composition, linked at instantiation; the model for crius' typed channels, but only for code compiled to wasm

Sources
: wasi-p3,component-model-intro

Checked on
: 2026-12-07

With rust
: inside

Maturity
: young

Home
: https://component-model.bytecodealliance.org

Boundary
: language-runtime

Declares
: a WIT world per component

Swap
: restart

Broke
: only wasm code; toolchain and runtime must target the same WIT version or instantiation fails with wrong-type errors (WASI 0.3 notes)


<a id="qubes-os"></a>
### Qubes OS

Family
: system-model

Types
: a VM per domain of trust, templates shared, qrexec calls between them under a policy

Phone fit
: none: a Xen VM per qube; walleye has 4 GB and Qualcomm's hypervisor at EL2

Cost
: officially 6 GB of memory; users say 8 GB is still a bad experience and 4 GB unusable

Stance
: leave

Why
: isolation by VMs costs memory per actor; the swap (another template) takes a qube restart

Sources
: qubes-4-3

Checked on
: 2026-12-07

With rust
: beside

Maturity
: production

Home
: https://www.qubes-os.org

Boundary
: vm

Declares
: qrexec policy files and the template each qube is based on

Swap
: restart

Broke
: memory, hardware support, copy and paste between qubes as a chore


<a id="fedora-silverblue"></a>
### Fedora Silverblue (and Atomic desktops)

Family
: image-system

Types
: the OS as one image (ostree), apps outside it in Flatpak and Toolbox containers

Stance
: learn

Why
: splits the OS from apps and rolls the whole image back, but each app gets no declared inputs of its own (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Maturity
: production

Boundary
: none

Declares
: the image's package list; apps their Flatpak manifests

Swap
: rebuild

Broke
: layering a package means a new image and a reboot; two worlds - host and toolbox - to keep apart


<a id="vanilla-os"></a>
### Vanilla OS

Family
: image-system

Types
: an A/B image (ABRoot) and packages of any distro in containers (apx over distrobox)

Stance
: leave

Why
: containers per package manager, not per program; changed its base between releases (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Boundary
: linux-namespaces

Declares
: apx stacks: which distro's manager a container uses

Swap
: restart

Broke
: each container is a distro to update; desktop integration through exported launchers


<a id="nix-buildfhsenv"></a>
### Nix buildFHSEnv

Family
: store-and-build

Types
: a program sees an ordinary FHS built by bubblewrap from a Nix closure: every library at the version the lock pins

Stance
: learn

Why
: the nearest to the author's picture - ordinary FHS, pinned versions per program - but Nix is the second owner of programs our needs decision rejected (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Maturity
: production

Boundary
: linux-namespaces

Declares
: a Nix expression listing the packages; a flake lock pins them

Swap
: rebuild

Broke
: a store beside the distro; a change of version is a rebuild; used mostly to run binaries that expect FHS on NixOS


<a id="nixos-containers"></a>
### NixOS declarative containers

Family
: system-model

Types
: nspawn containers declared as NixOS options, sharing the host's store read-only

Stance
: learn

Why
: the whole-OS declaration reaching each container; a swap is a rebuild-switch that restarts it (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Maturity
: stable

Boundary
: linux-namespaces

Declares
: containers.NAME in the system configuration: binds, network, the config inside

Swap
: restart

Broke
: weak isolation by default (shared store, privileged); only on NixOS


<a id="android-app-sandbox"></a>
### Android: per-app sandbox, binder, VINTF, APEX

Family
: system-model

Types
: a UID and SELinux domain per app, binder services by name, HALs matched by version, system modules (APEX) at pinned versions

Phone fit
: walleye shipped it; the only system here that runs every program isolated on a Qualcomm phone

Stance
: learn

Why
: the one mass success of 'every program isolated, needs declared': VINTF is declared needs against declared provisions with versions, checked before an update - our needs-and-owners shape on a phone; but it is Android's own userland

Sources
: android-vintf,android-vintf-matrices

Checked on
: 2026-12-07

With rust
: beside

Maturity
: production

Home
: https://source.android.com/docs/core/architecture/vintf

Boundary
: policy-only

Declares
: the app's manifest (permissions, intents, services); for the platform, the framework's compatibility matrix against the device manifest, both ways, with version ranges

Swap
: restart

Broke
: permission prompts people click through; an app's inputs cannot be swapped by the user; VINTF covers HALs only; APEX swaps at reboot


<a id="erlang-otp"></a>
### Erlang/OTP

Family
: live-environment

Types
: the actor model itself: processes with mailboxes, supervisors that restart them, two versions of a module loaded at once

Stance
: learn

Why
: where 'actor' and 'swap live' come from: hot code loading replaces a provider while callers run; it holds only inside one BEAM (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Maturity
: production

Home
: https://www.erlang.org

Boundary
: language-runtime

Declares
: nothing typed: processes find each other by registered names

Swap
: live

Broke
: untyped messages; live upgrades are hard enough that most teams restart instead


<a id="gnu-hurd"></a>
### GNU Hurd translators

Family
: namespace-os

Types
: a user-space server (translator) attached to any node of the tree, by its owner, while others use it

Stance
: learn

Why
: per-node providers swapped live by an ordinary user: a mock filesystem is one settrans away (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Maturity
: experimental

Boundary
: own-kernel

Declares
: settrans on a node names the program that answers it

Swap
: live

Broke
: after decades, still not a daily system; drivers and hardware lag


<a id="dapr"></a>
### Dapr

Family
: component-model

Types
: a sidecar beside each service offering state, pub-sub and bindings through one API; the backing store is a component chosen by config

Stance
: leave

Why
: declared inputs swapped by config - a real store, an in-memory one for tests - but for cloud services in containers, through a sidecar of its own (from the known record, not re-read)

Checked on
: 2026-12-07

With rust
: beside

Maturity
: production

Home
: https://dapr.io

Boundary
: linux-namespaces

Declares
: component YAML: which store or broker answers each building block

Swap
: restart

Broke
: The sidecar adds about 1.4 ms p90, 2.1 ms p99 (dapr-perf); meshes up to 185% latency (mesh-overheads)

Passes
: copy

Contract
: idl

Transport
: broker


<a id="multics"></a>
### Multics single-level store

Family
: ipc-and-transport

Types
: segments as the one unit of stored information, named the same in every process

Stance
: learn

Why
: The region thesis on one machine: no files, only segments; nothing about networks

Sources
: multics-daley-dennis

Checked on
: 2026-12-07

Maturity
: historical

Home
: https://multicians.org/

Broke
: One machine; segments are raw words with no schema

Passes
: shared

Contract
: none

Transport
: none


<a id="mach-netmsgserver"></a>
### Mach ports and the netmsgserver

Family
: ipc-and-transport

Types
: messages, out-of-line memory as copy-on-write, port rights

Stance
: learn

Why
: Literally the transport plug: a user-level server proxied ports between machines, protocol-independent

Sources
: mach-netmsgserver,liedtke-ukernel

Checked on
: 2026-12-07

Maturity
: historical

Broke
: Transparency in the IPC path cost speed; L3 was about ten times faster (Liedtke); services moved back into the kernel

Passes
: handle

Contract
: idl

Transport
: os-plug


<a id="qnx-qnet"></a>
### QNX Neutrino and Qnet

Family
: ipc-and-transport

Types
: synchronous send-receive-reply messages, remote nodes under /net

Stance
: learn

Why
: Shipping network transparency as an OS plug - for trusted machines

Sources
: qnx-qnet

Checked on
: 2026-12-07

Maturity
: production

Home
: https://www.qnx.com/

Broke
: Remote requests are not authenticated; one Qnet per node; transparency holds only on a trusted local network

Passes
: copy

Contract
: none

Transport
: os-plug


<a id="amoeba"></a>
### Amoeba

Family
: ipc-and-transport

Types
: location-transparent RPC, objects named by sparse capabilities

Stance
: learn

Why
: Authority carried with the name across machines

Sources
: amoeba-experiences

Checked on
: 2026-12-07

Maturity
: historical

Broke
: Point-to-point RPC was not enough, they needed multicast; stayed a research system

Passes
: copy

Contract
: idl

Transport
: os-plug


<a id="erlang-distribution"></a>
### Erlang / BEAM distribution

Family
: ipc-and-transport

Types
: terms copied between processes, pids location-transparent

Stance
: learn

Why
: Works because local behaves like remote: async sends, links, monitors, nodedown - never remote like local

Sources
: erlang-distributed

Checked on
: 2026-12-07

Maturity
: production

Home
: https://www.erlang.org/

Broke
: Ambient total trust: the cookie is not security, a connected node has full access; full mesh by default

Passes
: copy

Contract
: none

Transport
: os-plug


<a id="android-binder-fmq"></a>
### Android Binder, AIDL and Fast Message Queue

Family
: ipc-and-transport

Types
: typed calls with object references; a shared ring handed over by its descriptor

Stance
: learn

Why
: The pattern proven at scale: a typed call sets up, a shared ring carries the data, readers cannot write

Sources
: aosp-fmq-aidl,lpc-ashmem-memfd,kernel-binderfs

Checked on
: 2026-12-07

Maturity
: production

Home
: https://source.android.com/

Broke
: Local only; ashmem left mainline, the move to memfd is slowed by vendor code

Passes
: shared

Contract
: idl

Transport
: none


<a id="dbus"></a>
### D-Bus (dbus-broker)

Family
: ipc-and-transport

Types
: messages on named objects through a broker, descriptors passed

Stance
: learn

Why
: Local IPC with introspection; already the desktop's bus

Sources
: dbus-spec,lwn-kdbus

Checked on
: 2026-12-07

Maturity
: production

Home
: https://www.freedesktop.org/wiki/Software/dbus/

Broke
: Remote D-Bus never matured (unencrypted TCP, 'behind a firewall'); kdbus and bus1 never merged

Passes
: copy

Contract
: idl

Transport
: broker

Cli
: rendered


<a id="mojo-ipcz"></a>
### Chromium Mojo and ipcz

Family
: ipc-and-transport

Types
: message pipes, shared buffers, handles, mojom IDL

Stance
: learn

Why
: Typed pipes with a private shared-memory pool per pair of nodes

Sources
: ipcz-readme

Checked on
: 2026-12-07

Maturity
: production

Home
: https://chromium.googlesource.com/chromium/src/+/main/mojo/

Broke
: Not intended for use outside Chromium

Passes
: handle

Contract
: idl

Transport
: none


<a id="flow-ipc"></a>
### Flow-IPC

Family
: ipc-and-transport

Types
: Cap'n Proto structures in shared memory, end-to-end zero-copy

Stance
: learn

Why
: Shows a schema'd region over shared memory works - and that its owner had to build it

Sources
: flow-ipc

Checked on
: 2026-12-07

Maturity
: stable

Home
: https://flow-ipc.github.io/

Broke
: Local only, C++

Passes
: shared

Contract
: idl

Transport
: none


<a id="iceoryx2"></a>
### iceoryx2

Family
: ipc-and-transport

Types
: loaned samples in shared memory; services named by a string and typed by a Rust payload

Stance
: learn

Why
: Rust-native zero-copy with typed services; a tunnel (zenoh) for other hosts

Sources
: iceoryx2-docs,iceoryx2-tunnels,ros2-zero-copy

Checked on
: 2026-12-07

With rust
: inside

Maturity
: young

Home
: https://github.com/eclipse-iceoryx/iceoryx2

Broke
: Zero-copy only for fixed-size self-contained types; the tunnel carries pub-sub and events only

Passes
: shared

Contract
: language-types

Transport
: library


<a id="zenoh"></a>
### Eclipse Zenoh

Family
: ipc-and-transport

Types
: put, get, subscribe on key expressions; shared memory for large payloads on one host

Stance
: learn

Why
: The nearest working instance of the thesis: one API, shared memory or network by configuration

Sources
: zenoh-abstractions,zenoh-shm,ros2-kilted-zenoh

Checked on
: 2026-12-07

With rust
: inside

Maturity
: production

Home
: https://zenoh.io/

Broke
: No schema, only an encoding tag; shared-memory classes marked unstable; discovery wants a router

Passes
: copy

Contract
: none

Transport
: library


<a id="dds-ros2"></a>
### DDS and ROS 2

Family
: ipc-and-transport

Types
: typed samples by IDL, QoS; the middleware layer switches transport

Stance
: learn

Why
: Same typed code over shared memory or network, at production scale

Sources
: ros2-zero-copy,ros2-kilted-zenoh

Checked on
: 2026-12-07

Maturity
: production

Home
: https://www.ros.org/

Broke
: Loaning works only for fixed-size types; discovery pain is part of why Zenoh became Tier 1

Passes
: copy

Contract
: idl

Transport
: library


<a id="arrow-ipc-flight"></a>
### Apache Arrow IPC, Flight and Dissociated IPC

Family
: ipc-and-transport

Types
: schema plus columnar buffers readable in place; Flight over gRPC

Stance
: learn

Why
: Literally 'these bytes, with this schema'; Dissociated IPC splits metadata from body so each takes its own transport

Sources
: arrow-dissociated-ipc,arrow-flight-shm-thread

Checked on
: 2026-12-07

Maturity
: production

Home
: https://arrow.apache.org/

Broke
: No way to use Flight with shared memory (Topol 2024); Dissociated IPC a draft; no backpressure specified

Passes
: shared

Contract
: self-describing

Transport
: library


<a id="grpc-protobuf"></a>
### gRPC and protobuf

Family
: ipc-and-transport

Types
: serialized messages over HTTP/2 by .proto

Stance
: learn

Why
: The strongest schema evolution of the RPC kind

Sources
: grpc-inprocess-thread

Checked on
: 2026-12-07

Maturity
: production

Home
: https://grpc.io/

Broke
: Always serializes; a shared-memory transport waits for a volunteer

Passes
: copy

Contract
: idl

Transport
: library


<a id="openapi-asyncapi"></a>
### OpenAPI and AsyncAPI

Family
: ipc-and-transport

Types
: contracts for HTTP calls (OpenAPI) and for messages and channels (AsyncAPI), with protocol bindings

Stance
: learn

Why
: AsyncAPI keeps the protocol out of the contract as bindings - the shape of a transport plug

Sources
: asyncapi-3

Checked on
: 2026-12-07

Maturity
: production

Home
: https://www.asyncapi.com/

Broke
: Describes, carries nothing; semantics (failure, order) mostly prose

Passes
: copy

Contract
: idl

Transport
: none


<a id="rdma-cxl"></a>
### RDMA and CXL shared memory

Family
: ipc-and-transport

Types
: remote memory regions read without the CPU (RDMA); pooled memory by load and store (CXL)

Stance
: leave

Why
: The region thesis in hardware, inside one rack; not our machines

Sources
: rdma-core,farm-nsdi14,pond-cxl,cxl-sharing-measured

Checked on
: 2026-12-07

Maturity
: production

Broke
: One failure domain only; CXL slower than local NUMA, cross-host coherence not in shipping devices

Passes
: shared

Contract
: none

Transport
: os-plug


<a id="service-mesh"></a>
### Service meshes (Envoy, Linkerd, Istio ambient)

Family
: ipc-and-transport

Types
: retries, TLS and routing in a proxy beside or under the program

Stance
: leave

Why
: Evidence transport is already pulled out of programs - at a latency price

Sources
: envoy-intro,mesh-overheads

Checked on
: 2026-12-07

Maturity
: production

Home
: https://www.envoyproxy.io/

Broke
: Up to 185% more latency (mesh-overheads)

Passes
: copy

Contract
: none

Transport
: broker


<a id="unix-fds-memfd"></a>
### Unix descriptors: sealed memfd passed by SCM_RIGHTS

Family
: ipc-and-transport

Types
: a handle to a sealed region or a stream, passed as a capability

Stance
: adopt

Why
: Every piece of the local half is in the kernel today: seal, pass, map; Android converges on it

Sources
: man-memfd,man-unix,lpc-ashmem-memfd

Checked on
: 2026-12-07

Maturity
: production

Broke
: Nothing carries the schema; descriptors do not cross the network

Passes
: handle

Contract
: none

Transport
: none


<a id="mmcaps"></a>
### MMCaps

Family
: ipc-and-transport

Types
: a page granted by an MMU-checked capability, remapped on send

Stance
: learn

Why
: Answers the TOCTOU of shared memory by remapping on send

Sources
: mmcaps

Checked on
: 2026-12-07

Maturity
: experimental

Home
: https://www.ibr.cs.tu-bs.de/

Broke
: A prototype (EuroSec 2026)

Passes
: shared

Contract
: none

Transport
: none


<a id="service-sockets"></a>
### Socket activation and kTLS (transport handed to the program)

Family
: ipc-and-transport

Types
: the OS opens and holds the socket; the program receives a descriptor; record crypto in the kernel

Stance
: adopt

Why
: Already the OS plug for local binding; it is how the actor decision binds a service

Sources
: man-sd-notify,kernel-ktls

Checked on
: 2026-12-07

Maturity
: production

Broke
: Hands over a descriptor, not a contract: the bytes on it are still unsaid

Passes
: handle

Contract
: none

Transport
: os-plug


<a id="reason-ocaml"></a>
### Reason over OCaml (and ReScript, which left)

Family
: syntax-view

Types
: a second surface syntax over OCaml's Parsetree; refmt prints one program in either

Stance
: learn

Why
: the proof that a second syntax over one AST works in production - and the warning: ReScript took the skin, grew its own semantics and dropped Reason in v11

Sources
: rescript-rebrand-2020,rescript-pr-5683

Checked on
: 2026-12-07

Maturity
: stable

Home
: https://reasonml.github.io

Broke
: the skin became its own language and community (ReScript, 2020; v11 removed Reason)

Holds
: OCaml's parse tree (Parsetree)

Views
: round-trip


<a id="camlp5"></a>
### camlp5 (OCaml's revised syntax)

Family
: syntax-view

Types
: OCaml AST with normal and revised syntaxes; pr_o and pr_r print one program in either

Stance
: learn

Why
: conversion between two syntaxes by printers is old and works; nobody used the second syntax, and comments and layout do not survive

Sources
: camlp5-revsynt

Checked on
: 2026-12-07

Maturity
: stable

Home
: https://camlp5.github.io

Broke
: the revised syntax was barely used; comments and layout are lost in conversion (from the known record)

Holds
: OCaml's AST

Views
: round-trip


<a id="scala3-two-layouts"></a>
### Scala 3: braces and indentation

Family
: syntax-view

Types
: one compiler's trees printed in two layouts; -rewrite -indent / -no-indent converts a codebase

Stance
: learn

Why
: an industrial compiler converts between two layouts of one language - and its community split over which, with bugs in the rewrite

Sources
: scala3-rewriting,scala-remove-rewrite

Checked on
: 2026-12-07

Maturity
: production

Home
: https://docs.scala-lang.org/scala3/

Broke
: rewrite bugs; a proposal to remove the options; two styles argued over

Holds
: the compiler's trees

Views
: round-trip


<a id="lean4-notation"></a>
### Lean 4 notation, macros and delaborator (also Rocq Notation, Agda mixfix)

Family
: syntax-view

Types
: user-made syntax that both parses and prints back, hygienically; terms elaborated into one kernel language

Stance
: learn

Why
: the strongest proof that notation is a view over one core: you add syntax and the printer uses it - inside one language family, best-effort per notation

Sources
: lean-beyond-notations

Checked on
: 2026-12-07

Maturity
: production

Home
: https://lean-lang.org

Broke
: printing back is best-effort per notation; ambiguity, the printer picks one

Holds
: Syntax trees, elaborated into Expr (kernel terms)

Views
: round-trip


<a id="racket-hash-lang"></a>
### Racket #lang

Family
: syntax-view

Types
: any reader turns text into syntax objects; every language expands into Racket's core; modules of different languages interoperate

Stance
: learn

Why
: a language as a front end, literally: many surfaces, one core, one module system - but expansion cannot be undone into another #lang

Sources
: rhombus-oopsla-2023

Checked on
: 2026-12-07

Maturity
: production

Home
: https://racket-lang.org

Holds
: the fully expanded program in core forms

Views
: one-way


<a id="infix-over-sexprs"></a>
### Infix over s-expressions: Dylan, Julia, sweet-expressions (SRFI 110), Wisp (SRFI 119)

Family
: syntax-view

Types
: an infix or indented surface over Lisp data

Stance
: leave

Why
: old and repeated; Dylan dropped its prefix syntax, the readable-Lisp efforts were not adopted; Julia keeps one infix surface over Expr

Checked on
: 2026-12-07

Maturity
: stable

Broke
: Dylan's two syntaxes collapsed to one; SRFI 110 and 119 not adopted (from the known record)

Holds
: s-expressions (Julia's Expr)

Views
: one-way


<a id="intentional-programming"></a>
### Intentional Programming (Simonyi; Intentional Software)

Family
: structure-editor

Types
: a tree of intentions shown as C#, Lisp-like text, tables

Stance
: leave

Why
: showed the whole idea publicly; Microsoft did not ship it in 2001, the company turned to office productivity and was acquired in 2017

Sources
: intentional-msft-2017

Checked on
: 2026-12-07

Maturity
: historical

Broke
: never shipped as programming; absorbed into Office

Holds
: the intentions tree

Views
: round-trip


<a id="enso"></a>
### Enso (formerly Luna)

Family
: structure-editor

Types
: one program shown as connected nodes and as text, kept in sync

Stance
: learn

Why
: two editable views of one program, shipped - with a long list of sync bugs, and a move toward data analytics

Sources
: enso-devblog-2020

Checked on
: 2026-12-07

Maturity
: stable

Home
: https://enso.org

Broke
: keeping the two views in sync was buggy

Holds
: one AST behind both views

Views
: round-trip


<a id="isomorf"></a>
### Isomorf

Family
: syntax-view

Types
: a language shown in a syntax of the user's choice

Stance
: leave

Why
: the author's exact idea, as a startup around 2017; gone, and why is not known yet

Sources
: structural-editors-list

Checked on
: 2026-12-07

Maturity
: historical

Broke
: not known yet

Holds
: the language's AST

Views
: round-trip


<a id="dion-systems"></a>
### Dion Systems

Family
: structure-editor

Types
: structured C-like code with projectional views (Handmade talk)

Stance
: unknown

Why
: a demo of many views over one structure; never shipped, why not known yet

Sources
: structural-editors-list

Checked on
: 2026-12-07

Maturity
: historical

Broke
: not known yet

Holds
: a structured program

Views
: round-trip


<a id="projectured"></a>
### ProjecturEd

Family
: structure-editor

Types
: typed data shown as JSON, Markdown, Julia or graphics; edits in any view are typed operations on the data

Stance
: learn

Why
: new (September 2026) and the idea stated plainly: the data is the source, every view is computed from it

Sources
: projectured-2026

Checked on
: 2026-12-07

Maturity
: young

Holds
: one typed data structure

Views
: round-trip


<a id="roslyn"></a>
### Roslyn (.NET compiler platform)

Family
: code-database

Types
: full-fidelity red-green syntax trees for C# and VB, with the semantic model over them

Stance
: learn

Why
: solved text to tree to text exactly, inside an industrial compiler; rust-analyzer's rowan took its shape

Sources
: roslyn-overview,lippert-red-green

Checked on
: 2026-12-07

Maturity
: production

Home
: https://github.com/dotnet/roslyn

Holds
: an immutable green tree with a red facade; every token, space and comment

Views
: one


<a id="language-workbenches"></a>
### Language workbenches: Spoofax, Xtext, Rascal

Family
: language-workbench

Types
: a grammar gives a parser, an AST and a pretty-printer; several notations per language

Stance
: leave

Why
: make a language's parser and printer from one definition - used for small DSLs, not for a systems language one already has

Sources
: mps-faq

Checked on
: 2026-12-07

Maturity
: stable

Broke
: niche: DSLs (from the known record)

Holds
: the AST its grammar defines

Views
: round-trip


<a id="universal-asts"></a>
### Universal ASTs: Babelfish UAST, GitHub Semantic, srcML

Family
: code-database

Types
: one normalised tree across many languages, roles instead of each language's nodes

Stance
: leave

Why
: the semantics of languages do not line up, so a shared tree stays read-only; source{d} folded, Semantic archived 2025-04-01

Sources
: bblfsh-docs,github-semantic

Checked on
: 2026-12-07

Maturity
: dormant

Broke
: Semantic archived; source{d} folded

Holds
: a universal AST

Views
: read-only


<a id="graalvm-truffle"></a>
### GraalVM Truffle (polyglot)

Family
: polyglot-runtime

Types
: languages written as self-specialising AST interpreters on one framework, sharing memory and values through interop

Stance
: leave

Why
: many languages in one process, but each keeps its own tree; shared only at the interop boundary, not one program

Sources
: graalvm-polyglot

Checked on
: 2026-12-07

Maturity
: production

Home
: https://www.graalvm.org

Holds
: each language's own AST, on one interpreter and JIT

Views
: read-only


<a id="decompilers"></a>
### Decompilers and lifters: Ghidra (P-code), RetDec, rev.ng, remill/McSema

Family
: decompiler

Types
: machine code lifted into one IR (P-code, LLVM IR) and printed as C

Stance
: learn

Why
: reversibility from the bottom: one IR under many instruction sets, and readable C - not the program written: names, types and structure are guessed

Sources
: revng-defcon33

Checked on
: 2026-12-07

Maturity
: production

Broke
: the produced C keeps neither names nor the program's own structure

Holds
: P-code or LLVM IR lifted from machine code

Views
: one-way


<a id="boomerang-lenses"></a>
### Boomerang and bidirectional lenses

Family
: syntax-view

Types
: a view of a source with get and put laws, so an edited view goes back without loss; keyed alignment

Stance
: learn

Why
: the laws a switchable view must obey to be honest; proven for regular string formats only

Sources
: boomerang-popl08

Checked on
: 2026-12-07

Maturity
: historical

Home
: https://www.seas.upenn.edu/~harmony/

Holds
: the source text, with a lens to each view

Views
: round-trip


<a id="rustc-public"></a>
### rustc_public (formerly Stable MIR)

Family
: code-database

Types
: a SemVer-minded API over rustc's MIR, types and layouts for tools

Stance
: learn

Why
: the only door to a Rust structure below syntax that may become stable; not on crates.io yet, publishing it is a 2026 goal

Sources
: rustc-public-goal-2026,rustc-public-repo

Checked on
: 2026-12-07

Maturity
: young

Home
: https://github.com/rust-lang/rustc_public

Holds
: rustc's MIR, behind a public API


<a id="unix-cli"></a>
### The Unix command line (argv, env, text streams)

Family
: interaction-surface

Types
: a program's start as strings, its output as text, composed by pipes

Stance
: adopt

Why
: Composition, automation, a record of what was done, thin remote links, CI, and agents; none of it needs a weak computer - kept, but as a rendering

Sources
: ritchie-unix-evolution,mcilroy-unix-foreword,pike-kernighan-program-design,stephenson-command-line,taoup-ch11

Checked on
: 2026-12-07

Maturity
: production

Broke
: Printed text became a contract nobody signed (Hyrum, Snover); precedence of flags, env and files re-coded per program (clig.dev); secrets in ps and /proc; ARG_MAX; quoting from the first pipe syntax

Cli
: first


<a id="git-porcelain"></a>
### git porcelain and plumbing

Family
: interaction-surface

Types
: two outputs per command: for people (may change) and for scripts (--porcelain, -z, stable)

Stance
: learn

Why
: The CLI-first world's own repair: a second, machine output bolted beside the human one

Sources
: git-status-porcelain,hyrums-law-site

Checked on
: 2026-12-07

Maturity
: production

Home
: https://git-scm.com/

Broke
: Each command needs its own stable twin; the default stays unstable by promise

Cli
: first


<a id="jc-libxo"></a>
### jc and libxo

Family
: interaction-surface

Types
: structure recovered from text after the fact (jc, ~200 parsers) or emitted by the tool on request (libxo)

Stance
: leave

Why
: Evidence of the drift: JSON reconstructed from what tools print

Sources
: jc-parsers

Checked on
: 2026-12-07

Maturity
: production

Home
: https://github.com/kellyjonbrazil/jc

Broke
: A parser per tool per version, always behind

Cli
: first


<a id="powershell"></a>
### PowerShell

Family
: interaction-surface

Types
: cmdlets as .NET types; objects in the pipeline; help and parameters read from metadata

Stance
: learn

Why
: The strongest test of the claim: Microsoft set out to replace the text model and kept a command line - typed, rendered from the cmdlet's type

Sources
: monad-manifesto,snover-text-not-contract,crescendo-readme

Checked on
: 2026-12-07

Maturity
: production

Home
: https://learn.microsoft.com/powershell/

Broke
: Objects stop at the process edge (remote gives property bags); wrapping native CLIs one by one (Crescendo) was archived

Cli
: rendered


<a id="lsp-dap-mcp"></a>
### LSP, DAP and MCP

Family
: interaction-surface

Types
: a tool's surface as a JSON-RPC protocol for editors and agents, declared by a specification or JSON Schema per tool

Stance
: learn

Why
: Editors went from M x N plugins to M + N servers; agents get typed tools - argv shrinks to 'start me'

Sources
: lsp-implementors,anthropic-code-execution-mcp,pubnub-mcp-cli,scale-mcp-vs-cli

Checked on
: 2026-12-07

Maturity
: production

Home
: https://microsoft.github.io/language-server-protocol/

Broke
: Compilers kept their command lines; MCP schemas loaded all at once cost context, and frontier agents did about as well through a CLI (Scale)

Cli
: beside


<a id="jupyter-kernels"></a>
### Jupyter kernels and notebooks

Family
: interaction-surface

Types
: a kernel messaging protocol and a stateful document

Stance
: learn

Why
: A rich interactive surface; papermill and nbconvert are its command-line clients

Sources
: jupyter-reproducibility

Checked on
: 2026-12-07

Maturity
: production

Home
: https://jupyter.org/

Broke
: About 24% of 1.4M notebooks ran, about 4% reproduced: hidden state and no record

Cli
: beside


<a id="applescript-sdef"></a>
### AppleScript scripting dictionaries and Apple Events

Family
: interaction-surface

Types
: an app's object model declared in an sdef XML dictionary, driven by Apple Events

Stance
: leave

Why
: A GUI program's typed surface declared by hand beside the code

Checked on
: 2026-12-07

Maturity
: production

Home
: https://developer.apple.com/library/archive/documentation/AppleScript/Conceptual/AppleScriptLangGuide/

Broke
: Dictionaries written apart from the code were thin or wrong; kept alive, not grown

Cli
: beside


<a id="app-intents"></a>
### Apple App Intents

Family
: interaction-surface

Types
: intents and entities as Swift types, metadata extracted at build time

Stance
: learn

Why
: Declared once in the source language, every surface (Shortcuts, Siri, Spotlight, widgets) rendered from it - argenv's shape, shipped

Sources
: app-intents

Checked on
: 2026-12-07

Maturity
: production

Home
: https://developer.apple.com/documentation/appintents

Broke
: One vendor's platform

Cli
: rendered


<a id="android-intents"></a>
### Android intents and content providers

Family
: interaction-surface

Types
: actions with a URI and extras between apps; providers as URI plus rows

Stance
: learn

Why
: A program's surface to others declared in its manifest, not its command line

Checked on
: 2026-12-07

Maturity
: production

Home
: https://developer.android.com/guide/components/intents-filters

Broke
: Extras are an untyped bundle: spoofing and crashes; providers, the typed table-shaped part, work

Cli
: beside


<a id="com-automation"></a>
### Windows COM and OLE automation

Family
: interaction-surface

Types
: interfaces described by type libraries, driven by any automation client

Stance
: leave

Why
: Type libraries made generic clients possible

Checked on
: 2026-12-07

Maturity
: production

Home
: https://learn.microsoft.com/windows/win32/com/

Broke
: Remote transparency (DCOM) and macro security failed

Cli
: beside


<a id="generated-clis"></a>
### CLIs generated from types (clap derive, AWS CLI, kubectl explain, gh api)

Family
: interaction-surface

Types
: the command line derived from a Rust struct or an API model

Stance
: adopt

Why
: The CLI as a rendering is everyday practice; argenv already renders help, man and completions from its declaration

Sources
: clap-derive,aws-cli-botocore,gh-api-manual

Checked on
: 2026-12-07

With rust
: inside

Maturity
: production

Broke
: A fully generated CLI is complete but not humane: AWS added hand-written s3 verbs over s3api

Cli
: rendered


<a id="lean-blueprints"></a>
### Lean blueprints: leanblueprint, Verso Blueprint, LeanArchitect

Family
: idea-model

Types
: definitions, lemmas and theorems with uses edges (statement apart from proof), each realised by a named Lean declaration; done or not read from the code

Stance
: learn

Why
: the one family that links an idea down to code and has the machine check the link: checkdecls confirms the declaration exists, sorry marks it not done; LeanArchitect works the edges out of the code because writing them twice drifted - the pattern for Rust

Sources
: leanblueprint-repo,verso-blueprint-repo,leanarchitect-2026,lean-fro-roadmap-y4

Checked on
: 2026-12-07

Maturity
: young

Users
: Fermat's Last Theorem, Liquid Tensor, Sphere Eversion projects

Home
: https://github.com/PatrickMassot/leanblueprint

Broke
: uses written by hand in LaTeX diverged from the code (LeanArchitect 2026)

Holds
: a dependency graph of labelled statements, each linked to the declaration that realises it

Views
: one-way


<a id="argument-models"></a>
### Argument models: IBIS, Toulmin, AIF, Argdown, Kialo

Family
: idea-model

Types
: issues, positions, claims, data, warrants, rebuttals; in AIF every relation is a node of its own (inference, conflict, preference)

Stance
: learn

Why
: the reasoning side of an idea is well modelled and renders as text or map (Argdown both ways); none reaches code; AIF's rule - a relation is a thing that can be backed or attacked - fits the author's 'an idea is connections'

Sources
: ibis-wikipedia,toulmin-model,aif-wikipedia,argdown,kialo-wikipedia,shum-hammond-1994

Checked on
: 2026-12-07

Maturity
: stable

Broke
: capture costs now and pays later; weak evidence of use (Buckingham Shum and Hammond)

Holds
: a graph of statements joined only through typed relation nodes

Views
: round-trip


<a id="design-rationale"></a>
### Design rationale: QOC, DRL, ADRs (Nygard, MADR)

Family
: idea-model

Types
: questions, options, criteria, assessments; context, options, decision, consequences

Stance
: learn

Why
: our decisions table is this, with supersedes, amends and tracked-by; the lesson is the obstacle - rationale vaporises when not recorded and rots when kept apart

Sources
: qoc-maclean,madr,burge-dr-uncertainty,jansen-bosch-2005

Checked on
: 2026-12-07

Maturity
: production

Home
: https://github.com/adr/madr

Broke
: capture is the key difficulty (Burge); knowledge vaporisation (Jansen and Bosch)

Holds
: a decision with its options and criteria; ADRs as prose files beside the code

Views
: one


<a id="goal-models"></a>
### Goal models: KAOS, i*, GRL, GSN

Family
: idea-model

Types
: goals refined AND/OR, obstacles, agents, operations; GSN: goal, strategy, solution (evidence), context, assumption

Stance
: learn

Why
: the purpose side, with refinement and obstruction as typed edges; GSN ends each goal in evidence - our failing-test convention; iStar 2.0 never finished standardising

Sources
: kaos-lamsweerde,istar2-guide,gsn-v3

Checked on
: 2026-12-07

Maturity
: stable

Broke
: formality against adoption; iStar's standard unfinished

Holds
: a goal graph down to operations (KAOS) or to evidence (GSN)

Views
: one


<a id="traceability-standards"></a>
### Requirements traceability: OSLC RM, ReqIF, SysML v2, Sphinx-Needs, StrictDoc

Family
: idea-model

Types
: requirements with typed links - implementedBy, satisfiedBy, validatedBy; markers in code comments

Stance
: learn

Why
: reaches code, but the link is only stated and checked to exist, never checked for meaning; OSLC's relation names are worth reusing rather than inventing

Sources
: oslc-rm-21,reqif-omg,sysml-v2-release,sphinx-codelinks,strictdoc-guide

Checked on
: 2026-12-07

Maturity
: production

Broke
: trace links rot; StrictDoc's code tracing still experimental; no standard for links into code (ReqIF)

Holds
: requirements and their trace links, as linked data or XML

Views
: one-way


<a id="meaning-graphs"></a>
### Meaning as a graph: concept maps, conceptual graphs, OWL/BFO, AMR, FrameNet, RST

Family
: idea-model

Types
: concepts and propositions; classes and properties; a sentence's meaning as a graph of roles; relations between spans of text

Stance
: learn

Why
: AMR shows one graph for many sentences that mean the same - the author's 'not tied to words' - but one sentence at a time; OWL is heavy and open-world; RST's analysts disagree on relations

Sources
: novak-canas-cmap,sowa-thematic,owl2-primer,bfo-iso,amr-2013,framenet-wikipedia,rst-sfu

Checked on
: 2026-12-07

Maturity
: stable

Broke
: annotation cost (AMR); relations analysts cannot tell apart (RST)

Holds
: concepts and typed relations, apart from the words that say them

Views
: one-way


<a id="literate-programming"></a>
### Literate programming: WEB, org-babel; Isabelle's document model

Family
: idea-model

Types
: prose and code chunks woven into a document and tangled into a program; a prover-checked document

Stance
: leave

Why
: the code cannot drift from the text that holds it, but the idea is prose in one reading order, not structure; Isabelle/PIDE shows a checked document, for proofs

Sources
: knuth-literate,pide-2019

Checked on
: 2026-12-07

Maturity
: stable

Broke
: one reading order; little adoption outside Knuth's own work

Holds
: the program inside the idea's prose

Views
: one-way


<a id="explorable-explanations"></a>
### Explorable explanations and the ladder of abstraction (Bret Victor)

Family
: idea-model

Types
: a running model with its parameters, shown at several levels of abstraction

Stance
: learn

Why
: an idea rendered as something to move, not to read - the author's interactive rendering; essays, no general tool

Sources
: victor-explorable,victor-ladder

Checked on
: 2026-12-07

Maturity
: historical

Home
: https://worrydream.com/ExplorableExplanations/

Holds
: a model that runs

Views
: round-trip
