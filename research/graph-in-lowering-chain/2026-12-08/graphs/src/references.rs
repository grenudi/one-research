//! The graph of references between definitions, asked of rust-analyzer's database: from each definition (a
//! function, type, trait, constant, static) to each definition it names, each name resolved to what it means. The
//! same graph rustc makes in ../held, so the two can be laid side by side by where each definition's name is.

use std::collections::HashSet;
use std::path::Path;

use hir::{AsAssocItem, Crate, Semantics};
use ide::TryToNav;
use ide_db::{
    EditionedFileId, RootDatabase,
    defs::{Definition, NameRefClass},
};
use load_cargo::{LoadCargoConfig, ProcMacroServerChoice, load_workspace_at};
use project_model::{CargoConfig, RustLibSource};
use syntax::{
    AstNode, SyntaxNode,
    ast::{self, HasName},
};

/// A Cargo workspace loaded into rust-analyzer's database in our process, every target of it.
pub fn load(dir: &Path) -> (RootDatabase, vfs::Vfs) {
    let cargo_config = CargoConfig { sysroot: Some(RustLibSource::Discover), all_targets: true, ..Default::default() };
    let load_config = LoadCargoConfig {
        load_out_dirs_from_check: false,
        with_proc_macro_server: ProcMacroServerChoice::Sysroot,
        prefill_caches: false,
        num_worker_threads: 1,
        proc_macro_processes: 1,
    };
    let (db, vfs, _pm) = load_workspace_at(dir, &cargo_config, &load_config, &|_| {}).expect("the workspace loads");
    (db, vfs)
}

/// The definition a piece of source sits in: the nearest enclosing item rust-analyzer can name.
fn owner<'db>(sema: &Semantics<'db, RootDatabase>, node: &SyntaxNode) -> Option<Definition<'db>> {
    for anc in node.ancestors() {
        let d: Option<Definition<'db>> = if let Some(it) = ast::Fn::cast(anc.clone()) {
            sema.to_def(&it).map(Definition::from)
        } else if let Some(it) = ast::Struct::cast(anc.clone()) {
            sema.to_def(&it).map(|s| Definition::from(hir::Adt::from(s)))
        } else if let Some(it) = ast::Enum::cast(anc.clone()) {
            sema.to_def(&it).map(|s| Definition::from(hir::Adt::from(s)))
        } else if let Some(it) = ast::Union::cast(anc.clone()) {
            sema.to_def(&it).map(|s| Definition::from(hir::Adt::from(s)))
        } else if let Some(it) = ast::Trait::cast(anc.clone()) {
            sema.to_def(&it).map(Definition::from)
        } else if let Some(it) = ast::TypeAlias::cast(anc.clone()) {
            sema.to_def(&it).map(Definition::from)
        } else if let Some(it) = ast::Const::cast(anc.clone()) {
            sema.to_def(&it).map(Definition::from)
        } else if let Some(it) = ast::Static::cast(anc.clone()) {
            sema.to_def(&it).map(Definition::from)
        } else {
            None
        };
        if d.is_some() {
            return d;
        }
    }
    None
}

/// The graph of references in the given files: from each definition to each definition it names.
pub struct Refs<'db> {
    pub nodes: HashSet<Definition<'db>>,
    pub edges: HashSet<(Definition<'db>, Definition<'db>)>,
    pub names: usize,
    pub resolved: usize,
}

pub fn references<'db>(sema: &Semantics<'db, RootDatabase>, files: &[EditionedFileId]) -> Refs<'db> {
    let mut r = Refs { nodes: HashSet::new(), edges: HashSet::new(), names: 0, resolved: 0 };
    for &file in files {
        let tree = sema.parse(file);
        for name_ref in tree.syntax().descendants().filter_map(ast::NameRef::cast) {
            r.names += 1;
            let Some(from) = owner(sema, name_ref.syntax()) else { continue };
            let to = match NameRefClass::classify(sema, &name_ref) {
                Some(NameRefClass::Definition(d, _)) => d,
                Some(NameRefClass::FieldShorthand { field_ref, .. }) => Definition::Field(field_ref),
                _ => continue,
            };
            if matches!(to, Definition::Local(_) | Definition::GenericParam(_) | Definition::Label(_)) {
                continue;
            }
            r.resolved += 1;
            r.nodes.insert(from);
            r.nodes.insert(to);
            r.edges.insert((from, to));
        }
    }
    r
}

/// What kind of definition it is, by rust-analyzer's name for it (`Function`, `Adt`, `Module` ...); a function
/// says whether it is a trait's (`Function of trait`) or a trait impl's (`Function of trait impl`).
pub fn kind(db: &RootDatabase, d: &Definition<'_>) -> String {
    let s = format!("{d:?}");
    let name = s.split(['(', ' ', '{']).next().unwrap_or_default().to_owned();
    if let Definition::Function(f) = d
        && let Some(item) = f.as_assoc_item(db)
    {
        return match item.container(db) {
            hir::AssocItemContainer::Trait(_) => format!("{name} of trait"),
            hir::AssocItemContainer::Impl(i) if i.trait_(db).is_some() => format!("{name} of trait impl"),
            hir::AssocItemContainer::Impl(_) => name,
        };
    }
    name
}

/// Where a definition's name is - its file and the byte offset of the name - and whether a macro made it
/// (`made` or `written`), as rustc's side writes it too; a crate's root module as `-\tcrate:NAME`, a module by
/// its `mod NAME` (as rustc places it, not its file), a definition with no place in source as `-\tKIND`.
pub fn place(sema: &Semantics<'_, RootDatabase>, vfs: &vfs::Vfs, d: Definition<'_>) -> (String, &'static str) {
    let db = sema.db;
    if let Definition::Module(m) = d {
        if m.is_crate_root(db) {
            let name = m.krate(db).display_name(db).map(|n| n.canonical_name().as_str().to_owned()).unwrap_or_default();
            return (format!("-\tcrate:{name}"), "written");
        }
        if let Some(decl) = m.declaration_source(db)
            && let Some(name) = decl.value.name()
        {
            let at = decl.with_value(name.syntax()).original_file_range_rooted(db);
            let start: u32 = at.range.start().into();
            return (format!("{}\t{}", vfs.file_path(at.file_id.file_id(db)), start), "written");
        }
    }
    match d.try_to_nav(sema) {
        Some(nav) => {
            let made = if nav.def_site.is_some() { "made" } else { "written" };
            let nav = nav.call_site;
            let at: u32 = nav.focus_range.unwrap_or(nav.full_range).start().into();
            (format!("{}\t{}", vfs.file_path(nav.file_id), at), made)
        }
        None => (format!("-\t{}", kind(db, &d)), "written"),
    }
}

/// The files of the workspace's crate named `name`, as rust-analyzer's module tree has them. A package's library
/// is the one crate under the package's name: its binaries and tests are crates of their own names.
pub fn files_of(db: &RootDatabase, name: &str) -> Vec<EditionedFileId> {
    let krate = Crate::all(db)
        .into_iter()
        .find(|c| c.origin(db).is_local() && c.display_name(db).is_some_and(|n| n.canonical_name().as_str() == name))
        .expect("the crate of that name");
    let mut files = Vec::new();
    for m in krate.modules(db) {
        let f = m.definition_source_file_id(db).original_file(db);
        if !files.contains(&f) {
            files.push(f);
        }
    }
    files
}
