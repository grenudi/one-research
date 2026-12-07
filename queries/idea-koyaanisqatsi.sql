-- Koyaanisqatsi, life out of balance: software's bloat and mess, its symptoms and its cause, as one document for any
-- reader - the question in plain words, the answer, the split drawn, the symptoms each mapped back to the cause its
-- evidence points to, the author's thesis beside the counter-thesis, who saw it and what "one system, preferences as
-- options" costs, what makes a distro speak for itself, the decision with what was rejected, the next steps with
-- their proofs, the author's words and every source - each line made from the rows about question
-- idea-koyaanisqatsi. One row per block, in order:
--   tad q idea-koyaanisqatsi --format json | jq -r '.[].md' > docs/composed/idea-koyaanisqatsi.md
WITH
qid AS (SELECT 'idea-koyaanisqatsi' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
-- Plain words: per aspect, those of the latest decision that has them (an amendment renews the question and answer).
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC, (d.amends IS NOT NULL) DESC) = 1),
-- The three blockers of contributing by default, and what rhizoid does to each today, and the rhizome in the author's vision (rhizome-and-the-three-blockers-2026-12-07).
blockers AS (SELECT * FROM (VALUES
        (1, 'Upstream acceptance', 'eliminates the waiting; moves the acceptance', '22 topics carried in linux-phone-oco''s forks; the phone is built from them, nothing waits. 1 of 34 outside items landed; each carried topic costs at every rebase, lowered by assemble and rerere.', 'none to accept: any snapshot merges with any other on demand', 'android-gki'),
        (2, 'Licences and a project''s terms', 'leaves them, declared', 'Licences decided once per path; the walls met were terms: SourceHut forbids LLM-written content, so sxmo''s list took our 3 patches off; Nura and Gentoo ban AI-made work.', 'none: licence lines do nothing in one shared soup and drop out as dead weight', 'sourcehut-terms'),
        (3, 'The cost of review', 'moves it; today it waits on us', 'Topics are small units reviewed once and carried; 8 of 11 landed where the review is ours. Toward the world it is done twice, and 20 of 31 unsent items wait on the author''s word or sign-off.', 'not said by the author yet', 'rigby-bird-review-2013')
        ) AS b(n, blocker, does, measured, vision, src)),
sy AS (SELECT * FROM symptoms),
roots AS (SELECT * FROM (VALUES
        ('no-contract', 1, 'No contract at the seam', 'nothing declares what crosses between the layers, so each side guesses or goes around'),
        ('incentive', 2, 'It pays to go around', 'the maker saves effort and someone else pays'),
        ('ignorance', 3, 'Ignorance of the ground', 'the maker did not know who owns what beneath'),
        ('necessary', 4, 'A real need', 'the layer does not meet a need people really have')) AS r(root, pos, label, says)),
-- The author's thesis and the counter-thesis, point by point, each side with the source that carries it.
sides AS (SELECT * FROM (VALUES
        (1, 'People who split the work stop knowing the whole: a narrow trade makes a person ignorant.', 'smith-wealth-of-nations-v',
            'Smith, who said it, kept the division and added general education beside it; knowledge is dispersed and coordinated by signals that carry only what each needs.', 'hayek-1945-econlib'),
        (2, 'Systems copy the split of the people who make them.', 'conway-committees-1968',
            'Open projects break the mirror: shared, visible artefacts coordinate people without an organisational tie - the interface does the coordinating.', 'colfer-baldwin-mirroring-2016'),
        (3, 'Abstraction lets each generation forget the layers below until nobody can keep them.', 'blow-collapse-2019',
            'Abstraction as its authors meant it is a contract: a decision hidden behind an exactly specified interface, a level where one is precise, never vague.', 'parnas-criteria-1972'),
        (4, 'Every abstraction leaks; you still need the layer below to fix what leaks.', 'spolsky-leaky',
            'Make the choices clients need part of the contract, rather than make every client learn the inside.', 'kiczales-open-implementation'),
        (5, 'A simple program stands on thirty million lines nobody understands.', 'muratori-thirty-million-lines',
            'His own cure is a contract at a lower layer - a standard hardware interface - not universal knowledge.', 'muratori-thirty-million-lines'),
        (6, 'Where ownership of a seam is diluted, failures follow.', 'nagappan-org-structure-2008',
            'Where a layer had its own specialists, harm fell: build experts cut build upkeep from 27% to 22% of source changes.', 'mcintosh-build-maintenance-2011'),
        (7, 'Developers do not know what they depend on: 69% did not know theirs were vulnerable.', 'kula-dependency-updates-2018',
            'Every cure that worked was a contract made checkable: undeclared dependencies refused (53-65% of Google build failures), semver checked (breaking minor releases 67.7% to 16%), the environment declared owned (PEP 668).', 'seo-google-build-errors-2014')
        ) AS s(n, thesis, thesis_src, counter, counter_src)),
