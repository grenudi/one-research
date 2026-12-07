// The failing test of event-based-model.
//
// The first step is one question a program or a person can ask: "who acts on this state now?" - who holds the file
// open, for reading or writing, who locks it, who watches it, who maps it. The answer is read from the kernel's own
// records, which already keep each of those with a pid:
// - /proc/locks: locks and waiters
// - /proc/PID/fd and fdinfo: opens, their mode, and inotify watches by inode
// - /proc/PID/maps: mappings
// It is never parsed from lsof's or fuser's printed output.
//
// Today no single query joins them. A person met by a stall sees nothing, and killing a process is the one-off left.
//
// Measured on the author's desktop (CachyOS, 2026-12-07, measures-cachyos.txt):
// - 77 locks, every one with a holder;
// - 10670 files held open, 679 of them for writing;
// - 64 inotify instances.
// No view says who acts on one given file.
//
// What it does not answer, and the later steps:
// - why. Only the writer can state why (changes-told-who-why-lost-2026-12-07). Why comes when the owner of a state
//   records its changes as rows (backlog a-change-says-who-and-why).
// - since when. No /proc record keeps an open's time; it is said "not known", never guessed.
//
// Fails today: there is no `os_data::acts_on`, in the os-data reader (the-os-described-as-data).

use os_data::acts_on::{acting_on, Act, Known};
use std::fs::OpenOptions;
use std::os::fd::AsRawFd;

#[test]
fn who_acts_on_a_file_is_answered_from_the_kernels_records() {
    let path = std::env::temp_dir().join("event-based-model-who-acts-on");
    let file = OpenOptions::new().create(true).write(true).open(&path).unwrap();
    // An advisory lock that /proc/locks records with our pid.
    assert_eq!(unsafe { libc::flock(file.as_raw_fd(), libc::LOCK_EX) }, 0);

    let me = std::process::id();
    let acts = acting_on(&path).expect("a path that exists is always answered: zero or more acts");

    // Our open for writing, and our lock, each with who and how it was known.
    assert!(acts.iter().any(|a| a.pid == me && a.act == Act::OpenWrite && a.known == Known::ProcFd));
    assert!(acts.iter().any(|a| a.pid == me && a.act == Act::Lock && a.known == Known::ProcLocks));

    // Who is named as a program, not only as a number.
    assert!(acts.iter().all(|a| !a.program.is_empty()));

    // What the kernel does not keep is said, never invented.
    assert!(acts.iter().all(|a| a.since.is_none() && a.why.is_none()));
}
