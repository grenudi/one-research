//! One Rust file through Oxur's two-way converter (oxur-ast 0.2.0) and back, judged by the round-trip law of
//! skin-round-trip-measured: Rust shown as s-expressions and read back must be the same Rust, byte for byte,
//! comments included; what the converter cannot spell is listed, never dropped.
//!
//! Oxur's chain, as its own `aster verify` runs it: syn parses the text, `from_syn` turns it into Oxur's AST,
//! `Generator` prints s-expressions, `Parser` reads them, `AstBuilder` builds the AST again, `generate_rust`
//! prints Rust. Each step that fails is said by its name.

use oxur_ast::integration::parse_rust_file_partial;
use oxur_ast::{generate_rust, print_sexp, AstBuilder, Generator, Parser};
use quote::ToTokens;
use std::panic::{catch_unwind, AssertUnwindSafe};

/// How far one file got, and what it lost on the way.
#[derive(Debug)]
pub struct Trip {
    /// The step where the trip stopped, or None when Rust came back.
    pub stopped_at: Option<(&'static str, String)>,
    /// Each top-level item Oxur could not spell: its error, as Oxur says it.
    pub unspellable: Vec<String>,
    /// The s-expressions, when Oxur printed them.
    pub shown: Option<String>,
    /// The Rust that came back.
    pub back: Option<String>,
    /// Back byte for byte.
    pub same_bytes: bool,
    /// Back with the same token trees (doc comments included, as attributes): meaning kept, layout and plain
    /// comments not counted.
    pub same_tokens: bool,
    /// Plain comments (`//`, `/* */`, not doc comments) in the original and in what came back.
    pub comments: (usize, usize),
}

/// The token trees of a file, as one string: the measure of "same meaning" short of a type check.
pub fn tokens(text: &str) -> Option<String> {
    syn::parse_file(text).ok().map(|f| f.to_token_stream().to_string())
}

/// Plain comments, counted with a small scanner that skips string and char literals; doc comments are tokens
/// and are not counted here.
pub fn plain_comments(text: &str) -> usize {
    let b = text.as_bytes();
    let (mut i, mut n) = (0, 0);
    while i < b.len() {
        match b[i] {
            b'"' => {
                i += 1;
                while i < b.len() && b[i] != b'"' {
                    i += if b[i] == b'\\' { 2 } else { 1 };
                }
                i += 1;
            }
            b'/' if b.get(i + 1) == Some(&b'/') => {
                let doc = matches!(b.get(i + 2), Some(b'/') | Some(b'!')) && b.get(i + 3) != Some(&b'/');
                if !doc {
                    n += 1;
                }
                while i < b.len() && b[i] != b'\n' {
                    i += 1;
                }
            }
            b'/' if b.get(i + 1) == Some(&b'*') => {
                let doc = matches!(b.get(i + 2), Some(b'*') | Some(b'!')) && b.get(i + 3) != Some(&b'/');
                if !doc {
                    n += 1;
                }
                i += 2;
                while i + 1 < b.len() && !(b[i] == b'*' && b[i + 1] == b'/') {
                    i += 1;
                }
                i += 2;
            }
            _ => i += 1,
        }
    }
    n
}

fn guarded<T>(f: impl FnOnce() -> Result<T, String>) -> Result<T, String> {
    match catch_unwind(AssertUnwindSafe(f)) {
        Ok(r) => r,
        Err(p) => Err(format!(
            "panicked: {}",
            p.downcast_ref::<String>().cloned().or(p.downcast_ref::<&str>().map(|s| s.to_string())).unwrap_or_default()
        )),
    }
}

/// One file through Oxur and back.
pub fn trip(text: &str) -> Trip {
    let mut t = Trip {
        stopped_at: None,
        unspellable: vec![],
        shown: None,
        back: None,
        same_bytes: false,
        same_tokens: false,
        comments: (plain_comments(text), 0),
    };
    let ast = match guarded(|| parse_rust_file_partial(text).map_err(|e| e.to_string())) {
        Ok((ast, errors)) => {
            t.unspellable = errors.into_iter().map(|e| e.error_message).collect();
            ast
        }
        Err(e) => {
            t.stopped_at = Some(("syn parses the text", e));
            return t;
        }
    };
    let shown = match guarded(|| Generator::new().generate_crate(&ast).map(|s| print_sexp(&s)).map_err(|e| e.to_string())) {
        Ok(s) => s,
        Err(e) => {
            t.stopped_at = Some(("Oxur prints s-expressions", e));
            return t;
        }
    };
    t.shown = Some(shown.clone());
    let read = match guarded(|| Parser::parse_str(&shown).map_err(|e| e.to_string())) {
        Ok(s) => s,
        Err(e) => {
            t.stopped_at = Some(("Oxur reads its s-expressions", e));
            return t;
        }
    };
    let built = match guarded(|| AstBuilder::new().build_crate(&read).map_err(|e| e.to_string())) {
        Ok(c) => c,
        Err(e) => {
            t.stopped_at = Some(("Oxur builds its AST again", e));
            return t;
        }
    };
    let back = match guarded(|| generate_rust(&built).map_err(|e| e.to_string())) {
        Ok(r) => r,
        Err(e) => {
            t.stopped_at = Some(("Oxur prints Rust", e));
            return t;
        }
    };
    t.same_bytes = back == text;
    t.same_tokens = t.unspellable.is_empty() && tokens(&back).is_some() && tokens(&back) == tokens(text);
    t.comments.1 = plain_comments(&back);
    t.back = Some(back);
    t
}
