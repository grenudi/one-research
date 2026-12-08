//! rust-analyzer's reference graph of one crate of a workspace, written out the way ../held writes rustc's: one
//! line per edge, `FROM-FILE FROM-OFFSET TO-FILE TO-OFFSET TO-KIND source made|written`, each definition by
//! where its name is (`source`: rust-analyzer reads only the names written in the source; `made`: a macro made
//! the target).
//!
//! Usage: `raedges DIR CRATE OUT.tsv`, CRATE as rustc names it (`rust_ide_one`). Prints its counts.

use std::path::Path;

use graphs::references::{files_of, kind, load, place, references};
use hir::Semantics;

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let [_, dir, krate, out] = &args[..] else { panic!("usage: raedges DIR CRATE OUT.tsv") };
    let (db, vfs) = load(Path::new(dir));
    hir::attach_db(&db, || {
        let files = files_of(&db, krate);
        let sema = Semantics::new(&db);
        let r = references(&sema, &files);
        let mut lines: Vec<String> = r
            .edges
            .iter()
            .map(|(f, t)| {
                let (to, made) = place(&sema, &vfs, *t);
                format!("{}\t{to}\t{}\tsource\t{made}", place(&sema, &vfs, *f).0, kind(&db, t))
            })
            .collect();
        lines.sort();
        lines.dedup();
        println!(
            "rust-analyzer's reference graph of {krate}, {} files: {} names read, {} resolved; {} definitions, {} edges ({} lines by place)",
            files.len(),
            r.names,
            r.resolved,
            r.nodes.len(),
            r.edges.len(),
            lines.len()
        );
        std::fs::write(out, lines.join("\n") + "\n").expect("OUT is written");
    });
}
