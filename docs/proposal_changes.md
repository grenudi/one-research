<!-- Generated from data/ by tad. Do not edit by hand. -->

# Proposal Changes

### Row 1

Proposal
: one-owner-per-fact

Place
: software-engineering-canon: principles/dry (statement)

Kind
: canon-principle

How
: amend

Current
: Every piece of knowledge has one authoritative home.

Proposed
: Every piece of knowledge has one authoritative home. Where another tool, repository or document owns it, ask the owner or refer to it by its identity (an id, a key, a pinned release) - never retype its name, path, version or count. A copy that must exist (a cache, a pin, a rendering) has one named mover.

Read at
: 4723b3f


### Row 2

Proposal
: one-owner-per-fact

Place
: ideal-project-playbook: concepts/one-fact-one-place (summary)

Kind
: playbook-concept

How
: amend

Current
: A sentence a person reads, a plural, a rule about disks, a way of counting: written once, in the layer that owns it, and used everywhere. Every copy is a place it can come out differently. Guards forbid the copy, and a helper makes the one place cheap to use.

Proposed
: A sentence a person reads, a plural, a rule about disks, a way of counting: written once, in the layer that owns it, and used everywhere. Every copy is a place it can come out differently. Guards forbid the copy, and a helper makes the one place cheap to use. The same holds between tools and repositories: a version, a path, a count or a list of members that another owner holds is asked of that owner or referred to by its id, and a copy that must exist has one mover - a command that renews it - never a person who remembers.

Read at
: 641a628


### Row 3

Proposal
: one-owner-per-fact

Place
: ideal-agent: data/practices 47-one-owner-per-fact

Kind
: practice

How
: add

Proposed
: 47-one-owner-per-fact - A fact has one owner; everyone else asks it or refers to it by identity (an id, a key, a pinned release) and never types its name, path, version or count again. A copy that must exist (a pin, a cache, a rendering) has one mover, named where the copy is.
Why: 17 of the 47 pains of three weeks were one fact kept as copies that drifted - a version in a build file, a README and a test; a list of family members repeated per member; a pin with no mover. A copy is cheap once and dear every time after.
For: agents and people.

Read at
: 4256cd1


### Row 4

Proposal
: one-owner-per-fact

Place
: ideal-agent: skills/write-code-by-the-canon (bullet One fact in one place)

Kind
: skill

How
: amend

Current
: - **One fact in one place**, derived where it can be (`dry`, `derive-dont-verify`); the person's words as names
  (`names-are-the-persons-words`).

Proposed
: - **One fact, one owner**, derived where it can be: what another tool or repository holds is asked of it or referred to by id, never retyped; a copy that must exist names its mover (`dry`, `derive-dont-verify`); the person's words as names
  (`names-are-the-persons-words`).

Read at
: 4256cd1


### Row 5

Proposal
: ask-the-owner-in-a-declared-shape

Place
: software-engineering-canon: principles/ask-the-owner-in-a-declared-shape

Kind
: canon-principle

How
: add

Proposed
: Ask the owner, in a declared shape (core). A part that holds a fact answers for it in a shape it declares - a type, a schema, a command with structured output - and another part joins that answer rather than reading the owner's files or its printed text. Where the answer cannot be asked, the missing question is the first piece of work; a parser of the owner's text is a debt, not a join.
Caveat: A library function or a command is enough; no service is needed. For glue over a tool that will not change, a small parser may be the honest cost - say so, and keep it small.

Read at
: 4723b3f


### Row 6

Proposal
: ask-the-owner-in-a-declared-shape

Place
: ideal-agent: skills/look-around-first (section Ask the model)

Kind
: skill

How
: amend

Current
: ## Ask the model

Before a check, a test or a script reads another tool's files, find whether that tool already models what you
are about to read (finding agents-route-around-the-model, decision 2026-12-02-ask-the-model-raise-the-gap):
first its record in the project's base - what it models and how to ask it (decision
2026-12-02-ways-in-instructions-specifics-by-asking) - and the live agent that owns it, for a pointer
(lab-session-start, "Ask for the specifics"); then its library's public modules (`src/lib.rs`), its commands (`TOOL --help`: a `check`, a `schema`, a listing), its
README's map. For osfact, the parts, the distribution, the composed image and the init adapter are typed Rust
(`osfact::part`, `tree`, `compose`, `initsys`): a test asks them, as a Rust test depending on osfact at the
pinned tag, or through a command. What the repository's neighbouring files do is not the answer - a folder of
shell tests is a sign of when they were written, not the way (practice 21). Where the model cannot be asked, or
lacks the relation, that is the next section, not a grep.

