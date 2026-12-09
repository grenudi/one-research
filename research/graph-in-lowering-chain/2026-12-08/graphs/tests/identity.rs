//! The rhizome's identity of a definition, asked of the graph we hold (rust-analyzer's, in-process): the same
//! structure is the same definition, whatever its formatting or the names of its locals; a definition that uses a
//! different thing is a different definition, even when its text is the same.
//!
//! All of it holds, because `same_definition` compares the definition fingerprint (src/fingerprint.rs, backlog
//! definition-fingerprint): the syntax of a function walked without its text, its locals numbered by first
//! appearance, each name it uses replaced by the fingerprint of what it resolves to, a cycle of definitions counted
//! as one group. (Before it, `same_definition` compared rust-analyzer's `Body` with `==`: that kept local names and
//! what a body used as names, and failed the second and the third.) The tests after the first three are the cases
//! the fingerprint was written for: mutual recursion, a name read in a pattern, a trait method's call.

use graphs::{fingerprint_of, same_definition};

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

/// The same fix under another name: the definition's own name is not part of it.
#[test]
fn the_name_of_a_definition_is_not_part_of_it() {
    assert_eq!(fingerprint_of(FORMATTED, "retry_a"), fingerprint_of(FORMATTED, "retry_b"));
}

/// Locals are numbered, not forgotten: the same two locals used the other way round is another definition.
#[test]
fn locals_are_told_apart_by_position() {
    const SWAPPED: &str = r#"
pub fn sub_a(x: u32, y: u32) -> u32 { x - y }
pub fn sub_b(p: u32, q: u32) -> u32 { p - q }
pub fn sub_c(x: u32, y: u32) -> u32 { y - x }
"#;
    assert!(same_definition(SWAPPED, "sub_a", "sub_b"));
    assert!(!same_definition(SWAPPED, "sub_a", "sub_c"), "the first parameter and the second are not the same local");
}

/// Two pairs of functions that call each other, identical but for their names; the third pair differs in a constant.
const MUTUAL: &str = r#"
pub fn even_a(n: u32) -> bool { if n == 0 { true } else { odd_a(n - 1) } }
pub fn odd_a(n: u32) -> bool { if n == 0 { false } else { even_a(n - 1) } }

pub fn ping(count: u32) -> bool { if count == 0 { true } else { pong(count - 1) } }
pub fn pong(count: u32) -> bool { if count == 0 { false } else { ping(count - 1) } }

pub fn even_c(n: u32) -> bool { if n == 0 { true } else { odd_c(n - 1) } }
pub fn odd_c(n: u32) -> bool { if n == 1 { false } else { even_c(n - 1) } }
"#;

#[test]
fn definitions_that_use_each_other_are_one_group_counted_by_position_in_it() {
    assert!(same_definition(MUTUAL, "even_a", "ping"), "the first of a pair, whatever the pair is called");
    assert!(same_definition(MUTUAL, "odd_a", "pong"), "the second of a pair, whatever the pair is called");
    assert!(!same_definition(MUTUAL, "even_a", "odd_a"), "the two of one pair are two definitions");
    assert!(
        !same_definition(MUTUAL, "even_a", "even_c"),
        "a function is its group: the same text beside a different partner is another definition"
    );
}

/// A function that calls itself is a group of one.
#[test]
fn a_function_that_calls_itself_is_a_group_of_one() {
    const SELF_CALLS: &str = r#"
pub fn down_a(n: u32) -> u32 { if n == 0 { 0 } else { down_a(n - 1) } }
pub fn down_b(k: u32) -> u32 { if k == 0 { 0 } else { down_b(k - 1) } }
pub fn down_c(k: u32) -> u32 { if k == 0 { 0 } else { down_a(k - 1) } }
"#;
    assert!(same_definition(SELF_CALLS, "down_a", "down_b"));
    assert!(
        !same_definition(SELF_CALLS, "down_b", "down_c"),
        "c calls a, which is b's twin, but c is not in a cycle and b is: two structures, two definitions"
    );
}