res AS (SELECT *, row_number() OVER (ORDER BY CASE id WHEN 'symptoms-of-the-mess-2026-12-07' THEN 1 WHEN 'the-split-or-the-missing-contract-2026-12-07' THEN 2
                                                      WHEN 'one-system-with-options-and-who-tried-2026-12-07' THEN 3 WHEN 'a-distro-that-speaks-for-itself-2026-12-07' THEN 4
                                                      WHEN 'a-shared-view-across-layers-2026-12-07' THEN 5 WHEN 'linux-phone-oco-as-a-case-2026-12-07' THEN 6 WHEN 'rhizome-and-the-three-blockers-2026-12-07' THEN 7 WHEN 'the-rhizome-reads-the-same-cause-2026-12-07' THEN 8 WHEN 'rhizome-and-licences-2026-12-07' THEN 9 WHEN 'browsers-and-vms-moved-the-cause-up-2026-12-07' THEN 10 WHEN 'a-natural-layer-has-a-transparent-seam-2026-12-07' THEN 11 WHEN 'state-and-action-is-the-floor-2026-12-07' THEN 12 WHEN 'communication-opt-in-and-the-flow-2026-12-07' THEN 13 ELSE 14 END, id) AS pos
        FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM sy WHERE sources IS NOT NULL)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), CASE id WHEN 'the-narrowest-gate-is-seen' THEN 1 WHEN 'bundled-copies-are-a-query' THEN 2 WHEN 'a-review-is-keyed-by-content' THEN 3 WHEN 'forwarding-is-the-default-in-our-forks' THEN 4 WHEN 'what-would-i-duplicate' THEN 5 ELSE 6 END, opened, id) AS pos FROM backlog
           WHERE status IN ('open', 'in-progress') AND (about = (SELECT id FROM qid) OR id IN (SELECT tracked_by FROM d)))

SELECT 0 AS ord, '# Koyaanisqatsi: software out of balance' || chr(10) || chr(10)
    || '*Koyaanisqatsi* is Hopi for "life out of balance", the title of Godfrey Reggio''s 1982 film. Here it names the bloat and mess of software on a Linux machine, and asks where it comes from.' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q idea-koyaanisqatsi`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM sy) || ' symptoms, each with the cause its evidence points to, '
    || (SELECT count(*) FROM cited) || ' sources each read on the day it names, and measures taken on one machine. It joins [what a script needs](needs.md), '
    || '[every program an actor](actors.md), [a program''s surface](a-programs-surface.md), [the OS described as data](os-data.md) and [a program''s composition](a-program-composition.md).*' || chr(10) AS md

-- 1: the split, drawn
UNION ALL SELECT 100, '## 1. The split, drawn' || chr(10) || chr(10)
    || 'Each layer of a Linux machine has its own people. Between two layers runs a seam. What matters is what crosses each seam, and whether anything declares it. Where something does, the people on either side need not know each other''s layer. Where nothing does, each side guesses, or goes around.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    app["the application<br/><i>its developer</i>"]' || chr(10)
    || '    lang["the language stack: compiler, std, cargo, pip, npm<br/><i>language people</i>"]' || chr(10)
    || '    distro["the distribution: packages, units, users, /etc<br/><i>distro maintainers</i>"]' || chr(10)
    || '    kernel["the kernel<br/><i>kernel people</i>"]' || chr(10)
    || '    app -- "what it needs, writes, starts, reads:<br/><b>nothing declared, nothing answers</b>" --- distro' || chr(10)
    || '    app -- "dependencies: declared in Cargo.toml, package.json<br/>(a contract of its own, beside the distro''s)" --- lang' || chr(10)
    || '    lang -- "who owns the environment:<br/>declared only for Python (PEP 668)" --- distro' || chr(10)
    || '    distro -- "system calls, /proc, /sys:<br/><b>we do not break userspace</b>" --- kernel' || chr(10)
    || '    around["the ways around: bundled copies, curl | sh,<br/>containers, Flatpak, one-off scripts"]' || chr(10)
    || '    app -.-> around -.-> kernel' || chr(10)
    || '    classDef none fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    classDef part fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10)
    || '    classDef held fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
    || '    class around none' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the one seam with a contract that holds, kernel to everything above, is the one nobody goes around. The seam between an application and the distribution carries nothing declared. Every way around it, dotted, runs from the application past the distribution.*' || chr(10)

-- 2: the symptoms, each to its cause
UNION ALL SELECT 200, '## 2. The symptoms, each to the cause its evidence points to' || chr(10) || chr(10)
    || 'Each symptom was read on its own: what the people who cause it say, what fixed it where something did, and who pays. The cause was not assumed.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || (SELECT string_agg('    ' || replace(id, '-', '_') || '["' || pos || '. ' || replace(name, '"', '') || '"]', chr(10) ORDER BY pos) FROM sy) || chr(10)
    || string_agg('    r_' || replace(r.root, '-', '_') || '{{"' || r.label || '<br/>' || (SELECT count(*) FROM sy WHERE sy.root = r.root) || ' of ' || (SELECT count(*) FROM sy) || '"}}', chr(10) ORDER BY r.pos) || chr(10)
    || (SELECT string_agg('    ' || replace(id, '-', '_') || ' --> r_' || replace(root, '-', '_'), chr(10) ORDER BY pos) FROM sy) || chr(10)
    || '    classDef nc fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    classDef inc fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10)
    || '    classDef ign fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10)
    || '    classDef nec fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
    || '    class r_no_contract nc' || chr(10) || '    class r_incentive inc' || chr(10) || '    class r_ignorance ign' || chr(10) || '    class r_necessary nec' || chr(10)
    || '```' || chr(10) || chr(10)
    || string_agg('- **' || r.label || '** - ' || r.says || ': ' || coalesce((SELECT string_agg(name, '; ' ORDER BY pos) FROM sy WHERE sy.root = r.root), 'none') || '.', chr(10) ORDER BY r.pos) || chr(10) || chr(10)
    || '| # | Symptom | The evidence | On our machine | Who pays | Cause |' || chr(10) || '|---|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| ' || pos || ' | **' || replace(name, '|', '/') || '** | ' || replace(evidence, '|', '/') || ' | '
        || replace(coalesce(regexp_replace(measured_here, ' - CachyOS lab machine.*$', ''), 'not measured'), '|', '/') || ' | ' || replace(who_pays, '|', '/') || ' | '
        || (SELECT label FROM roots WHERE roots.root = sy.root) || ' |', chr(10) ORDER BY pos) FROM sy) || chr(10) || chr(10)
    || '*Measured on the author''s machine (CachyOS, ' || (SELECT CAST(max(checked_on) AS VARCHAR) FROM sy) || '); the commands and their output are in [measures-cachyos.txt](../../research/idea-koyaanisqatsi/2026-12-07/measures-cachyos.txt). Ask: `tad q symptoms` (`--root R`).*' || chr(10)
    FROM roots r
