<!-- Generated from data/ by tad. Do not edit by hand. -->

# Plain

### Row 1

About
: one

Aspect
: problem

Says
: Every working computer system is built from parts that are each well made inside - a package manager, a service manager, a build tool, a database - and that talk to each other in plain text: file names, version numbers, lines of output that the next program cuts apart again. Each part knows things precisely; between the parts that knowledge is flattened into strings and rebuilt by guesswork. Most of the daily friction of running software comes from those seams, not from the parts: a script that breaks when some output changes its wording, a version updated in one place and forgotten in three, a setting nobody can trace to its origin. Anyone who has kept a server, a build or a phone alive has met it.


### Row 2

About
: one

Aspect
: idea

Says
: The idea we call one is to treat a machine as what it is: one system. Its facts - what is installed, what runs, what depends on what, what was tested and by whom - are kept as checked, connected data that can simply be asked, the way a program written in a strict language knows its own structure. Programs then become different views of that one body of knowledge. Files become something the system prints, not something it runs on.


### Row 3

About
: one

Aspect
: next

Says
: We do not begin by building a new operating system. We begin at the seams. Make each tool we already have able to answer for what it knows, in a fixed and checked form. Let one tool point at another's facts instead of copying them. And count, round after round, whether the string glue shrinks. Our own project - bringing mainline Linux to phones - is the test bed, and its troubles of the last three weeks are the evidence in this document.


### Row 4

About
: one

Aspect
: plainly

Says
: Imagine a machine that could answer questions about itself as reliably as a well-typed program answers its compiler: what is installed and why, which service needs which file, what was tested on which build, who is responsible for this setting. Nothing on that list is exotic - each answer exists somewhere on every machine today. What is missing is that the answers are connected and can be asked for. One is the name for a system built that way. It has the seven properties below. Each is an old and well-known idea; what is new is wanting all of them at once, across a whole machine.


### Row 5

About
: how-the-pieces-fit

Aspect
: plainly

Says
: We are not the first to want this, and nearly every piece of it already exists somewhere. We read about a hundred systems from their own documentation: operating systems, Linux tooling, databases, programming environments. The finding is simple and a little surprising. Each of them solved the problem inside its own walls, and each falls back to plain text exactly where it meets the next one. The connecting piece - letting one tool rely on another tool's knowledge without copying it or re-reading its files - is missing everywhere. That is the very place where our own troubles sit. The world's gap and ours are the same gap.


### Row 6

About
: how-the-pieces-fit

Aspect
: mechanisms

Says
: Nine ideas come up again and again, invented separately by people who never worked together. They are the building blocks anyone attempting this would reach for.


### Row 7

About
: how-the-pieces-fit

Aspect
: map

Says
: For every system we looked at: what kind of knowledge it keeps in checked form, whether it could run on phones like ours, and whether we would use it, help it, learn from it or pass. Most are there to learn from. A handful are already on our machines and only need to be asked.


### Row 8

About
: how-the-pieces-fit

Aspect
: risks

Says
: Several earlier attempts at the grand version of this idea failed, and they failed alike: they asked everyone to move onto a new foundation before anyone was better off. That, and the cost of writing a whole operating system's hardware support again, are the main things to stay clear of.


### Row 9

About
: our-own-thinking-toward-one

Aspect
: plainly

Says
: Our own tools already do the right thing inside their walls, like everyone else's. One keeps knowledge as checked tables. One knows exactly what goes into a system image. One tracks which of our changes ride on which outside project. One lists which tool knows what. And, like everyone else's, they still talk to each other through names and copied text. So we are a small, honest specimen of the world's problem - which makes us a good place to try the cure. An earlier design of ours, rhizome, already imagined the far end of this road for program code.


### Row 10

About
: 2026-12-02-one-is-the-join-among-owners

Aspect
: plainly

Says
: The decision: do not build a new foundation; connect what exists. Give every tool a way to answer for what it knows, in a fixed and checked form. Let tools point at each other's facts instead of copying them. Treat tests, reports and checks as questions put to that connected knowledge. Keep Linux underneath. Every step has to pay for itself on the day it lands.


### Row 11

About
: 2026-12-02-one-is-the-join-among-owners

Aspect
: not-now

Says
: Just as deliberate is what we leave alone for now. No new operating system kernel: none of the promising ones runs on our phones' chips, and each would need all its hardware support written again. No move to a fully declarative distribution such as NixOS or Guix: neither supports our devices. No single great database for everything: that is exactly how the famous earlier attempts died. And no new programming language, editor or synchronisation machinery until a measured need shows up. Nothing is sent to outside projects without the author's word.


### Row 12

About
: one

Aspect
: open

Says
: What we do not know yet. These questions are where the next round of research starts; some of them need the author's word rather than more reading.


### Row 13

About
: osfact-answers-in-a-declared-shape

Aspect
: plainly

Says
: Teach the tool that composes our system images to answer questions about an image in a fixed form, so that tests ask it instead of picking its files apart. This is the first tool made able to answer for itself.


### Row 14

About
: tad-joins-another-owners-answer

Aspect
: plainly

Says
: Let our database treat another tool's answer as one of its tables, and let a row in one knowledge base point at a row in another. This is the connecting piece itself - the one nobody has.


### Row 15

About
: tools-table-is-the-catalogue-of-owners

Aspect
: plainly

Says
: Turn our list of which tool knows what into something a machine checks: each entry names the question to ask, the check really asks it, and no entry repeats a version number that will go stale.


### Row 16

About
: one-service-declared-once

Aspect
: plainly

Says
: Describe a background service once, and let the tool write out the two forms that the two service managers need - instead of writing both by hand and forgetting one.


### Row 17

About
: one-joins-shrink

Aspect
: plainly

Says
: Count, on a schedule, how much string glue and how many copies each project still has, so that progress is a number and not a feeling.


### Row 18

About
: device-facts-as-rows

Aspect
: plainly

Says
: Later: keep what a phone knows about its own hardware as rows that tools can ask for, instead of facts buried in scripts.


### Row 19

About
: tad-renders-a-document-from-a-query

