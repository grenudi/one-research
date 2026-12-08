//! The lens one level up, measured: rust-analyzer's analysis host linked into our program, no LSP, no process
//! between. It asks what the host takes as its input and what it gives back: a type, before and after an edit.
//! The file (FILE, read once) gets a small probe appended - `struct Lens { pid: u32 }` and `let p = s.pid;` - so a
//! type is asked without the crate's dependencies. Per edit it counts the bytes handed to the host, the time the
//! host takes, whether the type it gives back changed, and how much of the host's tree is the editor's own.
//!
//! Usage: `analysis FILE`. Exits non-zero if a check fails.

use std::time::Instant;

use lens::{greens, host, host_tree, hover, made, tell};
use ra_ap_syntax::{Edition, SourceFile, TextRange, TextSize};

const PROBE: &str = "\nstruct Lens { pid: u32 }\nfn lens_probe() { let s = Lens { pid: 1 }; let p = s.pid; }\n";

fn main() {
    let path = std::env::args().nth(1).expect("usage: analysis FILE");
    let mut text = std::fs::read_to_string(&path).expect("FILE is readable");
    text.push_str(PROBE);
    let at_p = text.rfind("let p").unwrap() + 4;
    let mut failed = 0;

    let t = Instant::now();
    let (mut host, file) = host(&text);
    let before = hover(&host, file, at_p);
    println!("host made in-process, {} bytes in, first type asked in {:?}: {before}", text.len(), t.elapsed());

    // The editor holds its own shape and edits it: one keystroke, u32 -> u64 in the probe's field.
    let mut editor = SourceFile::parse(&text, Edition::CURRENT);
    let at = text.rfind("u32").unwrap();
    editor = editor.reparse(TextRange::at(TextSize::from(at as u32), TextSize::from(3)), "u64", Edition::CURRENT);
    text.replace_range(at..at + 3, "u64");

    // The host's only way in is the whole text.
    let t = Instant::now();
    let handed = tell(&mut host, file, &text);
    let applied = t.elapsed();
    let t = Instant::now();
    let after = hover(&host, file, at_p);
    let asked = t.elapsed();
    println!("keystroke u32 -> u64: 3 bytes changed, {handed} bytes handed to the host (the whole file), applied in {applied:?}, type asked again in {asked:?}: {after}");
    if !(before.contains("u32") && after.contains("u64")) {
        failed += 1;
    }

    // One shape or two: how much of the host's tree is the editor's own allocation.
    let ours = greens(&editor.syntax_node());
    let theirs = host_tree(&host, file);
    let m = made(&ours, &theirs);
    println!(
        "the host's tree: {} elements, {} of them the editor's own ({} made by the host itself); same text: {}",
        m.all_elements, m.all_elements - m.new_elements, m.new_elements, theirs.text() == editor.syntax_node().text()
    );
    if failed > 0 {
        eprintln!("{failed} check(s) failed");
        std::process::exit(1);
    }
}
