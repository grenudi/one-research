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
: 5.24.1 on 2026-10-29 (seen 2026-12-02)

Cost
: C++ daemon; tables are flat with joins by value; Rust bindings are third-party (osquery-rust-ng 2.0.0)

Stance
: learn

Why
: closest existing thing to tad for live system facts; the table-spec idea transfers

Sources
: osquery-sdk, osquery-specs, crates-io, gh-repo-metadata

Checked on
: 2026-12-02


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
: described as under active development; no date read (seen 2026-12-02)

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
: last release v0.7.6 2023-12-11, last push 2024-12-04 (seen 2026-12-02)

Cost
: no stability or storage-compatibility promise before 1.0; quiet for two years

Stance
: leave

Why
: right shape, activity too low to build on

Sources
: code-data-gh-readmes, code-data-crates-io, code-data-gh-metadata

Checked on
: 2026-12-02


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
