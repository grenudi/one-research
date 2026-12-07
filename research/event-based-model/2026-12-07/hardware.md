# Hardware: does it tell, or is it asked? (read 2026-12-07, read-only survey)

What a researcher found when it tested the author's claim that hardware is "not based on loops and clocks, but actual
propagated calls and subscribers". Each fact names where it was read.

**Verdict.** Half right. Hardware has real event mechanisms: a device can signal by writing to memory, and a core can
sleep until a given memory location is written. But almost all hardware still runs on clocks, and where events
arrive very fast the fastest systems turn them off and poll. No hardware event carries a "why". A "who" exists in a
few places, but only as a bus address or an owner state, never as a reason.

## What holds
- **An interrupt can be a memory write.** An MSI is a write from the device to a special address, and that write
  raises the interrupt. MSI-X allows up to 2048 vectors per device. https://docs.kernel.org/PCI/msi-howto.html
- **A core can wait for a write.**
  - On x86, MONITOR arms an address range, and MWAIT sleeps until a store to that range. https://www.felixcloutier.com/x86/mwait
  - UMONITOR and UMWAIT do the same from user level, with a deadline that the OS caps. https://www.felixcloutier.com/x86/umwait
  - On ARM, LDXR+WFE waits until another core's store clears the exclusive monitor. Linux builds
    `smp_cond_load_acquire` on it.
    https://lore.kernel.org/lkml/tip-03e3c2b7edbe1e8758196b2c7843333eb328063d@git.kernel.org/T/
  - A lost wake-up was reported in 2026; whether it is settled is not known yet.
    https://lkml.iu.edu/hypermail/linux/kernel/2603.3/04084.html
- **Doorbells and completions.**
  - In virtio, the driver notifies the device of available buffers. The device's notifications back are mostly
    interrupts, and either side can switch the other's notifications off (NO_INTERRUPT, EVENT_IDX).
    https://docs.oasis-open.org/virtio/virtio/v1.2/csd01/virtio-v1.2-csd01.html
  - In NVMe, the host writes a doorbell. The controller writes a completion whose phase bit flips, and may also
    interrupt. https://spdk.io/doc/nvme.html https://wiki.osdev.org/NVMe
- **Cache coherence is hardware telling the others.** When one cache writes a line, the other copies are invalidated
  by messages. MESI keeps two state bits per block and no global tables (Papamarcos & Patel, ISCA 1984).
  https://www.csl.cornell.edu/courses/ece5750/papamarcos.isca84.pdf
  Snooping and directory protocols are compared in the Primer (2nd ed., 2020).
  https://pages.cs.wisc.edu/~markhill/papers/primer2020_2nd_edition.pdf
- **Clockless circuits have shipped:**
  - Sutherland's Micropipelines (CACM 1989). https://cacm.acm.org/research/micropipelines
  - Caltech's asynchronous microprocessor (1989). https://resolver.caltech.edu/CaltechAUTHORS:20161130-144153368
  - The ARM996HS, at about 35% of the clocked core's power.
    https://www.design-reuse.com/news/12539/arm-handshake-solutions-clockless-processor-real-time-chip-designs.html
  - Fulcrum's switches; Intel bought Fulcrum in 2011.
    https://www.intc.com/news-events/press-releases/detail/640/intel-to-acquire-fulcrum-microsystems
- **Neuromorphic chips are event-driven.**
  - Loihi is fully asynchronous (Davies 2018). https://www.gwern.net/doc/ai/scaling/hardware/2018-davies.pdf
  - TrueNorth runs a 30 fps video demo on 63 mW (Merolla 2014).
    https://ui.adsabs.harvard.edu/abs/2014Sci...345..668M/abstract
- **Dataflow lives inside every out-of-order core.** Tomasulo (1967) introduced the scheme: an instruction fires when
  its operands arrive, inside a clocked pipeline. https://www.cs.virginia.edu/evans/greatworks/tomasulo.pdf

## What is wrong or oversimplified
- **"Not on clocks" is wrong for almost all hardware.** Clocked design dominates because every commercial tool and
  every course assumes it (Sutherland, "The Tyranny of the Clock", 2012).
  https://eng.auburn.edu/~uguin/teaching/READING/E6200/Sutherland_Tyranny_o_Clock.pdf
- **Even Loihi keeps global time steps,** advanced by barrier messages. The common compromise is GALS: clocked
  islands that talk to each other asynchronously (Chapiro 1984). https://apps.dtic.mil/sti/tr/pdf/ADA154624.pdf
- **At high rates, being told loses to asking.**
  - Interrupt-only systems fall into receive livelock (Mogul & Ramakrishnan 1996).
    https://pdos.csail.mit.edu/6.828/2019/readings/mogul96usenix.pdf
  - Linux NAPI polls with interrupts masked. https://docs.kernel.org/networking/napi.html
  - io_uring IOPOLL and SQPOLL busy-wait. https://man7.org/linux/man-pages/man2/io_uring_setup.2.html
  - SPDK must poll. https://spdk.io/doc/nvme.html
  - On this machine, both are off: NVMe poll queues = 0, busy_poll = 0 (measures-cachyos.txt).
- **Being told costs.** False sharing means the same cache line is reloaded over and over.
  https://docs.kernel.org/kernel-hacking/false-sharing.html
- **Dataflow machines lost on three costs:** the operand matching store, overhead per instruction, and no locality
  (Arvind & Nikhil 1990; Gurd 1985).
  https://csg.csail.mit.edu/pubs/memos/Memo-271/Memo271IEEE.pdf
  https://courses.cs.washington.edu/courses/csep548/05sp/gurd-cacm85-prototype.pdf
- **Hardware transactional memory was withdrawn.**
  - Intel TSX is off by default after TAA, and RTM is forced to abort since 2021.
    https://docs.kernel.org/admin-guide/hw-vuln/tsx_async_abort.html
    https://www.intel.com/content/www/us/en/support/articles/000059422.html
  - POWER10 removed it, and Linux dropped it in 5.10.
    https://lore.kernel.org/linuxppc-dev/20200827035529.900-1-jniethe5@gmail.com/t/
- **Clocks stay where time is the point.**
  - The scheduler tick stays: one CPU always keeps it, and about 1 Hz remains even on NO_HZ_FULL CPUs. This machine
    has NO_HZ_FULL=y and HZ=1000. https://docs.kernel.org/timers/no_hz.html
  - DRAM refresh runs on time. The tREFI figure is not checked.

## Who, when, why in hardware
- **Who: sometimes, as a bus address.** A PCIe request carries a Requester ID. VT-d can check the source ID of an
  MSI, but a bridge replaces it with its own.
  https://www.intel.com/content/www/us/en/docs/programmable/823097/24-3/tlp-id-generation.html
- **Who: in coherence, only as owner state.** A cache line's state, or a directory's owner and sharers. Neither says
  which program made the change.
- **When: no hardware event carries a timestamp.**
- **Why: never.** Who and why have to be added in software.
