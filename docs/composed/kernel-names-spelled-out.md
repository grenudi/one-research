# A kernel driver's names spelled out

**The question.** Our kernel drivers, like most C, name things in abbreviations - ctx, ret, bl, dsi, s6e3fa5_bl_ops - that a newcomer has to decode. The author asked what happens if every such name is spelled out in full, under a frame like our agents' names, where the first part is the initials of the rest: does the code the machine runs stay the same, and do readers - people and agents - understand it better?

**The answer.** We took our own Pixel 2 panel driver, kept it twice - as it is and with all 28 of its own names spelled out by a compiler-driven rename tool - and proved by a test that both build to exactly the same machine code: renaming is harmless to the machine. For readers it is not free: the file nearly doubles, names grow from 10 to 49 characters, 61 lines pass the kernel's 100-column limit, and six fresh AI readers answering the same six questions did no better on the spelled-out version (18 of 18 before, 16 of 18 after) while spending about 2,700 more tokens each. The frame's first part, the initials, earns nothing in C: unlike an agent's name, a C name is written whole every time it is used.

**What comes next.** The spelled-out module runs once on the phone, booted from memory so the phone falls back by itself (the walleye lane, when the Top brings it back). Then a second reader test whose questions only the names can answer, with more readers, and a third version of the driver without the initials part, to see what each piece of the frame costs and gives. Until a gain shows, our code keeps its names.

---

*How to read this. Nothing on the page is written by hand - it is composed from the research database (`tad q kernel-names-spelled-out`): 4 findings, 3 decisions, 4 steps ahead, 1 finding for another project's owner, 11 sources each read on the day it names.*

*The question as asked:* What happens when every abbreviated name in one of our kernel drivers is spelled out in full under a frame like the agents' ABBR--role--domain--purpose (the first part the abbreviation of the rest): does the compiled code stay the same, what changes for its readers, and which frame of groups fits every kind of name in code and describes itself?

## 1. What was found

1. **One standard frame covers every data name: ISO 11179's object, property, representation; full words beat abbreviations 19% in one study; nobody prefixes a name with its own initials**
2. **Spelled out, the driver's 28 names go from 10 to 49 characters, the file +95%, 61 lines past 100 columns; fresh readers: 18 of 18 right before, 16 of 18 after, 2.7k tokens more**
3. **clang-refactor renames C functions, fields (inside macros too) and locals, but a structure tag only by its qualified name; Coccinelle and bear need root, clangd no client of ours speaks C**
4. **Spelling out every name of its own leaves the panel driver the same machine code: every loaded byte and relocation equal; a one-millisecond change is caught at .text byte 692**

<details><summary>One standard frame covers every data name: ISO 11179's object, property, representation; full words beat abbreviations 19% in one study; nobody prefixes a name with its own initials</summary>

*Asked:* Which frames of name-parts exist for every kind of name in code, and what is measured about spelled-out against abbreviated names?

ISO/IEC 11179-5 names a data element object class + property + representation term (a closed list: Amount, Code, Date, Identifier, Indicator, Measure, Name, Quantity, Text...), with qualifiers; UN/CEFACT writes the same as 'Goods. Delivery. Date.'. It is the only standard frame meant for every data name, and its representation slot says what C cannot.

Simonyi's Hungarian put the kind (what operations make sense) in a short documented prefix; Spolsky separates that Apps Hungarian (unsafe and safe strings, rows and columns: kinds the compiler cannot see) from Systems Hungarian, which only repeated the C type and is what Microsoft and the kernel dropped ('asinine', Torvalds). Microsoft also forbids abbreviations in identifiers. The kernel asks descriptive global names and short local ones, names running subsystem, object, verb; checkpatch warns past 100 columns.

Measured: Lawrie et al. (128 programmers) found full words best but often not significantly better than abbreviations, initials worst, and very long names a load on short-term memory; Hofmeister et al. (72 professionals) found defects 19% faster with full words; Feitelson et al. found two developers name a thing alike 6.9% of the time; with names obfuscated a GPT-4o-class model's summaries fell 87.3 to 58.7.

