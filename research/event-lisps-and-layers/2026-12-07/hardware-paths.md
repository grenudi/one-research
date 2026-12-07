Survey of the paths to the missing hardware, read-only, 2026-12-07, by a researcher for event-lisps-and-layers: a
Lisp or event coprocessor as a board in a PCIe or M.2 slot (made at JLCPCB, or bought), what exists, what it costs,
and what the physics allows. Nothing was bought or ordered. The rows are in table coprocessor_paths.

## Finding

No plug-in Lisp or event coprocessor exists that does useful work today. Lisp-machine and graph-reduction cores run
on FPGAs as hobby or research builds (cpus-caddr boots the MIT CADR on Spartan-6 boards; Reduceron, dormant since
2010), none as a PCIe card. The physics is against the plan as stated: a PCIe round trip is about 0.5-2 us
(Neugebauer 2018: 64-byte DMA read median 547-1213 ns, 99th percentile 5.7 us; 2024: round trip stays near 1 us,
reads cannot be pipelined) - hundreds to thousands of times the cost of what a Lisp machine sped up. Measured here:
the tag check a Lisp machine did in hardware is two or three instructions on a stock CPU (Chez: testib 7, add, bvs;
SBCL with fixnum declarations: one ADD, 12 bytes). Offloading it across the link loses about a thousand to one.

What could gain across a link is work that crosses once and runs for microseconds: a whole heap trace, a large
reduction, a batch of events. The one modern hardware gain for Lisp-like runtimes - a GC unit beside the memory
controller, marking 4.2x faster than an in-order CPU in 18.5% of its area (Maas, Asanovic, Kubiatowicz, ISCA 2018) -
depends on sitting on the chip, which PCIe does not give. Reduceron on a Virtex-5 averaged 4.1x slower than GHC -O2
on a PC. The Lisp Machines lost to stock CPUs with good compilers; SPARC kept one tagged-add instruction for Lisp.

The CPU already has event hardware: MONITOR/MWAIT (and AMD's MONITORX/MWAITX, Intel's user-level UMONITOR/UMWAIT,
waking in about 0.2-1 us), MSI-X, and on recent Xeons a hardware queue manager (DLB, about 50 ns between cores). On
the author's Ryzen 5 3600: mwaitx yes; waitpkg (UMWAIT) and uintr absent.

## Paths

| Path | Cost, as quoted | Effort | Latency | Proves |
|---|---|---|---|---|
| The CPU's own events | 0 USD | days | 0.2-1 us wake; ~50 ns queue | whether a write can wake its waiter in hardware already |
| LiteFury (M.2, XC7A100T) + LiteX | 109 USD (SpecPicks, Apr 2026) | weeks-months | ~1 us round trip, >2 us MMIO read | whether a batch task gains over the CPU |
| Numato Aller (M.2, A200T) | 648.74 USD (DigiKey) | as above | as above | as above, a larger part |
| Alveo U55C / CXL kit | 4747 USD, 24 weeks; CXL kit price not found | months, a server | CXL coherent | whether coherence carries events; no consumer CXL board found |
| Custom board at JLCPCB | no quote; FPGA alone 197 USD (Avnet); 300-800 USD for five, an estimate | months, re-spins | same PCIe | only that we can make a board |
| Software: Portable Genera, CADR emulator | 0 USD; Genera proprietary | days | ns | that the Lisp Machine's gift was software |

Verdict: the CPU's own events first; an FPGA board only for one named batch task with a CPU baseline; a custom PCB
only after an FPGA proof measured a gain. The one open PCIe FPGA board with a JLCPCB stackup found (eggsampler
PCIeDMA) was never ordered and was archived on 2025-08-23.

## Not known yet

A current price for the Acorn CLE-215+ and NiteFury; a real JLCPCB quote for 6-layer with BGA assembly; whether
x86 user interrupts (UINTR) are merged into Linux; a measured UMWAIT or MWAITX wake on a cache-line write; whether
any consumer board ships CXL; the RISC-V J work beyond pointer masking.

## Sources

reduceron-2012, maas-hwgc-2018, neugebauer-pcie-2018, pcie-pio-2024, umwait-c0x-2023, dlb-white-paper,
litefury-board, litex-cores, openxc7, alveo-u55c, jlcpcb-6-layer, eggsampler-pciedma, cpus-caddr, portable-genera,
xc7a100t-avnet, wikipedia-lisp-machine (each in tad q row --id ID).
