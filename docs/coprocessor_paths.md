<!-- Generated from data/ by tad. Do not edit by hand. -->

# Coprocessor Paths

<a id="cpu-own-events"></a>
### The CPU's own event hardware: MONITORX/MWAITX (AMD, on this desktop) or UMONITOR/UMWAIT (Intel) on a cache line, MSI-X interrupts, io_uring, eventfd; DLB queues on recent Xeons

Kind
: cpu-own

Cost
: 0 USD on the machine we have; DLB only on recent Xeons

Price on
: 2026-12-07

Effort
: days: a Rust measure on this desktop

Latency
: UMWAIT wakes in about 0.2-1 us (wult); a queue entry between cores about 50 ns (DLB)

Link
: on-core

Proves
: whether a write can wake its waiter in hardware, already, with nothing to make

State
: in every x86 CPU since Tremont/Alder Lake for UMWAIT; not measured here yet

Step
: 1

Sources
: umwait-c0x-2023, dlb-white-paper

Checked on
: 2026-12-07


<a id="litefury-fpga"></a>
### LiteFury: M.2 PCIe Gen2 x4 board with an Artix-7 XC7A100T, run with LiteX and LitePCIe

Kind
: fpga-board

Cost
: 109 USD (SpecPicks, April 2026)

Price on
: 2026-12-07

Effort
: weeks to months: a soft core or an event block in LiteX, a Rust driver, a CPU baseline

Latency
: about 1 us per round trip; above 2 us for an uncached MMIO read

Link
: pcie

Toolchain
: partly-open

Proves
: whether a task that crosses the link once per batch (a whole heap trace, a queue of events) gets faster than on the CPU

State
: sold; open toolchain support (openXC7) is young

Step
: 3

Sources
: litefury-board, litex-cores, openxc7, neugebauer-pcie-2018, pcie-pio-2024

Checked on
: 2026-12-07


<a id="cadr-on-fpga"></a>
### The MIT CADR Lisp Machine in Verilog (cpus-caddr) on a Spartan-6 board

Kind
: existing-core

Cost
: a Pipistrello-class board, price not found

Effort
: days to boot what exists; no PCIe version

Latency
: none to the host: it is a whole machine, not a coprocessor

Link
: none

Proves
: that the Lisp Machine runs again - as a museum piece, not as help to a modern CPU

State
: boots a load band, per its README; last commit date not shown

Step
: 0

Sources
: cpus-caddr

Checked on
: 2026-12-07


<a id="reduceron-core"></a>
### Reduceron: graph reduction for a lazy functional language on an FPGA

Kind
: existing-core

Cost
: 0 USD for the code; a Virtex-5-class board

Effort
: months: dormant since 2010

Link
: none

Toolchain
: vendor-only

Proves
: already measured: 4.1x slower than GHC -O2 on a PC across 16 programs

State
: research, dormant since 2010

Step
: 0

Sources
: reduceron-2012

Checked on
: 2026-12-07


<a id="gc-near-memory"></a>
### A tracing-GC unit beside the memory controller

Kind
: existing-core

Cost
: not buyable: research silicon on FPGA, needs the CPU's own chip

Effort
: a chip design

Latency
: on the chip, beside memory: no link to cross

Link
: on-chip-axi

Proves
: already measured: marking 4.2x faster than an in-order CPU in 18.5% of its area - the one modern gain for Lisp hardware, and it is inside the CPU

State
: research, ISCA 2018

Step
: 0

Sources
: maas-hwgc-2018

Checked on
: 2026-12-07


<a id="alveo-or-cxl"></a>
### A datacenter card (AMD Alveo U55C) or a CXL FPGA kit, a coherent peer to the CPU's caches

Kind
: datacenter-card

Cost
: 4747 USD, 24 weeks lead time (Alveo U55C); CXL kits: price not found

Price on
: 2026-12-07

Effort
: months; needs a server CPU for CXL

Latency
: PCIe as above; CXL can be cache-coherent

Link
: pcie

Toolchain
: vendor-only

Proves
: whether cache coherence can carry events to a device; no consumer board with CXL was found

State
: sold to datacenters

Step
: 0

Sources
: alveo-u55c

Checked on
: 2026-12-07