No one was found to prefix a name with the initials of its own rest, in code or standards: our agent names are the only instance. In C '-' is no identifier character, so '--' is '__'. C11 guarantees 63 significant characters for internal names, clang reads any length.

It bears on question nini-in-code: there a name is a vocabulary beside an id; here the name is the id, and every use spells it whole.

*Material:* [research/kernel-names-spelled-out/2026-12-10/](../../research/kernel-names-spelled-out/2026-12-10/)

Ask: `tad q row --id kns-naming-prior-art`

</details>

<details><summary>Spelled out, the driver's 28 names go from 10 to 49 characters, the file +95%, 61 lines past 100 columns; fresh readers: 18 of 18 right before, 16 of 18 after, 2.7k tokens more</summary>

*Asked:* What changes for the driver's readers - people, checkpatch, a fresh agent - when its names are spelled out, by the measures fixed before the rename?

Counted on the S6E3FA5 panel driver (265 lines), abbreviated and spelled out (measures.md): characters 7,453 to 14,559 (+95%), words the same 831, longest line 95 to 218 columns, lines past 80 columns 8 to 96 and past 100 columns 0 to 61; the rename touched 124 lines. The driver's 28 own names grew from a mean of 10.3 characters to 49.1; the longest is 80, and 5 pass C11's guaranteed 63. checkpatch --strict: clean before; after, no error or warning but 64 checks, 60 of them long lines - it has no rule on a name's length or a '__' inside one.

Six fresh agents (sonnet), three a version, each given only the file and the six questions fixed before the rename (readers.md): abbreviated 18 of 18 right, mean 65,261 tokens; spelled out 16 of 18, mean 67,988 (+2,727). Both wrong answers are the same arithmetic slip on numbers the rename did not touch (138951 for 138944); three readers a version cannot tell whether the names caused it. The questions ask what the driver does, which its kernel calls, strings and comments already say; none asks what one of its own names holds - on such questions the abbreviated names cost nothing. The abbreviated readers quoted the driver's names; the spelled-out readers quoted none of the 28 and said the meaning in their own words.

In C a name is written whole at every use - there is no handle as an agent's ABBR is - so the ABBR part is paid at every use and read at none: 'o_ds__object__driver_state' says driver state twice, once as its initials.

*Material:* [research/kernel-names-spelled-out/2026-12-10/](../../research/kernel-names-spelled-out/2026-12-10/)

Ask: `tad q row --id kns-readers-and-text`

</details>

<details><summary>clang-refactor renames C functions, fields (inside macros too) and locals, but a structure tag only by its qualified name; Coccinelle and bear need root, clangd no client of ours speaks C</summary>

*Asked:* Which established tool renames a kernel driver's names by the compiler's view, not by text, here and now?

clang-refactor local-rename (LLVM 23.1.5, installed) did all 45 renames of the driver over a compilation database written by our rename program from kbuild's own record of the compile command (.panel-samsung-s6e3fa5.o.cmd) - the kernel's maker of compile_commands.json is a Python script, and bear is packaged but needs root to install. By a selection at a declaration it renamed functions, parameters, locals and fields, fields also inside macro arguments (container_of, devm_drm_panel_alloc). It renamed a C structure tag only at its definition when pointed there, and said 'no symbol' at a use; with --old-qualified-name it renamed all 10. Renaming bottom up by declaration keeps the earlier declarations where the original file has them, since C uses a name only after declaring it.

Coccinelle, the kernel's own tool for semantic patches, is not in Arch's repositories (AUR, an OCaml build) and nothing here installs without root. clangd is installed, but no client of ours speaks to it for C: the LSP tool has no server for .c and rust-ide-one renames Rust only - a gap for rust-ide-one's backlog.

What proves a rename only renames is the build: an unrenamed use fails to compile, a wrong one changes the machine code.

*Material:* [research/kernel-names-spelled-out/2026-12-10/](../../research/kernel-names-spelled-out/2026-12-10/)

Ask: `tad q row --id kns-rename-by-clang`

</details>

<details><summary>Spelling out every name of its own leaves the panel driver the same machine code: every loaded byte and relocation equal; a one-millisecond change is caught at .text byte 692</summary>

*Asked:* Does renaming every name the driver owns change what the kernel runs?

