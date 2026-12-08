//! The lossless-tree stage, written by a Rust program on stable and outside rustc: `retree FILE OLD NEW` parses
//! FILE with rust-analyzer's syntax crate, finds every name and name reference spelled OLD, and prints the file with
//! them spelled NEW. The tree finds the places; the edit is text, as rust-analyzer's own assists give it. It says
//! on stderr how many places changed, and checks that the tree gave the text back exactly before the edit and that
//! every comment survived after it.
use ra_ap_syntax::{AstNode, Edition, SourceFile, SyntaxKind};

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let [file, old, new] = a.as_slice() else {
        eprintln!("usage: retree FILE OLD NEW");
        std::process::exit(2)
    };
    let text = std::fs::read_to_string(file).expect("FILE is readable");
    let tree = SourceFile::parse(&text, Edition::Edition2024).tree();
    assert_eq!(tree.syntax().to_string(), text, "the tree is lossless");
    let places: Vec<_> = tree
        .syntax()
        .descendants_with_tokens()
        .filter_map(|e| e.into_token())
        .filter(|t| t.kind() == SyntaxKind::IDENT && t.text() == old)
        .filter(|t| t.parent().is_some_and(|p| matches!(p.kind(), SyntaxKind::NAME | SyntaxKind::NAME_REF)))
        .map(|t| t.text_range())
        .collect();
    let mut out = text.clone();
    for r in places.iter().rev() {
        out.replace_range(usize::from(r.start())..usize::from(r.end()), new);
    }
    let comments = |s: &str| {
        SourceFile::parse(s, Edition::Edition2024)
            .tree()
            .syntax()
            .descendants_with_tokens()
            .filter(|e| e.kind() == SyntaxKind::COMMENT)
            .map(|e| e.to_string())
            .collect::<Vec<_>>()
    };
    assert_eq!(comments(&text), comments(&out), "every comment survives the edit");
    eprintln!("retree: {} places renamed, {} comments kept, {} -> {} bytes", places.len(), comments(&out).len(), text.len(), out.len());
    print!("{out}");
}