/// `None` and `Other` in a pattern are names that resolve to a variant, not bindings. The two enums have the same
/// shape (their names and their variants' names are not part of them), so only the position of the variant a
/// pattern names tells the functions apart.
#[test]
fn a_name_read_in_a_pattern_is_a_use() {
    const PATTERNS: &str = r#"
pub mod a { pub enum E { None, Other }
    pub fn f(e: E) -> u32 { use E::*; match e { None => 0, Other => 1 } } }
pub mod b { pub enum E { Other, None }
    pub fn f(e: E) -> u32 { use E::*; match e { None => 0, Other => 1 } } }
pub mod c { pub enum F { First, Second }
    pub fn f(e: F) -> u32 { use F::*; match e { First => 0, Second => 1 } } }
"#;
    assert!(!same_definition(PATTERNS, "a::f", "b::f"), "the same text names the first variant in one and the second in the other");
    assert!(same_definition(PATTERNS, "a::f", "c::f"), "the same variants by position are the same, whatever they are called");
}

/// A name in a pattern is a binding when it names nothing, and a use when it names something: `Other` binds in
/// the first (no such variant is in scope), and names a variant in the second.
#[test]
fn a_pattern_name_that_names_nothing_is_a_binding() {
    const BINDS: &str = r#"
pub enum E { None, Other }
pub fn binds(e: E) -> u32 { match e { Other => 1 } }
pub fn names(e: E) -> u32 { use E::*; match e { Other => 1, None => 0 } }
"#;
    assert!(!same_definition(BINDS, "binds", "names"));
}

/// A trait method called by method syntax is the impl's method when the receiver's type is known: two callers of
/// `area` on two types of the same shape differ when the impls differ, and are one when the impls are alike.
#[test]
fn a_trait_method_call_is_the_method_of_the_impl_it_resolves_to() {
    const CALLS: &str = r#"
pub trait Shape { fn area(&self) -> u32; }
pub struct Square(pub u32);
pub struct Triangle(pub u32);
pub struct Tile(pub u32);
impl Shape for Square { fn area(&self) -> u32 { self.0 * self.0 } }
impl Shape for Triangle { fn area(&self) -> u32 { self.0 * self.0 / 2 } }
impl Shape for Tile { fn area(&self) -> u32 { self.0 * self.0 } }
pub fn on_square(s: Square) -> u32 { s.area() }
pub fn on_triangle(t: Triangle) -> u32 { t.area() }
pub fn on_tile(t: Tile) -> u32 { t.area() }
"#;
    assert!(!same_definition(CALLS, "on_square", "on_triangle"), "two impls, two methods");
    assert!(same_definition(CALLS, "on_square", "on_tile"), "two impls with one body, one method");
}

/// Where the receiver's type is not known (a generic), the call is the trait's own method: its signature and its
/// place in the trait are what the caller relies on.
#[test]
fn a_trait_method_call_on_a_generic_is_the_trait_method() {
    const GENERIC: &str = r#"
pub trait Narrow { fn size(&self) -> u32; }
pub trait Wide { fn size(&self) -> u64; }
pub trait Also { fn size(&self) -> u32; }
pub fn on_narrow<T: Narrow>(t: T) -> u32 { t.size() }
pub fn on_also<T: Also>(t: T) -> u32 { t.size() }
pub fn on_wide<T: Wide>(t: T) -> u64 { t.size() }
"#;
    assert!(same_definition(GENERIC, "on_narrow", "on_also"), "two traits of one shape");
    assert!(!same_definition(GENERIC, "on_narrow", "on_wide"), "a method of another signature");
}

/// A name that a macro's expansion holds is counted: `helper` is used by the expansion of `call_helper!`.
#[test]
fn a_name_inside_a_macros_expansion_is_a_use() {
    const MACROS: &str = r#"
macro_rules! call_helper { ($x:expr) => { helper($x) }; }
pub mod a { pub fn helper(n: u32) -> u32 { n } pub fn run(n: u32) -> u32 { call_helper!(n) } }
pub mod b { pub fn helper(n: u32) -> u32 { n + 1 } pub fn run(n: u32) -> u32 { call_helper!(n) } }
pub mod c { pub fn helper(n: u32) -> u32 { n } pub fn run(n: u32) -> u32 { call_helper!(n) } }
"#;
    assert!(!same_definition(MACROS, "a::run", "b::run"), "the same macro call over two helpers: two definitions");
    assert!(same_definition(MACROS, "a::run", "c::run"), "over two helpers of one body: one definition");
}