The S6E3FA5 panel driver of the Pixel 2, copied byte for byte from linux-phone-oco/linux at int/walleye/proven/v7.3/4 and built out of tree against a tree at that tag with proven-4's config and clang 23.1.5, was renamed by clang-refactor - 45 renames, 28 distinct names - and built again. A Rust test (grenudi/kernel-names-spelled-out, tests/identical_machine_code.rs) compares the two .ko files as the loader sees them: every SHF_ALLOC section's bytes, the build id aside (it hashes the file), and every relocation into them, a target said as the kernel symbol it names or the section and offset it points into. They are equal. The test was written and landed failing first; it fails on one delay changed from 120 to 121 ms (.text differs at byte 692) and on one byte or relocation flipped, and passes on a verbatim copy built in the other folder.

What a rename does change in the .ko: the symbol and string tables, the debug information, the build id, and modpost's device-table symbol (read at build time only); and at run time the names kallsyms gives a stack trace. File name, module name, vermagic and aliases are the same.

Against the module proven-4 ships in its ramdisk, the abbreviated build here is the same machine code, and its .modinfo differs only by the intree=Y modpost writes into a module built inside the kernel's tree (test the_abbreviated_build_is_the_module_the_proven_kernel_ships, with the kernel's Module.symvers from a full build of proven-4's tag; without it depends= is empty too). So the out-of-tree build stands for what the phone runs. For the phone the spelled-out source was also built inside that tree, as proven-4's modules were: intree=Y, depends=drm,backlight, vermagic 7.3.0-proven-4; stripped of debug like the ramdisk's modules it is 13,064 bytes against the shipped 12,336 (the abbreviated in-tree build stripped is 12,336 too, its bytes not the shipped ones: the build id hashes the whole file).

*Material:* [research/kernel-names-spelled-out/2026-12-10/](../../research/kernel-names-spelled-out/2026-12-10/)

Ask: `tad q row --id kns-same-machine-code`

</details>

## 2. The decisions

**A name is the short answer to three of the eleven questions - KIND to q-what (its nature first), DOMAIN to q-whose, PURPOSE to q-why; the other eight stay with the compiler, the history and the tests** (`2026-12-10-a-name-answers-what-whose-why`, 2026-12-10, amends `2026-12-10-code-names-abbr-kind-domain-purpose`)

Weighed against the seven natures and eleven questions (decision 2026-12-02-every-thing-answers-the-same-questions), the frame's groups are short answers to three questions, and the name answers no others. KIND answers q-what, What are you?, and its closed list is grouped under the natures a name in code can have: thing-that-runs (callback, step, conversion), thing-at-rest (record, table, constant, registration, array), thing-that-arrives (object, context - what is handed in or carried between calls), evidence (error_code, level - a value observed or returned); actor, place and intent are not natures a name in a driver takes. A unit, where a value has one, is part of q-what's answer and goes in the PURPOSE words (reset_delay_ms); this driver names none - its delays are literals. The level (kind, variant, one) is said by C itself: a record names a kind, everything else one. DOMAIN answers q-whose, Who answers for you? - the driver - written only where C's scope does not already answer it. PURPOSE answers q-why, Why are you here?. ABBR answers q-ask, How do I ask you?, for an agent, whose short handle is how it is called; a C name is written whole at every use, so in C the ABBR answers nothing (decision 2026-12-10-spelled-out-names-wait-for-a-gain). Left out of the name because another record answers them better: q-which (the compiler's symbol, and nini's id - question nini-in-code), q-where (file and scope), q-whence (git history, the SPDX line, the header comment), q-touch (the call graph the compiler and rust-analyzer hold), q-until (scope and storage class), q-may (static, const, exported), q-proof (the tests).

*Why.* The author asked that the naming frame weigh the 7 and 11 (turn 2026-12-10-kernel-names-7-11). Fitting the frame's groups to the questions shows what a name is for: the three answers a reader needs at the place of use and nothing else gives there. Every other answer is held by a thing that keeps it true (the compiler, git, the tests); a name that copied it would go stale, as Systems Hungarian's copy of the type did (research kns-naming-prior-art).

