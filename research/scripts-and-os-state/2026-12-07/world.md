# How the world lets a script or program say what it needs (read 2026-12-07)

Every way found for a script or a program to declare the programs, libraries and system state it needs: what
the declaration looks like, whether it installs (satisfies) or only checks, and where it broke. Read from the
projects' manuals, repositories (GitHub API) and crates.io on 2026-12-07.

## Scripts that bring their own programs

| Way | Declaration | Satisfies? | Where it broke |
|---|---|---|---|
| Nix shebang (stable CLI) | `#!/usr/bin/env nix-shell` then `#! nix-shell -i bash --pure -p curl jq -I nixpkgs=<tarball of a commit>` | yes: fetches or builds into /nix/store; programs and libraries only, no users, files or services | many systems pass one shebang argument, hence the second `#!` line; without `-I` it follows NIX_PATH/channels, unpinned; PR #5088 (2024) changed how relative `-E` paths resolve |
| Nix shebang (new CLI) | `#! /usr/bin/env nix` then `#! nix shell nixpkgs#hello --command bash` | yes | the 2.36 manual: "experimental and its interface is subject to change" |
| Guix shebang | `#!/usr/bin/env -S guix shell python python-numpy -- python3`; `manifest.scm` beside it is picked up; pin with `guix time-machine -C channels.scm` | yes: packages only; users and services belong to `operating-system` | the kernel's 127-byte shebang limit; the first time-machine run "can be expensive" |
| pkgx (Rust) | `#!/usr/bin/env -S pkgx +openssl deno run` | yes, from pkgx's own collection into its own prefix | its docs: a pkgx shebang is "somewhat limiting"; not the distro's packages |
| pixi (conda-forge) | `pixi.toml [dependencies]`, `pixi exec --spec ...` | yes, per project, locked | conda-forge, not the distro; `[system-requirements]` deprecated, only constrains the solver |
| Homebrew Brewfile | `brew "postgresql@16", restart_service: true` | `brew bundle install` installs; `check` only checks; `cleanup --force` removes what is not listed | Homebrew's own tree, not the distro's |
| Distrobox assemble | `additional_packages="git vim tmux"`, `init_hooks` | yes, inside a container | hooks "run every time container starts" |
| flox, devbox, devenv | `[install] ripgrep.pkg-path = "ripgrep"`, `[services]` | yes, from Nixpkgs per project | a Nix beside the distro |
| Babashka `bb.edn` | `:deps`, `:pods` | JVM libraries and pods only | no OS programs |

## Rust and cargo

| Tool | What it declares | Satisfies? | State, limit |
|---|---|---|---|
| cargo script (`-Zscript`, frontmatter) | crates | crates only | still nightly: cargo#12207 open (S-waiting-on-feedback), frontmatter stabilization rust#148051 open and blocked since 2026-05-17; a 2026 project goal |
| rust-script | crates | crates only | 0.36.0 (2025-08); a system declaration in its manifest is accepted and ignored (measures.md) |
| system-deps | `[package.metadata.system-deps] glib = { name = "glib-2.0", version = "2.64" }` | checks through pkg-config at build; can build or download the library, never calls apt, dnf or pacman | 10.0.0 (2026-12-04); versions follow pkg-config, not semver |
| cargo-deb | `depends = "$auto"` (dpkg-shlibdeps on the binary), systemd units, sysusers and tmpfiles files | the crate becomes a .deb; apt satisfies | 3.8.0 (2026-09-01); enables and starts units by default, the Debian habit |
| cargo-generate-rpm | `[package.metadata.generate-rpm.requires]` | becomes an .rpm | 0.21.1 (2026-10-17) |
| cargo-aur | writes a PKGBUILD | - | 1.7.1 (2024-03), stale |
| cargo-dist | `[dist.dependencies.apt] cmake = '*'`, also homebrew and chocolatey, `stage = ["build","run"]` | installs, but on CI build machines; at run time only the Homebrew installer carries them | 0.34.0 (2026-11-02) |
| cargo-binstall | prebuilt Rust binaries | Rust binaries only | 1.29.0 |

A 2019 Rust internals thread ("External dependencies in declarative format", started by Fedora's Rust
packager) asked for system dependencies in Cargo.toml; it closed with no outcome, and no RFC followed. No crate
was found that installs OS packages from Cargo.toml metadata.

## Rust programs that do install system state from a declaration

| Tool | Declares | How | Limit |
|---|---|---|---|
| comtrya (and comtrya-lib) | packages, users, groups, files, commands | 14 providers; YAML/TOML manifests | per-OS variants written by hand; no name mapping; no default provider for Alpine |
| metapac | packages per backend (21 backends) | TOML lists; sync and clean | names written per backend; `clean` with empty lists would remove everything |
| numtide system-manager | NixOS modules (`environment.systemPackages`, `/etc` files) on Ubuntu or Debian | Nix | other distros only with `allowAnyDistro`, "unsupported and untested"; existing files such as `/etc/nix/nix.conf` block activation |

## Declared system state

| Way | Declares | Note |
|---|---|---|
| systemd sysusers.d, tmpfiles.d, units | users and groups; files, directories, modes; services, oneshots, conditions | Arch's systemd package ships ALPM hooks that apply sysusers and tmpfiles when a package installs such files |
| systemd-sysext / confext | overlay images on /usr, /opt or /etc | systemd v263 |
| Ansible `package` | a package name | its docs: "this module will not 'translate' them per distribution" (libyaml-dev vs libyaml-devel) |
| NixOS modules, Guix `operating-system` | the whole system as one value | the complete form; state outside the store is still the program's |
| osquery | the read side: packages, units, users, processes as tables | present on the lab machine |

## Asking the distro by capability

| Way | Asks | Note |
|---|---|---|
| dnf5 | a spec matched against name, Provides, file provides, and binaries in /usr/bin | `dnf install 'pkgconfig(foo)'`; Fedora guidelines say build deps "SHOULD" be `pkgconfig(foo)` |
| apt-get satisfy | raw dependency strings | `apt-get satisfy "foo" "baz (>> 1.0) | bar (= 2.0)"` |
| Gentoo virtuals | a virtual package any of several satisfy | `virtual/editor` |
| PackageKit | `WhatProvides` (values "backend specific"); session `InstallProvideFiles` | interactive, desktop-oriented |
| AppStream | `<provides><binary>` and `<library>`; `appstreamcli what-provides` | the one cross-distro vocabulary for "provides a binary or library", only for components with metainfo |
| pkgfile, nix-locate | command or file to package | per distro; pkgfile is on the lab machine |

No published table maps a command or library name to each distro's package (Repology groups by project; its
API timed out on 2026-12-07).

## The five ways it could be made

1. A store that owns its packages beside the distro - Nix or Guix shebangs, system-manager.
2. A collection of one's own - pkgx, pixi, Homebrew.
3. Drive the host's manager with names written per backend - comtrya-lib, metapac, Ansible `package`.
4. Ask the distro by capability ("command X", "library Y") and let it resolve - dnf5 provides, apt-get satisfy,
   PackageKit, AppStream, pkgfile.
5. Become a distro package, with state as drop-ins - cargo-deb, cargo-generate-rpm, sysusers/tmpfiles/units,
   ALPM hooks. This is what osctrl-arch did (ours.md).
