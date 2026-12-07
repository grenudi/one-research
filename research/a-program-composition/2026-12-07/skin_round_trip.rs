// The failing test for a skin (tests/skin_round_trip.rs of the crate that will hold skins - not yet there; its home,
// rust-ide-one or a crate of its own, is its builder's call): a program is held as rust-analyzer's lossless syntax
// tree, and a skin is a printer and a parser over that tree - here an s-expression skin, a Lisp-like view of the same
// Rust. A skin is honest only if it obeys the round-trip law of a lens (Boomerang): Rust text, shown in the skin and
// parsed back, gives the Rust text again, byte for byte - comments, layout and macros as written included. What the
// skin cannot spell is listed, never dropped. The semantics stay Rust's: a skin changes notation, never meaning.
//
// The first test should pass today - rust-analyzer's tree is lossless, the base a skin prints from - but was not run
// here (ra_ap_syntax is not on this machine and nothing was fetched). The second and third fail today: there is no
// skin crate.

use ra_ap_syntax::{ast, AstNode, Edition, SourceFile};
use skin::sexpr; // print(&SyntaxNode) -> String; parse(&str) -> Result<SyntaxNode, Unspellable>

// The program followed through every layer (research/a-program-composition/2026-12-07/layers/00-sum.rs).
const SUM_RS: &str = r#"// The one program followed through every layer.
#[inline(never)]
fn sum_of_squares(xs: &[u32]) -> u32 {
    xs.iter().map(|x| x * x).sum()
}

fn main() {
    let v = vec![1, 2, 3, 4];
    let v = std::hint::black_box(v); // keep the optimiser from folding it all to 30
    std::process::exit(sum_of_squares(&v) as i32); // 30
}
"#;

fn tree(text: &str) -> ra_ap_syntax::SyntaxNode {
    let parse = SourceFile::parse(text, Edition::Edition2024);
    assert!(parse.errors().is_empty(), "the Rust parses: {:?}", parse.errors());
    parse.tree().syntax().clone()
}

#[test]
fn the_tree_a_skin_prints_from_is_lossless() {
    assert_eq!(tree(SUM_RS).to_string(), SUM_RS, "rust-analyzer's tree gives the text back exactly");
}

#[test]
fn rust_shown_in_the_sexpr_skin_and_read_back_is_the_same_rust() {
    let shown = sexpr::print(&tree(SUM_RS));
    assert!(shown.starts_with("; The one program"), "a comment stays a comment, in the skin's own spelling");
    assert!(shown.contains("(fn sum_of_squares"), "the skin is a different notation, not the Rust text");
    let back = sexpr::parse(&shown).expect("everything in this program is spellable");
    assert_eq!(back.to_string(), SUM_RS, "the round trip gives the Rust back byte for byte");
    assert!(ast::SourceFile::cast(back).is_some(), "what comes back is a Rust source file, the same tree kind");
}

#[test]
fn what_a_skin_cannot_spell_is_listed_never_dropped() {
    // A macro's input is tokens, not a tree: the skin must carry it as tokens or say it cannot.
    let text = "macro_rules! twice { ($e:expr) => { $e; $e }; }\nfn f() { twice!(g()) }\n";
    match sexpr::parse(&sexpr::print(&tree(text))) {
        Ok(back) => assert_eq!(back.to_string(), text),
        Err(unspellable) => assert!(!unspellable.places().is_empty(), "each construct it cannot spell, with its span"),
    }
}