Aspect
: plainly

Says
: Let the database write a document like this one by itself. Today a small helper command stands between the data and the page.


### Row 20

About
: idealkb-summary-over-a-bases-own-rows

Aspect
: plainly

Says
: Let the knowledge base summarise a topic whose knowledge sits in a project's own tables, not only in the standard ones.


### Row 21

About
: natures-of-things-and-their-questions

Aspect
: plainly

Says
: The troubles above all come from things that could not answer a simple question about themselves. So what should any thing in a computer be able to tell you? Looked at closely, a machine holds only a few basic kinds of thing - seven, by our count - and every one of them, whatever its kind, needs to be able to answer the same short list of questions: which one are you, what are you, where are you, who answers for you, how do I ask, where did you come from, why are you here, what do you touch, are you still true, who may change you, and how do we know. A running program, a file on disk and a key press are very different things. They owe the same answers.


### Row 22

About
: natures-of-things-and-their-questions

Aspect
: kinds

Says
: Seven kinds of thing. Everything we met - in our own troubles and in a hundred other systems - is one of these.


### Row 23

About
: natures-of-things-and-their-questions

Aspect
: questions

Says
: Eleven questions. None is technical; you would ask the same of a parcel left at your door.


### Row 24

About
: natures-of-things-and-their-questions

Aspect
: map

Says
: And this is how they come together: the answer to a question is another thing. Ask a file where it came from, and the answer is a program that ran. Ask that program why it ran, and the answer is a wish somebody wrote down. Ask who answers for the wish, and the answer is a person. Each answer can be asked the same questions in turn. A machine understood this way is one connected body of knowledge, and a program is simply a walk through it.


### Row 25

About
: natures-of-things-and-their-questions

Aspect
: grid

Says
: How well does an ordinary Linux machine answer today? We asked it - seven kinds of thing, eleven questions each. Where things are, it answers well. Where a thing came from, what it is for and what depends on it, almost nobody knows: nothing on the machine records which program wrote a file, why a setting has its value, or which program reads which file. Most of the rest is known in pieces, each piece asked for in a different way.


### Row 26

About
: natures-of-things-and-their-questions

Aspect
: roots

Says
: Read back with this list in hand, each kind of trouble in part 1 is one of the questions left unanswered - including the two we had first set aside as a different kind of trouble. Things nobody cleans up are things that cannot say who ends them; rules that lose to the nearest example are things that do not carry their own reason.


### Row 27

About
: owners-say-which-questions-they-answer

Aspect
: plainly

Says
: Draw the same grid for our own tools: which kinds of thing each one holds, and which of the eleven questions it can answer - so that every gap has a name before it bites.


### Row 28

About
: retrospective-pains-2026-11-10-to-12-02

Aspect
: plainly

Says
: We read back three weeks of our own records and collected every place where work stalled, went wrong or needed a workaround. They are not that many different problems. Sorted by cause they fall into seven kinds, and every one of the seven is known across the software world under a name of its own - none is peculiar to us, though a few single cases are local in their details. Five of the seven are one thing seen from different sides: knowledge that existed but could not be asked for, so somebody copied it or guessed it from text. The other two looked at first like a different kind of trouble - resources nobody is responsible for, and people or agents imitating whatever is nearest; the next part shows where they belong. Each kind is described below first as the world knows it, then as it hit us.


### Row 29

About
: a-wider-view-things-relations-processes

Aspect
: plainly

Says
: Nothing in the last two parts is really about computers. A thing that cannot say where it came from or what depends on it is as familiar in a valley, a company or a family as in a machine. People have thought hard about this for a very long time - about things that are what they are only through other things, about connections that stay hidden until something breaks. So we went to read some of them: a philosopher who built a whole logic out of how notions pass into one another, another who asked what a tool is, and a tradition two and a half thousand years old that says nothing has a being of its own. And one piece of field science, about wolves and rivers. We asked of each a single thing: what does it sharpen, correct or warn of in our picture?


### Row 30

About
: a-wider-view-things-relations-processes

Aspect
: story

Says
: The wolves first, because the story is famous and the truth is better than the story. In the early 1900s wolves were removed from a mountain valley. With no wolves, elk grazed the streamsides bare. Without willows to slow the floods and hold the banks, the streams cut deeper and wider and lost touch with their floodplains: an animal that never touches the water had been holding the river in shape. That part is measured. The part everyone repeats - that bringing the wolves back in 1995 brought the rivers back - is still argued over by the scientists themselves: in some places the willows returned, in many they did not, because meanwhile the beavers had gone, the streams had cut down and the water had sunk out of reach. Two lessons in one valley: the connection that matters can run through four kinds of thing and be invisible in each; and what was undone by taking something away is not redone by putting it back.


### Row 31

About
: a-wider-view-things-relations-processes

Aspect
: map

Says
: Ten things came of the reading. The first four say, from far outside computing, that the picture in part 2 is sound. The next three change it. The last three are cautions.


### Row 32

About
: a-wider-view-things-relations-processes

Aspect
: caution

Says
: What we take from this, to consider: three additions to the picture - every thing has a level (the kind, the variant, this one); every connection says how it is known (declared, observed, tested); and removal is an event of its own, not installation played backwards. And one rule for ourselves: the seven kinds and eleven questions are a raft for crossing, to be changed or left behind when they stop helping. None of this is decided; it is offered.


### Row 33

About
: who-grasps-each-notion-best

Aspect
: plainly

Says
: Nothing in the last two parts is really about computers. A thing that cannot say where it came from, or what depends on it, is as familiar in a hospital, a shipyard or a library as in a machine. So we asked a wider question: who in the world has understood these things best? Not only the philosophers one would first think of - we read them too - but anyone: trades where a mistake kills, sciences that had to measure it, mathematics that proved it, peoples who navigate oceans by it or build it into their grammar. We stated each notion on its own, without its example, went looking for everyone who holds it, and ranked them on three tests: how exactly they hold it, how long it has had to work, and whether it was ever proved or measured.


### Row 34

About
: who-grasps-each-notion-best

