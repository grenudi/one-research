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

Proves
: whether a task that crosses the link once per batch (a whole heap trace, a queue of events) gets faster than on the CPU

State
: sold; open toolchain support (openXC7) is young

Step
: 2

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

Proves
: only that we can make a board: it adds nothing a bought FPGA board would not show

State
: possible at JLCPCB (6-layer, X-ray on BGA, ENIG edge fingers); no finished open PCIe FPGA board made there was found

Step
: 3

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
