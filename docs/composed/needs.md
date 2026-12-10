# What a script needs

**The question.** Most of a machine's setup is done by scripts, yet a script cannot say 'I need these programs, this user, this folder' and have that made true: the shell is not at home in the distribution it runs on. The same holds for Rust scripts, whose tools only fetch Rust libraries. Would it make sense to let cargo, Rust's package tool, manage the whole system's packages, and has anyone done it?

**The answer.** No to cargo as the system's package manager: it would be a second owner of what is installed, unknown to the distribution, and nobody has done it. We read 136 tools and found that the ones that make a script feel at home (Nix, Guix, pkgx) all do it by keeping their own store beside the distribution. Instead, a program of ours says once, in Rust, what it needs, and each need goes to whoever already owns that fact: programs and libraries to the distribution's package manager, users, folders and services to systemd. A check asks those owners what is missing before the program runs.

**What comes next.** First, argenv - our Rust library that describes what a program is given - learns to describe what a program needs, with a test that fails until a missing need is reported before the program runs; this is proposed to argenv's owner. Then a proposal that a machine's setup is made of systemd units that check before acting, not scripts. Then a measure of how many of our needs Arch can resolve from a command or library name to one package.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q needs`, 2026-12-10) - 136 tools in 6 groups, 45 sources each read on the day it names. It grew out of [a Lisp for one](lisp.md).*

## 1. Who makes a need true

A script or a program says "I need command X, library Y, user Z, this service running". Something must make that true. The whole field falls into six groups by *who* does it - and that decides whether the machine ends up with one owner of each fact, or two.

```mermaid
flowchart LR
    need(["a script or program:<br/>I need X"])
    need --> own_store["Its own store<br/>44 tools<br/><i>learn</i>"]
    need --> distro_manager["Drives the distro's manager<br/>43 tools<br/><i>learn</i>"]
    need --> distro_package["Becomes a distro package<br/>14 tools<br/><i>adopt</i>"]
    need --> container_or_image["A container or an image<br/>16 tools<br/><i>learn</i>"]
    need --> checks_only["Only checks<br/>14 tools<br/><i>adopt</i>"]
    need --> reads_only["Only reads<br/>5 tools<br/><i>adopt</i>"]
    own_store -. "a second owner of programs" .- distro[("the distro's<br/>package database")]
    distro_manager --> distro
    distro_package --> distro
    checks_only -. asks .-> distro
    reads_only -. asks .-> distro
    classDef adopt fill:#dcfce7,stroke:#15803d,color:#111827
    classDef learn fill:#dbeafe,stroke:#1d4ed8,color:#111827
    classDef leave fill:#f3f4f6,stroke:#6b7280,color:#111827
    class checks_only,distro_package,reads_only adopt
    class container_or_image,distro_manager,own_store learn