Aspect
: map

Says
: The result, notion by notion. The surprise is how rarely the best grasp belongs to a thinker, and how often to somebody whose aircraft must not fall and whose medicine must not poison.


### Row 35

About
: who-grasps-each-notion-best

Aspect
: questions

Says
: We also turned the question on ourselves. Set beside the lists other fields have settled on - what an archive records about a document, what a shipping standard asks of every event, the seven questions lawyers and confessors have asked for two thousand years, Aristotle's ten kinds - our seven kinds of thing and eleven questions have gaps. Others treat a stretch of time and a name as things in their own right; they ask when (and when it was learned), how much, out of what, what is it called, in what condition, who holds it now. And ours has what theirs mostly lack: is it still true and who ends it, who may change it, how do I ask. So the lists in part 2 are a good first draft, not a finished one.


### Row 36

About
: who-grasps-each-notion-best

Aspect
: caution

Says
: Three things to take away. First, none of this is waiting to be invented: aviation, medicine, trade, libraries and the science of measurement have each built one or two of these notions into law and daily habit, and know what it costs - what nobody has done is hold all of them together for one system. Second, the people who do it best all start in the same place: the answers are written down when the thing is made and travel with it; they are never reconstructed afterwards. Third, the notions have honest opponents. A thing is not only its relations - it needs an anchor, and the practices all anchor it in its origin; not everything is relative; and a centre that can read everything is dangerous and sometimes necessary. Nothing here is decided; the additions to the picture are listed among the open questions.


### Row 37

About
: stages-and-machines

Aspect
: plainly

Says
: Everything made passes through stages, and at each one something is settled for good. Bread is flour until it is baked; a building is a drawing until it is poured. A program is the same: while it is being written it has names, types, a shape and people who know why; once built, most of that is gone, and what is left has to be dealt with from outside, on other terms.

That much the author saw. Reading how the world understands it adds four things. First, 'baked' is not one line but a chain: writing, building, joining, packing, installing, starting and running each settle a little more, and where the lines fall is a choice. Second, even the source is already baked - the reasons were never in it. Third, each stage also adds things no earlier stage knew, so the result cannot be read from the origin. Fourth, the earlier stage can be made to ride along, and a settled thing can be opened again - but only where someone prepared for it.

And the machine: most of the lines we draw in it are agreements kept by mechanisms, not walls. A few are truly in matter. Knowing which is which says where a system can be made to answer for itself, and where it can only be watched.


### Row 38

About
: stages-and-machines

Aspect
: kinds

Says
: Two lives, side by side: a program's and a machine's. Read each row as: what this step settles, what it drops, what it adds, and what - if anything - carries the earlier knowledge across.


### Row 39

About
: stages-and-machines

Aspect
: map

Says
: The lines people draw in and around a machine, sorted by what they are made of. 'Convention' does not mean unreal: it means the line holds exactly as far as the mechanism that keeps it describes what is really there.


### Row 40

About
: stages-and-machines

Aspect
: roots

Says
: Several of our own troubles are of this kind, not of the kind 'a fact kept twice'. A health check run in the wrong system, a service written for one way of starting, a run that took an old build file by its name: in each, a thing made at one stage was met at another with nothing that said which stage it belonged to or what it was made from. And our phone work lives on the boundary between a part that can say what it is and one that cannot: every hour spent on a board description is an hour spent writing down what no chip on the board will tell.


### Row 41

About
: stages-and-machines

Aspect
: caution

Says
: What this changes in the direction. 'Every thing answers for itself' needs a second half: an answer is trustworthy when it is in the thing or made from the one origin the thing was made from, and untrustworthy when it is written beside the thing by someone who does not test it. The world's working cases are all of the first kind - a plugged-in device that carries its own identity, type tables shipped inside the kernel, register maps and manuals made from one file, builds named by what went into them. Its failures are all of the second.

So for each fact one wants to ask, the first question is not 'where is it stored' but 'at which stage is it known, and does that stage hand it on'. Where it does not, there are three honest moves: carry it along from where it is known; ask the thing as it now is; or say plainly that it is lost.

And one limit to keep in mind: the reasons were never in any stage. No system will answer 'why' for its parts unless people write it down while they still know.


### Row 42

About
: stages-and-machines

Aspect
: open

Says
: Not read from any source on the day, and so not claimed here: privilege levels, power domains, how reconfigurable chips are loaded, the wear of batteries and the drift of clocks, the speed of signals as a limit, and whether baking can be undone in living cells. The partial-evaluation literature was read only through secondary pages. Per-unit calibration data on our own devices is not sourced at all.


### Row 43

About
: ways-from-one-research

Aspect
: plainly

Says
: The research behind this found that most of our recorded pains have one nature: a fact that exists but is joined to other things by typed strings and copies instead of being asked of whoever owns it. Ten practical findings came out of it. This document carries the six that would have prevented the most pains into the places agents and people learn from - the software canon, the playbook, ideal-agent's practices, skills and cards, and idealkb's generic text - as exact proposed changes, each with the text now beside the text proposed. Nothing is changed until the author approves.


### Row 44

About
: ways-from-one-research

Aspect
: not-now

Says
: Four findings are not carried. F4 (where a thing lives is declared and asked, 5 pains) and F10 (every new thing answers the same eleven questions, 4) shape the design of the next system rather than how anyone writes tomorrow; they go to the design agent directly. F6 (written once, variants as data, 3 pains) belongs to osfact's own design. F9 (the reasons are recorded with the work) prevented no recorded pain and is already practices 1, 19 and 34.


### Row 45

About
: ways-from-one-research

Aspect
: next

Says
: The author approves, changes or rejects each proposal (its status is then recorded). Each approved change is made by the owner of its place, in that place's own repository, with its own record and checks - this research changes none of them. The design agent that redoes rust-ide-one's design then starts with the approved ways, and with one-research's decisions beside them.


### Row 46

About
: 2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one

Aspect
: problem

