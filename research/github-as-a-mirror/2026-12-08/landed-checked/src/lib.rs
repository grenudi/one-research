//! What a landed commit says of its check, read from git itself: the trailers land writes when it moves main
//! (decision 2026-12-09-land-merges-locally-github-a-mirror). A commit was checked when its `Checked-tree` trailer
//! names exactly the tree the commit holds - the check ran on the merged result, not on the branch - and
//! `Checked-with` names the check set and the toolchain it ran with.

use std::path::Path;
use std::process::Command;

/// A landed commit's claim about its check, as its trailers state it.
#[derive(Debug, PartialEq, Eq)]
pub struct CheckClaim {
    pub tree: String,
    pub checked_tree: Option<String>,
    pub checked_with: Option<String>,
}

impl CheckClaim {
    /// True when the commit says it was checked, and on the very tree it holds.
    pub fn holds(&self) -> bool {
        self.checked_with.is_some() && self.checked_tree.as_deref() == Some(self.tree.as_str())
    }
}

fn git(repo: &Path, args: &[&str]) -> Result<String, String> {
    let out = Command::new("git")
        .arg("-C")
        .arg(repo)
        .args(args)
        .output()
        .map_err(|e| format!("git did not start: {e}"))?;
    if !out.status.success() {
        return Err(format!("git {args:?}: {}", String::from_utf8_lossy(&out.stderr).trim()));
    }
    Ok(String::from_utf8_lossy(&out.stdout).trim().to_string())
}

fn trailer(repo: &Path, rev: &str, key: &str) -> Result<Option<String>, String> {
    let format = format!("--format=%(trailers:key={key},valueonly,separator=%x2C)");
    let value = git(repo, &["log", "-1", &format, rev])?;
    Ok(if value.is_empty() { None } else { Some(value) })
}

/// Reads the claim of commit `rev` in the repository at `repo`, by asking git.
pub fn claim(repo: &Path, rev: &str) -> Result<CheckClaim, String> {
    Ok(CheckClaim {
        tree: git(repo, &["rev-parse", &format!("{rev}^{{tree}}")])?,
        checked_tree: trailer(repo, rev, "Checked-tree")?,
        checked_with: trailer(repo, rev, "Checked-with")?,
    })
}
