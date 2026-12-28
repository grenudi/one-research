**discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it.**

# Sun Chuánqí's projects beside ours

**The question.** Sun Chuánqí is a designer and researcher at the MIT Media Lab. Their projects are about how a person sees and shapes things together with a computer. How does that meet what we are after: one machine whose facts each have one owner, and programs that are only views over them?

**The verdict.** It does not fit our work, and nothing of it is taken up. These works are made for simple material and for how it looks and feels in the hand; what we hold is far more tangled, and we saw nothing there that carries it. For material as simple as theirs a few plain text files would serve us as well, with less effort. We tried it for real: our overview on Continuous UI helped nobody see or do more than our own page does ([view it](https://grenudi.github.io/one-overview/discarded-archived-fruitless-chuanqisun-tryout/)).

**What comes of it.** Nothing more. The questions that came from it are closed; if one is ever needed, it will come up again from our own work. What follows is what was looked at, as it was written before this verdict.

| Work | Licence | For us | Why |
|---|---|---|---|
| [Continuous UI](https://github.com/chuanqisun/continuous-ui) | MIT | leave | discarded-archived-fruitless-chuanqisun-tryout. The whole and the detail in one picture; ours are separate pictures |
| [Upstream](https://github.com/chuanqisun/upstream) | none given | leave | discarded-archived-fruitless-chuanqisun-tryout. It merges two changes to a row by field; the code cannot be taken, and the board is still kept by hand |
| [Spaceship](https://github.com/chuanqisun/spaceship) | MIT | leave | discarded-archived-fruitless-chuanqisun-tryout. One idea only: check that a wish came true. The rest is about writing stories |
| [Hold That Thought](https://code.chuanqisun.com/master-thesis/) | a text, none given | leave | discarded-archived-fruitless-chuanqisun-tryout. It asks how a person takes hold of an idea, which we have not asked |

## 1. Continuous UI

**What it is.** 26 cards of made-up content on one canvas. A card drawn small shows its title; drawn larger it adds its claim, its numbers, its links, and at last its whole page. The same cards glide between four layouts.

**The same.** The things and their relations are data, and a layout is a function that gives each thing its place (`layouts.ts`). Each link carries a word and a note saying what it means. Our overview's web is built the same way: relations as data, layouts beside each other, the same things gliding between them.

**Further.** Whole and detail are one picture. How much a card says follows from how large it is drawn, in nine steps, so nothing is left behind and the place is never lost. Our web has separate pictures instead: the groups, everything, each group; a thing says only its name, and the rest waits for a hover, a click or its own page.

**Elsewhere.** The content is written beforehand for the show, and nothing keeps it true. Our web reads the rows of their owners and refuses a picture that would be untrue. The nine steps are written for this one kind of card, and in two places (`reveal.ts` and `cards.css`), so there is no general part to take.

## 2. Upstream

**What it is.** A fast client for GitHub Projects. It keeps a copy of the board in a database inside the browser, answers from there at once, works offline, and sends changes back later. GitHub stays the owner of the facts.

**The same.** A view over data kept near, with one owner elsewhere, and the storage behind a seam: the program asks a port and does not know which database answers (`db/port.ts`). On the GitHub side that seam is only proposed; its own audit (docs/10) finds GitHub's shapes leaking through.

**Further.** It keeps, for each item, the last state both sides agreed on. When both sides have changed, it compares field by field against that state: only a field changed on both sides to different values is a conflict, and lists merge by themselves (`domain/merge.ts`, 84 lines). Our bases have no such merge: two branches that change different fields of one row conflict on the whole row.

**Elsewhere.** Status is still set by hand on a board, only faster. A board read off the work itself, which is what we want, is not its aim. Links between items are found by searching the prose for #123, which is one of the pains we name (typed inside, strings at the edge).

**Licence.** None is given, so the code may be read but not taken. The idea of a three-way merge is old and free.

## 3. Spaceship

**What it is.** A model writes a story, and the reader steers it while it runs: hold a phrase, turn a knob from relaxed to strained, go back and let it write on from there.

**The same.** A control is a typed thing (a scale or a choice, with a position and a strength), and becomes words only at the last step, when the prompt is written (`live-completion.ts`). That is our "text is a rendering". Real and simulated models stand behind one seam.

**Further.** It checks whether a wish came true: after a control is set, it reads the text sentence by sentence to see whether the change really happened (`realization-tracker.ts`). Wish and fact are kept apart and both are shown.

**Elsewhere.** It is about writing prose. And the words on its front page promise more than the code does: "attention" is a second model asked to pick phrases, and the "eigenvectors" are a fixed list of nine axes, from which a model picks five (`live-dimension.ts`). Nothing reaches inside the model.

## 4. Hold That Thought

**What it is.** A thesis proposal, and the deepest of the four. Spaceship is one of its finished parts; Continuous UI and Upstream are not named in it. It holds that talking to a model in turns is indirect, that the model gives way too easily, and that it settles on one answer too soon. It proposes handles instead: something a hand can take hold of, bound to a meaning, whose effect is seen at once (within a tenth of a second).

**The same.** It tells three parts apart by who interprets them: the body, code (what is symbolic), a model (what is meaning). The meaning is held as a thing with relations, and text is one way to show it. This is close to our parts of an idea and their relations.

**Further.** It asks a question we have not asked: what are the few general verbs for shaping an idea? Its candidates include steer, blend, bind, pin, branch and merge. And it brings the hand and the body in. We have nothing on how a person takes hold of the whole.

**Elsewhere.** Real tables, pucks and touch. And it is a proposal: the studies that would show an effect are planned for spring 2027, so nothing about its benefit is shown yet.

**A word to watch.** "Handle" here means something one grips. When we say "the core knows no handles" we mean ties to outside services. The two do not contradict each other.

## 5. What those whose parts it touches say

Three were asked, each about one concrete thing. Two answer for their own part; the Racket companion read the web's code but does not own it. They answer from what they know of their own part; nothing here was measured.

**The overview's web** (the Racket companion, on detail that follows size). It fits as long as every box keeps its size: zooming in gives a box more room on the screen, so its one line could appear under its name, and nothing would move, so the checks against untrue pictures still hold. The drawing part would have to write the extra text. It does not fit if a card grows and pushes others aside, because all places are worked out beforehand. Worth a try in the small form only: the name, then its line.

**The knowledge base** (b-ikb-o, on merging by field). It would suit us: git can be given a small program that compares base, ours and theirs for a row, takes a field changed on one side, and stops only where both changed it. Nothing is built. First it should be counted how often two branches really meet on one row, since a landing already starts from the newest main.

**How we work** (b-ia-o, on handles or messages). A handle fits the few values that are set again and again and have a settled meaning: the pace, the order of the queue, whether a lane runs or is held. Today they travel as sentences, each agent keeps its own copy, and copies go stale. As one value all read, it would be changed in one place, together with the words it was set with. Purpose and reasons stay messages, because a knob would lose the why. A bound or an approval should not become a knob. The first to try would be the pace.

Composition (osfact) was not asked: nothing found touches it.

## 6. What it left open, now closed as discarded

- In the overview's web, would a thing's line appearing under its name as one zooms in, with every box staying where it is, help a reader more than opening the thing's own picture? (`detail-by-size`)
- How often do two branches change the same row of a base, and in different fields? Only that count says whether a merge by field is worth building. (`rows-met-by-two`)
- Would the pace serve better as one value every agent reads, kept with the author's words that set it, than as a sentence each agent remembers? (`pace-as-one-value`)
- What are the few general verbs for shaping an idea (join, split, pin, branch, merge ...), and do our relations between the parts of an idea already hold them? (`verbs-for-an-idea`)

<details><summary>What was looked at, what was left out</summary>

Of the 161 repositories on the account 10 were opened, and four more under osmoscraft; three were read closely.

**Read briefly.** react-agent-hooks (MIT): one typed state gives a person their controls and an agent its tools, near our "ask the tool's model". turbo-query and issue-graph (MIT): earlier work on the way to Upstream. osmosnote, tundra (MIT), atlas and cascade, all under osmoscraft: notes as plain text or in a database. semcad and semcad-v2 (computer-aided design for thought), papershop (MIT), computational-design-lab: sketches so far.

**Left out.** Art, music, plotter and camera work, games, templates, forks, coursework, Figma and Microsoft tools: none bears on our questions, judged by name and description only.

**Who.** A designer and researcher at the MIT Media Lab, before that a designer at Microsoft. All of it is programs in the browser, by one person, and most are prototypes. The memorial essay on the links page is not a project and was not weighed.

File by file, with the commits: [what was read](../../research/sun-chuanqi-and-one/2026-12-28/README.md).

</details>

<details><summary>The author's words, and the 6 sources</summary>

*The author, 2026-12-28:* "can we have an agent (potential owner of these projects) who will look at these [wrong link, left out] and communicate with  you, other agents and look at how this synchronizes with everything we were striving towards, and summarise it in a composed research in one-research . this guy also has a page with his other projects [wrong link, left out]"

*The author, 2026-12-28:* "" this guy also has a page with his other projects [wrong link, left out]" its a wrong link, here is right one https://links.chuanqisun.com/"

- [Continuous UI: one spatial canvas from overview to detail](https://github.com/chuanqisun/continuous-ui): discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it. 26 example cards, four layouts worked out by one function, detail by the size a card is drawn at; MIT; code read at ca7d51f and the demo opened 2026-12-28
- [Hold That Thought: A Somatic-Symbolic-Semantic Architecture for Shaping Ideas in Real Time (thesis proposal, MIT)](https://code.chuanqisun.com/master-thesis/): discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it. Why talking in turns is indirect, what a handle is, the three parts and who interprets each; its studies are planned for spring 2027; read 2026-12-28
- [Links: Sun Chuanqi's page of current projects](https://links.chuanqisun.com/): discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it. The three projects of late 2026: Continuous UI, Upstream, Spaceship; read 2026-12-28
- [react-agent-hooks: one typed state, a surface for people and tools for an agent](https://github.com/chuanqisun/react-agent-hooks): discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it. The same typed state gives the person's controls and the agent's tools; MIT; readme read 2026-12-28
- [Spaceship: steering a model's story while it writes](https://github.com/chuanqisun/spaceship): discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it. Nine fixed axes, controls that end as lines of a prompt, a check of what the text really did; MIT; code read at 9db0972 on 2026-12-28
- [Upstream: GitHub Projects mirrored into a database in the browser](https://github.com/chuanqisun/upstream): discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it. The local tables, the merge by field against the last agreed state, the queue of writes to send; no licence file; code read at a684645 and the demo opened 2026-12-28

</details>

