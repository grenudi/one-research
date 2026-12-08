# Koyaanisqatsi: software out of balance

*Koyaanisqatsi* is Hopi for "life out of balance", the title of Godfrey Reggio's 1982 film. Here it names the bloat and mess of software on a Linux machine, and asks where it comes from.

**The question.** Software on Linux is heavy and tangled: the same library copied into many programs, a second and third package manager beside the system's, installers piped from the web, whole runtimes carried in containers, versions drifting apart, hundreds of distributions. The author's thesis: it comes from one split in how people think - kernel people do the kernel, language people do languages, and an application developer is allowed, even praised, not to understand the system beneath. Sharpened: nobody need write it all, but 'no one can hold it all' is only a sign that nothing holds it in one place - with one shared view of all the knowledge and its relations, anyone could see the others' needs, move across layers, and their work would add to the whole by default. Is that the cause, and does the rhizome remove what stops work flowing back - starting with rhizoid, the present-day tool that carries changes as topics in owned forks?

**The answer.** Mostly yes, with one correction. In 8 of 13 symptoms the people who go around the system know it well; they go around it because the seam between a program and the OS has no contract - nothing declares what a program needs, writes or starts. And the shared view the author asks for is those contracts joined: every seam's owner and promise, askable from one place. That is structural, not a matter of attitude. Inside a commons that shares the view, work does add up by default - in the author's phone project 8 of 11 changes to our own tools landed. Toward other projects rhizoid, the rhizome's present-day moment, removes the waiting - 22 changes are carried and the phone is built from them - but acceptance and review still happen at the owner's gate, and licences and a project's terms stay. The default becomes: every change offered, none forgotten.