Says
: Lisp is the family of languages in which a program is written as nested lists - the same lists the program can build, read and change. People who love it point at three gifts: code that can be handled as data, a live conversation with the running program (a REPL), and one small notation for everything. Our own work is written in Rust, a language with strict types and no garbage collector, and the author asked whether one - our probing toward a machine as one typed system of related data - should also have a Lisp: which one, for what, and how it would sit beside Rust. His first lead was Carp, a Lisp that borrows Rust's way of owning memory.


### Row 47

About
: 2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one

Aspect
: idea

Says
: Not yet. Most of what draws us to a Lisp is not the language but the model behind it: asking code what a name means needs the compiler's knowledge, not just the shape of the text; a store of facts with references and queries is a database design (Datomic's), not a syntax; versioning by structure and good ids are questions of how things are stored and named. Those we answer in Rust and in our knowledge base. One gift remains that a Lisp gives best: a live prompt that talks to running programs and their values. That belongs to crius, the shell that will pass typed data between running programs - and if it wants a Lisp, the Lisp should live inside the Rust program (Steel), not beside it with its own runtime, and not across a C boundary (Carp).


### Row 48

About
: 2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one

Aspect
: next

Says
: Nothing is built for a Lisp now. When crius gets its first shell, one measure decides: can its prompt read and change a typed value that arrived live from another program, with no text in between and no second description of the type - once with Steel inside, once with a typed command language written in Rust. Meanwhile: look at Carp, Metacarp and Steel again by mid-2027, and ask whether the join among owners of facts is a Datalog in Rust.


### Row 49

About
: 2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one

Aspect
: caution

Says
: Carp is moving: its self-hosting compiler Metacarp appeared in 2026 and is young and mostly one person's work. Steel is not 1.0 and its use as the Helix editor's plugin system is still a proposal. Pre-Scheme's state is not known. The decision is a 'not yet' with a measure, not a 'never'.


### Row 50

About
: 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius

Aspect
: problem

Says
: Should one - the project to make a machine one typed system of related data - have a Lisp, a language whose programs are themselves data? If so which one, for what, and how would it live beside Rust, which our programs are written in? The author named Carp first, and asked that the answer weigh every Lisp there is, not a handful.


### Row 51

About
: 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius

Aspect
: idea

Says
: Not yet. We read 113 Lisps and sorted them by how they hold memory, because that decides whether a Lisp can share values with a Rust program. Four of the five groups bring a second runtime that would own our data beside Rust's, so they are ruled out; their ideas (immutable values, facts with history, a whole system declared as one value) are taken without them. The fifth group, Lisps with no garbage collector such as Carp, is worth learning from but none is used in production beside Rust. One door stays open: a Lisp living inside a Rust shell, sharing its values - Steel first.


### Row 52

About
: 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius

Aspect
: next

Says
: When crius - the author's planned shell written in Rust - has its first version, a measure decides: the same task done once with Steel embedded and once with a typed command language in Rust, counting glue, copies and schemas written twice. Before that, read the two shells that already fuse a Unix shell with a Lisp (schemesh, scsh). By mid-2027 look again at Steel, Metacarp and the rest.


### Row 53

About
: 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius

Aspect
: caution

Says
: Some of the census was not read on the day (Scopes, Cakelisp, newLISP did not answer), licences left empty were not checked, and a group's ruling stands for the rows not weighed one by one. Steel has no sandbox yet and has not reached 1.0.


### Row 54

About
: 2026-12-07-needs-declared-once-made-true-by-their-owners

Aspect
: problem

Says
: Most of a machine's setup is done by scripts, yet a script cannot say 'I need these programs, this user, this folder' and have that made true: the shell is not at home in the distribution it runs on. The same holds for Rust scripts, whose tools only fetch Rust libraries. Would it make sense to let cargo, Rust's package tool, manage the whole system's packages, and has anyone done it?


### Row 55

About
: 2026-12-07-needs-declared-once-made-true-by-their-owners

Aspect
: idea

Says
: No to cargo as the system's package manager: it would be a second owner of what is installed, unknown to the distribution, and nobody has done it. We read 136 tools and found that the ones that make a script feel at home (Nix, Guix, pkgx) all do it by keeping their own store beside the distribution. Instead, a program of ours says once, in Rust, what it needs, and each need goes to whoever already owns that fact: programs and libraries to the distribution's package manager, users, folders and services to systemd. A check asks those owners what is missing before the program runs.


### Row 56

About
: 2026-12-07-needs-declared-once-made-true-by-their-owners

Aspect
: next

Says
: First, argenv - our Rust library that describes what a program is given - learns to describe what a program needs, with a test that fails until a missing need is reported before the program runs; this is proposed to argenv's owner. Then a proposal that a machine's setup is made of systemd units that check before acting, not scripts. Then a measure of how many of our needs Arch can resolve from a command or library name to one package.


### Row 57

About
: 2026-12-07-needs-declared-once-made-true-by-their-owners

Aspect
: caution

Says
: Naming a need by what it provides (a command, a library) rather than by package name works widely only in Fedora-family distributions; on Arch it is not yet measured. Nix stays for one-off tools, and this decision binds other projects only once their owners accept the proposals.


### Row 58

About
: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

Aspect
: problem

Says
: A machine's setup is spread over many stores - the package database, systemd's units, the kernel's config, files under /etc - and our own knowledge sits in yet other bases. Each speaks its own shape, so seeing them together means writing translators and parsers between them. The author asked what one way of describing a whole OS as data should be, and its stack: one where configs, live state and ikb's records are read together as a graph of references, not through layers of conversion.


### Row 59

About
: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

Aspect
: next

Says
: First, tad learns to point a row at a row of another database and to treat an owner's live answer as a table; a prepared test fails until it does. Then a reference may hold a list, and any row can be read with what it points to, or with what points at it. Then one lab machine's systemd units and users are written as rows and turned into real files by a Rust generator, checked against the files they replace.


### Row 60

About
: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

Aspect
: plainly

