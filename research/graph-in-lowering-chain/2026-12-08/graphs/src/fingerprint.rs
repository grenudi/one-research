//! The rhizome's identity of a function, made from what rust-analyzer holds: a fingerprint of its structure.
//!
//! What is in it: the function's syntax tree, walked without its text - no whitespace, no comments, no spans, no
//! visibility or attributes - with every name replaced by what it means. A local (a binding, a parameter, `self`) is
//! the number of its first appearance, never its name, so renaming a local changes nothing. A path, a method
//! call, a field, an operator, a pattern that names a variant or a constant is the *fingerprint of the definition it
//! resolves to* (rust-analyzer's own resolution through [`hir::Semantics`]), so the same text over a different
//! thing is a different definition, and a definition is a Merkle tree over what it uses. The definition's own name
//! is not in it, nor the names of its fields and variants (they are the definition's own names: a use of one is its
//! position in its owner).
//!
//! Which tree is walked: the syntax tree with [`hir::Semantics`] beside it, not hir-def's `Body`. The `Body` is the
//! same structure without text, but to walk it every one of its fifty-odd expression kinds, its patterns and its
//! type references would each need a resolver of their own; `Semantics` resolves a path, a method call, a field, a
//! pattern or an operator in one place, wherever it stands, and a type in a signature the same way. The cost is that
//! literals are read as written (`1_000` is not `1000`); the rhizome's own tree would hold the value.
//!
//! What a use counts as:
//! - a definition of the workspace (a function, const, static, struct, enum, union, trait, type alias): its own
//!   fingerprint, recursively;
//! - a variant or a field: its owner's fingerprint and its position in it;
//! - a definition of another crate (std, a dependency), and a primitive type: a leaf, counted by its path (and for
//!   an impl's item, by the trait and the self type) - the fingerprint of what we do not hold the source of;
//! - a module: nothing - it is only the way a path went; a macro: nothing - what it expanded to is walked instead;
//! - a type parameter: its position in the generics of its owner; `Self`: the type it stands for;
//! - a name that resolves to nothing: its text, the only thing left of it.
//!
//! A trait method called by method syntax is counted as the *impl's* method when rust-analyzer's method resolution
//! knows the receiver's type (`resolve_method_call` gives the impl's function), else as the trait's own method. The
//! caller then differs when the impl differs, which is what the call does; where the receiver is generic, the use
//! is the trait's method, the contract it relies on. A path call (`Trait::m(x)`, `T::m(x)`) is counted as
//! rust-analyzer's path resolution has it, which is the impl's function when the type is known, else the trait's.
//!
//! Macros: a call that rust-analyzer expands is counted by its *expansion* (the code the function really holds), so
//! names inside it are uses like any other; the macro's own name and the call's token tree are not. A call it
//! cannot expand (a built-in that expands to custom syntax, such as `format_args!`, or an unresolved macro) is
//! counted by its tokens, read as written.
//!
//! Cycles: definitions that use each other (mutual recursion, a recursive type, a trait and its methods) cannot be
//! counted by each other's fingerprint. They are one strongly connected component and are fingerprinted together:
//! each member's structure is hashed with a use of a member of the group standing for that member's own colour, the
//! colours refined round by round (colour refinement, as in Weisfeiler-Leman) until they stop depending on
//! anything but the structure; the group's hash is the hash of its sorted colours, and a member is its group's hash
//! with its own colour, which is its position in the group made independent of source order. Members that are
//! indistinguishable by structure share a colour, hence a fingerprint. (Colour refinement cannot tell two rings
//! of the same members apart that differ only in how they are wired; the probe does not meet that.)
//!
//! The hash is BLAKE3 (256 bits): its output is fixed by its specification, never by the Rust release or the
//! machine (std's `DefaultHasher` is neither), and a content-addressed identity is only worth the name when
//! collisions are out of reach, which a 64-bit SipHash would not promise for a whole crate's definitions.
//!
//! Not in it yet, said so: attributes (`#[inline]` and `#[cfg]` do not change the fingerprint), `use` declarations
//! (their effect shows at each use), labels and lifetimes (counted by kind), the generics and `where` clauses of
//! an enclosing `impl`, and a trait method's trait beyond its position in it.

use std::collections::{HashMap, HashSet};
use std::fmt;

use hir::{AsAssocItem, AssocItem, AssocItemContainer, Semantics};
use ide_db::{
    RootDatabase,
    defs::{Definition, NameClass},
};
use syntax::{AstNode, NodeOrToken, SyntaxKind, SyntaxNode, SyntaxToken, ast};

