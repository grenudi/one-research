Material for the question idea-koyaanisqatsi (2026-12-07): the measures taken on the author's machine and the failing
test handed on. The page docs/idea-koyaanisqatsi.md quotes these files; the rows (tad q symptoms, tad q about --subject
idea-koyaanisqatsi) say what each finding is. The three surveys behind it (symptoms, cause, the world) were read-only
research; their findings are the rows, their sources in tad q row.

- `measures-cachyos.txt` - read-only counts on the CachyOS lab machine, 2026-12-07, with the commands that took them:
  packages, container images, language managers' trees, cargo and Go caches (versions per crate), copies of zlib,
  OpenSSL and SQLite and whether pacman owns them, Chromium copies (chrome_100_percent.pak) and their size, /etc by
  extension, systemd units against init scripts. Permission errors of the /etc walk are left out; nothing else edited.
- `bundled_copy_is_drift.rs` - the failing test: the os-data reader names each copy a program carries of what a
  distro package provides, with carrier, provider and how it is known; the Chromium carried by claude-desktop beside
  the distro's electron packages must be named. It fails today: no `os_data::drift::bundled_copies`.
- `linux-phone-oco-upstreaming.txt` - added after the author's later turns: linux-phone-oco's memory (repository docs
  at origin/main 053404b), read through its own queries on 2026-12-07 - upstreaming counts per upstream, the
  upstreams and their forks, items by state for our tools and for the world's projects, the carried topics, what
  each unsent item waits on, and its records on giving back by distro and on licences. Read-only; nothing edited.
- The rhizome's own texts were read on 2026-12-07 for the fourth turn: the gist Rhizome-1.md (`gh api
  gists/82dfa243bab78516bee4424096516c94`, 80 KB, updated 2026-08-01) and rhizome-oco/rhizome at origin/main bfb1da4;
  they are cited as sources rhizome-gist and rhizome-manifesto, not copied here.
- `measures-web-layer.txt` - added for the author's browsers and VMs turn: read-only counts of the layers above the OS
  on the same machine, 2026-12-07 - one web frontend's node_modules (packages, size, names in two versions), the npm
  cache, JavaScript runtimes and browsers installed, JVMs and .NET, browser engines on disk by kind, container images.
