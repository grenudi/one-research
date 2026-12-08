//! The lens, measured (question lens-into-lowering-chain, 2026-12-08): an editor core and rust-analyzer's tree-maker
//! linked into one Rust program. What the two probes (src/bin) and the tests (tests/) share: the kernel's count of
//! this process's I/O, the green elements of a tree by address (shared ones are one allocation), what an edit made
//! anew, and an analysis host of one crate of one file, kept to apply changes.

use std::collections::HashSet;

use ra_ap_cfg::CfgOptions;
use ra_ap_hir::ChangeWithProcMacros;
use ra_ap_ide::{
    AnalysisHost, CrateGraphBuilder, Edition, FileId, FileRange, HoverConfig, HoverDocFormat, RaFixtureConfig,
    SourceRoot, SubstTyLen, TextRange, TextSize,
};
use ra_ap_ide_db::base_db::{AbsPathBuf, CrateOrigin, CrateWorkspaceData, Env, FileSet, TargetKind, VfsPath};
use ra_ap_syntax::{AstNode, NodeOrToken, SourceFile, SyntaxNode, ast, ast::HasName};
use triomphe::Arc;

/// The kernel's own count of this process's I/O: [bytes read, bytes written, read calls, write calls], any file or
/// pipe. Looking costs a read of /proc/self/io itself (two calls).
pub fn io() -> [u64; 4] {
    let text = std::fs::read_to_string("/proc/self/io").expect("/proc/self/io is readable");
    let field = |name: &str| -> u64 {
        text.lines()
            .find_map(|l| l.strip_prefix(name).map(|v| v.trim().parse().expect("a number")))
            .expect("field in /proc/self/io")
    };
    [field("rchar:"), field("wchar:"), field("syscr:"), field("syscw:")]
}

fn address(e: &ra_ap_syntax::SyntaxElement) -> usize {
    match e {
        NodeOrToken::Node(n) => &*n.green() as *const _ as *const u8 as usize,
        NodeOrToken::Token(t) => t.green() as *const _ as *const u8 as usize,
    }
}

/// Every green node and token of a tree, by address: a green element two trees share is one allocation.
pub fn greens(root: &SyntaxNode) -> HashSet<usize> {
    root.descendants_with_tokens().map(|e| address(&e)).collect()
}

/// What a tree holds that another did not: elements made anew, of them tokens and their bytes, the whole tree's
/// counts, and the kind and size of the smallest node holding every new token (what was re-shaped).
#[derive(Debug)]
pub struct Made {
    pub new_elements: usize,
    pub all_elements: usize,
    pub new_tokens: usize,
    pub new_token_bytes: usize,
    pub all_bytes: usize,
    pub reshaped: String,
}

pub fn made(before: &HashSet<usize>, after: &SyntaxNode) -> Made {
    let mut m = Made { new_elements: 0, all_elements: 0, new_tokens: 0, new_token_bytes: 0, all_bytes: 0, reshaped: "nothing".into() };
    let mut span: Option<TextRange> = None;
    for e in after.descendants_with_tokens() {
        m.all_elements += 1;
        let token_len = e.as_token().map(|t| t.text().len());
        if let Some(len) = token_len {
            m.all_bytes += len;
        }
        if !before.contains(&address(&e)) {
            m.new_elements += 1;
            if let Some(len) = token_len {
                m.new_tokens += 1;
                m.new_token_bytes += len;
                let r = e.text_range();
                span = Some(span.map_or(r, |s| s.cover(r)));
            }
        }
    }
    if let Some(s) = span {
        let n = after.covering_element(s);
        m.reshaped = format!("{:?} of {} bytes", n.kind(), u32::from(n.text_range().len()));
    }
    m
}

pub fn function(file: &SourceFile, name: &str) -> ast::Fn {
    file.syntax()
        .descendants()
        .filter_map(ast::Fn::cast)
        .find(|f| f.name().is_some_and(|n| n.text() == name))
        .unwrap_or_else(|| panic!("no fn {name}"))
}

/// An analysis host with one crate of one file, as `Analysis::from_single_file` makes it, but kept so changes can
/// be applied. Its only way in is the file's text.
pub fn host(text: &str) -> (AnalysisHost, FileId) {
    let mut host = AnalysisHost::default();
    let file = FileId::from_raw(0);
    let mut files = FileSet::default();
    files.insert(file, VfsPath::new_virtual_path("/lib.rs".to_owned()));
    let mut change = ChangeWithProcMacros::default();
    change.set_roots(vec![SourceRoot::new_local(files)]);
    let mut crates = CrateGraphBuilder::default();
    crates.add_crate_root(
        file,
        Edition::CURRENT,
        None,
        None,
        CfgOptions::default(),
        None,
        Env::default(),
        CrateOrigin::Local { repo: None, name: None },
        Vec::new(),
        TargetKind::Lib { is_proc_macro: false },
        Arc::new(AbsPathBuf::assert_utf8("/".into())),
        Arc::new(CrateWorkspaceData { target: Err("no layout".into()), toolchain: None }),
    );
    change.change_file(file, Some(text.to_owned()));
    change.set_crate_graph(crates);
    host.apply_change(change);
    (host, file)
}

/// Tell the host the file changed. `change_file` takes the whole new text: the host has no way to take an edit or
/// a tree. Returns the bytes handed over.
pub fn tell(host: &mut AnalysisHost, file: FileId, text: &str) -> usize {
    let mut change = ChangeWithProcMacros::default();
    change.change_file(file, Some(text.to_owned()));
    host.apply_change(change);
    text.len()
}

/// The host's tree of the file - the one its `parse` query made from the text.
pub fn host_tree(host: &AnalysisHost, file: FileId) -> SyntaxNode {
    host.analysis().parse(file).expect("not cancelled").syntax().clone()
}

/// The hover text at `offset`, whitespace folded: the type of a binding, asked of the host in-process.
pub fn hover(host: &AnalysisHost, file: FileId, offset: usize) -> String {
    let config = HoverConfig {
        links_in_hover: false,
        memory_layout: None,
        documentation: false,
        keywords: false,
        format: HoverDocFormat::PlainText,
        max_trait_assoc_items_count: None,
        max_fields_count: None,
        max_enum_variants_count: None,
        max_subst_ty_len: SubstTyLen::Unlimited,
        show_drop_glue: false,
        ra_fixture: RaFixtureConfig::default(),
    };
    let range = FileRange { file_id: file, range: TextRange::empty(TextSize::from(offset as u32)) };
    match host.analysis().hover(&config, range).expect("not cancelled") {
        Some(h) => h.info.markup.as_str().split_whitespace().collect::<Vec<_>>().join(" "),
        None => "none".into(),
    }
}
