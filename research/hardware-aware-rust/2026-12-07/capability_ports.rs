// The failing test of hardware-aware-rust: a hardware capability is a need of the tree, and the adapter a program
// takes for it is a provider asked of its owner - the CPU for an instruction-set extension, the kernel for a device -
// best first, with a fallback every machine has always last, and the choice told: which adapter, who said the
// capability is there, why the better ones were passed over.
//
// The needs are this base's rows under run-instructions (tad q program-needs: compute-in-vectors, cipher-in-hardware,
// bit-instructions, wait-on-a-write). The providers are read live: the CPU's own answer through cpuid as std::arch and
// std_detect give it (on ARM, the kernel's auxv HWCAP), never parsed from /proc/cpuinfo's text.
//
// On the author's desktop (AMD Ryzen 5 3600, Zen 2, 2026-12-07, dispatch-run.txt) one sum took 736 us scalar, 181 us
// with SSE2 and 44 us with AVX2 - the adapter matters 16.8x - and every crate that wants it asks the CPU on its own
// (std_detect, cpufeatures, memchr's own probe). Nothing answers "which adapters does this machine get, and why".
//
// Fails today: no `os_data::needs` (the os-data reader, the-os-described-as-data; providers-of-a-need is its first
// step), and no `choose`.

use os_data::needs::{choose, providers, Owner, Provider};

const CAPABILITY_NEEDS: [&str; 4] = ["compute-in-vectors", "cipher-in-hardware", "bit-instructions", "wait-on-a-write"];

#[test]
fn every_capability_need_has_a_fallback_every_machine_has_and_it_comes_last() {
    for need in CAPABILITY_NEEDS {
        let ps: Vec<Provider> = providers(need).expect("a need of the tree is always answered");
        let last = ps.last().expect("never empty: the fallback is always there");
        assert_eq!(last.owner, Owner::Everywhere, "{need}: the core runs on any machine, so its absence never blocks");
        assert!(ps.iter().all(|p| p.observed_from.is_some()), "{need}: how each provider was asked is said");
    }
}

#[cfg(target_arch = "x86_64")]
#[test]
fn the_cpu_is_asked_and_agrees_with_cpuid() {
    let vectors = providers("compute-in-vectors").expect("answered");
    let offered = |f: &str| vectors.iter().any(|p| p.owner == Owner::Cpu && p.name == f);
    // The reader asks the CPU; it must say exactly what cpuid says, both ways.
    assert_eq!(offered("avx2"), std::arch::is_x86_feature_detected!("avx2"));
    assert_eq!(offered("avx512f"), std::arch::is_x86_feature_detected!("avx512f"));
    assert!(offered("sse2"), "sse2 is in every x86-64 CPU: the baseline adapter is always offered");
}

#[test]
fn the_choice_is_told_who_and_why() {
    let c = choose("compute-in-vectors").expect("a choice is always made: at worst the fallback");
    assert!(!c.adapter.is_empty());
    assert!(c.said_by.is_some() || c.owner == Owner::Everywhere, "who said the capability is there: cpuid, auxv, the kernel");
    assert!(!c.why.is_empty(), "why this adapter, and why each better one was passed over");
    #[cfg(target_arch = "x86_64")]
    if std::arch::is_x86_feature_detected!("avx2") && std::arch::is_x86_feature_detected!("fma") {
        assert_eq!(c.adapter, "avx2", "the best the machine offers is taken");
    }
}
