//! The id as decided, checked: passes today (decisions 2026-12-08-nini-ids-are-crockford-counters and
//! 2026-12-08-nini-ids-grow-one-digit-and-wrap-at-the-cap).
use nini::{DEFAULT_WIDTH, Id};
use std::collections::HashMap;

#[test]
fn an_id_is_written_with_its_prefix_at_the_default_width() {
    assert_eq!(Id(0).write(DEFAULT_WIDTH), "nini_0000");
    assert_eq!(Id(31).write(DEFAULT_WIDTH), "nini_000z");
    assert_eq!(Id(32).write(DEFAULT_WIDTH), "nini_0010");
    assert_eq!(Id(32u64.pow(4) - 1).write(DEFAULT_WIDTH), "nini_zzzz");
}

#[test]
fn the_width_grows_one_digit_by_itself_and_each_number_has_one_spelling() {
    let first_five = Id(32u64.pow(4));
    assert_eq!(first_five.write(DEFAULT_WIDTH), "nini_10000");
    assert_eq!(Id::read("nini_10000", DEFAULT_WIDTH), Some(first_five));
    assert_eq!(Id::read("nini_00007", DEFAULT_WIDTH), None, "a padded spelling is not an id");
    assert_eq!(Id::read("nini_0007", DEFAULT_WIDTH), Some(Id(7)));
    assert_eq!(Id(u64::MAX).write(DEFAULT_WIDTH).len(), "nini_".len() + 13);
    assert_eq!(Id::read(&Id(u64::MAX).write(DEFAULT_WIDTH), DEFAULT_WIDTH), Some(Id(u64::MAX)));
}

#[test]
fn ids_of_mixed_widths_are_keys_of_one_hash_map() {
    let mut map: HashMap<Id, &str> = HashMap::new();
    map.insert(Id::read("nini_zzzz", DEFAULT_WIDTH).unwrap(), "last of four");
    map.insert(Id::read("nini_10000", DEFAULT_WIDTH).unwrap(), "first of five");
    assert_eq!(map[&Id(32u64.pow(4) - 1)], "last of four");
    assert_eq!(map[&Id(32u64.pow(4))], "first of five");
}

#[test]
fn ids_of_one_width_sort_as_their_numbers_and_across_widths_do_not() {
    let mut written: Vec<(String, u64)> = (0..32u64.pow(3)).map(|n| (Id(n).write(DEFAULT_WIDTH), n)).collect();
    written.sort();
    assert!(written.windows(2).all(|w| w[0].1 < w[1].1));
    // the order across a change of width is the number's, held in memory - text puts nini_10000 before nini_zzzz
    assert!("nini_10000" < "nini_zzzz");
}

#[test]
fn ids_are_safe_as_file_names_urls_and_identifiers_and_fold_to_nothing_else() {
    for n in [0u64, 1, 31, 32, 1_048_575, 1_048_576, u64::MAX] {
        let s = Id(n).write(DEFAULT_WIDTH);
        assert!(s.bytes().all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'_'), "{s}");
        assert!(s.as_bytes()[0].is_ascii_alphabetic(), "an identifier starts with a letter: {s}");
        assert_eq!(s.to_lowercase(), s, "single case: a case-insensitive file system folds nothing");
        assert!(!s["nini_".len()..].contains(['i', 'l', 'o', 'u']), "no look-alikes of 1 and 0, fewer words: {s}");
    }
}
