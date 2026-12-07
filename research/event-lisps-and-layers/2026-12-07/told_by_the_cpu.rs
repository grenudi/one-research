//! The failing test of event-lisps-and-layers (backlog cpu-told-measured): a write to a shared cell wakes the one
//! waiting on it, told by the CPU's own event hardware (MONITORX/MWAITX on this AMD desktop, UMONITOR/UMWAIT on
//! Intel, LDXR then WFE on an ARM core), and the change says who wrote it. It fails today: there is no `one_events` - nothing of ours waits on a
//! write in hardware, every Lisp measured polls in software, and no number for the wake on this machine is known.
//! When it passes, the first step of the hardware sequence is measured, and an FPGA board is weighed against it.
use std::sync::atomic::{AtomicU64, Ordering};
use std::time::{Duration, Instant};

#[test]
fn a_write_wakes_its_waiter_in_hardware_and_says_who() {
    let cell = AtomicU64::new(0);
    let mut wakes = Vec::with_capacity(1000);
    std::thread::scope(|s| {
        for i in 1..=1000u64 {
            let watch = one_events::watch(&cell); // armed on the cell's cache line, no polling loop
            let writer = s.spawn(|| {
                let at = Instant::now();
                one_events::write(&cell, i, "told_by_the_cpu"); // the why travels with the change
                at
            });
            let change = watch.wait(Duration::from_millis(10)).expect("told within 10 ms");
            let written = writer.join().unwrap();
            assert_eq!(change.new, i);
            assert_eq!(change.why, "told_by_the_cpu");
            assert!(change.by.is_some(), "a change says who wrote it");
            wakes.push(change.seen_at.duration_since(written));
        }
    });
    wakes.sort();
    let median = wakes[wakes.len() / 2];
    assert!(median < Duration::from_micros(2), "median wake {median:?}: no faster than a PCIe round trip");
    assert_eq!(cell.load(Ordering::Acquire), 1000);
}
