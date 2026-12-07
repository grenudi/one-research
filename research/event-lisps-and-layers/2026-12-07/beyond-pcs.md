Survey of the hardware paths beyond PCs, read-only, 2026-12-07, by a researcher for event-lisps-and-layers, after
the author's turn 2026-12-07-195019: ARM and RISC-V boards, compute modules and carriers, SoCs with an FPGA beside
their cores, small FPGA add-ons with open tools, and a phone-sized fabric. Nothing was bought. Rows: table
coprocessor_paths (kinds arm-board, soc-fpga, small-fpga, phone-sized, and cpu-own for ARM's WFE).

## Finding

On-chip fabric changes the earlier conclusion in one direction only. On Zynq UltraScale+ (Nappi, CERN, 29 May
2026) a CPU read of a fabric register over the standard port takes 590 ns for 93.7% of accesses, up to 1.07 us -
little better than PCIe's ~1 us. The other way is fast: the fabric writes into the L2 cache over the coherent port
(ACP) in under 100 ns per 64 bytes; an interrupt reaches the core in at most about 800 ns. So the core asking the
fabric loses, and the fabric telling the core - writing a result into a cache line it sleeps on - is 5-10x faster
than PCIe. It still loses to a 2-3 instruction tag check: event delivery or batches, not per-object work.

ARM cores have their own event hardware: LDXR on a line, then WFE, wakes when the global monitor is cleared - by
another core's write, or a coherent master's (the ARM ARM; LKML 2026). Linux lets user space run WFE (nTWE set) and
announces WFET (HWCAP2_WFXT, ARMv8.7). Whether a fabric write over ACP or HPC clears the monitor, and the wake
latency, are not known yet.

ARM boards with an FPGA over PCIe (Pi 5: PCIe 2.0 x1 on its FPC connector, about 400 MB/s measured with an
Artix-7 card; Rock 5B: PCIe 3.0 x4; CM4/CM5 on open KiCad carriers) only repeat the PC path on a cheaper host.
Small FPGAs on SPI, GPIO or USB (iCE40, ECP5) have fully open tools and are slower than PCIe: for learning.
Phone-sized: the devices with an FPGA make it the whole system (Precursor, Analogue Pocket) or a fixed camera or
display bridge (Lattice CrossLink); neither of our phones has a reachable link (MSM8998 has a PCIe node in
mainline, routing unknown; none seen for SM7150). On a phone, the core's own WFE is the event hardware at hand.

Open toolchains: openXC7 builds Zynq-7000 fabric (PCIe and transceivers still open); Mistral is experimental for
Cyclone V; Apicula's GW5A work is funded and in progress; none for UltraScale+, Agilex 5 or PolarFire.

## Paths, weighed

| Path | Cost, as quoted | Tools | Link | One person |
|---|---|---|---|---|
| ARM core's WFE on a line | 0 USD | - | on-core | yes, on boards and phones we hold |
| PYNQ-Z2 (Zynq-7020) | 129 USD | openXC7, partly | on-chip AXI, ACP | yes, the cheapest on-chip test |
| Kria KV260 / KR260 | 249 / 349 USD | Vivado only | on-chip AXI; 590 ns read, <100 ns ACP write | yes |
| DE10-Nano / DE25-Nano | 225 / 248 USD | Quartus; Mistral experimental | on-chip AXI | yes |
| BeagleV-Fire / Icicle / Tang Mega 138K | 149 / 402.90 / ~195 USD | vendor only | on-chip, RISC-V | yes, vendor tools |
| Pi 5 / Rock 5B / CM5 + M.2 Artix-7 | Pi 5 raised Feb 2026; Rock 5B+ 119.40 USD; card 109 USD | openXC7, partly | PCIe | yes, nothing new |
| iCE40 / ECP5 add-on | 35-235 USD | open | SPI, GPIO, USB | yes, learning |
| Phone-sized | Precursor ~862 CAD, unverified | - | none on our phones | no |

## Not known yet

A published latency for Zynq-7000 GP and ACP; whether a coherent fabric write clears an ARM monitor and wakes WFE;
the Pi 5's price today; Radxa CM5 and SOQuartz links; how far Apicula's GW5A support has got; the Precursor's
toolchain; the phones' PCIe routing.

## Sources

nappi-zynqmp-latency-2026, linux-arm64-sysreg, arm-wfe-monitor-lkml, pi5-fpga-accelerator, rpi-price-rises-2026,
rock-5b-plus, pynq-z2, openxc7-zynq-fosdem25, kria-kv260, de10-nano, beaglev-fire, tang-mega-138k, icebreaker,
ulx3s, precursor, msm8998-pcie (tad q row --id ID).
