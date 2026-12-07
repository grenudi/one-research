# Koyaanisqatsi: software out of balance

*Koyaanisqatsi* is Hopi for "life out of balance", the title of Godfrey Reggio's 1982 film. Here it names the bloat and mess of software on a Linux machine, and asks where it comes from.

**The question.** Software on Linux is heavy and tangled: the same library copied into many programs, a second and third package manager beside the system's, installers piped from the web, whole runtimes carried in containers, versions drifting apart, hundreds of distributions. The author's thesis: it all comes from one split in how people think - kernel people do the kernel, language people do languages, and an application developer is allowed, even praised, not to understand the system beneath, and so messes it up. Is that the cause, and what would cure it?

**The answer.** Partly. The split is real and needed - nobody can know thirty million lines - and praising ignorance does harm. But in 8 of 13 symptoms the people who go around the system know it well and go around it on purpose, because the seam between a program and the OS has no contract: nothing declares what a program needs, writes or starts, and nothing answers or refuses. Every cure that worked was such a contract made checkable - systemd units ended per-distro init scripts, PEP 668 ended pip breaking the distro. So: keep the division of labour, make each seam declare and answer, and let tastes be options over one declaration, not distributions with contracts of their own.

**What comes next.** First, make the first symptom a question the machine answers: which copies does the software here carry of what the distro already provides - five Chromiums were found by hand on the author's machine, and no tool names them. Then let a developer ask the same before acting: for each thing my program needs, who here provides it, and what would I duplicate. Then measure the symptoms beyond one machine.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q idea-koyaanisqatsi`, 2026-12-07) - 13 symptoms, each with the cause its evidence points to, 75 sources each read on the day it names, and measures taken on one machine. It joins [what a script needs](needs.md), [every program an actor](actors.md), [a program's surface](a-programs-surface.md), [the OS described as data](os-data.md) and [a program's composition](a-program-composition.md).*

## 1. The split, drawn

Each layer of a Linux machine has its own people. Between two layers runs a seam. What matters is what crosses each seam, and whether anything declares it. Where something does, the people on either side need not know each other's layer. Where nothing does, each side guesses, or goes around.

```mermaid
flowchart TB
    app["the application<br/><i>its developer</i>"]
    lang["the language stack: compiler, std, cargo, pip, npm<br/><i>language people</i>"]
    distro["the distribution: packages, units, users, /etc<br/><i>distro maintainers</i>"]
    kernel["the kernel<br/><i>kernel people</i>"]
    app -- "what it needs, writes, starts, reads:<br/><b>nothing declared, nothing answers</b>" --- distro
    app -- "dependencies: declared in Cargo.toml, package.json<br/>(a contract of its own, beside the distro's)" --- lang
    lang -- "who owns the environment:<br/>declared only for Python (PEP 668)" --- distro
    distro -- "system calls, /proc, /sys:<br/><b>we do not break userspace</b>" --- kernel
    around["the ways around: bundled copies, curl | sh,<br/>containers, Flatpak, one-off scripts"]
    app -.-> around -.-> kernel
    classDef none fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef part fill:#fef3c7,stroke:#b45309,color:#111827
    classDef held fill:#dcfce7,stroke:#15803d,color:#111827
    class around none
```

*What to see: the one seam with a contract that holds, kernel to everything above, is the one nobody goes around. The seam between an application and the distribution carries nothing declared. Every way around it, dotted, runs from the application past the distribution.*

## 2. The symptoms, each to the cause its evidence points to

Each symptom was read on its own: what the people who cause it say, what fixed it where something did, and who pays. The cause was not assumed.

```mermaid
flowchart LR
    duplicated_libraries["1. Duplicated, vendored and bundled libraries"]
    language_managers_beside_the_distro["2. Language package managers beside the distro's"]
    curl_pipe_sh["3. Installers piped from the web (curl | sh)"]
    containers_around_the_distro["4. Containers, Flatpak, Snap and AppImage as a way around the distro"]
    version_drift["5. Version drift: one library in many versions"]
    many_config_formats["6. Many configuration formats"]
    init_scripts_per_distro["7. Init scripts per distro, before units"]
    one_daemon_packaged_n_ways["8. The same program packaged N ways"]
    distro_count["9. The number of distributions"]
    one_off_scripts["10. One-off scripts that change the machine"]
    size_growth["11. Software grows faster than what it does"]
    unowned_critical_dependencies["12. Critical dependencies nobody is paid to keep"]
    copies_invisible_to_tools["13. Bundled copies invisible to the tools"]
    r_no_contract{{"No contract at the seam<br/>8 of 13"}}
    r_incentive{{"It pays to go around<br/>3 of 13"}}
    r_ignorance{{"Ignorance of the ground<br/>1 of 13"}}
    r_necessary{{"A real need<br/>1 of 13"}}
    duplicated_libraries --> r_no_contract
    language_managers_beside_the_distro --> r_no_contract
    curl_pipe_sh --> r_incentive
    containers_around_the_distro --> r_no_contract
    version_drift --> r_no_contract
    many_config_formats --> r_no_contract
    init_scripts_per_distro --> r_no_contract
    one_daemon_packaged_n_ways --> r_no_contract
    distro_count --> r_necessary
    one_off_scripts --> r_ignorance
    size_growth --> r_incentive
    unowned_critical_dependencies --> r_incentive
    copies_invisible_to_tools --> r_no_contract
    classDef nc fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef inc fill:#fef3c7,stroke:#b45309,color:#111827
    classDef ign fill:#dbeafe,stroke:#1d4ed8,color:#111827
    classDef nec fill:#dcfce7,stroke:#15803d,color:#111827
    class r_no_contract nc
    class r_incentive inc
    class r_ignorance ign
    class r_necessary nec
```

- **No contract at the seam** - nothing declares what crosses between the layers, so each side guesses or goes around: Duplicated, vendored and bundled libraries; Language package managers beside the distro's; Containers, Flatpak, Snap and AppImage as a way around the distro; Version drift: one library in many versions; Many configuration formats; Init scripts per distro, before units; The same program packaged N ways; Bundled copies invisible to the tools.
- **It pays to go around** - the maker saves effort and someone else pays: Installers piped from the web (curl | sh); Software grows faster than what it does; Critical dependencies nobody is paid to keep.
- **Ignorance of the ground** - the maker did not know who owns what beneath: One-off scripts that change the machine.
- **A real need** - the layer does not meet a need people really have: The number of distributions.

| # | Symptom | The evidence | On our machine | Who pays | Cause |
|---|---|---|---|---|---|
| 1 | **Duplicated, vendored and bundled libraries** | Debian's hand-kept embedded-code-copies list: about 720 libraries, about 2,049 embedding entries, zlib 43 (counted 2026-12-07). The 2002 zlib double free (CVE-2002-0059) sent advisories chasing private copies; no final count was ever made. Debian 13 cannot rebuild statically linked packages, so Go and Rust get limited security support (LWN 2025). | 5 Chromium copies side by side: the distro's electron42 (335 MB) and electron43 (339 MB), and claude-desktop (670 MB), vscodium (933 MB), winboat (372 MB) each carrying its own; zlib, libssl, libcrypto, libsqlite3: 10 files, all owned by pacman; serde compiled 17 times across 47 cargo target trees (13 GB) | Security teams first, then users; distro maintainers | No contract at the seam |
| 2 | **Language package managers beside the distro's** | PEP 668 (2021), written by Debian, Ubuntu and PyPA maintainers: one pip install can break dnf, and sudo pip can delete distro-owned files - cured by a marker file that declares the environment owned. npm: an average package trusts 79 packages and 39 maintainers; up to 40% depend on code with a known flaw (Zimmermann 2019); left-pad (2016), event-stream (2018). | ~/.cargo 2.3 GB, ~/go 2.0 GB plus ~/.cache/go-build 2.5 GB, ~/.npm 722 MB, ~/.cache/pip 25 MB; nothing pip-installed under ~/.local/lib; 278 Python packages from pacman | Users and operators; distros carry the bug reports | No contract at the seam |
| 3 | **Installers piped from the web (curl / sh)** | A server can tell from timing that its script is piped into a shell and serve another one (ShellDetect); Varda (2015) grants it is about as trustworthy as npm over HTTPS, but untracked and unremovable; Elastic ships a detection rule for the pattern. | /usr/local holds 4 files; ~/.local/bin holds 49 entries no package manager owns | Users and administrators; security teams | It pays to go around |
| 4 | **Containers, Flatpak, Snap and AppImage as a way around the distro** | Flatpak's own reason: every distribution has its own incompatible package formats. Flathub apps shipped git 2.9.3 still open to CVE-2018-11235 (flatkill). Docker Hub 2016: the median :latest image had 153 known vulnerabilities (community) and 76 (official), children inheriting 80+ (Shu 2017). | 12 container images, among them 4 distro bases (archlinux, debian:trixie, fedora, alpine in 4 tags); no Flatpak or Snap; 1 AppImage | Users; security teams | No contract at the seam |
| 5 | **Version drift: one library in many versions** | Cargo keeps duplicates across semver-incompatible versions and warns they cause problems when types cross them; cargo tree -d exists for build time and size. Semver: non-major breaking releases fell from 67.7% to 16% once checked (Ochoa 2022). | The cargo registry holds 828 crates in 1,197 versions (syn 11, cc 8, toml 7, hashbrown 7); the Go module cache 115 modules in 147 versions | Developers, then users and security teams | No contract at the seam |
| 6 | **Many configuration formats** | 546 real misconfigurations: 12.2-29.7% of parameter mistakes came from inconsistent values across parameters (Yin 2011); no study counts the formats in use. | /etc by extension: .rules 373, .conf 178, .yaml 142, .json 15, .xml 11, .cfg 7, .properties 5, and 213 files with none | Administrators and users; developers | No contract at the seam |
| 7 | **Init scripts per distro, before units** | Upstream init scripts usually had a different implementation per distribution (fedora-devel 2010); over 1,000 unit files in Fedora shareable unchanged across distros (Debian init debate). | 662 units shipped, 1 script in /etc/init.d | Distro maintainers (before systemd) | No contract at the seam |
| 8 | **The same program packaged N ways** | Repology maps one upstream to its package in more than 300 repositories; about 1,000 uploading Debian Developers and 22 Arch developers with 70 package maintainers each repackage much the same upstreams (observed 2026-12-07); Repology's per-project counts were not reachable on 2026-12-07 - not known yet. | not measured | Distro maintainers; upstreams | No contract at the seam |
| 9 | **The number of distributions** | DistroWatch 2024: 958 listed, 274 active (323 in 2011, 285 in 2014 - falling); Torvalds at DebConf14: no binary for Linux, only per distro release, so Subsurface ships for Windows and macOS (Hertzog 2014); at least 91 Debian derivatives (2019). | This machine is itself a derivative: CachyOS on Arch, 1,821 packages, 7 foreign | Application developers, then users | A real need |
| 10 | **One-off scripts that change the machine** | PEP 668's sudo pip failure; npm install scripts carried event-stream; no counted study of make install damage - not known yet. | 49 entries in ~/.local/bin and 4 files in /usr/local no package owns | Users and administrators | Ignorance of the ground |
| 11 | **Software grows faster than what it does** | Wirth 1995: software slows faster than hardware speeds up; Prokopov 2018: Windows 95 30 MB, Windows 10 4 GB, a keyboard app 150 MB; an Electron hello-world 48-66 MB. | Three bundled Chromiums: 372, 670 and 933 MB | Users, invisibly to the maker | It pays to go around |
| 12 | **Critical dependencies nobody is paid to keep** | About 140 of 150,000+ npm maintainers could halve the ecosystem's risk (Zimmermann 2019); event-stream handed to a stranger (2018); xz (2024) came in through a long-trusted volunteer and a distro-specific patch. | not measured | Everyone downstream | It pays to go around |
| 13 | **Bundled copies invisible to the tools** | Debian keeps embedded-code-copies by hand; Fedora's Provides: bundled() is declared by the packager, not observed; Debian's Static-Built-Using proposed 2022, not adopted (LWN 2025); osquery has file and package tables but no relation between them. | 0 tools named the three bundled Chromiums; they were found by hand with find | Security teams; distro maintainers | No contract at the seam |

*Measured on the author's machine (CachyOS, 2026-12-07); the commands and their output are in [measures-cachyos.txt](../research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt). Ask: `tad q symptoms` (`--root R`).*

<details><summary>1. Duplicated, vendored and bundled libraries - why no contract at the seam</summary>

A program carries its own copy of a library - zlib, OpenSSL, a whole Chromium - or links it statically, instead of using the system's. A fix to the library then reaches nobody until every copy is found and every binary rebuilt.

*What it costs:* Longer exposure to known flaws; rebuild infrastructure; unbundling patches; disk. *Who pays:* Security teams first, then users; distro maintainers.

*Why this cause:* C has no ABI or version contract an upstream can rely on across distros, and no distro can rebuild statically linked binaries across its archive; the copies are a workaround of that, chosen by people who know the ground (Electron, Go and Rust designers).

*Sources:* [CVE-2002-0059: zlib double free](https://nvd.nist.gov/vuln/detail/CVE-2002-0059), [security-tracker data/embedded-code-copies](https://salsa.debian.org/security-tracker-team/security-tracker/-/raw/master/data/embedded-code-copies), [Debian Policy Manual](https://www.debian.org/doc/debian-policy/), [electron/electron issue #2003: app size](https://github.com/electron/electron/issues/2003), [Fedora Packaging Guidelines: bundling and duplication of system libraries](https://docs.fedoraproject.org/en-US/packaging-guidelines/#bundling), [APT Rust requirement raises questions](https://lwn.net/Articles/1046841/)

Ask: `tad q row --id duplicated-libraries`

</details>

<details><summary>2. Language package managers beside the distro's - why no contract at the seam</summary>

pip, npm, cargo, gem and go install onto the machine the distro manages, or build trees of their own, each with its own resolver and trust.

*What it costs:* Broken systems, supply-chain compromises, trees security tools cannot see. *Who pays:* Users and operators; distros carry the bug reports.

*Why this cause:* No ownership boundary and no shared way to declare a dependency between language and OS; PEP 668 shows the cure was a declared boundary, written by people who knew the ground well.

*Sources:* [How one developer just broke Node, Babel and thousands of projects (left-pad)](https://www.infoq.com/news/2016/03/npm), [Details about the event-stream incident](https://blog.npmjs.org/post/180565383195/details-about-the-event-stream-incident), [PEP 668: Marking Python base environments as externally managed](https://peps.python.org/pep-0668/), [Small World with High Risks: A Study of Security Threats in the npm Ecosystem](https://arxiv.org/abs/1902.09217)

Ask: `tad q row --id language-managers-beside-the-distro`

</details>

<details><summary>3. Installers piped from the web (curl | sh) - why it pays to go around</summary>

A script fetched over HTTPS runs at once, often as root, and no package database records what it did.

*What it costs:* Trust risk; files no tool tracks or removes; nothing to audit. *Who pays:* Users and administrators; security teams.

*Why this cause:* One script reaches every distro where N packages would be needed (symptom 9); running it as root without a manifest is where disregard of the ground also shows.

*Sources:* [Is curl|bash insecure?](https://sandstorm.io/news/2015-09-24-is-curl-bash-insecure-pgp-verified-install)

Ask: `tad q row --id curl-pipe-sh`

</details>

<details><summary>4. Containers, Flatpak, Snap and AppImage as a way around the distro - why no contract at the seam</summary>

The application ships its own runtime, whole or in part, and the distro's libraries are bypassed.

*What it costs:* Disk, stale libraries, scanning images instead of packages; the distro loses fixing a library once. *Who pays:* Users; security teams.

*Why this cause:* No stable cross-distro runtime ABI, said by Flatpak's authors themselves; the stale libraries come from a second owner with no rebuild duty.

*Sources:* [Flatpak - a security nightmare](https://flatkill.org/), [Introduction to Flatpak](https://docs.flatpak.org/en/latest/introduction.html), [A Study of Security Vulnerabilities on Docker Hub](https://blog.acolyer.org/2017/04/03/a-study-of-security-vulnerabilities-on-docker-hub/)

Ask: `tad q row --id containers-around-the-distro`

</details>

<details><summary>5. Version drift: one library in many versions - why no contract at the seam</summary>

One build graph or one machine holds several versions of the same library, and environments drift apart: works on my machine.

*What it costs:* Build time, type mismatches, binary size, more versions to patch. *Who pays:* Developers, then users and security teams.

*Why this cause:* Semver is a promise nobody checks unless a tool does; resolvers allow duplicates rather than fail - partly a deliberate trade so upgrades can be independent.

*Sources:* [The Cargo Book: Dependency Resolution](https://doc.rust-lang.org/cargo/reference/resolver.html), [Breaking Bad? Semantic Versioning and Impact of Breaking Changes in Maven Central](https://arxiv.org/abs/2110.07889)

Ask: `tad q row --id version-drift`

</details>

<details><summary>6. Many configuration formats - why no contract at the seam</summary>

INI, YAML, TOML, JSON, XML and private syntaxes, each program with its own parser and quirks, and nothing that says what a key means.

*What it costs:* Misconfigurations and outages; parsers written again. *Who pays:* Administrators and users; developers.

*Why this cause:* The syntaxes differ less than the fact that no schema declares the meaning of the keys.

*Sources:* [An Empirical Study on Configuration Errors in Commercial and Open Source Systems](https://dl.acm.org/doi/10.1145/2043556.2043572)

Ask: `tad q row --id many-config-formats`

</details>

<details><summary>7. Init scripts per distro, before units - why no contract at the seam</summary>

Before systemd each daemon carried a shell init script per distro family, each different.

*What it costs:* Duplicated, hard-to-debug scripts. *Who pays:* Distro maintainers (before systemd).

*Why this cause:* Once one declared contract existed, upstream shipped one unit - the clearest case where adding a contract removed the N-way duplication.

*Sources:* [Debate/initsystem/systemd](https://wiki.debian.org/Debate/initsystem/systemd), [Fedora devel: systemd unit files upstream (2010)](https://lists.fedoraproject.org/pipermail/devel/2010-July/139004.html), [The Biggest Myths](https://0pointer.net/blog/projects/the-biggest-myths.html)

Ask: `tad q row --id init-scripts-per-distro`

</details>

<details><summary>8. The same program packaged N ways - why no contract at the seam</summary>

Every distro repackages the same upstream with its own patches, version and layout.

*What it costs:* N times the packaging; bug reports against versions upstream never shipped. *Who pays:* Distro maintainers; upstreams.

*Why this cause:* No shared contract on build, layout and patch policy; the independent review distros give is real worth kept.

*Sources:* [Arch Linux staff](https://archlinux.org/people/), [Debian New Members statistics](https://nm.debian.org/public/stats/), [Repology API](https://repology.org/api)

Ask: `tad q row --id one-daemon-packaged-n-ways`

</details>

<details><summary>9. The number of distributions - why a real need</summary>

Hundreds of distributions, each a target an application must be built and tested for.

*What it costs:* N build targets or none; users get Flatpak or curl | sh instead. *Who pays:* Application developers, then users.

*Why this cause:* Tastes, experiments and governance forks are real and fed back (Arch Wiki, Clear Linux into CachyOS, Devuan); the waste is not the count of tastes but that each brings its own contract - the missing ABI contract Torvalds names.

*Sources:* [Debian Derivatives Census](https://wiki.debian.org/Derivatives/Census), [Digging into DistroWatch](https://www.linux-magazine.com/Issues/2024/280/Digging-into-DistroWatch), [CyberInsecurity: The Cost of Monopoly](https://www.schneier.com/essays/archives/2003/09/cyberinsecurity_the.html), [The problem of distributing applications](https://raphaelhertzog.com/2014/09/04/the-problem-of-distributing-applications/)

Ask: `tad q row --id distro-count`

</details>

<details><summary>10. One-off scripts that change the machine - why ignorance of the ground</summary>

make install into /usr, npm postinstall, sudo pip, setup scripts: writes no package manager knows of.

*What it costs:* Machines that cannot be reproduced or cleaned. *Who pays:* Users and administrators.

*Why this cause:* Where not knowing who owns /usr fits best - helped by there being no way to declare a directory's owner, which PEP 668 later added for Python alone.

*Sources:* [Details about the event-stream incident](https://blog.npmjs.org/post/180565383195/details-about-the-event-stream-incident), [PEP 668: Marking Python base environments as externally managed](https://peps.python.org/pep-0668/)

Ask: `tad q row --id one-off-scripts`

</details>

<details><summary>11. Software grows faster than what it does - why it pays to go around</summary>

Each version is larger and slower for the same work; each application carries a runtime.

*What it costs:* Disk, memory, battery, slow devices. *Who pays:* Users, invisibly to the maker.

*Why this cause:* Cheap hardware and costs paid by someone else (Wirth); Electron is also symptoms 1 and 9 again - no cross-OS GUI contract.

*Sources:* [electron/electron issue #2003: app size](https://github.com/electron/electron/issues/2003), [Software disenchantment](https://tonsky.me/blog/disenchantment/), [A Plea for Lean Software](https://doi.org/10.1109/2.348001)

Ask: `tad q row --id size-growth`

</details>

<details><summary>12. Critical dependencies nobody is paid to keep - why it pays to go around</summary>

A package everyone depends on is kept by one volunteer, or handed to a stranger.

*What it costs:* Supply-chain compromise. *Who pays:* Everyone downstream.

*Why this cause:* Free labour with nobody owning the seam; no contract for who keeps what.

*Sources:* [Details about the event-stream incident](https://blog.npmjs.org/post/180565383195/details-about-the-event-stream-incident), [backdoor in upstream xz/liblzma (oss-security)](https://www.openwall.com/lists/oss-security/2024/03/29/4), [Small World with High Risks: A Study of Security Threats in the npm Ecosystem](https://arxiv.org/abs/1902.09217)

Ask: `tad q row --id unowned-critical-dependencies`

</details>

<details><summary>13. Bundled copies invisible to the tools - why no contract at the seam</summary>

No tool can say which copies of what a distro provides are carried by the software on a machine.

*What it costs:* Security work by hand; drift unseen. *Who pays:* Security teams; distro maintainers.

*Why this cause:* The metadata that would make copies a query is missing - the gap this research's failing test names.

*Sources:* [security-tracker data/embedded-code-copies](https://salsa.debian.org/security-tracker-team/security-tracker/-/raw/master/data/embedded-code-copies), [Fedora Packaging Guidelines: bundling and duplication of system libraries](https://docs.fedoraproject.org/en-US/packaging-guidelines/#bundling), [APT Rust requirement raises questions](https://lwn.net/Articles/1046841/), [osquery README and latest release metadata](https://raw.githubusercontent.com/osquery/osquery/master/README.md)

Ask: `tad q row --id copies-invisible-to-tools`

</details>

## 3. The cause: the author's thesis beside the counter-thesis

```mermaid
flowchart LR
    split["the split of responsibilities<br/>kernel · language · distro · application"]
    split --> a{"is there a contract<br/>at the seam?"}
    a -- "yes: declared, checked<br/>(kernel ABI, units, PEP 668, Bazel deps)" --> fine["a layer one need not know<br/><i>abstraction that works</i>"]
    a -- "no: nothing declared,<br/>nothing answers or refuses" --> gap["each side guesses or goes around<br/><i>ignorance of the ground shows here</i>"]
    gap --> mess["the symptoms"]
    praise["praising ignorance of the ground<br/>(the author's point that holds)"] -. "removes those who would notice<br/>the missing contract" .-> gap
    classDef good fill:#dcfce7,stroke:#15803d,color:#111827
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#111827
    class fine good
    class gap,mess bad
```

| | The thesis: the split makes ignorance | The counter-thesis: the split needs a contract |
|---|---|---|
| 1 | People who split the work stop knowing the whole: a narrow trade makes a person ignorant. ([The Wealth of Nations, Book V ch. 1 part III](https://www.econlib.org/library/Smith/smWN.html)) | Smith, who said it, kept the division and added general education beside it; knowledge is dispersed and coordinated by signals that carry only what each needs. ([The Use of Knowledge in Society (Econlib edition)](https://www.econlib.org/library/Essays/hykKnw.html)) |
| 2 | Systems copy the split of the people who make them. ([How Do Committees Invent?](https://www.melconway.com/Home/Committees_Paper.html)) | Open projects break the mirror: shared, visible artefacts coordinate people without an organisational tie - the interface does the coordinating. ([The Mirroring Hypothesis: Theory, Evidence, and Exceptions](https://dash.harvard.edu/entities/publication/73120379-10f0-6bd4-e053-0100007fdf3b)) |
| 3 | Abstraction lets each generation forget the layers below until nobody can keep them. ([Preventing the Collapse of Civilization](https://www.youtube.com/watch?v=ZSRHeXYDLko)) | Abstraction as its authors meant it is a contract: a decision hidden behind an exactly specified interface, a level where one is precise, never vague. ([On the Criteria To Be Used in Decomposing Systems into Modules](https://dl.acm.org/doi/10.1145/361598.361623)) |
| 4 | Every abstraction leaks; you still need the layer below to fix what leaks. ([The Law of Leaky Abstractions](https://www.joelonsoftware.com/2002/11/11/the-law-of-leaky-abstractions/)) | Make the choices clients need part of the contract, rather than make every client learn the inside. ([Beyond the Black Box: Open Implementation](https://doi.org/10.1109/52.476287)) |
| 5 | A simple program stands on thirty million lines nobody understands. ([The Thirty-Million-Line Problem](https://caseymuratori.com/blog_0031)) | His own cure is a contract at a lower layer - a standard hardware interface - not universal knowledge. ([The Thirty-Million-Line Problem](https://caseymuratori.com/blog_0031)) |
| 6 | Where ownership of a seam is diluted, failures follow. ([The Influence of Organizational Structure on Software Quality](https://www.cs.umd.edu/users/basili/publications/proceedings/P125.pdf)) | Where a layer had its own specialists, harm fell: build experts cut build upkeep from 27% to 22% of source changes. ([An Empirical Study of Build Maintenance Effort](https://rebels.cs.uwaterloo.ca/papers/icse2011src_mcintosh.pdf)) |
| 7 | Developers do not know what they depend on: 69% did not know theirs were vulnerable. ([Do Developers Update Their Library Dependencies?](https://arxiv.org/abs/1709.04621)) | Every cure that worked was a contract made checkable: undeclared dependencies refused (53-65% of Google build failures), semver checked (breaking minor releases 67.7% to 16%), the environment declared owned (PEP 668). ([Programmers' Build Errors: A Case Study (at Google)](https://research.google/pubs/programmers-build-errors-a-case-study-at-google/)) |

**Verdict.** Both hold, at different places. The split is real, and it is needed: nobody holds thirty million lines. Praising ignorance of the ground does harm, because it removes the people who would notice what is missing. But the mess comes from the split *without a contract at its seam*. The test: every cure found was a contract made checkable, not a teaching campaign. Even the author's allies, Muratori, Kay and Wirth, cure by contract or by discipline. What can fairly be asked of a developer is one layer down, well enough to read what leaks, and better still to ask it rather than memorise it.

## 4. One system, preferences as options

The author asks why people who gathered around open software still keep many separate systems, when their tastes could be options of one, like syntaxes over one backend. Where this already exists, it comes at four depths:

```mermaid
flowchart TB
    one["one declaration of the machine<br/>(tad rows; the needs a program declares)"]
    one --> o1["typed options in one tree<br/>NixOS modules: 26,194 options"]
    one --> o2["options at build<br/>Gentoo USE flags"]
    one --> o3["a taste as an image layer<br/>Fedora Atomic, Universal Blue"]
    one --> o4["a derivative rebuilding a base<br/>Ubuntu flavours, CachyOS on Arch,<br/>91+ Debian derivatives"]
    o1 & o2 & o3 & o4 --> cost["what each pays: someone keeps every option;<br/>combinations cannot all be tested;<br/>the option layer becomes a language of its own"]
    div["the case for diversity: one system is one failure mode;<br/>experiments fed back; forks leave failed governance"] -.-> keep["keep diversity of tastes,<br/>drop diversity of contracts"]
    cost -.-> keep
    classDef keep fill:#dcfce7,stroke:#15803d,color:#111827
    class keep keep
```

*What to see: the deeper the option sits, the more it costs to keep. The case for diversity is about tastes, experiments and the right to fork. None of that needs each distribution to bring a contract of its own, and the separate contracts are the waste. This is a-program-composition's skins over one semantics, at the scale of a machine.*

## 5. What makes a distro speak for itself

A distribution already answers, by SQL and APIs, anyone who knows where to ask: Debian's UDD, pacman's database, nixos-option, systemd-analyze, osquery, Repology. To a developer it speaks in prose, as guides for upstreams. Nobody answers the question a developer would ask before acting: *for each thing my program needs, who here provides it, and what would I duplicate if I brought my own?* one's earlier decisions already hold the pieces. This research joins them; it does not redo them.

```mermaid
flowchart LR
    needs["needs declared once in Rust<br/>(needs)"]
    doors["doors with their semantics<br/>(a program's surface)"]
    bind["each need bound to a provider<br/>(actors)"]
    live["the OS read live from its owners;<br/>drift a query<br/>(os-data)"]
    copies[["bundled copies: what software carries<br/>of what the distro provides<br/>(nobody answers it yet)"]]
    ask{{"what would I duplicate?<br/>asked before acting"}}
    needs --> bind --> ask
    doors --> bind
    live --> copies --> ask
    classDef gap fill:#fef3c7,stroke:#b45309,color:#111827
    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827
    class copies gap
    class ask new
```

*What to see: the amber box is the one question no tool answers today. On the author's machine five Chromium copies stood side by side: two were the distro's Electron runtimes, three were carried by applications. They were found by hand. Once the amber box answers, the blue question is a join of what is already decided.*

## 6. What was found

1. **13 symptoms with evidence and measures: 8 point to a missing contract, 3 to incentive, 1 to ignorance, 1 to real need; who pays is almost never who chose**
2. **The split of responsibilities is real but not the root: abstraction fails where the seam has no checked contract; every cure that worked was a contract, not teaching**
3. **Many saw it: whole systems (Nix, Guix, Plan 9, systemd) and contracts (Debian Policy, os-release); thin contracts spread, the LSB died; options of one base cost upkeep**
4. **A distro answers by SQL and APIs to those who know where to ask, and in prose to developers; nobody answers what a program would duplicate - one's needs, bindings and drift join into it**

<details><summary>13 symptoms with evidence and measures: 8 point to a missing contract, 3 to incentive, 1 to ignorance, 1 to real need; who pays is almost never who chose</summary>

*Asked:* What are the symptoms of software bloat and mess, each explained with evidence and a measure on our machine where one can be taken; what does each cost, who pays, and which cause does its evidence point to?

Thirteen symptoms, each a row (tad q symptoms) with its evidence, a measure on the author's CachyOS machine where one could be taken (2026-12-07), its cost, who pays, and the cause its evidence points to, read per symptom: 8 point to a missing contract between layers (duplicated libraries, language managers beside the distro, containers around it, version drift, config formats, init scripts per distro, one program packaged N ways, copies invisible to tools), 3 to incentive (curl | sh, size growth, unowned critical dependencies), 1 to ignorance of the ground (one-off scripts writing /usr), 1 to a real need (the number of distributions: tastes and experiments are real; the waste is that each brings its own contract). In most symptoms the people who go around the distro know the ground well - Torvalds, PEP 668's distro authors, Flatpak's, Go's and Rust's - and go around it on purpose because no contract holds steady. The machine shows it plainly: five Chromium copies (two the distro's electron42 and electron43, three carried by applications, 335 to 933 MB each), 828 crates in 1,197 versions in one cargo registry (syn in 11), serde compiled 17 times across 47 target trees of 13 GB, nine config syntaxes in /etc plus 213 files with no extension, 662 systemd units against 1 init script - the one place a contract removed the duplication. Who pays is almost never who chose: security teams and users pay for copies and drift, distro maintainers for unbundling and N-way packaging, application developers for N targets. Not known yet: Repology's per-project counts (unreachable that day), the disk cost of duplicated Flatpak runtimes, a count of make install damage, the exact number of init scripts per daemon before systemd.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id symptoms-of-the-mess-2026-12-07`

</details>

<details><summary>The split of responsibilities is real but not the root: abstraction fails where the seam has no checked contract; every cure that worked was a contract, not teaching</summary>

*Asked:* Is the separation of responsibilities the cause of software's mess, or a necessary division of labour whose fault is missing contracts between layers? Where does abstraction help, and where does it become ignorance of the ground?

The split of responsibilities is real and it shapes the software: systems copy the talk of the people who make them (Conway 1968; tested by MacCormack, Rusnak and Baldwin 2012), and on Windows Vista where ownership was diluted across a seam predicted failures better than any code metric (Nagappan 2008). But the evidence fits the counter-thesis better as the root: abstraction works where the seam carries a declared, checked contract, and turns into ignorance of the ground where it carries none. Every author of abstraction meant a contract - Parnas 1972 hides a decision behind an exactly specified interface; Dijkstra: abstraction makes a level where one is absolutely precise, never vague; Kiczales: the choices clients need belong in a second interface. Where the contract is vague or tolerant, bugs harden into the specification (RFC 9413, Hyrum's law); where cost is hidden, it is paid unseen (Muratori 2023: 10-20x).

The test that decides it: in every case found, the cure that worked was a contract made checkable, not a teaching campaign - Bazel refusing undeclared deps (Seo 2014: 53-65% of Google's build failures were undeclared uses, caught because declared), Nix making undeclared dependencies unusable (Dolstra 2006), PEP 668 (the distro says the environment is its own and pip refuses), semver with API checkers (Ochoa 2022: non-major breaks fell from 67.7% to 16% in 13 years). Specialisation itself reduced harm where it had an owner: projects with build experts cut build upkeep from 27/44% to 22/24% (McIntosh 2011). Even the author's allies cure by contract: Muratori's thirty-million-line fix is a hardware interface; Kay's STEPS a language per layer; Wirth's a discipline and a cost signal. Copying code is common and developers say they would use a manager for it if offered (Jahanshahi 2025) - vendoring as a workaround of a missing tool. Dependency solving is NP-complete (Abate 2020): partly hard in itself.

Where the author is right: knowing nothing of the ground, and being praised for it, removes the people who would notice a contract is missing (Blow 2019, Spolsky: abstractions save working time, not learning time; Smith himself warned that a narrow trade makes a man ignorant and prescribed general education beside the division, not its end); 69% of developers did not know their dependencies were vulnerable (Kula 2018) - ignorance, but from no signal at the boundary. Every developer knowing every layer is not feasible at 30 million lines (Hayek: knowledge is dispersed and coordinated by signals that carry only what each needs); Oberon reached a whole one person can know by refusing hardware variety and features. The defensible demand is one layer down, well enough to read what leaks.

Verdict: the cause is the split without a contract at its seam - between a program and the OS or distro nothing declares what the program needs, which files it writes, which services, users and sockets it makes, which config it reads, and nothing refuses it when it does not. Not knowing the ground is how that gap shows. Who pays: without contracts, users, operators and distro packagers (who reverse-engineer what was never declared), the app developer least; with every developer knowing every layer, the developers; with declared contracts, the layer's owner once and forever (Hyrum), each developer a small declaration. Not known yet: no study measures developers' knowledge of Linux, packaging or services, nor ties a developer's breadth to packaging quality; Blow's thesis is untested in software.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id the-split-or-the-missing-contract-2026-12-07`

</details>

<details><summary>Many saw it: whole systems (Nix, Guix, Plan 9, systemd) and contracts (Debian Policy, os-release); thin contracts spread, the LSB died; options of one base cost upkeep</summary>

*Asked:* Who saw this and what did they do; what does 'one system, preferences as options' look like where it exists and what does it cost; what is the case for diversity?

Many saw it; most answered by building one more whole system, fewer by a contract between systems. Whole systems: Nix and NixOS (Dolstra 2006, 2010: a package a pure function of its inputs, the OS one option tree), Guix (the Nix model in Scheme, built from a seed of a few hundred bytes), Plan 9 and Oberon (one coherent design, stopped by no ecosystem of applications and drivers), systemd (one plumbing layer to remove needless differences; its backlash: Debian's init votes, Devuan). Contracts: the Debian Policy Manual (FHS, maintainer scripts, 4.13 embedded code copies - use the system's copy), Fedora's bundling rule (forbidden 2006-2009, allowed since 2015 when the packager declares Provides: bundled(...)), the kernel's 'we do not break userspace', and the freedesktop files - os-release, XDG, Desktop Entry, AppStream. The thin contracts that ask little spread; the thick one, the LSB (binary compatibility around RPM), died in 2015 because nobody shipped against it. Torvalds at DebConf14: no binary can be built 'for Linux', only per distro release. The fight is live: Fedora's Go packages vendored by default from F43 (2025), Rust still one package per crate in Fedora and Debian; a Debian developer leaving over slow uploads and many parallel ways (Stapelberg 2019); DeVault asking developers to let distros do their job.

One system with preferences as options exists at four depths: NixOS modules (26,194 typed options on nixos-unstable, observed 2026-12-07; 25.11 added 1,778 and removed 807), Gentoo USE flags (options at build; the binary host covers defaults only), images layered on one base (Fedora Atomic, Universal Blue's Bluefin and Bazzite), and derivatives that rebuild a base (Ubuntu flavours, Fedora spins, CachyOS, EndeavourOS and Manjaro on Arch, at least 91 Debian derivatives in 2019). Each pays the same: someone keeps every option, combinations cannot all be tested, and the option layer becomes a language of its own (errors only at evaluation, poor messages - dream2nix 2022); NixOS moved to one typed settings per program (RFC 42) because one option per setting grows without end.

The case for diversity is real: one dominant system is one failure mode for all (Geer et al. 2003); experiments fed back (the Arch Wiki read by all, ChromeOS built with Portage, Clear Linux's tuning living on in CachyOS); a fork is how a community leaves when governance fails (LibreOffice, Devuan). The xz backdoor cut both ways: it came in through a distro-specific patch, and Arch's unpatched sshd was not open. The duplicated effort is real too: about 1,000 uploading Debian Developers, 22 Arch developers and 70 package maintainers (observed 2026-12-07), each team repackaging much the same upstreams. Resolution: diversity of tastes is worth keeping as options and experiments; diversity of contracts is the waste - the skins over one semantics of a-program-composition, at the scale of distros.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id one-system-with-options-and-who-tried-2026-12-07`

</details>

<details><summary>A distro answers by SQL and APIs to those who know where to ask, and in prose to developers; nobody answers what a program would duplicate - one's needs, bindings and drift join into it</summary>

*Asked:* What makes a distro speak for itself to developers, and how does it join one's earlier decisions (needs, actors, os-data, a program's surface)?

A distro speaks today mostly to those who already know where to ask: Debian's UDD (every package, bug and upload in a public PostgreSQL), sources.debian.org and codesearch, Fedora's packager dashboard, Bodhi and mdapi, Arch's pacman -Qi and JSON API, nixos-option with every option typed, systemd-analyze and its varlink interfaces, osquery (the OS as SQL tables), Repology across 300+ repositories. To a developer it speaks in prose: Debian's UpstreamGuide, DeVault's guides for upstreams, reproducible-builds docs - advice, not a contract a tool checks. What is missing is the question a developer would ask before acting: 'I need zlib, a user, a port, a config file - who on this machine provides each, and what will I duplicate if I bring my own?' Nobody answers it: Fedora's bundled() is declared by the packager, not observed; Debian keeps its embedded-code-copies list by hand; osquery has file and package tables but no relation from a file to a copy of what a package provides.

one already decided the pieces, and this question joins them rather than redoing them: a program declares its needs once, in Rust (2026-12-07-needs-declared-once-made-true-by-their-owners); each is made true by its owner and every need bound to a provider (2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd); the OS's own state is read live from its owners, first through osquery, and drift is a named query (2026-12-07-the-os-is-described-in-tad-which-grows-five-edges, item os-drift-is-a-query); a program's doors are declared with their semantics (2026-12-07-a-surface-is-declared-doors-transport-a-binding). A distro speaks for itself when these answer a developer: the needs the program declares, the provider the distro has for each, and the copies it carries of what the distro provides - the first symptom asked as a query. Measured on the author's machine (CachyOS, 2026-12-07): five Chromium copies, two of them the distro's electron42 and electron43, three carried by claude-desktop, vscodium and winboat (335 MB to 933 MB each).

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id a-distro-that-speaks-for-itself-2026-12-07`

</details>

## 7. The decision

**The mess is the split without a contract at its seam: keep the division of labour, make each seam declare and answer, tastes as options over one declaration - no distro of ours** (`2026-12-07-the-mess-is-the-split-without-a-contract`, 2026-12-07)

1. The cause, as one holds it: the split of responsibilities is real and needed - nobody holds thirty million lines - and praising ignorance of the ground is harmful, because it removes the people who would notice a contract is missing. But the mess comes from the split without a contract at its seam: between a program and the OS or distro nothing declares what the program needs, writes, starts or reads, and nothing answers or refuses. 8 of 13 symptoms point there, 3 to incentive, 1 to ignorance, 1 to real need (symptoms-of-the-mess-2026-12-07). One answers by contracts at the seams, not by asking every developer to know every layer.
2. The contract is what one already decided, joined: a program's needs declared once in Rust (2026-12-07-needs-declared-once-made-true-by-their-owners), each bound to a provider (2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd), its doors declared with their semantics (2026-12-07-a-surface-is-declared-doors-transport-a-binding), the OS's state read live from its owners and drift a query (2026-12-07-the-os-is-described-in-tad-which-grows-five-edges). Nothing of those is redone here.
3. What this adds - a distro speaks for itself when it answers before a developer acts: for each declared need, the provider the distro has; and of the software on the machine, the copies it carries of what the distro provides, with carrier, provider and how it is known (soname, identical content, a packager's bundled()) - observed, never kept by hand. First step: bundled copies as a drift query in the os-data reader (bundled-copies-are-a-query, failing test bundled_copy_is_drift.rs); then argenv asks it for a program's needs (what-would-i-duplicate).
4. One system, preferences as options: a taste is an option over one declaration rendered by each owner - the skins over one semantics of a-program-composition, at the scale of a machine - never a contract of its own. Distros stay as experiments and as providers a need can be bound to; one makes no distro of its own.
5. The developer's part: one layer down, asked rather than memorised - the query answers what the developer would otherwise have to know.

*Why.* 8 of 13 symptoms point to a missing contract and only 1 to ignorance (symptoms-of-the-mess-2026-12-07); every cure that worked was a contract made checkable - systemd units, PEP 668, Bazel, Nix, semver checkers - and the author's own allies cure by contract (the-split-or-the-missing-contract-2026-12-07); thin contracts spread and thick ones died, options of one base cost upkeep but keep tastes (one-system-with-options-and-who-tried-2026-12-07); nobody answers what a program duplicates, and one's earlier decisions join into it (a-distro-that-speaks-for-itself-2026-12-07). The author's turn 2026-12-07-160105-idea-koyaanisqatsi.

<details><summary>What was weighed and not chosen</summary>

Every developer learns every layer (the author's thesis read literally): not feasible at thirty million lines (Muratori), knowledge is dispersed and coordinated by signals (Hayek), and Oberon reached a knowable whole only by refusing hardware and features; kept instead as one layer down, asked. One distribution for all: a monoculture is one failure mode for all (Geer 2003), forks are how communities leave failed governance, and experiments fed back. A distro of ours: one more contract, the waste itself. A thick cross-distro standard: the LSB died because nobody shipped against it; only thin declared files spread (os-release, AppStream). Bundled copies declared by hand (Fedora's bundled(), Debian's embedded-code-copies list): a declaration nobody checks drifts; observed instead. Teaching campaigns and prose guides alone (Debian's UpstreamGuide): advice no tool checks; every cure found was a contract made checkable. One option per setting for all tastes (NixOS modules' growth to 26,194): the option layer becomes a language of its own; tastes as typed settings per program, rendered by the owner.

</details>

*Binds:* one-research; lab-tools (the os-data reader: bundled copies); argenv (what a program would duplicate); the Top; the author's thesis amended.

*Not now.* No distribution of our own, no cross-distro standard, no teaching campaign: one asks the owners that exist and adds only the questions none answers.

*Plainly.* Picture a city where every shop brings its own water pipes, because the city never published where its mains run or what pressure they hold. The fault is not that shopkeepers are not plumbers; it is that the city does not say.

## 8. Next, and what proves each done

```mermaid
flowchart LR
    bundled_copies_are_a_query["bundled copies are a query"]
    what_would_i_duplicate["what would i duplicate"]
    symptoms_measured_on_a_second_distro["symptoms measured on a second distro"]
    bundled_copies_are_a_query["bundled copies are a query"] --> what_would_i_duplicate
    argenv_declares_needs["argenv declares needs"] --> what_would_i_duplicate
    os_drift_is_a_query["os drift is a query"] --> bundled_copies_are_a_query
```

| Step | For | Proof |
|---|---|---|
| lab-tools: bundled copies are a drift query - each copy a program carries of what a distro package provides, with carrier, provider and how it is known (soname, identical content, a packager's bundled()), observed, never kept by hand | lab-tools | research/idea-koyaanisqatsi/2026-12-07/bundled_copy_is_drift.rs |
| argenv: given a program's declared needs, ask the distro which provider answers each and what the program would duplicate - the distro speaking to the developer before acting | argenv | a test in argenv: a need the distro provides and the program also carries is reported as a duplicate, with the provider |
| Measure the symptoms beyond one machine: Repology's per-project counts from a network that reaches it, and the same counts on a Debian and a Fedora image | research | not said |

The failing test: [bundled_copy_is_drift.rs](../research/idea-koyaanisqatsi/2026-12-07/bundled_copy_is_drift.rs). Ask: `tad q next --about idea-koyaanisqatsi`

## 9. Where it came from

*The author, 2026-12-07T16:01:05+00:00:* "two more composed researches: there-is-no-on-offs one offs are destructive habit of shooting yourself and others in a foot in near future. i think we have inough experience of our own to build this upon, but looking around in world could be informative too. and another idea-koyaniskatsy-symptoms-and-the-cause (discord as a koyaniskatsy, if im putting it right. or idea-koyaniskatsy is even better) , the point is that most of the software bloat, hurdles all that mess that we see and deal with comes from one split in the brainset of people - separation of responsibilities, where kernel people deal with kernel, compilators and pl's with them, and developers are considered ok without understanding distributions, operating systems, where its "nice to have, but not necessary" and it results in devs not understanding environment they work in and with, messing around os, kernel , package managment, daemons, units and so on responsibilities, because it is considered allowed and even praised for a dev abstracting away from the grounds that his software, idea is stands upon, starting from being ok not understanding the pl's stack and praised to jump right into coding something , and it results in the wholedeal mess of enourmous amount of duplicating libraries, one off scripts and routines that mess up the environment, duplicating packages, versions, drifts and the whole ordeal that we have seen and keep seing (the whole list should be research and presented, explained) . basically discoordination, misscommunication between people and systems. where people understood and gathered on open software but still hasnt understood that they dont need begillion different oses, that their tastes and prefferences could be options of the same one system like different interchangable syntaxes over the same backend , and should be , otherwise they keep shooting themselves in their foots, devs keep producing bloat, and poor distro maintainers drawn trying to organize and make sense of it, spending little to no effort of making distro selfspeaking for devs so that there could be less bloat.   what do you think ?" (`tad q row --id 2026-12-07-160105-idea-koyaanisqatsi`)

<details><summary>The 75 sources, each with what was taken and the day it was read</summary>

- [Dependency Solving Is Still Hard, but We Are Getting Better at It](https://arxiv.org/abs/2011.07851) - Read 2026-12-07: dependency solving is NP-complete; SAT solvers spread, solvers shared across ecosystems mostly did not - partly hard in itself, cured by a declared model and a solver, not by knowledge.
- [AppStream specification](https://www.freedesktop.org/software/appstream/docs/) - Read 2026-12-07: metadata about components, the same across distros, used by GNOME Software, Discover, Flathub.
- [Arch Linux staff](https://archlinux.org/people/) - Observed 2026-12-07: 22 developers and 70 package maintainers (the lists may overlap).
- [Preventing the Collapse of Civilization](https://www.youtube.com/watch?v=ZSRHeXYDLko) - Read in summary 2026-12-07: knowledge is lost across generations when tools hide it; each generation forgets the layers below until none can keep them - the strongest support for the author's thesis, argued from history, not measured.
- [No Silver Bullet: Essence and Accident in Software Engineering](https://worrydream.com/refs/Brooks_1986_-_No_Silver_Bullet.pdf) - Read 2026-12-07: essential complexity cannot be removed, accidental can; with The Mythical Man-Month's conceptual integrity from one or a few minds - the design owned whole, the work beneath it divided.
- [The Cargo Book: Dependency Resolution](https://doc.rust-lang.org/cargo/reference/resolver.html) - Read 2026-12-07: duplicates arise across semver-incompatible versions and cause problems when types cross them; cargo tree -d exists to find them, for build time and binary size.
- [The Mirroring Hypothesis: Theory, Evidence, and Exceptions](https://dash.harvard.edu/entities/publication/73120379-10f0-6bd4-e053-0100007fdf3b) - Read 2026-12-07: 142 studies; mirroring common in firms, but open collaborative projects break it - shared visible artefacts and modular code coordinate people without an organisational tie: the interface does the coordinating.
- [How Do Committees Invent?](https://www.melconway.com/Home/Committees_Paper.html) - Read 2026-12-07: a system copies the communication structure of the organisation that made it; where people do not talk, the system has no interface either.
- [CVE-2002-0059: zlib double free](https://nvd.nist.gov/vuln/detail/CVE-2002-0059) - Read 2026-12-07: advisories had to chase packages carrying their own zlib or linking it statically (rsync, rrdtool); no final count of the copies was ever published.
- [Debian Derivatives Census](https://wiki.debian.org/Derivatives/Census) - Read 2026-12-07: at least 91 active derivatives (2019); the census is now inactive, today's count not known yet.
- [security-tracker data/embedded-code-copies](https://salsa.debian.org/security-tracker-team/security-tracker/-/raw/master/data/embedded-code-copies) - Counted 2026-12-07: 3,985 lines, about 720 source libraries, about 2,049 embedding entries; zlib alone 43; its header: copies are bad for fixing security flaws, the fix must go to many source packages - a list kept by hand.
- [Debate/initsystem/systemd](https://wiki.debian.org/Debate/initsystem/systemd) - Read 2026-12-07: over 1,000 unit files in Fedora, shareable unchanged across distros - the case where a declared contract removed N-way duplication.
- [Debian New Members statistics](https://nm.debian.org/public/stats/) - Observed 2026-12-07: 1,000 uploading Debian Developers, 46 non-uploading, 220 Debian Maintainers.
- [Debian Policy Manual](https://www.debian.org/doc/debian-policy/) - Read 2026-12-07: the contract every package meets - FHS (ch. 9), maintainer scripts (ch. 6), embedded code copies (4.13): use the system's copy; written, versioned, at the cost of bending each upstream.
- [Ultimate Debian Database](https://wiki.debian.org/UltimateDebianDatabase) - Read 2026-12-07: packages, bugs, uploads, popcon in one public PostgreSQL to ask by SQL - a distro that answers, for those who know to ask.
- [UpstreamGuide](https://wiki.debian.org/UpstreamGuide) - Read 2026-12-07: a distro's prose for upstream developers - how to be easy to package; prose, not a contract a tool checks.
- [How to make your downstream users happy](https://drewdevault.com/2021/02/09/How-to-make-your-downstreams-happy.html) - Read 2026-12-07: the same advice from an upstream's side - again prose.
- [Developers: Let distros do their job](https://drewdevault.com/2021/09/27/Let-distros-do-their-job.html) - Read 2026-12-07: upstream ships a tarball, a standard build and release notes; the distro integrates; language managers go around it (with 'Developers shouldn't distribute their own software', 2019).
- [The Humble Programmer (EWD340)](https://www.cs.utexas.edu/~EWD/transcriptions/EWD03xx/EWD340.html) - Read 2026-12-07: the purpose of abstraction is not to be vague but to make a new level where one can be absolutely precise.
- [Digging into DistroWatch](https://www.linux-magazine.com/Issues/2024/280/Digging-into-DistroWatch) - Read 2026-12-07: 958 distributions listed, 274 active, 47 dormant, 637 discontinued; 323 active in 2011, 285 in 2014 - the active count falling.
- [The Purely Functional Software Deployment Model](https://edolstra.github.io/pubs/phd-thesis.pdf) - read 2026-12-03 (chapter 2 passages): builds store paths to dependencies inside the output ('retained dependencies'); Nix finds them by scanning for the hash part of store paths, since file formats are not known in general; builders run with an emptied environment.
- [Problems of the NixOS module system](https://dream2nix.dev/development-roundups/2022-april-problems-of-nixos-module-system/) - Read 2026-12-07: errors found only at evaluation, poor messages, combinations no test matrix covers - the cost of options as one tree.
- [electron/electron issue #2003: app size](https://github.com/electron/electron/issues/2003) - Read 2026-12-07: a hello-world Electron installer about 48-66 MB on Linux and Windows, 117 MB on macOS - each app carries its own Chromium.
- [Fedora Packaging Guidelines: bundling and duplication of system libraries](https://docs.fedoraproject.org/en-US/packaging-guidelines/#bundling) - Read 2026-12-07: bundling forbidden about 2006-2009, allowed since FESCo #1483 (2015) when declared as Provides: bundled(...) - declared by the packager, not observed.
- [Fedora devel: systemd unit files upstream (2010)](https://lists.fedoraproject.org/pipermail/devel/2010-July/139004.html) - Read 2026-12-07: upstream init scripts usually had a different implementation per distribution; generic unit files split from Fedora's and other distros asked to send theirs.
- [Flatpak - a security nightmare](https://flatkill.org/) - Read 2026-12-07: Flathub apps shipped git 2.9.3 still open to CVE-2018-11235; runtime fixes months behind distros; filesystem=host empties the sandbox.
- [Introduction to Flatpak](https://docs.flatpak.org/en/latest/introduction.html) - Read 2026-12-07: the stated reason - each distribution has its own package managers and formats, incompatible with each other.
- [os-release](https://www.freedesktop.org/software/systemd/man/latest/os-release.html) - Read 2026-12-07: a small declared file every distro fills - thin contracts that ask little spread (with XDG base dirs, Desktop Entry).
- [CyberInsecurity: The Cost of Monopoly](https://www.schneier.com/essays/archives/2003/09/cyberinsecurity_the.html) - Read in summary 2026-12-07: one dominant system is one failure mode for all - the case for diversity.
- [USE flag](https://wiki.gentoo.org/wiki/USE_flag) - Read 2026-12-07: options decided at build; the official binary host (Dec 2023) covers default flags only - combinations do not scale.
- [The Full-Source Bootstrap: Building from source all the way down](https://guix.gnu.org/en/blog/2023/the-full-source-bootstrap-building-from-source-all-the-way-down/) - Read 2026-12-07: the whole distribution built from a seed of a few hundred bytes - trust and reproducibility as properties of the whole graph.
- [The Use of Knowledge in Society (Econlib edition)](https://www.econlib.org/library/Essays/hykKnw.html) - read 2026-12-02: The knowledge a society needs exists only dispersed among individuals, much of it of particular time and place; prices pass on just what each needs, as in the tin example.
- [The problem of distributing applications](https://raphaelhertzog.com/2014/09/04/the-problem-of-distributing-applications/) - Read 2026-12-07: Torvalds at DebConf14 - one cannot build one binary 'for Linux', only one per distro release, since glibc and distros break ABI (Subsurface); the exact words only in the video.
- [Hyrum's Law](https://www.hyrumslaw.com/) - read 2026-12-02: with a sufficient number of users of an interface, all observable behaviours of the system will be depended on by somebody, whatever the contract promises - an implicit interface that constrains change. Read again 2026-12-07 (there-is-no-one-offs): so a behaviour meant to be temporary gains dependents too.
- [Beyond Dependencies: The Role of Copy-Based Reuse in Open Source](https://arxiv.org/abs/2409.04830) - Read 2026-12-07: copying code is common, for several motives; developers said they would use a package manager for copied code if one were offered - vendoring partly works around a missing tool or contract.
- [Beyond the Black Box: Open Implementation](https://doi.org/10.1109/52.476287) - Read 2026-12-07 (from summaries): black-box abstraction hides choices clients need to control; a module should offer a second, meta-level interface for them - the decisions that matter made part of the contract.
- [Do Developers Update Their Library Dependencies?](https://arxiv.org/abs/1709.04621) - Read 2026-12-07: 81.5% of 4,600 projects kept outdated dependencies; 69% of developers asked did not know they had vulnerable ones - ignorance from no signal at the dependency boundary.
- [How one developer just broke Node, Babel and thousands of projects (left-pad)](https://www.infoq.com/news/2016/03/npm) - Read 2026-12-07: an 11-line package unpublished on 22 March 2016 broke thousands of dependents, Babel and React Native among them; restored the next day.
- [Programs, Life Cycles, and Laws of Software Evolution](https://doi.org/10.1109/PROC.1980.11805) - Read 2026-12-07 (from summaries): complexity grows unless work is done to reduce it - mess is the default with or without specialists; the question is who pays the upkeep.
- [Linux Standard Base](https://en.wikipedia.org/wiki/Linux_Standard_Base) - Read 2026-12-07: certified binary compatibility around RPM; Debian dropped it 2015 (LWN 658809), last release 2015, called abandoned 2023 - a thick contract nobody shipped against dies.
- [APT Rust requirement raises questions](https://lwn.net/Articles/1046841/) - Read 2026-12-07: Debian 13 notes its infrastructure cannot rebuild packages that link statically, so Go and Rust get limited security support; sqv pulls more than 40 crates; Static-Built-Using proposed 2022, not adopted.
- [Debian discusses vendoring - again](https://lwn.net/Articles/842580) - Read 2026-12-07: the same fight on Debian's side; the Rust team turns each crate into a package (debcargo), vendoring a last resort.
- [Vendoring Go packages by default in Fedora](https://lwn.net/Articles/1005655) - Read 2026-12-07: the Go SIG asked relief from one package per module; F43 'Golang packages vendored by default' - a distro giving up its contract to a language's.
- [Packaging Rust for Fedora](https://lwn.net/Articles/912202) - Read 2026-12-07: Fedora kept one package per crate - the cost of holding the contract against a language's own manager.
- [An Empirical Study of Build Maintenance Effort](https://rebels.cs.uwaterloo.ca/papers/icse2011src_mcintosh.pdf) - Read 2026-12-07: build upkeep adds up to 27% overhead on source changes and 44% on test changes; projects with dedicated build experts cut it to 22% and 24% - specialising a layer reduced the harm.
- [Clean Code, Horrible Performance](https://www.computerenhance.com/p/clean-code-horrible-performance) - Read 2026-12-07: textbook polymorphism ran about 10-20x slower than a switch or table on the same problem; with the debate with Robert Martin, the ask is awareness - a working model of one layer down - not mastery of all.
- [The Thirty-Million-Line Problem](https://caseymuratori.com/blog_0031) - Read 2026-12-07: a simple program stands on about 30 million lines of OS and driver code; his cure is a standard hardware interface - a contract at a lower layer, not universal knowledge.
- [The Influence of Organizational Structure on Software Quality](https://www.cs.umd.edu/users/basili/publications/proceedings/P125.pdf) - Read 2026-12-07: on Windows Vista, organisational metrics (ownership, engineers touching a binary, their distance) predicted failure better than code metrics: quality falls where ownership is diluted across a seam.
- [NixOS: A Purely Functional Linux Distribution](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/C1ACBA2A51D2E5466820F5B5086EA2CE/S0956796810000195a.pdf) - Read 2026-12-07: the module system as separation of concerns and extensibility - the whole OS as one option tree.
- [Details about the event-stream incident](https://blog.npmjs.org/post/180565383195/details-about-the-event-stream-incident) - Read 2026-12-07: a package of about 2 million weekly downloads handed to a stranger, who added flatmap-stream to steal Copay wallet keys.
- [Breaking Bad? Semantic Versioning and Impact of Breaking Changes in Maven Central](https://arxiv.org/abs/2110.07889) - Read 2026-12-07: 83.4% of upgrades comply with semver; non-major breaking releases fell from 67.7% (2005) to 16% (2018) - a declared contract with tools that check it measurably changed behaviour.
- [osquery README and latest release metadata](https://raw.githubusercontent.com/osquery/osquery/master/README.md) - read 2026-12-02: exposes an operating system as a high-performance relational database queried in SQL; tables via plugin API; release 5.24.1 of 2026-10-29 has Linux aarch64 builds.
- [A Philosophy of Software Design](https://web.stanford.edu/~ouster/cgi-bin/book.php) - Read 2026-12-07 (from summaries): deep modules - a simple interface over much function - against shallow ones whose interface costs nearly what it hides.
- [On the Criteria To Be Used in Decomposing Systems into Modules](https://dl.acm.org/doi/10.1145/361598.361623) - Read 2026-12-07: each module hides one decision likely to change, behind an exactly specified interface - abstraction as a contract with something hidden behind it, never hiding without the specification.
- [PEP 668: Marking Python base environments as externally managed](https://peps.python.org/pep-0668/) - Read 2026-12-07: the distro declares its environment its own and pip refuses to write into it - a mess between language and OS ended by a declared boundary, not by teaching developers.
- [Plan 9 from Bell Labs](https://9p.io/sys/doc/9.html) - Read 2026-12-07: everything a file over 9P, per-process namespaces - one coherent design; stopped by no ecosystem of applications or drivers.
- [The Biggest Myths](https://0pointer.net/blog/projects/the-biggest-myths.html) - Read 2026-12-07: systemd as a common plumbing layer that removes needless differences between distros; the backlash: Debian's init votes (2014, 2019), the Devuan fork.
- [Project Oberon (New Edition 2013) index](https://people.inf.ethz.ch/wirth/ProjectOberon/index.html) - read 2026-12-02: index of book PDFs, module sources and RISC5 Verilog files; no descriptive text on the page.
- [Software disenchantment](https://tonsky.me/blog/disenchantment/) - Read 2026-12-07: Windows 95 30 MB, Windows 10 4 GB; an Android with no apps nearly 6 GB; a keyboard app 150 MB - growth paid by users, invisible to the maker.
- [Repology API](https://repology.org/api) - read 2026-12-02: /api/v1/project and /projects return per-package repo, srcname, binname, version, status, licenses, maintainers; one request per second; bulk users should use the database dump; stability not guaranteed.
- [RFC 9413: Maintaining Robust Protocols](https://www.rfc-editor.org/rfc/rfc9413) - Read 2026-12-07: being liberal in what you accept lets bugs harden into a de facto specification; strict checking and active upkeep instead - tolerance where a contract should be is a cause of mess.
- [NixOS options search (nixos-unstable)](https://search.nixos.org/options) - Observed 2026-12-07 from its search backend (index latest-53-nixos-unstable): 26,194 options; 25.11 added 1,778 and removed 807 - with RFC 42 (one typed settings per program) because one option per setting grows without end.
- [Programmers' Build Errors: A Case Study (at Google)](https://research.google/pubs/programmers-build-errors-a-case-study-at-google/) - Read 2026-12-07: dependency errors were the leading cause of build failures (about 53% C++, 65% Java), mostly a use the BUILD file did not declare - visible only because Bazel enforces the declaration.
- [A Study of Security Vulnerabilities on Docker Hub](https://blog.acolyer.org/2017/04/03/a-study-of-security-vulnerabilities-on-docker-hub/) - Read in summary 2026-12-07: 356,218 community and 3,802 official images (2016); median :latest image 153 (community) and 76 (official) vulnerabilities; children inherit 80+ from parents.
- [The Wealth of Nations, Book V ch. 1 part III](https://www.econlib.org/library/Smith/smWN.html) - Read 2026-12-07: division of labour is the source of productivity (Book I), and its own cost - a man on a few simple operations becomes 'as stupid and ignorant as it is possible'; the remedy he gives is general education beside the division, not its end.
- [The Law of Leaky Abstractions](https://www.joelonsoftware.com/2002/11/11/the-law-of-leaky-abstractions/) - read 2026-12-03: 'All non-trivial abstractions, to some degree, are leaky'; TCP, virtual memory, SQL and NFS each show the layer below when it fails or slows.
- [Winding down my Debian involvement](https://michael.stapelberg.ch/posts/2019-03-10-debian-winding-down/) - Read 2026-12-07: slow uploads, many parallel ways to do one thing in the build stack, change too hard - a maintainer worn out by the organising.
- [WE DO NOT BREAK USERSPACE (LKML)](https://lkml.org/lkml/2012/12/23/75) - Read 2026-12-07: the kernel's ABI promise - the one stable contract in Linux.
- [Universal Blue](https://universal-blue.org/) - Read 2026-12-07: Bluefin, Bazzite as OCI images layered on one Fedora Atomic base with bootc - a taste as a thin layer over one backend.
- [Is curl|bash insecure?](https://sandstorm.io/news/2015-09-24-is-curl-bash-insecure-pgp-verified-install) - Read 2026-12-07: over HTTPS about as trustworthy as npm; the non-security objections granted (no record of what ran, no clean removal); Sandstorm still moved to a PGP-verified install; a server can detect the pipe and serve another script (ShellDetect).
- [STEPS Toward the Reinvention of Programming, final report](https://www.vpri.org/pdf/tr2012001_steps.pdf) - Read 2026-12-07: a personal computing system from OS to applications in about 20,000 lines through a language per domain; parts reached (Nile, Frank), never an everyday system - the remedy is better languages per layer, not everyone knowing everything.
- [A Plea for Lean Software](https://doi.org/10.1109/2.348001) - Read 2026-12-07 (from summaries): software expands to fill memory and slows faster than hardware speeds up (Wirth's law); the cause he names is features without discipline and no cost signal from cheap hardware.
- [backdoor in upstream xz/liblzma (oss-security)](https://www.openwall.com/lists/oss-security/2024/03/29/4) - Read 2026-12-07: it came in through a distro-specific patch (sshd linked to libsystemd on Debian and Fedora); Arch's unpatched sshd was not open - diversity cut both ways.
- [An Empirical Study on Configuration Errors in Commercial and Open Source Systems](https://dl.acm.org/doi/10.1145/2043556.2043572) - Read 2026-12-07: 546 real misconfigurations; 12.2-29.7% of parameter mistakes from inconsistent values across parameters; misconfiguration a dominant cause of failure.
- [Small World with High Risks: A Study of Security Threats in the npm Ecosystem](https://arxiv.org/abs/1902.09217) - Read 2026-12-07: an average npm package implicitly trusts 79 packages and 39 maintainers; up to 40% depend on code with a known vulnerability; about 140 of 150,000+ maintainers could halve the risk.

</details>

