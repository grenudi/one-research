# The ways, from one-research

The research behind this found that most of our recorded pains have one nature: a fact that exists but is joined to other things by typed strings and copies instead of being asked of whoever owns it. Ten practical findings came out of it. This document carries the six that would have prevented the most pains into the places agents and people learn from - the software canon, the playbook, ideal-agent's practices, skills and cards, and idealkb's generic text - as exact proposed changes, each with the text now beside the text proposed. Nothing is changed until the author approves.

| # | Proposal | Pains it would have prevented | Places changed | Status |
|---|---|---|---|---|
| 1 | One owner per fact; others ask or refer by identity | 17 | 4 | proposed |
| 2 | A model is asked, in a declared shape | 9 | 3 | proposed |
| 3 | An answer comes from the thing or its one origin; the stage is named | 8 | 3 | proposed |
| 4 | State is a record; text is made from it | 6 | 3 | proposed |
| 5 | Every limit and lifetime has an owner | 6 | 3 | proposed |
| 6 | What is known has an age and a source | 5 | 2 | proposed |

A pain may count for more than one finding, so the numbers are not added up. Each proposal below says the idea as the world knows it, then our case, then the exact change; the text now and the text proposed are folded under each place.

## 1. One owner per fact; others ask or refer by identity

*F1 - would have prevented 17 of 47 recorded pains; status: proposed*

**The idea, in the world.** A fact kept in two places will, sooner or later, differ in the two. The cure everybody knows is to keep it once and look it up: the name system gives every name one owner and every program asks; a database stores a customer once and the orders point at the customer's row. Where a copy has to exist - a cache, a pinned version, a rendered page - one thing moves it, so nobody has to remember.

**Our case.** all 16 pains of root fact-kept-as-copies, and briefs-restate-and-carry-specifics.

**Tomorrow.** Before typing a version, a path, a count, a list of members or a name that another tool, repository or row already holds, the writer asks the owner or refers to it by identity (an id, a key, a pinned release). A copy that has to exist is named a copy, with its one mover - a command or a check that renews it; where none exists, building it is the first step. A reviewer asks of every literal: who owns this?

*For example.* A project is at version 1.4.2. That number sits in its build file, again in the README\'s install line, and again in a test. On release day someone updates two of the three. The README now tells every new user to install a version that no longer exists - and nothing fails to say so.

**What changes, place by place** (4):

<details><summary>practice - add: ideal-agent: data/practices 47-one-owner-per-fact</summary>

*Proposed, new:*

```text
47-one-owner-per-fact - A fact has one owner; everyone else asks it or refers to it by identity (an id, a key, a pinned release) and never types its name, path, version or count again. A copy that must exist (a pin, a cache, a rendering) has one mover, named where the copy is.
Why: 17 of the 47 pains of three weeks were one fact kept as copies that drifted - a version in a build file, a README and a test; a list of family members repeated per member; a pin with no mover. A copy is cheap once and dear every time after.
For: agents and people.
```

</details>

<details><summary>skill - amend: ideal-agent: skills/write-code-by-the-canon (bullet One fact in one place)</summary>

*Now (read from main at 4256cd1):*

```text
- **One fact in one place**, derived where it can be (`dry`, `derive-dont-verify`); the person's words as names
  (`names-are-the-persons-words`).
```

*Proposed:*

```text
- **One fact, one owner**, derived where it can be: what another tool or repository holds is asked of it or referred to by id, never retyped; a copy that must exist names its mover (`dry`, `derive-dont-verify`); the person's words as names
  (`names-are-the-persons-words`).
```

</details>

<details><summary>playbook-concept - amend: ideal-project-playbook: concepts/one-fact-one-place (summary)</summary>

*Now (read from main at 641a628):*

```text
A sentence a person reads, a plural, a rule about disks, a way of counting: written once, in the layer that owns it, and used everywhere. Every copy is a place it can come out differently. Guards forbid the copy, and a helper makes the one place cheap to use.
```

*Proposed:*

```text
A sentence a person reads, a plural, a rule about disks, a way of counting: written once, in the layer that owns it, and used everywhere. Every copy is a place it can come out differently. Guards forbid the copy, and a helper makes the one place cheap to use. The same holds between tools and repositories: a version, a path, a count or a list of members that another owner holds is asked of that owner or referred to by its id, and a copy that must exist has one mover - a command that renews it - never a person who remembers.
```

</details>

<details><summary>canon-principle - amend: software-engineering-canon: principles/dry (statement)</summary>

*Now (read from main at 4723b3f):*

```text
Every piece of knowledge has one authoritative home.
```

*Proposed:*

