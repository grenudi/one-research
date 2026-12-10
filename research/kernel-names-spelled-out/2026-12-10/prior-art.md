# Naming frames and studies of names, read 2026-12-10

What the world has for the frame of a name's parts and for spelled-out names, read by a researcher
subagent for this question; each with its source and what it suggests. Quotes are short and attributed.

## Frames of a name's parts

- **ISO/IEC 11179-5** (naming principles of metadata registries): a data element's name is object class +
  property + representation term, with qualifiers - PersonBirthDate is Person, Birth Date, Date. The
  representation terms are a closed list: Amount, Code, Date, Identifier, Indicator, Measure, Name, Number,
  Quantity, Rate, Text, Value and a few more. UN/CEFACT's Core Components write the same as a Dictionary
  Entry Name, "Goods. Delivery. Date.", parts by dot and space. The standard's own text is paywalled; read
  through Wikipedia's "Representation term" and OASIS/WIPO documents that apply it. The one standard frame
  meant for every data name; its representation slot is what C does not say.
- **Simonyi's Hungarian notation** (1976, MSDN reprint 1999): a name is type constructors + tag + qualifier
  (`prowLast`), "type" meaning the kind - which operations make sense - not the C type; procedures are
  returned tag + verb + parameter tags. Tags short and documented where introduced.
- **Apps against Systems Hungarian** (Spolsky, "Making Wrong Code Look Wrong", 2005): Apps prefixes say a
  kind the compiler cannot see (`us`/`s` unsafe and safe strings, `rw`/`col`); Systems prefixes (`dw`,
  `l`) only repeat the C type, and that is the one that was dropped.
- **Microsoft's Framework Design Guidelines**: no Hungarian, and no abbreviations or contractions in
  identifiers (`GetWindow`, not `GetWin`).
- **The kernel's coding style** (Documentation/process/coding-style.rst, section 4): global names
  descriptive (`count_active_users()`, not `cntusr()`), local names short (`i`, `tmp`); Hungarian
  "asinine" (Linus Torvalds). Names run subsystem, object, verb (`mipi_dsi_dcs_set_display_on`).
  checkpatch warns past 100 columns since commit bdc48fa11e46 (2020); the style text still prefers 80.
- **Datasheet and specification names**: the kernel takes MIPI DCS's names as they are
  (`MIPI_DCS_SET_DISPLAY_BRIGHTNESS = 0x51`, include/video/mipi_display.h); Samsung's 0xF0 is named three
  ways by three sibling drivers (`MCS_LEVEL2_KEY`, `MCS_ACCESSPROT`, comments "level 2 key") - no shared
  vendor name.
- **Units in names**: the kernel's `_ms`, `_us`, `_ns` suffixes, and `*_delay` fields with no unit; F#'s
  units of measure check them in types; Rust's Duration hides the unit in the type.
- **A first part that is the initials of the rest**: none found in code or standards. The nearest are
  Simonyi's documented acronym tags and our own agent names (decision 2026-12-07-abbr-role-domain-purpose).
- **Limits**: C11 guarantees 63 significant initial characters for internal identifiers and 31 for
  external; clang reads any length. The kernel's KSYM_NAME_LEN is 512. `-` is not an identifier character,
  so `--` becomes `__`, legal in C inside a name (reserved only at the start; anywhere in C++).

## Studies

| Study | Measured |
|---|---|
| Lawrie, Morrell, Feild, Binkley, "Effective identifier names for comprehension and memory", ISSE 2007 (ICPC 2006) | 128 programmers, 12 functions; full words best for comprehension but often not significantly better than abbreviations; the initials variant worst; "excessively long identifiers overload short term memory" |
| Hofmeister, Siegmund, Holt, "Shorter identifier names take longer to comprehend", SANER 2017 | 72 professional C# developers; full words found defects 19% faster than letters or abbreviations; letters and abbreviations did not differ |
| Sharif, Maletic, eye tracking of camelCase and under_score, ICPC 2010 | no accuracy difference; underscore names recognised faster |
| Avidan, Feitelson, "Effects of variable names on comprehension", ICPC 2017 | parameter names mattered more than locals; misleading names as bad as none |
| Feitelson et al., "How developers choose names", TSE 2020 | two developers chose the same name 6.9% of the time (median); a model - concepts, then a word each, then the form - gave names judged better about 2:1, and longer |
| Le et al., "When names disappear", arXiv 2510.03178, 2025 | with names obfuscated, a GPT-4o-class model's class summaries fell 87.3 to 58.7; execution prediction fell less, 82.9 to 68.7 |

## Sources

- https://en.wikipedia.org/wiki/Representation_term ; https://www.iso.org/standard/60341.html
- https://learn.microsoft.com/en-us/previous-versions/visualstudio/visual-studio-6.0/aa260976(v=vs.60)
- https://www.joelonsoftware.com/2005/05/11/making-wrong-code-look-wrong/
- https://learn.microsoft.com/en-us/dotnet/standard/design-guidelines/general-naming-conventions
- https://www.kernel.org/doc/html/latest/process/coding-style.html ;
  https://github.com/torvalds/linux/commit/bdc48fa11e46f867ea4d75fa59ee87a7f48be144
- https://www.cs.kent.edu/~jmaletic/cs63902/Papers/Lawrie07.pdf
- https://www.se.cs.uni-saarland.de/publications/docs/HoSeHo17.pdf
- https://ieeexplore.ieee.org/document/5521745
- https://www.cs.huji.ac.il/~feit/papers/Names17ICPC.pdf
- https://arxiv.org/abs/2103.07487
- https://arxiv.org/abs/2510.03178
- https://wiki.sei.cmu.edu/confluence/spaces/c/pages/87152406