Proposed
: ## Ask the model

Before a check, a test or a script reads another tool's files, find whether that tool already models what you
are about to read (finding agents-route-around-the-model, decision 2026-12-02-ask-the-model-raise-the-gap):
first its record in the project's base - what it models and how to ask it (decision
2026-12-02-ways-in-instructions-specifics-by-asking) - and the live agent that owns it, for a pointer
(lab-session-start, "Ask for the specifics"); then its library's public modules (`src/lib.rs`), its commands (`TOOL --help`: a `check`, a `schema`, a listing), its
README's map. For osfact, the parts, the distribution, the composed image and the init adapter are typed Rust
(`osfact::part`, `tree`, `compose`, `initsys`): a test asks them, as a Rust test depending on osfact at the
pinned tag, or through a command. What the repository's neighbouring files do is not the answer - a folder of
shell tests is a sign of when they were written, not the way (practice 21). Where the model cannot be asked, or
lacks the relation, that is the next section, not a grep. A tool you build says the same of itself: its record names what it models and how to ask it, and the shape of its answer is declared before a second tool reads it.

Read at
: 4256cd1


### Row 7

Proposal
: ask-the-owner-in-a-declared-shape

Place
: ideal-agent: agents/builder (new bullet)

Kind
: card

How
: add

Proposed
: - **Builds tools that can be asked**: the tool's record says what it models and how to ask it, and the answer's shape (a type, a schema, structured output) is declared before another tool or test depends on it; what it knows is never left only as text for a person to read.

Read at
: 4256cd1


### Row 8

Proposal
: an-answer-comes-from-the-thing

Place
: ideal-agent: data/practices 25-evidence-before-the-word

Kind
: practice

How
: amend

Current
: A conclusion is written from what a check counted, never before it, and what landed is read back from main. A job writes its finding from the number it computed; counts across stars are taken with every star on its main; before landing, the checks CI runs are run on the lab too (cargo fmt --check, clippy, tests); after landing, main itself is read to see it holds what was built - not the job's own say-so. What a check expects names its source - a document, a source line, or text the device printed, captured - never a value typed from memory; and a measure counts only once proven on a case whose answer is known.

Proposed
: A conclusion is written from what a check counted, never before it, and what landed is read back from main. A job writes its finding from the number it computed; counts across stars are taken with every star on its main; before landing, the checks CI runs are run on the lab too (cargo fmt --check, clippy, tests); after landing, main itself is read to see it holds what was built - not the job's own say-so. What a check expects names its source - a document, a source line, or text the device printed, captured - never a value typed from memory; and a measure counts only once proven on a case whose answer is known. Each fact names the stage that knows it - source, build, image, running device - and a check asks that stage; a value typed into a check, or an answer from the wrong stage, is not an answer.

Read at
: 4256cd1


### Row 9

Proposal
: an-answer-comes-from-the-thing

Place
: software-engineering-canon: principles/derive-dont-verify (statement)

Kind
: canon-principle

How
: amend

Current
: Where a fact is needed in several places, declare it once and compute the rest. A test that compares two hand-written copies means a copy should be removed. Keep tests for what cannot be derived (two modules that may not depend on each other, say) and write them against the single declaration.

Proposed
: Where a fact is needed in several places, declare it once and compute the rest. A test that compares two hand-written copies means a copy should be removed. Keep tests for what cannot be derived (two modules that may not depend on each other, say) and write them against the single declaration. Ask the thing, or the one origin it was made from, and name the stage that knows the fact; a value typed into a check is a second copy of the answer.

Read at
: 4723b3f


### Row 10

Proposal
: an-answer-comes-from-the-thing

Place
: ideal-project-playbook: concepts/check-the-property (summary)

Kind
: playbook-concept

How
: amend

Current
: A compile, a green build or a passing test is not the check that a change did what you meant. Check the property itself: that no string literal changed under a rename, that the output is byte-identical, that the real program says what you think it says. Almost every surprise in this project was a symptom taken for the property.

Proposed
: A compile, a green build or a passing test is not the check that a change did what you meant. Check the property itself: that no string literal changed under a rename, that the output is byte-identical, that the real program says what you think it says. Almost every surprise in this project was a symptom taken for the property. The property is asked of the thing, or of the one origin it was made from; a value typed into the check is a second copy of the answer, and a check of one stage (the image) says nothing of another (the running device).