```text
Every piece of knowledge has one authoritative home. Where another tool, repository or document owns it, ask the owner or refer to it by its identity (an id, a key, a pinned release) - never retype its name, path, version or count. A copy that must exist (a cache, a pin, a rendering) has one named mover.
```

</details>

## 2. A model is asked, in a declared shape

*F2 - would have prevented 9 of 47 recorded pains; status: proposed*

**The idea, in the world.** A system that knows something but can only say it as a paragraph for people forces every other program to cut the answer out of the paragraph, and that breaks the day the wording changes. Better systems give each answer a declared shape: a command with structured output, a library, a schema. Then a second tool can join the owner's answer instead of guessing around it.

**Our case.** the 9 pains of root model-not-askable.

**Tomorrow.** A tool that models something says in its record what it models and how to ask it (a command with structured output, or a library), and declares the shape of the answer before another tool depends on it. A test, check or script that needs another tool's model asks it. Where it cannot be asked, the missing question is raised as the gap and is the first backlog row; nothing is built around it by grep or sed.

*For example.* A script needs this machine's network address, or how much disk space is left. It runs the command a person would run and cuts the answer out of the text with grep and awk. It works for years - until the tool's output gains a column or changes a word, and the script quietly returns nonsense. The kernel knew the number exactly all along.

**What changes, place by place** (3):

<details><summary>card - add: ideal-agent: agents/builder (new bullet)</summary>

*Proposed, new:*

```text
- **Builds tools that can be asked**: the tool's record says what it models and how to ask it, and the answer's shape (a type, a schema, structured output) is declared before another tool or test depends on it; what it knows is never left only as text for a person to read.
```

</details>

<details><summary>skill - amend: ideal-agent: skills/look-around-first (section Ask the model)</summary>

*Now (read from main at 4256cd1):*

```text
## Ask the model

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
```

*Proposed:*

```text
## Ask the model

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
```

</details>

<details><summary>canon-principle - add: software-engineering-canon: principles/ask-the-owner-in-a-declared-shape</summary>

*Proposed, new:*

```text
Ask the owner, in a declared shape (core). A part that holds a fact answers for it in a shape it declares - a type, a schema, a command with structured output - and another part joins that answer rather than reading the owner's files or its printed text. Where the answer cannot be asked, the missing question is the first piece of work; a parser of the owner's text is a debt, not a join.
Caveat: A library function or a command is enough; no service is needed. For glue over a tool that will not change, a small parser may be the honest cost - say so, and keep it small.
```

</details>

## 3. An answer comes from the thing or its one origin; the stage is named

*F7 - would have prevented 8 of 47 recorded pains; status: proposed*

**The idea, in the world.** A number typed into a test is a claim about the world, made on the day it was typed. A thermometer reading is the world answering. A check that compares one typed value with another can pass while both are wrong; one that asks the thing, or the one place the thing was made from, cannot disagree with it. And every fact is known at some stage - written in the source, fixed in the build, present in the image, true on the running machine - and asking the wrong stage gives a stale answer.

**Our case.** checks-expect-typed-values, recording-fails-on-typed-values, run-took-a-stale-build-file, health-run-on-the-wrong-system, versions-copied-into-tests, apk-version-bumped-by-hand, proven-parts-typed-per-pack-script, device-data-says-nothing-of-the-display.

**Tomorrow.** Writing a check, a test or a record, the writer names where each expected value comes from: the thing itself or its one origin (the build file, the captured output), never a figure typed from memory or copied from the last run. And the stage that knows it: a check of the running device asks the device, not the source of its image.

*For example.* Which branch am I on? Git keeps that in a file anyone can read, and scripts do read it. Git also offers a command that is shorter than reading the file. Where the short command exists, people use it, and nothing breaks when the file's layout changes. The right way wins by being the easy way.

**What changes, place by place** (3):

<details><summary>practice - amend: ideal-agent: data/practices 25-evidence-before-the-word</summary>

*Now (read from main at 4256cd1):*

```text
A conclusion is written from what a check counted, never before it, and what landed is read back from main. A job writes its finding from the number it computed; counts across stars are taken with every star on its main; before landing, the checks CI runs are run on the lab too (cargo fmt --check, clippy, tests); after landing, main itself is read to see it holds what was built - not the job's own say-so. What a check expects names its source - a document, a source line, or text the device printed, captured - never a value typed from memory; and a measure counts only once proven on a case whose answer is known.
```

*Proposed:*

```text
A conclusion is written from what a check counted, never before it, and what landed is read back from main. A job writes its finding from the number it computed; counts across stars are taken with every star on its main; before landing, the checks CI runs are run on the lab too (cargo fmt --check, clippy, tests); after landing, main itself is read to see it holds what was built - not the job's own say-so. What a check expects names its source - a document, a source line, or text the device printed, captured - never a value typed from memory; and a measure counts only once proven on a case whose answer is known. Each fact names the stage that knows it - source, build, image, running device - and a check asks that stage; a value typed into a check, or an answer from the wrong stage, is not an answer.
```

