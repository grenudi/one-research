<!-- Generated from data/ by tad. Do not edit by hand. -->

# Symptoms

<a id="duplicated-libraries"></a>
### Duplicated, vendored and bundled libraries

Pos
: 1

Explained
: A program carries its own copy of a library - zlib, OpenSSL, a whole Chromium - or links it statically, instead of using the system's. A fix to the library then reaches nobody until every copy is found and every binary rebuilt.

Evidence
: Debian's hand-kept embedded-code-copies list: about 720 libraries, about 2,049 embedding entries, zlib 43 (counted 2026-12-07). The 2002 zlib double free (CVE-2002-0059) sent advisories chasing private copies; no final count was ever made. Debian 13 cannot rebuild statically linked packages, so Go and Rust get limited security support (LWN 2025).

Measured here
: 5 Chromium copies side by side: the distro's electron42 (335 MB) and electron43 (339 MB), and claude-desktop (670 MB), vscodium (933 MB), winboat (372 MB) each carrying its own; zlib, libssl, libcrypto, libsqlite3: 10 files, all owned by pacman; serde compiled 17 times across 47 cargo target trees (13 GB) - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Longer exposure to known flaws; rebuild infrastructure; unbundling patches; disk

Who pays
: Security teams first, then users; distro maintainers

Root
: no-contract

Root why
: C has no ABI or version contract an upstream can rely on across distros, and no distro can rebuild statically linked binaries across its archive; the copies are a workaround of that, chosen by people who know the ground (Electron, Go and Rust designers).

Sources
: debian-embedded-code-copies,cve-2002-0059-zlib,lwn-apt-rust-2025,debian-policy-manual,fedora-bundling-policy,electron-size-issue-2003

Checked on
: 2026-12-07


<a id="language-managers-beside-the-distro"></a>
### Language package managers beside the distro's

Pos
: 2

Explained
: pip, npm, cargo, gem and go install onto the machine the distro manages, or build trees of their own, each with its own resolver and trust.

Evidence
: PEP 668 (2021), written by Debian, Ubuntu and PyPA maintainers: one pip install can break dnf, and sudo pip can delete distro-owned files - cured by a marker file that declares the environment owned. npm: an average package trusts 79 packages and 39 maintainers; up to 40% depend on code with a known flaw (Zimmermann 2019); left-pad (2016), event-stream (2018).

Measured here
: ~/.cargo 2.3 GB, ~/go 2.0 GB plus ~/.cache/go-build 2.5 GB, ~/.npm 722 MB, ~/.cache/pip 25 MB; nothing pip-installed under ~/.local/lib; 278 Python packages from pacman - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Broken systems, supply-chain compromises, trees security tools cannot see

Who pays
: Users and operators; distros carry the bug reports

Root
: no-contract

Root why
: No ownership boundary and no shared way to declare a dependency between language and OS; PEP 668 shows the cure was a declared boundary, written by people who knew the ground well.

Sources
: pep-668,zimmermann-npm-2019,left-pad-2016,npm-event-stream-2018

Checked on
: 2026-12-07


<a id="curl-pipe-sh"></a>
### Installers piped from the web (curl | sh)

Pos
: 3

Explained
: A script fetched over HTTPS runs at once, often as root, and no package database records what it did.

Evidence
: A server can tell from timing that its script is piped into a shell and serve another one (ShellDetect); Varda (2015) grants it is about as trustworthy as npm over HTTPS, but untracked and unremovable; Elastic ships a detection rule for the pattern.

Measured here
: /usr/local holds 4 files; ~/.local/bin holds 49 entries no package manager owns - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Trust risk; files no tool tracks or removes; nothing to audit

Who pays
: Users and administrators; security teams

Root
: incentive

Root why
: One script reaches every distro where N packages would be needed (symptom 9); running it as root without a manifest is where disregard of the ground also shows.

Sources
: varda-curl-bash-2015

Checked on
: 2026-12-07


<a id="containers-around-the-distro"></a>
### Containers, Flatpak, Snap and AppImage as a way around the distro

Pos
: 4

Explained
: The application ships its own runtime, whole or in part, and the distro's libraries are bypassed.

