//! rust-analyzer's graphs, held live in our own process and counted - no LSP, no file written, nothing parsed back.
//! It loads a Cargo workspace (DIR) into rust-analyzer's database, linked in from grenudi's cutting, and asks it:
//! - the crate graph: crates and their dependency edges;
//! - name resolution's result: every module and every definition it declares, in every crate;
//! - the graph closest to the rhizome's: in the workspace's own crates, each definition (a function, a type, a
//!   constant ...) and the definitions it names - each name resolved to the definition it means;
//! - each function's control flow: rust-analyzer's own MIR, basic blocks and the jumps between them.
//! Then it edits one function in memory (the database's input, not a file) and asks the reference graph again, to
//! count how much of it the edit moved and how long the asking took.
//!
//! Usage: `ra DIR`. Exits non-zero if a check fails.

use std::collections::{HashMap, HashSet};
use std::path::Path;
use std::time::Instant;

use hir::{Crate, DefWithBody, ModuleDef, Semantics, db::HirDatabase};
use ide_db::{
    EditionedFileId, FileId, RootDatabase,
    base_db::SourceDatabase,
    defs::{Definition, NameRefClass},
};
use load_cargo::{LoadCargoConfig, ProcMacroServerChoice, load_workspace_at};
use project_model::{CargoConfig, RustLibSource};
use syntax::{AstNode, SyntaxNode, ast};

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
struct Refs<'db> {
    nodes: HashSet<Definition<'db>>,
    edges: HashSet<(Definition<'db>, Definition<'db>)>,
    names: usize,
    resolved: usize,
}

fn references<'db>(sema: &Semantics<'db, RootDatabase>, files: &[EditionedFileId]) -> Refs<'db> {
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