</details>

<details><summary>playbook-concept - amend: ideal-project-playbook: concepts/check-the-property (summary)</summary>

*Now (read from main at 641a628):*

```text
A compile, a green build or a passing test is not the check that a change did what you meant. Check the property itself: that no string literal changed under a rename, that the output is byte-identical, that the real program says what you think it says. Almost every surprise in this project was a symptom taken for the property.
```

*Proposed:*

```text
A compile, a green build or a passing test is not the check that a change did what you meant. Check the property itself: that no string literal changed under a rename, that the output is byte-identical, that the real program says what you think it says. Almost every surprise in this project was a symptom taken for the property. The property is asked of the thing, or of the one origin it was made from; a value typed into the check is a second copy of the answer, and a check of one stage (the image) says nothing of another (the running device).
```

</details>

<details><summary>canon-principle - amend: software-engineering-canon: principles/derive-dont-verify (statement)</summary>

*Now (read from main at 4723b3f):*

```text
Where a fact is needed in several places, declare it once and compute the rest. A test that compares two hand-written copies means a copy should be removed. Keep tests for what cannot be derived (two modules that may not depend on each other, say) and write them against the single declaration.
```

*Proposed:*

```text
Where a fact is needed in several places, declare it once and compute the rest. A test that compares two hand-written copies means a copy should be removed. Keep tests for what cannot be derived (two modules that may not depend on each other, say) and write them against the single declaration. Ask the thing, or the one origin it was made from, and name the stage that knows the fact; a value typed into a check is a second copy of the answer.
```

</details>

## 4. State is a record; text is made from it

*F3 - would have prevented 6 of 47 recorded pains; status: proposed*

**The idea, in the world.** A comment in a configuration file says the nightly backup is switched off until a disk is replaced. The disk was replaced in spring. Is the backup on? A sentence cannot say; the machine has known all along. Text for people is still wanted, but it is made from the record or from the machine's own answer - a rendering - and nobody reads it back to learn the state.

**Our case.** the 6 pains of root state-as-text.

**Tomorrow.** Where something has a state - waiting, off, which build, which system, whether a go is open - it is a field of a record or read off what was done. A report, a log line or a page is written from that, and a program never parses it back. A free-text "currently ..." in a document is a sign that a record is missing, and raising it comes first.

*For example.* A comment in a configuration file says the nightly backup is switched off until a disk is replaced. The disk was replaced in spring. Is the backup on? The comment cannot know; the person who wrote it has moved on; the machine has known the answer the whole time.

**What changes, place by place** (3):

<details><summary>practice - amend: ideal-agent: data/practices 28-read-off-not-typed</summary>

*Now (read from main at 4256cd1):*

```text
Let meanings follow from the data and from the act of working: what is in progress, what waits, what a record of work is about are read off what was done and what is drawn - never typed as a state to keep true.
```

*Proposed:*

```text
Let meanings follow from the data and from the act of working: what is in progress, what waits, what a record of work is about are read off what was done and what is drawn - never typed as a state to keep true. A sentence about a state - a note, a comment, a report, a tool's text - is a rendering of the record: written from it, never read back to learn the state; a state with no record is a gap to fill.
```

</details>

<details><summary>playbook-concept - amend: ideal-project-playbook: concepts/state-in-the-repo (summary)</summary>

*Now (read from main at 641a628):*

```text
An agent's memory is not the project's memory. The plan (backlog), the decisions (log), the rules (agent notes) and the documentation of the tools are files in the repository, so no session starts over and any agent can continue where another stopped.
```

*Proposed:*

```text
An agent's memory is not the project's memory. The plan (backlog), the decisions (log), the rules (agent notes) and the documentation of the tools are files in the repository, so no session starts over and any agent can continue where another stopped. State is rows, not prose: a status, a wait, a go is a field the next session reads, and the page that says it is generated from it.
```

</details>

<details><summary>canon-principle - add: software-engineering-canon: principles/text-is-a-rendering</summary>

*Proposed, new:*

```text
Text is a rendering (core). Text for people is made from typed data and is not read back. A program that needs a value asks for the value; a document that states a state is generated from the record of it.
Caveat: Free text is right where nothing is to be computed - prose, a rationale, a comment on why. The rule is about states and values.
```

</details>

## 5. Every limit and lifetime has an owner

*F5 - would have prevented 6 of 47 recorded pains; status: proposed*

