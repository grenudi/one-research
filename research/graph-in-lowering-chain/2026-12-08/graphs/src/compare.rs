//! rust-analyzer's reference graph beside rustc's: both written one edge a line, each definition by where its name
//! is (`FILE OFFSET`), read here, the files made comparable, and each edge found on one side only put in a class
//! that says why - or in [`UNNAMED`], which tests/held.rs requires to be empty.

use std::collections::{BTreeMap, BTreeSet};

/// One edge: from a definition to one it names, each by its place; the target's kind as the side names it;
/// whether the name sits under a macro's expansion (rustc's side only); whether a macro made the target.
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub struct Edge {
    pub from: String,
    pub to: String,
    pub kind: String,
    pub under_macro: bool,
    pub in_pattern: bool,
    pub made_by_macro: bool,
}

/// A file as both sides can name it: the standard library from `library/` on (rustc names it so, rust-analyzer by
/// the sysroot's source), the workspace's own files from its root, any other as it is.
fn file(name: &str, root: &str) -> String {
    if let Some(i) = name.find("library/") {
        return name[i..].to_owned();
    }
    name.strip_prefix(root).map(|s| s.trim_start_matches('/').to_owned()).unwrap_or_else(|| name.to_owned())
}

/// Lines of `FROM-FILE FROM-AT TO-FILE TO-AT KIND macro|pattern|source made|written`.
pub fn parse(text: &str, root: &str) -> Vec<Edge> {
    text.lines()
        .filter(|l| !l.is_empty())
        .map(|l| {
            let c: Vec<&str> = l.split('\t').collect();
            assert_eq!(c.len(), 7, "seven columns: {l}");
            Edge {
                from: format!("{}\t{}", file(c[0], root), c[1]),
                to: format!("{}\t{}", file(c[2], root), c[3]),
                kind: c[4].to_owned(),
                under_macro: c[5] == "macro",
                in_pattern: c[5] == "pattern",
                made_by_macro: c[6] == "made",
            }
        })
        .collect()
}

pub const UNNAMED: &str = "not named";
pub const UNDER_MACRO: &str = "a name under a macro's expansion (a derive's impl, format_args!, a macro's body): rustc's HIR holds the expansion, rust-analyzer's walk reads only names written in the source";
pub const TRAIT_METHOD: &str = "a trait's method called: rustc's type check names the trait's method, rust-analyzer the impl's method it will run";
pub const MACRO_MADE: &str = "a definition a macro made: rust-analyzer places it at the macro's call, rustc at the name's token inside the macro";
pub const MACRO_NAME: &str = "a macro's name: rust-analyzer resolves the call to the macro, rustc's HIR has only what it expanded to";
pub const PRIMITIVE: &str = "a primitive type (u32, str, bool ...): rust-analyzer's BuiltinType, rustc's Res::PrimTy - not a definition with a DefId";
pub const DERIVE_HELPER: &str = "a derive's helper attribute (#[serde(...)]): rust-analyzer resolves it, rustc has no definition for it";
pub const TUPLE_FIELD: &str = "a field of a tuple type (.0 of a tuple): rust-analyzer's TupleField, rustc has no definition for it";
pub const PATTERN_NAME: &str = "a variant, constant or field named in a pattern (None =>, Call { key, .. }): the parser makes it a binding's Name, which our walk over NameRefs does not read";

pub struct Comparison {
    /// edges both sides have
    pub both: usize,
    pub ra: usize,
    pub rustc: usize,
    /// edges rust-analyzer has and rustc has not, by why
    pub ra_only: BTreeMap<&'static str, Vec<Edge>>,
    /// edges rustc has and rust-analyzer has not, by why
    pub rustc_only: BTreeMap<&'static str, Vec<Edge>>,
}

pub fn compare(ra: &[Edge], rustc: &[Edge]) -> Comparison {
    let key = |e: &Edge| (e.from.clone(), e.to.clone());
    let ra_keys: BTreeSet<_> = ra.iter().map(key).collect();
    let rustc_keys: BTreeSet<_> = rustc.iter().map(key).collect();
    let mut c = Comparison {
        both: ra_keys.intersection(&rustc_keys).count(),
        ra: ra_keys.len(),
        rustc: rustc_keys.len(),
        ra_only: BTreeMap::new(),
        rustc_only: BTreeMap::new(),
    };
    let mut seen = BTreeSet::new();
    for e in ra.iter().filter(|e| !rustc_keys.contains(&key(e))) {
        if seen.insert(key(e)) {
            c.ra_only.entry(why_ra_only(e)).or_default().push(e.clone());
        }
    }
    let mut seen = BTreeSet::new();
    for e in rustc.iter().filter(|e| !ra_keys.contains(&key(e))) {
        if seen.insert(key(e)) {
            c.rustc_only.entry(why_rustc_only(e)).or_default().push(e.clone());
        }
    }
    c
}

fn why_ra_only(e: &Edge) -> &'static str {
    match e.kind.as_str() {
        "Macro" => MACRO_NAME,
        "BuiltinType" => PRIMITIVE,
        "Function of trait impl" => TRAIT_METHOD,
        "DeriveHelper" => DERIVE_HELPER,
        "TupleField" => TUPLE_FIELD,
        _ if e.made_by_macro => MACRO_MADE,
        _ => UNNAMED,
    }
}

fn why_rustc_only(e: &Edge) -> &'static str {
    match e.kind.as_str() {
        _ if e.under_macro => UNDER_MACRO,
        "AssocFn of trait" => TRAIT_METHOD,
        _ if e.made_by_macro => MACRO_MADE,
        "Variant" | "Field" | "Const" | "AssocConst" if e.in_pattern => PATTERN_NAME,
        _ => UNNAMED,
    }
}
