//! The failing test of the nini core (backlog nini-core): a level's vocabulary gives ids in sequence, keeps names
//! unique by one reverse lookup, renames without touching the disk, carries a moved entry's names and leaves the id
//! behind as gone, takes freed ids only at the cap, writes nini.edn and reads it back, and finds drift. Every
//! operation is todo!() in src/lib.rs, so each test fails until the builder makes the core.
use nini::{Id, Refused, Style, Vocabulary};

#[test]
fn ids_are_given_in_sequence_and_names_are_unique_by_one_lookup() {
    let mut v = Vocabulary::new();
    assert_eq!(v.add("research", Some("what was found"), &["findings"]).unwrap(), Id(0));
    assert_eq!(v.add("notes", None, &["findings"]).unwrap(), Id(1), "an alternative name need not be unique");
    assert_eq!(v.add("research", None, &[]), Err(Refused::NameTaken { name: "research".into(), by: Id(0) }));
    assert_eq!(v.by_name["notes"], Id(1));
    assert_eq!(
        v.add("My Notes", None, &[]),
        Err(Refused::NameNotInStyle { name: "My Notes".into(), style: Style::Safe })
    );
}

#[test]
fn a_rename_changes_the_vocabulary_and_never_the_id() {
    let mut v = Vocabulary::new();
    let id = v.add("draft", None, &[]).unwrap();
    v.rename(id, "paper").unwrap();
    assert_eq!(v.entries[&id].name, "paper");
    assert_eq!(v.by_name.get("draft"), None);
    assert_eq!(v.by_name["paper"], id);
}

#[test]
fn a_removed_id_is_not_given_again_before_the_cap() {
    let mut v = Vocabulary::new();
    let a = v.add("a", None, &[]).unwrap();
    v.remove(a).unwrap();
    assert!(v.gone.contains_key(&a));
    assert_eq!(v.add("b", None, &[]).unwrap(), Id(1));
}

#[test]
fn at_the_cap_the_lowest_freed_id_is_taken_and_the_level_says_it_wrapped() {
    let mut v = Vocabulary::new();
    v.max_width = 1; // 32 ids: a level that creates and deletes in a loop
    for n in 0..32 {
        v.add(&format!("t{n}"), None, &[]).unwrap();
    }
    assert_eq!(v.next_id(), Err(Refused::Exhausted));
    v.remove(Id(5)).unwrap();
    v.remove(Id(3)).unwrap();
    assert_eq!(v.add("again", None, &[]).unwrap(), Id(3));
    assert_eq!(v.wrapped, 1);
}

#[test]
fn a_move_gives_a_new_id_there_carries_the_names_and_leaves_the_path_here() {
    let mut here = Vocabulary::new();
    let mut there = Vocabulary::new();
    there.add("taken", None, &[]).unwrap();
    let id = here.add("paper", Some("the draft"), &["article"]).unwrap();
    let new = here.move_to(id, &mut there, &[Id(7)]).unwrap();
    assert_eq!(new, Id(1));
    assert_eq!(there.entries[&new].also, vec!["article".to_string()]);
    assert_eq!(here.gone[&id].moved_to, Some(vec![Id(7), Id(1)]));
}

#[test]
fn the_level_file_is_edn_and_reads_back_whole() {
    let mut v = Vocabulary::new();
    v.add("research", Some("what was found; with \"quotes\""), &["findings", "notes"]).unwrap();
    let text = v.to_edn();
    assert!(text.contains(":nini_0000"), "{text}");
    let back = Vocabulary::from_edn(&text).unwrap();
    assert_eq!(back.entries, v.entries);
    assert_eq!(back.next, v.next);
}

#[test]
fn drift_is_what_the_disk_holds_that_no_entry_explains_and_the_reverse() {
    let mut v = Vocabulary::new();
    v.add("research", None, &[]).unwrap();
    v.add("notes", None, &[]).unwrap();
    let (unexplained, missing) = v.drift(&["nini_0000", "stray.txt", "nini.edn"]);
    assert_eq!(unexplained, vec!["stray.txt".to_string()]);
    assert_eq!(missing, vec![Id(1)]);
}
