//! The failing test of clojure-lowering-chain: a Datalog query written as EDN data, answered by Rust over a
//! graph of datoms - Clojure's unity of code, data and query taken at its read forms, without a JVM
//! (decision 2026-12-09-clojures-unity-taken-at-the-read-forms). Reading the query works today; the engine
//! that answers it is the backlog item edn-query-over-rust-graph.

use clojure_reader::edn::{self, Edn};

/// One fact: entity, attribute, value - a datom without its transaction.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Datom {
    pub e: String,
    pub a: String,
    pub v: String,
}

/// A term of a where-clause: a logic variable (`?x`) or a constant.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Term {
    Var(String),
    Const(String),
}

/// A query read from EDN: the variables to find and the patterns `[e a v]` that bind them.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Query {
    pub find: Vec<String>,
    pub clauses: Vec<[Term; 3]>,
}

fn term(form: &Edn) -> Result<Term, String> {
    match form {
        Edn::Symbol(s) if s.starts_with('?') => Ok(Term::Var(s.to_string())),
        Edn::Symbol(s) => Ok(Term::Const(s.to_string())),
        Edn::Key(k) => Ok(Term::Const(format!(":{k}"))),
        Edn::Str(s) => Ok(Term::Const(s.to_string())),
        other => Err(format!("not a term: {other:?}")),
    }
}

/// Reads `{:find [?x ...] :where [[e a v] ...]}` - the query is plain EDN data.
pub fn read_query(text: &str) -> Result<Query, String> {
    let form = edn::read_string(text).map_err(|e| format!("{e:?}"))?;
    let Edn::Map(ref map) = form else { return Err("a query is a map".into()) };
    let get = |k: &str| map.iter().find(|(key, _)| matches!(key, Edn::Key(n) if *n == k)).map(|(_, v)| v);
    let Some(Edn::Vector(find)) = get("find") else { return Err(":find is a vector".into()) };
    let Some(Edn::Vector(clauses)) = get("where") else { return Err(":where is a vector".into()) };
    let find = find
        .iter()
        .map(|f| match term(f)? {
            Term::Var(v) => Ok(v),
            Term::Const(c) => Err(format!(":find takes variables, not {c}")),
        })
        .collect::<Result<_, String>>()?;
    let clauses = clauses
        .iter()
        .map(|c| match c {
            Edn::Vector(p) if p.len() == 3 => Ok([term(&p[0])?, term(&p[1])?, term(&p[2])?]),
            other => Err(format!("a clause is [e a v]: {other:?}")),
        })
        .collect::<Result<_, String>>()?;
    Ok(Query { find, clauses })
}

/// Answers a query over datoms: each row the values of `find`, in order.
/// Not built: which engine answers it (datafrog, ascent, or tad's DuckDB) is the backlog item
/// edn-query-over-rust-graph.
pub fn answer(_query: &Query, _datoms: &[Datom]) -> Vec<Vec<String>> {
    todo!("no engine answers an EDN query over Rust's graph yet: backlog item edn-query-over-rust-graph")
}