<details><summary>What was weighed and not chosen</summary>

A name answering q-which - identity belongs to an id, not a name (nini); the compiler already has one. q-where in the name (the file or function) - C's scope answers it, and a moved function would keep a lie. q-whence or q-until in the name (origin, lifetime) - they change while the name must not. q-may in the name (static, exported) - C's keywords say it and the compiler checks them. One group per question, eleven groups - names of hundreds of characters, eight of them copies of what the code already holds. KIND as a nature alone (seven words) - too coarse to tell a callback from a step, which the reader needs.

</details>

*Binds:* the frame of the experiment's spelled-out names (grenudi/kernel-names-spelled-out, src/frame.rs); the frame's third twin (kns-frame-without-abbr).

**A spelled-out name in C is ABBR__KIND__DOMAIN__PURPOSE at file scope and ABBR__KIND__PURPOSE where C scopes it; ABBR the initials of the rest, KIND one word of a closed list** (`2026-12-10-code-names-abbr-kind-domain-purpose`, 2026-12-10)

The frame of the agents' names carried into C: ABBR__KIND__DOMAIN__PURPOSE for a name that reaches beyond a function (file scope), ABBR__KIND__PURPOSE for one C already scopes (a field to its record, a parameter or local to its function) - as the agents' DOMAIN was added only when sessions spread across repositories, the domain is written where a name leaves its scope. Parts by '__', words by '_' (C has no '-'). ABBR is each part's initials, the parts' initials joined by '_' (agents: b-rio-pp). KIND says what the thing is to its reader, from a closed list of 12: record, callback (the kernel calls it through what the driver hands it), step (only the driver calls it), conversion, table, constant, registration, object, array, context, error_code, level - Apps Hungarian's kind and ISO 11179's representation term, never the C type. DOMAIN for this driver is samsung_s6e3fa5_panel. An abbreviation of a standard or a datasheet (DSI, DRM, GPIO) is spelled out in the words, and so comes back as the initials (o_dsid__object__display_serial_interface_device); a part number (s6e3fa5) is the datasheet's name and kept whole as one word. Names other code depends on are the boundary and kept: the compatible, the driver's name, supply and GPIO names, the kernel's own functions, types and fields, log strings. A check in Rust holds every name to it (tests/the_frame.rs).

*Why.* The author asked for the agents' frame - ABBR first, groups after - made to fit every kind of name and describe itself (turn 2026-12-10-kernel-names-ask). ISO 11179 is the one standard frame for every data name and its representation slot is the kind C does not say (research kns-naming-prior-art); Apps Hungarian kept the kind and was right to, Systems Hungarian repeated the type and was dropped. Writing the domain only where the scope leaves is the agents' own history.

<details><summary>What was weighed and not chosen</summary>

ISO 11179 in kernel snake case with no ABBR (owner_object_property_representation) - the researcher's lean and the shorter, but the author asked to try the agents' frame; it is backlog kns-frame-without-abbr, a third twin under the same tests. The domain in every name - every local would carry samsung_s6e3fa5_panel and its function's name, doubling what C already says. The C type as the kind - Systems Hungarian, dropped for good reason. Dashes - not C. Keeping the kernel callback words (prepare, probe) as the purpose - kept in the table the kernel reads (.prepare =), the name says what it does (power_on_and_initialize, bind_to_device).

</details>

*Binds:* the experiment's spelled-out driver (grenudi/kernel-names-spelled-out, src/frame.rs); no other code.

**A rename is proven harmless to the machine, but no name of our code is spelled out by the frame until a reader measure where names carry the meaning shows a gain** (`2026-12-10-spelled-out-names-wait-for-a-gain`, 2026-12-10)

What the experiment settles: a rename made by the compiler's own view (clang-refactor) and checked by the identical-machine-code test changes nothing the kernel runs - spelling names out is safe to try on any of our drivers. What it does not settle: that the frame helps a reader. Until backlog kns-names-reader-measure shows a gain worth the cost, the frame stays in the experiment; our drivers and our Rust keep their names and their own styles. The spelled-out module still goes to the phone once (kns-phone-one-boot): the proof that the rename only renamed ends on the machine that runs it. In C the ABBR part is not carried over as it is: a C name is written whole at every use, so the part the agents use as a handle is here paid at every use and read at none; the frame without it is the third twin (kns-frame-without-abbr).

