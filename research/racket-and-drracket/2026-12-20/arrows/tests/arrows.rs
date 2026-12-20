// The tests of decision 2026-12-20-take-check-syntaxs-arrows-not-racket (question racket-and-drracket): DrRacket's
// Check Syntax draws an arrow from each binding to each of its uses, made by the expander, and rebuilds every arrow
// by expanding the whole module again after each edit (measured: 4.5 s on a 6,005-line module). For Rust the same
// arrows come from rust-analyzer's references, asked in-process - `the_arrows_come_from_the_bindings` passes. What
// one wants beyond Racket is the graph held and moved by the edit, not remade from the whole text:
// `the_arrows_follow_an_edit_without_the_whole_text` FAILS 2026-12-20: the host takes only a file's whole text
// (lens::tell), the same seam as backlog lens-host-takes-the-tree.
use lens::{host, tell};
use ra_ap_ide::{AnalysisHost, FileId, FilePosition, FindAllRefsConfig, RaFixtureConfig, TextSize};

const PROBE: &str = "struct Circle { radius: f64 }\n\
fn area(c: &Circle) -> f64 { c.radius * c.radius }\n\
fn total() -> f64 { let circles = [Circle { radius: 1.0 }]; let first = &circles[0]; area(first) + area(&circles[0]) }\n";

/// The arrows from the binding at `offset`: the start of each use, as Check Syntax would draw them.
fn arrows(host: &AnalysisHost, file: FileId, offset: usize) -> Vec<usize> {
    let position = FilePosition {
        file_id: file,
        offset: TextSize::from(offset as u32),
    };
    let config = FindAllRefsConfig {
        search_scope: None,
        ra_fixture: RaFixtureConfig::default(),
        exclude_imports: false,
        exclude_tests: false,
    };
    let found = host
        .analysis()
        .find_all_refs(position, &config)
        .expect("not cancelled")
        .unwrap_or_default();
    let mut uses: Vec<usize> = found
        .iter()
        .flat_map(|r| r.references.get(&file).into_iter().flatten())
        .map(|(range, _)| u32::from(range.start()) as usize)
        .collect();
    uses.sort();
    uses
}

#[test]
fn the_arrows_come_from_the_bindings() {
    let (host, file) = host(PROBE);
    let binding = PROBE.find("circles =").unwrap();
    let uses = arrows(&host, file, binding);
    let expected: Vec<usize> = PROBE
        .match_indices("&circles[0]")
        .map(|(i, _)| i + 1)
        .collect();
    assert_eq!(uses, expected, "two arrows from `circles`, to its two uses");
    let area = PROBE.find("fn area").unwrap() + 3;
    assert_eq!(
        arrows(&host, file, area).len(),
        2,
        "two arrows from `area`, to its two calls"
    );
}

#[test]
fn the_arrows_follow_an_edit_without_the_whole_text() {
    let mut text = PROBE.to_owned();
    let (mut host, file) = host(&text);
    let at = text.find("area(first)").unwrap();
    text.replace_range(at..at + "area(first)".len(), "area(first) * 2.0");
    let handed = tell(&mut host, file, &text);
    let area = text.find("fn area").unwrap() + 3;
    assert_eq!(
        arrows(&host, file, area).len(),
        2,
        "the arrows are right after the edit"
    );
    assert!(
        handed <= 6,
        "the edit (6 bytes) moves the arrows, not the whole file ({handed} bytes handed)"
    );
}