<a id="jlcpcb-board"></a>
### A custom PCIe board made at JLCPCB: 6-layer impedance-controlled PCB, BGA Artix-7, gold fingers

Kind
: custom-board

Cost
: no quote taken; the FPGA alone 197 USD (Avnet); a first batch of five estimated at 300-800 USD, not a quote

Price on
: 2026-12-07

Effort
: months of layout, bring-up and re-spins; the one open attempt found (PCIeDMA) was never ordered

Latency
: the same PCIe as the bought board

Link
: pcie

Toolchain
: partly-open

Proves
: only that we can make a board: it adds nothing a bought FPGA board would not show

State
: possible at JLCPCB (6-layer, X-ray on BGA, ENIG edge fingers); no finished open PCIe FPGA board made there was found

Step
: 4

Sources
: jlcpcb-6-layer, eggsampler-pciedma, xc7a100t-avnet

Checked on
: 2026-12-07


<a id="genera-emulated"></a>
### The Lisp Machine as software: Portable Genera, the CADR emulator

Kind
: software

Cost
: 0 USD for the emulators; Genera's licence is proprietary

Effort
: days

Latency
: native calls, nanoseconds

Link
: on-core

Toolchain
: none

Proves
: that what the Lisp Machine gave - the whole system live and inspectable - was software, not its chip

State
: Portable Genera 2.0 (2021) on x86-64 and Arm64

Step
: 0

Sources
: portable-genera

Checked on
: 2026-12-07


<a id="arm-wfe-own-events"></a>
### An ARM core's own events: LDXR on a cache line, then WFE - woken when another core or a coherent master clears the exclusive monitor (WFET adds a timeout on ARMv8.7)

Kind
: cpu-own

Cost
: 0 USD on any ARM board or phone we hold

Price on
: 2026-12-07

Effort
: days: the same Rust measure as on x86

Latency
: not known yet

Link
: on-core

Toolchain
: none

Proves
: whether an ARM core is told of a write in hardware, as MWAITX does on x86 - and on the phones too

State
: WFE usable from user space on Linux (nTWE set); WFET behind HWCAP2_WFXT; the Pi 5 and RK3588 Cortex-A76 have WFE only (unverified)

Step
: 1

Sources
: linux-arm64-sysreg, arm-wfe-monitor-lkml

Checked on
: 2026-12-07


<a id="pi5-or-rock5-m2-fpga"></a>
### A Raspberry Pi 5 (PCIe 2.0 x1 on its FPC connector) or a Rock 5B (RK3588, PCIe 3.0 x4 M.2), or a CM4/CM5 on its open carrier, with an M.2 Artix-7 card

Kind
: arm-board

Cost
: Pi 5 raised 2 February 2026, today's price not known; Rock 5B+ 16GB 119.40 USD; CM5 from 45 USD at launch; plus the card (LiteFury 109 USD)

Price on
: 2026-12-07

Effort
: weeks: the PC path on a cheaper ARM host

Latency
: PCIe: about 1 us; about 400 MB/s measured on the Pi 5

Link
: pcie

Toolchain
: partly-open

Proves
: the same as the PC's FPGA board, on ARM - nothing the PC path would not

State
: done by others: an Artix-7 accelerator on a Pi 5 (2024)

Step
: 0

Sources
: pi5-fpga-accelerator, rpi-price-rises-2026, rock-5b-plus, litefury-board

Checked on
: 2026-12-07


<a id="zynq-7000-pynq"></a>
### A SoC with ARM cores and FPGA fabric on one chip: PYNQ-Z2 (Zynq-7020), with openXC7

Kind
: soc-fpga

Cost
: 129 USD (PYNQ-Z2); Zybo Z7-20 430.92 USD

Price on
: 2026-12-07

Effort
: weeks: an AXI block that writes a result into the cores' cache over ACP and wakes a WFE

Latency
: no published figure for Zynq-7000; on Zynq UltraScale+ a CPU read of the fabric 590 ns, a fabric write into L2 under 100 ns

Link
: on-chip-axi

Toolchain
: partly-open

Proves
: whether fabric beside the cores can tell them of a change in under 100 ns, waking a WFE - the cheapest on-chip test, and the only one with open tools

State
: openXC7 builds its fabric; PCIe and transceivers still open (FOSDEM 2025)

Step
: 2

