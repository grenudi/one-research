//! What rustc only writes out, counted: its MIR as text (`--emit=mir`, stable) - functions, basic blocks and the
//! jumps between them. rustc's query dependency graph is counted by rustc itself (`-Z incremental-info`, printed
//! with RUSTC_BOOTSTRAP=1). This is the measure of a graph reached from outside: a snapshot written, read back -
//! never live. The live way is rustc_driver with rustc-dev (Arch ships it as the package rustc-dev).
//!
//! Usage: `dumps FILE.mir`. Exits non-zero if a check fails.

fn main() {
    let path = std::env::args().nth(1).expect("usage: dumps FILE.mir");
    let text = std::fs::read_to_string(&path).expect("the file reads");
    let (mut bodies, mut blocks, mut jumps) = (0usize, 0usize, 0usize);
    for line in text.lines() {
        let l = line.trim_start();
        if line.starts_with("fn ") || line.starts_with("const ") || line.starts_with("static ") || line.starts_with("promoted[") {
            bodies += 1;
        } else if l.starts_with("bb") && l.ends_with(": {") {
            blocks += 1;
        } else if let Some(arrow) = l.find("-> ") {
            // a terminator: `goto -> bb3;`, `switchInt(..) -> [0: bb2, otherwise: bb1];`, `_0 = f() -> [return: bb1, unwind: bb2];`
            jumps += l[arrow..].matches("bb").count();
        }
    }
    println!("rustc's MIR as written: {bodies} bodies, {blocks} basic blocks, {jumps} control-flow edges");
    if blocks == 0 {
        eprintln!("1 check(s) failed");
        std::process::exit(1);
    }
}
