# The pasted talk's claims, checked (2026-12-07)

Each claim of the talk the author pasted that this research leans on, against its source, read 2026-12-07.

| Claim in the talk | Verdict | What the source says |
|---|---|---|
| Carp compiles to C, with no GC, inferred static types and ownership/borrow checking | true | Carp README: "no garbage collector or VM", "Inferred static types", "Ownership tracking"; MetaCarp README: ownership and borrow checking |
| Carp now has a self-hosting compiler in Carp, MetaCarp | true | cyberwitchery/metacarp: "Status: self-hosting", byte-identical rebuild; v0.0.3 2026-10-24 |
| MetaCarp is ~42,000 lines | true | its README: "roughly 42,000 lines of compiler" |
| MetaCarp is split into libraries (carp-source, carp-surface, carp-types, carp-ir, carp-session) | true | they are among its phase libraries |
| MetaCarp was built by Veit Heller and Erik Svedäng | partly | Veit Heller (hellerve) is its author, 407 of ~430 commits, and announced it 2026-09-12; Erik Svedäng is not among its contributors nor named in its README or the announcement |
| Guix has ~20k+ packages | false (too low) | Repology: 33,659 packages, 32,207 projects |
| Nixpkgs has ~80k+ packages | false (too low) | Repology: nix_unstable 151,193 packages, 121,273 projects |
| Nix store paths: SHA-256 truncated to 160 bits, 32 characters | partly | the Nix manual: the SHA-256 hash "compressed to 160 bits" (the manual says compressed, not truncated; how was not read), in Nix32: 32 characters |
| ecosyste.ms tracks ~16.08M packages, ~191.8M versions | partly (out of date) | the site now shows 19,063,249 packages, 204,151,729 versions, 134 registries |
| Gentoo: ~19,000+ packages, official binary packages | true | packages.gentoo.org 19,432; binary packages announced 2023-12-29 |
| Clojure guarantees no tail calls and uses `recur` | true | clojure.org special forms: "recur is the only non-stack-consuming looping construct" |
| There is no mainstream Lisp-native version control | true as far as read | no maintained s-expression VCS or diff found; difftastic diffs syntax trees for many languages; Unison stores code by hash |