```

*What to see: only the ways that end in the distro's own database keep one owner of "is X installed". A store of its own makes a script feel at home - by making a second owner.*

### 1. Its own store (44)

*the tool installs from a store or collection of its own, beside the distro.* **Ruled: learn.** Nix, Guix, pkgx, conda, Homebrew, Spack: the only ways a script is really at home today, because the store owns its programs - but as a second owner of programs beside the distro's (two answers to 'is X installed'); Nix is on the lab machine for one-off tools, never as the owner of the system

| Tool | Written in | For | Maturity | Seen | What it declares, and where it breaks | Stance |
|---|---|---|---|---|---|---|
| [Bazel/Buck2 toolchains and modules](https://github.com/bazelbuild/bazel) | Java / Rust (Starlark) | general | production | Bazel 9.3.3 2026-11-19; buck2 last push 2026-12-05 (seen 2026-12-07) | MODULE.bazel and toolchains declare hermetic tools fetched by the build; system_* toolchains in Buck2 fall back to host tools | learn |
| [Conan](https://github.com/conan-io/conan) | Python | general | production | 2.35.0 2026-11-30 (seen 2026-12-07) | conanfile declares C/C++ libraries; its system_requirements and package_manager tools can call apt/dnf/pacman/brew | learn |
| [Deno npm:/jsr: specifiers](https://github.com/denoland/deno) | Rust (V8) | scripting | production | v2.9.8 2026-10-21 (seen 2026-12-07) | Imports name packages, fetched on run; --allow-run declares which programs may be called but installs none | learn |
| [EasyBuild](https://github.com/easybuilders/easybuild-framework) | Python | systems | production | framework v5.4.2 2026-10-30 (seen 2026-12-07) | Easyconfigs declare dependencies and toolchains, build software and modulefiles. Sites list OS deps via osdependencies, checked only; used by HPC sites | learn |
| [GNU Guix and Guix System](https://codeberg.org/guix/guix) | Guile Scheme | configuration-and-os | production | master commit 2026-12-02; tag v1.5.0 dated 2026-01-21 (seen 2026-12-02) | operating-system declaration; service types connected by extensions into a DAG; G-expressions stage build code; extension-graph and shepherd-graph in Dot, queries in recutils | learn ★ |
| [Home Manager](https://github.com/nix-community/home-manager) | Nix | configuration-and-os | production | no releases; last push 2026-12-06 (seen 2026-12-07) | Per-user packages, dotfiles and user services as Nix modules; no system users or root services | learn |
| [Homebrew Brewfile (also on Linux)](https://github.com/Homebrew/brew) | Ruby | general | production | brew 7.0.19 2026-12-02 (seen 2026-12-07) | Declares formulae, casks and services; bundle install/check/cleanup. On Linux it installs into its own prefix, not the distro's | learn |
| [Lmod / Environment Modules](https://github.com/TACC/Lmod) | Lua / Tcl | systems | production | Lmod last push 2026-11-30; Modules v5.7.0 2026-09-21 (seen 2026-12-07) | Modulefiles declare prereq/depends_on on other modules and load them; only from the site's software tree; used by TACC, HPC sites | learn |
| [Nix shebang (nix-shell -p / nix shell)](https://github.com/NixOS/nix) | C++ (Nix) | scripting | production | Nix tag 2.36.0, commit 2026-11-18 (seen 2026-12-07) | Declares programs and libraries per script; no users, files or services. Not pinned without -I; the new CLI is marked experimental | learn |
| [NixOS module system and modular services](https://github.com/NixOS/nixpkgs) | Nix | configuration-and-os | production | NixOS manual 26.05; nixpkgs pushed 2026-12-02 (seen 2026-12-02) | declared options with types, merged definitions, nixos-option; system.services.<name> with portable process.argv plus a systemd-specific module | learn ★ |
| [Spack environments (spack.yaml)](https://github.com/spack/spack) | Python | systems | production | v1.2.2 2026-07-20 (seen 2026-12-07) | spack.yaml declares specs (versions, variants, compilers), concretized and locked; builds into its own store; used by US DOE labs | learn |
| [asdf (.tool-versions)](https://github.com/asdf-vm/asdf) | Go | general | production | v0.20.2 2026-09-22 (seen 2026-12-07) | .tool-versions declares runtime versions installed by plugins. Plugins often need distro build deps they do not install | learn |
| [conda (environment.yml)](https://github.com/conda/conda) | Python | general | production | 26.10.0 2026-11-06 (seen 2026-12-07) | Declares programs and libraries per environment from conda channels. Kept beside the distro; no system state | learn |
| [guix shell (shebang, manifest.scm)](https://codeberg.org/guix/guix) | Guile Scheme | scripting | production | v1.5.0 tag 2026-01-21; Codeberg activity 2026-12-07 (seen 2026-12-07) | Declares packages per script or manifest, pinned with time-machine. Limits: the kernel's 127-byte shebang; the first time-machine run is slow | learn |
| [mise](https://github.com/jdx/mise) | Rust | general | production | v2026.12.4 2026-12-06 (seen 2026-12-07) | mise.toml [tools] declares tool versions (asdf, aqua and ubi backends) plus env and tasks. Tools only; no system libraries or services | learn |
| [pkgsrc](https://github.com/NetBSD/pkgsrc) | BSD make | systems | production | last push 2026-12-07 (GitHub mirror) (seen 2026-12-07) | Packages into its own prefix on many OSes; DEPENDS and buildlink declare libraries. A second package tree beside the host's; used by NetBSD, SmartOS | learn |
| [rustup rust-toolchain.toml](https://github.com/rust-lang/rustup) | Rust | general | production | tag 1.29.3, commit 2026-11-02 (seen 2026-12-07) | Declares the toolchain channel, components and targets per repo; Rust toolchain only, not linkers or system libraries | learn |
| [uv run with PEP 723 inline metadata](https://github.com/astral-sh/uv) | Rust (uv) / Python | scripting | production | uv 0.13.13 2026-12-04 (seen 2026-12-07) | # /// script block declares Python version and PyPI deps; uv fetches both. Native libraries come only as wheels | learn |
| [vcpkg manifest (vcpkg.json)](https://github.com/microsoft/vcpkg-tool) | C++ | general | production | vcpkg-tool 2026-11-30 (seen 2026-12-07) | vcpkg.json declares C/C++ libraries and features, built from its ports; some ports still need system tools that the ports print but do not install | learn |
| [0install (feeds)](https://github.com/0install/0install) | OCaml | general | stable | v2.3.17 2025-12-13 (seen 2026-12-07) | XML feeds declare requires and versions; it can choose a distro package through <package-implementation>. A small feed ecosystem | learn |
| [Babashka bb.edn](https://github.com/babashka/babashka) | Clojure (GraalVM) | scripting | stable | v1.13.230 2026-11-19 (seen 2026-12-07) | :deps and :pods declare JVM libraries and pods only; no OS programs | learn |
| [Chef Habitat](https://github.com/habitat-sh/habitat) | Rust | systems | stable | 2.1.23 2026-06-11 (seen 2026-12-07) | plan.sh declares pkg_deps and pkg_build_deps from /hab packages plus service config; its own stack beside the distro | learn |
| [Hermit (Cash App)](https://github.com/cashapp/hermit) | Go | scripting | stable | v0.56.1 2026-11-24 (seen 2026-12-07) | A bin/ of stubs declares per-repo tool versions, fetched on first use. Its own package manifests; no system libraries; used by Block/Cash App | learn |
| [JBang (//DEPS)](https://github.com/jbangdev/jbang) | Java | scripting | stable | v0.144.0 2026-11-30 (seen 2026-12-07) | //DEPS and //JAVA lines declare Maven artifacts and the JDK, fetched on run; JVM world only | learn |
| [aqua](https://github.com/aquaproj/aqua) | Go | general | stable | v2.66.1 2026-11-04 (seen 2026-12-07) | aqua.yaml declares CLI tools by version from its registry of prebuilt binaries; no libraries or system state | learn |
| [cargo-binstall](https://github.com/cargo-bins/cargo-binstall) | Rust | general | stable | v1.29.0 2026-11-28 (seen 2026-12-07) | Installs prebuilt Rust binaries from release metadata; Rust programs only | learn |
| [devbox](https://github.com/jetify-com/devbox) | Go + Nix | general | stable | 0.23.0 2026-11-23 (seen 2026-12-07) | devbox.json declares Nixpkgs packages and init hooks per project; no system users or services | learn |
| [devenv](https://github.com/cachix/devenv) | Nix + Rust | general | stable | v2.4.0 2026-09-24 (seen 2026-12-07) | devenv.nix declares packages, languages and processes/services per project; services run in a user process manager, not systemd | learn |
| [flox](https://github.com/flox/flox) | Rust + Nix | general | stable | v1.21.0 2026-12-01 (seen 2026-12-07) | manifest.toml [install] and [services] from Nixpkgs per project; needs a Nix beside the distro | learn |
| [nix-darwin](https://github.com/nix-darwin/nix-darwin) | Nix | configuration-and-os | stable | no releases; last push 2026-12-06 (seen 2026-12-07) | NixOS-style modules for macOS: packages, launchd services, defaults, Homebrew casks | learn |
| [pixi](https://github.com/prefix-dev/pixi) | Rust | general | stable | v0.86.0 2026-12-03 (seen 2026-12-07) | pixi.toml declares conda-forge programs and libraries, locked per project. [system-requirements] only constrains the solver and is deprecated | learn |
| [pkgx](https://github.com/pkgxdev/pkgx) | Rust | scripting | stable | v2.11.1 2026-11-20 (seen 2026-12-07) | Shebang +pkg declares programs from pkgx's own collection, not the distro's; its docs call a pkgx shebang somewhat limiting | learn |
| [proto (moonrepo)](https://github.com/moonrepo/proto) | Rust (WASM plugins) | general | stable | v0.64.2 2026-12-02 (seen 2026-12-07) | .prototools declares toolchain versions. Plugins can declare system deps through system_env, which proto installs while building tools; used by moon | learn |
| [rattler (Rust crates)](https://github.com/conda/rattler) | Rust | general | stable | crate 0.55.11 2026-12-03 (seen 2026-12-07) | A library that solves and installs conda environments from Rust: the one crate that satisfies non-Rust programs from a program. conda-forge only; used by pixi | learn |
| [rules_nixpkgs](https://github.com/tweag/rules_nixpkgs) | Starlark + Nix | general | stable | v0.14.2 2026-11-27 (seen 2026-12-07) | Bazel rules declare Nixpkgs packages and toolchains; needs Nix on the build host | learn |
| [rust-script](https://github.com/fornwall/rust-script) | Rust | scripting | stable | 0.36.0 2025-08-16 (seen 2026-12-07) | Declares crates in the script; a system declaration in its manifest is accepted and ignored (our measures.md) | learn |
| [numtide system-manager](https://github.com/numtide/system-manager) | Nix | configuration-and-os | young | pushed 2026-12-07 (seen 2026-12-07) | NixOS modules - packages, /etc files - applied to Ubuntu or Debian | learn ★ |
| [soar (pkgforge)](https://github.com/pkgforge/soar) | Rust | general | young | soar-cli 0.14.2 2026-11-15 (seen 2026-12-07) | Distro-independent installs of static binaries and AppImages; programs only, no libraries or system state | learn |
| [cargo script (-Zscript, frontmatter)](https://github.com/rust-lang/cargo/issues/12207) | Rust | scripting | experimental | cargo#12207 open; rust#148051 open (read 2026-12-07) (seen 2026-12-07) | Frontmatter declares crates only, never system packages. Still nightly | learn |
| [sixos](https://codeberg.org/amjoseph/sixos) | Nix + s6 | configuration-and-os | experimental | Codeberg updated 2026-10-28 (seen 2026-12-07) | A Nix-built OS without systemd, using s6 and 'infuse'; small user base (38C3 talk) | learn |
| [Organist (Nickel over Nix)](https://github.com/nickel-lang/organist) | Nickel + Nix | general | dormant | tag v0.1 2023-11-16; last push 2025-11-21 (seen 2026-12-07) | Typed Nickel declares dev-shell packages and services through Nix; no release since 0.1 | learn |
| [envhub](https://github.com/tsirysndr/envhub) | Rust + Nix | configuration-and-os | dormant | crate 0.2.18 2024-04-03 (seen 2026-12-07) | Dotfiles plus packages (via Nix/devbox/Homebrew) from one config | learn |
| [garn](https://github.com/garnix-io/garn) | TypeScript + Nix | general | dormant | no GitHub release; last push 2026-04-14 (seen 2026-12-07) | TypeScript declares Nix dev shells and checks; little activity since | learn |
| [swift-sh](https://github.com/mxcl/swift-sh) | Swift | scripting | dormant | 2.5.0 2024-09-11; last push 2026-06-03 (seen 2026-12-07) | import X // @user/repo comments declare SwiftPM deps for a script; Swift packages only | learn |


### 2. Drives the distro's manager (43)

*the tool calls apt, dnf or pacman, naming each package per distro.* **Ruled: learn.** Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves

| Tool | Written in | For | Maturity | Seen | What it declares, and where it breaks | Stance |
|---|---|---|---|---|---|---|
| [Alpine /etc/apk/world](https://gitlab.alpinelinux.org/alpine/apk-tools) | C (apk-tools) | configuration-and-os | production | apk-tools v3.0.11 tag 2026-11-24 (seen 2026-12-07) | The world file IS declared state: apk fix/upgrade reconcile to it, removing the rest; packages only; used by Alpine Linux | learn |
| [Ansible](https://github.com/ansible/ansible) | Python | configuration-and-os | production | v2.22.1 2026-11-30 (seen 2026-12-07) | Playbooks declare packages, users, files and services; the package module does not translate names per distro | learn |
| [CFEngine](https://github.com/cfengine/core) | C | configuration-and-os | production | core last push 2026-12-07 (seen 2026-12-07) | Promises declare packages, users, files and services, converged by agents; terse own language | learn |
| [Chef Infra / Cinc](https://github.com/chef/chef) | Ruby | configuration-and-os | production | chef gem 19.4.46 2026-10-19; Cinc GitLab activity 2026-12-01 (seen 2026-12-07) | Recipes declare package, user, template and service resources; Chef binaries are commercially licensed, Cinc is the free build | learn |
| [Debian preseed](https://www.debian.org/releases/stable/amd64/apb.en.html) | debian-installer | configuration-and-os | production | not read (seen 2026-12-07) | debconf answers declare packages (pkgsel), users and late_command for an install; install time only; used by Debian | learn |
| [Kickstart (pykickstart/Anaconda)](https://github.com/pykickstart/pykickstart) | Python | configuration-and-os | production | pykickstart r3.78 2026-08-18 (seen 2026-12-07) | %packages, user, services, %post declare an install; install time only; used by Fedora, RHEL | learn |
| [Portage @world and sets](https://github.com/gentoo/portage) | Python | configuration-and-os | production | gentoo/portage last push 2026-12-05 (seen 2026-12-07) | /var/lib/portage/world and /etc/portage/sets declare the machine's packages; emerge --depclean removes the rest; used by Gentoo | learn |
| [Rudder](https://github.com/Normation/rudder) | Scala/Rust (CFEngine agent) | configuration-and-os | production | 9.2.2 2026-12-03 (seen 2026-12-07) | Web-managed techniques declare packages, users, files and services on a CFEngine-based agent; compliance reporting | learn |
| [Salt](https://github.com/saltstack/salt) | Python | configuration-and-os | production | v3008.6 2026-12-01 (seen 2026-12-07) | States declare pkg, user, file and service with requisites; names per distro via grains/map.jinja; used by Uyuni/SUSE Manager | learn |
| [Ubuntu autoinstall (subiquity)](https://github.com/canonical/subiquity) | Python | configuration-and-os | production | subiquity 26.10 2026-10-15 (seen 2026-12-07) | autoinstall YAML declares packages, snaps, users and embeds cloud-init user-data; install time only; used by Ubuntu | learn |
| [apt-get satisfy](https://salsa.debian.org/apt-team/apt) | C++ | systems | production | apt 3.3.9 tag 2026-12-04 (seen 2026-12-07) | Takes raw dependency strings with versions and alternatives and installs; package names, no capability vocabulary; used by Debian, Ubuntu | learn |
| [chezmoi (run_onchange scripts, .chezmoidata)](https://github.com/twpayne/chezmoi) | Go | configuration-and-os | production | v2.74.2 2026-11-22 (seen 2026-12-07) | Dotfiles, plus package lists in data run through scripts the user writes; packages are not first-class | learn |
| [cloud-init](https://github.com/canonical/cloud-init) | Python | configuration-and-os | production | 26.2 2026-07-29 (seen 2026-12-07) | #cloud-config declares packages, users, write_files and runcmd; mainly at first boot, no ongoing convergence; used by Ubuntu, cloud images | learn |
| [dnf builddep](https://github.com/rpm-software-management/dnf5) | C++ (dnf5) | systems | production | dnf5 5.4.9.0 2026-12-03 (seen 2026-12-07) | Installs BuildRequires from a spec or SRPM, including pkgconfig() capabilities; used by Fedora | learn |
| [dnf5 install by provides](https://github.com/rpm-software-management/dnf5) | C++ | systems | production | 5.4.9.0 2026-12-03 (seen 2026-12-07) | dnf install 'pkgconfig(foo)' or /usr/bin/x resolves capabilities to packages; Fedora-family only; used by Fedora | learn |
| [dpkg --set-selections / debconf-set-selections](https://manpages.debian.org/dpkg) | dpkg | configuration-and-os | production | not read (seen 2026-12-07) | A selection list is the machine's declared package set, applied with apt-get dselect-upgrade. No files, users or services; used by Debian | learn |
| [makepkg -s](https://gitlab.archlinux.org/pacman/pacman) | bash / pacman | systems | production | pacman v7.1.0 tag 2025-11-01 (seen 2026-12-07) | Installs the PKGBUILD's depends/makedepends through pacman before building; repo packages only, not AUR; used by Arch Linux | learn |
| [mk-build-deps (devscripts)](https://salsa.debian.org/debian/devscripts) | Perl | systems | production | devscripts v2.26.18 tag 2026-12-03 (seen 2026-12-07) | Turns Build-Depends into a metapackage and installs it with apt; build deps only; used by Debian | learn |
| [Consfigurator](https://git.spwhitton.name/consfigurator) | Common Lisp | configuration-and-os | stable | v1.5.5 (tag page 2026-10-25) (seen 2026-12-07) | Lisp properties for packages, users, files and services, applied by pushing a Lisp image to the host; Debian-centred | learn |
| [OpenVox](https://github.com/OpenVoxProject/openvox) | Ruby | configuration-and-os | stable | 9.5.0 2026-11-19 (seen 2026-12-07) | The community fork of open-source Puppet: same resource model; used by Vox Pupuli | learn |
| [PackageKit](https://github.com/PackageKit/PackageKit) | C (D-Bus) | systems | stable | tag v1.4.1, commit 2026-11-20 (seen 2026-12-07) | WhatProvides and InstallProvideFiles across backends; provide values are backend-specific; desktop- and session-oriented; used by GNOME Software, KDE Discover | learn |
| [Propellor](https://hackage.haskell.org/package/propellor) | Haskell | configuration-and-os | stable | Hackage 5.18 uploaded 2025-08-10 (seen 2026-12-07) | Typed Haskell properties (Apt.installed, User.accountFor, File.hasContent) and reverts; mostly Debian | learn |
| [Puppet](https://github.com/puppetlabs/puppet) | Ruby | configuration-and-os | stable | GitHub release 7.34.0 2024-10-22; last push 2026-08-06 (seen 2026-12-07) | Resources (package, user, file, service) in a catalog with ordering; Perforce moved builds away from open source, hence OpenVox | learn |
| [Rex](https://github.com/RexOps/Rex) | Perl | configuration-and-os | stable | tag 1.16.1, commit 2025-07-05 (seen 2026-12-07) | Perl Rexfile tasks with pkg, account, file and service resources over SSH | learn |
| [XBPS (Void)](https://github.com/void-linux/xbps) | C | systems | stable | 0.60.7 2026-02-09 (seen 2026-12-07) | Packages declare shlib-requires/provides and the solver uses them; no declarative machine list beyond manual-mode packages; used by Void Linux | learn |
| [aconfmgr](https://github.com/CyberShadow/aconfmgr) | bash | configuration-and-os | stable | no releases; last push 2026-12-04 (seen 2026-12-07) | Bash config declares Arch packages and changed files, and can save the live system into config; Arch only | learn |
| [alpm.rs](https://github.com/archlinux/alpm.rs) | Rust | systems | stable | crate 5.0.2 2026-01-08 (seen 2026-12-07) | Bindings to libalpm: install and query pacman packages from Rust; no declaration format; used by paru | learn |
| [archinstall --config](https://github.com/archlinux/archinstall) | Python | configuration-and-os | stable | 4.5 2026-09-29 (seen 2026-12-07) | JSON config declares disks, packages, users and services for one install; nothing after install; used by Arch Linux | learn |
| [cargo-dist (dist)](https://github.com/axodotdev/cargo-dist) | Rust | general | stable | v0.34.0 2026-11-02 (seen 2026-12-07) | [dist.dependencies.apt/homebrew/chocolatey] are installed on CI build machines; at run time only the Homebrew installer carries them | learn |
| [pyinfra](https://github.com/pyinfra-dev/pyinfra) | Python | configuration-and-os | stable | v3.11.3 2026-12-02 (seen 2026-12-07) | Python operations (apt.packages, server.user, files.put, systemd.service) over SSH; names per distro module | learn |
| [rust-apt](https://gitlab.com/volian/rust-apt) | Rust | systems | stable | crate 0.11.3 2026-09-14 (seen 2026-12-07) | Bindings to libapt-pkg: a Rust program can resolve and install Debian packages; no declaration format; used by Nala | learn |
| [comtrya (comtrya-lib)](https://github.com/comtrya/comtrya) | Rust; also a library on crates.io | configuration-and-os | young | pushed 2026-12-01; comtrya-lib 0.13.0 (seen 2026-12-07) | manifests of packages, users, groups, files and commands, applied through 14 package providers | learn ★ |
| [dcli](https://gitlab.com/theblackdon/dcli) | not read | configuration-and-os | young | v0.2.0 tag 2026-01-20; activity 2026-11-14 (seen 2026-12-07) | NixOS-inspired declarative package management for Arch (per its description); details not read | learn |
| [decman](https://github.com/kiviktnm/decman) | Python | configuration-and-os | young | 1.2.2 2026-07-04 (seen 2026-12-07) | Python source declares Arch packages (incl. AUR), files and systemd units; Arch only | learn |
| [metapac](https://github.com/ripytide/metapac) | Rust | configuration-and-os | young | pushed 2026-11-15 (seen 2026-12-07) | TOML package lists per backend (21 backends), synced and cleaned | learn ★ |
| [mgmt](https://github.com/purpleidea/mgmt) | Go (mcl) | configuration-and-os | young | 1.1.0 2026-06-23 (seen 2026-12-07) | Reactive graph in its typed mcl language: pkg (via PackageKit), file, svc, user, converged continuously; small community | learn |
| [system_env (moonrepo crate)](https://github.com/moonrepo/proto/tree/master/crates/system-env) | Rust | general | young | crate 0.12.0 2026-11-23 (seen 2026-12-07) | SystemDependency names packages per manager (apt, dnf, pacman, apk, brew, pkg, choco, scoop), with os/arch/exe_name. Names still written by hand; used by proto | learn |
| [cfgd](https://github.com/tj-smith47/cfgd) | Rust | configuration-and-os | experimental | crate 0.12.0 2026-10-06 (seen 2026-12-07) | GitOps-style declarative machine configuration (packages, files) by description; 8 stars, scope not read in depth | learn |
| [cdist](https://github.com/ungleich/cdist) | POSIX sh / Python | configuration-and-os | dormant | GitHub mirror last push 2023-01-15; main repo not read (seen 2026-12-07) | Shell 'types' (__package, __user, __file) pushed over SSH; status of the primary repo not known yet | learn |
| [pacmanfile](https://github.com/cloudlena/pacmanfile) | bash | configuration-and-os | dormant | v0.0.8 2021-07-04; last push 2024-02-10 (seen 2026-12-07) | A Brewfile-like package list for pacman, syncing and removing the rest | learn |
| [rebos](https://gitlab.com/Oglo12/rebos) | Rust | configuration-and-os | dormant | crate 3.5.2 2024-11-01; GitLab activity 2025-11-12 (seen 2026-12-07) | NixOS-like repeatability for any distro: package lists per manager plus hooks; names per manager | learn |
| [Bcfg2](https://github.com/Bcfg2/bcfg2) | Python | configuration-and-os | historical | v1.3.5 2014-09-05 (seen 2026-12-07) | Server-side XML bundles of packages, paths and services with client reports; no release since 2014 | learn |
| [pacdef](https://github.com/steven-omaha/pacdef) | Rust | configuration-and-os | historical | v1.6.0 2024-04-13; archived (seen 2026-12-07) | Multi-backend package groups; README: archived, switch to metapac | learn |


### 3. Becomes a distro package (14)

*the declaration is built into a package; the distro satisfies its dependencies.* **Ruled: adopt.** The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere)

| Tool | Written in | For | Maturity | Seen | What it declares, and where it breaks | Stance |
|---|---|---|---|---|---|---|
| [Debian control Depends / shlibs / virtual packages](https://www.debian.org/doc/debian-policy/ch-relationships.html) | dpkg | systems | production | not read (seen 2026-12-07) | Depends with alternatives and virtual Provides; ${shlibs:Depends} computed from binaries. Package names, not capabilities like pkgconfig(); used by Debian, Ubuntu | adopt |
| [Gentoo virtuals](https://github.com/gentoo/gentoo/tree/master/virtual) | ebuild (bash) | systems | production | gentoo/gentoo last push 2026-12-07 (seen 2026-12-07) | virtual/editor and similar: any of several packages satisfies; capability by hand-kept list; used by Gentoo | adopt |
| [PKGBUILD depends + ALPM hooks](https://devblog.archlinux.page/2026/on-scripts-and-hooks/) | bash / pacman | systems | production | pacman v7.1.0 tag 2025-11-01; devblog 2026-08-09 (seen 2026-12-07) | Packages declare depends; hooks apply sysusers/tmpfiles declaratively. Arch devblog 2026 prefers hooks over install scriptlets; used by Arch Linux | adopt |
| [RPM spec Requires/BuildRequires (pkgconfig(), file provides)](https://rpm-software-management.github.io/rpm/manual/dependencies.html) | RPM | systems | production | not read (seen 2026-12-07) | Declares by capability: pkgconfig(foo), /usr/bin/x, perl(Mod). Fedora guidelines prefer pkgconfig(). Only inside a package; used by Fedora, openSUSE, RHEL | adopt |
| systemd drop-ins: sysusers.d, tmpfiles.d, units with conditions | systemd, C | configuration-and-os | production | systemd v263 (seen 2026-12-07) | users, groups, files, directories, services and one-shot steps as declared files; a step's condition asks whether it is done | adopt ★ |
| [systemd sysusers.d / tmpfiles.d / units](https://github.com/systemd/systemd) | C | configuration-and-os | production | v262.2 2026-11-05 (seen 2026-12-07) | Drop-ins declare users, groups, files, modes and services; Condition* checks; installs no packages | adopt |
| [cargo-deb](https://github.com/kornelski/cargo-deb) | Rust | systems | stable | v3.8.0 2026-09-01 (seen 2026-12-07) | depends=$auto plus units, sysusers and tmpfiles become a .deb; apt satisfies. Enables and starts units by default | adopt |
| cargo-deb and cargo-generate-rpm | cargo subcommands, Rust | systems | stable | cargo-deb 3.8.0 2026-09-01; cargo-generate-rpm 0.21.1 2026-10-17 (seen 2026-12-07) | a crate made into a distro package: dependencies derived from the binary (dpkg-shlibdeps, ldd), systemd units, sysusers and tmpfiles carried | learn ★ |
| [cargo-generate-rpm](https://github.com/cat-in-136/cargo-generate-rpm) | Rust | systems | stable | v0.21.1 2026-10-17 (seen 2026-12-07) | [package.metadata.generate-rpm.requires] and assets become an .rpm; dnf satisfies | adopt |
| [equivs](https://salsa.debian.org/perl-team/modules/packages/equivs) | Perl | configuration-and-os | stable | debian/2.3.3 tag 2026-04-22 (seen 2026-12-07) | A control file becomes a dummy .deb whose Depends express what a machine or script needs; apt satisfies and tracks it | adopt |
| [fpm](https://github.com/jordansissel/fpm) | Ruby | systems | stable | v1.18.0 2026-08-26 (seen 2026-12-07) | One command turns a dir/gem/pip etc. into deb/rpm/apk/pacman with -d deps; names are per target distro | adopt |
| [nFPM](https://github.com/goreleaser/nfpm) | Go | systems | stable | v2.49.0 2026-11-12 (seen 2026-12-07) | nfpm.yaml declares depends, files and scripts and produces deb/rpm/apk/archlinux; per-format overrides for names; used by GoReleaser | adopt |
| [GoboLinux Recipes / Dependencies](https://github.com/gobolinux/Scripts) | bash/Python | systems | dormant | Scripts tag 016.02 2017-08-16; last push 2025-07-30 (seen 2026-12-07) | Recipes carry a Dependencies file per program version in /Programs; a separate distro, little release activity | adopt |
| [cargo-aur](https://github.com/fosskers/cargo-aur) | Rust | systems | dormant | v1.7.1 2024-03-18; last push 2026-06-23 (seen 2026-12-07) | Writes a PKGBUILD for a binary release; dependencies are written by hand | adopt |


### 4. A container or an image (16)

*the need is met inside a separate world, not on the machine itself.* **Ruled: learn.** Satisfied inside a container or an image: right for a separate world (a build, an app), not for the machine's own state; bootc and mkosi show image-based state and its /var limit

| Tool | Written in | For | Maturity | Seen | What it declares, and where it breaks | Stance |
|---|---|---|---|---|---|---|
| [Apptainer definition files](https://github.com/apptainer/apptainer) | Go | systems | production | v1.6.0 2026-12-01 (seen 2026-12-07) | %post and Bootstrap declare an image's packages; also runs as the user without root; used by HPC sites | learn |
| [Dockerfile/Containerfile (Docker, Podman)](https://github.com/moby/moby) | Go | general | production | docker-v29.10.1 2026-11-24; podman v6.2.1 2026-11-24 (seen 2026-12-07) | RUN apt/dnf lines and USER declare an image's packages and users; imperative steps, not reconciled | learn |
| [Flatpak (manifests, runtimes)](https://github.com/flatpak/flatpak) | C | general | production | 1.18.6 2026-11-24 (seen 2026-12-07) | Manifest declares runtime, SDK, modules and finish-args permissions; for desktop apps, not system state; used by Flathub | learn |
| [Image Builder blueprints (osbuild-composer)](https://github.com/osbuild/osbuild-composer) | Go/Python | configuration-and-os | production | v184 2026-11-11 (seen 2026-12-07) | TOML blueprint declares packages, users, groups, services, files and builds an image; RPM distros only; used by RHEL, Fedora | learn |
| [KIWI NG](https://github.com/OSInside/kiwi) | Python | configuration-and-os | production | tag v11.1.29, commit 2026-12-03 (seen 2026-12-07) | config.xml declares packages, users and scripts to build appliance, ISO or container images; used by openSUSE, SUSE | learn |
| [Snapcraft (snapcraft.yaml)](https://github.com/canonical/snapcraft) | Python | general | production | 9.2.2 2026-11-23 (seen 2026-12-07) | Declares build-packages and stage-packages (from apt), plugs and daemons; tied to snapd and the Snap Store; used by Ubuntu | learn |
| [rpm-ostree (and ostree)](https://github.com/coreos/rpm-ostree) | Rust/C++ | configuration-and-os | production | v2026.3 2026-09-10; ostree v2026.7 2026-11-13 (seen 2026-12-07) | Treefiles declare an image's packages; layering adds packages to the host; each change needs a reboot or apply-live; used by Fedora Atomic, CoreOS | learn |
| [AppImage (appimagetool)](https://github.com/AppImage/appimagetool) | C | general | stable | continuous 2026-11-06 (seen 2026-12-07) | Bundles a program with its libraries into one file; no declaration format; still expects host glibc and FUSE | learn |
| [Dev Container features (devcontainer.json)](https://github.com/devcontainers/cli) | TypeScript | general | stable | cli tag v0.92.0, commit 2026-12-04 (seen 2026-12-07) | features declare tools installed by OCI-packaged scripts into a dev container; used by VS Code, Codespaces | learn |
| [Distrobox assemble](https://github.com/89luca89/distrobox) | POSIX sh | general | stable | 1.8.2.6 2026-11-23 (seen 2026-12-07) | INI declares image, additional_packages and hooks; satisfied inside a container; init_hooks run on every start | learn |
| [Toolbx](https://github.com/containers/toolbox) | Go | general | stable | 0.4 2026-11-27 (seen 2026-12-07) | No declaration file of its own; the image (a Containerfile) carries the packages; used by Fedora Atomic | learn |
| [bootc](https://github.com/bootc-dev/bootc) | Rust | configuration-and-os | stable | v1.17.5 on 2026-11-20 (seen 2026-12-02) | OS as an OCI image; bootc status as versioned YAML or JSON; used by Fedora/RHEL image mode | leave ★ |
| [mkosi](https://github.com/systemd/mkosi) | Python | configuration-and-os | stable | v27.1 2026-09-28 (seen 2026-12-07) | mkosi.conf declares distro, packages, files and scripts and builds images or sysexts from distro packages; used by systemd CI | learn |
| [systemd-sysext / confext](https://www.freedesktop.org/software/systemd/man/latest/systemd-sysext.html) | C | configuration-and-os | stable | systemd v262.2 2026-11-05 (seen 2026-12-07) | Overlay images onto /usr, /opt or /etc carry programs or config; images must match the host's os-release; used by Flatcar | learn |
| [BlueBuild recipes](https://github.com/blue-build/cli) | Rust | configuration-and-os | young | cli v0.9.42 2026-11-08 (seen 2026-12-07) | recipe.yml declares rpm packages, files, systemd units and flatpaks, compiled to a Containerfile for bootc images; used by Universal Blue users | learn |
| [blendOS system.yaml](https://github.com/blend-os/blend) | Python | configuration-and-os | young | blend last push 2026-02-01 (seen 2026-12-07) | system.yaml declares Arch packages, services and containers built into an immutable image (v4, 2024) | learn |


### 5. Only checks (14)

*it says whether the need is met, and installs nothing.* **Ruled: adopt.** A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone

| Tool | Written in | For | Maturity | Seen | What it declares, and where it breaks | Stance |
|---|---|---|---|---|---|---|
| [CMake find_package / FetchContent](https://github.com/Kitware/CMake) | CMake | general | production | v4.5.1 2026-11-19 (seen 2026-12-07) | find_package checks system libraries; FetchContent downloads and builds sources instead. Never asks the distro | adopt |
| [Ignition and Butane](https://github.com/coreos/ignition) | Go | configuration-and-os | production | v2.28.0 on 2026-10-15 (seen 2026-12-02) | versioned JSON config for disks, files, units and users applied once in the initramfs; Butane YAML transpiles to it; used by Fedora CoreOS, Flatcar | leave ★ |
| [Meson dependency() with wraps/WrapDB](https://github.com/mesonbuild/meson) | Python | general | production | 1.12.1 2026-09-22 (seen 2026-12-07) | dependency() checks pkg-config/CMake, then falls back to a subproject wrap built in-tree; distros often disable the fallback; used by GNOME, systemd | adopt |
| [Spack externals (packages.yaml)](https://spack.readthedocs.io/en/latest/packages_yaml.html) | Python | systems | production | v1.2.2 2026-07-20 (seen 2026-12-07) | Declares system-installed packages as externals; spack external find detects them. Detection works only for packages that implement it | adopt |
| [autoconf PKG_CHECK_MODULES / AC_CHECK_PROG, pkgconf](https://github.com/pkgconf/pkgconf) | m4/sh, C | general | production | pkgconf-3.0.11 2026-11-14 (seen 2026-12-07) | configure checks libraries and programs and stops with a message; nothing installs. Package names are left to the reader | adopt |
| [command -v / which checks in scripts](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/command.html) | POSIX sh | scripting | production | not read (seen 2026-12-07) | The common idiom: test a program on PATH, then print a hint. Package names written by hand per distro | adopt |
| [pkg-config (crate)](https://github.com/rust-lang/pkg-config-rs) | Rust | general | production | 0.3.34 (crates.io updated 2026-11-10) (seen 2026-12-07) | build.rs calls pkg-config for a library; a failure prints which .pc file is missing, never which package provides it | adopt |
| [Dotter](https://github.com/SuperCuber/dotter) | Rust | configuration-and-os | stable | v0.13.5 2026-07-13 (seen 2026-12-07) | Dotfile templating with 'packages' as config groups, not system packages; hooks are plain scripts | adopt |
| [Nushell use / overlay](https://github.com/nushell/nushell) | Rust | scripting | stable | 0.117.0 2026-11-10 (seen 2026-12-07) | use declares Nushell modules only; nothing declares external programs, which fail at call time. No package satisfaction | adopt |
| [system-deps](https://github.com/gdesmott/system-deps) | Rust | general | stable | 10.0.0 2026-12-04 (seen 2026-12-07) | [package.metadata.system-deps] declares pkg-config libraries with versions. Checks at build; can build or fetch, never calls apt/dnf/pacman; used by gtk-rs | adopt |
| [which (crate)](https://github.com/harryfei/which-rs) | Rust | general | stable | 8.0.7 2026-12-04 (seen 2026-12-07) | Finds an executable on PATH from a Rust program; no notion of which package provides it | adopt |
| [scriptisto](https://github.com/igor-petruk/scriptisto) | Rust | scripting | dormant | v2.2.0 2024-06-08; last push 2025-02-08 (seen 2026-12-07) | A shebang for any compiled language: the script declares its build command; the compiler and libraries are assumed present, or a Docker build is used | adopt |
| [vcpkg (crate)](https://github.com/mcgoo/vcpkg-rs) | Rust | general | dormant | 0.2.15 2021-06-19 (seen 2026-12-07) | build.rs finds libraries in a vcpkg tree; cargo-vcpkg (0.1.7, 2022) could build the tree from Cargo.toml metadata | adopt |
| [metadeps](https://github.com/joshtriplett/metadeps) | Rust | general | historical | 1.1.2 2017-05-30 (seen 2026-12-07) | The predecessor of system-deps: pkg-config deps declared in Cargo.toml metadata | adopt |


### 6. Only reads (5)

*it reports what is: the read side of the join.* **Ruled: adopt.** The read side of the join: osquery, pacman -Q/-F, pkgfile, nix-locate answer what is, from its owner

| Tool | Written in | For | Maturity | Seen | What it declares, and where it breaks | Stance |
|---|---|---|---|---|---|---|
| Asking the distro by capability: dnf5 provides, apt-get satisfy, PackageKit, AppStream, pacman -Qo/-F, pkgfile | each distro's own tools | systems | production | dnf5, apt, PackageKit 1.4.1 (2026-11-20), AppStream 1.2.3 (seen 2026-12-07) | a need named as a command, a file or a pkg-config name, resolved by the distro to its package | learn ★ |
| [osquery](https://github.com/osquery/osquery) | C++ | systems | production | 5.25.0 of 2026-12-03 upstream; Arch packages 5.23.1; pacman_packages since 5.24.0 (seen 2026-12-07) | system state as SQL tables declared in .table specs (46 Linux, 57 POSIX, 56 cross-platform); extensions add tables over Thrift | adopt ★ |
| [AppStream (provides, what-provides)](https://github.com/ximion/appstream) | C | systems | stable | tag v1.2.3, commit 2026-11-10 (seen 2026-12-07) | <provides><binary>/<library> metadata, queried with appstreamcli what-provides; only components that ship metainfo | adopt |
| [nix-index / nix-locate](https://github.com/nix-community/nix-index) | Rust | systems | stable | v0.1.12 2026-12-02 (seen 2026-12-07) | Maps a file to the Nixpkgs attribute that ships it; needs a built index | adopt |
| [pkgfile](https://github.com/falconindy/pkgfile) | C++ | systems | stable | tag v27, commit 2026-10-18 (seen 2026-12-07) | Maps a command or file to the Arch package that holds it; Arch only; used by Arch Linux | adopt |


★ weighed one by one; the rest take their group's ruling. Ask: `tad q candidates --family declared-needs`, `tad q rulings --question a-script-that-declares-its-needs`

## 2. The shape: declared once, made true by each owner

```mermaid
flowchart TD
    prog["a program of ours, in Rust<br/>argenv: what it is given<br/>+ what it needs: commands, libraries,<br/>users, files, services, setup steps"]
    prog -->|"needs become depends"| pkg["its distro package<br/>(the conveyor: PKGBUILD, apk)"]
    prog -->|"users, files, steps become drop-ins"| drop["sysusers.d, tmpfiles.d,<br/>units that ask before they act"]
    pkg --> pm[("pacman / apk:<br/>owner of what is installed")]
    drop --> sd[("systemd:<br/>owner of users, files, services")]
    check["PROGRAM needs --check:<br/>ask each owner, say what is unmet"] -. asks .-> pm
    check -. asks .-> sd
    prog --- check
    cargo["cargo"] -. "crates only, never the system" .- prog
