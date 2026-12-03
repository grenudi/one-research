<!-- Generated from data/ by tad. Do not edit by hand. -->

# Boundaries

<a id="written-and-baked"></a>
### Written and baked

Pos
: 1

Made of
: convention

Says
: The line between a program as text and a program as a finished thing. It marks how much was settled early, not two kinds of thing: a compiled program is an interpreter with the source already fed in.

Shows
: It can be moved or crossed back - turned to source-level state on demand, re-bound to the machine it lands on, swapped while running - wherever the way was prepared, and at that price.

Ours
: ''

Sources
: wikipedia-partial-evaluation, cardelli-phase, holzle-deopt, nakryiko-core


<a id="hardware-and-software"></a>
### Hardware and software

Pos
: 2

Made of
: convention

Says
: What one trade calls software another calls hardware. A processor's inner code can be replaced in place; a chip can be a program for a reconfigurable part.

Shows
: The owner of the machine usually cannot read or write that inner layer.

Ours
: ''

Sources
: sep-computer-science, koppe-microcode


<a id="code-and-data"></a>
### Code and data

Pos
: 3

Made of
: both

Says
: A few machines keep them in separate stores with separate wires. Ordinary ones keep one memory and split only the small fast copies near the processor.

Shows
: After writing code, software must tell the processor to refresh its copies.

Ours
: ''

Sources
: wikipedia-harvard


<a id="one-program-and-another"></a>
### One program and another

Pos
: 4

Made of
: convention

Says
: The promise that what one program does cannot be seen or changed by another is kept by a mechanism, and holds as far as the mechanism describes the real state.

Shows
: Memory cells disturb their neighbours electrically; work the processor undid still left its mark in the fast copies and could be measured.

Ours
: ''

Sources
: kim-rowhammer, kocher-spectre, kernel-spectre


<a id="the-machine-and-what-is-under-it"></a>
### The machine, and what is under it

Pos
: 5

Made of
: both

Says
: What the operating system calls the machine is the part it was handed. Around it run other processors and fixed code it cannot see or ask.

Shows
: The authors who mapped this expect the first provable statements about a real platform to be very weak.

Ours
: On our phones the first start-up code, the radio and the vendor's fixed code are of this kind: handed over, not asked.

Sources
: fiedler-dumpster-fire, roscoe-keynote


<a id="it-can-say-what-it-is-or-not"></a>
### A part that can say what it is, and one that cannot

Pos
: 6

Made of
: both

Says
: Some connections make each part carry its own identity and structure, read when it is plugged in. On others the part has nothing to say, so the knowledge is written in a file beside the board.

Shows
: The part that answers says what it is, not how it is wired here; the file beside the board is written by people and can be wrong.

Ours
: Our panel told the kernel its size (62 by 110 mm); our own data did not hold it, and the author saw unreadable text.

Sources
: usb-descriptors, kernel-pci, dt-spec, kernel-acpi-enumeration


<a id="the-description-and-the-described"></a>
### The description, and what it describes

Pos
: 7

Made of
: convention

Says
: A table that says what a machine consists of is a second thing beside the machine. Nothing ties the two unless someone checks one against the other.

Shows
: The common system table is 'more often than not' wrong; a firmware that asks who is reading is answered by every system claiming to be the one that was tested.

Ours
: Our checks carried values typed from memory, and a self-test used typed partition rows.

Sources
: dmidecode-man, kernel-acpi-osi, kernel-dt-abi


<a id="this-unit-and-its-kind"></a>
### This unit, and its kind

Pos
: 8

Made of
: physical

Says
: Each piece comes out of the factory a little different, enough to tell one from another and to key a secret on. Some pieces compute wrongly and silently.

Shows
: Found only by checking results, across many machines.

Ours
: ''

Sources
: suh-puf, hochschild-cores, dixit-sdc


<a id="fixed-in-matter"></a>
### What is fixed in matter

Pos
: 9

Made of
: physical

Says
: What is in the silicon, in a memory written at the factory, or in a fuse once blown cannot be rewritten.

Shows
: A change made only at that level leaves every drawing looking right.

Ours
: ''

Sources
: becker-dopant, kernel-nvmem


<a id="two-clocks"></a>
### Two clocks

Pos
: 10

Made of
: physical

Says
: A part that samples a signal timed by another clock can be caught between zero and one. This cannot be ruled out, only made rare.

Shows
: The guarantee is a mean time between failures, never 'never'.

Ours
: ''

Sources
: ginosar-metastability


<a id="now-and-later"></a>
### Now, and later

Pos
: 11

Made of
: physical

Says
: What was true of a unit when it was tested does not stay true: storage wears, and faulty processors often get worse.

Shows
: Error counts do not reliably foretell the failure.

Ours
: ''

Sources
: hochschild-cores, schroeder-flash


<a id="forgetting"></a>
### Forgetting

Pos
: 12

Made of
: physical

Says
: Making a signal independent of where it came from costs heat. The smallest cost was measured on a single bit.

Shows
: As a general proof the principle is still argued; real chips give off far more.

Ours
: ''

Sources
: landauer-1961, berut-landauer-experiment, sep-information-entropy


<a id="looking"></a>
### Looking

Pos
: 13

Made of
: both

Says
: A probe adds its own load to what it measures, and a debugger changes the timing. Most faults in running systems go away when looked at.

Shows
: So: fail at once and try again, instead of hunting.

Ours
: ''

Sources
: wikipedia-probe-effect, gray-why-computers-stop
