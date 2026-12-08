//! The two tree-makers the lens does not join, measured on the same file as shape and analysis.
//! - syn 2 (with prettyplease to print it back): a Rust tree, linked in-process, but not lossless - comments that are
//!   not doc comments and all spacing are dropped, so the text cannot be projected back from it.
//! - tree-sitter-rust 0.24 (a C parser behind the tree-sitter crate): incremental and in-process, but its tree holds
//!   no text - only byte ranges into a text the editor keeps; every edit hands it the whole text again.
//!
//! Usage: `others FILE`.

fn line_comments(text: &str) -> usize {
    text.lines().filter(|l| {
        let t = l.trim_start();
        t.starts_with("//") && !t.starts_with("///") && !t.starts_with("//!")
    }).count()
}

fn main() {
    let path = std::env::args().nth(1).expect("usage: others FILE");
    let text = std::fs::read_to_string(&path).expect("FILE is readable");

    // syn: parse, print back.
    let file = syn::parse_file(&text).expect("syn parses it");
    let back = prettyplease::unparse(&file);
    println!(
        "syn: {} items; printed back {} of {} bytes, byte for byte: {}; plain // comments {} -> {}",
        file.items.len(), back.len(), text.len(), back == text, line_comments(&text), line_comments(&back)
    );

    // tree-sitter: parse, one letter typed, parse again with the old tree.
    let mut parser = tree_sitter::Parser::new();
    parser.set_language(&tree_sitter_rust::LANGUAGE.into()).expect("the Rust grammar loads");
    let mut old = parser.parse(&text, None).expect("tree-sitter parses it");
    let at = text.find("fn plan_eviction").expect("fn plan_eviction") + "fn plan_eviction".len();
    let mut edited = text.clone();
    edited.insert(at, 's');
    let point = |offset: usize| {
        let before = &edited[..offset];
        let row = before.matches('\n').count();
        let column = offset - before.rfind('\n').map_or(0, |i| i + 1);
        tree_sitter::Point { row, column }
    };
    old.edit(&tree_sitter::InputEdit {
        start_byte: at,
        old_end_byte: at,
        new_end_byte: at + 1,
        start_position: point(at),
        old_end_position: point(at),
        new_end_position: point(at + 1),
    });
    let new = parser.parse(&edited, Some(&old)).expect("tree-sitter parses it again");
    let changed: Vec<_> = old.changed_ranges(&new).collect();
    let root = new.root_node();
    println!(
        "tree-sitter: {} nodes; one letter typed: {} bytes handed to the parser (the whole text), {} changed range(s) of {} bytes; the tree's text: none, a node is a byte range ({}..{} for the root)",
        root.descendant_count(), edited.len(), changed.len(), changed.iter().map(|r| r.end_byte - r.start_byte).sum::<usize>(),
        root.start_byte(), root.end_byte()
    );
}