UNION ALL SELECT 200 + s.pos, '<details><summary>' || s.pos || '. ' || s.name || ' - why ' || lower((SELECT label FROM roots WHERE roots.root = s.root)) || '</summary>' || chr(10) || chr(10)
    || s.explained || chr(10) || chr(10) || '*What it costs:* ' || s.cost || '. *Who pays:* ' || s.who_pays || '.' || chr(10) || chr(10)
    || '*Why this cause:* ' || s.root_why || chr(10) || chr(10)
    || coalesce('*Sources:* ' || (SELECT string_agg('[' || so.title || '](' || so.url || ')', ', ' ORDER BY so.id) FROM sources so, unnest(string_split(s.sources, ',')) AS u(x) WHERE so.id = trim(u.x)) || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || s.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM sy s

-- 3: the cause - the thesis beside the counter-thesis
UNION ALL SELECT 300, '## 3. The cause: the author''s thesis beside the counter-thesis' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    split["the split of responsibilities<br/>kernel · language · distro · application"]' || chr(10)
    || '    split --> a{"is there a contract<br/>at the seam?"}' || chr(10)
    || '    a -- "yes: declared, checked<br/>(kernel ABI, units, PEP 668, Bazel deps)" --> fine["a layer one need not know<br/><i>abstraction that works</i>"]' || chr(10)
    || '    a -- "no: nothing declared,<br/>nothing answers or refuses" --> gap["each side guesses or goes around<br/><i>ignorance of the ground shows here</i>"]' || chr(10)
    || '    gap --> mess["the symptoms"]' || chr(10)
    || '    praise["praising ignorance of the ground<br/>(the author''s point that holds)"] -. "removes those who would notice<br/>the missing contract" .-> gap' || chr(10)
    || '    classDef good fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    class fine good' || chr(10) || '    class gap,mess bad' || chr(10)
    || '```' || chr(10) || chr(10)
    || '| | The thesis: the split makes ignorance | The counter-thesis: the split needs a contract |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || s.n || ' | ' || s.thesis || ' ([' || t.title || '](' || t.url || ')) | ' || s.counter || ' ([' || c.title || '](' || c.url || ')) |', chr(10) ORDER BY s.n) || chr(10) || chr(10)
    || '**Verdict.** Both hold, at different places. The split is real, and it is needed: nobody holds thirty million lines. Praising ignorance of the ground does harm, because it removes the people who would notice what is missing. But the mess comes from the split *without a contract at its seam*. The test: every cure found was a contract made checkable, not a teaching campaign. Even the author''s allies, Muratori, Kay and Wirth, cure by contract or by discipline. What can fairly be asked of a developer is one layer down, well enough to read what leaks, and better still to ask it rather than memorise it.' || chr(10) || chr(10) || '**Amended after the author''s sharpening (section 3a).** The harm is not only a matter of culture. That no one can hold the whole is a sign that nothing holds it in one place, and the contract and the shared view are one thing seen twice: the view is every seam''s contract and owner, joined.' || chr(10)
    FROM sides s JOIN sources t ON t.id = s.thesis_src JOIN sources c ON c.id = s.counter_src

-- 3a: the author's sharpening - a shared view; rhizoid today and the rhizome as his vision against the three blockers
UNION ALL SELECT 350, '## 3a. Sharpened: one shared view; rhizoid today, the rhizome as vision' || chr(10) || chr(10)
    || 'The author answered the counter-thesis. Nobody should have to write it all. But that no one can hold it all is only a sign that nothing holds it in one place. With one shared view of all the knowledge and its relations, anyone sees the others'' needs and responsibilities, moves across layers, and their work adds to the whole by default, not as an opt-in. Asked what stops that (upstream acceptance, licences, the cost of review), he answered: the rhizome''s concept. Then he set the two apart. **Rhizoid** is the git tool that carries changes as topics in owned forks today, a lesser, present-day moment of the rhizome. **The rhizome** is his vision: one shared, mergeable soup of nodes inside ONE, shared over DHT or torrent, a living organism with no labels on it. Rhizoid was measured; the vision is set beside it. His own phone project, linux-phone-oco, is the measured case.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    seams["every seam''s contract and owner<br/>(needs, doors, units, packages, MAINTAINERS)"]' || chr(10)
    || '    view[("one shared view:<br/>the contracts joined,<br/>askable from anywhere")]' || chr(10)
    || '    seams --> view' || chr(10)
    || '    view --> cross["an actor moves across layers<br/>linux-phone-oco: 6 layers, 20 places"]' || chr(10)
    || '    cross --> topic["the change, a topic in an owned fork<br/>22 carried; nothing waits"]' || chr(10)
    || '    topic --> inside["inside the commons: accumulates by default<br/>8 of 11 landed in our tools"]' || chr(10)
    || '    topic --> offered["toward the world: offered by default,<br/>an upstream item with a state and an end"]' || chr(10)
    || '    offered --> gate{{"the owner''s gate:<br/>acceptance, review, terms<br/>1 of 34 landed"}}' || chr(10)
    || '    sign["our own gate: the author''s sign-off<br/>20 of 31 unsent wait here"] -.-> offered' || chr(10)
    || '    classDef good fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    classDef gap fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10)
    || '    class view,inside good' || chr(10) || '    class gate,sign gap' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the shared view is not a dashboard beside the contracts. It is the contracts joined. Inside the commons that shares it, work adds up by default. Toward other projects it is offered by default and accepted at their gate. The narrowest gate measured today is our own.*' || chr(10) || chr(10)
    || '| Blocker | What rhizoid does today | Measured | In the rhizome, the author''s vision | Source |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| **' || b.blocker || '** | ' || b.does || ' | ' || b.measured || ' | *' || b.vision || '* | [' || so.title || '](' || so.url || ') |', chr(10) ORDER BY b.n)
        FROM blockers b JOIN sources so ON so.id = b.src) || chr(10) || chr(10)
    || '*So, today:* rhizoid removes the **waiting**, and makes give-back a tracked default rather than a forgotten one. It **moves** acceptance and review to their own time, at the cost of every rebase. It **leaves** licences and a project''s terms, declared once instead of discovered late. A shared view made work flow back by default only under one owner (Google). Debian, whose whole source is one view, forwarded 9% of its patches. Details: findings 5 to 7 below; the measure is in [linux-phone-oco-upstreaming.txt](../../research/idea-koyaanisqatsi/2026-12-07/linux-phone-oco-upstreaming.txt).' || chr(10)

