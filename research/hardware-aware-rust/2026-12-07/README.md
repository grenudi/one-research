# hardware-aware-rust, 2026-12-07: the material

What was measured on the author's desktop (AMD Ryzen 5 3600, Zen 2; CachyOS, kernel 7.3.8-1-cachyos; rustc 1.100.1
with LLVM 23.1.5) and the survey behind the rows of `hardware_ways`. The finding is the research rows
(`tad q about --subject hardware-aware-rust`); this folder is what they rest on.

| File | What it holds |
|---|---|
| `machine.txt` | the CPU, kernel and rustc it was measured with, and when |
| `cpu-flags.txt` | the CPU's 131 flags as the kernel lists them (a record of what was shown; the test asks cpuid) |
| `rustc-default-features.txt`, `rustc-native-features.txt` | the target features rustc enables by default (3: fxsr, sse, sse2) and with `-C target-cpu=native` (28) |
| `glibc-hwcaps.txt` | the loader's own word: x86-64-v3 and v2 supported and searched here, v4 not |
| `distro-levels.txt`, `distro-levels-note.txt` | CachyOS offers 1134 of the 1821 installed package names built for x86-64-v3 |
| `dispatch.rs`, `dispatch-run.txt` | one port (a sum of floats), three adapters (AVX2+FMA, SSE2, scalar), chosen at run time from cpuid and told; best of 50 runs: 44 us, 181 us, 736 us - the same with `-C target-cpu=native`, because the scalar sum may not be reordered and so is never vectorised by the compiler |
| `hardware-ways.jsonl` | the survey: every way a program meets its hardware, one per line, recorded by `ikb hardware-ways-surveyed` |
| `capability_ports.rs`, `capability_ports-fails.txt` | the failing test: capability needs answered by providers asked of their owners, the fallback last, the choice told |
