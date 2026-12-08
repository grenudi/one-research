//! The lens at the tree, measured. One Rust program holds rust-analyzer's lossless tree of a source file in memory
//! and edits it; nothing else is between the edit and the shape. The file is read once, at the start, to make the
//! first shape; after that every edit is applied to the tree in memory and the program counts, per edit:
//! - how much of the tree was made anew (green nodes and tokens not shared with the tree before the edit), against
//!   the whole tree;
//! - the bytes re-lexed, against the whole file;
//! - that the new tree is the one a full parse of the edited text would give (the incremental round is right);
//! - the bytes the process read and wrote through the kernel while editing, from /proc/self/io (no text crosses).
//!
//! Usage: `shape FILE`. Exits non-zero if any check fails.

use std::time::Instant;

use lens::{function, greens, io, made};
use ra_ap_syntax::{
    AstNode, Edition, SourceFile, TextRange, TextSize,
    ast::{self, HasName, make},
    syntax_editor::SyntaxEditor,
};

/// One keystroke (or paste) on the surface, turned into an edit of the shape: rust-analyzer re-shapes only the
/// token or block it touched, or the whole file when it cannot (its fallback).
struct Keystroke {
    what: &'static str,
    at: TextSize,
    insert: &'static str,
}

fn main() {
    let path = std::env::args().nth(1).expect("usage: shape FILE");
    let mut failed = 0;

    // The one read: the first shape is made from the file.
    let text = std::fs::read_to_string(&path).expect("FILE is readable");
    let t0 = Instant::now();
    let mut parse = SourceFile::parse(&text, Edition::CURRENT);
    println!("first shape: {} bytes, {} elements, {:?}", text.len(), parse.syntax_node().descendants_with_tokens().count(), t0.elapsed());
    drop(text); // From here on the text exists only as the tree's tokens.

    let file = parse.tree();
    let keystrokes = [
        Keystroke {
            what: "a letter typed at the end of a name (plan_eviction -> plan_evictions)",
            at: function(&file, "plan_eviction").name().unwrap().syntax().text_range().end(),
            insert: "s",
        },
        Keystroke {
            what: "a statement typed into a body (tick)",
            at: function(&file, "tick").body().unwrap().stmt_list().unwrap().l_curly_token().unwrap().text_range().end(),
            insert: "\n        let seen = 1;",
        },
        Keystroke {
            what: "a statement typed into a small body (pid)",
            at: function(&file, "pid").body().unwrap().stmt_list().unwrap().l_curly_token().unwrap().text_range().end(),
            insert: "\n        let seen = 1;",
        },
        Keystroke {
            what: "an unbalanced brace typed into a body (tick) - the fallback",
            at: function(&file, "tick").body().unwrap().stmt_list().unwrap().l_curly_token().unwrap().text_range().end(),
            insert: "{",
        },
    ];

    let mut lines = Vec::new();
    let io_before = io();
    for k in &keystrokes {
        let before = greens(&parse.syntax_node());
        let t = Instant::now();
        let next = parse.reparse(TextRange::empty(k.at), k.insert, Edition::CURRENT);
        let took = t.elapsed();
        let m = made(&before, &next.syntax_node());
        // The check: the incremental round gives the tree a full parse of the edited text gives.
        let mut edited = parse.syntax_node().text().to_string();
        edited.insert_str(k.at.into(), k.insert);
        let full = SourceFile::parse(&edited, Edition::CURRENT);
        let same = format!("{:#?}", full.syntax_node()) == format!("{:#?}", next.syntax_node());
        if !same {
            failed += 1;
        }
        lines.push(format!(
            "keystroke: {}\n  made anew {} of {} elements ({:.2}%), {} tokens, {} of {} bytes re-lexed ({:.2}%), {:?}; re-shaped: {}; same tree as a full parse: {}",
            k.what, m.new_elements, m.all_elements, 100.0 * m.new_elements as f64 / m.all_elements as f64,
            m.new_tokens, m.new_token_bytes, m.all_bytes, 100.0 * m.new_token_bytes as f64 / m.all_bytes as f64, took, m.reshaped, same
        ));
        // Keystrokes are applied one after another to the live shape, except the fallback, which is measured and
        // left out (its unbalanced brace would turn the rest of the file into an error).
        if !k.what.contains("fallback") {
            parse = next;
        }
    }

    // A typed edit: no keystroke, the shape itself is changed - fn route's name node replaced with another.
    let root = parse.syntax_node();
    let before = greens(&root);
    let t = Instant::now();
    let (editor, root) = SyntaxEditor::new(root);
    let file = SourceFile::cast(root).unwrap();
    let old_name = function(&file, "route").name().unwrap();
    let new_name = make::name("route_to");
    editor.replace(old_name.syntax().clone(), new_name.syntax().clone());
    let edit = editor.finish();
    let took = t.elapsed();
    let after = edit.new_root().clone();
    let m = made(&before, &after);
    let renamed = SourceFile::cast(after.clone()).is_some_and(|f| {
        f.syntax().descendants().filter_map(ast::Fn::cast).any(|f| f.name().is_some_and(|n| n.text() == "route_to"))
    });
    let full = SourceFile::parse(&after.text().to_string(), Edition::CURRENT);
    let same = format!("{:#?}", full.syntax_node()) == format!("{:#?}", after);
    if !(renamed && same) {
        failed += 1;
    }
    lines.push(format!(
        "typed edit: fn route's name node replaced (SyntaxEditor; the new name made by make::name, which parses \"mod route_to;\")\n  made anew {} of {} elements ({:.2}%), {} tokens, {} of {} bytes ({:.2}%), {:?}; renamed: {}; same tree as a full parse: {}",
        m.new_elements, m.all_elements, 100.0 * m.new_elements as f64 / m.all_elements as f64,
        m.new_tokens, m.new_token_bytes, m.all_bytes, 100.0 * m.new_token_bytes as f64 / m.all_bytes as f64, took, renamed, same
    ));
    let io_after = io();

    for l in &lines {
        println!("{l}");
    }
    // /proc/self/io is itself read with read(2), so each of the two looks costs a few calls; the edits cost none.
    println!(
        "kernel I/O while editing: read {} bytes in {} calls, wrote {} bytes in {} calls",
        io_after[0] - io_before[0], io_after[2] - io_before[2], io_after[1] - io_before[1], io_after[3] - io_before[3]
    );
    if failed > 0 {
        eprintln!("{failed} check(s) failed");
        std::process::exit(1);
    }
}