-- 3b: the rhizome, rhizoid, and licences - now beside the vision
UNION ALL SELECT 360, '## 3b. Rhizoid now, the rhizome as vision, and licences' || chr(10) || chr(10)
    || '**Rhizoid** is the git tool that carries changes as topics in owned forks today. Its own base calls it "resembles a rhizome, simpler". **The rhizome** is what its own texts say: [the author''s gist](https://gist.github.com/grenudi/82dfa243bab78516bee4424096516c94) and [rhizome-oco/rhizome](https://github.com/rhizome-oco/rhizome). It reads the same symptoms counted here: a private browser engine per app, a dependency folder per project, a base image per service. Its cause is that *things are identified by name*, and its cure is to *replace a guess with a calculation*, with identity as a fingerprint of a thing''s structure and everything beneath it. A computed fingerprint is a contract nobody has to write or keep. It also asks whether a program''s needs should be declared, as one decided, or computed from what the program uses. That stays open (`tad q row --id needs-declared-or-computed`).' || chr(10) || chr(10)
    || 'The author''s vision goes further. He calls these lines his speculations: one shared, mergeable soup of nodes, shared over DHT or torrent inside ONE, with no licences, because licence lines would do nothing there and drop out as dead weight. It is set here beside what stands today, not argued away:' || chr(10) || chr(10)
    || '| | Now | The vision (the author''s speculation) |' || chr(10) || '|---|---|---|' || chr(10)
    || '| The default | Under the Berne Convention, code is all-rights-reserved the moment it is written. Without a licence, others may only look. | Nothing to reserve: one shared system, any snapshot merged with any other on demand. |' || chr(10)
    || '| What we carry | **0BSD**: a grant with no conditions that waives nothing, so it holds in every country. It is the vision''s nearest present-day form, and the reason the author chose it. | No licence, no mention of one. |' || chr(10)
    || '| The licence text | Already shrinking. The kernel replaced 11-15 lines of boilerplate per file with one SPDX line (84% of Linux 7.3''s files). Software Heritage and Unison hold a licence as data beside the content. | Gone: a line that does nothing is dropped as dead weight. |' || chr(10)
    || '| What it would take | | The law''s default turned round in 181 Berne states; patents, trademarks and moral rights waived or gone. No country was found moving there. |' || chr(10) || chr(10)
    || '*The line between them:* keep 0BSD while the law makes code all-rights-reserved. Keep it as little text as the law allows: one line per file, or one row per base, never boilerplate carried through files. Put nothing inside the content that would have to be taken out once the law allows it.' || chr(10)