Read at
: 641a628


### Row 11

Proposal
: state-is-a-record-text-is-a-rendering

Place
: ideal-agent: data/practices 28-read-off-not-typed

Kind
: practice

How
: amend

Current
: Let meanings follow from the data and from the act of working: what is in progress, what waits, what a record of work is about are read off what was done and what is drawn - never typed as a state to keep true.

Proposed
: Let meanings follow from the data and from the act of working: what is in progress, what waits, what a record of work is about are read off what was done and what is drawn - never typed as a state to keep true. A sentence about a state - a note, a comment, a report, a tool's text - is a rendering of the record: written from it, never read back to learn the state; a state with no record is a gap to fill.

Read at
: 4256cd1


### Row 12

Proposal
: state-is-a-record-text-is-a-rendering

Place
: software-engineering-canon: principles/text-is-a-rendering

Kind
: canon-principle

How
: add

Proposed
: Text is a rendering (core). Text for people is made from typed data and is not read back. A program that needs a value asks for the value; a document that states a state is generated from the record of it.
Caveat: Free text is right where nothing is to be computed - prose, a rationale, a comment on why. The rule is about states and values.

Read at
: 4723b3f


### Row 13

Proposal
: state-is-a-record-text-is-a-rendering

Place
: ideal-project-playbook: concepts/state-in-the-repo (summary)

Kind
: playbook-concept

How
: amend

Current
: An agent's memory is not the project's memory. The plan (backlog), the decisions (log), the rules (agent notes) and the documentation of the tools are files in the repository, so no session starts over and any agent can continue where another stopped.

Proposed
: An agent's memory is not the project's memory. The plan (backlog), the decisions (log), the rules (agent notes) and the documentation of the tools are files in the repository, so no session starts over and any agent can continue where another stopped. State is rows, not prose: a status, a wait, a go is a field the next session reads, and the page that says it is generated from it.

Read at
: 641a628


### Row 14

Proposal
: every-limit-has-an-owner

Place
: ideal-agent: data/practices 48-every-limit-has-an-owner

Kind
: practice

How
: add

Proposed
: 48-every-limit-has-an-owner - Whatever is finite - disk, RAM disk, tokens, a lease, a worktree, a generated file - has an owner and an end, named in the change that creates it, and a measure that shows the limit; a retired route is removed or marked where it is found.
Why: 6 of the 47 pains were a limit or a lifetime nobody owned: builds filling the RAM disk, leftovers of ended runs, tokens running short, a retired route still followed.
For: agents and people.

Read at
: 4256cd1


### Row 15

Proposal
: every-limit-has-an-owner

Place
: software-engineering-canon: principles/every-limit-has-an-owner

Kind
: canon-principle

How
: add

Proposed
: Every limit and lifetime has an owner (core). What is created that is finite or temporary - a resource, a process, a file, a route - names its owner and its end where it is created, and a measure shows how near the limit is.
Caveat: A harmless, bounded scratch use needs no ceremony; the rule is for what grows or outlives its maker.

Read at
: 4723b3f


### Row 16

Proposal
: every-limit-has-an-owner

Place
: ideal-project-playbook: concepts/lifetimes-have-owners

Kind
: playbook-concept

How
: add

Proposed
: Lifetimes have owners. A run that makes something finite - a scratch folder, a worktree, a lease - cleans it or names who does; the gate or the patrol measures the limit. Found twice in this project: builds filling a RAM disk, and leftovers of ended runs nobody owned.

Read at
: 641a628


### Row 17

Proposal
: known-has-an-age-and-a-source

Place
: ideal-agent: data/practices 12-unknown

Kind
: practice

How
: amend

Current
: Show what is not measured as not known yet - never as missing or broken.

Proposed
: Show what is not measured as not known yet - never as missing or broken. Show what is known with its age and its source: a figure without the day and the thing it was read from is a claim, not a measure.

Read at
: 4256cd1


### Row 18

Proposal
: known-has-an-age-and-a-source

Place
: ideal-knowledge-base: the generic AGENTS block, Recording (new sentence)

Kind
: idealkb

How
: add

Proposed
: A value that comes from observing something - a version, a count, a state - is a field with the day it was observed and what it was observed from, or it is not stored and the query asks; a row never carries one without its age.

Read at
: c0ca298
