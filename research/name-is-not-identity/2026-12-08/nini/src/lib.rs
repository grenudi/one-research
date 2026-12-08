//! nini - name is not identity. A thing is its id: a counter, enumerated in sequence per level and never random,
//! held in memory as a number and written at the edges as `nini_` and lowercase Crockford base32, at least
//! `width` digits and more when the number needs them - one spelling per number, so ids of every width are keys of
//! one hash map. A name is a convenience beside the id: unique in its vocabulary, found by a reverse map in one
//! lookup, with a free description and alternative names that need not be unique.
//!
//! What is written here is what the research decided and measured (decisions 2026-12-08-nini-*). The id is done; the
//! vocabulary's operations are the core the builder makes (backlog nini-core) and are todo!() until then, so
//! tests/vocabulary.rs fails today by design.

use std::collections::HashMap;

/// The prefix every written id carries, so a string says what it is - a file name, a URL, an identifier alike.
pub const PREFIX: &str = "nini_";

/// Lowercase Crockford base32: 0-9 and a-z without i, l, o, u - in ASCII order, so ids of one width sort as their
/// numbers, and single-case, so a case-insensitive file system cannot fold two ids into one.
pub const ALPHABET: &[u8; 32] = b"0123456789abcdefghjkmnpqrstvwxyz";

/// The width a level writes when its file says none: 4 digits, 1 048 576 ids, before a fifth digit appears.
pub const DEFAULT_WIDTH: usize = 4;

/// An id: the number. Width is how it is written, never part of what it is.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct Id(pub u64);

impl Id {
    /// The one spelling of this number at a level of `width`: `nini_`, then the digits, zero-padded to `width`,
    /// longer only when the number needs it.
    pub fn write(self, width: usize) -> String {
        let mut digits = Vec::with_capacity(13);
        let mut n = self.0;
        loop {
            digits.push(ALPHABET[(n % 32) as usize]);
            n /= 32;
            if n == 0 {
                break;
            }
        }
        while digits.len() < width {
            digits.push(b'0');
        }
        digits.reverse();
        let mut s = String::with_capacity(PREFIX.len() + digits.len());
        s.push_str(PREFIX);
        s.push_str(std::str::from_utf8(&digits).expect("the alphabet is ASCII"));
        s
    }

    /// Read a written id back to its number, strictly: only the canonical spelling at `width` is an id, so no
    /// number has two (`nini_007` and `nini_0007` cannot both name 7). Crockford's forgiving reading (i and l as 1,
    /// o as 0, any case) belongs to a person's edge - a search box - never to the vocabulary.
    pub fn read(s: &str, width: usize) -> Option<Id> {
        let digits = s.strip_prefix(PREFIX)?;
        if digits.is_empty() || digits.len() > 13 {
            return None;
        }
        let mut n: u64 = 0;
        for c in digits.bytes() {
            let d = ALPHABET.iter().position(|&a| a == c)? as u64;
            n = n.checked_mul(32)?.checked_add(d)?;
        }
        let id = Id(n);
        (id.write(width) == s).then_some(id)
    }
}

/// How names at a level must look, set by the level's file.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Style {
    /// The default: a lowercase letter, then lowercase letters, digits and `_` - a name that is also a file name,
    /// a URL segment and an identifier in every mainstream language.
    Safe,
    /// Any text but `/`, NUL and surrounding spaces: for a level whose names are only ever shown.
    Any,
}

/// What a vocabulary says of one id.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Entry {
    /// Unique in its vocabulary: the reverse map finds its id in one lookup.
    pub name: String,
    /// Free text: what it is.
    pub description: Option<String>,
    /// Alternative names, the same thing seen from other views; free, not unique, never a key.
    pub also: Vec<String>,
    /// For a file, the extension kept on disk after the id, so programs that do not know nini still open it.
    pub ext: Option<String>,
    /// Kept on disk under its name, because a program that does not know nini looks it up by that name
    /// (Cargo.toml, .git, README.md).
    pub pinned: bool,
}

/// An id no longer in use at this level: removed, or moved away - then with the path of ids it has now.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Gone {
    pub name: String,
    pub moved_to: Option<Vec<Id>>,
}

/// One level's vocabulary, held as hash maps: by id, and the reverse by name.
#[derive(Clone, Debug)]
pub struct Vocabulary {
    pub style: Style,
    pub width: usize,
    /// Widest an id may be written before freed ids are taken again; 13 (all of u64) by default.
    pub max_width: usize,
    /// The next number the counter gives.
    pub next: u64,
    /// How many times the counter reached max_width and took freed ids again: whoever holds an old id can tell.
    pub wrapped: u32,
    pub entries: HashMap<Id, Entry>,
    pub by_name: HashMap<String, Id>,
    pub gone: HashMap<Id, Gone>,
}

/// Why the core refused.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Refused {
    NameTaken { name: String, by: Id },
    NameNotInStyle { name: String, style: Style },
    NoSuchId(Id),
    Exhausted,
}

impl Vocabulary {
    /// An empty level with the defaults.
    pub fn new() -> Vocabulary {
        Vocabulary {
            style: Style::Safe,
            width: DEFAULT_WIDTH,
            max_width: 13,
            next: 0,
            wrapped: 0,
            entries: HashMap::new(),
            by_name: HashMap::new(),
            gone: HashMap::new(),
        }
    }

    /// The id the next entry would get: the counter, or - once max_width is reached - the lowest freed id.
    pub fn next_id(&self) -> Result<Id, Refused> {
        todo!("the nini core: backlog nini-core")
    }

    /// Give the wanted name the next id: refused when the name is taken or out of the level's style.
    pub fn add(&mut self, _name: &str, _description: Option<&str>, _also: &[&str]) -> Result<Id, Refused> {
        todo!("the nini core: backlog nini-core")
    }

    /// Rename: the vocabulary changes, the id - and so the disk - does not.
    pub fn rename(&mut self, _id: Id, _name: &str) -> Result<(), Refused> {
        todo!("the nini core: backlog nini-core")
    }

    /// Remove an entry; its id is left as gone and is not given again before the counter is exhausted.
    pub fn remove(&mut self, _id: Id) -> Result<Entry, Refused> {
        todo!("the nini core: backlog nini-core")
    }

    /// Move an entry to another level: it takes a new id there and carries its name, description and also; here
    /// it is left as gone with the path it has now.
    pub fn move_to(&mut self, _id: Id, _there: &mut Vocabulary, _there_path: &[Id]) -> Result<Id, Refused> {
        todo!("the nini core: backlog nini-core")
    }

    /// The level's file as EDN (nini.edn), and the same vocabulary read back from it.
    pub fn to_edn(&self) -> String {
        todo!("the EDN adapter: backlog nini-core")
    }
    pub fn from_edn(_text: &str) -> Result<Vocabulary, String> {
        todo!("the EDN adapter: backlog nini-core")
    }

    /// Drift: the disk names a listing holds that no entry explains, and the entries whose disk name is missing.
    pub fn drift(&self, _listing: &[&str]) -> (Vec<String>, Vec<Id>) {
        todo!("the nini core: backlog nini-core")
    }
}

impl Default for Vocabulary {
    fn default() -> Self {
        Vocabulary::new()
    }
}
