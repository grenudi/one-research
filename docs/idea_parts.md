<!-- Generated from data/ by tad. Do not edit by hand. -->

# Idea Parts

<a id="question"></a>
### Question, problem

Pos
: 1

Side
: why

Defined
: What is unknown or wanted - where an idea starts.

Named by
: Polya: the unknown; IBIS: issue; QOC: question; Alexander: problem; RST: solutionhood; Peirce: the surprising fact; Hempel: explanandum

Example
: question a-program-composition: is a language only a front end over shared structures, and can syntax be a switchable view?

Held in
: questions

Held
: yes

Sources
: ibis-wikipedia,qoc-maclean,alexandrian-form,rst-sfu,peirce-sep,hempel-dn

Checked on
: 2026-12-07


<a id="purpose"></a>
### Purpose, goal

Pos
: 2

Side
: why

Defined
: The end the idea serves - why anyone wants it.

Named by
: Aristotle: final cause; KAOS and i*: goal; AMR and RST: purpose; Walton: practical reasoning from a goal

Example
: the author's turn: syntax as a switchable view, for comfort and fun, with the program underneath coherent

Held in
: turns (the words); plain (aspect problem); thing_answers to q-why

Held
: partly

Sources
: aristotle-causes,kaos-lamsweerde,istar2-guide,amr-guidelines,walton-schemes

Checked on
: 2026-12-07


<a id="concept"></a>
### Concept

Pos
: 3

Side
: what

Defined
: A regularity given a name, so it can be thought with and pointed at.

Named by
: Novak: concept; OWL: class; Minsky and FrameNet: frame; Bloom: conceptual knowledge; Aristotle: categories

Example
: a layer of composition; a skin; a lossless tree

Held in
: notions

Held
: yes

Sources
: novak-canas-cmap,owl2-primer,framenet-wikipedia,bloom-revised

Checked on
: 2026-12-07


<a id="definition"></a>
### Definition

Pos
: 4

Side
: what

Defined
: What makes a concept that concept and not another.

Named by
: Aristotle: formal cause; OWL: equivalence axioms; Lean blueprint: definition

