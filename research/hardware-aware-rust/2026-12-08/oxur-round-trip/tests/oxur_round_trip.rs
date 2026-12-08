// skin-round-trip-measured's law (research/a-program-composition/2026-12-07/skin_round_trip.rs), with Oxur's
// oxur-ast 0.2.0 as the skin: Rust shown as s-expressions and read back must give the Rust again, byte for byte,
// comments included; what it cannot spell is listed, never dropped. Run 2026-12-08: the first and third pass on
// meaning (tokens), the byte-for-byte assertions fail - Oxur's chain goes through syn and prettyplease, which hold
// neither layout nor plain comments. They are kept failing on purpose: they are the law a skin of ours must meet.

use oxur_round_trip::{tokens, trip};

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

#[test]
fn oxur_shows_the_program_as_sexprs_and_reads_it_back_to_the_same_meaning() {
    let t = trip(SUM_RS);
    assert!(t.stopped_at.is_none(), "every step runs: {:?}", t.stopped_at);
    assert!(t.unspellable.is_empty(), "everything spellable: {:?}", t.unspellable);
    assert!(t.shown.as_deref().unwrap().contains("sum_of_squares"), "shown in the skin");
    assert_eq!(tokens(t.back.as_deref().unwrap()), tokens(SUM_RS), "same token trees");
}

#[test]
fn oxur_gives_the_rust_back_byte_for_byte_comments_included() {
    let t = trip(SUM_RS);
    assert_eq!(t.comments.1, t.comments.0, "the plain comments come back");
    assert_eq!(t.back.as_deref(), Some(SUM_RS), "the round trip gives the Rust back byte for byte");
}

#[test]
fn what_oxur_cannot_spell_is_listed_never_dropped() {
    let text = "macro_rules! twice { ($e:expr) => { $e; $e }; }\nfn f() { twice!(g()) }\n";
    let t = trip(text);
    if t.unspellable.is_empty() && t.stopped_at.is_none() {
        assert_eq!(tokens(t.back.as_deref().unwrap()), tokens(text), "spelled, so it comes back");
    } else {
        assert!(!t.unspellable.is_empty() || t.stopped_at.is_some(), "what is not spelled is said");
    }
}
