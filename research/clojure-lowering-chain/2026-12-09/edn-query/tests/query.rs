//! The query is EDN data (passes today); answered over a uses graph by Rust (fails until an engine is chosen).
//! The datoms are the uses graph printed in layers.txt, section 6: probe.sumsq's sum-sq holds reduce, + and
//! map as Var constants, and its local fn sq calls clojure.core/*. The proof of edn-query-over-rust-graph asks
//! the same of the rhizome's graph held at rust-analyzer.

use edn_query::{Datom, Term, answer, read_query};

const QUERY: &str = "{:find [?used] :where [[?f :def/name sum-sq] [?f :def/uses ?used]]}";

fn uses_graph() -> Vec<Datom> {
    let d = |e: &str, a: &str, v: &str| Datom { e: e.into(), a: a.into(), v: v.into() };
    vec![
        d("d1", ":def/name", "sum-sq"),
        d("d1", ":def/uses", "clojure.core/reduce"),
        d("d1", ":def/uses", "clojure.core/+"),
        d("d1", ":def/uses", "clojure.core/map"),
        d("d2", ":def/name", "sq"),
        d("d2", ":def/uses", "clojure.core/*"),
    ]
}

#[test]
fn the_query_is_data() {
    let q = read_query(QUERY).expect("an EDN query reads");
    assert_eq!(q.find, vec!["?used".to_string()]);
    assert_eq!(q.clauses.len(), 2);
    assert_eq!(q.clauses[0][1], Term::Const(":def/name".into()));
    assert_eq!(q.clauses[1][2], Term::Var("?used".into()));
}

#[test]
fn the_query_answers_over_the_uses_graph() {
    let q = read_query(QUERY).expect("an EDN query reads");
    let mut rows = answer(&q, &uses_graph());
    rows.sort();
    assert_eq!(
        rows,
        vec![
            vec!["clojure.core/+".to_string()],
            vec!["clojure.core/map".to_string()],
            vec!["clojure.core/reduce".to_string()],
        ]
    );
}
