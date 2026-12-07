// The failing test for the lab-tools systemd crate (not yet made): an actor's declared need, bound to a provider,
// is what the running actor sees; rebinding it while the actor runs changes what it sees, without a restart.
// It asks the owners - systemd for the unit and its main PID, the kernel for the actor's own mount table - and
// never parses text: the crate's `actor_view` answers rows (actor, path, provider) from /proc/PID/mountinfo.
//
// Fails today: no crate, no `Binding` row, no `actor_view` table (osquery has none: process_namespaces gives ids only).

use lab_systemd::{Actor, Binding, Provider};

#[test]
#[ignore = "needs root on a test machine: run by the lab keeper"]
fn rebinding_a_need_changes_what_the_running_actor_sees_without_restart() {
    let actor = Actor::start_transient("actor-view-probe", &["/usr/bin/sleep", "60"])
        .with_need("/etc/probe.conf")
        .bound(Binding::to(Provider::file("/var/lib/probe/real.conf")))
        .run()
        .expect("the unit starts with its need bound");
    let pid = actor.main_pid();

    let seen = actor.view().provider_of("/etc/probe.conf").expect("the actor sees its need");
    assert_eq!(seen, Provider::file("/var/lib/probe/real.conf"));

    actor.rebind("/etc/probe.conf", Binding::to(Provider::file("/var/lib/probe/mock.conf")))
        .expect("systemd binds the mock into the running namespace");

    assert_eq!(actor.main_pid(), pid, "no restart");
    assert_eq!(actor.view().provider_of("/etc/probe.conf").unwrap(), Provider::file("/var/lib/probe/mock.conf"));
}