/// A function's fingerprint: BLAKE3 of its structure (see the module's doc).
#[derive(Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct Fingerprint([u8; 32]);

impl Fingerprint {
    pub fn as_bytes(&self) -> &[u8; 32] {
        &self.0
    }
}

impl fmt::Display for Fingerprint {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        self.0.iter().try_for_each(|b| write!(f, "{b:02x}"))
    }
}

impl fmt::Debug for Fingerprint {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "Fingerprint({self})")
    }
}

/// The fingerprint of a function: its structure, with each definition it uses counted by that definition's
/// fingerprint, and a cycle of definitions counted as one group.
pub fn fingerprint(db: &RootDatabase, function: hir::Function) -> Fingerprint {
    hir::attach_db(db, || {
        let sema = Semantics::new(db);
        let mut counter = Counter::new(&sema);
        let root = Item::Function(function);
        counter.visit(root);
        Fingerprint(counter.done[&root])
    })
}

/// A definition of the workspace that has a fingerprint of its own.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
enum Item {
    Function(hir::Function),
    Const(hir::Const),
    Static(hir::Static),
    Adt(hir::Adt),
    TypeAlias(hir::TypeAlias),
    Trait(hir::Trait),
}

impl Item {
    fn def(self) -> hir::ModuleDef {
        match self {
            Item::Function(it) => it.into(),
            Item::Const(it) => it.into(),
            Item::Static(it) => it.into(),
            Item::Adt(it) => it.into(),
            Item::TypeAlias(it) => it.into(),
            Item::Trait(it) => it.into(),
        }
    }

    fn of(def: hir::ModuleDef) -> Option<Item> {
        Some(match def {
            hir::ModuleDef::Function(it) => Item::Function(it),
            hir::ModuleDef::Const(it) => Item::Const(it),
            hir::ModuleDef::Static(it) => Item::Static(it),
            hir::ModuleDef::Adt(it) => Item::Adt(it),
            hir::ModuleDef::TypeAlias(it) => Item::TypeAlias(it),
            hir::ModuleDef::Trait(it) => Item::Trait(it),
            _ => return None,
        })
    }

    /// Whether we hold its source: it is in a crate of the workspace, not in std or a dependency.
    fn is_local(self, db: &RootDatabase) -> bool {
        self.def().module(db).is_some_and(|m| m.krate(db).origin(db).is_local())
    }

    /// The item as an associated item of a trait: the trait, and its position among the trait's items.
    fn position_in_trait(self, db: &RootDatabase) -> Option<usize> {
        let assoc = match self {
            Item::Function(it) => it.as_assoc_item(db)?,
            Item::Const(it) => it.as_assoc_item(db)?,
            Item::TypeAlias(it) => it.as_assoc_item(db)?,
            _ => return None,
        };
        match assoc.container(db) {
            AssocItemContainer::Trait(t) => t.items(db).iter().position(|i| *i == assoc),
            AssocItemContainer::Impl(_) => None,
        }
    }
}

type Digest = [u8; 32];

/// What a definition's structure is made of: bytes, and uses of other definitions of the workspace, left as holes
/// until the fingerprints of those are known.
enum Piece {
    Bytes(Vec<u8>),
    Use(Item),
}

#[derive(Default)]
struct Structure {
    pieces: Vec<Piece>,
}

impl Structure {
    fn bytes(&mut self, b: &[u8]) {
        match self.pieces.last_mut() {
            Some(Piece::Bytes(v)) => v.extend_from_slice(b),
            _ => self.pieces.push(Piece::Bytes(b.to_vec())),
        }
    }

    fn num(&mut self, n: usize) {
        self.bytes(&(n as u64).to_le_bytes());
    }

    /// A length-prefixed text, so no two sequences of texts run together into one.
    fn text(&mut self, s: &str) {
        self.num(s.len());
        self.bytes(s.as_bytes());
    }

    fn uses(&self) -> impl Iterator<Item = Item> + '_ {
        self.pieces.iter().filter_map(|p| match p {
            Piece::Use(i) => Some(*i),
            Piece::Bytes(_) => None,
        })
    }

    /// The structure's hash, each use standing for what `resolve` says of it.
    fn digest(&self, mut resolve: impl FnMut(Item) -> Digest) -> Digest {
        let mut h = blake3::Hasher::new();
        for p in &self.pieces {
            match p {
                Piece::Bytes(b) => h.update(b),
                Piece::Use(i) => h.update(&resolve(*i)),
            };
        }
        *h.finalize().as_bytes()
    }
}

