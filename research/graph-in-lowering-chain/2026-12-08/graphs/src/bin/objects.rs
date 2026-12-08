//! The linker's graph of symbols, counted with the object crate from an object file rustc wrote: each symbol a node,
//! each relocation from inside one defined symbol to another symbol an edge - what the linker follows to keep
//! sections alive (lld's --why-live prints one such chain). Our program can stand in the chain as `-C linker=`, but
//! what reaches it are files: the linker's graph exists only across them.
//!
//! Usage: `objects FILE.o`. Exits non-zero if a check fails.

use std::collections::{HashMap, HashSet};

use object::{Object, ObjectSection, ObjectSymbol, RelocationTarget, SectionIndex, SymbolIndex};

fn main() {
    let path = std::env::args().nth(1).expect("usage: objects FILE.o");
    let data = std::fs::read(&path).expect("the file reads");
    let file = object::File::parse(&*data).expect("an object file");

    // Defined symbols per section, by address, to find which symbol a relocation sits in.
    let mut by_section: HashMap<SectionIndex, Vec<(u64, u64, SymbolIndex)>> = HashMap::new();
    let (mut defined, mut undefined) = (0usize, 0usize);
    for s in file.symbols() {
        if s.is_undefined() {
            undefined += 1;
        } else if let Some(sec) = s.section_index() {
            defined += 1;
            by_section.entry(sec).or_default().push((s.address(), s.size(), s.index()));
        }
    }
    for v in by_section.values_mut() {
        v.sort_by_key(|(a, _, _)| *a);
    }

    let (mut relocs, mut to_symbol) = (0usize, 0usize);
    let mut edges: HashSet<(SymbolIndex, SymbolIndex)> = HashSet::new();
    for sec in file.sections() {
        let syms = by_section.get(&sec.index());
        for (offset, r) in sec.relocations() {
            relocs += 1;
            let RelocationTarget::Symbol(to) = r.target() else { continue };
            to_symbol += 1;
            let from = syms.and_then(|v| {
                let i = v.partition_point(|(a, _, _)| *a <= offset);
                i.checked_sub(1).map(|i| v[i]).filter(|(a, sz, _)| offset < a + (*sz).max(1)).map(|(_, _, s)| s)
            });
            if let Some(from) = from {
                edges.insert((from, to));
            }
        }
    }
    println!(
        "object file: {} sections; {defined} symbols defined, {undefined} undefined (to be found in other files); {relocs} relocations, {to_symbol} naming a symbol; {} edges between symbols",
        file.sections().count(),
        edges.len()
    );
    if defined == 0 || edges.is_empty() {
        eprintln!("1 check(s) failed");
        std::process::exit(1);
    }
}
