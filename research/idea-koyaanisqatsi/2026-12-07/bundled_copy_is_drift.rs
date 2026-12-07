// The failing test of idea-koyaanisqatsi: a distro speaks for itself when it can say, of the software on it, which
// copies a program carries of something the distro already provides - the first symptom (duplicated libraries)
// asked as a query, not found by hand. It asks the owners - pacman's database for who owns each file and what
// each package provides, the ELF headers for each shared object's soname, the program's declared needs (argenv,
// a-script-that-declares-its-needs) for what it says it takes - and never parses a listing.
//
// On the author's machine (CachyOS, 2026-12-07, measures-cachyos.txt) five Chromium copies stood side by side:
// electron42 and electron43 as distro packages, and claude-desktop, vscodium and winboat each carrying its own.
// A reader that answers this row set makes the measure a query; today none does: osquery has file and
// deb/rpm/pacman package tables but no relation from a file to "a copy of what package P provides", and no
// distro tool reports a bundled copy (Debian keeps embedded-code-copies by hand; Fedora's Provides: bundled(...)
// is declared by the packager, not observed).
//
// Fails today: no `os_data::drift::bundled_copies` (the os-data reader, the-os-described-as-data).

use os_data::drift::{bundled_copies, BundledCopy, Evidence};

#[test]
fn a_copy_a_program_carries_of_what_the_distro_provides_is_named_with_its_provider() {
    let copies: Vec<BundledCopy> = bundled_copies().expect("the read side answers: zero or more rows, never a guess");

    // Every row names the carrier, the file, and the distro package that provides the same thing.
    for c in &copies {
        assert!(c.carrier_package.is_some() || c.carrier_path.starts_with("/opt") || c.carrier_path.starts_with("/home"),
            "a copy is carried by a package, or by something no package owns - which is itself said");
        assert!(!c.provided_by.is_empty(), "a copy is only drift when the distro provides the same thing");
        assert!(matches!(c.evidence, Evidence::Soname(_) | Evidence::SameContentHash | Evidence::DeclaredBundled(_)),
            "how it is known is said: by soname, by identical content, or by a packager's bundled() declaration");
    }

    // The case measured on 2026-12-07: a desktop app carrying Chromium where the distro packages Electron.
    if std::path::Path::new("/usr/lib/claude-desktop/chrome_100_percent.pak").exists() {
        assert!(copies.iter().any(|c| c.carrier_path.starts_with("/usr/lib/claude-desktop")
                                   && c.provided_by.iter().any(|p| p.starts_with("electron"))),
            "claude-desktop's bundled Chromium is named, with the electron packages that provide one");
    }
}