fn hash_of(parts: &[&[u8]]) -> Digest {
    let mut h = blake3::Hasher::new();
    parts.iter().for_each(|p| {
        h.update(p);
    });
    *h.finalize().as_bytes()
}

/// The walk of one definition's syntax: its structure, each local numbered by its first appearance.
struct Walk<'a, 'db> {
    sema: &'a Semantics<'db, RootDatabase>,
    out: Structure,
    locals: Vec<hir::Local<'db>>,
}

impl<'a, 'db> Walk<'a, 'db> {
    fn db(&self) -> &'db RootDatabase {
        self.sema.db
    }

    /// The structure of a definition of the workspace: its own syntax, and for a trait's item its position.
    fn of_item(sema: &'a Semantics<'db, RootDatabase>, item: Item) -> Structure {
        let mut w = Walk { sema, out: Structure::default(), locals: Vec::new() };
        let db = sema.db;
        let (kind, node) = match item {
            Item::Function(it) => ("function", sema.source(it).map(|s| s.value.syntax().clone())),
            Item::Const(it) => ("const", sema.source(it).map(|s| s.value.syntax().clone())),
            Item::Static(it) => ("static", sema.source(it).map(|s| s.value.syntax().clone())),
            Item::TypeAlias(it) => ("type", sema.source(it).map(|s| s.value.syntax().clone())),
            Item::Trait(it) => ("trait", sema.source(it).map(|s| s.value.syntax().clone())),
            Item::Adt(hir::Adt::Struct(it)) => ("struct", sema.source(it).map(|s| s.value.syntax().clone())),
            Item::Adt(hir::Adt::Enum(it)) => ("enum", sema.source(it).map(|s| s.value.syntax().clone())),
            Item::Adt(hir::Adt::Union(it)) => ("union", sema.source(it).map(|s| s.value.syntax().clone())),
        };
        w.out.text(kind);
        if let Some(at) = item.position_in_trait(db) {
            w.out.text("in-trait");
            w.out.num(at);
        }
        match node {
            Some(node) => w.node(&node),
            // a derive's or a macro's item with no syntax of its own: all that is left of it is where it is
            None => w.out.text(&extern_path(db, item.def())),
        }
        w.out
    }

    fn node(&mut self, n: &SyntaxNode) {
        let kind = n.kind();
        match kind {
            // what is not part of a definition: its names, who may see it, how it is flagged, what it imports
            SyntaxKind::NAME | SyntaxKind::NAME_REF | SyntaxKind::VISIBILITY | SyntaxKind::ATTR | SyntaxKind::USE => {
                return;
            }
            _ => {}
        }
        // `{kind:?}` is the kind's own name: stable where its number is not
        self.out.text(&format!("{kind:?}"));
        match kind {
            SyntaxKind::IDENT_PAT => return self.ident_pat(n),
            SyntaxKind::PATH => self.path(n),
            SyntaxKind::METHOD_CALL_EXPR => {
                if let Some(call) = ast::MethodCallExpr::cast(n.clone()) {
                    match self.sema.resolve_method_call(&call) {
                        Some(f) => self.def(hir::ModuleDef::Function(f)),
                        None => self.unresolved(call.name_ref().map(|n| n.text().to_string())),
                    }
                }
            }
            SyntaxKind::FIELD_EXPR => {
                if let Some(field) = ast::FieldExpr::cast(n.clone()) {
                    match self.sema.resolve_field(&field) {
                        Some(found) => match (found.left(), found.right()) {
                            (Some(f), _) => self.field(f),
                            (None, Some(t)) => {
                                self.out.text("tuple-field");
                                self.out.num(t.index as usize);
                            }
                            (None, None) => unreachable!("an Either is one of its sides"),
                        },
                        None => self.unresolved(field.name_ref().map(|n| n.text().to_string())),
                    }
                }
            }
            SyntaxKind::RECORD_EXPR_FIELD => {
                if let Some(field) = ast::RecordExprField::cast(n.clone()) {
                    match self.sema.resolve_record_field(&field) {
                        Some((f, _, _)) => self.field(f),
                        None => self.unresolved(field.field_name().map(|n| n.to_string())),
                    }
                }
            }
            SyntaxKind::RECORD_PAT_FIELD => {
                if let Some(field) = ast::RecordPatField::cast(n.clone()) {
                    match self.sema.resolve_record_pat_field(&field) {
                        Some((f, _)) => self.field(f),
                        None => self.unresolved(field.field_name().map(|n| n.to_string())),
                    }
                }
            }
            // an operator on a type that overloads it is a call of the impl's function
            SyntaxKind::BIN_EXPR => {
                if let Some(e) = ast::BinExpr::cast(n.clone()) {
                    self.operator(self.sema.resolve_bin_expr(&e));
                }
            }
            SyntaxKind::PREFIX_EXPR => {
                if let Some(e) = ast::PrefixExpr::cast(n.clone()) {
                    self.operator(self.sema.resolve_prefix_expr(&e));
                }
            }
            SyntaxKind::INDEX_EXPR => {
                if let Some(e) = ast::IndexExpr::cast(n.clone()) {
                    self.operator(self.sema.resolve_index_expr(&e));
                }
            }
            SyntaxKind::TRY_EXPR => {
                if let Some(e) = ast::TryExpr::cast(n.clone()) {
                    self.operator(self.sema.resolve_try_expr(&e));
                }
            }
            SyntaxKind::AWAIT_EXPR => {
                if let Some(e) = ast::AwaitExpr::cast(n.clone()) {
                    self.operator(self.sema.resolve_await_to_poll(&e));
                }
            }
            SyntaxKind::MACRO_CALL => return self.macro_call(n),
            _ => {}
        }
        self.children(n);
    }

    fn children(&mut self, n: &SyntaxNode) {
        for child in n.children_with_tokens() {
            match child {
                NodeOrToken::Node(c) => self.node(&c),
                NodeOrToken::Token(t) => self.token(&t),
            }
        }
    }

    /// A token: its kind; its text only where the text is the value (a literal) or all that is left (inside the
    /// token tree of a macro call that was not expanded). A lifetime is its kind alone, like a name.
    fn token(&mut self, t: &SyntaxToken) {
        let kind = t.kind();
        match kind {
            SyntaxKind::WHITESPACE | SyntaxKind::COMMENT => {}
            SyntaxKind::LIFETIME_IDENT => self.out.text("lifetime"),
            _ => {
                self.out.text(&format!("{kind:?}"));
                if kind.is_literal() || kind == SyntaxKind::IDENT {
                    self.out.text(t.text());
                }
            }
        }
    }

    /// A binding or a name read as a pattern: a new local (`x`), a use of a constant or a variant (`None`), or a
    /// field's shorthand (`S { x }`, both). The name is never kept.
    fn ident_pat(&mut self, n: &SyntaxNode) {
        for child in n.children_with_tokens() {
            match child {
                NodeOrToken::Node(c) if c.kind() == SyntaxKind::NAME => {
                    match ast::Name::cast(c).and_then(|name| NameClass::classify(self.sema, &name)) {
                        Some(NameClass::Definition(Definition::Local(l))) => self.local(l),
                        Some(NameClass::PatFieldShorthand { local_def, field_ref, .. }) => {
                            self.local(local_def);
                            self.field(field_ref);
                        }
                        Some(NameClass::ConstReference(d)) => self.definition(d),
                        Some(NameClass::Definition(d)) => self.definition(d),
                        None => self.out.text("binding"),
                    }
                }
                NodeOrToken::Node(c) => self.node(&c),
                NodeOrToken::Token(t) => self.token(&t),
            }
        }
    }

    fn path(&mut self, n: &SyntaxNode) {
        let Some(path) = ast::Path::cast(n.clone()) else { return };
        match self.sema.resolve_path(&path) {
            Some(res) => self.resolution(res),
            None => self.unresolved(path.segment().and_then(|s| s.name_ref()).map(|n| n.text().to_string())),
        }
    }

    fn resolution(&mut self, res: hir::PathResolution<'db>) {
        use hir::PathResolution as R;
        match res {
            R::Def(d) => self.def(d),
            R::Local(l) => self.local(l),
            R::TypeParam(p) => {
                let at = p.parent(self.db()).type_or_const_params(self.db()).iter().position(|x| *x == p.merge());
                self.out.text("type-param");
                self.out.num(at.unwrap_or(usize::MAX));
            }
            R::ConstParam(p) => {
                let at = p.parent(self.db()).type_or_const_params(self.db()).iter().position(|x| *x == p.merge());
                self.out.text("const-param");
                self.out.num(at.unwrap_or(usize::MAX));
            }
            // `Self` is the type of the impl
            R::SelfType(imp) => {
                self.out.text("Self");
                let ty = imp.self_ty(self.db());
                match (ty.as_adt(), ty.as_builtin()) {
                    (Some(adt), _) => self.def(hir::ModuleDef::Adt(adt)),
                    (None, Some(b)) => self.def(hir::ModuleDef::BuiltinType(b)),
                    (None, None) => self.out.text("other-type"),
                }
            }
            R::BuiltinAttr(_) | R::ToolModule(_) | R::DeriveHelper(_) => self.out.text("attribute"),
        }
    }

    fn definition(&mut self, d: Definition<'db>) {
        use hir::ModuleDef as M;
        match d {
            Definition::Function(it) => self.def(M::Function(it)),
            Definition::Const(it) => self.def(M::Const(it)),
            Definition::Static(it) => self.def(M::Static(it)),
            Definition::Adt(it) => self.def(M::Adt(it)),
            Definition::EnumVariant(it) => self.def(M::EnumVariant(it)),
            Definition::Trait(it) => self.def(M::Trait(it)),
            Definition::TypeAlias(it) => self.def(M::TypeAlias(it)),
            Definition::BuiltinType(it) => self.def(M::BuiltinType(it)),
            Definition::Local(l) => self.local(l),
            Definition::Field(f) => self.field(f),
            _ => self.out.text("definition"),
        }
    }

    /// A use of a definition: a hole for the fingerprint of a definition we hold, else a leaf by its path.
    fn def(&mut self, d: hir::ModuleDef) {
        let db = self.db();
        match d {
            // the way a path went, not a thing used; the expansion of a macro is walked, not the macro
            hir::ModuleDef::Module(_) | hir::ModuleDef::Macro(_) => {}
            hir::ModuleDef::BuiltinType(b) => {
                self.out.text("builtin");
                self.out.text(b.name().as_str());
            }
            // a variant is its enum and its position in it
            hir::ModuleDef::EnumVariant(v) => {
                let owner = v.parent_enum(db);
                self.out.text("variant");
                self.out.num(owner.variants(db).iter().position(|x| *x == v).unwrap_or(usize::MAX));
                self.item(Item::Adt(hir::Adt::Enum(owner)));
            }
            other => match Item::of(other) {
                Some(item) => self.item(item),
                None => self.out.text("other"),
            },
        }
    }

    fn item(&mut self, item: Item) {
        if item.is_local(self.db()) {
            self.out.pieces.push(Piece::Use(item));
        } else {
            // std and the dependencies: a leaf, counted by its path - their source is not ours to hold
            self.out.text("extern");
            self.out.text(&extern_path(self.db(), item.def()));
        }
    }

    /// A field is its owner and its position in it.
    fn field(&mut self, f: hir::Field) {
        let db = self.db();
        self.out.text("field");
        self.out.num(f.index());
        match f.parent_def(db) {
            hir::Variant::Struct(s) => self.def(hir::ModuleDef::Adt(hir::Adt::Struct(s))),
            hir::Variant::Union(u) => self.def(hir::ModuleDef::Adt(hir::Adt::Union(u))),
            hir::Variant::EnumVariant(v) => self.def(hir::ModuleDef::EnumVariant(v)),
        }
    }

    /// A local is the number of its first appearance.
    fn local(&mut self, l: hir::Local<'db>) {
        let at = match self.locals.iter().position(|x| *x == l) {
            Some(at) => at,
            None => {
                self.locals.push(l);
                self.locals.len() - 1
            }
        };
        self.out.text("local");
        self.out.num(at);
    }

    fn operator(&mut self, f: Option<hir::Function>) {
        if let Some(f) = f {
            self.out.text("operator");
            self.def(hir::ModuleDef::Function(f));
        }
    }

    fn unresolved(&mut self, name: Option<String>) {
        self.out.text("unresolved");
        self.out.text(&name.unwrap_or_default());
    }

    /// A macro call is its expansion, where rust-analyzer expands it; else its tokens as written.
    fn macro_call(&mut self, n: &SyntaxNode) {
        let expansion = ast::MacroCall::cast(n.clone()).and_then(|call| self.sema.expand_allowed_builtins(&call));
        self.out.text("macro-call");
        for child in n.children_with_tokens() {
            match child {
                // the macro's path names a macro: nothing is counted for it, only its tokens' kinds
                NodeOrToken::Node(c) if c.kind() == SyntaxKind::TOKEN_TREE && expansion.is_some() => {}
                NodeOrToken::Node(c) => self.node(&c),
                NodeOrToken::Token(t) => self.token(&t),
            }
        }
        if let Some(expanded) = expansion {
            self.out.text("expansion");
            self.node(&expanded.value);
        }
    }
}

