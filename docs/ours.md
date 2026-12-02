<!-- Generated from data/ by tad. Do not edit by hand. -->

# Ours

<a id="tad-and-ikb"></a>
### tad and ikb

Home
: creation-guidelines/tad-engine, grenudi/ideal-knowledge-base

Types
: Rows, keys and references inside one base, declared in tables.toml and checked on every change; named queries to ask and named records to write; the about link from every record to its subject.

Strings
: Nothing points from one base into another: --project, pull-request numbers, ids of another base and versions sit in prose fields; free-text notes carry state; a table cannot be another tool's answer.

Carries
: programs-are-views

Checked on
: 2026-12-02


<a id="osfact"></a>
### osfact

Home
: linux-phone-oco/lab-tools

Types
: The composed system: parts, a composition of device, distribution and parts, the init adapter (how OpenRC or systemd switches a neutral service on), package formats (apk, deb), and since 0.31.0 which run proved a part.

Strings
: It cannot yet be asked: no compose --format json, no verify --root (open items), so walleye's tests grep its TOML; paths are compared as text; the device manifest carries its tables unread; a service is still written once per init.

Carries
: whole-known-before-it-runs

Checked on
: 2026-12-02


<a id="git-rhizoid"></a>
### git-rhizoid

Home
: git-rhizoid/rhizoid

Types
: The edges between repositories (slice, layer, tool, reference), each pin in one place with one named mover; our changes carried over upstreams as topics.

Strings
: idealkb's followers are named a second time in its consumers file; the layer edge is not yet moved by it; versions still get copied into tests and prose where it cannot see them.

Carries
: one-owner-per-fact

Checked on
: 2026-12-02


<a id="tools-table"></a>
### the tools table

Home
: linux-phone-oco/docs

Types
: Which tool models what, and how to ask it - the catalogue of owners (practice 46).

Strings
: One row so far; models and ask are prose nobody runs; its osfact row already carries a stale version (v0.30.2 when the latest was v0.31.1); its test is a shell script.

Carries
: asking-nearer-than-deriving

Checked on
: 2026-12-02


<a id="rust-ide-one"></a>
### rust-ide-one

Home
: grenudi/rust-ide-one

Types
: Rust's own typed graph - rust-analyzer behind one composed IDE (Zed through our rhizcut) - as the way agents and the author read, rename and refactor code.

Strings
: Decided on 2026-12-02, not built: agents still edit Rust as text (447 sed -i on .rs files in 400 transcripts, no language-server call).

Carries
: asking-nearer-than-deriving

Checked on
: 2026-12-02


<a id="rhizome"></a>
### rhizome

Home
: rhizome-oco/rhizome

Types
: Imagined whole, nothing built: every definition named by a fingerprint of its structure and what it rests on; the graph as the source of truth, text as a rendering; views instead of files; values in the graph instead of configuration.

Strings
: It reaches code definitions, not system facts - which part is in which image, which run proved what - and its first milestone (Hypha) is unstarted.

Carries
: reference-by-identity

Checked on
: 2026-12-02


<a id="shell-logic-and-drift-round"></a>
### shell-logic and the drift round

Home
: grenudi/ideal-agent

Types
: A count of where logic still lives in shell, per repository, and a patrol round scheduled to record drift.

Strings
: One kind counted of five; no script carries the phone-side mark; no round recorded yet; it counts, it does not prove.

Carries
: pays-on-day-one

Checked on
: 2026-12-02
