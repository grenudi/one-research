<!-- Generated from data/ by tad. Do not edit by hand. -->

# Questions

<a id="nura-deviceinfo-contribution"></a>
### nura-deviceinfo-contribution

Question
: Does the author want our device facts and a typed export offered to Nura's (formerly postmarketOS) deviceinfo_schema.toml? It is the smallest shared vocabulary found; nothing goes upstream without his word.

Status
: open

About
: schema-over-what-exists

Asked
: 2026-12-02


<a id="trustfall-as-the-query-surface"></a>
### trustfall-as-the-query-surface

Question
: Should the join layer be Trustfall (one schema over tad, osfact, cargo metadata, rustdoc, each behind an adapter; a tad adapter could go upstream) rather than DuckDB foreign tables? Open: whether it expresses transitive closure, its cost on 10^5 rows, one main maintainer.

Status
: open

About
: adapters-not-import

Asked
: 2026-12-02


<a id="rust-definition-fingerprint"></a>
### rust-definition-fingerprint

Question
: No tool was found that fingerprints Rust definitions by structure and dependencies (rhizome's Hypha phase 3). When rust-ide-one runs rust-analyzer for every agent, is its graph the place to compute it - rhizome's first step delivered as rows?

Status
: open

About
: identity-by-content

Asked
: 2026-12-02


<a id="schema-change-for-checked-rows"></a>
### schema-change-for-checked-rows

Question
: How does a tad table change shape without editing every row and every reader at once? Cambria's translate-on-read lenses and a buf-breaking style check on tables.toml are the two leads; idealkb's followers already feel it at every release.

Status
: open

About
: schema-change-of-live-data

Asked
: 2026-12-02


<a id="a-running-phone-asked-typed"></a>
### a-running-phone-asked-typed

Question
: On the running phone, what answers typed? On systemd images varlink (io.systemd.*) and udevadm's JSON export exist; on OpenRC images nothing does. Is a small resident answerer (Talos's resources, osquery's tables) wanted, or is asking at composition enough?

Status
: open

About
: facts-as-tables

Asked
: 2026-12-02


<a id="limits-and-lifetimes-second-nature"></a>
### limits-and-lifetimes-second-nature

Question
: 8 of 47 pains are limits and lifetimes nobody owns and the nearer instruction winning - not a matter of types. Does one make them visible enough (every run, lease and leftover a row with an owner), or do they need their own direction?

Status
: open

About
: limits-nobody-owns

Asked
: 2026-12-02


<a id="theseus-graph-of-our-binaries"></a>
### theseus-graph-of-our-binaries

Question
: Is a dependency graph read from our own Rust binaries' relocations (Theseus's per-section graph) worth having on Linux, outside a single address space? Cheap to try; value unknown.

Status
: open

About
: identity-by-content

Asked
: 2026-12-02


<a id="oberon-ibm-i-genera-unread"></a>
### oberon-ibm-i-genera-unread

Question
: Oberon/A2, Genera, IBM i (from IBM's own documentation) and 9front were not read from a primary source on 2026-12-02. What do they add to the picture, if anything beyond the mechanisms already named?

Status
: open

About
: one

Asked
: 2026-12-02


<a id="an-eighth-nature-or-a-twelfth-question"></a>
### an-eighth-nature-or-a-twelfth-question

Question
: Is the list complete? Time and change are folded into origin and lifetime, and money, energy and attention into places and limits. Does any system or pain show a thing that is none of the seven natures, or a need that is none of the eleven questions?

Status
: open

About
: one

Asked
: 2026-12-02


<a id="a-level-for-every-thing"></a>
### a-level-for-every-thing

Question
: Should the picture get its third side - the kind, the variant, this one - so that every answer says which level it speaks of? It would name two of our troubles exactly (variants without their kind; a fact about this one stated of the kind) and it is what osfact already half does with a part, its form per init, and the installed file.

Status
: open

About
: kind-variant-and-this-one

Asked
: 2026-12-02


<a id="how-each-relation-is-known"></a>
### how-each-relation-is-known

Question
: Should every connection between things carry how it is known - declared, observed or tested, and under what conditions? Most dependencies in our tools are only declared; a device run that proved a part is the one tested kind we already record.

Status
: open

About
: a-hidden-relation-is-a-claim-until-tested

Asked
: 2026-12-02


<a id="undoing-as-its-own-event"></a>
### undoing-as-its-own-event

Question
: Where in our work is removing or rolling back treated as installing played backwards - package removal, a pin moved back, a schema change undone - and what did the ground already change in between?

Status
: open

About
: causes-loop-and-undoing-is-not-reversing

Asked
: 2026-12-02


<a id="general-systems-and-bateson-unread"></a>
### general-systems-and-bateson-unread

Question
: General systems theory claims laws that hold for systems of any kind, and Bateson wrote of the pattern which connects; neither was read from its own text. Do they state the seven kinds or the eleven questions already, or contradict them?

Status
: open

About
: the-model-is-a-raft

Asked
: 2026-12-02
