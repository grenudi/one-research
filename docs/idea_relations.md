<!-- Generated from data/ by tad. Do not edit by hand. -->

# Idea Relations

<a id="decision-answers-question"></a>
### decision-answers-question

From part
: decision

Relation
: answers

To part
: question

Named by
: IBIS: responds-to; QOC; RST: solutionhood

Held in
: questions.answered_by

Held
: yes

Sources
: ibis-wikipedia,qoc-maclean

Checked on
: 2026-12-07


<a id="option-answers-question"></a>
### option-answers-question

From part
: option

Relation
: is a possible answer to

To part
: question

Named by
: IBIS: position responds-to issue; QOC

Held in
: rulings.question, candidates (by family)

Held
: partly

Sources
: ibis-wikipedia,qoc-maclean

Checked on
: 2026-12-07


<a id="evidence-supports-claim"></a>
### evidence-supports-claim

From part
: evidence

Relation
: supports

To part
: claim

Named by
: Toulmin; IBIS: pro; AIF: RA node; RST: evidence

Held in
: research.sources

Held
: yes

Sources
: toulmin-model,aif-wikipedia,rst-sfu

Checked on
: 2026-12-07


<a id="claim-supports-decision"></a>
### claim-supports-decision

From part
: claim

Relation
: supports

To part
: decision

Named by
: Toulmin; DRL: supports; GSN: supported-by

Held in
: decisions.research

Held
: yes

Sources
: toulmin-model,gsn-v3

Checked on
: 2026-12-07


<a id="reason-licenses-claim"></a>
### reason-licenses-claim

From part
: reason

Relation
: licenses the step to

To part
: claim

Named by
: Toulmin: warrant; AIF: RA node; Walton: scheme

Held in
: decisions.why (prose)

Held
: partly

Sources
: toulmin-model,aif-wikipedia,walton-schemes

Checked on
: 2026-12-07


<a id="objection-attacks-option"></a>
### objection-attacks-option

From part
: objection

Relation
: attacks

To part
: option

Named by
: IBIS: objects-to; AIF: CA node; Toulmin: rebuttal; Walton: critical questions

Held in
: decisions.rejected (prose)

Held
: partly

Sources
: ibis-wikipedia,aif-wikipedia,toulmin-model

Checked on
: 2026-12-07


<a id="option-preferred-to-option"></a>
### option-preferred-to-option

From part
: option

Relation
: is preferred to

To part
: option

Named by
: AIF: PA node; QOC: assessment

Held in
: decisions (the chosen) against decisions.rejected (prose)

Held
: partly

Sources
: aif-wikipedia,qoc-maclean

Checked on
: 2026-12-07


<a id="criterion-assesses-option"></a>
### criterion-assesses-option

From part
: criterion

Relation
: assesses

To part
: option

Named by
: QOC: criteria and assessments

Held in
: rulings (by a field over a group), candidates.stance

Held
: partly

Sources
: qoc-maclean

Checked on
: 2026-12-07


<a id="assumption-conditions-claim"></a>
### assumption-conditions-claim

From part
: assumption

Relation
: must hold for

To part
: claim

Named by
: Polya: condition; RST and AMR: condition; GSN: in-context-of

Held
: no

Sources
: rst-sfu,amr-guidelines,gsn-v3

Checked on
: 2026-12-07


<a id="purpose-refined-by-purpose"></a>
### purpose-refined-by-purpose

From part
: purpose

Relation
: is refined into (AND/OR)

To part
: purpose

Named by
: KAOS; i*: refinement; Wirth: stepwise refinement

Held
: no

Sources
: kaos-lamsweerde,istar2-guide

Checked on
: 2026-12-07


<a id="procedure-achieves-purpose"></a>
### procedure-achieves-purpose

From part
: procedure

Relation
: achieves

To part
: purpose

Named by
: KAOS: operationalises; AMR: :purpose; RST: purpose; Walton: practical reasoning

Held in
: decisions.tracked_by (the backlog item that carries a decision out)

Held
: partly

Sources
: kaos-lamsweerde,amr-guidelines,walton-schemes

Checked on
: 2026-12-07


<a id="agent-responsible-for-purpose"></a>
### agent-responsible-for-purpose

From part
: agent

Relation
: answers for

To part
: purpose

Named by
: KAOS: responsibility; i*: dependency

Held in
: decisions.scope (prose)

Held
: partly

Sources
: kaos-lamsweerde,istar2-guide

Checked on
: 2026-12-07


<a id="objection-obstructs-purpose"></a>
### objection-obstructs-purpose

From part
: objection

Relation
: obstructs

To part
: purpose

Named by
: KAOS: obstruction

Held in
: pains.root (a pain grows from a root)

Held
: partly

Sources
: kaos-lamsweerde

Checked on
: 2026-12-07


<a id="decision-resolves-objection"></a>
### decision-resolves-objection

From part
: decision

Relation
: resolves

To part
: objection

Named by
: Alexander: resolves forces; KAOS: countermeasure

Held in
: proposals.pains (what a change would have prevented)

Held
: partly

Sources
: alexandrian-form,kaos-lamsweerde

Checked on
: 2026-12-07


<a id="instance-of-concept"></a>
### instance-of-concept

From part
: instance

Relation
: is an instance of

To part
: concept