Example
: a layer: one form a program takes between its source and the running bytes (the layers table's own comment)

Held in
: notions (its line), notion_explained, tables.toml comments

Held
: yes

Sources
: aristotle-causes,owl2-primer,leanblueprint-repo

Checked on
: 2026-12-07


<a id="instance"></a>
### Instance, example

Pos
: 5

Side
: what

Defined
: One concrete case of a concept.

Named by
: OWL: individual; AMR: :example; Sowa: referent; Alexander: the picture; Bloom: factual knowledge

Example
: sum_of_squares compiled on grig; each row of tad q layers

Held in
: examples (of a notion); every row of a typed table (a candidate, a layer)

Held
: yes

Sources
: owl2-primer,amr-guidelines,sowa-thematic,alexandrian-form

Checked on
: 2026-12-07


<a id="claim"></a>
### Claim, statement

Pos
: 6

Side
: whether

Defined
: Something asserted, which can be true or false.

Named by
: Toulmin: claim; AIF: information node; Novak: proposition; Lean blueprint: lemma, theorem

Example
: the same loop in C and in Rust becomes the same LLVM IR

Held in
: research (its brief is one claim; the rest are inside found)

Held
: partly

Sources
: toulmin-model,aif-wikipedia,novak-canas-cmap,leanblueprint-repo

Checked on
: 2026-12-07


<a id="reason"></a>
### Reason, warrant

Pos
: 7

Side
: whether

Defined
: The rule that licenses the step from evidence to a claim.

Named by
: Toulmin: warrant and backing; Walton: scheme; AIF: RA node; Hempel: law; Lean blueprint: proof

Example
: the shared layer sits below meaning, so a view can only live at the top

Held in
: decisions.why, research.found (prose)

Held
: partly

Sources
: toulmin-model,walton-schemes,aif-wikipedia,hempel-dn

Checked on
: 2026-12-07


<a id="evidence"></a>
### Evidence, data

Pos
: 8

Side
: whether

Defined
: The facts offered for a claim.

Named by
: Toulmin: grounds; RST: evidence; Polya: data; Hempel: initial conditions; GSN: solution

Example
: the artifacts of composition-run-2026-12-07: the IR of C and of Rust side by side

Held in
: sources, measures, research.material

Held
: yes

Sources
: toulmin-model,rst-sfu,hempel-dn,gsn-v3

Checked on
: 2026-12-07


<a id="assumption"></a>
### Condition, assumption

Pos
: 9

Side
: whether

Defined
: What must hold first for the claim or the plan to hold.

Named by
: Polya: condition; AMR and RST: condition; Hoare: precondition; KAOS: expectation; GSN: assumption

Example
: a skin keeps Rust's semantics; ra_ap_syntax's tree is lossless (assumed, not run here)

Held in
: nowhere as a row: said in decisions and research text

Held
: no

Sources
: amr-guidelines,rst-sfu,hoare-1969,gsn-v3

Checked on
: 2026-12-07


<a id="criterion"></a>
### Constraint, force, criterion

Pos
: 10

Side
: whether

Defined
: The pressure an answer is judged against.

Named by
: Alexander: forces; QOC: criteria; ISO/IEC/IEEE 29148: constraint

Example
: the round-trip law: Rust text through the skin and back, byte for byte

Held in
: rulings (a criterion over a group of candidates); decisions.why (prose)

Held
: partly

Sources
: alexandrian-form,qoc-maclean

Checked on
: 2026-12-07


<a id="option"></a>
### Option, position

Pos
: 11

Side
: whether

Defined
: One possible answer to a question.

Named by
: IBIS: position; QOC: option; RST: disjunction; MADR: considered option

Example
: hold MIR; hold LLVM IR; a universal AST; a projectional editor; hold the lossless tree

Held in
: candidates (systems as options); decisions.rejected (prose)

Held
: partly

Sources
: ibis-wikipedia,qoc-maclean,madr

Checked on
: 2026-12-07


<a id="objection"></a>
### Objection, obstacle, risk

Pos
: 12

Side
: whether

Defined
: What speaks against a claim or an option, or stands in a goal's way.

Named by
: Toulmin: rebuttal; IBIS: con; AIF: CA node; KAOS: obstacle; Walton: critical questions

Example
: ReScript took Reason's skin and grew its own language; nothing reverses from LLVM IR

Held in
: pains (met in our work), notions of kind risk, decisions.rejected (prose)

Held
: partly

Sources
: toulmin-model,ibis-wikipedia,aif-wikipedia,kaos-lamsweerde,walton-schemes

Checked on
: 2026-12-07


<a id="decision"></a>
### Decision, solution

Pos
: 13

Side
: whether

Defined
: The option chosen, with what was not.

Named by
: Alexander: solution; QOC: the option chosen against criteria; MADR: decision outcome; Jansen and Bosch: decisions first-class (IBIS keeps issues open)

Example
: 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured

Held in
: decisions

Held
: yes

Sources
: alexandrian-form,qoc-maclean,madr,jansen-bosch-2005

Checked on
: 2026-12-07


<a id="procedure"></a>
### Procedure, algorithm, plan

Pos
: 14

Side
: how

Defined
: The steps that make it so.

Named by
: Bloom: procedural knowledge; Polya: plan; KAOS: operation; Knuth: algorithm; Schank: acts

Example
: sum_of_squares itself (square each, add up); the commands that printed each layer

Held in
: nowhere as a row: in code, in the material's commands, in backlog titles

Held
: no

Sources
: bloom-revised,kaos-lamsweerde,schank-cd,knuth-literate

Checked on
: 2026-12-07


<a id="agent"></a>
### Agent, role

Pos
: 15

Side
: how

Defined
: Who acts or answers for it.

Named by
: KAOS: agent and responsibility; PropBank: ARG0; Sowa: AGNT; Aristotle: efficient cause

Example
: the author who asked; the research lead; rust-ide-one's builder

Held in
: decisions.scope (prose), turns.by, ours, upstreams

Held
: partly

Sources
: kaos-lamsweerde,sowa-thematic,aristotle-causes

Checked on
: 2026-12-07


<a id="part"></a>
### Part, material

Pos
: 16

Side
: what

Defined
: What it is made of.

Named by
: Aristotle: material cause; AMR: :part; FrameNet: Subframe

Example
: a program made of its 21 layers; a layer made of its keeps and loses

Held in
: the rows of a typed table as parts of what it describes (layers, surfaces, boundaries.made_of)

Held
: partly

Sources
: aristotle-causes,amr-guidelines,framenet-wikipedia

Checked on
: 2026-12-07


<a id="specification"></a>
### Specification, invariant

Pos
: 17

Side
: how

Defined
: What must stay true, apart from how it is done.

Named by
: Hoare: pre- and postcondition, invariant; refinement calculus; KAOS: goal as a property; Formal Abstracts: the statement without its proof

Example
: Rust shown in a skin and read back is the same Rust

Held in
: backlog.proof (the test, named); the test file in the material

Held
: partly

Sources
: hoare-1969,kaos-lamsweerde,formal-abstracts

Checked on
: 2026-12-07


<a id="consequence"></a>
### Consequence, result

Pos
: 18

Side
: why

Defined
: What follows from it, wanted or not.

Named by
: Alexander: resulting context; RST: result; Sowa: RSLT; QOC: assessment; MADR: consequences

Example
: if skins hold, rust-ide-one shows them; a skin may grow its own semantics

Held in
: nowhere as a row: in decisions text; proposals.pains says what a change would have prevented

Held
: no

Sources
: alexandrian-form,rst-sfu,sowa-thematic,madr

Checked on
: 2026-12-07


<a id="test"></a>
### Test, verification

Pos
: 19

Side
: how

Defined
: How one knows it holds.

Named by
: ISO/IEC/IEEE 29148: verification; Peirce: induction tests a hypothesis; Polya: looking back; GSN: solution; OSLC: validatedBy

Example
: research/a-program-composition/2026-12-07/skin_round_trip.rs

Held in
: backlog.proof, measures, the failing tests in research material

Held
: partly

Sources
: peirce-sep,gsn-v3,oslc-rm-21

Checked on
: 2026-12-07


<a id="analogy"></a>
### Analogy, perspective

Pos
: 20

Side
: what

Defined
: The same structure seen elsewhere, or from another side.

Named by
: Polya: a related problem; FrameNet: Perspective_on; Novak: cross-links

Example
: the Lean blueprint as the pattern for Rust; Reason over OCaml for a skin

Held in
: teachings (how another field grasps a notion), candidates' stance learn

Held
: yes

Sources
: framenet-wikipedia,novak-canas-cmap

Checked on
: 2026-12-07