fn main() {
    let dir = std::env::args().nth(1).expect("usage: ra DIR");
    let mut failed = 0;

    let cargo_config = CargoConfig {
        sysroot: Some(RustLibSource::Discover),
        all_targets: true,
        ..Default::default()
    };
    let load_config = LoadCargoConfig {
        load_out_dirs_from_check: false,
        with_proc_macro_server: ProcMacroServerChoice::Sysroot,
        prefill_caches: false,
        num_worker_threads: 1,
        proc_macro_processes: 1,
    };
    let t = Instant::now();
    let (mut db, _vfs, _pm) =
        load_workspace_at(Path::new(&dir), &cargo_config, &load_config, &|_| {}).expect("the workspace loads");
    println!("loaded into rust-analyzer's database in-process in {:?}", t.elapsed());

    let (local_files, local_fns) = {
        let db_ref: &RootDatabase = &db;
        hir::attach_db(db_ref, || {
            // 1. The crate graph.
            let crates = Crate::all(db_ref);
            let deps: usize = crates.iter().map(|c| c.dependencies(db_ref).len()).sum();
            let local: Vec<Crate> = crates.iter().copied().filter(|c| c.origin(db_ref).is_local()).collect();
            println!("crate graph: {} crates, {} dependency edges; {} of them the workspace's own", crates.len(), deps, local.len());
            if crates.is_empty() || deps == 0 {
                failed += 1;
            }

            // 2. Name resolution's result, in every crate: modules and the definitions they declare.
            let t = Instant::now();
            let (mut modules, mut defs, mut local_defs) = (0usize, 0usize, 0usize);
            for c in &crates {
                for m in c.modules(db_ref) {
                    modules += 1;
                    let n = m.declarations(db_ref).len();
                    defs += n;
                    if c.origin(db_ref).is_local() {
                        local_defs += n;
                    }
                }
            }
            println!("name resolution (DefMap), every crate: {modules} modules, {defs} definitions ({local_defs} in the workspace's own crates), asked in {:?}", t.elapsed());

            // The workspace's own files and functions.
            let mut files: Vec<EditionedFileId> = Vec::new();
            let mut fns: Vec<hir::Function> = Vec::new();
            for c in &local {
                for m in c.modules(db_ref) {
                    let f = m.definition_source_file_id(db_ref).original_file(db_ref);
                    if !files.contains(&f) {
                        files.push(f);
                    }
                    for d in m.declarations(db_ref) {
                        if let ModuleDef::Function(f) = d {
                            fns.push(f);
                        }
                    }
                    for i in m.impl_defs(db_ref) {
                        for it in i.items(db_ref) {
                            if let hir::AssocItem::Function(f) = it {
                                fns.push(f);
                            }
                        }
                    }
                }
            }
            (files, fns)
        })
    };

    // 3. The reference graph of the workspace's own crates: definition -> the definitions it names.
    let first = {
        let sema = Semantics::new(&db);
        let t = Instant::now();
        let r = references(&sema, &local_files);
        let took = t.elapsed();
        let leaving = r
            .edges
            .iter()
            .filter(|(_, to)| !to.krate(&db).is_some_and(|k| k.origin(&db).is_local()))
            .count();
        println!(
            "reference graph, {} files of the workspace: {} names read, {} resolved to a definition; {} definitions, {} edges ({} of them to definitions outside, in dependencies or std), asked in {:?}",
            local_files.len(), r.names, r.resolved, r.nodes.len(), r.edges.len(), leaving, took
        );
        if r.edges.is_empty() {
            failed += 1;
        }
        let mut out: HashMap<String, usize> = HashMap::new();
        for (from, _) in &r.edges {
            *out.entry(from.name(&db).map(|n| n.as_str().to_owned()).unwrap_or_default()).or_default() += 1;
        }
        let mut top: Vec<_> = out.into_iter().collect();
        top.sort_by(|a, b| b.1.cmp(&a.1).then(a.0.cmp(&b.0)));
        println!("  most outgoing: {:?}", &top[..top.len().min(5)]);
        let keys: HashSet<String> = r.edges.iter().map(|e| format!("{e:?}")).collect();
        (r.nodes.len(), r.edges.len(), keys)
    };

    // 4. Control flow inside each function: rust-analyzer's own MIR.
    {
        let db_ref: &RootDatabase = &db;
        hir::attach_db(db_ref, || {
            let t = Instant::now();
            let (mut bodies, mut blocks, mut jumps, mut errors) = (0usize, 0usize, 0usize, 0usize);
            for f in &local_fns {
                let Ok(id) = hir_def::DefWithBodyId::try_from(DefWithBody::from(*f)) else { continue };
                match db_ref.mir_body(id.into()) {
                    Ok(body) => {
                        bodies += 1;
                        for (_, bb) in body.basic_blocks.iter() {
                            blocks += 1;
                            if let Some(term) = &bb.terminator {
                                jumps += successors(&term.kind);
                            }
                        }
                    }
                    Err(_) => errors += 1,
                }
            }
            println!(
                "MIR (rust-analyzer's own), {} functions: {bodies} bodies lowered ({errors} not), {blocks} basic blocks, {jumps} control-flow edges, asked in {:?}",
                local_fns.len(), t.elapsed()
            );
            if bodies == 0 {
                failed += 1;
            }
        });
    }

    // 5. Live: one function edited in memory, the graph asked again.
    let (file, mut text, at, open) = local_files
        .iter()
        .find_map(|f| {
            let file: FileId = f.file_id(&db);
            let text = db.file_text(file).text(&db).to_string();
            // the first function with a body: its `{` comes before any `;`
            let at = text.match_indices("fn ").map(|(i, _)| i).find(|&i| {
                let rest = &text[i..];
                matches!((rest.find('{'), rest.find(';')), (Some(o), Some(s)) if o < s)
            })?;
            let open = text[at..].find('{')?;
            Some((file, text, at, open))
        })
        .expect("a function with a body in the workspace's files");
    text.insert_str(at + open + 1, " let _graph_probe = core::hint::black_box(core::time::Duration::ZERO); ");
    let mut change = ide_db::ChangeWithProcMacros::default();
    change.change_file(file, Some(text));
    let t = Instant::now();
    db.apply_change(change);
    let applied = t.elapsed();
    let sema = Semantics::new(&db);
    let t = Instant::now();
    let r = references(&sema, &local_files);
    let took = t.elapsed();
    let keys: HashSet<String> = r.edges.iter().map(|e| format!("{e:?}")).collect();
    let came = keys.difference(&first.2).count();
    let went = first.2.difference(&keys).count();
    println!(
        "after one edit in memory (a call to black_box(Duration::ZERO) added to one function): applied in {applied:?}; graph asked again in {took:?}: {} definitions ({:+}), {} edges ({:+}): {came} edges came, {went} went",
        r.nodes.len(),
        r.nodes.len() as isize - first.0 as isize,
        r.edges.len(),
        r.edges.len() as isize - first.1 as isize
    );
    if came == 0 {
        failed += 1;
    }

    if failed > 0 {
        eprintln!("{failed} check(s) failed");
        std::process::exit(1);
    }
}

fn successors(kind: &hir::mir::TerminatorKind) -> usize {
    use hir::mir::TerminatorKind as K;
    match kind {
        K::Goto { .. } => 1,
        K::SwitchInt { targets, .. } => targets.all_targets().len(),
        K::Drop { unwind, .. } => 1 + unwind.is_some() as usize,
        K::Call { target, cleanup, .. } => target.is_some() as usize + cleanup.is_some() as usize,
        K::Assert { cleanup, .. } => 1 + cleanup.is_some() as usize,
        K::Yield { drop, .. } => 1 + drop.is_some() as usize,
        K::FalseEdge { .. } => 2,
        K::FalseUnwind { unwind, .. } => 1 + unwind.is_some() as usize,
        _ => 0,
    }
}
