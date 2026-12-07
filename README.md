# one-research

Probing toward **one**: a machine treated as what it is - one machine, one typed system of related data, with
programs as views, states and functions over it - instead of a pile of programs and files joined by strings.

Nothing of the one system is built here. This is where the probing itself is kept, as a
[tad](https://github.com/creation-guidelines/tad-engine) knowledge base following
[ideal-knowledge-base](https://github.com/grenudi/ideal-knowledge-base): the pains of our own work that ask
for it, the notions as they emerge, the systems of the world that already hold a piece of it, the questions
still open, the decisions, and the author's words that started it.

## Map

| Here | What it is |
|---|---|
| `tables.toml` | the tables, declared: notions, pains, candidates, questions, measures, and the standing ones (research, sources, decisions, backlog, turns, ...) |
| `data/` | the rows (never read to answer: ask a query) |
| `queries/`, `records/` | the named questions and the named ways to write |
| `docs/` | the pages rendered from the data, for people: start at [docs/index.md](docs/index.md) |
| `research/` | each research row's own material, by subject and date |
| `AGENTS.md` | how to ask and record |
| [`WAYS.md`](WAYS.md) | the six findings proposed for the ways agents and people learn from, each change with the text now beside the text proposed - from the rows: `tad q ways --format json \| jq -r '.[].md' > WAYS.md` |
| [`docs/lisp.md`](docs/lisp.md) | a Lisp for one: the whole field of Lisps by group, how the nearest would sit beside Rust, the decision (not yet) and its measure - from the rows: `tad q lisp --format json \| jq -r '.[].md' > docs/lisp.md` (renew it after the data changes; no CI checks it) |
| [`docs/needs.md`](docs/needs.md) | what a script needs: 136 tools by who makes a need true, the decision (declared once in Rust, made true by each fact's owner) and its next steps - from the rows: `tad q needs --format json \| jq -r '.[].md' > docs/needs.md` (renew it after the data changes; no CI checks it) |
| [`docs/actors.md`](docs/actors.md) | every program an actor with declared inputs: 25 systems by what isolates a program and when an input can be swapped, the decision (each need bound to a provider, the view rendered by systemd) and its failing test - from the rows: `tad q actors --format json \| jq -r '.[].md' > docs/actors.md` (renew it after the data changes; no CI checks it) |
| [`docs/a-programs-surface.md`](docs/a-programs-surface.md) | a program's surface: 62 surfaces of a Linux program by what crosses and when, how each is contracted, what a desktop holds, the author's thesis (a region plus a schema, the network an OS plug) tested, 32 systems that tried, the decision (doors declared once in Rust with their semantics, the network an explicit binding, the command line one rendering of the declaration) and its failing tests - from the rows: `tad q a-programs-surface --format json \| jq -r '.[].md' > docs/a-programs-surface.md` (renew it after the data changes; no CI checks it) |
| [`docs/a-program-composition.md`](docs/a-program-composition.md) | a program's composition: one Rust function followed through 21 layers from text to the CPU with the real output of each, the other backends, Rust beside C and Go, 18 languages by where they join a shared layer, what each layer keeps and loses, 27 systems that made syntax a view, the decision (the lossless tree held, lower layers asked of rustc, a skin measured first); above them the idea layers - an idea's 20 parts and their relations, which this base already holds, and one drawing from idea to bytes - `tad q a-program-composition` |
| [`docs/there-is-no-one-offs.md`](docs/there-is-no-one-offs.md) | there are no one-offs: 27 one-offs read off our own records - what each cost later, who paid, what replaced it, what guards it now - the world's debt, toil and drift, the claim weighed, the decision (what a run makes that outlives it names its owner and end, by the tool that makes it) and its failing test - from the rows: `tad q there-is-no-one-offs --format json \| jq -r '.[].md' > docs/there-is-no-one-offs.md` (renew it after the data changes; no CI checks it) |
| [`docs/idea-koyaanisqatsi.md`](docs/idea-koyaanisqatsi.md) | Koyaanisqatsi, software out of balance: 13 symptoms of bloat and mess, each with its evidence, a measure on our machine and the cause its evidence points to; the author's thesis (the split of responsibilities makes ignorance) beside the counter-thesis (the split needs a contract); the author's sharpening (one shared view of the whole) tested on linux-phone-oco, and what rhizoid and the rhizome do to upstream acceptance, licences and review; the layers above the OS (browsers, VMs, Electron, containers) and four checks for when a layer is natural; state and action as the floor, sending by default, and the author's pictured flow against what exists; one system with preferences as options and the case for diversity; what makes a distro speak for itself; the decision, amended, and its failing test - from the rows: `tad q idea-koyaanisqatsi --format json \| jq -r '.[].md' > docs/idea-koyaanisqatsi.md` (renew it after the data changes; no CI checks it) |
| [`docs/the-tree-of-needs.md`](docs/the-tree-of-needs.md) | The tree of needs: every need a computer program has, 77 in eleven branches from act-on-state to the most specific, drawn as one tree with icons and the screen branch drawn by what rests on what; what provides each on the author's machine and how many duplicate it (2D layout 14, sound 15 ways, widgets 9); which of the world's twelve lists name each branch; why nothing on the machine finds a provider by need; why a representation is composed and never read back for data; the decision and its failing test - from the rows: `tad q the-tree-of-needs --format json \| jq -r '.[].md' > docs/the-tree-of-needs.md` (renew it after the data changes; no CI checks it) |
| [`docs/event-lisps-and-layers.md`](docs/event-lisps-and-layers.md) | Event Lisps and the shared layers: 14 Lisps placed by how deep their events go and which compiler layer they share, each one's layers printed for one add (jank's became 3904 lines of LLVM IR), how its compiled code notices an event (every one polls), where an event can live in the machine, 16 paths to the missing hardware with their costs, link and tools, on PCs and beyond (the cores' own events on x86 and ARM, a SoC with FPGA fabric beside its cores, a 109 USD PCIe FPGA board, a JLCPCB board, small open-tool FPGAs, phones), the decision and its failing test - from the rows: `tad q event-lisps-and-layers --format json \| jq -r '.[].md' > docs/event-lisps-and-layers.md` (renew it after the data changes; no CI checks it) |
| [`docs/event-based-model.md`](docs/event-based-model.md) | the event-based model: whether a change to machine state should be told to everyone it affects, with who, when and why, instead of discovered after behind locks - the author's six claims each tested and corrected (hardware tells but on clocks; changes are mostly told, who and why are lost; the borrow checker is a static exclusion proof, not an event model; no lock keeps why), 40 ways a change reaches others with what each carries, a change told beside one discovered after, locks beside an owner that tells, our keeper as the actor model measured, the decision as amended by his second turn (no owner by ultimatum: every actor on a state seen, each one's way of sharing chosen from that view, a single writer only where writes conflict, for a term) and its failing test; made by `tad q event-based-model --format json \| jq -r '.[].md' > docs/event-based-model.md` |
| [`OVERVIEW.md`](OVERVIEW.md) | the whole probing as one document for any reader - plain words and the world first, details folded, diagrams - made from the rows: `tad q overview --format json \| jq -r '.[].md' > OVERVIEW.md` (renew it after the data changes; no CI checks it) |

Ask: `tad q about --subject one`, `tad q pains`, `tad q notions`, `tad q answers`, `tad q candidates`, `tad q questions`, `tad q shrinking`.

Where it stands: the first probe (2026-12-02) ended in a direction - one is the typed join among owners of facts,
over mainline Linux - recorded as decision `2026-12-02-one-is-the-join-among-owners`.

## Licence

0BSD: [LICENSE](LICENSE).
