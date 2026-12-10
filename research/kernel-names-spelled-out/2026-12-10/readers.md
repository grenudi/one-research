# Six fresh readers, 2026-12-10

Each a fresh agent (general-purpose, model sonnet), given only one file - the abbreviated driver (a1-a3)
or the spelled-out one (b1-b3), each copied alone into a folder of its own named reader-*, the same file
name - and the six questions fixed in grenudi/kernel-names-spelled-out's README before the rename. Told to
read no other file and search nothing; each made one tool call (the read). Tokens are the agent's whole
use as the harness reported it, its system prompt included (about 60k of each).

## Scored against the key

| Reader | Q1 reset | Q2 brightness | Q3 failure | Q4 clock | Q5 boundary | Q6 0xf0 | Right | Tokens |
|---|---|---|---|---|---|---|---|---|
| a1 | right | right | right | right (138944) | right | right | 6 | 65,302 |
| a2 | right | right | right | right, after a wrong first figure it corrected itself | right | right | 6 | 65,242 |
| a3 | right | right | right | right (138944) | right | right | 6 | 65,239 |
| b1 | right | right | right | right, after a wrong first figure it corrected itself | right | right | 6 | 67,995 |
| b2 | right | right | right | wrong: 138951 | right | right | 5 | 67,918 |
| b3 | right | right | right | wrong: 138951 | right | right | 5 | 68,052 |

Abbreviated: 18 of 18, mean 65,261 tokens. Spelled out: 16 of 18, mean 67,988 tokens (+2,727, +4.2% of the
whole; the file itself about 2,700 tokens longer, near doubled).

## What the scores say and do not

- The two wrong answers are arithmetic (1190 x 1946 x 60 / 1000), on numbers the rename did not touch;
  three readers of six stumbled on it, two of them on the spelled-out text. Nothing here shows the names
  caused them; three readers a version cannot tell.
- The questions ask what the driver does, which its kernel calls, strings and comments already say; none
  asks what one of its own names holds. On such questions the abbreviated names cost the readers nothing:
  every abbreviated reader was right. A measure where the names carry the meaning is still to make.
- The abbreviated readers quoted the driver's names (`s6e3fa5_reset`, `s6e3fa5_bl_update_status`); the
  spelled-out readers quoted none of its 28 new names and said what they meant in their own words ("the
  reset sequence").
- Q5 (the boundary): all six named the four - compatible, driver name, the two supplies, the reset GPIO -
  and some added things that are not names (lane count, pixel format).
