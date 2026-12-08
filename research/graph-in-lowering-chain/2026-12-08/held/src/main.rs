//! rustc's own graphs, held live in our process: cargo runs `held` as the workspace's rustc
//! (`RUSTC_WORKSPACE_WRAPPER=held cargo check --lib`); for the crate named in `HELD_CRATE` it runs the compiler
//! in-process through rustc_driver and, after analysis, asks the type context (TyCtxt):
//! - name resolution's result: every definition of the crate (its DefIds) and their kinds;
//! - each definition's DefPathHash - rustc's stable name for it across sessions - checked unique;
//! - MIR: each local body's blocks, statements and jumps, as `optimized_mir` holds them;
//! - the query dependency graph so far (`-Z query-dep-graph`, added here): its nodes and edges;
//! - the reference graph, made as rust-analyzer's is made (graphs/src/references.rs): from each definition
//!   (a function, type, trait, constant, static) to each definition it names - paths, method calls, fields - each
//!   target keyed by the file and byte offset of its name, written to `HELD_OUT` for graphs/tests/held.rs.
//!
//! Every other crate is compiled as plain rustc would. `HELD_SAME=a,b` instead asks rustc's stable hash of two
//! functions' MIR and says whether they are equal.
#![feature(rustc_private)]
extern crate rustc_abi;
extern crate rustc_data_structures;
extern crate rustc_driver;
extern crate rustc_hir;
extern crate rustc_interface;
extern crate rustc_middle;
extern crate rustc_span;

use std::collections::{BTreeMap, HashSet};
use std::fmt::Write as _;

use rustc_data_structures::fingerprint::Fingerprint;
use rustc_data_structures::stable_hash::{StableHash, StableHasher};
use rustc_hir::def::{CtorOf, DefKind, Res};
use rustc_hir::def_id::{DefId, LocalDefId};
use rustc_hir::intravisit::{self, Visitor};
use rustc_hir::{self as hir, HirId};
use rustc_middle::hir::nested_filter;
use rustc_middle::ty::{self, TyCtxt, TypeckResults};
use rustc_span::Span;

/// Where a definition's name is: its file and the byte offset of the name in it, or `-` and why not.
fn key(tcx: TyCtxt<'_>, def: DefId) -> String {
    if def.is_crate_root() {
        return format!("-\tcrate:{}", tcx.crate_name(def.krate));
    }
    let Some(span) = tcx.def_ident_span(def) else { return format!("-\t{:?}", tcx.def_kind(def)) };
    located(tcx, span)
}

/// Whether a macro made the definition (its name came out of an expansion): `made`, else `written`.
fn made(tcx: TyCtxt<'_>, def: DefId) -> &'static str {
    if tcx.def_ident_span(def).is_some_and(|s| s.from_expansion()) { "made" } else { "written" }
}

/// A definition's kind as rustc names it; a method says whether it is a trait's or a trait impl's.
fn kind(tcx: TyCtxt<'_>, def: DefId) -> String {
    let k = tcx.def_kind(def);
    if k == DefKind::AssocFn {
        return match tcx.def_kind(tcx.parent(def)) {
            DefKind::Trait => "AssocFn of trait".to_owned(),
            DefKind::Impl { of_trait: true } => "AssocFn of trait impl".to_owned(),
            _ => "AssocFn".to_owned(),
        };
    }
    format!("{k:?}")
}

fn located(tcx: TyCtxt<'_>, span: Span) -> String {
    let sm = tcx.sess.source_map();
    let file = sm.lookup_source_file(span.lo());
    let name = format!("{}", file.name.prefer_local_unconditionally());
    format!("{}\t{}", name, (span.lo() - file.start_pos).0)
}

/// The definition a name sits in, as rust-analyzer's `owner` finds it: the nearest enclosing function, type,
/// trait, constant or static. A use or an impl is passed through to what holds it - a function, when it is written
/// inside one; at a module, none.
fn owner(tcx: TyCtxt<'_>, id: HirId) -> Option<LocalDefId> {
    let mut d = id.owner.def_id;
    loop {
        match tcx.def_kind(d) {
            DefKind::Fn
            | DefKind::AssocFn
            | DefKind::Struct
            | DefKind::Enum
            | DefKind::Union
            | DefKind::Trait
            | DefKind::TyAlias
            | DefKind::AssocTy
            | DefKind::Const
            | DefKind::AssocConst
            | DefKind::Static { .. } => return Some(d),
            DefKind::Mod | DefKind::ForeignMod => return None,
            _ => d = tcx.opt_local_parent(d)?,
        }
    }
}

struct Edges<'tcx> {
    tcx: TyCtxt<'tcx>,
    typeck: Option<&'tcx TypeckResults<'tcx>>,
    /// set while walking under a node that came out of a macro's expansion
    in_macro: usize,
    /// set while walking a pattern
    in_pat: usize,
    /// from, to, target kind, where the name is (`macro`: under an expansion, `pattern`, `source`), whether a
    /// macro made the target
    out: HashSet<(String, String, String, &'static str, &'static str)>,
    /// names rustc resolves that are not a definition with a DefId: why, counted
    not_defs: BTreeMap<String, usize>,
}