**What comes next.** First, make the narrowest gate seen: 20 of the phone project's 31 unsent changes wait on one person's word or sign-off. Then make the first symptom a question the machine answers - which copies the software here carries of what the distro provides - and let a developer ask the same before acting. Then measure give-back over time against Debian's 9% of patches forwarded, and the symptoms beyond one machine.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q idea-koyaanisqatsi`, 2026-12-08) - 13 symptoms, each with the cause its evidence points to, 145 sources each read on the day it names, and measures taken on one machine. It joins [what a script needs](needs.md), [every program an actor](actors.md), [a program's surface](a-programs-surface.md), [the OS described as data](os-data.md) and [a program's composition](a-program-composition.md).*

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

*Measured on the author's machine (CachyOS, 2026-12-07); the commands and their output are in [measures-cachyos.txt](../../research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt). Ask: `tad q symptoms` (`--root R`).*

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

**Amended after the author's sharpening (section 3a).** The harm is not only a matter of culture. That no one can hold the whole is a sign that nothing holds it in one place, and the contract and the shared view are one thing seen twice: the view is every seam's contract and owner, joined.

## 3a. Sharpened: one shared view; rhizoid today, the rhizome as vision

The author answered the counter-thesis. Nobody should have to write it all. But that no one can hold it all is only a sign that nothing holds it in one place. With one shared view of all the knowledge and its relations, anyone sees the others' needs and responsibilities, moves across layers, and their work adds to the whole by default, not as an opt-in. Asked what stops that (upstream acceptance, licences, the cost of review), he answered: the rhizome's concept. Then he set the two apart. **Rhizoid** is the git tool that carries changes as topics in owned forks today, a lesser, present-day moment of the rhizome. **The rhizome** is his vision: one shared, mergeable soup of nodes inside ONE, shared over DHT or torrent, a living organism with no labels on it. Rhizoid was measured; the vision is set beside it. His own phone project, linux-phone-oco, is the measured case.

```mermaid
flowchart LR
    seams["every seam's contract and owner<br/>(needs, doors, units, packages, MAINTAINERS)"]
    view[("one shared view:<br/>the contracts joined,<br/>askable from anywhere")]
    seams --> view
    view --> cross["an actor moves across layers<br/>linux-phone-oco: 6 layers, 20 places"]
    cross --> topic["the change, a topic in an owned fork<br/>22 carried; nothing waits"]
    topic --> inside["inside the commons: accumulates by default<br/>8 of 11 landed in our tools"]
    topic --> offered["toward the world: offered by default,<br/>an upstream item with a state and an end"]
    offered --> gate{{"the owner's gate:<br/>acceptance, review, terms<br/>1 of 34 landed"}}
    sign["our own gate: the author's sign-off<br/>20 of 31 unsent wait here"] -.-> offered
    classDef good fill:#dcfce7,stroke:#15803d,color:#111827
    classDef gap fill:#fef3c7,stroke:#b45309,color:#111827
    class view,inside good
    class gate,sign gap
```

*What to see: the shared view is not a dashboard beside the contracts. It is the contracts joined. Inside the commons that shares it, work adds up by default. Toward other projects it is offered by default and accepted at their gate. The narrowest gate measured today is our own.*

| Blocker | What rhizoid does today | Measured | In the rhizome, the author's vision | Source |
|---|---|---|---|---|
| **Upstream acceptance** | eliminates the waiting; moves the acceptance | 22 topics carried in linux-phone-oco's forks; the phone is built from them, nothing waits. 1 of 34 outside items landed; each carried topic costs at every rebase, lowered by assemble and rerere. | *none to accept: any snapshot merges with any other on demand* | [Generic Kernel Image (GKI) project](https://source.android.com/docs/core/architecture/kernel/generic-kernel-image) |
| **Licences and a project's terms** | leaves them, declared | Licences decided once per path; the walls met were terms: SourceHut forbids LLM-written content, so sxmo's list took our 3 patches off; Nura and Gentoo ban AI-made work. | *none: licence lines do nothing in one shared soup and drop out as dead weight* | [SourceHut Terms of Service](https://man.sr.ht/terms.md) |
| **The cost of review** | moves it; today it waits on us | Topics are small units reviewed once and carried; 8 of 11 landed where the review is ours. Toward the world it is done twice, and 20 of 31 unsent items wait on the author's word or sign-off. | *not said by the author yet* | [Convergent Contemporary Software Peer Review Practices](https://www.microsoft.com/research/publication/convergent-software-peer-review-practices/) |

*So, today:* rhizoid removes the **waiting**, and makes give-back a tracked default rather than a forgotten one. It **moves** acceptance and review to their own time, at the cost of every rebase. It **leaves** licences and a project's terms, declared once instead of discovered late. A shared view made work flow back by default only under one owner (Google). Debian, whose whole source is one view, forwarded 9% of its patches. Details: findings 5 to 7 below; the measure is in [linux-phone-oco-upstreaming.txt](../../research/idea-koyaanisqatsi/2026-12-07/linux-phone-oco-upstreaming.txt).

## 3b. Rhizoid now, the rhizome as vision, and licences

**Rhizoid** is the git tool that carries changes as topics in owned forks today. Its own base calls it "resembles a rhizome, simpler". **The rhizome** is what its own texts say: [the author's gist](https://gist.github.com/grenudi/82dfa243bab78516bee4424096516c94) and [rhizome-oco/rhizome](https://github.com/rhizome-oco/rhizome). It reads the same symptoms counted here: a private browser engine per app, a dependency folder per project, a base image per service. Its cause is that *things are identified by name*, and its cure is to *replace a guess with a calculation*, with identity as a fingerprint of a thing's structure and everything beneath it. A computed fingerprint is a contract nobody has to write or keep. It also asks whether a program's needs should be declared, as one decided, or computed from what the program uses. That stays open (`tad q row --id needs-declared-or-computed`).

The author's vision goes further. He calls these lines his speculations: one shared, mergeable soup of nodes, shared over DHT or torrent inside ONE, with no licences, because licence lines would do nothing there and drop out as dead weight. It is set here beside what stands today, not argued away:

| | Now | The vision (the author's speculation) |
|---|---|---|
| The default | Under the Berne Convention, code is all-rights-reserved the moment it is written. Without a licence, others may only look. | Nothing to reserve: one shared system, any snapshot merged with any other on demand. |
| What we carry | **0BSD**: a grant with no conditions that waives nothing, so it holds in every country. It is the vision's nearest present-day form, and the reason the author chose it. | No licence, no mention of one. |
| The licence text | Already shrinking. The kernel replaced 11-15 lines of boilerplate per file with one SPDX line (84% of Linux 7.3's files). Software Heritage and Unison hold a licence as data beside the content. | Gone: a line that does nothing is dropped as dead weight. |
| What it would take | | The law's default turned round in 181 Berne states; patents, trademarks and moral rights waived or gone. No country was found moving there. |

*The line between them:* keep 0BSD while the law makes code all-rights-reserved. Keep it as little text as the law allows: one line per file, or one row per base, never boilerplate carried through files. Put nothing inside the content that would have to be taken out once the law allows it.

## 3c. The layers above the OS, and when a layer is natural

The author: browsers and virtual machines reinvented the operating system to get around its problems, and kept the same cause. The web now pays the postponed debt in countless frameworks, libraries and packages: the same disease in more layers. He sharpened it into a test. Some layers are natural, cured with a transparent seam. Many are bloat: added to simplify, they work around a fault below instead of curing it there, and the debt comes later, larger.

```mermaid
flowchart BT
    os["the OS: libraries named not identified,<br/>no contract for what a program needs"]
    jvm["JVM / CLR<br/>contract below: bytecode, strong names"]
    cont["containers<br/>contract below: the syscall ABI"]
    web["the web platform<br/>contract: HTML, DOM, ECMAScript;<br/>support existing content; Interop 97%"]
    el["Electron<br/>contract below: Chromium"]
    cp[["classpath: JAR hell, shading,<br/>log4shell (65% copied classes)"]]
    img[["the image: the userland frozen, opaque"]]
    npm[["npm: 4.33 million packages, no stdlib,<br/>44% of breaks in minor or patch"]]
    rt[["one Chromium per app<br/>(6 Chromium engines on our machine)"]]
    os --> jvm --> cp
    os --> cont --> img
    os --> web --> npm
    web --> el --> rt
    classDef held fill:#dcfce7,stroke:#15803d,color:#111827
    classDef open fill:#fee2e2,stroke:#b91c1c,color:#111827
    class jvm,cont,web,el held
    class cp,img,npm,rt open
```

*What to see: every layer made a contract at the seam below it (green) and left its own new seam open (red). The disease moved up one layer; it did not pass through unchanged. The one symptom in every red box is the bundled copy with no identity.*

**The four checks.** A layer is *natural* when its seam passes all four. It is *bloat* when it fails the last, however much it simplifies:

1. **Print**: its form can be shown as it is.
2. **Ask**: it answers in a declared shape, not by parsing text.
3. **Step**: one can go down to the layer below and back.
4. **Add, not hide**: it adds a contract at its seam and keeps the one below reachable. A layer that works around a fault below leaves the fault there and hides it.

| Layer | Print | Ask | Step | Add, not hide | Verdict |
|---|---|---|---|---|---|
| rustc MIR, LLVM IR ([a program's composition](a-program-composition.md)) | `-Z unpretty=mir`, `--emit=llvm-ir` | rustc_public, LLVM's API | spans, debug info | a typed IR with its reference | natural |
| ELF and ld.so | readelf, objdump | `LD_DEBUG` | gdb | the psABI | natural |
| JVM bytecode / CLR strong names | javap, ildasm | reflection | jdb, debuggers | the JVM spec; identity by version | natural |
| the web platform | devtools | the DOM | devtools, source maps | the standards, back-compat, Interop | natural |
| the classpath, until 2017 | yes | no | partly | no: copies and shading hide which log4j | bloat, cured late by the module system |
| npm's package layer | the lockfile | partly (`npm ls`) | partly | no: semver unchecked, duplicates, no stdlib | bloat |
| polyfills | yes | no | yes | yes while the platform lagged; no once it closed (67% of pages still ship legacy JS) | natural, then bloat |
| Electron | the app archive | no | partly | no: one runtime per app hides which Chromium and its fixes | bloat |
| a container image | layer tarballs | partly | partly | no: freezes the userland's drift instead of curing it | bloat at the image, natural at the syscall seam |
| WebAssembly components (WIT, WASI 0.2) | yes | typed interfaces | yes | a contract at its own seam from the start | natural by design; not yet measured at scale |

*The world agrees on the line.* Spolsky: abstractions save working time, not learning time. Kiczales: the choices clients need belong in the contract. Gabriel's "worse is better": the layer that works around spreads first and pays later. Wirth: no cost signal. The end-to-end argument: a function belongs where the knowledge to cure it is. Muratori: hidden cost is paid unseen.

*Cleaning up later costs more, measured.* In the world: the kernel's licence boilerplate took reviewed batches from 2017, and 1,059 files still hold it. Java's classpath waited 22 years for a module system. Android's out-of-tree half waited for GKI. Log4shell sent everyone hunting copies nobody had listed. In our own records, the one-offs research (`tad q one-offs`, [there is no one-offs](there-is-no-one-offs.md)): a setting left by hand cost 54 failed release runs, a watcher was restarted by hand nine times in a day, nine of thirteen clones were left off main.

*For one itself:* every layer one proposes (tad rows, the owner crates, argenv's doors, the actor view, the os-data reader) must pass the four checks before it is built (`the-four-checks-on-ones-layers`). Measured on this machine: [measures-web-layer.txt](../../research/idea-koyaanisqatsi/2026-12-07/measures-web-layer.txt).

## 3d. The floor, sending by default, and the flow

**The floor.** The author: all computing comes down to state and action. An action alters state, and state holds the next action, as in Turing's first machine. That holds as one of two equivalent floors. Turing's machine, Hewitt's actors (a message is an action, and the reply holds the next behaviour), Lamport's state machines and TLA+, and Gurevich's proof that every sequential algorithm is an abstract state machine stand on it. Church's lambda calculus, reduction with no state, computes the same, and each floor describes the other. One takes state and action because it fits a typed system of related data: the rows are state, programs are actions over them, and each layer of [a program's composition](a-program-composition.md) is a state machine refining the one above, down to the CPU's own. In the idea layer, *procedure* is the action, and it is held nowhere as a row yet.

**The cause, in two halves of one.** The author: the miscommunication comes from communication being opt-in instead of the default with an opt-out. Defaults do decide what is *sent*: 82% consent under opt-out against 42% under opt-in (Johnson and Goldstein). Debian makes "Forwarded" optional, and 9% of its 72,279 patches are marked forwarded. Go's module mirror shares every public fetch by default, and that held. But defaults do not decide what *lands*: donations rose far less than consent. A send-by-default with no gate on the receiving side swamps or poisons it, as the SKS keyservers (2019) and Hacktoberfest's spam (2020) showed. So: *the seam has no contract, and crossing it is opt-in.* Sending is made the default where receiving is cheap. The gate stays where the receiver's attention is.

**The author's picture of the cure** (his picture, as before), drawn against what exists:

```mermaid
flowchart LR
    n["1. navigate needs as states,<br/>see a gap"]
    s["2. search others for a similar need"]
    g["3. that need's graph,<br/>idea down to bytes"]
    r["4. review: who uses it,<br/>their signatures"]
    a["5. absorb it, tweak it"]
    b["6. serve back the original's scope"]
    br["7. what differs: a branch on the shared base,<br/>servable in turn"]
    n --> s --> g --> r --> a --> b
    a --> br
    trust{{"trust keyed by content:<br/>this hash, reviewed by this key"}}
    g -.- trust -.- r
    trust -.- br
    classDef apart fill:#fef3c7,stroke:#b45309,color:#111827
    classDef none fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef joined fill:#dcfce7,stroke:#15803d,color:#111827
    classDef gap fill:#dbeafe,stroke:#1d4ed8,color:#111827
    class n,g none
    class s,r,b apart
    class a,br joined
    class trust gap
```

| Step | What exists | Missing |
|---|---|---|
| 1. needs as states, a gap | Nix closures, `nix why-depends`; one's needs declared once and `what-would-i-duplicate` | a typed view of *needs*, not packages |
| 2. search for a similar need | by name (crates.io), by text (Sourcegraph), by hash (Software Heritage), by type in one language (Hoogle, Unison's find) | search by declared need across ecosystems |
| 3. the graph, idea to bytes | in pieces: deps.dev, Software Heritage's Merkle graph, Nix's store paths, Unison hashes; idea to code in Lean blueprints and one's idea rows | one graph from idea to bytes under one identity |
| 4. review, users, signatures | deps.dev and used-by; sigstore and Rekor sign digests; cargo-crev's signed reviews; cargo-vet by name; the PGP web of trust declined after SKS | trust on a unit smaller than an artifact, readable by all |
| 5. absorb, tweak | Unison `pull` by hash, Nix overlays, cargo `[patch]` | - (exists, each in its ecosystem) |
| 6. serve back the original's scope | pull requests, patches, update bots; rhizoid's carried topics as upstream items | telling the original's scope from what is local |
| 7. a branch on the shared base | Unison branches, Git's fork network, Nix substituters under trusted keys | - (exists, each in its ecosystem) |

*What to see: steps 5 and 7 are joined today, within Unison or Nix. Steps 2, 4 and 6 exist apart, each under its own identity (a name, a version, a SWHID, a store path, a hash). Steps 1 and 3 exist nowhere whole. The narrowest join is the blue one: a review keyed by a content hash, readable by tad and by Nix's substituter trust (`a-review-is-keyed-by-content`). With it, graph, review and branch join with nothing new beneath. The smallest test of the opt-out claim needs nothing new: forwarding as the default in our own forks (`forwarding-is-the-default-in-our-forks`). One already holds 14 tad bases here, 11 with upstream, needs or idea tables.*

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
5. **A shared view is the need people name first and lets work cross layers; it made work flow back by default only under one owner - elsewhere acceptance stays at the owner's gate**
6. **linux-phone-oco: one base let work cross six layers and twenty places; 8 of 11 items landed in our tools, 1 of 34 in the world's; 20 unsent wait on the author**
7. **Rhizoid, the rhizome's present-day moment, eliminates waiting on upstream (22 topics carried), moves acceptance and review (20 unsent wait on one sign-off), leaves licences**
8. **The rhizome's own texts read the same symptoms and name the cause as identity by name: a computed fingerprint is a contract nobody writes; it challenges declared needs**
9. **Now, code is all-rights-reserved by default and 0BSD is the vision's nearest form; licence lines already shrink to one SPDX line or one row of data; no licences needs the law changed**
10. **Browsers, VMs, Electron, containers each contracted the seam below and left their own open: the cause moved up; the web platform escaped, npm and bundled runtimes carried it**
11. **A layer is natural when its seam can be printed, asked, stepped through and adds a contract; a layer that works around a fault below fails the last and is bloat**
12. **State and action is one of two equivalent floors (Turing, actors, Lamport, Gurevich; lambda calculus the other) and the fitting one for one: rows are state, programs actions**
13. **Defaults decide what is sent, not what lands: the cause is a seam without a contract crossed opt-in; of the author's flow, trust on a content hash is the narrowest missing join**

<details><summary>13 symptoms with evidence and measures: 8 point to a missing contract, 3 to incentive, 1 to ignorance, 1 to real need; who pays is almost never who chose</summary>

*Asked:* What are the symptoms of software bloat and mess, each explained with evidence and a measure on our machine where one can be taken; what does each cost, who pays, and which cause does its evidence point to?

Thirteen symptoms, each a row (tad q symptoms) with its evidence, a measure on the author's CachyOS machine where one could be taken (2026-12-07), its cost, who pays, and the cause its evidence points to, read per symptom: 8 point to a missing contract between layers (duplicated libraries, language managers beside the distro, containers around it, version drift, config formats, init scripts per distro, one program packaged N ways, copies invisible to tools), 3 to incentive (curl | sh, size growth, unowned critical dependencies), 1 to ignorance of the ground (one-off scripts writing /usr), 1 to a real need (the number of distributions: tastes and experiments are real; the waste is that each brings its own contract). In most symptoms the people who go around the distro know the ground well - Torvalds, PEP 668's distro authors, Flatpak's, Go's and Rust's - and go around it on purpose because no contract holds steady. The machine shows it plainly: five Chromium copies (two the distro's electron42 and electron43, three carried by applications, 335 to 933 MB each), 828 crates in 1,197 versions in one cargo registry (syn in 11), serde compiled 17 times across 47 target trees of 13 GB, nine config syntaxes in /etc plus 213 files with no extension, 662 systemd units against 1 init script - the one place a contract removed the duplication. Who pays is almost never who chose: security teams and users pay for copies and drift, distro maintainers for unbundling and N-way packaging, application developers for N targets. Not known yet: Repology's per-project counts (unreachable that day), the disk cost of duplicated Flatpak runtimes, a count of make install damage, the exact number of init scripts per daemon before systemd.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id symptoms-of-the-mess-2026-12-07`

</details>

<details><summary>The split of responsibilities is real but not the root: abstraction fails where the seam has no checked contract; every cure that worked was a contract, not teaching</summary>

*Asked:* Is the separation of responsibilities the cause of software's mess, or a necessary division of labour whose fault is missing contracts between layers? Where does abstraction help, and where does it become ignorance of the ground?

The split of responsibilities is real and it shapes the software: systems copy the talk of the people who make them (Conway 1968; tested by MacCormack, Rusnak and Baldwin 2012), and on Windows Vista where ownership was diluted across a seam predicted failures better than any code metric (Nagappan 2008). But the evidence fits the counter-thesis better as the root: abstraction works where the seam carries a declared, checked contract, and turns into ignorance of the ground where it carries none. Every author of abstraction meant a contract - Parnas 1972 hides a decision behind an exactly specified interface; Dijkstra: abstraction makes a level where one is absolutely precise, never vague; Kiczales: the choices clients need belong in a second interface. Where the contract is vague or tolerant, bugs harden into the specification (RFC 9413, Hyrum's law); where cost is hidden, it is paid unseen (Muratori 2023: 10-20x).

The test that decides it: in every case found, the cure that worked was a contract made checkable, not a teaching campaign - Bazel refusing undeclared deps (Seo 2014: 53-65% of Google's build failures were undeclared uses, caught because declared), Nix making undeclared dependencies unusable (Dolstra 2006), PEP 668 (the distro says the environment is its own and pip refuses), semver with API checkers (Ochoa 2022: non-major breaks fell from 67.7% to 16% in 13 years). Specialisation itself reduced harm where it had an owner: projects with build experts cut build upkeep from 27/44% to 22/24% (McIntosh 2011). Even the author's allies cure by contract: Muratori's thirty-million-line fix is a hardware interface; Kay's STEPS a language per layer; Wirth's a discipline and a cost signal. Copying code is common and developers say they would use a manager for it if offered (Jahanshahi 2025) - vendoring as a workaround of a missing tool. Dependency solving is NP-complete (Abate 2020): partly hard in itself.

Where the author is right: knowing nothing of the ground, and being praised for it, removes the people who would notice a contract is missing (Blow 2019, Spolsky: abstractions save working time, not learning time; Smith himself warned that a narrow trade makes a man ignorant and prescribed general education beside the division, not its end); 69% of developers did not know their dependencies were vulnerable (Kula 2018) - ignorance, but from no signal at the boundary. Every developer knowing every layer is not feasible at 30 million lines (Hayek: knowledge is dispersed and coordinated by signals that carry only what each needs); Oberon reached a whole one person can know by refusing hardware variety and features. The defensible demand is one layer down, well enough to read what leaks.

Verdict: the cause is the split without a contract at its seam - between a program and the OS or distro nothing declares what the program needs, which files it writes, which services, users and sockets it makes, which config it reads, and nothing refuses it when it does not. Not knowing the ground is how that gap shows. Who pays: without contracts, users, operators and distro packagers (who reverse-engineer what was never declared), the app developer least; with every developer knowing every layer, the developers; with declared contracts, the layer's owner once and forever (Hyrum), each developer a small declaration. Not known yet: no study measures developers' knowledge of Linux, packaging or services, nor ties a developer's breadth to packaging quality; Blow's thesis is untested in software.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id the-split-or-the-missing-contract-2026-12-07`

</details>

<details><summary>Many saw it: whole systems (Nix, Guix, Plan 9, systemd) and contracts (Debian Policy, os-release); thin contracts spread, the LSB died; options of one base cost upkeep</summary>

*Asked:* Who saw this and what did they do; what does 'one system, preferences as options' look like where it exists and what does it cost; what is the case for diversity?

Many saw it; most answered by building one more whole system, fewer by a contract between systems. Whole systems: Nix and NixOS (Dolstra 2006, 2010: a package a pure function of its inputs, the OS one option tree), Guix (the Nix model in Scheme, built from a seed of a few hundred bytes), Plan 9 and Oberon (one coherent design, stopped by no ecosystem of applications and drivers), systemd (one plumbing layer to remove needless differences; its backlash: Debian's init votes, Devuan). Contracts: the Debian Policy Manual (FHS, maintainer scripts, 4.13 embedded code copies - use the system's copy), Fedora's bundling rule (forbidden 2006-2009, allowed since 2015 when the packager declares Provides: bundled(...)), the kernel's 'we do not break userspace', and the freedesktop files - os-release, XDG, Desktop Entry, AppStream. The thin contracts that ask little spread; the thick one, the LSB (binary compatibility around RPM), died in 2015 because nobody shipped against it. Torvalds at DebConf14: no binary can be built 'for Linux', only per distro release. The fight is live: Fedora's Go packages vendored by default from F43 (2025), Rust still one package per crate in Fedora and Debian; a Debian developer leaving over slow uploads and many parallel ways (Stapelberg 2019); DeVault asking developers to let distros do their job.

One system with preferences as options exists at four depths: NixOS modules (26,194 typed options on nixos-unstable, observed 2026-12-07; 25.11 added 1,778 and removed 807), Gentoo USE flags (options at build; the binary host covers defaults only), images layered on one base (Fedora Atomic, Universal Blue's Bluefin and Bazzite), and derivatives that rebuild a base (Ubuntu flavours, Fedora spins, CachyOS, EndeavourOS and Manjaro on Arch, at least 91 Debian derivatives in 2019). Each pays the same: someone keeps every option, combinations cannot all be tested, and the option layer becomes a language of its own (errors only at evaluation, poor messages - dream2nix 2022); NixOS moved to one typed settings per program (RFC 42) because one option per setting grows without end.

The case for diversity is real: one dominant system is one failure mode for all (Geer et al. 2003); experiments fed back (the Arch Wiki read by all, ChromeOS built with Portage, Clear Linux's tuning living on in CachyOS); a fork is how a community leaves when governance fails (LibreOffice, Devuan). The xz backdoor cut both ways: it came in through a distro-specific patch, and Arch's unpatched sshd was not open. The duplicated effort is real too: about 1,000 uploading Debian Developers, 22 Arch developers and 70 package maintainers (observed 2026-12-07), each team repackaging much the same upstreams. Resolution: diversity of tastes is worth keeping as options and experiments; diversity of contracts is the waste - the skins over one semantics of a-program-composition, at the scale of distros.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id one-system-with-options-and-who-tried-2026-12-07`

</details>

<details><summary>A distro answers by SQL and APIs to those who know where to ask, and in prose to developers; nobody answers what a program would duplicate - one's needs, bindings and drift join into it</summary>

*Asked:* What makes a distro speak for itself to developers, and how does it join one's earlier decisions (needs, actors, os-data, a program's surface)?

A distro speaks today mostly to those who already know where to ask: Debian's UDD (every package, bug and upload in a public PostgreSQL), sources.debian.org and codesearch, Fedora's packager dashboard, Bodhi and mdapi, Arch's pacman -Qi and JSON API, nixos-option with every option typed, systemd-analyze and its varlink interfaces, osquery (the OS as SQL tables), Repology across 300+ repositories. To a developer it speaks in prose: Debian's UpstreamGuide, DeVault's guides for upstreams, reproducible-builds docs - advice, not a contract a tool checks. What is missing is the question a developer would ask before acting: 'I need zlib, a user, a port, a config file - who on this machine provides each, and what will I duplicate if I bring my own?' Nobody answers it: Fedora's bundled() is declared by the packager, not observed; Debian keeps its embedded-code-copies list by hand; osquery has file and package tables but no relation from a file to a copy of what a package provides.

one already decided the pieces, and this question joins them rather than redoing them: a program declares its needs once, in Rust (2026-12-07-needs-declared-once-made-true-by-their-owners); each is made true by its owner and every need bound to a provider (2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd); the OS's own state is read live from its owners, first through osquery, and drift is a named query (2026-12-07-the-os-is-described-in-tad-which-grows-five-edges, item os-drift-is-a-query); a program's doors are declared with their semantics (2026-12-07-a-surface-is-declared-doors-transport-a-binding). A distro speaks for itself when these answer a developer: the needs the program declares, the provider the distro has for each, and the copies it carries of what the distro provides - the first symptom asked as a query. Measured on the author's machine (CachyOS, 2026-12-07): five Chromium copies, two of them the distro's electron42 and electron43, three carried by claude-desktop, vscodium and winboat (335 MB to 933 MB each).

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id a-distro-that-speaks-for-itself-2026-12-07`

</details>

<details><summary>A shared view is the need people name first and lets work cross layers; it made work flow back by default only under one owner - elsewhere acceptance stays at the owner's gate</summary>

*Asked:* Is 'no one can hold it all' a sign of a missing shared view of the whole and its relations; who built one, and did it let people move across layers and make their work accumulate into the whole by default?

The author's sharpened thesis (turn 2026-12-07-161054-idea-koyaanisqatsi): "no one can hold it all" is a sign of a missing shared view - one console of the whole knowledge and its relations - with which every actor sees the others' needs and responsibilities, moves across layers, and whose work along the way accumulates into the whole by default. Tested against those who built such a view.

The need is real and it is mostly about people: 1,000 Microsoft engineers asked for who the engineers of a feature are (83%), an expert (67%), where another team's code lives (64%), who their change affects (57%) (Codebook 2010); 45 of the 58 barriers newcomers meet are about finding their way - orientation, where to start, docs, environment - and 13 about how they are received (Steinmacher 2015). A view answers the 45. Views exist at scale: Google's one repository read by all (2 billion lines, visibility its users' main reason to prefer it), the kernel's MAINTAINERS (2,116 maintainers, 145 areas orphaned) with lore and Elixir, Debian's whole source searchable with each patch's forwarding status in UDD, nixpkgs as one repository for every ecosystem (83,527 pull requests merged in 2025), Software Heritage's graph of 27 billion files.

But a view alone did not make work flow back by default anywhere outside one owner. Google does it with one owner, one licence, one test system and global approvers who may skip a team's review. Debian, with its whole source one view, forwarded 9% of its 72,279 patches (64% not forwarded). Kernel acceptance is about a third, predicted by the sender's track record, slower the more subsystems a patch crosses (Jiang 2013). Awareness of dependencies helped coordination in firms but showed no relation to bugs or churn in 25 open projects (Mauerer 2021). Where accumulation was made the default - Wikipedia - the gate moved to reverting after the fact, and rejection drove newcomers away (Halfaker 2013). The jump in kernel newcomers (613 in 7.2) came with LLMs, not with a new view. Android's out-of-tree half of device kernels was cured by a contract at the seam (GKI's stable module interface) and upstream-first, not by visibility.

Verdict on the sharpened thesis: right that the view is missing and that its absence is structural, not cultural - knowledge of the ground is unequally held because nothing holds it in one place, and the first-order need people state is the view. And the view and the contract are one thing seen twice: a contract says what crosses one seam; the view is all the contracts and owners joined, so anyone can ask any seam. What the view does not give is acceptance into another's whole: that stays at the owner's gate - review attention, trust in the sender, one owner and one licence on both sides.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id a-shared-view-across-layers-2026-12-07`

</details>

<details><summary>linux-phone-oco: one base let work cross six layers and twenty places; 8 of 11 items landed in our tools, 1 of 34 in the world's; 20 unsent wait on the author</summary>

*Asked:* In the author's own case, linux-phone-oco, how many outside projects did the work touch, what accumulated back, what is carried, and what does the rest wait on?

linux-phone-oco, read through its own memory (repository docs, queries upstreaming-counts, upstreams, carried, at origin/main 053404b, 2026-12-07; material linux-phone-oco-upstreaming.txt). The case the author names: the goal is a working phone, and on the way the work touched 20 places - 9 kernel lists and trees (linux-arm-msm, dri-devel, linux-input, linux-pm, linux-scsi, linux-sound, linux-watchdog, sm7150-mainline, and the fork that carries them), alsa-ucm-conf, Alpine's aports, Nura's pmaports, kmscon, sxmo, and our own tools (ideal-agent, idealkb, git-rhizoid, device-template). Six layers: device tree and drivers in the kernel, sound configuration, distro packaging, the console, the phone shell, and the tools that hold it all. One base holds every record of every place, each upstream with its address and how it takes contributions, each item with what it waits on - a shared view of the whole, and agents did cross layers through it.

What accumulated where. Into the base: everything, by default - each step a record. Into our own tools: 8 of 11 items landed (ideal-agent, idealkb), where the review is ours and the view is shared. Into the world's projects: of 34 items, 2 were sent - one landed in sxmo-utils (2026-11-17), one is under review in kmscon (sent 2026-12-02); 26 are drafts never sent, 2 held, 3 withdrawn, 1 superseded. 22 topics are carried in our forks (fork-linux 18, fork-sxmo-utils 3, one held) and the phone is built from them: nothing waits on an upstream to work. What the unsent wait on: 20 of 31 name the author - his word, his authorship and sign-off, his go - and most of the rest a proven tag on the device. The closed doors are not technical: SourceHut's terms forbid LLM-written content since 2026-09-10, so sxmo's list took the 3 withdrawn patches off; Nura (postmarketOS until 2026-09-27) and Gentoo ban AI-made contributions; the kernel, Debian, Fedora and nixpkgs take AI-assisted work under a human's sign-off (giving-back-by-distro, 2026-11-19). Licences were decided once and are declared per path (2026-11-19-licences-for-our-repositories: code MIT OR Apache-2.0, device trees GPL-2.0-only OR BSD-2-Clause, data CC-BY-SA-4.0, third-party code its own).

So the measured case says: a shared view did let the work cross six layers and twenty places, and did make accumulation the default - inside the commons that shares the view. Toward projects outside it, accumulation is still opt-in at their gate, and the gate that holds most of our work today is our own: a person's sign-off.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id linux-phone-oco-as-a-case-2026-12-07`

</details>

<details><summary>Rhizoid, the rhizome's present-day moment, eliminates waiting on upstream (22 topics carried), moves acceptance and review (20 unsent wait on one sign-off), leaves licences</summary>

*Asked:* Does the rhizome's concept - topics carried in owned forks, tags, following upstream - eliminate, move or leave the blockers of contributing by default: upstream acceptance, licences, the cost of review?

Named apart after the author's turn 2026-12-07-162520-idea-koyaanisqatsi: rhizoid is the git tool that carries topics today, a lesser, present-day moment of the rhizome; the rhizome is his vision - one shared, mergeable soup of nodes inside ONE, shared over DHT or torrent. What follows measures rhizoid; the rhizome is weighed against licences in rhizome-and-licences-2026-12-07. The author's answer to the three blockers of contributing by default (turn 2026-12-07-161726-idea-koyaanisqatsi): the rhizome's concept eliminates them. Read from git-rhizoid's own base and measured on linux-phone-oco, each blocker plainly:

Upstream acceptance - eliminated as a wait, moved as a cost. A cutting is an owned fork; our changes are topics assembled onto each new base (rhizoid assemble, rerere shared), a topic upstream rejected stays carried and names its item, and the patch branch against the tracking branch is a clean patch any upstream can take (git-rhizoid design log; the author's 2026-12-03 turn in rust-ide-one: "why do we need to wait on anything?"). Measured: 22 topics carried in linux-phone-oco's forks and the phone is built from them; nothing waits on an upstream to work. What does not go away: the work reaches the world's whole only when the upstream takes it (1 of 34 so far), and each carried topic costs at every rebase - Android's device kernels carried up to half their code out of tree with fixes up to 18 months late until a stable interface and upstream-first cured it (GKI); Desaulniers 2023 models the cost as rebases times conflict. Rhizoid lowers that cost (assemble, rerere, carried apart from on-its-way in status), it does not remove it.

Licences - left, made declared. A licence travels with the code; carrying it changes nothing (Pfeiffer 2022: incompatibilities 2.3% of Cargo to 20.8% of PyPI). What linux-phone-oco did is declare them once per path (2026-11-19-licences-for-our-repositories) and per upstream how it takes work. The walls actually met were not licences but terms: SourceHut forbids LLM-written content since 2026-09-10, so sxmo's list took our 3 patches off; Nura and Gentoo ban AI-made work; the kernel, Debian, Fedora and nixpkgs take it under a human's sign-off. A fork carries such work for us; it does not make it the whole's.

Review - moved, and today it waits on us. Topics are small reviewable units, reviewed once and carried; within the commons that shares the view and the review (ideal-agent, idealkb) 8 of 11 items landed. Toward the world, review is done twice - ours, then the upstream's (Rigby and Bird 2013: about two reviewers a change; the kernel's about 1.3 responses a patch). Measured: 20 of the 31 unsent items in linux-phone-oco wait on the author's word, authorship or sign-off - the Developer Certificate of Origin and the AI policies put one human in the loop of every give-back, and that human is the narrowest gate.

So rhizoid eliminates waiting, and makes give-back a tracked default rather than a forgotten one (every carried topic an item with a state and an end); it moves acceptance and review to where they can be done in their own time; it leaves licences and terms, declared instead of discovered late. "Contributes by default" holds inside the commons; toward the world it becomes "offered by default, accepted at the owner's gate".

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id rhizome-and-the-three-blockers-2026-12-07`

</details>

<details><summary>The rhizome's own texts read the same symptoms and name the cause as identity by name: a computed fingerprint is a contract nobody writes; it challenges declared needs</summary>

*Asked:* What do the rhizome's own texts (the gist, rhizome-oco/rhizome) say of software's mess and its cause, and how does that meet this research's verdict and one's decisions?

The rhizome is what its own texts say - the author's gist (Rhizome-1.md, 2026-08-01) and the rhizome-oco/rhizome repository (manifesto, roadmap, 26 concepts); his later lines about a shared soup over DHT or torrent and the end of licences are, in his own words, speculations (turn 2026-12-07-162714-idea-koyaanisqatsi). Rhizoid is the present-day git tool, named in its own base as "resembles a rhizome, simpler" (git-rhizoid session log, name-chosen-rhizoid).

The rhizome reads the same symptoms this research counted - a private browser engine in each of five apps, 80% redundant by arithmetic; node_modules and Rust build folders per project; a gigabyte base image per service; registries re-serving near-identical bytes - and names its own cause: things are identified by a name a human chose, versions describe whole components too coarsely, boundaries are walls, and isolation is the default. Its history matches this research's finding that the duplication is not carelessness: shared libraries failed on name-identified versions (DLL hell), so the industry consciously chose bundling as the lesser evil. Its cure is one move - replace a guess with a calculation: identity by a fingerprint of a thing's structure and everything beneath it, the closure of what is used instead of the package, a change as a divergence that disturbs nobody, no version numbers.

Against this research's verdict: it agrees that the people who duplicate are not ignorant - they chose duplication because sharing had no safe identity. It sharpens "a missing contract" into "a missing identity": a content fingerprint is a contract nobody has to write or keep, because it is computed. It also challenges one of one's own decisions: needs declared once (2026-12-07-needs-declared-once-made-true-by-their-owners) is, in the rhizome's table, a guess from a declared list, where the rhizome computes what a thing needs by following actual use. The two meet where a declaration can be checked against the computed use - the declared need as the contract with the distro, the computed closure as its proof - and that meeting is open, not settled here.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id the-rhizome-reads-the-same-cause-2026-12-07`

</details>

<details><summary>Now, code is all-rights-reserved by default and 0BSD is the vision's nearest form; licence lines already shrink to one SPDX line or one row of data; no licences needs the law changed</summary>

*Asked:* The author's vision: licences obsolete, dead weight in one shared mergeable system. What does the world know about licence-free sharing, licences in content-addressed systems, and what stands today?

The author's vision (turn 2026-12-07-162520-idea-koyaanisqatsi, his speculation by his own word, 2026-12-07-162714): licences are an obsolete remnant and bloat; in one shared system where any snapshot merges with any other on demand, licence lines do nothing and drop out as dead weight; he chose 0BSD only so that all-rights-reserved is not assumed by default. Recorded as his vision, not argued away; the world's knowledge set beside it, so the line between now and the vision is plain.

Now. Under the Berne Convention (181 states) protection needs no formality: code is all-rights-reserved the moment it is written, and without a licence others may only look (GitHub: view and fork). So today a licence line is the only thing that grants permission - which is exactly why 0BSD is needed now: it is the vision's nearest present-day form. 0BSD grants everything with no conditions, not even keeping the notice, and waives nothing, so it does not depend on whether a jurisdiction accepts a waiver. The waiving instruments fall short somewhere: public-domain dedication fails where copyright cannot be given up (German UrhG section 29, moral rights); CC0 falls back to a licence and keeps patents (so Fedora took it for content, not code, 2022); the Unlicense and the WTFPL carry no patent clause, the WTFPL no disclaimer; SQLite, public domain, sells a Warranty of Title for countries that do not recognise it. Copyleft is copyright turned around (Stallman 1998) - an answer to the default, not to sharing.

Licence lines as weight - the author's point, measured: the kernel replaced licence boilerplate (about 11-15 lines a file) by one SPDX line in reviewed batches from 2017; on Linux 7.3, 80,514 of 96,080 files carry the one line and 1,059 still the old text (counted 2026-12-07). In content-addressed wholes the licence already moves out of the content: Software Heritage keeps every licence file as data with its detected SPDX id, enforced nowhere; Unison, which addresses definitions by their content's hash, holds a licence as one term at a project's root, beside the definitions. That is the step between: the licence as one row of data beside the content, never a string propagated through files.

The vision would need: the default turned round in law (no jurisdiction found moving there - Berne binds 181 states); patents and trademarks waived or gone (no copyright instrument touches them); moral rights, which droit d'auteur countries do not let anyone waive. The rhizome's own texts (gist, manifesto) say nothing of licences; nothing in them needs one, and nothing in them removes the law around them.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id rhizome-and-licences-2026-12-07`

</details>

<details><summary>Browsers, VMs, Electron, containers each contracted the seam below and left their own open: the cause moved up; the web platform escaped, npm and bundled runtimes carried it</summary>

*Asked:* Did browsers, VMs (JVM, CLR), Electron and containers reinvent the OS around its problems and carry the same cause - no contract at the seam - into new layers, so the web now pays the same symptoms?

The author's thesis (turn 2026-12-07-172118-idea-koyaanisqatsi): browsers, VMs, Electron and containers each reinvented the OS to go around its problems, kept the same cause - shared state and memory with no contract at the seam - and so postponed the debt, which the web now pays in countless frameworks, libraries and packages: the same disease in more layers.

Tested, it holds once narrowed: each layer made a strong contract at the seam below it and left its own new seam open; the disease moved up a layer, it did not pass through unchanged. Java named OS fragmentation and answered with a contract, portable bytecode - then left the classpath open (JAR hell, shading; log4shell: about 65% of log4j copies in Maven Central were classes copied into other JARs, 30% of those undeclared), contracted only in 2017 by the module system. The CLR named DLL hell exactly and answered with a contract on identity (strong names) - the pain moved to developers. Docker named environment drift and leaned on the one Linux promise that holds (the system call ABI) - then bundled the whole userland in an opaque image. Electron named the cost of three native toolkits and ships one Chromium per app. Netscape and ChromeOS named a market and a platform, not a fault.

One layer up, measured: npm holds about 4.33 million packages (October 2026); an average package trusts 79 others; 16.8% are trivial and is-number alone is downloaded 240 million times a week (week of 2026-11-30); the resolver duplicates where an optimal one would not in 21% of cases; 44% of breaks that hit clients came in minor or patch releases. The median mobile page carries 558 KB of JavaScript (+55% since 2019), 44% of it unused, core-js on 41% of pages and legacy JavaScript on 67%, flat since 2022; polyfill.io, a workaround for platform lag, injected malware into over 100,000 sites in 2024. On the author's machine (2026-12-07, measures-web-layer.txt): eight browser engines on disk - six Chromium (electron42, electron43, claude-desktop, vscodium, winboat, Qt WebEngine), one Gecko, one WebKit; one web frontend (osctrl's) pulls 520 packages in 478 MB with 10 names in two versions; one JDK, one .NET runtime.

The counter-evidence is the web platform itself: HTML, DOM and ECMAScript with 'support existing content' (W3C; flatten renamed flat rather than break MooTools sites) and Interop (29% to 97% passing in every engine in 2025) make one of the strongest compatibility contracts known, the peer of the kernel's userspace rule. So the browser is not a front end with no backend contract: it has a strong contract downward and none sideways, between application packages - no standard library, unchecked semver, no shared identity. The one symptom found in every layer that carried the cause is the bundled copy with no identity: a Chromium per app, shaded log4j, a container's libraries, duplicates in node_modules. WebAssembly's component model (WIT, capabilities, WASI 0.2 in 2024) is the first layer that starts with a contract at its own seam; not yet proven at scale.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id browsers-and-vms-moved-the-cause-up-2026-12-07`

</details>

<details><summary>A layer is natural when its seam can be printed, asked, stepped through and adds a contract; a layer that works around a fault below fails the last and is bloat</summary>

*Asked:* When is a layer natural and when is it bloat - as a check one can apply to the browser and VM layers and to a program's composition layers - and can the later cost of cleaning up be measured?

The author's test (turn 2026-12-07-172443-idea-koyaanisqatsi): some layers are natural, cured with a transparent seam; many are bloat - added to simplify, abstract, ease use - which turn into a delayed debt, and cleaning up later costs more than curing it at the layer where it occurred.

Made a criterion of four checks a layer passes or fails, each something one can do: (1) print - its form can be shown as it is (every layer of a-program-composition has a real output, from tokens to MIR to machine code); (2) ask - it answers questions in a declared shape, not by parsing text; (3) step - one can go down to the layer below and back (spans, debug info, source maps, the dependency below named); (4) add, not hide - it adds a contract at its seam and keeps the contract of the layer below reachable; a layer that works around a fault below leaves the fault there and hides it. A layer passing all four is natural; a layer failing the fourth is bloat however much it simplifies.

Applied: rustc's MIR, LLVM IR, ELF with ld.so, the JVM's bytecode, the CLR's strong names and the web platform pass all four (each printable - -Z unpretty=mir, --emit=llvm-ir, readelf, javap, the devtools; each with a specification; each steppable). npm's package layer fails ask and add (semver unchecked, duplicates, no standard library: is-number); Electron fails add (one runtime per app hides which Chromium and its fixes); a container image passes print but fails add (it freezes the userland's drift instead of curing it); polyfills were natural while the platform lagged and turn bloat once it closes (67% of pages still ship legacy JavaScript); the classpath failed add until the module system. The WebAssembly component model is built to pass all four; not yet measured.

The world's views agree on the line: Spolsky - every abstraction leaks, saving working time but not learning time (step fails where the leak is hidden); Kiczales - the choices clients need belong in a second interface (add, not hide); Gabriel's 'worse is better' - the layer that works around spreads first and its debt comes later; Wirth - features without a cost signal; the end-to-end argument (Saltzer, Reed, Clark 1984) - a function belongs where the knowledge to cure it is, a lower or higher layer only as a performance help; Muratori - the cost hidden by a layer is paid unseen (10-20x).

Cleaning up later, measured: in the world, the kernel's licence boilerplate took reviewed batches from 2017 to replace (1,059 files still hold it on Linux 7.3); Java's classpath took 22 years to get a module system; Android's out-of-tree half took GKI; log4shell sent the world hunting copies nobody had an inventory of. In our own records the one-offs research holds the cases (tad q one-offs; docs/there-is-no-one-offs.md): an organisation setting left by hand cost 54 failed release runs over two days, a watcher restarted by hand nine times in a day, nine of thirteen clones left off main - each a workaround at the wrong layer, paid later by someone else.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id a-natural-layer-has-a-transparent-seam-2026-12-07`

</details>

<details><summary>State and action is one of two equivalent floors (Turing, actors, Lamport, Gurevich; lambda calculus the other) and the fitting one for one: rows are state, programs actions</summary>

*Asked:* Is all computing state and action - an action alters state, state holds the next action, as in Turing's machine - the floor of everything above, and how does it tie to the composition and idea layers?

The author's claim (turn 2026-12-07-174755-idea-koyaanisqatsi): all computing comes down to state and action - an action alters state, state contains the next action - as in Turing's first machine; that is the bottom floor of all of it.

It holds as one of two equivalent floors. Turing 1936: a configuration (state and scanned symbol) is mapped by the table to an action and the next state; strictly the table holds the next action, and 'state holds the next action' is true of the universal machine and every stored-program computer, where the table is on the tape. The finite case is Mealy and Moore machines; the actor model (Hewitt 1973) says it in the author's own form - a message is an action and an actor's reply includes the behaviour it takes next. Lamport (2008) argues every programming language describes a state machine and TLA+ writes a behaviour as a sequence of states and an action as a relation between one and the next; Schneider (1990) makes it engineering - the same commands in the same order give the same state; Gurevich (2000) proves every sequential algorithm at any level of abstraction is an abstract state machine. Event sourcing stores the actions and derives the state as their fold; Elm and Redux build interfaces directly on (state, action) to state. The other floor is Church's lambda calculus - reduction with no state - which computes the same functions (Church-Turing), and each floor can describe the other (Plotkin: reduction is a transition system). What neither single machine says is who sends what to whom: the actor and process models add it, and for one that is the seams.

For one, state and action is the fitting floor: one is the machine as one typed system of related data - the rows are state, programs are actions over them. Gurevich gives the layering: each layer of a-program-composition is a state machine at its own level, refining the one above, down to the CPU's own. The idea parts map onto it: procedure is the action (held nowhere as a row today), instance and part are the state, specification and invariant the predicate on states, the test a check of a behaviour; realised-by links the action to the Rust that performs it.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id state-and-action-is-the-floor-2026-12-07`

</details>

<details><summary>Defaults decide what is sent, not what lands: the cause is a seam without a contract crossed opt-in; of the author's flow, trust on a content hash is the narrowest missing join</summary>

*Asked:* Is opt-in communication, rather than default with opt-out, a cause of the mess; and which steps of the author's pictured flow - need, search, graph, review, absorb, serve back, branch - exist, joined or apart, and which is the narrowest gap?

The author's restated cause (turn 2026-12-07-174755-idea-koyaanisqatsi): the miscommunication and bloat come from communication being opt-in instead of the default with an opt-out. And his picture of the cure in the rhizome (his picture, as before): navigate one's needs as states and see a gap; one step away, fuzzy-search others' rhizomes for a similar need; see that need's graph from the idea layer down to bytes; review it, see who uses it and their signatures; absorb it and tweak it; serve back what belongs to the original's scope; what differs becomes a branch on the shared base, servable in turn.

Defaults decide what is sent. Opt-out consent was 82% against 42% opt-in in Johnson and Goldstein's experiment (2003); automatic enrolment raised pension participation and people kept the default rate (Madrian and Shea 2001). In software: Debian makes the Forwarded field optional (DEP-3) and 9% of its 72,279 patches are marked forwarded; popularity-contest defaults to no; Go's module mirror and checksum database share every public fetch by default and held; nixpkgs' update bot and the Debian Janitor open changes unasked; upstream-first policies make forwarding the rule. The rhizome's own gist says it in its words: connection should be the default, isolation the declared exception. But defaults move what is sent more than what lands - donations rose much less than consent (Johnson and Goldstein's follow-up); a send-by-default with no gate on the receiving side swamps or poisons it (Hacktoberfest's spam pull requests, 2020; the SKS keyservers, where anyone could append and nothing could be removed, poisoned in 2019); an opt-out of collecting draws backlash (Go's telemetry went opt-in, 2023). So the cause restated is two halves of one: the seam has no contract, and crossing it is opt-in. Sending by default works where receiving is cheap - one owner, or a content-addressed graph where an offer never taken costs nothing to keep.

The flow against what exists. Navigate needs and see a gap: Nix closures, nix why-depends; one's own what-would-i-duplicate (open) - a typed view of needs, not packages, is built nowhere. Search for a similar need: by name (crates.io, libraries.io), by text (Sourcegraph, grep.app), by content hash (Software Heritage), by type - a need stated formally - in one language (Hoogle, Loogle, Unison's find); across ecosystems by declared need, nowhere. The graph from idea to bytes: in pieces with different identities - deps.dev by package and version, Software Heritage's Merkle graph, Nix's derivation to store path, Unison's definition hash, Lean blueprints idea to code; one graph from idea to bytes, nowhere. Review, users, signatures: deps.dev and GitHub's used-by; sigstore signs digests into a transparency log, cargo-crev publishes signed reviews with a web of trust, cargo-vet shares audits by name; the PGP web of trust declined after the SKS poisoning; trust on a unit smaller than an artifact, nowhere. Absorb and tweak: Unison pull by hash, Nix overlays, cargo's [patch]. Serve back the original's scope: pull requests, patches, the update bots - telling what is in the original's scope from what is local, only a structural diff comes near. A branch on the shared base, servable: Unison branches share every unchanged hash, Git forks share objects, Nix substituters serve any path signed by a trusted key. Joined today: absorb and branch inside Unison; bytes, branch and trust inside Nix; review inside sigstore or crev. Apart: search, graph and trust, each under its own identity - a name, a version, a SWHID, a store path, a hash.

What one already holds: 14 tad bases on the author's machine, 11 with upstream, needs or idea tables (counted 2026-12-07); the idea layer (20 parts, 29 relations) with realised-by-rust-checked open; needs declared once and what-would-i-duplicate; os-data's live read; rhizoid's carried topics, each an upstream item. The narrowest gap that joins the existing parts: trust attached to a content identity - one record saying this content hash was reviewed by this key with this verdict, readable by Nix's substituter trust and by tad. With it, the graph, the review and the branch join without anything new beneath. Beside it, the smallest test of the opt-out claim needs nothing new: make every topic carried in our forks an upstream item unless marked local, and measure what lands.

*Material:* [research/idea-koyaanisqatsi/2026-12-07/](../../research/idea-koyaanisqatsi/2026-12-07/)

Ask: `tad q row --id communication-opt-in-and-the-flow-2026-12-07`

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

### Amended, 2026-12-07: the shared view, and rhizoid against the three blockers

**The split's harm is structural: the cure is one shared view of every seam's contract and owner; the rhizome eliminates waiting, moves acceptance and review, leaves licences** (`2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default`, 2026-12-07, amends `2026-12-07-the-mess-is-the-split-without-a-contract`)

Amends 2026-12-07-the-mess-is-the-split-without-a-contract after the author's two later turns (2026-12-07-161054 and 2026-12-07-161726-idea-koyaanisqatsi).
1. The verdict changes: the split's harm is structural, not only a matter of culture. That no one can hold the whole is a sign that nothing holds it in one place; the view people ask for first is who owns what, who needs what, where things live (a-shared-view-across-layers-2026-12-07). The contract and the view are one thing seen twice: a contract says what crosses one seam; the shared view is every seam's contract and owner joined, askable from anywhere - one as the join among owners (2026-12-02-one-is-the-join-among-owners), now named as the cure of the split. The division of labour stays; moving across it becomes cheap.
2. Contributing by default: inside the commons that shares the view and the review, work accumulates by default - every step a record, every change a topic - and it worked (8 of 11 items landed in our own tools). Toward the world, the default is that every change is offered: carried as a topic in an owned fork with an upstream item, a state and an end, never forgotten - and accepted at the owner's gate.
3. The rhizome against the three blockers (rhizome-and-the-three-blockers-2026-12-07): it eliminates waiting on upstream (22 topics carried, the phone built from them); it moves acceptance and review to their own time, at the cost of every rebase (lowered by assemble and rerere, not removed); it leaves licences and a project's terms (SourceHut's and Nura's bans on AI-made work), declared once instead of discovered late.
4. The narrowest gate measured is ours: 20 of 31 unsent items wait on the author's word or sign-off (linux-phone-oco-as-a-case-2026-12-07). It is made seen first (the-narrowest-gate-is-seen); give-back is measured against Debian's 9% forwarded (give-back-measured-against-debian).

*Why.* Views people ask for are about owners and needs (Codebook: 83% who, 64% where); a view made work flow back by default only under one owner (Google) and not where the owner's gate stays (Debian 9% forwarded, kernel about a third accepted, Wikipedia's reverts) - a-shared-view-across-layers-2026-12-07. In the author's own case one base let work cross six layers and twenty places; 8 of 11 landed in our tools, 1 of 34 in the world's; 22 topics carried; 20 unsent wait on the author - linux-phone-oco-as-a-case-2026-12-07. Each blocker read against git-rhizoid's concepts and measured - rhizome-and-the-three-blockers-2026-12-07. The author's turns 2026-12-07-161054 and 2026-12-07-161726-idea-koyaanisqatsi.

<details><summary>What was weighed and not chosen</summary>

Keeping the verdict 'a culture claim, not a structural cause': the author's sharpening holds - the missing view is structural, and the contract and the view are one. 'The rhizome eliminates all three': it eliminates waiting, not acceptance, review or licences; a carried topic costs at every rebase (Android's out-of-tree half until GKI), and a project's terms closed sxmo to us whatever we carry. Making accumulation into others' projects the default: Wikipedia shows the gate moves to reverting after the fact and drives newcomers away; offered by default, accepted at the owner's gate. A view alone as the cure: awareness showed no relation to bugs or churn in 25 open projects (Mauerer 2021); the view is the contracts joined, not a dashboard beside them.

</details>

*Binds:* one-research; linux-phone-oco (its upstream items and the author's gate, offered through the Top); git-rhizoid (carried topics); the author's thesis.


### Amended, 2026-12-07: rhizoid apart from the rhizome, and licences

**Rhizoid is the present-day tool, the rhizome the vision; licences: 0BSD now, as one line or one row, because the law makes code all-rights-reserved; none in the vision** (`2026-12-07-rhizoid-now-the-rhizome-the-vision-0bsd-until-the-law-turns`, 2026-12-07, amends `2026-12-07-the-mess-is-the-split-without-a-contract`)

Amends 2026-12-07-the-mess-is-the-split-without-a-contract, after the author's turns 2026-12-07-162520 and 2026-12-07-162714-idea-koyaanisqatsi.
1. Names: rhizoid is the git tool that carries topics today, a lesser, present-day moment of the rhizome; the rhizome is what its own texts say (the gist, rhizome-oco/rhizome); the author's soup over DHT or torrent and the end of licences are his speculations and are labelled so. The amendment 2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default measured rhizoid where it says the rhizome.
2. The rhizome reads the same symptoms and names the cause as identity by name (the-rhizome-reads-the-same-cause-2026-12-07): a fingerprint computed from content is a contract nobody writes or keeps. One holds both: a declared need is the contract with the distro, a computed closure would be its proof; which owns what is open (question needs-declared-or-computed).
3. Licences, now and the vision (rhizome-and-licences-2026-12-07): now, the law makes code all-rights-reserved by default, so one keeps 0BSD - the vision's nearest present-day form, a grant with no conditions that waives nothing - and keeps it as little text as the law allows: one SPDX line per file or one row of data per base, never boilerplate propagated through files. In the vision there are no licences; nothing one builds puts a licence inside the content, so nothing has to be taken out when the law allows it.

*Why.* The author's turns 2026-12-07-162520 and 2026-12-07-162714-idea-koyaanisqatsi; the rhizome's own texts say nothing of licences, DHT or torrents (the-rhizome-reads-the-same-cause-2026-12-07); Berne makes code all-rights-reserved without formality, 0BSD waives nothing so it holds everywhere, licence text already shrinks to one SPDX line (84% of Linux 7.3's files) or to data beside content (Software Heritage, Unison) - rhizome-and-licences-2026-12-07.

<details><summary>What was weighed and not chosen</summary>

Dropping licence lines now, as the vision would: under Berne the code would become all-rights-reserved, the opposite of what the author chose 0BSD for. A public-domain dedication or CC0 instead of 0BSD: they depend on a waiver some countries refuse, and CC0 keeps patents. Arguing the vision away: it is his, labelled as speculation, and nothing one builds stands in its way. Treating the vision's DHT and soup as the rhizome's definition: its own texts do not say them.

</details>

*Binds:* one-research; the author's vision of the rhizome, kept apart from rhizoid; every base's licence lines.


### Amended, 2026-12-07: the layers above the OS, and when a layer is natural

**The layers above the OS moved the cause up; a layer is natural only if its seam can be printed, asked, stepped through and adds a contract - one makes no other** (`2026-12-07-a-layer-is-made-only-with-a-transparent-seam`, 2026-12-07, amends `2026-12-07-the-mess-is-the-split-without-a-contract`)

Amends 2026-12-07-the-mess-is-the-split-without-a-contract, after the author's turns 2026-12-07-172118 and 2026-12-07-172443-idea-koyaanisqatsi.
1. The layers above the OS: browsers, the JVM and CLR, Electron and containers each made a strong contract at the seam below and left their own new seam open; the cause moved up, it did not pass through unchanged (browsers-and-vms-moved-the-cause-up-2026-12-07). The web platform escaped - its standards and back-compat are among the strongest contracts known; npm's package seam, one runtime per Electron app, the classpath until 2017 and a container's image carried it. The one symptom in every layer that carried it is the bundled copy with no identity; bundled-copies-are-a-query is widened to find it there too, by content.
2. A layer is natural when its seam passes four checks - print, ask, step, and add a contract rather than hide one - and bloat when it fails the last, however much it simplifies (a-natural-layer-has-a-transparent-seam-2026-12-07). A fault is cured at the layer where it occurs; a layer that works around it is not made.
3. One applies the four checks to its own layers before they are built (the-four-checks-on-ones-layers), so that one is not the next layer carrying the disease.

*Why.* Java, the CLR and Docker named an OS fault and contracted that seam, then left their own open (classpath until JPMS; strong names' pain moved to developers; opaque images); npm: 4.33 million packages, 44% of client-hitting breaks in minor or patch releases, duplicates in 21% of resolutions; 558 KB of JavaScript per mobile page, 44% unused; eight browser engines on the author's machine; the web platform's contract held (Interop 97%) - browsers-and-vms-moved-the-cause-up-2026-12-07. The four checks agree with Spolsky, Kiczales, Gabriel, Wirth, the end-to-end argument and Muratori, and the later cleanup is measured in the world (SPDX batches, 22 years to JPMS, GKI, log4shell) and in our one-offs - a-natural-layer-has-a-transparent-seam-2026-12-07. The author's turns 2026-12-07-172118 and 2026-12-07-172443-idea-koyaanisqatsi.

<details><summary>What was weighed and not chosen</summary>

The thesis as first said - the same disease passed through every layer unchanged: each layer cured the seam below with a contract; the disease moved to its own seam, and the web platform is counter-evidence. No layers at all: the composition layers pass all four checks and are what make a program askable. Judging a layer by whether it simplifies: every bloat layer was added to simplify; the check is whether it adds a contract or hides one.

</details>

*Binds:* one-research; every layer one proposes (tad, the owner crates, argenv, the actor view, the os-data reader); lab-tools (bundled-copies-are-a-query widened).


### Amended, 2026-12-07: state and action, and sending by default

**State and action is one's floor; the cause is a seam without a contract crossed opt-in; sending the default where receiving is cheap; first join: trust keyed by content** (`2026-12-07-state-and-action-the-floor-sending-the-default`, 2026-12-07, amends `2026-12-07-the-mess-is-the-split-without-a-contract`)

Amends 2026-12-07-the-mess-is-the-split-without-a-contract, after the author's turn 2026-12-07-174755-idea-koyaanisqatsi.
1. The floor: one takes state and action as its floor - rows are state, programs are actions over them, each layer a state machine refining the one above (Gurevich), down to the CPU's. It is one of two equivalent floors (the lambda calculus the other); one chooses it because it fits a typed system of related data (state-and-action-is-the-floor-2026-12-07). The idea part procedure is the action and is held nowhere as a row yet.
2. The cause, restated in two halves of one: the seam has no contract, and crossing it is opt-in. Defaults decide what is sent, not what lands (communication-opt-in-and-the-flow-2026-12-07). One makes sending the default where receiving is cheap - inside one's commons, and toward the world as an offer that costs nothing to keep untaken - and leaves the gate where the receiver's attention is.
3. The author's pictured flow exists in pieces under different identities; the narrowest join is trust attached to a content identity (a-review-is-keyed-by-content). The smallest test of opt-out needs nothing new: forwarding the default in our forks (forwarding-is-the-default-in-our-forks).

*Why.* Turing, actors, Lamport, Gurevich, event sourcing (state-and-action-is-the-floor-2026-12-07); defaults raise what is sent (82% against 42%; automatic enrolment), not what lands (donations; SKS poisoned; Hacktoberfest); Debian's optional Forwarded field and 9%; Go's module mirror shared by default and held; of the author's flow, search, graph and trust exist apart under different identities, and trust on content joins them (communication-opt-in-and-the-flow-2026-12-07). The author's turn 2026-12-07-174755-idea-koyaanisqatsi.

<details><summary>What was weighed and not chosen</summary>

State and action as the only floor: the lambda calculus computes the same and each describes the other; chosen as fitting, not as the one truth. Opt-in as the whole cause: defaults raise sending, and with no gate on receiving it swamps or poisons (SKS, Hacktoberfest); it is half the cause, beside the missing contract. Building the whole flow: each step exists somewhere; one joins, it does not rebuild. Fuzzy search by embeddings first: search by type and declared need comes first, and whether embeddings add to it is not known yet.

</details>

*Binds:* one-research; tad-engine or ikb (a review keyed by content); linux-phone-oco (forwarding by default, offered through the Top); the idea layer (procedure as a row).


## 8. Next, and what proves each done

```mermaid
flowchart LR
    the_narrowest_gate_is_seen["the narrowest gate is seen"]
    bundled_copies_are_a_query["bundled copies are a query"]
    a_review_is_keyed_by_content["a review is keyed by content"]
    forwarding_is_the_default_in_our_forks["forwarding is the default in our forks"]
    what_would_i_duplicate["what would i duplicate"]
    give_back_measured_against_debian["give back measured against debian"]
    symptoms_measured_on_a_second_distro["symptoms measured on a second distro"]
    the_four_checks_on_ones_layers["the four checks on ones layers"]
    argenv_declares_needs["argenv declares needs"] --> what_would_i_duplicate
    bundled_copies_are_a_query["bundled copies are a query"] --> what_would_i_duplicate
    give_back_measured_against_debian["give back measured against debian"] --> forwarding_is_the_default_in_our_forks
    os_drift_is_a_query["os drift is a query"] --> bundled_copies_are_a_query
```

| Step | For | Proof |
|---|---|---|
| linux-phone-oco: what waits on the author - his word, authorship, sign-off, go - is one ordered view the author opens, so the narrowest gate of give-back is seen and spent first | linux-phone-oco | a query in linux-phone-oco's docs base that lists every upstream item and backlog item waiting on the author, oldest first, with what each would unblock; 20 items on 2026-12-07 |
| lab-tools: bundled copies are a drift query - each copy a program carries of what a distro package provides, with carrier, provider and how it is known (soname, identical content, a packager's bundled()), observed, never kept by hand | lab-tools | research/idea-koyaanisqatsi/2026-12-07/bundled_copy_is_drift.rs |
| tad-engine or ikb: a review is a row keyed by a content identity - a git tree or blob id, a Nix store path or NAR hash - with the reviewer's key, the verdict and a transparency-log entry; one table every base can hold and Nix's substituter trust can read | tad-engine or ikb | a test: a review row naming a git tree id and signed by a key is read back by tad and checked against the signature; a row naming a name and not a hash is refused |
| linux-phone-oco: every topic carried in our forks is an upstream item unless it is marked local, with the reason - forwarding the default, staying local the declared exception; then measure what is sent and what lands | linux-phone-oco | a query in linux-phone-oco's base: carried topics with no upstream item and no local mark is zero; the give-back measure before and after |
| argenv: given a program's declared needs, ask the distro which provider answers each and what the program would duplicate - the distro speaking to the developer before acting | argenv | a test in argenv: a need the distro provides and the program also carries is reported as a duplicate, with the provider |
| Measure give-back as the rhizome makes it default: of the topics carried in our forks, how many are sent and how many landed, each month, beside Debian's 9% forwarded | research | not said |
| Measure the symptoms beyond one machine: Repology's per-project counts from a network that reaches it, and the same counts on a Debian and a Fedora image | research | not said |
| Apply the four checks - print, ask, step, add not hide - to every layer one proposes (tad rows, the owner crates that render them, argenv's doors, the actor view, the os-data reader) before it is built; a layer that fails one is redesigned or not made | research | a row per layer of one's design with the four checks answered and evidence; none failing 'add, not hide' |

The failing test: [bundled_copy_is_drift.rs](../../research/idea-koyaanisqatsi/2026-12-07/bundled_copy_is_drift.rs). Ask: `tad q next --about idea-koyaanisqatsi`

## 9. Where it came from

*The author, 2026-12-07T16:01:05+00:00:* "two more composed researches: there-is-no-on-offs one offs are destructive habit of shooting yourself and others in a foot in near future. i think we have inough experience of our own to build this upon, but looking around in world could be informative too. and another idea-koyaniskatsy-symptoms-and-the-cause (discord as a koyaniskatsy, if im putting it right. or idea-koyaniskatsy is even better) , the point is that most of the software bloat, hurdles all that mess that we see and deal with comes from one split in the brainset of people - separation of responsibilities, where kernel people deal with kernel, compilators and pl's with them, and developers are considered ok without understanding distributions, operating systems, where its "nice to have, but not necessary" and it results in devs not understanding environment they work in and with, messing around os, kernel , package managment, daemons, units and so on responsibilities, because it is considered allowed and even praised for a dev abstracting away from the grounds that his software, idea is stands upon, starting from being ok not understanding the pl's stack and praised to jump right into coding something , and it results in the wholedeal mess of enourmous amount of duplicating libraries, one off scripts and routines that mess up the environment, duplicating packages, versions, drifts and the whole ordeal that we have seen and keep seing (the whole list should be research and presented, explained) . basically discoordination, misscommunication between people and systems. where people understood and gathered on open software but still hasnt understood that they dont need begillion different oses, that their tastes and prefferences could be options of the same one system like different interchangable syntaxes over the same backend , and should be , otherwise they keep shooting themselves in their foots, devs keep producing bloat, and poor distro maintainers drawn trying to organize and make sense of it, spending little to no effort of making distro selfspeaking for devs so that there could be less bloat.   what do you think ?" (`tad q row --id 2026-12-07-160105-idea-koyaanisqatsi`)

*The author, 2026-12-07T16:10:54+00:00:* "id push too "Splitting work up is also how anything this complex gets built at all: no one person can hold the kernel, compilers and a distro in their head." with current tools, representations, the way things are - no, no one can, but its only a sign to have such one console of iformation, all of this is information and relations between it. im not pushing that one persone should write it all, one wouldnt be able to in forseible time, im pushing that all actors can have the same shared view on the whole knowledge, information, system, and their relations, so that one person better understands needs and responsibilities of another, and so that actors could easily move on the responsibilities, doing a bit of kernel, a bit of process managment and his outlet that does something speciffic that he needs, but his work along the way accumulates, clarifies, helps the whole system as default not as opt in, like what we have in linux-phone-oco, where the goal is a working smartphone but along the way we touch many systems and we had to set the whole flow of how to contribute to them, of how they work, where knowledge is, where nothing tecnically prevents people of having that as a default of the whole - one and rhizome" (`tad q row --id 2026-12-07-161054-idea-koyaanisqatsi`)

*The author, 2026-12-07T17:17:26+01:00:* ""upstream acceptance, licences, the cost of review." and how rhizome's concept eliminates all that bullshit" (`tad q row --id 2026-12-07-161726-idea-koyaanisqatsi`)

*The author, 2026-12-07T17:25:20+01:00:* "yes, but thats rhizoid as lesser idea of rhizome. licences will be eliminated as obsolete, when its one shared system and anyone can have a snapshot that is mergable with others on demand, who is there will be to license and what for. license are bloat in themselves, that burdents project to propagate strings in their files. if anyone would put some license lines in rhizome they wouldnt be functional and another persons rhizome would just not include them as they are doing nothing, and are dead weight. but again, its a notioned vision of rhizome, rhizome is same moment of ONE, and we discover moments of them here and there thx to one-research. but licenses is an obsolete remnant, i chose bsd0 so that all rights reserved wouldnt be assumed by default, but im not in licensing systems, and dont whant to be in them more than necessary, when in some distant future there will be one and rhizome it will have no licenses and no mention of them and not even any explanation whatso ever, people will share nodes of "the soup" of rhizome over dht/torrent protocols built into the one and will have 0 care about who and what has to think about it regarding licenses, as the whole system will be like a live organism, no label will be able to put on to it, no rigid structure, a license a pattent paradime , nothing, and at the same time those who enjoy all that will be able to use rhizome,one behind closed doors, stamping it with licenses all over the place no one will care" (`tad q row --id 2026-12-07-162520-idea-koyaanisqatsi`)

*The author, 2026-12-07T17:27:14+01:00:* "these are my speculations and some relations can be seen from rhizoid gist on my github and other resourses where we have rhizome explained if any" (`tad q row --id 2026-12-07-162714-idea-koyaanisqatsi`)

*The author, 2026-12-07T18:21:18+01:00:* "and we havent touched browsers, virtual machines, reinventing the whole concept of operating system, where causes of it all the same, and shared state/memory needed no contract at the seam. and the same problems propagate into browsers ecosystems, showing that vm's and browsers not went around the cause they postponed it and then (many years already) pay of the debdt of not regarding the cause properly, a debdt in form of bigillion veb frameworks, libs, packages and so on, all the same, the same symptoms that propagated from os, where instead of curing the cause people multiplied layers with the same diseese" (`tad q row --id 2026-12-07-172118-idea-koyaanisqatsi`)

*The author, 2026-12-07T18:24:43+01:00:* "and in some systems like pl composition layers, some layers are natural (when cured with a transparent seam) and a lot of them a bloat diseese, where a layer is added on premise of simplification, abstraction, ease of use, and then in reality it turns out in a delayed debdt, the same bloat, and even more effort required to clean up the mess to bring the clarity than if it was regarded on the layers it occured instead of abstracting away, working around" (`tad q row --id 2026-12-07-172443-idea-koyaanisqatsi`)

*The author, 2026-12-07T18:47:55+01:00:* "and another point. all computing comes down to state and action, action alters state, state contains next action, and that basically what first turing complete theorised machine was. thats the bottom floors of all of this. and all these misscommunications and resulting bloats come from communication being opt in, instead of being default with ability to opt out, imagine if we had rhizome, a person would navigate needs in the states of rhizome, see a gap of his own need, see how it could be composed, but than have an option one click away to look up other people rhizomes and elastic/fuzzy search similar needs, and seing the graph of similar need from idea layer down to bites option to review it, see who else use it, see a pgp signature of the owner and others who use it, absorb it in his own rhizome, tweak a bit, perfect on the same idea and what bellongs to the scope of original author can be one click away served so the original author and other people could see it, and specific tweaks of this person have their own added reasons, needs and so on and form another branch in the graph that reuses shared base and adds what really differs, and again servable for others who may need it" (`tad q row --id 2026-12-07-174755-idea-koyaanisqatsi`)

<details><summary>The 145 sources, each with what was taken and the day it was read</summary>

- [Dependency Solving Is Still Hard, but We Are Getting Better at It](https://arxiv.org/abs/2011.07851) - Read 2026-12-07: dependency solving is NP-complete; SAT solvers spread, solvers shared across ecosystems mostly did not - partly hard in itself, cured by a declared model and a solver, not by knowledge.
- [Why Do Developers Use Trivial Packages? An Empirical Case Study on npm](https://rabeabdalkareem.github.io/files/4-Abdalkareem_FSE2017.pdf) - Read 2026-12-07: 16.8% of 231,092 npm packages are trivial; 10.9% of 38,807 applications depend on one directly; 57.9% of developers asked see no harm. Downloads that week (api.npmjs.org, 2026-11-30 to 12-06): is-number 240,334,323, left-pad 1,796,713, is-odd 1,709,924.
- [Generic Kernel Image (GKI) project](https://source.android.com/docs/core/architecture/kernel/generic-kernel-image) - Read 2026-12-07: before GKI up to 50% of device kernel code was out of tree, security backports prohibitively expensive, LTS fixes up to 18 months late; the cure was a stable module interface (KMI) and upstream-first - a contract at the seam, not a view.
- [AppStream specification](https://www.freedesktop.org/software/appstream/docs/) - Read 2026-12-07: metadata about components, the same across distros, used by GNOME Software, Discover, Flathub.
- [Arch Linux staff](https://archlinux.org/people/) - Observed 2026-12-07: 22 developers and 70 package maintainers (the lists may overlap).
- [Codebook: Discovering and Exploiting Relationships in Software Repositories](https://thomas-zimmermann.com/publications/files/begel-icse-2010.pdf) - Read 2026-12-07: one graph of people, code, work items, bugs; 1,000 engineers asked: who the engineers for a feature are 83%, an expert 67%, where another team's code lives 64%, who my change affects 57% - the need for a shared view of needs and responsibilities is real; no measured effect published.
- [Summary of the Berne Convention](https://www.wipo.int/treaties/en/ip/berne/summary_berne.html) - Read 2026-12-07: protection must not be conditional on any formality; at least 50 years after the author's death - code is all-rights-reserved the moment it is written, in 181 states.
- [Preventing the Collapse of Civilization](https://www.youtube.com/watch?v=ZSRHeXYDLko) - Read in summary 2026-12-07: knowledge is lost across generations when tools hide it; each generation forgets the layers below until none can keep them - the strongest support for the author's thesis, argued from history, not measured.
- [No Silver Bullet: Essence and Accident in Software Engineering](https://worrydream.com/refs/Brooks_1986_-_No_Silver_Bullet.pdf) - Read 2026-12-07: essential complexity cannot be removed, accidental can; with The Mythical Man-Month's conceptual integrity from one or a few minds - the design owned whole, the work beneath it divided.
- [cargo-crev](https://github.com/crev-dev/cargo-crev) - Read 2026-12-07: distributed code reviews published as signed proofs naming crate, version and digest, trusted through a web of trust.
- [The Cargo Book: Dependency Resolution](https://doc.rust-lang.org/cargo/reference/resolver.html) - Read 2026-12-07: duplicates arise across semver-incompatible versions and cause problems when types cross them; cargo tree -d exists to find them, for build time and binary size.
- [cargo-vet](https://mozilla.github.io/cargo-vet/) - Read 2026-12-07: audits shared by crate name and version, deltas included - trust bound to a name, not to content.
- [CC0 1.0 Universal: legal code](https://creativecommons.org/publicdomain/zero/1.0/legalcode.en) - Read 2026-12-07: waives rights to the maximum extent permitted, falls back to a permissive licence where a waiver fails, and waives no patent or trademark rights (4a).
- [No License](https://choosealicense.com/no-permission/) - Read 2026-12-07: without a licence, others have no permission to use, modify or share; GitHub's terms let them only view and fork.
- [Introducing the Google Chrome OS](https://webarchive.library.unt.edu/web/20130103212855/http://googleblog.blogspot.com/2009/07/introducing-google-chrome-os.html) - Read 2026-12-07: for application developers, the web is the platform - the browser made the OS, pitched as a platform, not as the cure of a named fault.
- [An Unsolvable Problem of Elementary Number Theory](https://doi.org/10.2307/2371045) - Read in summary 2026-12-07: the lambda calculus computes by reduction with no state; Turing 1937 showed it computes the same functions as his machines - the second, equivalent floor; Plotkin 1981 writes reduction itself as a transition system.
- [The Mirroring Hypothesis: Theory, Evidence, and Exceptions](https://dash.harvard.edu/entities/publication/73120379-10f0-6bd4-e053-0100007fdf3b) - Read 2026-12-07: 142 studies; mirroring common in firms, but open collaborative projects break it - shared visible artefacts and modular code coordinate people without an organisational tie: the interface does the coordinating.
- [How Do Committees Invent?](https://www.melconway.com/Home/Committees_Paper.html) - Read 2026-12-07: a system copies the communication structure of the organisation that made it; where people do not talk, the system has no interface either.
- [Opting In to Transparent Telemetry](https://research.swtch.com/telemetry-opt-in) - Read 2026-12-07: Go's telemetry first proposed opt-out, changed to opt-in after pushback (happy with 10%, thrilled with 20%); shipped opt-in in Go 1.23 - an opt-out of collection draws backlash.
- [CVE-2002-0059: zlib double free](https://nvd.nist.gov/vuln/detail/CVE-2002-0059) - Read 2026-12-07: advisories had to chase packages carrying their own zlib or linking it statically (rsync, rrdtool); no final count of the copies was ever published.
- [DEP-3: Patch Tagging Guidelines](https://dep-team.pages.debian.net/deps/dep3/) - Read 2026-12-07: the Forwarded field is optional - with it optional, 9% of Debian's patches are marked forwarded and 64% not.
- [Debian Derivatives Census](https://wiki.debian.org/Derivatives/Census) - Read 2026-12-07: at least 91 active derivatives (2019); the census is now inactive, today's count not known yet.
- [security-tracker data/embedded-code-copies](https://salsa.debian.org/security-tracker-team/security-tracker/-/raw/master/data/embedded-code-copies) - Counted 2026-12-07: 3,985 lines, about 720 source libraries, about 2,049 embedding entries; zlib alone 43; its header: copies are bad for fixing security flaws, the fix must go to many source packages - a list kept by hand.
- [Debate/initsystem/systemd](https://wiki.debian.org/Debate/initsystem/systemd) - Read 2026-12-07: over 1,000 unit files in Fedora, shareable unchanged across distros - the case where a declared contract removed N-way duplication.
- [Debian New Members statistics](https://nm.debian.org/public/stats/) - Observed 2026-12-07: 1,000 uploading Debian Developers, 46 non-uploading, 220 Debian Maintainers.
- [Debian Policy Manual](https://www.debian.org/doc/debian-policy/) - Read 2026-12-07: the contract every package meets - FHS (ch. 9), maintainer scripts (ch. 6), embedded code copies (4.13): use the system's copy; written, versioned, at the cost of bending each upstream.
- [popularity-contest default.conf](https://sources.debian.org/src/popularity-contest/1.79/default.conf) - Read 2026-12-07: if PARTICIPATE is missing the default is no - Debian's usage reporting is opt-in; bookworm peaked near 16k submissions (LWN).
- [Ultimate Debian Database](https://wiki.debian.org/UltimateDebianDatabase) - Read 2026-12-07: packages, bugs, uploads, popcon in one public PostgreSQL to ask by SQL - a distro that answers, for those who know to ask.
- [UDD patches by forwarding status](https://udd.debian.org/patches.cgi) - Counted 2026-12-07 on sid: 72,279 patches in 21,933 packages; Forwarded no 46,080 (64%), not-needed 18,241 (25%), yes 6,383 (9%) - the distro whose whole source is one view mostly does not send its patches back.
- [UpstreamGuide](https://wiki.debian.org/UpstreamGuide) - Read 2026-12-07: a distro's prose for upstream developers - how to be easy to package; prose, not a contract a tool checks.
- [Open Source Insights (deps.dev)](https://deps.dev) - Read 2026-12-07: dependents and advisories by package and version across ecosystems - the graph of who uses what, by name, bytes and ideas not joined.
- [Forking is not free: the hidden costs](https://nickdesaulniers.github.io/blog/2023/02/01/forking-is-not-free-the-hidden-costs) - Read 2026-12-07: a carried patch costs at every rebase - lost expertise, downstream changes times upstream changes times conflict; a model, not data.
- [How to make your downstream users happy](https://drewdevault.com/2021/02/09/How-to-make-your-downstreams-happy.html) - Read 2026-12-07: the same advice from an upstream's side - again prose.
- [Developers: Let distros do their job](https://drewdevault.com/2021/09/27/Let-distros-do-their-job.html) - Read 2026-12-07: upstream ships a tarball, a standard build and release notes; the distro integrates; language managers go around it (with 'Developers shouldn't distribute their own software', 2019).
- [The Humble Programmer (EWD340)](https://www.cs.utexas.edu/~EWD/transcriptions/EWD03xx/EWD340.html) - Read 2026-12-07: the purpose of abstraction is not to be vague but to make a new level where one can be absolutely precise.
- [Digging into DistroWatch](https://www.linux-magazine.com/Issues/2024/280/Digging-into-DistroWatch) - Read 2026-12-07: 958 distributions listed, 274 active, 47 dormant, 637 discontinued; 323 active in 2011, 285 in 2014 - the active count falling.
- [What is a container?](https://www.docker.com/resources/what-container/) - Read 2026-12-07: a container packages code and all its dependencies so it runs reliably from one environment to another - environment drift named as the cause, the whole userland bundled as the answer.
- [The Purely Functional Software Deployment Model](https://edolstra.github.io/pubs/phd-thesis.pdf) - read 2026-12-03 (chapter 2 passages): builds store paths to dependencies inside the output ('retained dependencies'); Nix finds them by scanning for the hash part of store paths, since file formats are not known in general; builders run with an emptied environment.
- [Side-by-side execution in the .NET Framework](https://msdn.microsoft.com/en-us/library/8477k21c) - Read 2026-12-07: before the CLR, type information in a DLL was bound only to a file name, so applications could not tell incompatible versions apart (DLL hell); strong names bind it to a version - a contract on identity; the pain moved to developers (Hanselman, DLL Hell Redux).
- [Problems of the NixOS module system](https://dream2nix.dev/development-roundups/2022-april-problems-of-nixos-module-system/) - Read 2026-12-07: errors found only at evaluation, poor messages, combinations no test matrix covers - the cost of options as one tree.
- [Electron documentation](https://electronjs.org/docs/latest) - Read 2026-12-07: one JavaScript codebase for Windows, macOS and Linux with no native experience; apps always bundle and ship the exact Electron they were built with - one runtime copy per app.
- [electron/electron issue #2003: app size](https://github.com/electron/electron/issues/2003) - Read 2026-12-07: a hello-world Electron installer about 48-66 MB on Linux and Windows, 117 MB on macOS - each app carries its own Chromium.
- [The Elm Architecture](https://guide.elm-lang.org/architecture/) - Read 2026-12-07: update takes a message and the model and gives the next model - interfaces built directly on state and action (Redux the same as a reducer).
- [Fedora Packaging Guidelines: bundling and duplication of system libraries](https://docs.fedoraproject.org/en-US/packaging-guidelines/#bundling) - Read 2026-12-07: bundling forbidden about 2006-2009, allowed since FESCo #1483 (2015) when declared as Provides: bundled(...) - declared by the packager, not observed.
- [Fedora devel: systemd unit files upstream (2010)](https://lists.fedoraproject.org/pipermail/devel/2010-July/139004.html) - Read 2026-12-07: upstream init scripts usually had a different implementation per distribution; generic unit files split from Fedora's and other distros asked to send theirs.
- [Flatpak - a security nightmare](https://flatkill.org/) - Read 2026-12-07: Flathub apps shipped git 2.9.3 still open to CVE-2018-11235; runtime fixes months behind distros; filesystem=host empties the sandbox.
- [Introduction to Flatpak](https://docs.flatpak.org/en/latest/introduction.html) - Read 2026-12-07: the stated reason - each distribution has its own package managers and formats, incompatible with each other.
- [Event Sourcing](https://martinfowler.com/eaaDev/EventSourcing.html) - Read 2026-12-07: the actions are stored and the state is a fold over them.
- [os-release](https://www.freedesktop.org/software/systemd/man/latest/os-release.html) - Read 2026-12-07: a small declared file every distro fills - thin contracts that ask little spread (with XDG base dirs, Desktop Entry).
- [Copyleft: Pragmatic Idealism](https://www.gnu.org/philosophy/pragmatic.html) - Read 2026-12-07: since proprietary developers use copyright to stop sharing, cooperators use copyright to give each other an advantage - copyleft as copyright turned around.
- [The Rise of Worse is Better](https://www.dreamsongs.com/WorseIsBetter.html) - Read 2026-12-07 (from memory of the essay, page named): simplicity of implementation over correctness and consistency spreads faster - the layer that works around wins first and its debt is paid later.
- [CyberInsecurity: The Cost of Monopoly](https://www.schneier.com/essays/archives/2003/09/cyberinsecurity_the.html) - Read in summary 2026-12-07: one dominant system is one failure mode for all - the case for diversity.
- [USE flag](https://wiki.gentoo.org/wiki/USE_flag) - Read 2026-12-07: options decided at build; the official binary host (Dec 2023) covers default flags only - combinations do not scale.
- [German Copyright Act (UrhG), English](https://www.gesetze-im-internet.de/englisch_urhg/) - Read 2026-12-07: copyright cannot be transferred while the author lives (section 29), so a public-domain waiver is doubtful there and moral rights stay.
- [git-rhizoid design log (concepts and decisions)](https://git-rhizoid.github.io/) - Read 2026-12-07 from its base: a cutting is an owned fork; the tracking branch only fast-forwards, our changes are topics on a patch branch; assemble merges a named list of topics onto a fresh base with rerere and tags it; a topic upstream rejected stays carried, naming its upstream item; the patch branch against the tracking branch is a clean patch upstream can take without knowing rhizoid; an integration cutting carries its topics onto each new release by itself.
- [The Full-Source Bootstrap: Building from source all the way down](https://guix.gnu.org/en/blog/2023/the-full-source-bootstrap-building-from-source-all-the-way-down/) - Read 2026-12-07: the whole distribution built from a seed of a few hundred bytes - trust and reproducibility as properties of the whole graph.
- [Sequential Abstract State Machines Capture Sequential Algorithms](https://web.eecs.umich.edu/~gurevich/Opera/141.pdf) - Read 2026-12-07: from three postulates, every sequential algorithm at any level of abstraction is an abstract state machine - each layer a state machine at its own level, refining the one above.
- [The Rise and Decline of an Open Collaboration System](https://meta.wikimedia.org/wiki/Research:The_Rise_and_Decline) - Read 2026-12-07: good-faith newcomers did not change, but their edits were rejected more often and that predicts the fall in retention - when work accumulates by default, the gate moves to reverting after the fact.
- [The Use of Knowledge in Society (Econlib edition)](https://www.econlib.org/library/Essays/hykKnw.html) - read 2026-12-02: The knowledge a society needs exists only dispersed among individuals, much of it of particular time and place; prices pass on just what each needs, as in the tin example.
- [The problem of distributing applications](https://raphaelhertzog.com/2014/09/04/the-problem-of-distributing-applications/) - Read 2026-12-07: Torvalds at DebConf14 - one cannot build one binary 'for Linux', only one per distro release, since glibc and distros break ABI (Subsurface); the exact words only in the video.
- [A Universal Modular ACTOR Formalism for Artificial Intelligence](https://www.ijcai.org/Proceedings/73/Papers/027B.pdf) - Read 2026-12-07: a message is an action; an actor's reply includes the behaviour it takes for the next message - state holding the next action, and who sends what to whom made explicit.
- [Hoogle](https://hoogle.haskell.org) - Read 2026-12-07: search by type signature - a need stated formally and searched, inside one language.
- [Hyrum's Law](https://www.hyrumslaw.com/) - read 2026-12-02: with a sufficient number of users of an interface, all observable behaviours of the system will be depended on by somebody, whatever the contract promises - an implicit interface that constrains change. Read again 2026-12-07 (there-is-no-one-offs): so a behaviour meant to be temporary gains dependents too.
- [Launching Interop 2026](https://hacks.mozilla.org/2026/02/launching-interop-2026/) - Read 2026-12-07: Interop 2025 went from 29% to 97% passing in all browsers, each engine 98-99% - the platform seam's contract measured and kept.
- [Beyond Dependencies: The Role of Copy-Based Reuse in Open Source](https://arxiv.org/abs/2409.04830) - Read 2026-12-07: copying code is common, for several motives; developers said they would use a package manager for copied code if one were offered - vendoring partly works around a missing tool or contract.
- [Advantages and Disadvantages of a Monolithic Codebase](https://research.google/pubs/advantages-and-disadvantages-of-a-monolithic-codebase/) - Read in summary 2026-12-07: visibility of all code is engineers' main reason to prefer the monorepo; they read outside their area often; good tools may matter as much as the shape.
- [JEP 261: Module System](https://openjdk.org/jeps/261) - Read 2026-12-07: Java 9's module system for reliable configuration (declared dependences) and strong encapsulation (exports) - a contract made at the classpath seam 22 years after the platform; JSR 376 names the brittle, error-prone class-path.
- [Log4Shell: the hidden copies of log4j in Maven Central](https://jfrog.com/?p=87311) - Read 2026-12-07: about 65% of log4j copies in Maven Central were classes copied into other JARs, about 30% of those missing from the dependency list - the bundled-zlib problem one layer up.
- [Will My Patch Make It? And How Fast?](https://www.turingmachine.org/assets/pdfs/papers/dmg2013_msrPatch.pdf) - Read 2026-12-07: about 33% of patches sent to the kernel reach a release, in 3-6 months; acceptance predicted by the sender's experience and the patch's maturity; review time grows with the number of subsystems touched - crossing layers is slower even with a shared map.
- [Do Defaults Save Lives?](https://journalofethics.ama-assn.org/article/does-how-we-ask-organs-determine-whether-people-decide-donate/2005-09) - Read in summary 2026-12-07 (AMA Journal of Ethics): consent 42% under opt-in against 82% under opt-out in the online experiment; actual donations rose much less than consent - a default moves what is said and sent more than what lands.
- [Beyond the Black Box: Open Implementation](https://doi.org/10.1109/52.476287) - Read 2026-12-07 (from summaries): black-box abstraction hides choices clients need to control; a module should offer a second, meta-level interface for them - the decisions that matter made part of the contract.
- [Do Developers Update Their Library Dependencies?](https://arxiv.org/abs/1709.04621) - Read 2026-12-07: 81.5% of 4,600 projects kept outdated dependencies; 69% of developers asked did not know they had vulnerable ones - ignorance from no signal at the dependency boundary.
- [Time, Clocks, and the Ordering of Events in a Distributed System](https://lamport.azurewebsites.net/pubs/time-clocks.pdf) - from the known record: across machines there is only happened-before, no global order
- [Computation and State Machines](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Computation-and-State-Machines.pdf) - Read 2026-12-07: programming languages all describe state machines, which ordinary mathematics can handle; in TLA+ a behaviour is a sequence of states and an action a relation between one state and the next.
- [How one developer just broke Node, Babel and thousands of projects (left-pad)](https://www.infoq.com/news/2016/03/npm) - Read 2026-12-07: an 11-line package unpublished on 22 March 2016 broke thousands of dependents, Babel and React Native among them; restored the next day.
- [Programs, Life Cycles, and Laws of Software Evolution](https://doi.org/10.1109/PROC.1980.11805) - Read 2026-12-07 (from summaries): complexity grows unless work is done to reduce it - mess is the default with or without specialists; the question is who pays the upkeep.
- [Linux MAINTAINERS (torvalds/master)](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/tree/MAINTAINERS) - Counted 2026-12-07: 31,011 lines, 2,116 maintainer addresses; Maintained 2,285, Supported 822, Orphan 145, Odd Fixes 105 - a shared map of who owns what.
- [Linux Standard Base](https://en.wikipedia.org/wiki/Linux_Standard_Base) - Read 2026-12-07: certified binary compatibility around RPM; Debian dropped it 2015 (LWN 658809), last release 2015, called abandoned 2023 - a thick contract nobody shipped against dies.
- [Development statistics for 7.2](https://lwn.net/Articles/1088776/) - Read 2026-12-07: 613 first-time contributors of 2,652 developers (335 in 6.12, 530 in 7.1); Corbet names LLMs as letting new people write kernel patches - the jump came without a new shared view.
- [APT Rust requirement raises questions](https://lwn.net/Articles/1046841/) - Read 2026-12-07: Debian 13 notes its infrastructure cannot rebuild packages that link statically, so Go and Rust get limited security support; sqv pulls more than 40 crates; Static-Built-Using proposed 2022, not adopted.
- [Debian discusses vendoring - again](https://lwn.net/Articles/842580) - Read 2026-12-07: the same fight on Debian's side; the Rust team turns each crate into a package (debcargo), vendoring a last resort.
- [Fedora's tempest in a teacup (CC0 for code)](https://lwn.net/Articles/902410) - Read 2026-12-07: Fedora allows CC0 for content, not code, because it does not waive patents; MIT-0 or 0BSD suggested instead.
- [Vendoring Go packages by default in Fedora](https://lwn.net/Articles/1005655) - Read 2026-12-07: the Go SIG asked relief from one package per module; F43 'Golang packages vendored by default' - a distro giving up its contract to a language's.
- [SPDX identifiers in the kernel](https://lwn.net/Articles/739183/) - Read 2026-12-07: SPDX tags added to over 12,000 files; removing licence boilerplate a long-term goal, done from 2019 in reviewed batches (Gleixner) at about 11-15 lines a file. Counted on Linux 7.3 the same day: 80,514 of 96,080 files (84%) carry an SPDX line; 1,059 still hold the old text.
- [Packaging Rust for Fedora](https://lwn.net/Articles/912202) - Read 2026-12-07: Fedora kept one package per crate - the cost of holding the contract against a language's own manager.
- [The Power of Suggestion: Inertia in 401(k) Participation and Savings Behavior](https://www.nber.org/papers/w7682) - Read 2026-12-07: participation is significantly higher under automatic enrolment, and people keep the default rate - a default sets how much is done, not only whether.
- [In Search of Socio-Technical Congruence: A Large-Scale Longitudinal Study](https://arxiv.org/abs/2105.08198) - Read 2026-12-07: in 25 open projects, coordination matching technical dependencies is not related to bugs or churn in any time window - the benefit of awareness alone is contested (against Cataldo and Herbsleb's findings in firms).
- [Flexible and Optimal Dependency Management via Max-SMT (MaxNPM)](https://arxiv.org/abs/2203.13737) - Read 2026-12-07: npm's greedy resolver duplicates dependencies when not strictly necessary; an optimal solver chose fewer dependencies in 21% of cases.
- [An Empirical Study of Build Maintenance Effort](https://rebels.cs.uwaterloo.ca/papers/icse2011src_mcintosh.pdf) - Read 2026-12-07: build upkeep adds up to 27% overhead on source changes and 44% on test changes; projects with dedicated build experts cut it to 22% and 24% - specialising a layer reduced the harm.
- [Clean Code, Horrible Performance](https://www.computerenhance.com/p/clean-code-horrible-performance) - Read 2026-12-07: textbook polymorphism ran about 10-20x slower than a switch or table on the same problem; with the debate with Robert Martin, the ask is awareness - a working model of one layer down - not mastery of all.
- [The Thirty-Million-Line Problem](https://caseymuratori.com/blog_0031) - Read 2026-12-07: a simple program stands on about 30 million lines of OS and driver code; his cure is a standard hardware interface - a contract at a lower layer, not universal knowledge.
- [The Influence of Organizational Structure on Software Quality](https://www.cs.umd.edu/users/basili/publications/proceedings/P125.pdf) - Read 2026-12-07: on Windows Vista, organisational metrics (ownership, engineers touching a binary, their distance) predicted failure better than code metrics: quality falls where ownership is diluted across a seam.
- [Nix configuration: trusted-public-keys and substituters](https://nixos.org/manual/nix/stable/command-ref/conf-file.html#conf-trusted-public-keys) - Read 2026-12-07: any store path signed by a trusted key is served from a substituter - bytes shared by hash under trust, the binary cache.
- [NixOS: A Purely Functional Linux Distribution](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/C1ACBA2A51D2E5466820F5B5086EA2CE/S0956796810000195a.pdf) - Read 2026-12-07: the module system as separation of concerns and extensibility - the whole OS as one option tree.
- [Details about the event-stream incident](https://blog.npmjs.org/post/180565383195/details-about-the-event-stream-incident) - Read 2026-12-07: a package of about 2 million weekly downloads handed to a stranger, who added flatmap-stream to steal Copay wallet keys.
- [Breaking Bad? Semantic Versioning and Impact of Breaking Changes in Maven Central](https://arxiv.org/abs/2110.07889) - Read 2026-12-07: 83.4% of upgrades comply with semver; non-major breaking releases fell from 67.7% (2005) to 16% (2018) - a declared contract with tools that check it measurably changed behaviour.
- [OSI license-review: Free Public License renamed Zero-Clause BSD](https://lists.opensource.org/pipermail/license-review_lists.opensource.org/2018-November/003830.html) - Read 2026-12-07: 0BSD - a grant with no conditions, not even keeping the notice; it waives nothing, so it does not depend on a waiver being valid; no patent grant; used in toybox since 2013.
- [osquery README and latest release metadata](https://raw.githubusercontent.com/osquery/osquery/master/README.md) - read 2026-12-02: exposes an operating system as a high-performance relational database queried in SQL; tables via plugin API; release 5.24.1 of 2026-10-29 has Linux aarch64 builds.
- [A Philosophy of Software Design](https://web.stanford.edu/~ouster/cgi-bin/book.php) - Read 2026-12-07 (from summaries): deep modules - a simple interface over much function - against shallow ones whose interface costs nearly what it hides.
- [On the Criteria To Be Used in Decomposing Systems into Modules](https://dl.acm.org/doi/10.1145/361598.361623) - Read 2026-12-07: each module hides one decision likely to change, behind an exactly specified interface - abstraction as a contract with something hidden behind it, never hiding without the specification.
- [PEP 668: Marking Python base environments as externally managed](https://peps.python.org/pep-0668/) - Read 2026-12-07: the distro declares its environment its own and pip refuses to write into it - a mess between language and OS ended by a declared boundary, not by teaching developers.
- [License Incompatibilities in Software Ecosystems](https://arxiv.org/abs/2203.01634) - Read 2026-12-07: direct licence incompatibilities per registry: Cargo 2.3%, npm 5.2%, Maven 9.1%, PyPI 20.8% - a licence travels with the code; carrying it changes nothing.
- [Plan 9 from Bell Labs](https://9p.io/sys/doc/9.html) - Read 2026-12-07: everything a file over 9P, per-process namespaces - one coherent design; stopped by no ecosystem of applications or drivers.
- [The Biggest Myths](https://0pointer.net/blog/projects/the-biggest-myths.html) - Read 2026-12-07: systemd as a common plumbing layer that removes needless differences between distros; the backlash: Debian's init votes (2014, 2019), the Devuan fork.
- [Why Google Stores Billions of Lines of Code in a Single Repository](https://research.google/pubs/pub45424/) - Read 2026-12-07: one repository anyone in the company reads - 2 billion lines, 9 million files, about 40,000 commits a workday (Jan 2015); large changes split per owner by Rosie, some bulk-approved by global approvers (SWE at Google ch. 22) - flow back by default under one owner, one licence, one test system.
- [Project Oberon (New Edition 2013) index](https://people.inf.ethz.ch/wirth/ProjectOberon/index.html) - read 2026-12-02: index of book PDFs, module sources and RISC5 Verilog files; no descriptive text on the page.
- [Software disenchantment](https://tonsky.me/blog/disenchantment/) - Read 2026-12-07: Windows 95 30 MB, Windows 10 4 GB; an Android with no apps nearly 6 GB; a keyboard app 150 MB - growth paid by users, invisible to the maker.
- [Repology API](https://repology.org/api) - read 2026-12-02: /api/v1/project and /projects return per-package repo, srcname, binname, version, status, licenses, maintainers; one request per second; bulk users should use the database dump; stability not guaranteed.
- [RFC 9413: Maintaining Robust Protocols](https://www.rfc-editor.org/rfc/rfc9413) - Read 2026-12-07: being liberal in what you accept lets bugs harden into a de facto specification; strict checking and active upkeep instead - tolerance where a contract should be is a cause of mess.
- [Rhizome: what software could be, if we fixed the thing we got wrong in 1965 (gist, Rhizome-1.md)](https://gist.github.com/grenudi/82dfa243bab78516bee4424096516c94) - Read 2026-12-07 (80 KB, updated 2026-08-01): the same symptoms counted (a private browser engine per app, 80% of it redundant by arithmetic; node_modules per project; Rust build folders; a gigabyte base image per service) and their cause - things identified by name, versions too coarse, boundaries as walls, isolation the default; duplication consciously adopted as the lesser evil after DLL hell. The cure: identity by a fingerprint of structure and everything beneath (Merkle, alpha-equivalence), the closure instead of the package, grafting, changing as diverging, no version numbers; replace a guess with a calculation - what a program needs computed by following actual use, not a declared list. Every piece already exists (Unison, monorepos, josh, Kconfig, rustdoc JSON). It says nothing of licences, DHT or torrents.
- [Rhizome: manifesto, roadmap and data (rhizome-oco/rhizome, origin/main bfb1da4)](https://github.com/rhizome-oco/rhizome) - read 2026-12-02: software identified by a fingerprint of its structure and everything beneath it; the graph is the source of truth and text a rendering; no files, views instead; values in the graph instead of configuration; one move: replace a guess with a calculation. Status: idea whole and planned (Hypha, 8 phases), nothing built.
- [Convergent Contemporary Software Peer Review Practices](https://www.microsoft.com/research/publication/convergent-software-peer-review-practices/) - Read 2026-12-07: a median of two reviewers per change across firms and open projects, two about optimal - the bottleneck is reviewers' attention.
- [End-to-End Arguments in System Design](https://web.mit.edu/Saltzer/www/publications/endtoend/endtoend.pdf) - Read 2026-12-07 (from memory of the paper, page named): a function can be completely and correctly implemented only with the knowledge at the ends; putting it in a lower layer is justified only as a performance help - where a function belongs is decided by who has the knowledge to cure it.
- [Polyfill supply chain attack hits 100K+ sites](https://sansec.io/research/polyfill-supply-chain-attack) - Read 2026-12-07: the polyfill.io domain, sold in February 2024, injected malicious code into over 100,000 sites by June 2024 - a workaround for platform lag that outlived the lag.
- [Implementing Fault-Tolerant Services Using the State Machine Approach: A Tutorial](https://dl.acm.org/doi/10.1145/98163.98167) - Read 2026-12-07: a deterministic state machine fed the same commands in the same order reaches the same state - the engineering use of state and action.
- [NixOS options search (nixos-unstable)](https://search.nixos.org/options) - Observed 2026-12-07 from its search backend (index latest-53-nixos-unstable): 26,194 options; 25.11 added 1,778 and removed 807 - with RFC 42 (one typed settings per program) because one option per setting grows without end.
- [Programmers' Build Errors: A Case Study (at Google)](https://research.google/pubs/programmers-build-errors-a-case-study-at-google/) - Read 2026-12-07: dependency errors were the leading cause of build failures (about 53% C++, 65% Java), mostly a use the BUILD file did not declare - visible only because Bazel enforces the declaration.
- [A Study of Security Vulnerabilities on Docker Hub](https://blog.acolyer.org/2017/04/03/a-study-of-security-vulnerabilities-on-docker-hub/) - Read in summary 2026-12-07: 356,218 community and 3,802 official images (2016); median :latest image 153 (community) and 76 (official) vulnerabilities; children inherit 80+ from parents.
- [Sigstore documentation](https://docs.sigstore.dev) - Read 2026-12-07: cosign signs digests and Rekor keeps a transparency log - trust bound to content identity, at the size of an artifact.
- [Site Isolation: Process Separation for Web Sites within the Browser](https://usenix.org/conference/usenixsecurity19/presentation/reis) - Read 2026-12-07: one site per renderer process, at 9-13% memory and under 2.25% load latency - the OS's process boundary made the contract between sites.
- [CVE-2019-13050: SKS keyserver certificate poisoning](https://access.redhat.com/articles/4264021) - Read 2026-12-07: anyone could append signatures to a key and nothing could be removed, so keys were flooded; the PGP web of trust declined and keys.openpgp.org replaced SKS - append-only sharing with no gate was poisoned.
- [The Wealth of Nations, Book V ch. 1 part III](https://www.econlib.org/library/Smith/smWN.html) - Read 2026-12-07: division of labour is the source of productivity (Book I), and its own cost - a man on a few simple operations becomes 'as stupid and ignorant as it is possible'; the remedy he gives is general education beside the division, not its end.
- [npm registry (glossary)](https://socket.dev/glossary/npm-registry.md) - Read 2026-12-07: about 4.33 million installable package names on 2026-10-30 (93.8% of 4,618,847 names live in a sample); npm publishes no official total.
- [SourceHut Terms of Service](https://man.sr.ht/terms.md) - Read 2026-11-19 by linux-phone-oco (giving-back-by-distro): LLM-written content forbidden since 2026-09-10 - a project's terms, not a licence, closed sxmo's list to our patches.
- [The Law of Leaky Abstractions](https://www.joelonsoftware.com/2002/11/11/the-law-of-leaky-abstractions/) - read 2026-12-03: 'All non-trivial abstractions, to some degree, are leaky'; TCP, virtual memory, SQL and NFS each show the layer below when it fails or slows.
- [SQLite Copyright](https://www.sqlite.org/copyright.html) - Read 2026-12-07: SQLite is in the public domain and needs no licence; for jurisdictions that do not recognise the public domain, a Warranty of Title is sold - certainty as a paid extra beside the code.
- [Winding down my Debian involvement](https://michael.stapelberg.ch/posts/2019-03-10-debian-winding-down/) - Read 2026-12-07: slow uploads, many parallel ways to do one thing in the build stack, change too hard - a maintainer worn out by the organising.
- [Social Barriers Faced by Newcomers Placing Their First Contribution in Open Source Software Projects](https://users.ime.usp.br/~gerosa/papers/CSCW_2015.pdf) - Read 2026-12-07: 58 barriers in 6 categories, 45 technical (orientation, where to start, docs, code, environment) and 13 social (reception) - a shared view answers many of the 45, not the reception.
- [The Java Platform (white paper)](https://sunsite.icm.edu.pl/pub/java/javasoft-docs/papers/JavaPlatform.pdf) - Read 2026-12-07: software must be compiled separately for each platform; the Java platform is designed for Write Once, Run Anywhere - OS fragmentation named as the cause, portable bytecode the contract.
- [The Software Heritage License Dataset (2022 Edition)](https://arxiv.org/abs/2308.11258) - Read 2026-12-07: an archive of all public code keeps every licence file as data with its detected SPDX id and origin - in a content-addressed whole, a licence is metadata beside the content, enforced nowhere.
- [WE DO NOT BREAK USERSPACE (LKML)](https://lkml.org/lkml/2012/12/23/75) - Read 2026-12-07: the kernel's ABI promise - the one stable contract in Linux.
- [On Computable Numbers, with an Application to the Entscheidungsproblem](https://www.cs.virginia.edu/~robins/Turing_Paper_1936.pdf) - Read 2026-12-07: a configuration is the machine's state and the scanned symbol; the table maps it to an action and the next state - in the 1936 machine the table holds the next action; state holding it is true of the universal machine, the table on the tape.
- [Creating an author and license](https://www.unison-lang.org/docs/tooling/author-license) - Read 2026-12-07: in a language that addresses definitions by the hash of their content, a licence is one term at a project's root, beside the definitions as data, not inside each.
- [Unison: pull](https://www.unison-lang.org/docs/ucm-commands/pull/) - Read 2026-12-07: a definition pulled by hash brings its dependencies; a branch shares every unchanged hash - absorb and branch joined, inside one language; Share projects private by default.
- [Universal Blue](https://universal-blue.org/) - Read 2026-12-07: Bluefin, Bazzite as OCI images layered on one Fedora Atomic base with bootc - a taste as a thin layer over one backend.
- [Is curl|bash insecure?](https://sandstorm.io/news/2015-09-24-is-curl-bash-insecure-pgp-verified-install) - Read 2026-12-07: over HTTPS about as trustworthy as npm; the non-security objections granted (no record of what ran, no clean removal); Sandstorm still moved to a PGP-verified install; a server can detect the pipe and serve another script (ShellDetect).
- [I Depended on You and You Broke Me: An Empirical Study of Manifesting Breaking Changes in Client Packages](https://arxiv.org/abs/2301.04563) - Read 2026-12-07: 44% of breaking changes that hit clients came in minor or patch releases - semver as a promise nobody checks at npm's package seam.
- [STEPS Toward the Reinvention of Programming, final report](https://www.vpri.org/pdf/tr2012001_steps.pdf) - Read 2026-12-07: a personal computing system from OS to applications in about 20,000 lines through a language per domain; parts reached (Nile, Frank), never an everyday system - the remedy is better languages per layer, not everyone knowing everything.
- [HTML Design Principles](https://www.w3.org/TR/html-design-principles/) - Read 2026-12-07: Support Existing Content (first proposed as Don't Break The Web) - the web platform's back-compat promise, kept to the point of renaming flatten to flat (SmooshGate).
- [WASI 0.2 Launched](https://bytecodealliance.org/articles/WASI-0.2) - Read 2026-12-07: WASI 0.2 (January 2024) built on the Component Model with interfaces in WIT and capabilities - the first layer to start with a typed contract at its own seam; not yet proven at scale (The New Stack 2025: no Docker moment). Hykes 2019: had WASM+WASI existed in 2008, Docker would not have been needed.
- [Web Almanac 2024: JavaScript](https://almanac.httparchive.org/en/2024/javascript) - Read 2026-12-07: median JavaScript per mobile page 359 KB (2019) to 558 KB (2024), +55%; 44% of mobile JS bytes unused; core-js on 41% of pages; 67% ship legacy JavaScript, unchanged since 2022.
- [A Plea for Lean Software](https://doi.org/10.1109/2.348001) - Read 2026-12-07 (from summaries): software expands to fill memory and slows faster than hardware speeds up (Wirth's law); the cause he names is features without discipline and no cost signal from cheap hardware.
- [backdoor in upstream xz/liblzma (oss-security)](https://www.openwall.com/lists/oss-security/2024/03/29/4) - Read 2026-12-07: it came in through a distro-specific patch (sshd linked to libsystemd on Debian and Fedora); Arch's unpatched sshd was not open - diversity cut both ways.
- [An Empirical Study on Configuration Errors in Commercial and Open Source Systems](https://dl.acm.org/doi/10.1145/2043556.2043572) - Read 2026-12-07: 546 real misconfigurations; 12.2-29.7% of parameter mistakes from inconsistent values across parameters; misconfiguration a dominant cause of failure.
- [Small World with High Risks: A Study of Security Threats in the npm Ecosystem](https://arxiv.org/abs/1902.09217) - Read 2026-12-07: an average npm package implicitly trusts 79 packages and 39 maintainers; up to 40% depend on code with a known vulnerability; about 140 of 150,000+ maintainers could halve the risk.

</details>

