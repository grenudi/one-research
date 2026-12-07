# The Lisps and the declared-OS systems in practice: who runs them, where they broke (read 2026-12-07)

Past versions and stars: what each candidate takes in practice, which real systems run it, and where it broke for
its users - from maintainers' own words, surveys, post-mortems and audits, all read on 2026-12-07. The lead
re-read the Carp commit counts per year and Helix's last release through the GitHub API.

## Steel

- **Users.** Its main user is Helix pull request #8675 (Steel as the plugin system): open since 2023-10-31,
  338 comments, 503 commits. archseer, 2026-06-10: merge workspace trust, "cut a release then land this PR right
  afterwards"; workspace trust v2 merged 2026-06-20; Helix has not released since 25.07.1 (2025-07-18), so the
  PR waits on a release. Beyond Helix: gantz (nannou-org; visual node graphs compiled to Steel), scooter-core
  (an optional feature for a Helix plugin), and small crates - 32 reverse dependencies on crates.io.
- **Why Scheme and not WASM or Lua** (archseer, Helix discussion #3806, 2023-08-10): Scheme is small enough that
  "we can own the compiler and the VM"; WASM means a very large ABI with no cross-language memory layout,
  "importing projects orders of magnitude bigger than the editor"; compiled plugins force Rust and long compiles.
- **Where it is thin.** No sandbox yet (pascalkuthe, 2023-12-07: "right now there are no restrictions what a VM
  can do"). No published speed against Lua or Rhai. Rust values cross by clone, not by reference ("Embedding
  functions that take self must take by value"); the dylib path rests on `abi_stable`, last released 2023-10-12.
  Open issues: stack traces on error, a numeric tower, an ABI-instability panic (closed).

## Carp and Metacarp

- **Users: none in production.** Svedäng, 2022-07-14 (Serokell): "I have not yet made an actual finished game
  with Carp"; only game-jam games.
- **The stall, counted:** commits on master per year - 2022: 36, 2023: 3, 2024: 3, 2025: 3, 2026: 98 (mostly
  hellerve and sqrew). No maintainer has said why it went quiet.
- **Open for years:** "Complex case leads to free before allocation" (2020, a hole in the ownership checker),
  no threading or concurrency plan (2021), recursive data types (2019), no LSP.
- **Why Metacarp** (Heller, 2026-09-12): not a complaint about the Haskell compiler ("served us well for about a
  decade") but phases as libraries with structured results, a persistent session (one notebook cell from ~30 s
  to ~200 ms), LLVM and a JIT. Its stated limits: deletes "scope-based rather than liveness-based",
  cross-compilation "mostly an aspiration", "not 100% compatible yet".

## Guix

- **Who runs it** (Guix-HPC report 2025, 2026-02-06): UTHSC's 16-node "Octopus" pangenomics cluster run by its
  users; Inria's PlaFRIM and Grid'5000; CINES Adastra planned. Big centres (LUMI, MeluXina, Vega) run `guix
  pack` tarballs or Apptainer images instead - their administrators resist a root daemon.
- **Where it broke** (Guix user survey, ~900 answers, 83 who stopped; results 2025-01-16): maintenance too
  time-consuming; missing drivers (most comments) and proprietary software (CUDA, MKL); `guix pull` too slow ("Nix
  is slow, but nowhere near as slow as Guix"); "Core functionality was not reliable enough for a server operating
  system (shepherd, logging, system rollback)"; the email-and-Emacs contribution flow, patches left unreviewed.
- **Since:** moved to Codeberg (797 open pull requests, 1,209 open issues seen 2026-12-07); nonguix active.

## NixOS

- **Named users:** Replit (a ~6 TB Nix store for all user containers, served by tvix-store over FUSE; paid for
  the local overlay store), Mercury, MSF in the field (FOSDEM 2025).
- **Where it broke:** flakes still experimental upstream (Nix 2.36.0, 2026-11-19); Determinate Nix declared them
  stable on its own (2025-03), with backlash. Governance: Dolstra stepped down from the board (2024), the
  moderation team resigned (2025-10), the Nixpkgs core team disbanded after ten months (2026-08-07: the Steering
  Committee "lacks a native instinct for the delegation envisioned by the constitution"). Forks: Lix (active),
  Determinate Nix 3.24.5 (2026-12-04), Auxolotl (archived 2024). A user's leaving post (Karl Voit, 2025-08-30):
  NumPy shells broken by upgrades, a firmware boot loop where "the Nix rollbacks are worth nothing".

## The OS as one declared value, and the state it does not hold

| Model | Data outside the store | One concrete failure |
|---|---|---|
| NixOS activation | `/var` left alone; `system.stateVersion` pins database versions and must never change after install | a PostgreSQL major upgrade needs "a downtime and a few imperative steps"; a changed stateVersion can lose data |
| Guix reconfigure | the same | running services are not restarted until `herd restart`; roll-back changes the profile and bootloader, services only after a reboot; downgrades refused for stateful services |
| bootc, image-based | `/etc` 3-way merged; `/var` like a volume | `/var` content in an image is "unpacked only from the initial image"; later image changes to `/var` never apply - the fix is tmpfiles.d |
| Ansible, converging | only what is listed is enforced | deleting a user task removes nothing; it takes `state: absent`, so the machine drifts from what was declared |

Every model hands the state that matters most - databases, users' data - back to imperative steps.

## Rust-native attempts at the Nix and Guix model

| Project | State | What stopped it |
|---|---|---|
| Snix (fork of Tvix, 2025) | commits through 2026-12-04, no releases, NLnet-funded; its store runs at Replit | its own page: "no full-featured drop-in replacement for Nix... yet"; no stable API |
| Tvix | mirror pushed 2026-11-29 | split over "differing priorities" |
| Organist (Nickel) | last real commit 2024-11 | development environments only, still needs Nix with flakes |
| nix-rs | archived into omnix | a wrapper of the Nix CLI |
| system-manager | active | configured in Nix; breaks on unmanaged /etc files |

## Clojure with Datomic, Coalton, Janet, Racket

- **Datomic at Nubank:** 2020 - ~600 engineers, 2.7M lines of Clojure, 500 services, 2,300 Datomic databases;
  2024 (Jepsen) - ~94M users, Datomic the system of record for "almost all" products. Jepsen (2024-05-15) found
  the core safety claims hold, but operations inside one transaction act as if concurrent (two identical
  compare-and-sets both succeed; two increments collapse into one); Datomic dropped its "single-writer" wording.
  Source still closed.
- **Coalton:** its README says "used in production to build defense and quantum computing software"; the public
  part is discrete compilation in quilc, credited to HRL Laboratories' quantum group; a small part of quilc.
- **Janet:** hobby and tool users (Bauble, jwno, Joy); no company found.
- **Racket:** Naughty Dog used it for Uncharted 2 scripting (GDC 2009); Hacker News moved Arc from Racket to SBCL
  in 2024 for speed and multiple cores.

## What it would take for us

- Steel: pin 0.8.x in process, register our types by value, avoid the dylib path, build our own sandbox, accept
  pre-1.0 churn.
- Carp or Metacarp: a C emitter behind FFI with one or two maintainers; we would be its first production user.
- Guix: Guile, slow pulls, nonguix for phone firmware, Shepherd instead of systemd - against mainline Linux and
  systemd as we run them.
- NixOS: usable as a builder, not as our model; flakes experimental upstream, governance unsettled, `/var` ours
  anyway.
- Datomic's model: take the idea (datoms, history) in Rust; the product is JVM and closed.