impl<'tcx> Edges<'tcx> {
    fn edge(&mut self, at: HirId, to: DefId) {
        let Some(from) = owner(self.tcx, at) else { return };
        let to = match self.tcx.def_kind(to) {
            // a tuple struct's or variant's constructor is named by the struct or the variant, as rust-analyzer has it
            DefKind::Ctor(CtorOf::Struct | CtorOf::Variant, _) => self.tcx.parent(to),
            DefKind::TyParam | DefKind::ConstParam | DefKind::LifetimeParam => return,
            _ => to,
        };
        let at = if self.in_macro > 0 {
            "macro"
        } else if self.in_pat > 0 {
            "pattern"
        } else {
            "source"
        };
        let e = (key(self.tcx, from.to_def_id()), key(self.tcx, to), kind(self.tcx, to), at, made(self.tcx, to));
        self.out.insert(e);
    }

    fn res(&mut self, at: HirId, res: Res) {
        match res {
            Res::Def(_, d) => self.edge(at, d),
            Res::Local(_) | Res::Err => {}
            other => {
                if owner(self.tcx, at).is_some() {
                    let why = match other {
                        Res::PrimTy(_) => "a primitive type",
                        Res::SelfTyParam { .. } | Res::SelfTyAlias { .. } => "Self",
                        Res::SelfCtor(_) => "Self as a constructor",
                        Res::ToolMod => "a tool module",
                        Res::NonMacroAttr(_) => "an attribute",
                        _ => "other",
                    };
                    *self.not_defs.entry(why.to_owned()).or_default() += 1;
                }
            }
        }
    }

    fn field(&mut self, at: HirId, adt_ty: ty::Ty<'tcx>, variant: Option<DefId>, idx: rustc_abi::FieldIdx) {
        if let ty::Adt(adt, _) = adt_ty.peel_refs().kind() {
            let v = match variant {
                Some(v) if adt.is_enum() => adt.variant_with_id(v),
                _ => adt.non_enum_variant(),
            };
            if let Some(f) = v.fields.get(idx) {
                self.edge(at, f.did);
            }
        }
    }
}