/// Where a definition of a crate we do not hold is, as text: its crate, its path, and for an impl's item the trait
/// and the type it is for.
fn extern_path(db: &RootDatabase, d: hir::ModuleDef) -> String {
    let edition = syntax::Edition::CURRENT;
    let path_of = |d: hir::ModuleDef| {
        let krate = d.module(db).and_then(|m| m.krate(db).display_name(db)).map(|n| n.to_string()).unwrap_or_default();
        format!("{krate}:{}", d.canonical_path(db, edition).unwrap_or_default())
    };
    let assoc: Option<AssocItem> = match d {
        hir::ModuleDef::Function(it) => it.as_assoc_item(db),
        hir::ModuleDef::Const(it) => it.as_assoc_item(db),
        hir::ModuleDef::TypeAlias(it) => it.as_assoc_item(db),
        _ => None,
    };
    match assoc.map(|a| a.container(db)) {
        Some(AssocItemContainer::Impl(imp)) => {
            let ty = imp.self_ty(db);
            let for_ty = match (ty.as_adt(), ty.as_builtin()) {
                (Some(adt), _) => path_of(adt.into()),
                (None, Some(b)) => b.name().as_str().to_owned(),
                (None, None) => "?".to_owned(),
            };
            let tr = imp.trait_(db).map(|t| path_of(t.into())).unwrap_or_default();
            format!("<{for_ty} as {tr}>::{}", path_of(d))
        }
        _ => path_of(d),
    }
}

