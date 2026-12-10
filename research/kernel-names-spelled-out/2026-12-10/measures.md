# The measures, counted 2026-12-10

Counted on grenudi/kernel-names-spelled-out at 16124a7 (the abbreviated driver, byte for byte the one in
linux-phone-oco/linux at tag int/walleye/proven/v7.3/4, commit 1beffe6e1dd8; and the spelled-out one),
built out of tree against a tree at that tag with proven-4's kernel.config (`olddefconfig` changed only
CONFIG_RUSTC_VERSION, the host's rustc) and clang 23.1.5, the compiler proven-4 names.

## 1. Same machine code

`KERNEL_TREE=... cargo test` - `the_spelled_out_driver_is_the_same_machine_code_as_the_abbreviated_one`
passes: every SHF_ALLOC section's bytes (the build id left out) and every relocation into them, a target
said as the kernel symbol it names or the section and offset it points into.

| Control | Result |
|---|---|
| verbatim copy built in the other directory | equal (the path enters no loaded byte) |
| one delay changed, 120 to 121 ms | `.text: bytes differ (lengths 1364 and 1364, first differing byte 692)` |
| one byte or one relocation addend flipped in memory | found (test `a_changed_byte_or_relocation_is_found`) |
| the abbreviated build against the module proven-4 ships (its ramdisk) | only `.modinfo` differs: the shipped one says `intree=Y` and `depends=drm,backlight`, ours no intree and an empty depends (no Module.symvers for an out-of-tree build) |

The module's file, name, vermagic (`7.3.0-proven-4 SMP preempt mod_unload aarch64`) and aliases
(`of:N*T*Csamsung,s6e3fa5`, `...C*`) are the same in both builds. What does change in the .ko: the symbol
and string tables (the names), the debug sections, the build id, and modpost's
`__mod_device_table__kmod_panel_samsung_s6e3fa5__of__<table name>` - read only at build time.

## 2. The text

`wc`, and awk with a tab counted as 8 columns, on each `panel-samsung-s6e3fa5.c`:

| | abbreviated | spelled out |
|---|---|---|
| lines | 265 | 265 |
| characters | 7,453 | 14,559 (+95%) |
| words (wc -w) | 831 | 831 |
| longest line, columns | 95 | 218 |
| lines over 80 columns | 8 | 96 |
| lines over 100 columns | 0 | 61 |
| lines the rename touched | - | 124 |
| the driver's own distinct names | 28 | 28 |
| their mean length, characters | 10.3 | 49.1 |
| the longest | `s6e3fa5_bl_update_status`, 24 | `r_ssp_dsid__registration__samsung_s6e3fa5_panel__display_serial_interface_driver`, 80 |
| names past C11's 63 significant characters for internal identifiers | 0 | 5 (clang reads them whole) |

The spelled-out text is as clang-refactor left it: no line was rewrapped.

## 3. checkpatch

`perl $KERNEL_TREE/scripts/checkpatch.pl --no-tree --strict --terse --show-types -f FILE`:

| | errors | warnings | checks |
|---|---|---|---|
| abbreviated | 0 | 0 | 0 |
| spelled out | 0 | 0 | 64: LONG_LINE 60, PARENTHESIS_ALIGNMENT 3, LONG_LINE_STRING 1 |

checkpatch has no rule on a name's length or on `__` inside a name.

## 4. The rename, by tool

`cargo run --bin spell-out-names -- now`: 45 renames (28 distinct new names; a local renamed once per
function it is declared in) applied by `clang-refactor local-rename`, bottom up by declaration, over a
compilation database written from kbuild's own `.panel-samsung-s6e3fa5.o.cmd`. clang-refactor renamed
fields inside macro arguments (`container_of(..., panel)`, `devm_drm_panel_alloc(..., panel, ...)`); by a
selection it renamed a C structure tag only at its definition (`struct s6e3fa5 {`) and not at its 9 uses,
and at a use it said "there is no symbol at the given location"; by `--old-qualified-name` it renamed all 10.
Not used: Coccinelle (not packaged for Arch, AUR only, no root here), bear (packaged, no root to install),
clangd (no client of ours speaks to it for C: the LSP tool has no server for .c, rust-ide-one is Rust only).
