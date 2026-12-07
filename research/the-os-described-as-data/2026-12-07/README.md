# The OS described as data - material of 2026-12-07

What the research `os-description-stack-2026-12-07` rests on, kept so each count can be made again. Everything here
was run on the lab machine (Arch, CachyOS kernel, systemd 262, tad 0.8.0 with DuckDB 1.5.5), read-only.

- `scale/` - tad at 1k, 10k, 50k, 100k and 500k rows: the declaration (`tables.toml`: nodes, packages, units that
  name their host, package and the unit they want), the one-off generator (`gen.sh N DIR`, jq), the named
  recursive query (`queries/wanted-by.sql`: every unit that wants a unit, through others, with host and package)
  and the timings (`times.txt`: wall seconds and peak KB, three runs each, `time` in zsh).
- `probe/joins/` - the failing test: what the OS description needs of tad that 0.8.0 lacks - a reference into
  another base, a table that is its owner's answer read live, a reference in a list. `tad check` there must say
  all is well; today it reports 5 problems.
- `probe/dangling-list/` - the second failing test: a list naming a missing row must be refused by that element;
  today the whole list's text is compared (2 problems, neither naming `u-missing`).
- `osquery.txt` - osquery 5.23.1 as the read side on this machine: its tables, the pacman table upstream, the Rust SDKs, one timing.
- `machine-counts.txt` - how many facts this desktop declares and how many its owners hold.

## Scale, read off times.txt

| rows | tad check | named recursive query | tad set (one row) | data/ on disk |
|---|---|---|---|---|
| 1 010 | 0.01 s, 5 MB | 0.05 s | 0.01 s | 60 KB |
| 10 010 | 0.06 s, 9 MB | 0.10 s | - | 548 KB |
| 50 010 | 0.27 s, 29 MB | 0.33 s | - | 2.8 MB |
| 100 010 | 0.54 s, 54 MB | 0.63 s | 0.75 s | 5.5 MB |
| 500 010 | 2.75 s, 260 MB | 2.6 s | 3.7 s | 29 MB |

Linear: about 5.4 microseconds a row to check, and the query is dominated by loading the JSON into DuckDB.
A dangling reference among 100k rows is found and named (`units: wants 'u-6' names nothing in units`).
