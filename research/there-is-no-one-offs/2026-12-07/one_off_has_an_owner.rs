// The failing test for ideal-agent (decision 2026-12-07-no-one-offs-on-what-others-can-reach, backlog
// a-made-thing-names-its-owner-and-end): a worktree made for a run names its owner and its end when it is made, in
// git's own per-worktree config, and the daily prune reads them back - so a dirty worktree it keeps is kept *for
// someone*, and one that names nobody is a sign, not a guess.
//
// Fails today: `prune` keeps a dirty worktree "for its owner" but no owner is recorded anywhere; `branch` (a shell
// function in scripts/agent-env) writes nothing; there is no `prune::owner` and no `Fate::Dirty { owner }`. On grig,
// 2026-12-07, 13 worktrees older than three days hold uncommitted changes nobody can attribute
// (research/there-is-no-one-offs/2026-12-07/measure.txt).
//
// It asks git, the owner of the worktree's facts, through `git config --worktree`; it parses no text of its own.
// Goes in ideal-agent's tests/ beside ide_rename.rs.

use ideal_agent::prune::{self, Fate, Owner};
use std::path::Path;
use std::process::Command;

fn git(dir: &Path, args: &[&str]) {
    let ok = Command::new("git").arg("-C").arg(dir).args(args).status().expect("git runs").success();
    assert!(ok, "git {args:?} in {}", dir.display());
}

#[test]
fn a_worktree_made_for_a_run_names_its_owner_and_its_end_and_prune_reads_them() {
    let root = tempfile::tempdir().unwrap();
    let projects = root.path().join("Projects");
    let clone = projects.join("demo");
    std::fs::create_dir_all(&clone).unwrap();
    git(&clone, &["init", "-q", "-b", "main"]);
    git(&clone, &["-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "--allow-empty", "-m", "first"]);

    // Made the way `branch ROLE/WHAT` will make it: owner and end recorded at the moment of making.
    let wt = root.path().join("worktrees/demo/builder/x");
    prune::make_worktree(&clone, &wt, "builder/x", &Owner { session: "local_test".into(), ends: "2026-12-10".into() })
        .expect("the worktree is made with its owner and end");
    assert_eq!(
        prune::owner(&wt),
        Some(Owner { session: "local_test".into(), ends: "2026-12-10".into() }),
        "the owner and end are read back from git's per-worktree config"
    );

    // Uncommitted work in it: prune keeps it, and says for whom.
    std::fs::write(wt.join("work.txt"), "unfinished").unwrap();
    let fates = prune::sweep(&projects, 0, false);
    assert!(fates.iter().any(|(p, f)| p == &wt
        && *f == Fate::Dirty { owner: Some(Owner { session: "local_test".into(), ends: "2026-12-10".into() }) }));

    // A worktree made by hand, with no owner: kept too, and named as a one-off - a sign for the patrol.
    let stray = root.path().join("worktrees/demo/stray");
    git(&clone, &["worktree", "add", "-q", "-b", "stray", stray.to_str().unwrap()]);
    std::fs::write(stray.join("work.txt"), "who made me").unwrap();
    let fates = prune::sweep(&projects, 0, false);
    assert!(fates.iter().any(|(p, f)| p == &stray && *f == Fate::Dirty { owner: None }));
    assert!(prune::report(&fates).contains("no owner"), "the report names the one that names nobody");
}
