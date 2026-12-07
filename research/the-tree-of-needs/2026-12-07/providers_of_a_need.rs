// The failing test of the-tree-of-needs: one step away means one question - "what on this machine provides need N?" -
// answered from the owners that already declare what they provide, never typed by hand and never parsed from a
// tool's printed output. The needs are this base's rows (tad q program-needs); the providers are read live:
// Wayland globals from wl_registry, DRM connectors and modes from sysfs, portal interfaces from D-Bus
// introspection, libraries from pacman's database and pkg-config's .pc files, units from systemd's varlink or bus.
//
// On the author's machine (CachyOS, KDE Plasma on Wayland, 2026-12-07, measures-cachyos.txt) the rows for
// know-the-screen and secure-channel were filled by hand from commands; a reader that answers this test makes
// them a query. Today none does: man -k, pkg-config, ldconfig, busctl, osquery and AppStream are keyed by names,
// files or apps, none by a need (needs-not-findable-2026-12-07).
//
// Fails today: no `os_data::needs` (the os-data reader, the-os-described-as-data).

use os_data::needs::{providers, Provider, Owner};

#[test]
fn a_need_is_answered_by_its_providers_read_from_their_owners() {
    // The floor answers once: the kernel.
    let time: Vec<Provider> = providers("know-time").expect("a need of the tree is always answered: zero or more rows");
    assert!(time.iter().any(|p| p.owner == Owner::Kernel), "clock_gettime is the kernel's");

    // Know the screen: the compositor's globals and the kernel's modes, each with the owner that said so.
    let screen = providers("know-the-screen").expect("answered");
    for p in &screen {
        assert!(matches!(p.owner, Owner::Kernel | Owner::WaylandGlobal(_) | Owner::Package(_)),
            "a provider is named by its owner: the kernel, a Wayland global, or a package - never by a parsed listing");
        assert!(p.observed_from.is_some(), "how it was asked is said, so it can be asked again");
    }
    if std::env::var("WAYLAND_DISPLAY").is_ok() {
        assert!(screen.iter().any(|p| p.owner == Owner::WaylandGlobal("wl_output".into())),
            "on Wayland, wl_output is a provider of know-the-screen");
    }

    // Duplicates are counted, not hidden: on 2026-12-07 six TLS libraries were installed here.
    let tls = providers("secure-channel").expect("answered");
    assert!(tls.iter().all(|p| matches!(p.owner, Owner::Package(_))), "a library is known by the package that owns it");
    if std::path::Path::new("/usr/lib/libgnutls.so").exists() && std::path::Path::new("/usr/lib/libssl.so").exists() {
        assert!(tls.len() >= 2, "gnutls and openssl both provide secure-channel; both are named");
    }

    // A need nobody here provides is said, not omitted.
    let paper = providers("on-paper").expect("answered, even when empty");
    if !std::path::Path::new("/usr/lib/libcups.so").exists() {
        assert!(paper.iter().all(|p| p.owner != Owner::Package("cups".into())));
    }
}
