// The tests of decision 2026-12-08-the-lens-joins-at-rust-analyzers-tree (question lens-into-lowering-chain), at the
// tree: our program holds rust-analyzer's lossless tree in memory and edits it; a keystroke re-shapes only what it
// touched, a typed edit changes the shape itself, and no byte crosses the kernel between an edit and the shape.
// One test, so the harness prints nothing while the kernel's counts are taken. Passes 2026-12-08 on grig.
use lens::{function, greens, io, made};
use ra_ap_syntax::{
    AstNode, Edition, SourceFile, TextRange,
    ast::{HasName, make},
    syntax_editor::SyntaxEditor,
};

const SOURCE: &str = include_str!("../src/lib.rs");

#[test]
fn a_keystroke_reshapes_only_what_it_touched_and_no_text_crosses() {
    let parse = SourceFile::parse(SOURCE, Edition::CURRENT);
    let file = parse.tree();
    let at = function(&file, "greens").name().unwrap().syntax().text_range().end();
    let in_body = function(&file, "address").body().unwrap().stmt_list().unwrap().l_curly_token().unwrap().text_range().end();

    // What two looks at the kernel's count cost with nothing between them: the baseline.
    let (b0, b1) = (io(), io());
    let io_before = io();
    // A letter typed at the end of a name.
    let before = greens(&parse.syntax_node());
    let letter = parse.reparse(TextRange::empty(at), "s", Edition::CURRENT);
    let m = made(&before, &letter.syntax_node());
    // A statement typed into a small body.
    let before = greens(&letter.syntax_node());
    let stmt = letter.reparse(TextRange::empty(in_body), "\n    let seen = 1;", Edition::CURRENT);
    let s = made(&before, &stmt.syntax_node());
    // A typed edit: fn io's name node replaced, no keystroke.
    let root = stmt.syntax_node();
    let before = greens(&root);
    let (editor, root) = SyntaxEditor::new(root);
    let name = function(&SourceFile::cast(root).unwrap(), "io").name().unwrap();
    editor.replace(name.syntax().clone(), make::name("io_count").syntax().clone());
    let typed = editor.finish().new_root().clone();
    let t = made(&before, &typed);
    let io_after = io();

    assert_eq!(m.new_tokens, 1, "a letter re-lexes one token: {m:?}");
    assert!(s.new_token_bytes * 20 < s.all_bytes, "a statement re-shapes less than 5% of the file: {s:?}");
    assert_eq!(t.new_tokens, 1, "a typed rename makes one token: {t:?}");
    for (tree, what) in [(letter.syntax_node(), "letter"), (stmt.syntax_node(), "statement"), (typed.clone(), "typed edit")] {
        let full = SourceFile::parse(&tree.text().to_string(), Edition::CURRENT);
        assert_eq!(format!("{:#?}", full.syntax_node()), format!("{tree:#?}"), "{what}: the tree a full parse gives");
    }
    assert_eq!(io_after[3] - io_before[3], b1[3] - b0[3], "no write between an edit and the shape");
    assert_eq!(io_after[1] - io_before[1], b1[1] - b0[1], "no byte written");
    assert_eq!(io_after[2] - io_before[2], b1[2] - b0[2], "no read but the looks at /proc/self/io themselves");
    assert_eq!(io_after[0] - io_before[0], b1[0] - b0[0], "no byte read but theirs");
}