-- 3c: the layers above the OS - browsers, VMs, Electron, containers - and when a layer is natural
UNION ALL SELECT 370, '## 3c. The layers above the OS, and when a layer is natural' || chr(10) || chr(10)
    || 'The author: browsers and virtual machines reinvented the operating system to get around its problems, and kept the same cause. The web now pays the postponed debt in countless frameworks, libraries and packages: the same disease in more layers. He sharpened it into a test. Some layers are natural, cured with a transparent seam. Many are bloat: added to simplify, they work around a fault below instead of curing it there, and the debt comes later, larger.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart BT' || chr(10)
    || '    os["the OS: libraries named not identified,<br/>no contract for what a program needs"]' || chr(10)
    || '    jvm["JVM / CLR<br/>contract below: bytecode, strong names"]' || chr(10)
    || '    cont["containers<br/>contract below: the syscall ABI"]' || chr(10)
    || '    web["the web platform<br/>contract: HTML, DOM, ECMAScript;<br/>support existing content; Interop 97%"]' || chr(10)
    || '    el["Electron<br/>contract below: Chromium"]' || chr(10)
    || '    cp[["classpath: JAR hell, shading,<br/>log4shell (65% copied classes)"]]' || chr(10)
    || '    img[["the image: the userland frozen, opaque"]]' || chr(10)
    || '    npm[["npm: 4.33 million packages, no stdlib,<br/>44% of breaks in minor or patch"]]' || chr(10)
    || '    rt[["one Chromium per app<br/>(6 Chromium engines on our machine)"]]' || chr(10)
    || '    os --> jvm --> cp' || chr(10) || '    os --> cont --> img' || chr(10) || '    os --> web --> npm' || chr(10) || '    web --> el --> rt' || chr(10)
    || '    classDef held fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    classDef open fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    class jvm,cont,web,el held' || chr(10) || '    class cp,img,npm,rt open' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: every layer made a contract at the seam below it (green) and left its own new seam open (red). The disease moved up one layer; it did not pass through unchanged. The one symptom in every red box is the bundled copy with no identity.*' || chr(10) || chr(10)
    || '**The four checks.** A layer is *natural* when its seam passes all four. It is *bloat* when it fails the last, however much it simplifies:' || chr(10) || chr(10)
    || '1. **Print**: its form can be shown as it is.' || chr(10) || '2. **Ask**: it answers in a declared shape, not by parsing text.' || chr(10)
    || '3. **Step**: one can go down to the layer below and back.' || chr(10) || '4. **Add, not hide**: it adds a contract at its seam and keeps the one below reachable. A layer that works around a fault below leaves the fault there and hides it.' || chr(10) || chr(10)
    || '| Layer | Print | Ask | Step | Add, not hide | Verdict |' || chr(10) || '|---|---|---|---|---|---|' || chr(10)
    || '| rustc MIR, LLVM IR ([a program''s composition](a-program-composition.md)) | `-Z unpretty=mir`, `--emit=llvm-ir` | rustc_public, LLVM''s API | spans, debug info | a typed IR with its reference | natural |' || chr(10)
    || '| ELF and ld.so | readelf, objdump | `LD_DEBUG` | gdb | the psABI | natural |' || chr(10)
    || '| JVM bytecode / CLR strong names | javap, ildasm | reflection | jdb, debuggers | the JVM spec; identity by version | natural |' || chr(10)
    || '| the web platform | devtools | the DOM | devtools, source maps | the standards, back-compat, Interop | natural |' || chr(10)
    || '| the classpath, until 2017 | yes | no | partly | no: copies and shading hide which log4j | bloat, cured late by the module system |' || chr(10)
    || '| npm''s package layer | the lockfile | partly (`npm ls`) | partly | no: semver unchecked, duplicates, no stdlib | bloat |' || chr(10)
    || '| polyfills | yes | no | yes | yes while the platform lagged; no once it closed (67% of pages still ship legacy JS) | natural, then bloat |' || chr(10)
    || '| Electron | the app archive | no | partly | no: one runtime per app hides which Chromium and its fixes | bloat |' || chr(10)
    || '| a container image | layer tarballs | partly | partly | no: freezes the userland''s drift instead of curing it | bloat at the image, natural at the syscall seam |' || chr(10)
    || '| WebAssembly components (WIT, WASI 0.2) | yes | typed interfaces | yes | a contract at its own seam from the start | natural by design; not yet measured at scale |' || chr(10) || chr(10)
    || '*The world agrees on the line.* Spolsky: abstractions save working time, not learning time. Kiczales: the choices clients need belong in the contract. Gabriel''s "worse is better": the layer that works around spreads first and pays later. Wirth: no cost signal. The end-to-end argument: a function belongs where the knowledge to cure it is. Muratori: hidden cost is paid unseen.' || chr(10) || chr(10)
    || '*Cleaning up later costs more, measured.* In the world: the kernel''s licence boilerplate took reviewed batches from 2017, and 1,059 files still hold it. Java''s classpath waited 22 years for a module system. Android''s out-of-tree half waited for GKI. Log4shell sent everyone hunting copies nobody had listed. In our own records, the one-offs research (`tad q one-offs`, [there is no one-offs](there-is-no-one-offs.md)): a setting left by hand cost 54 failed release runs, a watcher was restarted by hand nine times in a day, nine of thirteen clones were left off main.' || chr(10) || chr(10)
    || '*For one itself:* every layer one proposes (tad rows, the owner crates, argenv''s doors, the actor view, the os-data reader) must pass the four checks before it is built (`the-four-checks-on-ones-layers`). Measured on this machine: [measures-web-layer.txt](../../research/idea-koyaanisqatsi/2026-12-07/measures-web-layer.txt).' || chr(10)

