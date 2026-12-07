# Our own live cases of the tension (read 2026-12-07)

Each is a place in our own work where a sequence of setup steps met the question "is it already done, and who
does it": read from the repositories' main branches and open pull requests on 2026-12-07.

## osctrl's first start (grenudi/osctrl-arch)

- Main (v0.7.1-1): the package ships units, `osctrl.sysusers` and `osctrl.tmpfiles`; the README's "First start"
  is eleven commands the person runs by hand, in order (initdb only if no cluster, create role and database,
  enable services, add the environment, the admin user, the enroll secret, the flags, osqueryd). Arch's policy
  is why: Arch "does not add automation features such as enabling a service simply because the package was
  installed" (Arch wiki, "Arch Linux"), and `post_install` is for printed notes.
- This is where Guile slipped in: a key-setup script was about to be written in Guile, which the Top caught; the
  author then ruled that a Lisp is chosen once, by research (2026-12-07).
- Open PR #6 (0.7.1-2): each former README step is a systemd oneshot unit that skips what is already done, and
  `osctrl.target` turns the whole local setup on and off (`systemctl enable --now osctrl.target`). "Already done"
  is asked of the owner of each fact: `ConditionPathExists=!/var/lib/postgres/data/PG_VERSION` (the filesystem),
  `ExecCondition=... osctrl-cli-db env show --name ...` (osctrl's own database). Proven in a clean Arch
  container; CI runs the same.
- What it shows: the setup became declared state - a unit per fact, a check asked of the fact's owner, an
  action only when the check says no - with no script and no new language. The checks are still exit codes of
  CLIs, read as text: the owner answers, but not as typed data.

## The conveyor's init-repo (linux-package-distribution-oco/conveyor, Rust)

`conveyor init-repo OWNER/NAME`: "In order, each step checked first, the whole plan shown, and refused before
anything changes if a check fails"; "Without `now` it changes nothing". A plan-check-apply engine for one
purpose, written in Rust, by hand.

## The lab machine (lab-machine, private)

"How the lab machine is set up, as scripts that can be replayed"; "Every script is idempotent"; `lab.toml` is
"the lab machine's own declaration". Each script makes its own idempotence by hand; Nix is set up on this Arch
machine "usable by a normal user: no channel, no flakes".

## argenv (argenv-opencommons/argenv; practice 43)

One Rust declaration is at once a program's contract entry, its typed accessor and a compile-checked symbol for
its arguments and environment variables, "an env file a service sources included". It declares what a program
is given; it does not yet declare what a program needs from the system (commands, libraries, users, files,
services).

## What the four have in common

Three hand-made reconcilers (units with conditions, init-repo's plan, idempotent scripts), each answering "is it
done?" its own way, and one declaration (argenv) that stops at the program's own edge. The pattern the world
calls desired state and convergence is reinvented per tool.