Sources
: pynq-z2, openxc7-zynq-fosdem25, nappi-zynqmp-latency-2026

Checked on
: 2026-12-07


<a id="kria-zynqmp"></a>
### Zynq UltraScale+ on a SoM with its carrier: Kria KV260 or KR260

Kind
: soc-fpga

Cost
: 249 / 349 USD

Price on
: 2026-12-07

Effort
: weeks, with Vivado (no open flow)

Latency
: CPU read of the fabric 590 ns (to 1.07 us); fabric write into L2 over ACP under 100 ns per 64 bytes; interrupt at most about 800 ns

Link
: on-chip-axi

Toolchain
: vendor-only

Proves
: the same as the PYNQ-Z2 on a part whose latencies are published, and whether a coherent (HPC or ACP) write clears the monitor and wakes WFE

State
: sold; measured by CERN, 29 May 2026

Step
: 0

Sources
: kria-kv260, nappi-zynqmp-latency-2026

Checked on
: 2026-12-07


<a id="cyclone-v-soc"></a>
### Cyclone V SoC (DE10-Nano) or Agilex 5 SoC (DE25-Nano): ARM cores and fabric on one chip

Kind
: soc-fpga

Cost
: DE10-Nano 225 USD; DE25-Nano 248 USD (September 2025)

Price on
: 2026-12-07

Effort
: weeks; Quartus, or the experimental open Mistral flow for Cyclone V

Latency
: on-chip AXI bridges; no published figure found

Link
: on-chip-axi

Toolchain
: partly-open

Proves
: the on-chip test on Intel's parts

State
: Mistral with nextpnr: experimental, blinky tested

Step
: 0

Sources
: de10-nano

Checked on
: 2026-12-07


<a id="riscv-soc-fpga"></a>
### RISC-V cores and fabric on one chip: PolarFire SoC (BeagleV-Fire, Icicle kit) or Gowin GW5AST (Tang Mega 138K Pro)

Kind
: soc-fpga

Cost
: BeagleV-Fire 149 USD; Icicle 402.90 USD; Tang Mega 138K Pro about 195 USD (2023)

Price on
: 2026-12-07

Effort
: weeks, with Libero or Gowin EDA; no open flow today

Latency
: on-chip; no published figure found

Link
: on-chip-axi

Toolchain
: vendor-only

Proves
: that the on-chip path is not locked to ARM; Gowin GW5A may gain an open flow (Apicula, NLnet-funded, in progress)

State
: sold; open tools not ready

Step
: 0

Sources
: beaglev-fire, tang-mega-138k

Checked on
: 2026-12-07


<a id="ice40-ecp5-addon"></a>
### A small FPGA on SPI, GPIO or USB, with fully open tools: iCEBreaker, pico-ice (RP2040 + iCE40), ULX3S (ECP5)

Kind
: small-fpga

Cost
: pico-ice 35 USD; pico2-ice 49.99 USD; iCEBreaker 79.95 USD; ULX3S 85F 235 USD

Price on
: 2026-12-07

Effort
: days to learn; Yosys and nextpnr end to end

Latency
: SPI or USB: microseconds and up, slower than PCIe

Link
: spi

Toolchain
: open

Proves
: how an event block is written in an open flow - learning, not speed

State
: mature open flows (Yosys, nextpnr-ice40, Project Trellis)

Step
: 0

Sources
: icebreaker, ulx3s

Checked on
: 2026-12-07


<a id="phone-sized-fabric"></a>
### An event or Lisp fabric in a phone-sized device: Precursor (the FPGA is the SoC), or a link from the phones we work on (google-walleye MSM8998, xiaomi-surya SM7150)

Kind
: phone-sized

Cost
: Precursor about 862 CAD (Mouser, undated, unverified); our phones: no reachable link

Effort
: beyond one person: a phone board's PCIe or SPI is not routed anywhere reachable

Latency
: not known

Link
: none

Toolchain
: partly-open

Proves
: nothing reachable now; on a phone the core's own WFE is the event hardware at hand

State
: devices with an FPGA make it the whole system (Precursor) or a fixed camera bridge (Lattice CrossLink); MSM8998 has a PCIe node in mainline, routing unknown

Step
: 0

Sources
: precursor, msm8998-pcie

Checked on
: 2026-12-07