**The idea, in the world.** Anything finite - a disk, a RAM disk, a token budget, a lease, a clone, a scratch folder - is used by someone, and unless someone owns the limit, nobody clears it. A script that makes a scratch folder every hour fills the disk in a year, each folder harmless and none anybody's. The cures are old: a lease, a quota, a timeout. What is created has an owner and an end, and something measures the limit.

**Our case.** the 5 pains of root limits-nobody-owns, and retired-route-followed.

**Tomorrow.** A change that creates something finite - a folder, a worktree, a process, a lease, a generated file, a route - says in the same change who owns it and when it ends, and which measure shows the limit. A route that is retired is removed or marked where it is found, not only where it was decided.

*For example.* A script makes itself a scratch folder, does its work and ends. The folder stays. Run it every hour for a year and the disk is full of nine thousand scratch folders nobody remembers creating - each one harmless, none of them anybody\'s.

**What changes, place by place** (3):

<details><summary>practice - add: ideal-agent: data/practices 48-every-limit-has-an-owner</summary>

*Proposed, new:*

```text
48-every-limit-has-an-owner - Whatever is finite - disk, RAM disk, tokens, a lease, a worktree, a generated file - has an owner and an end, named in the change that creates it, and a measure that shows the limit; a retired route is removed or marked where it is found.
Why: 6 of the 47 pains were a limit or a lifetime nobody owned: builds filling the RAM disk, leftovers of ended runs, tokens running short, a retired route still followed.
For: agents and people.
```

</details>

<details><summary>playbook-concept - add: ideal-project-playbook: concepts/lifetimes-have-owners</summary>

*Proposed, new:*

```text
Lifetimes have owners. A run that makes something finite - a scratch folder, a worktree, a lease - cleans it or names who does; the gate or the patrol measures the limit. Found twice in this project: builds filling a RAM disk, and leftovers of ended runs nobody owned.
```

</details>

<details><summary>canon-principle - add: software-engineering-canon: principles/every-limit-has-an-owner</summary>

*Proposed, new:*

```text
Every limit and lifetime has an owner (core). What is created that is finite or temporary - a resource, a process, a file, a route - names its owner and its end where it is created, and a measure shows how near the limit is.
Caveat: A harmless, bounded scratch use needs no ceremony; the rule is for what grows or outlives its maker.
```

</details>

## 6. What is known has an age and a source

*F8 - would have prevented 5 of 47 recorded pains; status: proposed*

**The idea, in the world.** A map without its year, or a figure read from memory, is trusted exactly as long as nothing has changed - and nobody can tell. Newspapers date their stories; good measurement says where a value was read; a library catalogue says which edition. Systems that report well attach an age and a source to every fact, so that a reader can tell fresh from stale and "not known yet" from "zero".

**Our case.** report-written-from-memory, stale-shared-clones-read-as-main, retired-route-followed, tools-row-carries-a-version, release-timing-and-renames-ripple.

**Tomorrow.** A row that carries an observed value (a version, a count, a state) says on which day and from what it was observed, or carries no value and the query asks. A report names what main or the measure said when it was read back, never what the session remembers. "Not known yet", with the day, is an answer.

*For example.* A weather app shows 18 degrees. Is that the temperature now, or this morning's? The same number is a different truth. A good app shows when it was read and from which station.

**What changes, place by place** (2):

<details><summary>practice - amend: ideal-agent: data/practices 12-unknown</summary>

*Now (read from main at 4256cd1):*

```text
Show what is not measured as not known yet - never as missing or broken.
```

*Proposed:*

```text
Show what is not measured as not known yet - never as missing or broken. Show what is known with its age and its source: a figure without the day and the thing it was read from is a claim, not a measure.
```

</details>

<details><summary>idealkb - add: ideal-knowledge-base: the generic AGENTS block, Recording (new sentence)</summary>

*Proposed, new:*

```text
A value that comes from observing something - a version, a count, a state - is a field with the day it was observed and what it was observed from, or it is not stored and the query asks; a row never carries one without its age.
```

</details>

## Not carried

Four findings are not carried. F4 (where a thing lives is declared and asked, 5 pains) and F10 (every new thing answers the same eleven questions, 4) shape the design of the next system rather than how anyone writes tomorrow; they go to the design agent directly. F6 (written once, variants as data, 3 pains) belongs to osfact's own design. F9 (the reasons are recorded with the work) prevented no recorded pain and is already practices 1, 19 and 34.

## What happens next

The author approves, changes or rejects each proposal (its status is then recorded). Each approved change is made by the owner of its place, in that place's own repository, with its own record and checks - this research changes none of them. The design agent that redoes rust-ide-one's design then starts with the approved ways, and with one-research's decisions beside them.

