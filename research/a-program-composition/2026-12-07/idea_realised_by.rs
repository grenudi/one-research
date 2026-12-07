// The failing test for a blueprint of Rust (tests/idea_realised_by.rs of the crate that will hold it - not yet
// there; tad or rust-ide-one, its builder's call): the link from an idea down to code, which this base holds nowhere
// today (idea_relations: specification-realised-by-code, held no). As the Lean blueprints do it: an idea row names
// the Rust items that realise it; the check, reading the code through rust-analyzer, says whether each item exists
// and whether it is done - read from the code, never written twice (LeanArchitect's lesson): an item whose body is
// todo!() or unimplemented!() is not done, as a Lean declaration with sorry is not. Which ideas use which is worked
// out from the calls between their items, not stated by hand.
//
// Fails today: there is no blueprint crate.

use blueprint::{check, Realisation, State, Workspace};

// A small crate standing in for the code of an idea: one item done, one not yet, one missing.
const LIB_RS: &str = r#"
pub mod skin {
    pub fn print(tree: &str) -> String { normalise(tree) }
    pub fn parse(_text: &str) -> String { todo!("the s-expression reader") }
    fn normalise(s: &str) -> String { s.to_owned() }
}
"#;

fn ws() -> Workspace {
    Workspace::from_files(&[("src/lib.rs", LIB_RS)]).expect("the crate parses")
}

#[test]
fn an_idea_is_realised_by_items_that_exist_and_are_done() {
    let rows = [
        Realisation { idea: "skin-prints-rust", item: "skin::print" },
        Realisation { idea: "skin-reads-back", item: "skin::parse" },
        Realisation { idea: "skin-lists-unspellable", item: "skin::unspellable" },
    ];
    let report = check(&ws(), &rows);
    assert_eq!(report.state("skin-prints-rust"), State::Done, "print exists and its body is real");
    assert_eq!(report.state("skin-reads-back"), State::NotDone, "parse exists but is todo!(): read from the code");
    assert_eq!(report.state("skin-lists-unspellable"), State::Missing, "no such item: the idea is not realised");
}

#[test]
fn which_idea_uses_which_is_worked_out_from_the_code() {
    let rows = [
        Realisation { idea: "skin-prints-rust", item: "skin::print" },
        Realisation { idea: "trees-are-normalised", item: "skin::normalise" },
    ];
    let report = check(&ws(), &rows);
    assert!(report.uses("skin-prints-rust").contains(&"trees-are-normalised"),
        "print calls normalise, so the idea it realises uses the other - an edge no one wrote");
}