*Why.* Counted (kns-same-machine-code, kns-readers-and-text): equal machine code; the file +95%, 61 lines past checkpatch's 100 columns, names 10 to 49 characters; fresh readers 18 of 18 on the abbreviated driver and 16 of 18 on the spelled-out, at 2.7k more tokens each. The world's measures (kns-naming-prior-art) favour full words over abbreviations by up to 19% in finding defects, but warn on very long names; ours asked what the driver does, not what its names hold, so they cannot yet say which side this frame lands on.

<details><summary>What was weighed and not chosen</summary>

Adopt the frame for our C now - nothing counted shows a gain, and every line past 100 columns is a cost the kernel's own check names. Drop the idea - the readers' questions did not test what names carry; the measure is the next step, not the verdict. Wrap the spelled-out text to 100 columns before measuring - it would mix a reformat into a rename; the text was measured as the tool left it.

</details>

*Binds:* our C and Rust code's naming; the experiment's repository; the walleye lane's one boot.

## 3. Next, and what proves each done

| Step | Status | Waits on | Proof |
|---|---|---|---|
| The spelled-out panel module on the phone for one boot: proven-4 from RAM, its shipped panel-samsung-s6e3fa5.ko swapped for the spelled-out build, display-boot-clean as on every proven run (`kns-phone-one-boot`) | open | the walleye lane, brought back by the Top; no device is touched before | google-walleye-lab's display-boot-clean passes on that boot (panel-samsung-s6e3fa5 bound, DSI-1 connected), and grenudi/kernel-names-spelled-out's test the_phone_ran_the_spelled_out_module passes on the run's /proc/kallsyms |
| A reader measure where the names carry the meaning: questions on what the driver's own fields, parameters and locals hold, and a seeded defect to find, ten fresh readers a version (`kns-names-reader-measure`) | open | - | the counts in a research row, the questions and key fixed in the material before the first reader |
| A third twin under the same tests: ISO 11179 in kernel snake case with no ABBR (domain at file scope, object, property, representation), its text and readers measured beside the two (`kns-frame-without-abbr`) | open | - | tests/identical_machine_code.rs extended to every twin and passing; the measures of kns-readers-and-text counted for the third |
| The page at the experiment's end: code excerpts before and after side by side, the discoveries, infographics of the frame (its groups as the 7 natures and 11 questions), the boundary map and the measures - all from rows (`kns-page-with-excerpts`) | open | kns-phone-one-boot | docs/composed/kernel-names-spelled-out.md shows the excerpts, the drawings and the phone run's outcome, and ikb compose --check passes on main |

Ask: `tad q next --about kernel-names-spelled-out`

**For other projects' owners** (upstream items, carried by the Top):

- Agents cannot rename C through our tools, and rust-ide-compdb refuses an out-of-tree module (M=): the experiment renamed with clang-refactor over a database it wrote itself (`kns-c-rename-gaps`, to rust-ide-one, finding, draft)

Ask: `tad q upstream`

## 4. Where it came from

*The author, 2026-12-10T02:07:32+01:00:* "maybe the research should take our 7 11 discovery into consideration for naming" (`tad q row --id 2026-12-10-kernel-names-7-11`)

*The author, 2026-12-10T02:07:32+01:00:* "lets do another research, experiment. we have linux kernel stack work in lpoco walleye somewhere. lets copy that into project under projects/grenudi and work with it properly with established tools that we have discovered before. the point of research/experiment - what will happen if we rename every variable/name/description/whatever, that is currently an abbrevetion nonsese shenanigan into fully descriptive one just like we name agents, with convention of abbrevation of abc_adb_xxx__asdfasdf_asdfasdf_asdf__asdfasdf_asdf_asdffdfd something like this, or with dashes, where the first part is an abbrevation from the rest just like we do with agents, but need to figure out the best set/frame of groups of what each describes, where for agents we settled on abbrevations--role--domain--purpose but something that will fit all purposes and will be self descriptive. we take one kernel module or something, a driver, whatever, from our existing work, maybe even better to do this as a topic in our existing walleye flow (unarchiving walleye lane) and the research agent will communicate with the walleye lane. so that they make it properly and run on the phone on a composed kernel,osfact base that was last working , in established way. what do you think, what did i missed?" (`tad q row --id 2026-12-10-kernel-names-ask`)