-- 3d: the floor (state and action), the cause in two halves, and the author's pictured flow against what exists
UNION ALL SELECT 380, '## 3d. The floor, sending by default, and the flow' || chr(10) || chr(10)
    || '**The floor.** The author: all computing comes down to state and action. An action alters state, and state holds the next action, as in Turing''s first machine. That holds as one of two equivalent floors. Turing''s machine, Hewitt''s actors (a message is an action, and the reply holds the next behaviour), Lamport''s state machines and TLA+, and Gurevich''s proof that every sequential algorithm is an abstract state machine stand on it. Church''s lambda calculus, reduction with no state, computes the same, and each floor describes the other. One takes state and action because it fits a typed system of related data: the rows are state, programs are actions over them, and each layer of [a program''s composition](a-program-composition.md) is a state machine refining the one above, down to the CPU''s own. In the idea layer, *procedure* is the action, and it is held nowhere as a row yet.' || chr(10) || chr(10)
    || '**The cause, in two halves of one.** The author: the miscommunication comes from communication being opt-in instead of the default with an opt-out. Defaults do decide what is *sent*: 82% consent under opt-out against 42% under opt-in (Johnson and Goldstein). Debian makes "Forwarded" optional, and 9% of its 72,279 patches are marked forwarded. Go''s module mirror shares every public fetch by default, and that held. But defaults do not decide what *lands*: donations rose far less than consent. A send-by-default with no gate on the receiving side swamps or poisons it, as the SKS keyservers (2019) and Hacktoberfest''s spam (2020) showed. So: *the seam has no contract, and crossing it is opt-in.* Sending is made the default where receiving is cheap. The gate stays where the receiver''s attention is.' || chr(10) || chr(10)
    || '**The author''s picture of the cure** (his picture, as before), drawn against what exists:' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    n["1. navigate needs as states,<br/>see a gap"]' || chr(10)
    || '    s["2. search others for a similar need"]' || chr(10)
    || '    g["3. that need''s graph,<br/>idea down to bytes"]' || chr(10)
    || '    r["4. review: who uses it,<br/>their signatures"]' || chr(10)
    || '    a["5. absorb it, tweak it"]' || chr(10)
    || '    b["6. serve back the original''s scope"]' || chr(10)
    || '    br["7. what differs: a branch on the shared base,<br/>servable in turn"]' || chr(10)
    || '    n --> s --> g --> r --> a --> b' || chr(10) || '    a --> br' || chr(10)
    || '    trust{{"trust keyed by content:<br/>this hash, reviewed by this key"}}' || chr(10)
    || '    g -.- trust -.- r' || chr(10) || '    trust -.- br' || chr(10)
    || '    classDef apart fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10) || '    classDef none fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    classDef joined fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    classDef gap fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10)
    || '    class n,g none' || chr(10) || '    class s,r,b apart' || chr(10) || '    class a,br joined' || chr(10) || '    class trust gap' || chr(10)
    || '```' || chr(10) || chr(10)
    || '| Step | What exists | Missing |' || chr(10) || '|---|---|---|' || chr(10)
    || '| 1. needs as states, a gap | Nix closures, `nix why-depends`; one''s needs declared once and `what-would-i-duplicate` | a typed view of *needs*, not packages |' || chr(10)
    || '| 2. search for a similar need | by name (crates.io), by text (Sourcegraph), by hash (Software Heritage), by type in one language (Hoogle, Unison''s find) | search by declared need across ecosystems |' || chr(10)
    || '| 3. the graph, idea to bytes | in pieces: deps.dev, Software Heritage''s Merkle graph, Nix''s store paths, Unison hashes; idea to code in Lean blueprints and one''s idea rows | one graph from idea to bytes under one identity |' || chr(10)
    || '| 4. review, users, signatures | deps.dev and used-by; sigstore and Rekor sign digests; cargo-crev''s signed reviews; cargo-vet by name; the PGP web of trust declined after SKS | trust on a unit smaller than an artifact, readable by all |' || chr(10)
    || '| 5. absorb, tweak | Unison `pull` by hash, Nix overlays, cargo `[patch]` | - (exists, each in its ecosystem) |' || chr(10)
    || '| 6. serve back the original''s scope | pull requests, patches, update bots; rhizoid''s carried topics as upstream items | telling the original''s scope from what is local |' || chr(10)
    || '| 7. a branch on the shared base | Unison branches, Git''s fork network, Nix substituters under trusted keys | - (exists, each in its ecosystem) |' || chr(10) || chr(10)
    || '*What to see: steps 5 and 7 are joined today, within Unison or Nix. Steps 2, 4 and 6 exist apart, each under its own identity (a name, a version, a SWHID, a store path, a hash). Steps 1 and 3 exist nowhere whole. The narrowest join is the blue one: a review keyed by a content hash, readable by tad and by Nix''s substituter trust (`a-review-is-keyed-by-content`). With it, graph, review and branch join with nothing new beneath. The smallest test of the opt-out claim needs nothing new: forwarding as the default in our own forks (`forwarding-is-the-default-in-our-forks`). One already holds 14 tad bases here, 11 with upstream, needs or idea tables.*' || chr(10)

