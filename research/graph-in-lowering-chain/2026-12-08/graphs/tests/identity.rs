//! The rhizome's identity of a definition, asked of the graph we hold (rust-analyzer's, in-process): the same
//! structure is the same definition, whatever its formatting or the names of its locals; a definition that uses a
//! different thing is a different definition, even when its text is the same.
//!
//! Today the first holds and the other two fail: rust-analyzer's body keeps local names and keeps what it uses as
//! names, not as the things they resolve to. They pass when the definition fingerprint (backlog
//! definition-fingerprint) answers `same_definition`.

use graphs::same_definition;

/// Tomás and Wen's fix (the gist's walkthrough), formatting apart.
const FORMATTED: &str = r#"
pub fn retry_a(limit: u32) -> u32 { let mut attempt = 0; while attempt < limit { attempt += 1; } attempt }
pub fn retry_b(limit: u32) -> u32 {
    // a comment, other spacing, a blank line
    let mut attempt = 0;
    while attempt < limit {
        attempt += 1;
    }

    attempt
}
"#;

/// The same fix, the loop's variable named differently.
const RENAMED: &str = r#"
pub fn retry_a(limit: u32) -> u32 { let mut attempt = 0; while attempt < limit { attempt += 1; } attempt }
pub fn retry_b(limit: u32) -> u32 { let mut tries = 0; while tries < limit { tries += 1; } tries }
"#;

/// The same text, using two different helpers of the same name.
const USES: &str = r#"
pub mod a { pub fn helper() -> u32 { 1 } pub fn run() -> u32 { helper() } }
pub mod b { pub fn helper() -> u32 { 2 } pub fn run() -> u32 { helper() } }
"#;

#[test]
fn formatting_is_not_part_of_a_definition() {
    assert!(same_definition(FORMATTED, "retry_a", "retry_b"));
}

#[test]
fn the_names_of_locals_are_not_part_of_a_definition() {
    assert!(
        same_definition(RENAMED, "retry_a", "retry_b"),
        "two bodies that differ only in a local's name are one definition (alpha-equivalence)"
    );
}

#[test]
fn a_definition_is_what_it_uses() {
    assert!(
        !same_definition(USES, "a::run", "b::run"),
        "the same text using different things is a different definition (a Merkle tree over what it uses)"
    );
}