*The author, 2026-12-10T02:07:32+01:00:* "Yes, start it" (`tad q row --id 2026-12-10-kernel-names-go`)

*The author, 2026-12-10T02:07:32+01:00:* "and research lead will compose the document in one-research, by the end of experiment, with excerpts from the code, and our discoveries, with infographics where needed and so on" (`tad q row --id 2026-12-10-kernel-names-page`)

<details><summary>The 11 sources, each with what was taken and the day it was read</summary>

- [clang-refactor local-rename (LLVM 23.1.5)](https://clang.llvm.org/docs/ClangTools.html) - Used 2026-12-10: renames C functions, fields (inside macro arguments too) and locals by a selection; a C structure tag only by --old-qualified-name; reads a compilation database (-p).
- [General Naming Conventions (Framework Design Guidelines)](https://learn.microsoft.com/en-us/dotnet/standard/design-guidelines/general-naming-conventions) - Read 2026-12-10: no Hungarian notation, no abbreviations or contractions in identifiers (GetWindow, not GetWin).
- [How Developers Choose Names](https://arxiv.org/abs/2103.07487) - Read 2026-12-10: two developers pick the same name 6.9% of the time (median); a model - concepts, a word each, the form - gave names judged better about 2:1, and longer.
- [Shorter identifier names take longer to comprehend](https://www.se.cs.uni-saarland.de/publications/docs/HoSeHo17.pdf) - Read 2026-12-10: 72 professional developers found defects 19% faster with full words than with letters or abbreviations; letters and abbreviations did not differ.
- [Representation term (ISO/IEC 11179-5 naming)](https://en.wikipedia.org/wiki/Representation_term) - Read 2026-12-10: a data element's name is object class + property + representation term with qualifiers; the representation terms a closed list (Amount, Code, Date, Identifier, Indicator, Measure, Name, Quantity, Text...). The standard itself paywalled, read through this page.
- [grenudi/kernel-names-spelled-out](https://github.com/grenudi/kernel-names-spelled-out) - Read 2026-12-10 at 16124a7: the S6E3FA5 panel driver twice (abbreviated, spelled out), the frame and its check (src/frame.rs), the clang-refactor rename (src/bin/spell-out-names.rs) and the identical-machine-code test.
- [Effective identifier names for comprehension and memory](https://www.cs.kent.edu/~jmaletic/cs63902/Papers/Lawrie07.pdf) - Read 2026-12-10: 128 programmers; full words best but often not significantly better than abbreviations; initials worst; excessively long identifiers overload short-term memory.
- [When Names Disappear: Revealing What LLMs Actually Understand About Code](https://arxiv.org/abs/2510.03178) - Read 2026-12-10: obfuscating names drops a GPT-4o-class model's class summaries 87.3 to 58.7 and execution prediction less, 82.9 to 68.7.
- [Linux kernel coding style, section 4: Naming](https://www.kernel.org/doc/html/latest/process/coding-style.html) - Read 2026-12-10: global names descriptive, local names short; Hungarian called asinine; checkpatch warns past 100 columns since commit bdc48fa11e46 (2020), the text still prefers 80.
- [Hungarian Notation](https://learn.microsoft.com/en-us/previous-versions/visualstudio/visual-studio-6.0/aa260976(v=vs.60)) - Read 2026-12-10: a name is type constructors + tag + qualifier, the type meaning the kind (what operations make sense); procedures named returned tag + verb + parameter tags; tags short, documented where introduced.
- [Making Wrong Code Look Wrong](https://www.joelonsoftware.com/2005/05/11/making-wrong-code-look-wrong/) - Read 2026-12-10: Apps Hungarian prefixes say a kind the compiler cannot see (unsafe and safe strings, rows and columns); Systems Hungarian only repeated the C type, and that is what was dropped.

</details>