-- 4: one system, preferences as options
UNION ALL SELECT 400, '## 4. One system, preferences as options' || chr(10) || chr(10)
    || 'The author asks why people who gathered around open software still keep many separate systems, when their tastes could be options of one, like syntaxes over one backend. Where this already exists, it comes at four depths:' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    one["one declaration of the machine<br/>(tad rows; the needs a program declares)"]' || chr(10)
    || '    one --> o1["typed options in one tree<br/>NixOS modules: 26,194 options"]' || chr(10)
    || '    one --> o2["options at build<br/>Gentoo USE flags"]' || chr(10)
    || '    one --> o3["a taste as an image layer<br/>Fedora Atomic, Universal Blue"]' || chr(10)
    || '    one --> o4["a derivative rebuilding a base<br/>Ubuntu flavours, CachyOS on Arch,<br/>91+ Debian derivatives"]' || chr(10)
    || '    o1 & o2 & o3 & o4 --> cost["what each pays: someone keeps every option;<br/>combinations cannot all be tested;<br/>the option layer becomes a language of its own"]' || chr(10)
    || '    div["the case for diversity: one system is one failure mode;<br/>experiments fed back; forks leave failed governance"] -.-> keep["keep diversity of tastes,<br/>drop diversity of contracts"]' || chr(10)
    || '    cost -.-> keep' || chr(10)
    || '    classDef keep fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    class keep keep' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the deeper the option sits, the more it costs to keep. The case for diversity is about tastes, experiments and the right to fork. None of that needs each distribution to bring a contract of its own, and the separate contracts are the waste. This is a-program-composition''s skins over one semantics, at the scale of a machine.*' || chr(10)