Named by
: OWL: type; Sowa: referent; AMR: :example

Held in
: examples.notion

Held
: yes

Sources
: owl2-primer,sowa-thematic

Checked on
: 2026-12-07


<a id="concept-kind-of-concept"></a>
### concept-kind-of-concept

From part
: concept

Relation
: is a kind of

To part
: concept

Named by
: OWL: subClassOf; FrameNet: Inheritance

Held
: no

Sources
: owl2-primer,framenet-wikipedia

Checked on
: 2026-12-07


<a id="definition-defines-concept"></a>
### definition-defines-concept

From part
: definition

Relation
: defines

To part
: concept

Named by
: OWL: equivalence; Lean blueprint: definition

Held in
: notions (the line), notion_explained

Held
: yes

Sources
: owl2-primer,leanblueprint-repo

Checked on
: 2026-12-07


<a id="claim-uses-definition"></a>
### claim-uses-definition

From part
: claim

Relation
: uses

To part
: definition

Named by
: Lean blueprint: \uses; FrameNet: Using

Held
: no

Sources
: leanblueprint-repo,framenet-wikipedia

Checked on
: 2026-12-07


<a id="part-of-whole"></a>
### part-of-whole

From part
: part

Relation
: is part of

To part
: concept

Named by
: Aristotle: material cause; AMR: :part; FrameNet: Subframe

Held
: no

Sources
: aristotle-causes,amr-guidelines

Checked on
: 2026-12-07


<a id="test-verifies-specification"></a>
### test-verifies-specification

From part
: test

Relation
: verifies

To part
: specification

Named by
: ISO/IEC/IEEE 29148: verification; OSLC: validatedBy; GSN: solution; Lean blueprint: \proves

Held in
: backlog.proof (names the test)

Held
: partly

Sources
: oslc-rm-21,gsn-v3,leanblueprint-repo

Checked on
: 2026-12-07


<a id="claim-tested-by-test"></a>
### claim-tested-by-test

From part
: claim

Relation
: is tested by

To part
: test

Named by
: Peirce: deduction then induction

Held in
: measures (a count with how it was counted)

Held
: partly

Sources
: peirce-sep

Checked on
: 2026-12-07


<a id="cause-causes-consequence"></a>
### cause-causes-consequence

From part
: objection

Relation
: causes

To part
: consequence

Named by
: Aristotle: efficient cause; RST: cause, result; AMR: :cause

Held in
: pains.root

Held
: partly

Sources
: aristotle-causes,rst-sfu,amr-guidelines

Checked on
: 2026-12-07


<a id="analogy-perspective-on-concept"></a>
### analogy-perspective-on-concept

From part
: analogy

Relation
: is a perspective on

To part
: concept

Named by
: FrameNet: Perspective_on; Polya: related problem; Novak: cross-link

Held in
: teachings.feeds

Held
: yes

Sources
: framenet-wikipedia,novak-canas-cmap

Checked on
: 2026-12-07


<a id="decision-replaces-decision"></a>
### decision-replaces-decision

From part
: decision

Relation
: replaces or amends

To part
: decision

Named by
: MADR and ADRs: supersedes; Jansen and Bosch

Held in
: decisions.supersedes, decisions.amends

Held
: yes

Sources
: madr,jansen-bosch-2005

Checked on
: 2026-12-07


<a id="purpose-said-by-agent"></a>
### purpose-said-by-agent

From part
: purpose

Relation
: was said by

To part
: agent

Named by
: i*: actor; IBIS: the stakeholder raising an issue

Held in
: turns.about, turns.by, turns.at

Held
: yes

Sources
: istar2-guide,ibis-wikipedia

Checked on
: 2026-12-07


<a id="procedure-depends-on-procedure"></a>
### procedure-depends-on-procedure

From part
: procedure

Relation
: waits on

To part
: procedure

Named by
: FrameNet: Precedes; KAOS: operation ordering

Held in
: backlog.blocked_by

Held
: yes

Sources
: framenet-wikipedia,kaos-lamsweerde

Checked on
: 2026-12-07


<a id="specification-realised-by-code"></a>
### specification-realised-by-code

From part
: specification

Relation
: is realised by

To part
: code

Named by
: Hoare and refinement: an implementation refines a specification; Lean blueprint: \lean; OSLC: implementedBy; Verso Blueprint: realisation in Lean, Rocq or Rust

Held
: no

Sources
: hoare-1969,leanblueprint-repo,oslc-rm-21,verso-blueprint-repo

Checked on
: 2026-12-07


<a id="procedure-realised-by-code"></a>
### procedure-realised-by-code

From part
: procedure

Relation
: is realised by

To part
: code

Named by
: Knuth: tangle; OSLC: implementedBy; Sphinx-Needs codelinks

Held
: no

Sources
: knuth-literate,oslc-rm-21,sphinx-codelinks

Checked on
: 2026-12-07


<a id="code-lowered-to-layer"></a>
### code-lowered-to-layer

From part
: code

Relation
: is lowered, layer by layer, to

To part
: bytes

Named by
: every compiler: rustc, LLVM (tad q layers)

Held in
: layers (pos, keeps, loses) - asked of rustc, never stored

Held
: yes

Sources
: rustc-dev-guide-overview,composition-run-2026-12-07

Checked on
: 2026-12-07
