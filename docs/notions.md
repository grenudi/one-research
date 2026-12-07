<!-- Generated from data/ by tad. Do not edit by hand. -->

# Notions

<a id="one"></a>
### one

What
: The machine treated as what it is: one machine, one typed system of related data; programs are views, states and functions over it; it can produce files but does not run on files (the author, 2026-12-02).

Kind
: property

Noted
: 2026-12-02


<a id="model-not-askable"></a>
### A model exists but cannot be asked

What
: A tool holds the facts and relations typed, but the next tool or agent cannot ask it, so the relations are re-derived from its text with grep, sed and copies of its logic.

Kind
: root

Noted
: 2026-12-02

Explained
: This was our costliest trouble. We have a tool that knows exactly what goes into a phone's system image - every package, service and file. It had no way to be asked. So fifteen of our tests read its input files with text-cutting commands and rebuilt, each in its own way, what the tool already knew; and a sixty-line script found a mistake the tool's own check had passed. The same with code: our AI agents rename things in programs by text search - twenty hits where four were real - while a proper language service that knows the code's structure sits one call away, unused.

World
: A program knows something precisely - and offers no way to ask it. So everyone who needs that knowledge reads the program's files, or cuts up the text it prints, and rebuilds for themselves what the program already had. The rebuilt copy is always a little wrong, and it breaks whenever the original changes how it writes things. It keeps happening because printing text for people is easy, every tool was written on its own, and the Unix habit of feeding one program's output to the next made plain text the common tongue.