```

*What to see: no script and no new owner. The program says it once; each fact stays with the owner that already holds it.*

## 3. What was found

1. **The whole field, 136 tools by who makes a need true: only own stores make a script at home, as a second owner; capability names exist only in RPM; nobody made cargo the OS manager**
2. **Nobody made cargo an OS package manager: cargo tools check (system-deps), install on CI only (cargo-dist) or become a distro package (cargo-deb); no table maps a need to each distro's name**
3. **Our setup reinvents desired state three times by hand - osctrl's units, conveyor init-repo, the lab's idempotent scripts; argenv stops at the program's edge; pacman named 8 of 9 needs**

<details><summary>The whole field, 136 tools by who makes a need true: only own stores make a script at home, as a second owner; capability names exist only in RPM; nobody made cargo the OS manager</summary>

*Asked:* Every tool that lets a script, program or machine declare what it needs: who satisfies the need, and does any keep one owner per fact

136 tools that let a script, a program or a machine say what it needs, read on 2026-12-07 (the census, research/scripts-and-os-state/2026-12-07/census.jsonl; 133 from the survey, 3 weighed by hand), grouped by who makes the need true:

- **own-store** (44): Nix and Guix shebangs, pkgx, pixi and rattler, conda, Homebrew, mise, asdf, uv with PEP 723, JBang, Deno, Spack, NixOS, Guix System, Home Manager, Habitat.
- **distro-manager** (43): comtrya, metapac, decman, aconfmgr, rebos, system_env, rust-apt, alpm.rs, makepkg -s, dnf builddep, apt-get satisfy, Alpine's world file, Portage @world, dpkg selections, cloud-init, Kickstart, Ansible, Salt, Puppet/OpenVox, Chef/Cinc, CFEngine, mgmt, pyinfra, Propellor, Consfigurator.
- **container-or-image** (16): bootc, BlueBuild, mkosi, sysext, rpm-ostree, Image Builder, KIWI, Distrobox, Toolbx, Flatpak, Snap, AppImage, Apptainer.
- **distro-package** (14): cargo-deb, cargo-generate-rpm, cargo-aur, fpm, nFPM, equivs, RPM Requires, Debian Depends, PKGBUILD depends with ALPM hooks, systemd sysusers and tmpfiles shipped in a package.
- **checks-only** (14): system-deps, pkg-config, autoconf, CMake, Meson, which, command -v, scriptisto, Spack externals, Ignition.
- **reads-only** (5): osquery, pkgfile, nix-locate, AppStream what-provides, pacman -Qo.

What the whole field shows:
1. Only the own-store tools make a script truly at home (a shebang that names its programs and gets them) - each by being a second owner of programs beside the distro.
2. A need named by capability, not by package, exists widely only in the RPM family (pkgconfig(foo), /usr/bin/x, resolved by dnf5 and dnf builddep); elsewhere narrowly: Gentoo virtuals, AppStream provides, PackageKit WhatProvides. Every cross-distro tool writes names per manager by hand.
3. The machine's declared package list already exists inside distros: Alpine's /etc/apk/world (apk reconciles to it), Portage @world, dpkg selections.
4. In Rust, only rattler (conda), rust-apt and alpm.rs (bindings, no declaration format) and moonrepo's system_env (names per manager, by hand) satisfy anything; cargo script declares crates only and is nightly; rust-script accepts a system declaration and ignores it; system-deps only checks. Nobody has made cargo the OS's package manager.
5. Arch's own devblog (2026-08-09) prefers ALPM hooks that apply sysusers and tmpfiles over install scriptlets: the distro itself moving setup from scripts to declared drop-ins.
6. This year Butane was archived into Ignition, and pacdef archived in favour of metapac.

Ruled by group: distro-package, checks-only and reads-only adopted; own-store, distro-manager and container-or-image learned. Not read: dcli's and cfgd's scope, cdist's primary repository, release dates of the RPM, Debian policy and preseed manuals; whether any tool maps one command or library to every distro's package (Repology not tried).

*Material:* [research/scripts-and-os-state/2026-12-07/](../../research/scripts-and-os-state/2026-12-07/)

Ask: `tad q row --id needs-field-2026-12-07`

</details>

<details><summary>Nobody made cargo an OS package manager: cargo tools check (system-deps), install on CI only (cargo-dist) or become a distro package (cargo-deb); no table maps a need to each distro's name</summary>

*Asked:* Has anyone made OS-wide package management through cargo, or let a script or program declare and satisfy the programs and system state it needs - and in how many ways?

world.md. No. Cargo's own script support is still nightly (cargo#12207, rust#148051 open) and declares crates only; a 2019 internals thread asking for system dependencies in Cargo.toml closed with no outcome. Around cargo: system-deps checks libraries through pkg-config and can build or download one, never calling apt, dnf or pacman; cargo-dist installs apt, Homebrew or Chocolatey packages, but on CI build machines; cargo-deb and cargo-generate-rpm turn the crate into a distro package whose dependencies the distro satisfies (cargo-deb also carries units, sysusers and tmpfiles). Programs that do install declared state - comtrya (Rust), metapac (Rust), Ansible - write each package name per distro by hand: Ansible's docs say it 'will not translate them'. Scripts are truly at home only where a store owns their programs: Nix and Guix shebangs, pkgx, pixi, Homebrew - each a second owner of programs beside the distro. The distro itself can resolve a need by capability (dnf5: binaries, files, pkgconfig(); apt-get satisfy; Gentoo virtuals; PackageKit WhatProvides; AppStream provides; pacman -Qo/-F), but no published table maps a command or library to each distro's package. Five ways, by who makes the need true: an own store, the distro's manager driven by name, a distro package built from the declaration, a container or image, or a check alone. Arch will not enable or set up anything at install ('does not add automation features').

*Material:* [research/scripts-and-os-state/2026-12-07/](../../research/scripts-and-os-state/2026-12-07/)

Ask: `tad q row --id nobody-made-cargo-an-os-package-manager`

</details>

<details><summary>Our setup reinvents desired state three times by hand - osctrl's units, conveyor init-repo, the lab's idempotent scripts; argenv stops at the program's edge; pacman named 8 of 9 needs</summary>

*Asked:* Where does the tension live in our own work, and what does our machine already answer?

ours.md and measures.md. osctrl's first start on main is eleven hand-run commands (Arch sets nothing up at install); this is where Guile slipped in. Its open PR #6 turns each step into a systemd oneshot that asks the fact's owner whether it is done (ConditionPathExists on PG_VERSION; ExecCondition asking osctrl-cli-db) and acts only if not, with osctrl.target as one switch - declared state, no script, no new language; the checks are still CLI exit codes. The conveyor's init-repo is a plan-check-apply engine written in Rust for one purpose; the lab machine's setup is idempotent scripts and lab.toml. Three reconcilers by hand. argenv declares what a program is given (arguments, environment), not what it needs (commands, libraries, users, files, services). Measured on the lab machine: cargo script refused on stable cargo 1.100.1; rust-script 0.36 accepted a declared system need and ignored it; pacman, the owner of installed files, named the package for 8 of 9 of osctrl's needs (pacman -Qo), the ninth unanswerable without the files database, which needs root to fetch.

*Material:* [research/scripts-and-os-state/2026-12-07/](../../research/scripts-and-os-state/2026-12-07/)

Ask: `tad q row --id our-setup-reinvents-the-reconciler`

</details>

## 4. The decision

**A program declares its needs once, in Rust (argenv grown); each is made true by its fact's owner - distro package, systemd drop-ins - and checked by asking; no setup scripts; cargo stays crates-only** (`2026-12-07-needs-declared-once-made-true-by-their-owners`, 2026-12-07)

A program of ours says what it needs **once, in Rust**: argenv grows from what a program is given (arguments, environment) to what it needs - commands, libraries, users, files, services, setup steps. Each need is **made true by the owner of that fact**, never by a script and never by a new owner:

- commands and libraries become the depends of the program's own distro package (the conveyor: PKGBUILD, apk), named by capability where the distro can resolve it (a command, a library's pkg-config name, a file), else by package;
- users, files and setup steps become systemd drop-ins shipped in that package - sysusers.d, tmpfiles.d, and units that ask the fact's owner before they act (osctrl-arch PR #6's shape);
- `PROGRAM needs --check` asks each owner (pacman -Qo, pkg-config, systemd) and names what is unmet, before the program runs.

Cargo stays the owner of crates and nothing else: OS-wide package management through cargo is rejected. Nix stays on the lab machine for one-off tools, never as the owner of the system. The failing test lives in argenv's repository (backlog argenv-declares-needs, raised to the Top); a machine's setup as units, not scripts, is proposed to the Top and ideal-agent (setup-is-units-not-scripts).

*Why.* The author's turn (2026-12-07): most of an OS's setup is done by scripts, yet no script can require and satisfy what it calls, because no shell is at home in its distro; would cargo as the OS's package manager make sense, and has someone done it. The census of 136 tools shows only the tools with a store of their own make a script at home - Nix and Guix shebangs, pkgx, uv, JBang, Deno - each by being a second owner of programs beside the distro, so "is X installed" gets two answers. Nobody has made cargo the OS's package manager: a 2019 internals thread ended with no outcome; cargo script declares crates only and is still nightly; rust-script accepts a system need and ignores it (measured); system-deps only checks; Ansible "will not translate" names, and every cross-distro tool writes them per manager by hand. What keeps one owner is already here: the distro package (cargo-deb, cargo-generate-rpm, our conveyor), systemd's sysusers and tmpfiles (which Arch's devblog of 2026-08-09 prefers to install scriptlets), and asking the owner (pacman -Qo answered 8 of 9 of osctrl's needs). Our own setup - osctrl's first start, conveyor init-repo, the lab machine's idempotent scripts - reinvents a reconciler three times by hand. RPM's pkgconfig() and file provides show needs can be named by capability.

<details><summary>What was weighed and not chosen</summary>

- **OS-wide package management through cargo** (a crate that is a system package, cargo installing them) - a second owner of what is installed, unknown to pacman; nobody has done it, the one discussion ended without an outcome, and cargo's own vision (2026-08) does not mention it.
- **Nix or Guix shebangs as how our scripts run** - the most finished way, but a second store and owner beside the distro; kept for one-off tools on the lab machine.
- **A store of our own** (pkgx-, conda- or Homebrew-like, or rattler from Rust) - the same second owner, built by us.
- **A table of names per distro** (comtrya, metapac, system_env, Ansible, Salt) - keeps the distro as owner but names written by hand per manager; read for what each distro calls a thing, not adopted as the declaration.
- **Configuration management pushing state** (Ansible, Puppet, Chef, mgmt) - a third party converging the machine; deleting a declaration removes nothing, so the machine drifts from what was said.
- **Containers or images for the machine's state** (bootc, mkosi, Distrobox) - right for a separate world, not for the machine itself; /var stays outside.
- **A scripting language that is "at home"** (a better shell, a Lisp) - no language owns the facts; the need must reach the owner.
- **Keep setup scripts, made idempotent** - what we do now: each script re-asks what an owner already answers, three reconcilers by hand.

</details>

*Binds:* argenv, the conveyor, osctrl-arch, the lab machine's setup, one-research - proposals to their owners through the Top.

*Still uncertain.* Naming a need by what it provides (a command, a library) rather than by package name works widely only in Fedora-family distributions; on Arch it is not yet measured. Nix stays for one-off tools, and this decision binds other projects only once their owners accept the proposals.

## 5. Next, and what proves each done

| Step | Waits on | Proof |
|---|---|---|
| argenv grows from what a program is given to what it needs: commands, libraries, users, files, services, setup steps - declared once in Rust, emitted as package depends and systemd drop-ins, checked by PROGRAM needs --check | argenv's owner, through the Top | test still to write, in argenv's repository, in Rust: a program declaring a command and a library it needs, one absent, gets from needs --check the unmet one named with its owner (pacman -Qo / pkg-config), before it runs - fails until argenv declares needs |
| Propose to the Top and ideal-agent: a machine's setup is units that ask the fact's owner before they act, shipped in packages (osctrl-arch PR #6's shape), never a setup script | - | the proposal sent to the Top, and its answer recorded as a turn or decision here |
| Measure whether needs named by capability resolve on Arch: of our programs' commands and libraries, how many map to one package through pacman -F or pkgfile | root on the lab machine for pacman -Fy, on the author's go | a research row with the count: needs resolved to exactly one package, to several, to none |

Ask: `tad q next --about a-script-that-declares-its-needs`

## 6. Where it came from

*The author, 2026-12-07T04:45:11+01:00:* "the research feels a bit shallow. another tension and resolution to add is resoning about scripts. scripts are considered one-offs when in reality most of the os setup is done with them, yet no scripting language has a proper os state regards, like a package system integration. i mean we write a script in bash and we call cli'es of abc, bcd, blabla, yet the script cannot guarantee and require as a dependency and satisfy them as a dependency because shells are not "at home" even when they are used with one specific distro. same with rust, rust-script when we depend on a program outside of cargo crates, and a consideration falling out from it, would it make sense to make packagemanagment os wi ..." (`tad q row --id 2026-12-07-044511`)

<details><summary>The 45 sources, each with what was taken and the day it was read</summary>

- [Ansible ansible.builtin.package](https://docs.ansible.com/ansible/latest/collections/ansible/builtin/package_module.html) - Read 2026-12-07: 'this module will not translate them per distribution' (libyaml-dev vs libyaml-devel)
- [On Arch Linux scripts and hooks](https://devblog.archlinux.page/2026/on-scripts-and-hooks/) - Read 2026-12-07 (posted 2026-08-09): Arch prefers ALPM hooks that apply sysusers and tmpfiles over install scriptlets
- [Arch Linux wiki: Arch Linux; Systemd; PKGBUILD](https://wiki.archlinux.org/title/Arch_Linux) - Read 2026-12-07: Arch 'does not add automation features such as enabling a service simply because the package was installed'; no systemd presets by default; post_install is for printed notes; ALPM hooks apply sysusers and tmpfiles (20-systemd-sysusers.hook)
- [argenv README](https://github.com/argenv-opencommons/argenv) - Read 2026-12-07: one Rust declaration is at once a program's contract entry, its typed accessor and a compile-checked symbol, so the published contract cannot drift from the code
- [awesome-sysadmin](https://github.com/awesome-foss/awesome-sysadmin) - Read 2026-12-07: configuration management, build and packaging sections; gave CINC, OpenVox, Rudder, Lmod, EasyBuild
- [bootc documentation: introduction](https://bootc.dev/bootc/) - read 2026-12-02: transactional in-place OS updates using OCI images; systemd stays pid 1; default backend ostree, composefs backend required for sealed images; CLI and API called stable.
- [bootc GOVERNANCE.md, README and bootc-status(8)](https://raw.githubusercontent.com/bootc-dev/bootc/main/GOVERNANCE.md) - read 2026-12-02: CNCF Sandbox project with maintainers and voting; bootc status emits YAML or JSON with --format-version and warns never to parse the human-readable form.
- [cargo-deb README and systemd.md](https://github.com/kornelski/cargo-deb) - Read 2026-12-07: depends = $auto via dpkg-shlibdeps; carries systemd units, sysusers and tmpfiles; enables and starts units by default; 3.8.0 2026-09-01
- [cargo-dist config reference: dependencies](https://axodotdev.github.io/cargo-dist/book/reference/config.html) - Read 2026-12-07: [dist.dependencies.apt|homebrew|chocolatey] with stage build/run; installed on CI build machines; at run time only the Homebrew installer carries them; 0.34.0
- [cargo-generate-rpm](https://github.com/cat-in-136/cargo-generate-rpm) - Read 2026-12-07: [package.metadata.generate-rpm.requires]; auto-requires via find-requires or ldd; 0.21.1 2026-10-17
- [cargo#12207: cargo script tracking issue; rust#148051 Stabilize Frontmatter](https://github.com/rust-lang/cargo/issues/12207) - Read 2026-12-07: open, S-waiting-on-feedback; rust#148051 open (blocked since 2026-05-17); cargo script nightly-only, crates only; a 2026 project goal
- [comtrya](https://github.com/comtrya/comtrya) - Read 2026-12-07: Rust; manifests declare packages, users, groups, files, commands through 14 providers; per-OS variants by hand, no name mapping; comtrya-lib 0.13.0 on crates.io; pushed 2026-12-01
- [Package conveyor README: init-repo](https://github.com/linux-package-distribution-oco/conveyor) - Read 2026-12-07: conveyor init-repo OWNER/NAME: in order, each step checked first, the whole plan shown, refused before anything changes if a check fails; without now it changes nothing
- [crates.io API: nickel-lang, nickel-lang-core, serde_dhall, osquery-rust-ng, cargo_metadata](https://crates.io/) - read 2026-12-02: nickel-lang 2.2.0 described as stable library interface (2026-06), nickel-lang-core 0.19.0, serde_dhall 0.13.0 (2025-09), osquery-rust-ng 2.0.0 (2025-12), cargo_metadata 0.23.1.
- [dnf5 specs(7); apt-get satisfy; Gentoo virtual packages](https://dnf5.readthedocs.io/en/latest/misc/specs.7.html) - Read 2026-12-07: dnf5 matches a spec against name, Provides, file provides and binaries in /usr/bin; pkgconfig(foo); apt-get satisfy takes raw dependency strings; Gentoo virtual/editor
- [GitHub API: releases, tags, commits and licence fields for the listed repositories](https://api.github.com/) - read 2026-12-02: latest release or commit dates and SPDX licence labels for nix, nixpkgs, mobile-nixos, systemd, osbuild, bootc, osquery, talos, os-tools, cue, nickel, kcl, pkl, dhall, dt-schema, composefs, ostree, mkosi, buck2, bazel, drgn, steampipe, ignition, snapd, dinit, s6-rc, finix, NixNG, fleet, zephyr, libcamera and others.
- [Codeberg API: guix/guix repository, tags and commits](https://codeberg.org/api/v1/repos/guix/guix) - read 2026-12-02: non-mirror repository on Codeberg, latest commit 2026-12-02, latest tag v1.5.0 dated 2026-01-21.
- [Guix Consensus Documents 001 (GCD process) and 002 (Codeberg migration)](https://codeberg.org/guix/guix-consensus-documents) - read 2026-12-02: GCD 001 accepted (deliberation 2025-01-22) defines the decision process; GCD 002 accepted 2025-05-07 moves repositories, issues and patches to Codeberg; documents 001-008 are listed.
- [GNU Guix Reference Manual source (doc/guix.texi, master)](https://codeberg.org/guix/guix/raw/branch/master/doc/guix.texi) - read 2026-12-02: services are connected by extensions forming a DAG; guix system extension-graph and shepherd-graph emit Dot or other backends; G-expressions stage build code; aarch64-linux supported; image types include pine64, pinebook-pro, rock64, novena.
- [Invoking guix shell; guix time-machine](https://guix.gnu.org/manual/devel/en/html_node/Invoking-guix-shell.html) - Read 2026-12-07: #!/usr/bin/env -S guix shell pkgs -- interp; manifest.scm picked up; the kernel's 127-byte shebang limit; time-machine pinning, first run 'can be expensive'; packages only
- [Ignition README](https://raw.githubusercontent.com/coreos/ignition/main/README.md) - read 2026-12-02: applies a JSON config in the initramfs on first boot (partitions, filesystems, files, units, users); Butane YAML transpiles to it; used by Fedora CoreOS, RHCOS, Flatcar, MicroOS.
- [metapac](https://github.com/ripytide/metapac) - Read 2026-12-07: Rust; TOML package lists for 21 backends; sync and clean; names per backend; pushed 2026-11-15
- [Census of tools that let a script or a machine declare what it needs (133 rows, JSON Lines)](https://github.com/grenudi/one-research/blob/main/research/scripts-and-os-state/2026-12-07/census.jsonl) - Read 2026-12-07: 133 tools with who satisfies the need (own store, distro manager, distro package, image, checks only, reads only), purpose, maturity, last release; from the GitHub, Codeberg, salsa, gitlab.archlinux, Alpine GitLab, Hackage APIs
- [nix env shell (Nix 2.36 manual)](https://nix.dev/manual/nix/2.36/command-ref/new-cli/nix3-env-shell) - Read 2026-12-07: the new-CLI shebang form; 'experimental and its interface is subject to change'
- [nix-shell manual 2.36: use as a #!-interpreter](https://nix.dev/manual/nix/2.36/command-ref/nix-shell) - Read 2026-12-07: #!/usr/bin/env nix-shell then #! nix-shell -i bash -p ... -I nixpkgs=...; satisfies programs and libraries into /nix/store; unpinned without -I
- [NixOS manual source: Activation script](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/doc/manual/development/activation-script.section.md) - read 2026-12-02: the activation script is a bash script built from string snippets with deps ordering, executed on every boot and switch.
- [NixOS Manual (26.05)](https://nixos.org/manual/nixos/stable/) - read 2026-12-02 (first 100k characters only): definitions without a declaration are errors, list definitions merge, mkForce resolves conflicts, nixos-option reports the merged value.
- [NixOS manual source: Modular Services](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/doc/manual/development/modular-services.md) - read 2026-12-02: status in development since 25.11; system.services.<name> is attrsOf submodule with a portable module (process.argv) and a systemd-specific module; other service managers can declare their own options.
- [nixpkgs nixos/modules/system/service/README.md (design decision log)](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/system/service/README.md) - read 2026-12-02: records the naming choices, no enable option for now, all process options under a process tree; portable directory holds service.nix and config-data modules.
- [osctrl-arch: README first start, and PR 6 osctrl.target](https://github.com/grenudi/osctrl-arch/pull/6) - Read 2026-12-07: main's README first start is eleven hand-run commands; open PR 6 turns each into a systemd oneshot unit that skips what is done (ConditionPathExists, ExecCondition asking osctrl-cli-db), osctrl.target as one switch; proven in a clean Arch container
- [osctrl-arch: osctrl for Arch Linux](https://github.com/grenudi/osctrl-arch) - read 2026-12-07: osctrl and osquery from a signed pacman repository, one machine watching itself on 127.0.0.1; osqueryd enrolled as osctrl-osqueryd.service
- [osquery: creating tables and the SDK](https://osquery.readthedocs.io/en/stable/development/creating-tables/) - read 2026-12-07: one table plugin per OS subsystem whose generate() builds rows at query time from the query's constraints; required columns; extensions as separate processes over Thrift; no Rust SDK; read-only, point-in-time, joins but no references
- [osquery PR 9035: Add a pacman_packages table](https://github.com/osquery/osquery/pull/9035) - read 2026-12-07: merged 2026-08-13, in 5.24.0 and later; reads pacman's local desc files, no libalpm; columns name, version, source, install_reason and others; no depends, no file list. Closes issue 6477 (open since 2020)
- [osquery-rust-ng: osquery extensions in Rust](https://github.com/withzombies/osquery-rust) - read 2026-12-07: crate 2.0.0, last push 2026-01-15, 9 stars, 5 recent downloads - alive but barely used; the official SDKs are Go (pushed 2026-06-30) and Python (pushed 2024-07)
- [osquery docs: SDK and extensions](https://osquery.readthedocs.io/en/stable/development/osquery-sdk/) - read 2026-12-02: extensions are separate processes registering tables, config and logger plugins over Thrift on a UNIX socket; Python and Go bindings linked, any Thrift language possible.
- [osquery repository: specs directory, LICENSE, foundation repository](https://github.com/osquery/osquery/tree/master/specs) - read 2026-12-02: 56 cross-platform, 46 Linux and 57 POSIX .table specs; licence Apache-2.0 OR GPL-2.0-only; AArch64 CI badge; an osquery/foundation repository holds a charter.
- [PackageKit WhatProvides / InstallProvideFiles; AppStream provides](https://www.freedesktop.org/software/appstream/docs/chap-Metadata.html) - Read 2026-12-07: PackageKit WhatProvides values are backend specific; session InstallProvideFiles is interactive; AppStream <provides><binary>/<library> and appstreamcli what-provides: the one cross-distro vocabulary, only for components with metainfo
- [pixi, Homebrew Brewfile, Distrobox assemble, flox](https://docs.brew.sh/Brew-Bundle-and-Brewfile) - Read 2026-12-07: Brewfile installs (bundle install), checks (bundle check), removes the unlisted (cleanup --force), restart_service; pixi installs conda-forge per project, [system-requirements] deprecated; distrobox additional_packages and init_hooks run every start; flox [install] and [services] from Nixpkgs
- [pkgx: scripting](https://docs.pkgx.sh/pkgx/scripting.md) - Read 2026-12-07: #!/usr/bin/env -S pkgx +openssl deno run; programs from pkgx's own collection; a pkgx shebang is 'somewhat limiting'; 2.11.1
- [Rust internals: External dependencies in declarative format (2019)](https://internals.rust-lang.org/t/external-dependencies-in-declarative-format/9372) - Read 2026-12-07: Fedora's Rust packager asked for system dependencies in Cargo.toml; suggestions of an RFC, a subcommand, metabuild; auto-closed 2019-05-09 with no outcome
- [system-deps crate documentation](https://docs.rs/system-deps/latest/system_deps/) - Read 2026-12-07: [package.metadata.system-deps] probed via pkg-config in build.rs; checks, can build or download a library, never calls the OS package manager; 10.0.0 2026-12-04
- [system_env crate (moonrepo proto)](https://github.com/moonrepo/proto/tree/master/crates/system-env) - Read 2026-12-07 in source (deps.rs, pm.rs; crate 0.12.0 2026-11-23): SystemDependency names a package per manager - apt, dnf, pacman, apk, brew, pkg, choco, scoop - written by hand; proto installs them while building tools
- [numtide system-manager](https://github.com/numtide/system-manager) - Read 2026-12-07: NixOS modules (packages, /etc files) applied on Ubuntu or Debian; other distros only with allowAnyDistro, unsupported; existing files block activation; pushed 2026-12-07
- [systemd sysusers.d, tmpfiles.d, sysext](https://www.freedesktop.org/software/systemd/man/latest/sysusers.d.html) - Read 2026-12-07: users, groups, files and directories declared as drop-ins; sysext/confext overlay images on /usr and /etc
- [Comparison of open-source configuration management software](https://en.wikipedia.org/wiki/Comparison_of_open-source_configuration_management_software) - Read 2026-12-07: gave cdist, Consfigurator, Rex, Bcfg2 and others

</details>