-- 5: a distro that speaks for itself
UNION ALL SELECT 500, '## 5. What makes a distro speak for itself' || chr(10) || chr(10)
    || 'A distribution already answers, by SQL and APIs, anyone who knows where to ask: Debian''s UDD, pacman''s database, nixos-option, systemd-analyze, osquery, Repology. To a developer it speaks in prose, as guides for upstreams. Nobody answers the question a developer would ask before acting: *for each thing my program needs, who here provides it, and what would I duplicate if I brought my own?* one''s earlier decisions already hold the pieces. This research joins them; it does not redo them.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    needs["needs declared once in Rust<br/>(needs)"]' || chr(10)
    || '    doors["doors with their semantics<br/>(a program''s surface)"]' || chr(10)
    || '    bind["each need bound to a provider<br/>(actors)"]' || chr(10)
    || '    live["the OS read live from its owners;<br/>drift a query<br/>(os-data)"]' || chr(10)
    || '    copies[["bundled copies: what software carries<br/>of what the distro provides<br/>(nobody answers it yet)"]]' || chr(10)
    || '    ask{{"what would I duplicate?<br/>asked before acting"}}' || chr(10)
    || '    needs --> bind --> ask' || chr(10) || '    doors --> bind' || chr(10) || '    live --> copies --> ask' || chr(10)
    || '    classDef gap fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10) || '    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10)
    || '    class copies gap' || chr(10) || '    class ask new' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the amber box is the one question no tool answers today. On the author''s machine five Chromium copies stood side by side: two were the distro''s Electron runtimes, three were carried by applications. They were found by hand. Once the amber box answers, the blue question is a join of what is already decided.*' || chr(10)

-- 6: the findings
UNION ALL SELECT 600, '## 6. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 600 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10) || chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 7: the decision
UNION ALL SELECT 700 + row_number() OVER (ORDER BY d.date, (d.amends IS NOT NULL), CASE WHEN d.id LIKE '%shared-view%' THEN 1 WHEN d.id LIKE '%rhizoid-now%' THEN 2 WHEN d.id LIKE '%transparent-seam%' THEN 3 WHEN d.id LIKE '%state-and-action%' THEN 4 ELSE 5 END, d.id),
    CASE WHEN d.amends IS NULL THEN '## 7. The decision' ELSE '### Amended, ' || CAST(d.date AS VARCHAR) || ': ' || CASE WHEN d.id LIKE '%rhizoid-now%' THEN 'rhizoid apart from the rhizome, and licences' WHEN d.id LIKE '%transparent-seam%' THEN 'the layers above the OS, and when a layer is natural' WHEN d.id LIKE '%state-and-action%' THEN 'state and action, and sending by default' ELSE 'the shared view, and rhizoid against the three blockers' END END || chr(10) || chr(10)
    || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) || chr(10)
    || CASE WHEN d.amends IS NULL THEN coalesce('*Not now.* ' || (SELECT says FROM pl WHERE aspect = 'not-now') || chr(10) || chr(10), '')
        || coalesce('*Plainly.* ' || (SELECT says FROM pl WHERE aspect = 'plainly') || chr(10), '') ELSE '' END FROM d

-- 8: next
UNION ALL SELECT 800, '## 8. Next, and what proves each done' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || string_agg('    ' || replace(id, '-', '_') || '["' || replace(id, '-', ' ') || '"]', chr(10) ORDER BY pos) || chr(10)
    || coalesce((SELECT string_agg(e, chr(10) ORDER BY e) FROM (SELECT DISTINCT '    ' || replace(trim(b), '-', '_') || '["' || replace(trim(b), '-', ' ') || '"] --> ' || replace(s.id, '-', '_') AS e
                 FROM steps s, unnest(string_split(s.blocked_by, ',')) AS u(b) WHERE s.blocked_by IS NOT NULL AND s.blocked_by <> 'none')), '') || chr(10)
    || '```' || chr(10) || chr(10)
    || '| Step | For | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || CASE WHEN title LIKE 'lab-tools%' THEN 'lab-tools' WHEN title LIKE 'argenv%' THEN 'argenv' WHEN title LIKE 'linux-phone-oco%' THEN 'linux-phone-oco' WHEN title LIKE 'tad-engine%' THEN 'tad-engine or ikb' ELSE coalesce(needs, '-') END
        || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The failing test: [bundled_copy_is_drift.rs](../../research/idea-koyaanisqatsi/2026-12-07/bundled_copy_is_drift.rs). Ask: `tad q next --about idea-koyaanisqatsi`' || chr(10) FROM steps

-- 9: where it came from
UNION ALL SELECT 900, '## 9. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || replace(t.text, chr(10), ' ') || '" (`tad q row --id ' || t.id || '`)', chr(10) || chr(10) ORDER BY t."at") || chr(10)
    FROM turns t WHERE t.about = (SELECT id FROM qid)
UNION ALL SELECT 901, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
