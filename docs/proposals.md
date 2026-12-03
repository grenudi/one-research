<!-- Generated from data/ by tad. Do not edit by hand. -->

# Proposals

<a id="one-owner-per-fact"></a>
### One owner per fact; others ask or refer by identity

Finding
: F1

Rank
: 1

World
: A fact kept in two places will, sooner or later, differ in the two. The cure everybody knows is to keep it once and look it up: the name system gives every name one owner and every program asks; a database stores a customer once and the orders point at the customer's row. Where a copy has to exist - a cache, a pinned version, a rendered page - one thing moves it, so nobody has to remember.

Pains
: 17

Pains of
: all 16 pains of root fact-kept-as-copies, and briefs-restate-and-carry-specifics

Tomorrow
: Before typing a version, a path, a count, a list of members or a name that another tool, repository or row already holds, the writer asks the owner or refers to it by identity (an id, a key, a pinned release). A copy that has to exist is named a copy, with its one mover - a command or a check that renews it; where none exists, building it is the first step. A reviewer asks of every literal: who owns this?

Example
: fact-kept-as-copies

Status
: proposed


<a id="ask-the-owner-in-a-declared-shape"></a>
### A model is asked, in a declared shape

Finding
: F2

Rank
: 2

World
: A system that knows something but can only say it as a paragraph for people forces every other program to cut the answer out of the paragraph, and that breaks the day the wording changes. Better systems give each answer a declared shape: a command with structured output, a library, a schema. Then a second tool can join the owner's answer instead of guessing around it.

Pains
: 9

Pains of
: the 9 pains of root model-not-askable

Tomorrow
: A tool that models something says in its record what it models and how to ask it (a command with structured output, or a library), and declares the shape of the answer before another tool depends on it. A test, check or script that needs another tool's model asks it. Where it cannot be asked, the missing question is raised as the gap and is the first backlog row; nothing is built around it by grep or sed.

Example
: model-not-askable

Status
: proposed


<a id="an-answer-comes-from-the-thing"></a>
### An answer comes from the thing or its one origin; the stage is named

Finding
: F7

Rank
: 3

World
: A number typed into a test is a claim about the world, made on the day it was typed. A thermometer reading is the world answering. A check that compares one typed value with another can pass while both are wrong; one that asks the thing, or the one place the thing was made from, cannot disagree with it. And every fact is known at some stage - written in the source, fixed in the build, present in the image, true on the running machine - and asking the wrong stage gives a stale answer.

Pains
: 8

Pains of
: checks-expect-typed-values, recording-fails-on-typed-values, run-took-a-stale-build-file, health-run-on-the-wrong-system, versions-copied-into-tests, apk-version-bumped-by-hand, proven-parts-typed-per-pack-script, device-data-says-nothing-of-the-display

Tomorrow
: Writing a check, a test or a record, the writer names where each expected value comes from: the thing itself or its one origin (the build file, the captured output), never a figure typed from memory or copied from the last run. And the stage that knows it: a check of the running device asks the device, not the source of its image.

Example
: asking-nearer-than-deriving

Status
: proposed


<a id="state-is-a-record-text-is-a-rendering"></a>
### State is a record; text is made from it

Finding
: F3

Rank
: 4

World
: A comment in a configuration file says the nightly backup is switched off until a disk is replaced. The disk was replaced in spring. Is the backup on? A sentence cannot say; the machine has known all along. Text for people is still wanted, but it is made from the record or from the machine's own answer - a rendering - and nobody reads it back to learn the state.

Pains
: 6

Pains of
: the 6 pains of root state-as-text

Tomorrow
: Where something has a state - waiting, off, which build, which system, whether a go is open - it is a field of a record or read off what was done. A report, a log line or a page is written from that, and a program never parses it back. A free-text "currently ..." in a document is a sign that a record is missing, and raising it comes first.

Example
: state-as-text

Status
: proposed


<a id="every-limit-has-an-owner"></a>
### Every limit and lifetime has an owner

Finding
: F5

Rank
: 5

World
: Anything finite - a disk, a RAM disk, a token budget, a lease, a clone, a scratch folder - is used by someone, and unless someone owns the limit, nobody clears it. A script that makes a scratch folder every hour fills the disk in a year, each folder harmless and none anybody's. The cures are old: a lease, a quota, a timeout. What is created has an owner and an end, and something measures the limit.

Pains
: 6

Pains of
: the 5 pains of root limits-nobody-owns, and retired-route-followed

Tomorrow
: A change that creates something finite - a folder, a worktree, a process, a lease, a generated file, a route - says in the same change who owns it and when it ends, and which measure shows the limit. A route that is retired is removed or marked where it is found, not only where it was decided.

Example
: limits-nobody-owns

Status
: proposed


<a id="known-has-an-age-and-a-source"></a>
### What is known has an age and a source

Finding
: F8

Rank
: 6

World
: A map without its year, or a figure read from memory, is trusted exactly as long as nothing has changed - and nobody can tell. Newspapers date their stories; good measurement says where a value was read; a library catalogue says which edition. Systems that report well attach an age and a source to every fact, so that a reader can tell fresh from stale and "not known yet" from "zero".

Pains
: 5

Pains of
: report-written-from-memory, stale-shared-clones-read-as-main, retired-route-followed, tools-row-carries-a-version, release-timing-and-renames-ripple

Tomorrow
: A row that carries an observed value (a version, a count, a state) says on which day and from what it was observed, or carries no value and the query asks. A report names what main or the measure said when it was read back, never what the session remembers. "Not known yet", with the day, is an answer.

Example
: what-is-known-has-an-age-and-a-width

Status
: proposed
