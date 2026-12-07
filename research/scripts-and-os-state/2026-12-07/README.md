# A script that can say what it needs: the material behind research on question `a-script-that-declares-its-needs` (2026-12-07)

The author's tension (turn of 2026-12-07): scripts set up most of a system, yet no script can declare the
programs and system state it needs and have them satisfied - the shell is never at home in its distro, and
rust-script and cargo stop at crates. Would OS-wide package management through cargo make sense? Has someone
done it? Everything here was read or measured on 2026-12-07; the URLs are the sources rows.
Model and effort: the research lead on Claude Opus 5.5 at high effort, with one read-only researcher subagent
for the outside reading; the load-bearing facts were read again by the lead (cargo#12207 and rust#148051
open; the Arch wiki sentence; comtrya, metapac and system-manager repositories).

| File | What it holds |
|---|---|
| `world.md` | every way the world lets a script or program declare what it needs, and whether it installs or only checks |
| `ours.md` | our own live cases: osctrl's first start, the conveyor's init-repo, the lab machine's setup scripts, argenv |
| `measures.md` | what was run on the lab machine, and what it counted |
| `needs-cargo-script.rs`, `needs-rust-script.rs` | the two scripts the measures ran |
| `census.jsonl` | the whole field: 133 tools that let a script, program or machine declare what it needs, one JSON object per line (as the Lisp census, plus satisfied_by: who makes the need true), read by a researcher subagent; loaded as candidate rows by `ikb candidates-surveyed` - behind `needs-field-2026-12-07` |