Says
: The names the author asked for. Entity-attribute-value facts, or datoms (Datomic's word): each fact is one thing's id, an attribute, and a value. A reference: a value that is another thing's id, so a change to that thing is seen everywhere. Datalog: a language of rules over such facts, where a rule may build on itself (everything that depends on X, through others). Pull: reading a thing with what it refers to nested inside, built when read. Property graph and RDF: two other ways to store the same nodes and edges. All of these are one model; it is a property of the data - stable ids and declared references - and SQL or Datalog is only the spelling of a question over it.


### Row 61

About
: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

Aspect
: not-now

Says
: A Datalog notation for asking questions over tad, compiled to the same SQL, stays open for later; so do graph patterns (DuckPGQ) and Nickel for defaults and merging. None is a second store, and none is needed for the first steps.


### Row 62

About
: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

Aspect
: idea

Says
: Keep what a person decides about a machine as typed rows in tad, the database our knowledge bases already use: each row has an id and points at others by id, which is the graph. Each owner of a part of the system - systemd, pacman, the kernel - gets one small Rust program that writes its native files from those rows. What the machine is doing is read back as rows when asked, never copied: first through osquery, already installed here, which has a table for systemd's units, users, the kernel and mounts; our own Rust reader only where osquery has none. Comparing the two is a query. We read 23 formats and engines; each would have added a second language or runtime. tad needs to grow five small abilities - mainly pointing into another database and reading a live answer as a table - not to be replaced.


### Row 63

About
: 2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd

Aspect
: problem

Says
: Every program on a computer sees the whole machine and takes whatever it finds there: the libraries installed, the files in /etc, the services running. Nothing says what it actually needs from whom, so you cannot hand it a fake to test it, hold one library at an old version for it alone, or change what it uses while it runs. The author asked: could every program run in its own box that looks like an ordinary Linux system, declare what it takes from other programs, and be fed the real thing, a fake, a fixed version, or a change while it runs - one way for all software? And has someone built it?


### Row 64

About
: 2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd

Aspect
: idea

Says
: Nobody has built it for any program as it is. Systems that have the whole idea - Google's Fuchsia, Genode, Plan 9, Sandstorm - make every program be rewritten for them. Linux has the boxes (each program's own view of the files, made in milliseconds) but no list of what goes in. Our answer: a program already declares what it needs (decided earlier). Add one row per need saying who answers it - the real one, a fake, a pinned version, another program - and let systemd, which already starts the programs, build each one's view from those rows. Changing the row changes what the program gets; systemd can even slip a file into a program that is running.


### Row 65

About
: 2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd

Aspect
: next

Says
: First, a way to ask what a running program actually sees (no tool answers that today). Then the row that binds each need to its provider. Then systemd building each program's view from those rows and changing it live - proven by a test that swaps a file under a running program and checks it saw the change without restarting. On the phone, first read whether its kernel has the pieces.


### Row 66

About
: 2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd

Aspect
: plainly

Says
: A container per program, but made by the system's own service manager from a list of what each program needs and who gives it - not a new container system.


### Row 67

About
: 2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd

Aspect
: not-now

Says
: No virtual machine per program (too much memory, and the phone cannot run them); no Snap, Flatpak or Nix as the way to wrap everything (each brings a second package store); no rewriting programs for a new OS.


### Row 68

About
: 2026-12-07-a-surface-is-declared-doors-transport-a-binding

Aspect
: problem

Says
: A running program takes and gives in dozens of ways: its arguments and environment, files, pipes, sockets, shared memory, signals, buses. Each has its own rules, and almost none says what its bytes mean - on the author's machine 3,635 shared memory mappings and 730 pipes are open, and nothing can be asked what is in them. The author asks whether all of it is one thing - a piece of memory plus how to read it - and whether reaching another machine should be a part of the OS rather than of every program.


### Row 69

About
: 2026-12-07-a-surface-is-declared-doors-transport-a-binding

Aspect
: plainly

Says
: A program declares what it offers like what it is given: one name, several doors, each saying what it is and what happens when it fails.


### Row 70

About
: 2026-12-07-a-surface-is-declared-doors-transport-a-binding

Aspect
: not-now

Says
: Not now: choosing a network transport (zenoh, varlink over ssh), shared memory that two programs both write, and any memory-centric OS of our own. Each waits on a measure or was ruled out.


### Row 71

About
: 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured

Aspect
: problem

Says
: A program is written as text and runs as bytes; between them a compiler turns it into a dozen other forms. The author's idea: most languages are the same thing said differently - each a front end that lowers into the same shared structures (more and more of them into LLVM) - so the syntax a person sees could be a switchable view, one developer reading a program as Lisp, another as Rust, a third as Haskell, while the program underneath stays one. Is that so, at which layer, and has anyone done it?


### Row 72

About
: 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured

Aspect
: idea

Says
: Partly. Languages do converge: the same loop in Rust and in C became the same LLVM IR, and 18 languages join a shared layer somewhere (or, like Go, keep their own). But that shared layer is below each language's meaning - names, types, ownership, macros and comments are gone there, and nothing turns it back into the program written. The only layer that gives the program back exactly is the top one, a lossless syntax tree. And every system that made syntax a switchable view (Reason over OCaml, Scala's two layouts, Lean's notations, MPS) did it over one semantics; nobody has one structure under Rust-, Haskell- and Lisp-like meaning. So one holds a Rust program at its lossless tree, asks rustc for any lower layer when wanted, and takes syntax as a view only as a skin - another notation for the same Rust.


### Row 73

About
: 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured

Aspect
: next

Says
: First, a measure: a Lisp-like skin printed from rust-analyzer's tree and parsed back, run over our own Rust crates - how many files come back byte for byte, comments included, and what it cannot spell. Its failing test is written. If skins hold, rust-ide-one shows them, and also shows any function at any lower layer by asking rustc. Below syntax, rustc_public is watched until it is published; Cranelift and GCC are run when a toolchain allows.


### Row 74

About
: 2026-12-07-a-surface-is-declared-doors-transport-a-binding

Aspect
: next

Says
: argenv, the crate that already declares a program's arguments and environment, grows a door a program offers, with its kind and its semantics; a test written today fails until it does. Then the command line becomes one rendering of that declaration - beside a typed varlink door and a description an agent reads door by door - so it can no longer drift. Then a program's real open surfaces are read as a table and compared with what it declares; then our own programs' surfaces are counted, and only if some must cross machines is the network plug measured.


