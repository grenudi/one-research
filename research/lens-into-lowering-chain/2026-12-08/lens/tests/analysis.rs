// The tests of decision 2026-12-08-the-lens-joins-at-rust-analyzers-tree (question lens-into-lowering-chain), one
// level up: rust-analyzer's analysis host linked into our program answers in-process, with no LSP and no process
// between (passes 2026-12-08 on grig); and it holds the editor's own tree, taking the edit and not the whole text -
// `the_analysis_host_holds_the_editors_tree` FAILS 2026-12-08: the host's only input is a file's text
// (base_db's file_text; EditionedFileId::parse is a full SourceFile::parse of it), so every keystroke hands it the
// whole file and it makes a tree of its own (backlog lens-host-takes-the-tree).
use lens::{greens, host, host_tree, hover, made, tell};
use ra_ap_syntax::{Edition, SourceFile, TextRange, TextSize};

const PROBE: &str = "struct Lens { pid: u32 }\nfn lens_probe() { let s = Lens { pid: 1 }; let p = s.pid; }\n";

fn source() -> String {
    format!("{}\n{PROBE}", include_str!("../src/lib.rs"))
}

#[test]
fn the_analysis_host_answers_in_process() {
    let mut text = source();
    let at_p = text.rfind("let p").unwrap() + 4;
    let (mut host, file) = host(&text);
    assert!(hover(&host, file, at_p).contains("u32"));
    let at = text.rfind("u32").unwrap();
    text.replace_range(at..at + 3, "u64");
    tell(&mut host, file, &text);
    assert!(hover(&host, file, at_p).contains("u64"), "the type follows the edit, asked in-process");
}

#[test]
fn the_analysis_host_holds_the_editors_tree() {
    let mut text = source();
    let (mut host, file) = host(&text);
    let mut editor = SourceFile::parse(&text, Edition::CURRENT);
    let at = text.rfind("u32").unwrap();
    editor = editor.reparse(TextRange::at(TextSize::from(at as u32), TextSize::from(3)), "u64", Edition::CURRENT);
    text.replace_range(at..at + 3, "u64");
    let handed = tell(&mut host, file, &text);

    let theirs = host_tree(&host, file);
    let m = made(&greens(&editor.syntax_node()), &theirs);
    assert!(handed <= 3, "the host takes the edit (3 bytes), not the whole file ({handed} bytes handed)");
    assert_eq!(m.new_elements, 0, "the host's tree is the editor's own: {} of {} elements made by the host", m.new_elements, m.all_elements);
}
