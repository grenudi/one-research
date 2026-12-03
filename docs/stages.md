<!-- Generated from data/ by tad. Do not edit by hand. -->

# Stages

### A wish, and an understanding in someone's head

Track
: software

Pos
: 1

Settles
: what it is for, and why this way and not another

Drops
: nothing yet - but most of it is never written down at all

Adds
: ''

Carried by
: the people who hold it

Basis
: read

Sources
: naur-theory-building, parnas-fake-it


### Source text

Track
: software

Pos
: 2

Settles
: names, structure, types, the order of things

Drops
: the reasons, the ways tried and rejected, what the authors took for granted

Adds
: the accidents of the language it is written in

Carried by
: comments, commit messages, design records - written afterwards, a reconstruction

Basis
: read

Sources
: naur-theory-building, parnas-fake-it


### Compiled

Track
: software

Pos
: 3

Settles
: the kind of processor, how data is laid out, which calls are folded in

Drops
: local names, most types, the shape of the source, every comment

Adds
: whatever the compiler itself chose or put in

Carried by
: debug information beside the code (DWARF), type tables (BTF), maps back to the source

Basis
: read

Sources
: eager-dwarf, jls-erasure, thompson-trust, kernel-btf, ecma-426


### Linked

Track
: software

Pos
: 4

Settles
: which library and which function each call means; addresses

Drops
: which piece came from which file; whatever was not used

Adds
: paths and versions of what it was linked against, kept inside the result

Carried by
: symbol tables and build identifiers, where they are not stripped

Basis
: known

Sources
: dolstra-thesis


### Packaged

Track
: software

Pos
: 5

Settles
: a version, a list of files, declared needs

Drops
: where, by whom, with which compiler and settings it was built

Adds
: the packager's own choices and install scripts

Carried by
: statements of origin, bills of materials, builds that anyone can repeat

Basis
: read

Sources
: slsa-provenance, intoto-usenix, ntia-sbom, reproducible-builds-def


### Installed

Track
: software

Pos
: 6

Settles
: where it lies on this machine and which settings it gets

Drops
: which package a file came from, unless the package list is asked; the files as shipped, once edited

Adds
: local changes and local state

Carried by
: the machine's package list

Basis
: known

Sources
: ''


### Loaded

Track
: software

Pos
: 7

Settles
: real addresses, which libraries were found this time, the environment it was started in

Drops
: nothing by itself - but the file it came from can change under it

Adds
: this run's arguments, environment and open files

Carried by
: what the kernel shows of a running program

Basis
: known

Sources
: kell-liballocs


### Running

Track
: software

Pos
: 8

Settles
: moment by moment, its state

Drops
: its own past, unless it writes it down

Adds
: state that exists nowhere else

Carried by
: logs, traces, a dump on failure; and, where prepared, a way to change it while it runs

Basis
: read

Sources
: kernel-livepatch, erlang-code-loading, holzle-deopt, gray-why-computers-stop


### Specification and datasheet

Track
: machine

Pos
: 1

Settles
: what the part shall do

Drops
: why, and what was tried

Adds
: ''

Carried by
: the manual; later, lists of where the part differs from it

Basis
: read

Sources
: reid-arm-spec, rememberr


### Described as logic

Track
: machine

Pos
: 2

Settles
: structure and behaviour, register by register

Drops
: the intent behind a layout

Adds
: ''

Carried by
: machine-readable register maps made from the same origin

Basis
: known

Sources
: cmsis-svd, ip-xact


### Turned into gates and laid out

Track
: machine

Pos
: 3

Settles
: gates, wires, distances

Drops
: the names and the hierarchy of the description

Adds
: timing as it really came out

Carried by
: ''

Basis
: known

Sources
: ''


### Silicon

Track
: machine

Pos
: 4

Settles
: everything - in matter

Drops
: whatever is not brought out to a pin or a register

Adds
: this piece's own variation and flaws, which no drawing shows

Carried by
: test results, where kept; nothing else

Basis
: read

Sources
: becker-dopant, suh-puf, hochschild-cores


### Written once: fuses, fixed memory, first code

Track
: machine

Pos
: 5

Settles
: identity, keys, per-unit values, the first instructions

Drops
: who wrote them, and from what

Adds
: facts of this one unit

Carried by
: named cells that can be read; the processor's inner code can be patched in place

Basis
: read

Sources
: kernel-nvmem, koppe-microcode


### On a board

Track
: machine

Pos
: 6

Settles
: what is wired to what: which line, which address, which voltage

Drops
: nothing - but no chip on the board knows it

Adds
: the board's own facts

Carried by
: a description written beside the board (Devicetree, ACPI, system tables)

Basis
: read

Sources
: dt-spec, kernel-dt-usage, kernel-acpi-enumeration, dmidecode-man


### Started

Track
: machine

Pos
: 7

Settles
: which first code, which kernel, which description were handed over

Drops
: what the earlier steps of starting did and kept to themselves

Adds
: the parts of the machine the operating system is never shown

Carried by
: start-up logs

Basis
: read

Sources
: fiedler-dumpster-fire


### In use, and ageing

Track
: machine

Pos
: 8

Settles
: nothing: it drifts

Drops
: the state it was tested in

Adds
: wear, and faults that give wrong answers without a sign

Carried by
: wear counters; checking results across many machines

Basis
: read

Sources
: hochschild-cores, dixit-sdc, schroeder-flash