### Row 75

About
: 2026-12-07-a-surface-is-declared-doors-transport-a-binding

Aspect
: idea

Says
: Half right, and the half that holds is enough. Underneath, the kernel does move pieces of memory around, and most of that is unlabelled. So a program should say, once in its own code, what it offers and takes - a value, a stream of values, or a reference it lets others call - and also what happens when the other side fails, who may read it and who frees it. On one machine the kernel already hands a sealed piece of memory to another program; nothing new is needed. Reaching another machine is a separate, explicit choice, because a network can fail halfway and memory cannot. And the command line, the surface every program has today, stops being the definition: it becomes one rendering of that declaration, kept because people, scripts and agents use it, never again the only contract.


### Row 76

About
: 2026-12-07-an-idea-is-held-as-typed-rows-realised-by-code-checked

Aspect
: plainly

Says
: An idea is not its words. It is a set of parts - the question it answers, its purpose, the concepts it uses, its claims, the reasons and evidence for them, the options it weighed and the objections, the decision, the procedure that carries it out, the test that shows it holds - and the relations between them. Twenty kinds of part and about thirty kinds of relation recur across philosophy, argument theory, design, linguistics and mathematics, though no tradition claims the list is complete. Prose, a diagram or an interactive view are only ways of showing those parts. This knowledge base already keeps most of them as records, and its pages are printed from them. What it lacks is the link from an idea down to the code that carries it out. Mathematicians working in Lean have built that link: each statement names the code that proves it, and the computer checks the link. The decision is to do the same for Rust: an idea names the code that carries it out, and a check reading the code says whether that code exists and is finished.


### Row 77

About
: 2026-12-07-no-one-offs-on-what-others-can-reach

Aspect
: problem

Says
: Someone does a thing just once - restarts a service by hand, leaves a test running, types a version number into a file, makes a working copy of a repository and walks away - and the effect stays after they have gone. Nobody owns it, nothing says when it ends, nothing records it. Days later someone else pays: a disk fills, a build fails on the stale number, a check waits two hours, the author's own words sit uncommitted for four days. The author's claim: these one-offs are a destructive habit that shoots yourself and others in the foot. Is that right, and what should be done?


### Row 78

About
: 2026-12-07-no-one-offs-on-what-others-can-reach

Aspect
: plainly

Says
: A one-off is an act whose effect outlives it with no owner, no end and no record. A legitimate try is the same act with all three declared when it is made - like a test kernel that falls back by itself, or a feature flag with an expiry date and a named author.


### Row 79

About
: 2026-12-07-no-one-offs-on-what-others-can-reach

Aspect
: not-now

