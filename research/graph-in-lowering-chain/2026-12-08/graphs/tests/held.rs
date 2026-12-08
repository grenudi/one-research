//! rust-analyzer's reference graph checked against rustc's own (backlog rustc-graphs-held): the definition-to-
//! definition edges of rust-ide-one's library, made by rust-analyzer in our process (`raedges`) and by rustc in its
//! own (`../held`, a rustc_driver program cargo runs as the workspace's rustc), laid side by side by where each
//! definition's name is. Every edge one side has and the other has not must fall in a named class
//! (src/compare.rs); one left unnamed fails the test.
//!
//! Needs Arch's rustc-dev, matched to the installed rust (held links rustc's own crates), and RUSTC_BOOTSTRAP=1 -
//! the one unstable door, set here for held's build and its run. The subject is `HELD_SUBJECT`, by default
//! ~/Projects/grenudi/rust-ide-one; it is read only, its build goes to this test's scratch folder.

use std::path::{Path, PathBuf};
use std::process::Command;

use graphs::compare::{UNNAMED, compare, parse};

fn subject() -> PathBuf {
    std::env::var_os("HELD_SUBJECT")
        .map(PathBuf::from)
        .unwrap_or_else(|| Path::new(&std::env::var("HOME").expect("HOME")).join("Projects/grenudi/rust-ide-one"))
}

fn held() -> PathBuf {
    let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("../held");
    let ok = Command::new(env!("CARGO"))
        .args(["build", "--release", "-q"])
        .env("RUSTC_BOOTSTRAP", "1")
        .current_dir(&dir)
        .status()
        .expect("cargo runs");
    assert!(ok.success(), "held builds against rustc-dev - is Arch's rustc-dev installed, at the installed rust's version?");
    dir.join("target/release/held")
}

#[test]
fn every_difference_between_rustcs_and_rust_analyzers_reference_graphs_is_named() {
    let (subject, scratch) = (subject(), Path::new(env!("CARGO_TARGET_TMPDIR")).join("held"));
    std::fs::create_dir_all(&scratch).unwrap();
    let (rustc_out, said, ra_out) = (scratch.join("rustc-edges.tsv"), scratch.join("held-said.txt"), scratch.join("ra-edges.tsv"));
    let target = scratch.join("target");

    // rustc's side: cargo runs held as the library's rustc; cleaned first so it runs
    let clean = Command::new(env!("CARGO")).args(["clean", "-q", "-p", "rust-ide-one"]).env("CARGO_TARGET_DIR", &target).current_dir(&subject).status().unwrap();
    assert!(clean.success());
    let run = Command::new(env!("CARGO"))
        .args(["check", "--lib", "-q"])
        .env("RUSTC_BOOTSTRAP", "1")
        .env("RUSTC_WORKSPACE_WRAPPER", held())
        .env("HELD_CRATE", "rust_ide_one")
        .env("HELD_OUT", &rustc_out)
        .env("HELD_SAID", &said)
        .env("CARGO_TARGET_DIR", &target)
        .current_dir(&subject)
        .output()
        .unwrap();
    assert!(run.status.success(), "{}", String::from_utf8_lossy(&run.stderr));
    let said = std::fs::read_to_string(&said).expect("held says what it held");
    println!("{said}");
    assert!(said.contains("(unique)"), "every definition has its own DefPathHash");
    assert!(said.contains("query dependency graph after analysis: "), "the query dependency graph is held");

    // rust-analyzer's side
    let ra = Command::new(env!("CARGO_BIN_EXE_raedges")).arg(&subject).arg("rust_ide_one").arg(&ra_out).output().unwrap();
    assert!(ra.status.success(), "{}", String::from_utf8_lossy(&ra.stderr));
    println!("{}", String::from_utf8_lossy(&ra.stdout));

    let root = subject.to_string_lossy();
    let (ra, rustc) = (parse(&std::fs::read_to_string(&ra_out).unwrap(), &root), parse(&std::fs::read_to_string(&rustc_out).unwrap(), &root));
    let c = compare(&ra, &rustc);
    println!("edges by place: rust-analyzer {}, rustc {}, both {}", c.ra, c.rustc, c.both);
    for (side, classes) in [("rust-analyzer only", &c.ra_only), ("rustc only", &c.rustc_only)] {
        for (why, edges) in classes {
            println!("{side}: {} - {why}", edges.len());
            for e in edges.iter().take(3) {
                println!("    {} -> {} ({})", e.from.replace('\t', "@"), e.to.replace('\t', "@"), e.kind);
            }
        }
    }
    assert!(c.both > 0, "the two graphs meet");
    let unnamed = c.ra_only.get(UNNAMED).map_or(0, Vec::len) + c.rustc_only.get(UNNAMED).map_or(0, Vec::len);
    assert_eq!(unnamed, 0, "every difference is named");
}