Evidence
: Flatpak's own reason: every distribution has its own incompatible package formats. Flathub apps shipped git 2.9.3 still open to CVE-2018-11235 (flatkill). Docker Hub 2016: the median :latest image had 153 known vulnerabilities (community) and 76 (official), children inheriting 80+ (Shu 2017).

Measured here
: 12 container images, among them 4 distro bases (archlinux, debian:trixie, fedora, alpine in 4 tags); no Flatpak or Snap; 1 AppImage - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Disk, stale libraries, scanning images instead of packages; the distro loses fixing a library once

Who pays
: Users; security teams

Root
: no-contract

Root why
: No stable cross-distro runtime ABI, said by Flatpak's authors themselves; the stale libraries come from a second owner with no rebuild duty.

Sources
: flatpak-introduction,flatkill,shu-docker-hub-2017

Checked on
: 2026-12-07


<a id="version-drift"></a>
### Version drift: one library in many versions

Pos
: 5

Explained
: One build graph or one machine holds several versions of the same library, and environments drift apart: works on my machine.

Evidence
: Cargo keeps duplicates across semver-incompatible versions and warns they cause problems when types cross them; cargo tree -d exists for build time and size. Semver: non-major breaking releases fell from 67.7% to 16% once checked (Ochoa 2022).

Measured here
: The cargo registry holds 828 crates in 1,197 versions (syn 11, cc 8, toml 7, hashbrown 7); the Go module cache 115 modules in 147 versions - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Build time, type mismatches, binary size, more versions to patch

Who pays
: Developers, then users and security teams

Root
: no-contract

Root why
: Semver is a promise nobody checks unless a tool does; resolvers allow duplicates rather than fail - partly a deliberate trade so upgrades can be independent.

Sources
: cargo-resolver-docs,ochoa-semver-2022

Checked on
: 2026-12-07


<a id="many-config-formats"></a>
### Many configuration formats

Pos
: 6

Explained
: INI, YAML, TOML, JSON, XML and private syntaxes, each program with its own parser and quirks, and nothing that says what a key means.

Evidence
: 546 real misconfigurations: 12.2-29.7% of parameter mistakes came from inconsistent values across parameters (Yin 2011); no study counts the formats in use.

Measured here
: /etc by extension: .rules 373, .conf 178, .yaml 142, .json 15, .xml 11, .cfg 7, .properties 5, and 213 files with none - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Misconfigurations and outages; parsers written again

Who pays
: Administrators and users; developers

Root
: no-contract

Root why
: The syntaxes differ less than the fact that no schema declares the meaning of the keys.

Sources
: yin-config-errors-2011

Checked on
: 2026-12-07


<a id="init-scripts-per-distro"></a>
### Init scripts per distro, before units

Pos
: 7

Explained
: Before systemd each daemon carried a shell init script per distro family, each different.

Evidence
: Upstream init scripts usually had a different implementation per distribution (fedora-devel 2010); over 1,000 unit files in Fedora shareable unchanged across distros (Debian init debate).

Measured here
: 662 units shipped, 1 script in /etc/init.d - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Duplicated, hard-to-debug scripts

Who pays
: Distro maintainers (before systemd)

Root
: no-contract

Root why
: Once one declared contract existed, upstream shipped one unit - the clearest case where adding a contract removed the N-way duplication.

Sources
: fedora-devel-unit-files-2010,debian-initsystem-debate,poettering-biggest-myths

Checked on
: 2026-12-07


<a id="one-daemon-packaged-n-ways"></a>
### The same program packaged N ways

Pos
: 8

Explained
: Every distro repackages the same upstream with its own patches, version and layout.

Evidence
: Repology maps one upstream to its package in more than 300 repositories; about 1,000 uploading Debian Developers and 22 Arch developers with 70 package maintainers each repackage much the same upstreams (observed 2026-12-07); Repology's per-project counts were not reachable on 2026-12-07 - not known yet.

Cost
: N times the packaging; bug reports against versions upstream never shipped

Who pays
: Distro maintainers; upstreams

Root
: no-contract

Root why
: No shared contract on build, layout and patch policy; the independent review distros give is real worth kept.

Sources
: repology-api,debian-nm-stats,arch-people

Checked on
: 2026-12-07


<a id="distro-count"></a>
### The number of distributions

Pos
: 9

