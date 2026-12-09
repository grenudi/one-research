//! What the probes and the tests share: rust-analyzer's database made from one file held in memory, and the identity
//! of a definition.
//!
//! The rhizome identifies a definition by a fingerprint of its structure: formatting and the names of its locals
//! left out, and each thing it uses counted by that thing's own fingerprint (a Merkle tree), a cycle of definitions
//! counted as one group. [`fingerprint`] makes it from what rust-analyzer holds - the function's syntax and its
//! resolutions - and `same_definition` compares two. tests/identity.rs holds what it must and must not tell apart.
//!
//! [`references`] is the reference graph as the probes make it from rust-analyzer; [`compare`] sets it beside the
//! one rustc makes in-process (../held), each difference named (tests/held.rs).

pub mod compare;
pub mod fingerprint;
pub mod references;

pub use fingerprint::{Fingerprint, fingerprint};
pub use references::{load, references};

use cfg::CfgOptions;
use hir::{Crate, ModuleDef};
use ide_db::{
    ChangeWithProcMacros, FileId, RootDatabase,
    base_db::{
        AbsPathBuf, CrateGraphBuilder, CrateOrigin, CrateWorkspaceData, Env, FileSet, SourceRoot, TargetKind,
        VfsPath,
    },
};
use syntax::Edition;
use triomphe::Arc;

/// rust-analyzer's database with one crate of one file, `text`, held in memory - no file, no cargo.
pub fn db_of(text: &str) -> (RootDatabase, FileId) {
    let mut db = RootDatabase::new(None);
    let file = FileId::from_raw(0);
    let mut files = FileSet::default();
    files.insert(file, VfsPath::new_virtual_path("/lib.rs".to_owned()));
    let mut change = ChangeWithProcMacros::default();
    change.set_roots(vec![SourceRoot::new_local(files)]);
    let mut crates = CrateGraphBuilder::default();
    crates.add_crate_root(
        file,
        Edition::CURRENT,
        None,
        None,
        CfgOptions::default(),
        None,
        Env::default(),
        CrateOrigin::Local { repo: None, name: None },
        Vec::new(),
        TargetKind::Lib { is_proc_macro: false },
        Arc::new(AbsPathBuf::assert_utf8("/".into())),
        Arc::new(CrateWorkspaceData { target: Err("no layout".into()), toolchain: None }),
    );
    change.change_file(file, Some(text.to_owned()));
    change.set_crate_graph(crates);
    db.apply_change(change);
    (db, file)
}

/// The function of that name at the crate's root, or in a module of it given as `module::name`.
fn function(db: &RootDatabase, path: &str) -> hir::Function {
    let (module, name) = path.rsplit_once("::").unwrap_or(("", path));
    let krate = Crate::all(db).into_iter().find(|c| c.origin(db).is_local()).expect("the crate");
    let m = krate
        .modules(db)
        .into_iter()
        .find(|m| m.name(db).map(|n| n.as_str().to_owned()).unwrap_or_default() == module)
        .expect("the module");
    m.declarations(db)
        .into_iter()
        .find_map(|d| match d {
            ModuleDef::Function(f) if f.name(db).as_str() == name => Some(f),
            _ => None,
        })
        .expect("the function")
}

/// Whether two functions in `text` are the same definition: their [`fingerprint`]s are equal - the same structure
/// over the same things, whatever the formatting, the names of locals and the names of the functions.
pub fn same_definition(text: &str, a: &str, b: &str) -> bool {
    let (db, _) = db_of(text);
    let of = |path: &str| fingerprint(&db, hir::attach_db(&db, || function(&db, path)));
    of(a) == of(b)
}

/// The fingerprint of the function at `path` (`name`, or `module::name`) in `text`.
pub fn fingerprint_of(text: &str, path: &str) -> Fingerprint {
    let (db, _) = db_of(text);
    fingerprint(&db, hir::attach_db(&db, || function(&db, path)))
}