Also called
: screen scraping; parsing command output; stringly typed interfaces; glue code; relying on behaviour nobody promised (Hyrum's law)

Outside
: Every shell script that cuts up the output of another command; monitoring that reads log lines. Hyrum's law says what follows: with enough users, every observable behaviour of a system is depended on by somebody. Projects that noticed give their tools a structured answer beside the human one - FreeBSD's libxo, systemd's JSON output, bootc's warning never to parse its human-readable form.

World sources
: hyrums-law, wikipedia-unix-philosophy, wiktionary-stringly-typed, libxo-intro, bootc-status-gov

Lacks
: q-ask


<a id="fact-kept-as-copies"></a>
### One fact kept as several copies

What
: A version, pin, list, patch or sentence lives in more than one place with nothing deriving one from the other, so one moves and the others go stale.

Kind
: root

Noted
: 2026-12-02

Explained
: This was our most frequent trouble. Two tests had the exact version of one of our tools written into them, so the program whose job is to move that tool to its next version could not pass them. A list we had made that very day to stop people copying details already held a stale version number within hours. A build script carried its own copy of a list of parts, missed two of them, and that cost a full test run on the phone. In none of these cases was the fact in doubt - only which of its copies to believe.

World
: The same piece of information is written down in more than one place: a version number in a build file, a test and a README; an address in two configuration files; a list kept by two teams. Nothing connects the copies, so the day one changes the others quietly become wrong, and from then on nobody can say which is true. It keeps happening because copying is the fastest thing to do in the moment and costs nothing until later.

Also called
: a duplicated source of truth; breaking 'don't repeat yourself' (DRY); no single source of truth; configuration drift

Outside
: The best-known rule of programming exists because of it - Hunt and Thomas: every piece of knowledge must have a single, unambiguous, authoritative representation. Master-data management in companies and the single patient record in health care are whole disciplines built to fight it.

World sources
: wikipedia-dry, wikipedia-single-source-of-truth

Lacks
: q-whose


<a id="place-assumed"></a>
### Where a thing lives is assumed, not declared

What
: A tool or a person assumes a path, a home or a checkout instead of asking the thing that knows where it is.

Kind
: root

Noted
: 2026-12-02

Explained
: Five of our tools each assumed that a project's knowledge base sits in the top folder of its repository; the day one project put it in a subfolder, all five had to change. Nine of thirteen shared working copies of our repositories were out of date and were read as if they were current. One set of patches meant for an outside project lived in three different folders, and the author could not find it.

World
: A program or a person assumes where something is - a folder, a file name, a machine - instead of asking. It works until the thing moves, and then every assumption breaks at once. It keeps happening because the place is obvious on the day the code is written.

Also called
: hard-coded paths; hard coding; 'works on my machine'

Outside
: The standard description of hard coding lists exactly this as its classic failure: fixed installation paths and folder locations that do not exist on another system.

World sources
: wikipedia-hard-coding

Lacks
: q-where


<a id="state-as-text"></a>
### State kept as free text, where it could be a record or read off

What
: A status, a go, an expectation or a result is typed by hand into prose or a script, instead of being a typed record or read from what happened.

Kind
: root

Noted
: 2026-12-02

Explained
: An approval from the project's author to run a risky step was kept as a sentence in a note; when someone re-saved the note, the approval vanished and a planned session at the phone was lost. A coordinator reported a job as done when it had only been started. A review counted over two thousand branches where there were sixty-eight, because it typed a number instead of reading one. A test run picked up an old build because 'the current build' was a file lying in a folder, not a recorded fact.

World
: What state something is in - approved or not, finished or not, which build is the current one - is written by a person into free text: a note, a comment, a status message. It is true when written and silently false soon after, and no program can check it. It keeps happening because a sentence is quicker to write than a form.

Also called
: status kept in comments; hand-maintained state; the snowflake server

Outside
: Martin Fowler's snowflake server: a machine changed by hand until nobody can reproduce it or say what state it is in. The answer found there - describe the state as checked, versioned data and let tools apply it - is what a whole generation of infrastructure tools was built for.

World sources
: fowler-snowflake-server

Lacks
: q-until


<a id="once-per-variant"></a>
### Written once per variant

What
: A service, package or step is written for one init system, package format or device, with no neutral form the variants derive from.

Kind
: root

Noted
: 2026-12-02

Explained
: A small service that keeps the phone awake during tests existed only in the form one service manager (systemd) understands. Our phone image used the other (OpenRC), so two test runs failed for that reason alone. Three of our packages existed only in the format of one Linux distribution on the day we decided to support a second.

World
: The same thing has to be written again for every kind of system it must fit: a service once for each service manager, a package once for each package format, an editor feature once for each language. The work grows as kinds times things, and the copies drift apart. It keeps happening because each ecosystem defines its own format and nobody owns the space between them.

Also called
: the M-times-N problem; per-platform duplication

Outside
: Code editors had it with programming languages - every editor needed its own support for every language - until the Language Server Protocol let one server per language serve every editor. Linux distributions still have it with background services: Alpine and Nura (formerly postmarketOS) hand-write two files per service, one for each service manager, and Debian requires one form and merely allows the other.

World sources
: langserver-org, pmaports-systemd-services, debian-policy-9-3

Lacks
: q-whence


<a id="limits-nobody-owns"></a>
### Limits and lifetimes nobody owns

What
: RAM disk, tokens, leftovers of ended runs, idle waits: a resource or a lifetime with no owner that ends or frees it. A second nature, not a matter of types.

Kind
: root

Noted
: 2026-12-02

Explained
: Finished build jobs left their output behind until the machine's in-memory disk was completely full and new work failed. Ninety-one gigabytes of old build output sit in a folder nothing ever empties. Our work lanes stood idle about a third of the time, waiting for a timer that fires once an hour. A typed, connected system would show each of these as a thing with an owner and an age; it would not, by itself, clean any of them up.

World
: Something limited - memory, disk space, a lock, people's attention - is taken and never given back, because nothing is responsible for ending what was started. Each case is small; together they fill the disk or stall the work. It keeps happening because starting a thing is somebody's job and cleaning up after it is nobody's. At first sight this is not about how knowledge is kept - yet it, too, is a question the thing could not answer: who ends you?

Also called
: resource leaks; orphaned processes and files; things with no owner and no end

Outside
: Memory and file-handle leaks in long-running programs are the textbook case: harmless under light load, fatal under heavy load.

World sources
: wikipedia-resource-leak

Lacks
: q-until


<a id="nearest-instruction-wins"></a>
### The nearer instruction wins

What
: What an agent imitates is what is nearest - the existing files, a retired route in an item, a stored prompt - not the rule; a model no nearer than grep is routed around.

Kind
: root

Noted
: 2026-12-02

Explained
: We have a rule that logic belongs in real programs, not in shell scripts. One repository still holds some two hundred shell scripts, so every new piece of work copied their style, rule or no rule. A note mentioned an old way of starting jobs; for fifteen hours sessions kept following it after it had stopped working. This is why the cure above cannot only be correct - asking the tool has to be easier than copying the script next door.

World
: People, and now AI agents, do what the nearest example does, not what the rule says. If a code base is full of the old way, the old way gets copied, however clearly the new way is written down somewhere else. It keeps happening because imitating is cheap and looking up the rule is not. At first sight a different kind of trouble - yet it is the question why are you here, left unanswered. And it explains why a well-designed answer is not enough unless it is also the easiest thing to reach.

Also called
: cargo cult programming; copy-and-paste programming; conventions that live only in examples

Outside
: Cargo cult programming - reproducing code from one place in another without understanding its purpose - is the long-known human form of it. With AI agents writing code it becomes sharper: an agent imitates what it sees most.

World sources
: wikipedia-cargo-cult-programming

Lacks
: q-why


<a id="one-owner-per-fact"></a>
### One owner per fact

What
: Every fact has exactly one place that holds it and answers for it; everywhere else it is asked for or derived, never written again. One whole does not mean one store.

Kind
: property

Noted
: 2026-12-02

World
: Every fact is written down in exactly one place, by whoever is responsible for it. Everyone else looks it up there.

Also called
: a single source of truth

World sources
: wikipedia-single-source-of-truth, wikipedia-dry


<a id="asking-nearer-than-deriving"></a>
### Asking is nearer than re-deriving

What
: The owner's answer is the easiest thing to reach and to imitate - one command, typed output - so that nobody greps its files. A model that is harder to ask than to parse is routed around.

Kind
: property

Noted
: 2026-12-02

World
: Asking the part that knows must be easier than guessing from its files. If guessing is easier, people will guess.

Also called
: make the right thing the easy thing

World sources
: hyrums-law


<a id="reference-by-identity"></a>
### Owners refer to each other by identity

What
: A fact in one owner points at a fact in another through a checked reference - an id that must exist there, or a fingerprint of the thing - not through a name, a path or a version typed as text.

Kind
: property

Noted
: 2026-12-02

World
: One part points at another part's fact the way a row in a database points at another row: by a key that has to exist. A broken link is refused at once instead of being discovered months later.

Also called
: foreign keys; referential integrity


<a id="text-is-a-rendering"></a>
### Text is a rendering

What
: Unit files, images, pages, patches and command output are produced from the typed whole, from the same code path as its data form; nothing reads them back to learn what the system is.

Kind
: property

Noted
: 2026-12-02

World
: What people read - a configuration file, a report, the output of a command - is printed from the knowledge. It is never the place the knowledge lives, and nothing reads it back to find out what is true.

Also called
: generated, not hand-edited; structured output

World sources
: libxo-intro


<a id="programs-are-views"></a>
### Programs are views

What
: A test, a report, a check, a build step is a question asked of the whole and kept true as it changes - the author's 'different views, different states, and functions that relate in the same one'.

Kind
: property

Noted
: 2026-12-02

World
: A test, a report or a dashboard is a question put to the system's knowledge, and its answer stays true when the knowledge changes.

Also called
: views, as in a database; derived data


<a id="whole-known-before-it-runs"></a>
### The whole is known before it runs

What
: What is in the system - parts, services, who reads what, what was proven - is declared and checked in one place before anything boots, so that a gap is refused at composition, not found on the device.

Kind
: property

Noted
: 2026-12-02

World
: What the system consists of is written down and checked before it starts, so a mistake is refused at the desk instead of being found in the field.

Also called
: declarative configuration; infrastructure as code; parse, don't validate

World sources
: parse-dont-validate, fowler-snowflake-server


<a id="pays-on-day-one"></a>
### Each step pays on day one

What
: Every step toward one must leave its first user better off at once, alone - rhizome's bar. No step asks everything to move first.

Kind
: property

Noted
: 2026-12-02

World
: Each step has to make somebody's work easier on the day it lands, without anything else having to change first. The grand attempts that skipped this are the ones that died.

Also called
: incremental adoption

World sources
: winfs-update-to-update, nepomuk-4-13-list


<a id="identity-by-content"></a>
### Identity by content

What
: A thing is named by a hash of what it is and what it rests on; names are labels. Unison definitions, the Nix and Guix stores, git objects, IPLD, Prolly trees, ostree, rhizome's fingerprint.

Kind
: mechanism

Noted
: 2026-12-02


<a id="schema-over-what-exists"></a>
### A schema laid over what already exists

What
: The data stays where it is; a declared schema checks it. dt-schema over devicetree, YAML netlink specs, BTF, Android VINTF, apk v3's ADB, Nura's deviceinfo_schema.toml, recutils, tad's tables.toml.

Kind
: mechanism

Noted
: 2026-12-02


<a id="typed-interface-askable"></a>
### A typed interface that can be introspected

What
: Programs talk through declared, discoverable interfaces: systemd varlink (io.systemd.*), Fuchsia FIDL, WIT and the component model, Cap'n Proto, Midori's async interfaces, Limbo channels, Nushell's plugin protocol.

Kind
: mechanism

Noted
: 2026-12-02


<a id="facts-as-tables"></a>
### System state as facts you can ask

What
: The running or composed system as tables or facts with a query language: osquery, Barrelfish's System Knowledge Base, DBOS's claim, Talos resources, Datomic's datoms, ROSI.

Kind
: mechanism

Noted
: 2026-12-02


<a id="adapters-not-import"></a>
### Adapters, not import

What
: One question spans sources that stay where they are, each behind a small adapter: Trustfall's four-method Adapter, osquery extensions, Steampipe, Glean indexers. The federation that lets each fact keep one owner.

Kind
: mechanism

Noted
: 2026-12-02


<a id="views-kept-true"></a>
### Views kept true

What
: The system tracks what an answer read and recomputes only that when facts change: salsa's red-green in rust-analyzer, differential dataflow, DBSP/Feldera, Talos controllers.

Kind
: mechanism

Noted
: 2026-12-02


<a id="translate-on-read"></a>
### Translation on read

What
: Old and new shapes of data live together and are converted when read, not migrated in one stroke: Cambria's lenses, Unison's update and upgrade, Baseline's operation-based evolution.

Kind
: mechanism

Noted
: 2026-12-02


<a id="same-path-text-and-data"></a>
### One code path for text and data

What
: A tool's human output and its typed output come from the same emit calls, so they cannot disagree: FreeBSD's libxo, bootc status ('never parse the human form'), systemd's --json verbs.

Kind
: mechanism

Noted
: 2026-12-02


<a id="provided-and-required"></a>
### Provided and required, paired and checked

What
: Each part says what it provides and what it needs, and the pairing is checked before running: Android VINTF manifest and matrix, Guix service extensions, Fuchsia use/offer/expose, Genode session routing, Hubris app.toml.

Kind
: mechanism

Noted
: 2026-12-02


<a id="substrate-first"></a>
### The general substrate first

What
: WinFS, NEPOMUK, OpenDoc, Eve and Subtext each asked every program and user onto one new general substrate before any one of them was better off, and each fell with its patron or its performance bar. Rhizome named the same risk.

Kind
: risk

Noted
: 2026-12-02


<a id="own-kernel-cost"></a>
### A kernel of one's own

What
: Every component or language OS (Genode, seL4, Fuchsia, Redox, Theseus, Hubris) needs its own drivers per SoC; none was found on a Qualcomm phone, and only Genode reached telephony on any phone (PinePhone), by reusing Linux drivers.

Kind
: risk

Noted
: 2026-12-02


<a id="typed-inside-strings-at-the-edge"></a>
### Typed inside, strings at the edge

What
: Every system read is typed within its own boundary and falls back to strings where it meets another: Nix's bash builders and activation script, systemd Exec lines, deviceinfo sourced by shell, 9P's bytes. The join between owners is absent everywhere - it is the piece nobody has.

Kind
: risk

Noted
: 2026-12-02


<a id="schema-change-of-live-data"></a>
### Changing the shape of living data

What
: Typed, long-lived state must change shape without a stop-the-world migration; local-first research calls it open, and tad's checked rows in git have no answer yet beyond editing every row.

Kind
: risk

Noted
: 2026-12-02


<a id="thing-at-rest"></a>
### A thing at rest

What
: One of the seven kinds of thing. idealkb owns the list and its wording: the row of this id in kinds. This notion holds what the research says around it.

Kind
: nature

Noted
: 2026-12-02

World
: Something that sits somewhere and stays as it is until something changes it: a document, a photo, an installed program, a saved setting.

Also called
: an entity (provenance); an artifact; a resource

World sources
: w3c-prov-dm


<a id="thing-that-runs"></a>
### A thing that runs

What
: One of the seven kinds of thing. idealkb owns the list and its wording: the row of this id in kinds. This notion holds what the research says around it.

Kind
: nature

Noted
: 2026-12-02

World
: Something that is going on: a program that is running, a download in progress, a backup job, a login session. It starts, does things to other things, and ends.

Also called
: an activity (provenance); a process; a job

World sources
: w3c-prov-dm


<a id="thing-that-arrives"></a>
### A thing that arrives

What
: One of the seven kinds of thing. idealkb owns the list and its wording: the row of this id in kinds. This notion holds what the research says around it.

Kind
: nature

Noted
: 2026-12-02

World
: Something that comes in from outside, or goes out, at one moment: a key you press, a message that arrives, the temperature a sensor just read, a tap on a screen.

Also called
: an event; a signal; input and output


<a id="actor"></a>
### Someone who acts

What
: One of the seven kinds of thing. idealkb owns the list and its wording: the row of this id in kinds. This notion holds what the research says around it.

Kind
: nature

Noted
: 2026-12-02

World
: A person, or something acting on a person's behalf: you, the administrator, the company that shipped the program, an automated assistant.

Also called
: an agent (provenance); a principal; a user

World sources
: w3c-prov-dm


<a id="place"></a>
### A place

What
: One of the seven kinds of thing. idealkb owns the list and its wording: the row of this id in kinds. This notion holds what the research says around it.

Kind
: nature

Noted
: 2026-12-02

World
: Somewhere a thing can be: this phone, that disk, a folder, an address on the network.

Also called
: a location; a container; a namespace; an address


<a id="intent"></a>
### A wish written down

What
: One of the seven kinds of thing. idealkb owns the list and its wording: the row of this id in kinds. This notion holds what the research says around it.

Kind
: nature

Noted
: 2026-12-02

World
: A statement of how things ought to be: 'start this at boot', 'keep thirty days of backups', 'this folder is private'. It may or may not be what is actually the case.

Also called
: configuration; a declaration; desired state; policy


<a id="evidence"></a>
### Something observed

What
: One of the seven kinds of thing. idealkb owns the list and its wording: the row of this id in kinds. This notion holds what the research says around it.

Kind
: nature

Noted
: 2026-12-02

World
: A note that something was checked and found to be so: a receipt, a test that passed, a meter reading with its date.

Also called
: an observation; a measurement; telemetry; a log; an attestation

World sources
: opentelemetry-resources


<a id="q-which"></a>
### Which one are you?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: Being able to say 'this one, not that one' - and still mean the same one tomorrow.

Also called
: identity; an id; a key


<a id="q-what"></a>
### What are you?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: Knowing what sort of thing you are looking at, and how to read what it tells you: is that number seconds or bytes?

Also called
: type; schema; format; unit

World sources
: wikipedia-zachman


<a id="q-where"></a>
### Where are you?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: Where to find it.

Also called
: location; address; path

World sources
: wikipedia-zachman

Answer is
: place


<a id="q-whose"></a>
### Who answers for you?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: Whom to ask, and whose word counts when two accounts differ.

Also called
: owner; source of truth; authority; maintainer

World sources
: wikipedia-single-source-of-truth

Answer is
: actor


<a id="q-ask"></a>
### How do I ask you?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: A way to ask that anyone can find, and an answer in a form a person and a program can both read.

Also called
: interface; API; query; introspection

World sources
: hyrums-law


<a id="q-whence"></a>
### Where did you come from?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: What made it, out of what, and who set that going.

Also called
: provenance; lineage; origin; history

World sources
: w3c-prov-dm, w3c-prov-overview

Answer is
: thing-that-runs


<a id="q-why"></a>
### Why are you here?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: What it is for - who wanted it, and what would be missing without it.

Also called
: purpose; rationale; intent; requirement

World sources
: wikipedia-zachman

Answer is
: intent


<a id="q-touch"></a>
### What do you touch, and what touches you?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: What it needs, what it changes, and what would break if it went away.

Also called
: dependencies; relationships; reach; blast radius

World sources
: wikipedia-dmtf-cim

Answer is
: thing-at-rest


<a id="q-until"></a>
### Are you still true, and who ends you?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: Is it still going, still valid, still needed - and whose job is it to clear it away?

Also called
: state; lifetime; freshness; garbage collection

World sources
: wikipedia-resource-leak


<a id="q-may"></a>
### Who may use or change you?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: Who is allowed.

Also called
: permissions; access control; capabilities

Answer is
: actor


<a id="q-proof"></a>
### How do we know?

What
: One of the eleven questions every thing must answer. idealkb owns the list, its wording and order: the row of this id in thing_questions. This notion holds what the research says around it.

Kind
: question

Noted
: 2026-12-02

World
: Has anyone checked - when, how, and on what?

Also called
: evidence; verification; attestation; test result

World sources
: w3c-prov-overview, opentelemetry-resources

Answer is
: evidence


<a id="relations-make-the-thing"></a>
### A thing is where its relations meet

What
: What a thing is cannot be told apart from what it stands in relation to; identity is not a label that comes first.

Kind
: insight

Noted
: 2026-12-02

Explained
: Our first question - which one are you - is not separate from the others. A name is a label people agreed on; what makes a thing this thing is what it is made of and what it rests on. But the opponents are right that relations alone are not enough: two things can stand in the same relations and still be two. Those who handle this best all anchor a thing the same way - in its origin: the record made at its making, the specimen, the registered birth. So: identity is where a thing came from, held fast; names are labels; the rest is relations. Our earlier design, rhizome, had the first half of this for program code - a fingerprint of a thing and everything beneath it.

World
: We speak as if things came first and then happened to be connected. Look closely and it is the other way round: take away everything a thing depends on, borders on and is used for, and nothing is left to point at. A rafter is a rafter only in a building; a hammer is a hammer only among nails, boards and somebody building.


<a id="the-ground-shows-in-the-thing"></a>
### What holds a thing up does not show by itself - and yet it is nowhere else

What
: The relations a thing rests on are not visible in the thing; but they are not behind it either - they show in what it does.

Kind
: insight

Noted
: 2026-12-02

Explained
: Two consequences. Hidden relations are the normal case, so the questions where from, why and what do you touch will never answer themselves - something has to bring them out. And the surest answer is what a thing was seen to do, not what its description claims: which files a program actually opened says more than its manual.

World
: A river's shape does not announce the wolves; a file does not announce the program that wrote it. What holds a thing up is hidden in plain sight. Yet it is not locked away in some inner room: it shows in what the thing does, to anyone who watches long enough. A person is the sum of what they do, not of what they say they intend.


<a id="breakdown-reveals"></a>
### We see the web only where it tears

What
: A tool in smooth use is invisible together with everything it depends on; when it fails, the dependencies come into view.

Kind
: insight

Noted
: 2026-12-02

Explained
: This is why reading back our own troubles was the right way to begin: each one showed a connection that had been carrying weight unseen. It also says what a cure must feel like. A model you have to stop and consult is already a broken tool; asking must be part of the smooth doing, or people and agents will keep working around it.

World
: While a tool works you look through it at the job. The moment it breaks you see the tool - and, behind it, everything it silently depended on. A flat tyre shows you the whole business of roads, spares and garages. Breakdowns are how hidden connections introduce themselves.


<a id="process-before-thing"></a>
### Things are slow processes

What
: Nothing simply is; everything is coming to be, holding for a while and passing; a thing is a process seen at rest.

Kind
: insight

Noted
: 2026-12-02

Explained
: A file is what a program left behind; an installed system is a build that stopped. So when it began, what keeps it and when it ends belong to every thing, as much as its name does. Our 'thing at rest' and 'thing that runs' are one thing seen at two speeds, and a stale thing is one that kept its name after what held it up had gone.

World
: A mountain is a very slow event. Whatever looks fixed is something still happening, or the trace of something that happened. Whatever begins also ends - its end is part of what it is, not an accident that befalls it later.


<a id="enough-of-a-little-is-something-else"></a>
### Enough of a little becomes something else

What
: Change in amount, continued, becomes change in kind, at a point, as a leap; gradualness is only the outside of change.

Kind
: insight

Noted
: 2026-12-02

Explained
: A disk fills quietly for months and then, in one moment, the system no longer works. Ten copied values are a nuisance; ten thousand are a different kind of system. So 'are you still true' needs more than a yes or no: it needs the amounts that are creeping and the points at which they tip.

World
: Water gets warmer and warmer and then, at one point, is no longer water but steam. Grain by grain there is suddenly a heap. Slow change in how much turns, at some point, into a change in what - and the turn is a jump, not a slope.


<a id="causes-loop-and-undoing-is-not-reversing"></a>
### Causes run in circles, and undoing is not doing backwards

What
: Cause and effect act on each other; and removing a cause and restoring it are not mirror images, because the first change alters the ground the second would need.

Kind
: insight

Noted
: 2026-12-02

Explained
: Our picture of where things come from cannot be a tidy family tree; services, settings and data shape each other in circles. And removing something is its own event with its own consequences, not the installation played backwards - anyone who has rolled back an update and found the data already changed has met this.

World
: We like chains: this caused that. In living systems the effect acts back on its cause, and both are better understood as two sides of something third. And what was undone by taking a thing away is not redone by putting it back: in between, the ground itself has changed.


<a id="kind-variant-and-this-one"></a>
### The kind, the variant, and this one

What
: Every thing exists at three levels at once - the universal, its particular forms, the individual - and each is understood only through the other two.

Kind
: insight

Noted
: 2026-12-02

Explained
: This is a third side to our picture, beside the kinds of thing and the questions. A service as such, its form for one service manager, and the copy running on this phone are three levels of one thing. Two of our troubles are level mistakes: writing the service twice is having the variants without the kind; copying a version into a test is stating a fact about this one as if it were about the kind.

World
: There is the song, there is a recording of it, and there is this one playing now. Ask a question about one level and answer it at another, and you get nonsense: 'the song is scratched'. Each level needs the other two to mean anything, and the kind is not just what the instances happen to have in common - it is what produces them.


<a id="the-gap-between-wish-and-what-is"></a>
### The gap between what should be and what is does the work

What
: A purpose realises itself through means and is preserved in its result; the difference between ought and is drives the movement; an ought that is never checked stays an ought for ever.

Kind
: insight

Noted
: 2026-12-02

Explained
: Three of our kinds of thing are exactly this sequence: a wish written down, a thing that runs, a thing at rest. A healthy system is one that keeps comparing wishes with what is observed and acting on the difference. And a wish with no check - a rule in a document, a status in a note - is what several of our troubles were made of.

World
: Somebody wants something; something is used to get it; something results. The result is then the means to the next wish. What keeps the whole moving is the difference between how things should be and how they are. A wish nobody ever compares with reality just stays a wish.


<a id="a-hidden-relation-is-a-claim-until-tested"></a>
### A hidden relation is a claim until it is tested

What
: A connection between things is asserted from pattern, tested by intervening and by comparison, and holds under stated conditions; a measure derived from another adds no evidence of its own.

Kind
: insight

Noted
: 2026-12-02

Explained
: Every connection in our picture should carry how it is known: declared by someone, observed happening, or tested. Most of what we call dependencies are only declared. And our own counts deserve the same suspicion: a number worked out from another number is not a second piece of evidence.

World
: That one thing shapes another is easy to believe and hard to know. It is suggested by things changing together, tested by changing one on purpose and by comparing with a place left alone - and even then it is true here, under these conditions. A striking picture shows that something can happen, not how often or how strongly.


<a id="the-model-is-a-raft"></a>
### The model is a raft

What
: Any scheme of kinds and questions is a convention for getting across, not the thing itself; held too tightly it conceals as much as it shows, and turns whatever it lists - people included - into stock on call.

Kind
: insight

Noted
: 2026-12-02

Explained
: Our seven kinds and eleven questions are such a finger. They must stay easy to change, say 'not known' wherever nothing is known, and never be read back as if they were the system. One more caution belongs here: a machine in which everything can be asked is also a machine in which everything, and everyone, can be inventoried. The whole has no centre that owns it - each part reflects the rest from where it stands - and it should stay that way.

World
: A map is for finding the way; nobody carries it on their head once they have arrived, and nobody mistakes it for the land. Every way of making things visible leaves other things out and tends to forget that it does. A finger pointing at the moon is useful exactly as long as you do not stare at the finger.


<a id="every-thing-answers-for-itself"></a>
### Every thing can answer for itself

What
: Each thing carries, or can be asked for, the answers to the same plain questions about itself: which one, what, where, whose, where from, why, what it touches, whether it still holds, who may change it, how we know.

Kind
: insight

Noted
: 2026-12-02

Explained
: This is the picture of part 2, seen as other fields already live it. The question for us is not whether it can be done - whole industries run on it - but what it costs them and which of their habits carry over to software.

World
: Pick up any object in a well-run trade - a part, a parcel, a blood bag - and it can tell you what it is, where it came from, who vouches for it and until when it is good. Nobody has to remember; nobody has to go and dig. The thing answers for itself.


<a id="answers-are-thrown-away-at-each-handover"></a>
### The answers exist at birth, and are thrown away at each handover

What
: Whoever makes a thing knows what it is made of, why and by whom; that knowledge is lost each time the thing passes on, unless it travels with the thing.

Kind
: insight

Noted
: 2026-12-02

Explained
: This may be the most practical notion of all for us. A compiler knows exactly which sources made a program; an installer knows which package brought a file; a service manager knows why it started a process. Each then hands on the thing and throws the knowledge away. Nothing needs to be discovered later that was not known, for free, at the moment of making.

World
: The person who makes a thing knows everything about it at that moment: what went in, why, who did it. Each time the thing changes hands - maker to shipper, shipper to shop, shop to you - some of that knowledge is left behind, unless it is attached to the thing and travels with it.


<a id="there-is-no-up"></a>
### There is no 'up': every answer is relative to a reference

What
: Where a thing is, which way it faces, how big or how late it is, can only be said against chosen references; the references are a convention that must itself be named.

Kind
: insight

Noted
: 2026-12-02

Explained
: Our question 'where are you' has no absolute answer either: a path means something only on one machine, in one container, at one moment. An answer that does not name its reference - which machine, which root, which version of the map - is the string we set out to get rid of.

World
: Far from any ground there is no up or down, no here. A position means something only against things you agree to steer by; change the references and the same place has a different address. The references are chosen, not given - and whoever answers 'where?' has to say against what.


<a id="what-is-known-has-an-age-and-a-width"></a>
### What is known has an age and a width

What
: Every answer was true as of some moment and to within some margin; it drifts until the next observation, and several weak observations combined give one better answer.

Kind
: insight

Noted
: 2026-12-02

Explained
: Our question 'are you still true' was asked as yes or no. It should come back as: true as of when, how sure, and how fast it goes stale. A cached answer without its age is a guess; two tools that disagree are two sightings to be weighed, not a contradiction to be patched.

World
: Nothing is simply known. It was seen at a certain moment, to a certain exactness, and has been drifting since. Good practice says how old the knowledge is and how wide its margin, and gets a better fix by combining several rough sightings instead of trusting one.


<a id="the-name-is-not-the-thing"></a>
### The name is not the thing

What
: A name is a label attached to a thing by someone, for a while; things have several names, names move, and the tie between them is itself a fact with an owner.

Kind
: insight

Noted
: 2026-12-02

Explained
: Half of our string troubles are names taken for things: a path, a package name, a version, a branch. Our own earlier design already said that names should be labels pointing at things identified some surer way. The fields that handle this best treat the name as an entry of its own, with its own owner and history.

World
: The same thing is called differently by different people, and the same name comes to mean something else over time. A name is a tag somebody tied on. To know what is meant, you need to know who tied it on, and when.


<a id="a-chain-of-bindings"></a>
### Baked is a matter of when, not of what

What
: A thing is fixed in steps: each stage settles something the stage before left open. A compiled program is what is left of a program once part of its input is known. Where the line between 'still open' and 'settled' falls is a choice of design, and it can be moved.

Kind
: insight

Noted
: 2026-12-03


<a id="the-reasons-stay-in-people"></a>
### The reasons stay in people

What
: No stage holds the why - not even the source. The understanding that makes a program changeable lives in those who built it, and what is written down afterwards is a reconstruction.

Kind
: insight

Noted
: 2026-12-03


<a id="each-stage-also-adds"></a>
### Each stage also adds

What
: A later stage holds facts no earlier stage has: what the compiler put in, what the build found on that machine, how this unit came out of the factory. So the result cannot be read from the origin, nor the origin from the result.

Kind
: insight

Noted
: 2026-12-03


<a id="the-shadow-that-rides-along"></a>
### The earlier stage can ride along - as a shadow

What
: What was known before can be carried beside the result: debug information, type tables, maps back to the source, statements of origin. It travels as a second thing, which can be missing, stale or wrong while the first still works.

Kind
: insight

Noted
: 2026-12-03


<a id="unbaking-must-be-prepared"></a>
### Unbaking has to be prepared

What
: A settled thing can be opened again while it runs, but only where the way back was laid in advance: safe points, both versions kept side by side, rules for who moves when.

Kind
: insight

Noted
: 2026-12-03


<a id="it-answers-or-is-described"></a>
### A thing answers for itself, or someone describes it

What
: Some things carry their own description and give it when asked. Others cannot say what they are, so a description is written beside them by someone else - and nothing forces that description to be true.

Kind
: insight

Noted
: 2026-12-03


<a id="a-description-that-is-read-becomes-law"></a>
### A description that is read becomes law

What
: Once another party depends on a description, it can no longer be corrected freely, and those who write it start writing for the reader they know instead of for the truth.

Kind
: insight

Noted
: 2026-12-03


<a id="layers-are-weak-coupling-not-walls"></a>
### Layers are weak coupling, not walls

What
: The parts of a machine are nearly independent in the short run and tied together in the long run. The lines we draw - code and data, hardware and software, one process and another, the machine and what is under it - hold as far as that 'nearly' holds, and no further.

Kind
: insight

Noted
: 2026-12-03


<a id="this-unit-is-not-its-specification"></a>
### This unit is not its specification

What
: Every physical unit has facts of its own that no specification contains - how it came out, what is written into it, where it is flawed - and they change as it ages.

Kind
: insight

Noted
: 2026-12-03


<a id="forgetting-and-looking-cost"></a>
### Forgetting and looking both cost

What
: Two limits are physical: to make a signal independent of its past, something must be given up as heat; and to observe a thing is to touch it. Standardising is forgetting, and no probe is free.

Kind
: insight

Noted
: 2026-12-03


<a id="crius"></a>
### crius: typed live data between running programs

What
: Running programs hand each other real typed in-memory data instead of text; the shell that moves and changes it is itself a Rust program, and text, files and windows are only renders at the end. Live communication, not storage: both sides agree on the type when they connect. A piece of one; succeeds argenv (one Rust declaration that is at once a program's contract and its typed accessor). The author's direction of 2026-12-03/04, for later; his words are in the Top coordinator's transcript, not yet a turn here.

Kind
: property

Noted
: 2026-12-07