Says
: No ban on one-offs, no hand-kept register of them, no automatic deletion of what was left behind (it may hold the only copy of someone's work), and no expiry timers on things that already have an owner and a mover.


### Row 80

About
: 2026-12-07-no-one-offs-on-what-others-can-reach

Aspect
: idea

Says
: Mostly right, with a sharper edge. Of 27 one-offs counted in our own records, 22 had a measured cost, and of the 22 whose payer is known, 17 were paid for by someone other than the one who made them. Every costly one touched something others can reach. Hundreds of private scratch scripts that died with their session cost nothing. And writing a rule against one-offs did not stop them: they came back after each such rule, and stopped only where a tool refused the act. So the answer is not discipline but tools: whatever a run makes that outlives it names its owner and its end at the moment it is made, by the tool that makes it, and a check counts what names nobody. Private scratch stays free.


### Row 81

About
: 2026-12-07-no-one-offs-on-what-others-can-reach

Aspect
: next

Says
: First, ideal-agent's tools record an owner and an end for each working copy they make, and the daily clean-up reads them back, so a working copy kept for unfinished work is kept for someone named; its failing test is written. Second, the 13 working copies with unfinished changes and one failed timer found left today go to their owners to look at before anything is removed.


### Row 82

About
: 2026-12-07-the-mess-is-the-split-without-a-contract

Aspect
: idea

Says
: Partly. The split is real and needed - nobody can know thirty million lines - and praising ignorance does harm. But in 8 of 13 symptoms the people who go around the system know it well and go around it on purpose, because the seam between a program and the OS has no contract: nothing declares what a program needs, writes or starts, and nothing answers or refuses. Every cure that worked was such a contract made checkable - systemd units ended per-distro init scripts, PEP 668 ended pip breaking the distro. So: keep the division of labour, make each seam declare and answer, and let tastes be options over one declaration, not distributions with contracts of their own.


### Row 83

About
: 2026-12-07-the-mess-is-the-split-without-a-contract

Aspect
: next

Says
: First, make the first symptom a question the machine answers: which copies does the software here carry of what the distro already provides - five Chromiums were found by hand on the author's machine, and no tool names them. Then let a developer ask the same before acting: for each thing my program needs, who here provides it, and what would I duplicate. Then measure the symptoms beyond one machine.


### Row 84

About
: 2026-12-07-the-mess-is-the-split-without-a-contract

Aspect
: not-now

Says
: No distribution of our own, no cross-distro standard, no teaching campaign: one asks the owners that exist and adds only the questions none answers.


### Row 85

About
: 2026-12-07-the-mess-is-the-split-without-a-contract

Aspect
: plainly

Says
: Picture a city where every shop brings its own water pipes, because the city never published where its mains run or what pressure they hold. The fault is not that shopkeepers are not plumbers; it is that the city does not say.


### Row 86

About
: 2026-12-07-the-mess-is-the-split-without-a-contract

Aspect
: problem

Says
: Software on Linux is heavy and tangled: the same library copied into many programs, a second and third package manager beside the system's, installers piped from the web, whole runtimes carried in containers, versions drifting apart, hundreds of distributions. The author's thesis: it all comes from one split in how people think - kernel people do the kernel, language people do languages, and an application developer is allowed, even praised, not to understand the system beneath, and so messes it up. Is that the cause, and what would cure it?


### Row 87

About
: 2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default

Aspect
: next

Says
: First, make the narrowest gate seen: 20 of the phone project's 31 unsent changes wait on one person's word or sign-off. Then make the first symptom a question the machine answers - which copies the software here carries of what the distro provides - and let a developer ask the same before acting. Then measure give-back over time against Debian's 9% of patches forwarded, and the symptoms beyond one machine.


### Row 88

About
: 2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default

Aspect
: problem

Says
: Software on Linux is heavy and tangled: the same library copied into many programs, a second and third package manager beside the system's, installers piped from the web, whole runtimes carried in containers, versions drifting apart, hundreds of distributions. The author's thesis: it comes from one split in how people think - kernel people do the kernel, language people do languages, and an application developer is allowed, even praised, not to understand the system beneath. Sharpened: nobody need write it all, but 'no one can hold it all' is only a sign that nothing holds it in one place - with one shared view of all the knowledge and its relations, anyone could see the others' needs, move across layers, and their work would add to the whole by default. Is that the cause, and does the rhizome remove what stops work flowing back - starting with rhizoid, the present-day tool that carries changes as topics in owned forks?


### Row 89

About
: 2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default

Aspect
: idea

Says
: Mostly yes, with one correction. In 8 of 13 symptoms the people who go around the system know it well; they go around it because the seam between a program and the OS has no contract - nothing declares what a program needs, writes or starts. And the shared view the author asks for is those contracts joined: every seam's owner and promise, askable from one place. That is structural, not a matter of attitude. Inside a commons that shares the view, work does add up by default - in the author's phone project 8 of 11 changes to our own tools landed. Toward other projects rhizoid, the rhizome's present-day moment, removes the waiting - 22 changes are carried and the phone is built from them - but acceptance and review still happen at the owner's gate, and licences and a project's terms stay. The default becomes: every change offered, none forgotten.


### Row 90

About
: 2026-12-07-needs-are-rows-providers-are-asked

Aspect
: problem

Says
: A program needs many things from the computer it runs on: to keep data, to talk to other programs and machines, to read the keyboard, to put text and pictures on a screen, to play sound. Nobody has written these needs down as one list. Each part of the system names its own few, in its own words. And when a developer wants to know what on their own machine already meets a need - lay out a page, say - nothing on the machine can answer; they search the web for hours, and often build their own. On one desktop we counted 14 different things that lay out text and boxes, 9 toolkits for buttons and windows, and 412 copies of 22 common libraries.


### Row 91

About
: 2026-12-07-needs-are-rows-providers-are-asked

Aspect
: next

Says
: First a reader that answers "what here provides this need" from the machine's own declarations, with a test written now that fails until it exists. Then programs name their needs from the same tree, so the machine can tell a developer what they would duplicate before they build. Then the tree is checked by counting every name in the world's lists against it, and our own tools stop reading other programs' printed output where they can ask the program.


### Row 92

About
: 2026-12-07-needs-are-rows-providers-are-asked

Aspect
: idea

Says
: Write the needs down once, as a tree: from "change some state" - what every program does - to the most specific, such as "know the screen's resolution" or "lay out a page", each need under the broader one it is a case of: 76 needs today. Then ask the computer, for each need, which of its parts provide it: not from a list someone keeps by hand, but from what the parts themselves declare. A page like this one is not the data either: it is put together from the records each time it is made, and nothing reads data back from it.


### Row 93

About
: 2026-12-07-a-change-is-told-by-its-owner

Aspect
: problem

Says
: When a program changes something that others depend on - a file, a database record, a piece of shared memory - should everyone affected be told, with who made the change, when and why? Or is it right that today they find out afterwards, behind locks that say nothing? The author also asked whether Rust's borrow checker is that same idea applied inside one program. He said his knowledge here is shallow, so each of his claims was tested and corrected where it was wrong.


### Row 94

About
: 2026-12-07-a-change-is-told-by-its-owner

Aspect
: idea

Says
: Changes are mostly told today: 29 of the 40 mechanisms looked at, from hardware to databases, tell those who subscribe. What gets thrown away is who made the change and why. Who arrives with 13 of the 40, and why with only 6. Why can never be recovered by someone watching from outside; only the one who makes the change can state it. So the answer is an owner: every shared state has one, every change goes through it, and the owner tells the others, including who, when and why. Locks stay, but inside the owner, where they have a name. Rust's borrow checker is not an event model. It is a compile-time proof that makes telling unnecessary inside one program, and it stops at the program's edge.


### Row 95

About
: 2026-12-07-a-change-is-told-by-its-owner

Aspect
: next

Says
: First, a question anyone can ask today: who is acting on this file right now? Who has it open for reading or writing, who has locked it, who is watching it, who has it mapped. The answer comes from records the kernel already keeps, and its test is written and fails today. Then our own knowledge base keeps every change with who, when and why. Then a program's declared doors tell their subscribers of each change. And fanotify is measured as the check that catches writes that went around an owner.


### Row 96

About
: 2026-12-07-sharing-is-chosen-from-a-view-of-all

Aspect
: problem

Says
: When a program changes something others depend on - a file, a database record, a piece of shared memory - should everyone affected be told, with who changed it, when and why, instead of finding out afterwards behind locks that say nothing? And who decides how several programs share one thing: one of them, by claiming it, or all of them together, seen at once? The author also asked whether Rust's borrow checker is that same idea inside one program. He said his knowledge is shallow, so every claim of his was tested and corrected where it was wrong.


### Row 97

About
: 2026-12-07-sharing-is-chosen-from-a-view-of-all

Aspect
: idea

Says
: Changes are mostly told today - 29 of 40 mechanisms tell - but who made a change is lost by most and why by nearly all; only the one who writes can say why. And how programs share a state should not be one program's claim ('it is mine, wait'). See every program acting on it, with what each needs, and choose each one's way: one that needs speed does not wait at all and reads a snapshot, one subscribes and is told each change, one gets a hold window for a set time. Where two must write the same thing, one writes at a time - but chosen, for a term, and the others know when. Everyone follows one protocol, and the system enforces it. That works fully on one machine we control; across a network, known limits apply. The borrow checker is a compile-time proof, not an event model.


### Row 98

About
: 2026-12-07-sharing-is-chosen-from-a-view-of-all

Aspect
: next

Says
: First, see who acts on a state now: who has a file open, locked, watched or mapped - asked of what the kernel already keeps; its test is written and fails today. Then each program declares how it acts on what it needs (reads or writes, how often, how fresh, how long it can wait), so every actor on a state is seen before anything runs. Then each actor's way is chosen from that view and checked against what runs; changes are told by whoever writes them, with who, when and why; and the kernel's watchers catch anything that goes around. Open: whether our own single owners - one owner per fact, one keeper per device - are the workaround the author means.


### Row 99

About
: 2026-12-07-no-event-lisp-the-cpu-first

Aspect
: problem

Says
: The author asked three things. First: is there a Lisp whose way of handling events goes down to the hardware - where a change is told to whoever it affects, not found by checking - and that also shares the compiler's middle layers (the forms a program takes between source and machine code, such as LLVM IR) in a way one can read? Second: if the hardware for that is missing, could it be made - a circuit board ordered from JLCPCB, plugged into a PCIe slot - or does such a card already exist? Third: the same beyond PCs - small ARM and RISC-V boards, chips with an FPGA beside their cores, computers assembled from parts, and perhaps one day a phone.


### Row 100

About
: 2026-12-07-no-event-lisp-the-cpu-first

Aspect
: idea

Says
: No Lisp alive today handles events below its own runtime. Every one we compiled checks for events in its own code - a counter at each function entry, or an instruction in each function - and at the bottom waits on the operating system's loop. Two Lisps reach LLVM IR, jank and Clasp, but their runtime fills it: one addition became 3904 lines. The clearest compilers, SBCL and Racket, show every layer but share none. No plug-in card does useful work. A trip across PCIe costs about a microsecond, while the checks a Lisp Machine did in hardware take two or three instructions on today's CPU. Beyond PCs, one thing is new: on a chip with an FPGA beside its cores, the FPGA can write a change into the memory a core is waiting on in under a tenth of a microsecond, and an ARM core can sleep until that memory is written. Asking the FPGA still costs about half a microsecond. So no Lisp is taken and nothing is built yet: the cores' own event instructions are measured first, then such a chip.


### Row 101

About
: 2026-12-07-no-event-lisp-the-cpu-first

Aspect
: next

Says
: First, measure what the processor already does: one thread writes to a piece of memory, and the processor's own instruction wakes the thread waiting on it. That is MONITORX/MWAITX on this PC, and on an ARM board or phone we hold, WFE. The test is written and fails today. Next, if the author wants a board, a small chip with ARM cores and an FPGA side by side - a PYNQ-Z2, about 129 USD, buildable with open tools - to see whether the FPGA can tell a core of a change by writing into the memory it waits on. A PCIe FPGA board, in a PC or an ARM board, comes only for a named task that crosses once and runs long. A custom JLCPCB board comes only after that board has shown a gain. A phone has no reachable link for an FPGA; there, the core's own WFE is the event hardware. Every board is the author's decision and his purchase.


### Row 102

About
: 2026-12-07-capabilities-are-needs-adapters-asked

Aspect
: problem

Says
: The author asked whether a Rust program can be written like a socket with plugs: a core that runs on any computer, small adapters that use the best a given computer has (wider vector units, cipher instructions, a faster network card), and a slower stand-in where something is missing - chosen per machine, even by the program rewriting itself. He asked where that sits from the hardware up through the kernel and the OS, whether going around the OS gets easier, and whether one such program, composed from other programs per machine and per output, could stand on Linux until it replaced it - and whether anyone did. He then asked what the whole chain from source text to the running CPU is called, and whether a Rust program can work on its own layers with what Rust already has.


### Row 103

About
: 2026-12-07-capabilities-are-needs-adapters-asked

Aspect
: idea

Says
: Yes for the plugs: Rust picks an adapter when compiling, when loading and while running, and on this desktop the right adapter for one sum was 16.8 times faster than the stand-in - while a default build uses 3 of the 28 processor features available. What nobody has is a list of a program's plugs, the providers of each on this machine and the stand-in, that a tool can ask, and a program that says which it chose and why; that is the one thing to add. The processor's features need no going around the OS - nothing stands between a program and them. Devices do, and going around the kernel takes the device from every other program. No one has a program that stands on Linux and later replaces it; everyone who replaced Linux stopped at drivers (5172 here). So Linux stays. The chain has no single name in the world; we call it the lowering chain, each layer with its binding time. A Rust program reaches its tokens, objects, linking, loader and processor with stable tools; the compiler's middle layers only on nightly.


### Row 104

About
: 2026-12-07-capabilities-are-needs-adapters-asked

Aspect
: next

Says
: First, the os-data reader answers which adapters this machine gets for each processor capability, the stand-in always last, and says why (capability-providers-asked, its failing test capability_ports.rs, after providers-of-a-need). Then count how many of our crates ask the processor on their own (cpu-probes-counted), measure whether a build per machine pays beside choosing at run time (per-level-build-measured), and give a-program-composition its name for the chain (lowering-chain-named).


### Row 105

About
: 2026-12-07-a-dialect-is-a-notation-over-rusts-meaning

Aspect
: plainly

Says
: The author's further idea: if Rust could shape itself, any other language could be written as a dialect of it, so that syntax becomes a matter of taste. It holds for notation, not for meaning. A dialect enters where the program is still exactly as written - a reader of its own that turns another notation into Rust, or a macro inside a file - and the Rust compiler then checks it as it checks any Rust. The compiler's middle layers are closed, and a dialect entering there would skip the checks that make Rust what it is. So a Lisp-looking or Haskell-looking Rust is possible; a Rust that collects garbage or evaluates lazily is another language. Racket, the one system that lets dialects change meaning, pays for it at every boundary between them. The test is whether a program comes back byte for byte through the other notation; an existing project, Oxur, is tried first.