Explained
: Hundreds of distributions, each a target an application must be built and tested for.

Evidence
: DistroWatch 2024: 958 listed, 274 active (323 in 2011, 285 in 2014 - falling); Torvalds at DebConf14: no binary for Linux, only per distro release, so Subsurface ships for Windows and macOS (Hertzog 2014); at least 91 Debian derivatives (2019).

Measured here
: This machine is itself a derivative: CachyOS on Arch, 1,821 packages, 7 foreign - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: N build targets or none; users get Flatpak or curl | sh instead

Who pays
: Application developers, then users

Root
: necessary

Root why
: Tastes, experiments and governance forks are real and fed back (Arch Wiki, Clear Linux into CachyOS, Devuan); the waste is not the count of tastes but that each brings its own contract - the missing ABI contract Torvalds names.

Sources
: distrowatch-2024,hertzog-distributing-apps-2014,debian-derivatives-census,geer-cyberinsecurity-2003

Checked on
: 2026-12-07


<a id="one-off-scripts"></a>
### One-off scripts that change the machine

Pos
: 10

Explained
: make install into /usr, npm postinstall, sudo pip, setup scripts: writes no package manager knows of.

Evidence
: PEP 668's sudo pip failure; npm install scripts carried event-stream; no counted study of make install damage - not known yet.

Measured here
: 49 entries in ~/.local/bin and 4 files in /usr/local no package owns - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Machines that cannot be reproduced or cleaned

Who pays
: Users and administrators

Root
: ignorance

Root why
: Where not knowing who owns /usr fits best - helped by there being no way to declare a directory's owner, which PEP 668 later added for Python alone.

Sources
: pep-668,npm-event-stream-2018

Checked on
: 2026-12-07


<a id="size-growth"></a>
### Software grows faster than what it does

Pos
: 11

Explained
: Each version is larger and slower for the same work; each application carries a runtime.

Evidence
: Wirth 1995: software slows faster than hardware speeds up; Prokopov 2018: Windows 95 30 MB, Windows 10 4 GB, a keyboard app 150 MB; an Electron hello-world 48-66 MB.

Measured here
: Three bundled Chromiums: 372, 670 and 933 MB - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Disk, memory, battery, slow devices

Who pays
: Users, invisibly to the maker

Root
: incentive

Root why
: Cheap hardware and costs paid by someone else (Wirth); Electron is also symptoms 1 and 9 again - no cross-OS GUI contract.

Sources
: wirth-lean-software-1995,prokopov-disenchantment-2018,electron-size-issue-2003

Checked on
: 2026-12-07


<a id="unowned-critical-dependencies"></a>
### Critical dependencies nobody is paid to keep

Pos
: 12

Explained
: A package everyone depends on is kept by one volunteer, or handed to a stranger.

Evidence
: About 140 of 150,000+ npm maintainers could halve the ecosystem's risk (Zimmermann 2019); event-stream handed to a stranger (2018); xz (2024) came in through a long-trusted volunteer and a distro-specific patch.

Cost
: Supply-chain compromise

Who pays
: Everyone downstream

Root
: incentive

Root why
: Free labour with nobody owning the seam; no contract for who keeps what.

Sources
: zimmermann-npm-2019,npm-event-stream-2018,xz-backdoor-2024

Checked on
: 2026-12-07


<a id="copies-invisible-to-tools"></a>
### Bundled copies invisible to the tools

Pos
: 13

Explained
: No tool can say which copies of what a distro provides are carried by the software on a machine.

Evidence
: Debian keeps embedded-code-copies by hand; Fedora's Provides: bundled() is declared by the packager, not observed; Debian's Static-Built-Using proposed 2022, not adopted (LWN 2025); osquery has file and package tables but no relation between them.

Measured here
: 0 tools named the three bundled Chromiums; they were found by hand with find - CachyOS lab machine, 2026-12-07, research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt

Cost
: Security work by hand; drift unseen

Who pays
: Security teams; distro maintainers

Root
: no-contract

Root why
: The metadata that would make copies a query is missing - the gap this research's failing test names.

Sources
: debian-embedded-code-copies,fedora-bundling-policy,lwn-apt-rust-2025,osquery-readme

Checked on
: 2026-12-07