impl<'tcx> Visitor<'tcx> for Edges<'tcx> {
    // bodies are walked inside their item; every item, nested ones too, comes from visit_all_item_likes_in_crate
    type NestedFilter = nested_filter::OnlyBodies;

    fn maybe_tcx(&mut self) -> Self::MaybeTyCtxt {
        self.tcx
    }

    fn visit_nested_body(&mut self, id: hir::BodyId) {
        let before = self.typeck.replace(self.tcx.typeck_body(id));
        let body = self.tcx.hir_body(id);
        self.visit_body(body);
        self.typeck = before;
    }

    fn visit_path(&mut self, path: &hir::Path<'tcx>, id: HirId) {
        let under = path.span.from_expansion();
        self.in_macro += under as usize;
        for seg in path.segments {
            self.res(seg.hir_id, seg.res);
        }
        // a use's last name: its resolution is the path's (one per namespace), the segment's is left Err
        if let Some(last) = path.segments.last()
            && last.res == Res::Err
        {
            self.res(last.hir_id, path.res);
        }
        intravisit::walk_path(self, path);
        self.in_macro -= under as usize;
        let _ = id;
    }

    fn visit_qpath(&mut self, qpath: &'tcx hir::QPath<'tcx>, id: HirId, span: Span) {
        if let hir::QPath::TypeRelative(_, seg) = qpath
            && let Some(t) = self.typeck
            && let Some(d) = t.type_dependent_def_id(id)
        {
            let under = span.from_expansion();
            self.in_macro += under as usize;
            self.edge(seg.hir_id, d);
            self.in_macro -= under as usize;
        }
        intravisit::walk_qpath(self, qpath, id)
    }

    fn visit_expr(&mut self, e: &'tcx hir::Expr<'tcx>) {
        let under = e.span.from_expansion();
        self.in_macro += under as usize;
        if let Some(t) = self.typeck {
            match e.kind {
                hir::ExprKind::MethodCall(seg, ..) => {
                    if let Some(d) = t.type_dependent_def_id(e.hir_id) {
                        self.edge(seg.hir_id, d);
                    }
                }
                hir::ExprKind::Field(base, _) => {
                    if let Some(idx) = t.opt_field_index(e.hir_id) {
                        self.field(e.hir_id, t.expr_ty_adjusted(base), None, idx);
                    }
                }
                hir::ExprKind::Struct(qpath, fields, _) => {
                    let variant = match t.qpath_res(qpath, e.hir_id) {
                        Res::Def(DefKind::Variant, v) => Some(v),
                        Res::Def(DefKind::Ctor(..), c) => Some(self.tcx.parent(c)),
                        _ => None,
                    };
                    for f in fields {
                        if let Some(idx) = t.opt_field_index(f.hir_id) {
                            self.field(f.hir_id, t.expr_ty(e), variant, idx);
                        }
                    }
                }
                _ => {}
            }
        }
        intravisit::walk_expr(self, e);
        self.in_macro -= under as usize;
    }

    fn visit_pat(&mut self, p: &'tcx hir::Pat<'tcx>) {
        let under = p.span.from_expansion();
        self.in_macro += under as usize;
        self.in_pat += 1;
        if let (Some(t), hir::PatKind::Struct(qpath, fields, _)) = (self.typeck, &p.kind) {
            let variant = match t.qpath_res(qpath, p.hir_id) {
                Res::Def(DefKind::Variant, v) => Some(v),
                _ => None,
            };
            for f in *fields {
                if let Some(idx) = t.opt_field_index(f.hir_id) {
                    self.field(f.hir_id, t.pat_ty(p), variant, idx);
                }
            }
        }
        intravisit::walk_pat(self, p);
        self.in_pat -= 1;
        self.in_macro -= under as usize;
    }

    fn visit_item(&mut self, i: &'tcx hir::Item<'tcx>) {
        // what a derive or another macro wrote is not in the source rust-analyzer reads; it is counted as under one
        let under = i.span.from_expansion();
        self.in_macro += under as usize;
        intravisit::walk_item(self, i);
        self.in_macro -= under as usize;
    }

    fn visit_impl_item(&mut self, i: &'tcx hir::ImplItem<'tcx>) {
        let under = i.span.from_expansion();
        self.in_macro += under as usize;
        intravisit::walk_impl_item(self, i);
        self.in_macro -= under as usize;
    }
}

