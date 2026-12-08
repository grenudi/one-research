//! Cargo's graph of build units, held in our own process: cargo linked as a crate, asked for the build context it
//! makes before it runs rustc - every unit (a crate built once for a purpose: a library, a build script, its run,
//! a binary) and the units each depends on. No `--unit-graph` (still unstable), no JSON read back.
//!
//! Usage: `units DIR/Cargo.toml`. Exits non-zero if a check fails.

use std::collections::HashSet;
use std::path::PathBuf;
use std::time::Instant;

use cargo::GlobalContext;
use cargo::compiler::{UnitInterner, UserIntent};
use cargo::ops::{CompileOptions, create_bcx};
use cargo::workspace::Workspace;

fn main() {
    let manifest = PathBuf::from(std::env::args().nth(1).expect("usage: units DIR/Cargo.toml"));
    let manifest = std::fs::canonicalize(manifest).expect("the manifest exists");
    let gctx = GlobalContext::default().expect("cargo's context");
    let t = Instant::now();
    let ws = Workspace::new(&manifest, &gctx).expect("the workspace");
    let opts = CompileOptions::new(&gctx, UserIntent::Build).expect("build options");
    let interner = UnitInterner::new();
    let bcx = create_bcx(&ws, &opts, &interner, None).expect("the build context");
    let took = t.elapsed();

    let units = bcx.unit_graph.len();
    let edges: usize = bcx.unit_graph.values().map(|deps| deps.len()).sum();
    let packages: HashSet<_> = bcx.unit_graph.keys().map(|u| u.pkg.package_id()).collect();
    let scripts = bcx.unit_graph.keys().filter(|u| u.target.is_custom_build()).count();
    println!(
        "cargo's unit graph for `cargo build`, made in-process in {took:?}: {units} units of {} packages ({scripts} of them build scripts or their runs), {edges} dependency edges, {} roots",
        packages.len(),
        bcx.roots.len()
    );
    if units == 0 || edges == 0 {
        eprintln!("1 check(s) failed");
        std::process::exit(1);
    }
}