/// The walk over the definitions a function reaches, in Tarjan's order: a strongly connected component is
/// finished when all it uses are, so the fingerprints a component needs are all there when it is counted.
struct Counter<'a, 'db> {
    sema: &'a Semantics<'db, RootDatabase>,
    structure: HashMap<Item, Structure>,
    index: HashMap<Item, usize>,
    low: HashMap<Item, usize>,
    stack: Vec<Item>,
    on_stack: HashSet<Item>,
    done: HashMap<Item, Digest>,
}

impl<'a, 'db> Counter<'a, 'db> {
    fn new(sema: &'a Semantics<'db, RootDatabase>) -> Self {
        Counter {
            sema,
            structure: HashMap::new(),
            index: HashMap::new(),
            low: HashMap::new(),
            stack: Vec::new(),
            on_stack: HashSet::new(),
            done: HashMap::new(),
        }
    }

    fn visit(&mut self, v: Item) {
        let at = self.index.len();
        self.index.insert(v, at);
        self.low.insert(v, at);
        self.stack.push(v);
        self.on_stack.insert(v);
        let structure = Walk::of_item(self.sema, v);
        let uses: Vec<Item> = structure.uses().collect();
        self.structure.insert(v, structure);
        for u in uses {
            if !self.index.contains_key(&u) {
                self.visit(u);
                let low = self.low[&v].min(self.low[&u]);
                self.low.insert(v, low);
            } else if self.on_stack.contains(&u) {
                let low = self.low[&v].min(self.index[&u]);
                self.low.insert(v, low);
            }
        }
        if self.low[&v] == self.index[&v] {
            let mut group = Vec::new();
            while let Some(m) = self.stack.pop() {
                self.on_stack.remove(&m);
                group.push(m);
                if m == v {
                    break;
                }
            }
            self.finish(&group);
        }
    }

    /// The fingerprints of one group: see the module's doc.
    fn finish(&mut self, group: &[Item]) {
        let place = |i: Item| group.iter().position(|m| *m == i);
        let mut colour: Vec<Digest> = group
            .iter()
            .map(|m| self.structure[m].digest(|u| if place(u).is_some() { [0; 32] } else { self.done[&u] }))
            .collect();
        for _ in 0..group.len() {
            colour = group
                .iter()
                .map(|m| self.structure[m].digest(|u| place(u).map_or_else(|| self.done[&u], |at| colour[at])))
                .collect();
        }
        let mut sorted = colour.clone();
        sorted.sort();
        let whole = sorted.iter().fold(blake3::Hasher::new(), |mut h, c| {
            h.update(c);
            h
        });
        let whole = *whole.finalize().as_bytes();
        for (m, c) in group.iter().zip(&colour) {
            self.done.insert(*m, hash_of(&[b"member", &whole, c]));
        }
    }
}