fn held(tcx: TyCtxt<'_>) -> String {
    let mut said = String::new();
    // 1. name resolution's result: the crate's definitions
    let defs: Vec<LocalDefId> = tcx.iter_local_def_id().collect();
    let mut kinds: BTreeMap<String, usize> = BTreeMap::new();
    for &d in &defs {
        *kinds.entry(format!("{:?}", tcx.def_kind(d))).or_default() += 1;
    }
    let mut top: Vec<_> = kinds.iter().collect();
    top.sort_by(|a, b| b.1.cmp(a.1));
    writeln!(said, "definitions (DefIds) of the crate: {}; by kind, most first: {:?}", defs.len(), &top[..top.len().min(8)]).unwrap();
    // 2. DefPathHash: rustc's stable name of each definition
    let hashes: HashSet<_> = defs.iter().map(|&d| tcx.def_path_hash(d.to_def_id())).collect();
    let sample = defs.iter().find(|&&d| tcx.def_kind(d) == DefKind::Fn).copied().unwrap_or(defs[0]);
    writeln!(
        said,
        "DefPathHashes: {} for {} definitions ({}); e.g. {} = {:?}",
        hashes.len(),
        defs.len(),
        if hashes.len() == defs.len() { "unique" } else { "NOT unique" },
        tcx.def_path_str(sample.to_def_id()),
        tcx.def_path_hash(sample.to_def_id())
    )
    .unwrap();
    // 3. MIR
    let (mut bodies, mut blocks, mut stmts, mut jumps) = (0usize, 0usize, 0usize, 0usize);
    for &d in tcx.mir_keys(()) {
        if matches!(tcx.def_kind(d), DefKind::Fn | DefKind::AssocFn | DefKind::Closure) && tcx.is_mir_available(d) {
            let body = tcx.optimized_mir(d);
            bodies += 1;
            blocks += body.basic_blocks.len();
            stmts += body.basic_blocks.iter().map(|b| b.statements.len()).sum::<usize>();
            jumps += body.basic_blocks.iter().map(|b| b.terminator().successors().count()).sum::<usize>();
        }
    }
    writeln!(
        said,
        "MIR (optimized_mir) of the crate's functions and closures: {bodies} bodies, {blocks} basic blocks, {stmts} statements, {jumps} control-flow edges"
    )
    .unwrap();
    // 4. the reference graph
    let mut v = Edges { tcx, typeck: None, in_macro: 0, in_pat: 0, out: HashSet::new(), not_defs: BTreeMap::new() };
    tcx.hir_visit_all_item_likes_in_crate(&mut v);
    let under = v.out.iter().filter(|e| e.3 == "macro").count();
    writeln!(
        said,
        "reference graph: {} edges from definition to definition ({} of them under a macro's expansion); names resolved to no definition: {:?}",
        v.out.len(),
        under,
        v.not_defs
    )
    .unwrap();
    if let Ok(path) = std::env::var("HELD_OUT") {
        let mut lines: Vec<String> = v
            .out
            .iter()
            .map(|(f, t, k, at, made)| format!("{f}\t{t}\t{k}\t{at}\t{made}"))
            .collect();
        lines.sort();
        std::fs::write(path, lines.join("\n") + "\n").expect("HELD_OUT is written");
    }
    // 5. the query dependency graph, as it stands after analysis
    match tcx.dep_graph.retained_dep_graph() {
        Some(q) => writeln!(said, "query dependency graph after analysis: {} nodes, {} edges", q.nodes().len(), q.edges().len()).unwrap(),
        None => writeln!(said, "query dependency graph: not retained (no -Zquery-dep-graph)").unwrap(),
    }
    said
}

/// rustc's stable hash (HashStable, the hashing its incremental cache uses) of a function's optimized MIR - the
/// nearest thing rustc has to a definition's fingerprint. `HELD_SAME=a,b` names two functions by their paths.
fn same(tcx: TyCtxt<'_>, pair: &str) -> String {
    let find = |p: &str| {
        tcx.hir_body_owners().find(|&d| tcx.def_path_str(d.to_def_id()) == p).unwrap_or_else(|| panic!("no function {p}"))
    };
    let hash = |d: LocalDefId| -> Fingerprint {
        let body = tcx.optimized_mir(d);
        tcx.with_stable_hashing_context(|mut hcx| {
            let mut h = StableHasher::new();
            body.stable_hash(&mut hcx, &mut h);
            h.finish()
        })
    };
    let (a, b) = pair.split_once(',').expect("HELD_SAME=a,b");
    let spans = if tcx.sess.opts.unstable_opts.incremental_ignore_spans { "spans left out" } else { "spans hashed" };
    format!("stable hash of optimized MIR ({spans}): {a} and {b} {}\n", if hash(find(a)) == hash(find(b)) { "equal" } else { "differ" })
}

struct Held;

impl rustc_driver::Callbacks for Held {
    fn after_analysis<'tcx>(&mut self, _: &rustc_interface::interface::Compiler, tcx: TyCtxt<'tcx>) -> rustc_driver::Compilation {
        if let Ok(pair) = std::env::var("HELD_SAME") {
            print!("{}", same(tcx, &pair));
            return rustc_driver::Compilation::Stop;
        }
        let said = held(tcx);
        eprint!("{said}");
        if let Ok(path) = std::env::var("HELD_SAID") {
            std::fs::write(path, said).expect("HELD_SAID is written");
        }
        rustc_driver::Compilation::Continue
    }
}

fn main() {
    // cargo calls a wrapper as `held RUSTC ARGS...`; rustc_driver wants `rustc ARGS...`
    let mut args: Vec<String> = std::env::args().skip(1).collect();
    let ours = std::env::var("HELD_SAME").is_ok()
        || std::env::var("HELD_CRATE").is_ok_and(|c| args.windows(2).any(|w| w[0] == "--crate-name" && w[1] == c));
    if ours {
        args.push("-Zquery-dep-graph".to_owned());
        rustc_driver::run_compiler(&args, &mut Held);
    } else {
        rustc_driver::run_compiler(&args, &mut rustc_driver::TimePassesCallbacks::default());
    }
}
