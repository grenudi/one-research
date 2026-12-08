//! github-as-a-mirror's failing test. `the_reader_tells_a_checked_commit` passes now: it proves the reader on
//! commits made here. `main_moved_only_to_a_checked_tree` fails until land merges locally and writes its trailers:
//! it asks git whether one-research's origin/main says it was checked on the tree it holds.

use landed_checked::claim;
use std::path::{Path, PathBuf};
use std::process::Command;

fn run(dir: &Path, args: &[&str]) {
    let ok = Command::new("git").arg("-C").arg(dir).args(args).status().expect("git starts").success();
    assert!(ok, "git {args:?} failed");
}

fn scratch_repo(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("landed-checked-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("scratch dir");
    run(&dir, &["init", "-q"]);
    run(&dir, &["config", "user.name", "test"]);
    run(&dir, &["config", "user.email", "test@example.invalid"]);
    std::fs::write(dir.join("a"), "a\n").expect("write");
    run(&dir, &["add", "a"]);
    dir
}

#[test]
fn the_reader_tells_a_checked_commit() {
    let dir = scratch_repo("reader");
    let tree = {
        let out = Command::new("git").arg("-C").arg(&dir).args(["write-tree"]).output().expect("git");
        String::from_utf8(out.stdout).expect("utf8").trim().to_string()
    };
    let message = format!("feat: a\n\nChecked-tree: {tree}\nChecked-with: land-check, rust 1.92.0 --locked\n");
    run(&dir, &["commit", "-q", "-m", &message]);
    assert!(claim(&dir, "HEAD").expect("claim").holds(), "a commit naming its own tree holds");

    std::fs::write(dir.join("a"), "b\n").expect("write");
    let stale = format!("fix: b\n\nChecked-tree: {tree}\nChecked-with: land-check, rust 1.92.0 --locked\n");
    run(&dir, &["commit", "-q", "-am", &stale]);
    assert!(!claim(&dir, "HEAD").expect("claim").holds(), "a commit naming another tree - the branch, not the merge - does not hold");

    run(&dir, &["commit", "-q", "--allow-empty", "-m", "chore: nothing said"]);
    assert!(!claim(&dir, "HEAD").expect("claim").holds(), "a commit that says nothing does not hold");
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn main_moved_only_to_a_checked_tree() {
    // The repository this material lives in: one-research, five levels up.
    let repo = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../..");
    let c = claim(&repo, "origin/main").expect("origin/main readable");
    assert!(
        c.holds(),
        "origin/main does not say it was checked on its own tree: tree {}, Checked-tree {:?}, Checked-with {:?} \
         - land does not merge locally yet (backlog land-merges-locally)",
        c.tree, c.checked_tree, c.checked_with
    );
}
