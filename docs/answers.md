<!-- Generated from data/ by tad. Do not edit by hand. -->

# Answers

### Row 1

Nature
: thing-that-runs

Question
: q-which

Means
: Which process or service this is, in a way that survives a restart

Today
: A process id, reused after the process ends; systemd adds a unit name and an invocation id (systemctl show -p InvocationID) - only for what it started

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 2

Nature
: thing-that-runs

Question
: q-what

Means
: Which program it is and with which arguments

Today
: /proc/PID/exe names the program exactly; /proc/PID/cmdline holds the arguments

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 3

Nature
: thing-that-runs

Question
: q-where

Means
: Which machine, container, control group and namespaces it runs in

Today
: /proc/PID/cgroup and the ns links, one text file per fact

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 4

Nature
: thing-that-runs

Question
: q-whose

Means
: Which service manager or session is responsible for it

Today
: On systemd the control group names the unit (systemctl status PID); for anything started by a script, only the parent's process id

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 5

Nature
: thing-that-runs

Question
: q-ask

Means
: One way to put all these questions

Today
: A folder of text files per process in /proc; typed answers over D-Bus and varlink for systemd's units only

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 6

Nature
: thing-that-runs

Question
: q-whence

Means
: Who started it, from what description, on whose behalf

Today
: The parent's id; for a unit its file (FragmentPath) and what triggered it; the person behind it (loginuid) was unset on the service tried

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 7

Nature
: thing-that-runs

Question
: q-why

Means
: What wanted it running

Today
: A unit's one-line Description and what wants it; for a process started by hand or by a script, nothing

Form
: text

Checked
: run

Day
: 2026-12-02


### Row 8

Nature
: thing-that-runs

Question
: q-touch

Means
: Which files, sockets and devices it has open; what it started

Today
: /proc/PID/fd (needs privilege - an ordinary user saw none), ss -p for sockets, as text

Form
: text

Checked
: run

Day
: 2026-12-02


### Row 9

Nature
: thing-that-runs

Question
: q-until

Means
: Whether it is alive and healthy, and who stops it

Today
: ActiveState for units, typed; health only if the service reports it; a process left behind by an ended script has nobody to end it

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 10

Nature
: thing-that-runs

Question
: q-may

Means
: What it is allowed to do

Today
: User id, capability bits as a hexadecimal number in /proc/PID/status, a unit's sandbox settings (systemd-analyze security)

Form
: text

Checked
: standard

Day
: 2026-12-02


### Row 11

Nature
: thing-that-runs

Question
: q-proof

Means
: Whether it did its job

Today
: An exit code and lines of log text

Form
: text

Checked
: standard

Day
: 2026-12-02


### Row 12

Nature
: thing-at-rest

Question
: q-which

Means
: Which file or package this is, even after it moves

Today
: A path - a name that changes when it moves; a fingerprint of its contents only inside stores built for that (git, Nix, ostree)

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 13

Nature
: thing-at-rest

Question
: q-what

Means
: What kind of content it holds, in what format

Today
: Guessed from the name's ending or the first bytes (the file command); nothing declares it

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 14

Nature
: thing-at-rest

Question
: q-where

Means
: Which folder, which filesystem, which disk

Today
: Its path, and findmnt for the filesystem under it, as numbers and JSON

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 15

Nature
: thing-at-rest

Question
: q-whose

Means
: Which package or program is responsible for it

Today
: The package database for files a package shipped (pacman -Qo, dpkg -S, apk info --who-owns); for files made while running - /etc/hostname, caches, state - nobody

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 16

Nature
: thing-at-rest

Question
: q-ask

Means
: One way to ask about it and to read it

Today
: stat for size, owner and times; its contents are bytes whose form each reader must already know

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 17

Nature
: thing-at-rest

Question
: q-whence

Means
: What wrote it, from what, and when

Today
: Nothing records which program wrote a file: /etc/hostname gave an owner, a time and a size, no more

Form
: nobody

Checked
: run

Day
: 2026-12-02


### Row 18

Nature
: thing-at-rest

Question
: q-why

Means
: What it is there for

Today
: A comment inside it, if its author left one

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 19

Nature
: thing-at-rest

Question
: q-touch

Means
: Which programs read it, and what would break without it

Today
: Nobody knows who reads a configuration file; who has it open this instant can be listed (lsof)

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 20

Nature
: thing-at-rest

Question
: q-until

Means
: Whether it is current or stale, and who deletes it

Today
: A modification time; lifetimes declared for some folders only (tmpfiles.d)

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 21

Nature
: thing-at-rest

Question
: q-may

Means
: Who may read or change it

Today
: Owner, group and mode bits from stat; access lists

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 22

Nature
: thing-at-rest

Question
: q-proof

Means
: Whether it is intact and is what was shipped

Today
: The package manager can compare shipped files with their checksums (pacman -Qkk said 757 files, 0 altered); everything else is unchecked

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 23

Nature
: thing-that-arrives

Question
: q-which

Means
: Which event this is, from which source

Today
: An input event carries its device, a time and a code; a network packet its addresses and ports; no common form

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 24

Nature
: thing-that-arrives

Question
: q-what

Means
: What it means and in what unit

Today
: Input events have named codes and ranges; sensor channels carry a scale; netlink messages are described by YAML specs; much else is raw bytes

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 25

Nature
: thing-that-arrives

Question
: q-where

Means
: Where to receive it

Today
: A device node such as /dev/input/event0, with stable names by path; the udev database as JSON

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 26

Nature
: thing-that-arrives

Question
: q-whose

Means
: Which driver or service is the source of truth for it

Today
: The driver is named in the udev database; which program interprets the events for everyone else is convention

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 27

Nature
: thing-that-arrives

Question
: q-ask

Means
: One way to subscribe and to read

Today
: A different one for each kind: device calls for input, text files for sensors, netlink for the network, sockets for connections

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 28

Nature
: thing-that-arrives

Question
: q-whence

Means
: Which piece of hardware, through which driver

Today
: The device's path through the hardware tree, in the udev database

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 29

Nature
: thing-that-arrives

Question
: q-why

Means
: Why anything is listening for it

Today
: Nothing records it

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 30

Nature
: thing-that-arrives

Question
: q-touch

Means
: Who receives it

Today
: For a connection, ss -p names the process as text; for a device, nobody records who holds it open

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 31

Nature
: thing-that-arrives

Question
: q-until

Means
: Whether the source is still there and the reading fresh

Today
: Add and remove events from udev; a time stamp on each event

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 32

Nature
: thing-that-arrives

Question
: q-may

Means
: Who may listen or send

Today
: Permissions on the device node; seat rules for the person at the screen

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 33

Nature
: thing-that-arrives

Question
: q-proof

Means
: Whether the reading is right

Today
: Calibration files for some devices; no record that a reading was checked

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 34

Nature
: actor

Question
: q-which

Means
: Which person or service this is

Today
: A user id and name on this machine; systemd's user database answers as JSON (userdbctl); the same person on another machine is another id

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 35

Nature
: actor

Question
: q-what

Means
: Whether it is a person, a service or an agent

Today
: Implied by the id's range and its shell; nothing says 'this is an AI agent'

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 36

Nature
: actor

Question
: q-where

Means
: Where they are signed in

Today
: loginctl list-sessions, as JSON

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 37

Nature
: actor

Question
: q-whose

Means
: Who vouches for them

Today
: Nothing on the machine records who created an account or on whose word

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 38

Nature
: actor

Question
: q-ask

Means
: One way to ask about them

Today
: getent, userdbctl, loginctl - three tools, three forms

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 39

Nature
: actor

Question
: q-whence

Means
: Who created the account, and when

Today
: Not recorded

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 40

Nature
: actor

Question
: q-why

Means
: What the account is for

Today
: A free-text name field, if filled in

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 41

Nature
: actor

Question
: q-touch

Means
: What they own and what they are running

Today
: Lists of processes and files by owner, as text

Form
: text

Checked
: standard

Day
: 2026-12-02


### Row 42

Nature
: actor

Question
: q-until

Means
: Whether the account and the session are still valid

Today
: Session state from loginctl; account expiry in a separate database

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 43

Nature
: actor

Question
: q-may

Means
: What they are allowed to do

Today
: Group lists, sudo rules and policy files, each in its own text form

Form
: text

Checked
: standard

Day
: 2026-12-02


### Row 44

Nature
: actor

Question
: q-proof

Means
: How they proved who they are

Today
: Lines in the log

Form
: text

Checked
: standard

Day
: 2026-12-02


### Row 45

Nature
: place

Question
: q-which

Means
: Which disk, partition, address or machine this is

Today
: Stable identifiers - UUIDs for filesystems, addresses for the network - from lsblk and ip as JSON

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 46

Nature
: place

Question
: q-what

Means
: What kind of place it is

Today
: Filesystem type and device kind from lsblk and findmnt

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 47

Nature
: place

Question
: q-where

Means
: What contains it

Today
: The tree of disks and partitions from lsblk; the hardware path from udev

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 48

Nature
: place

Question
: q-whose

Means
: Who manages it

Today
: A line in fstab, a mount unit, or whatever script mounted it

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 49

Nature
: place

Question
: q-ask

Means
: One way to ask

Today
: lsblk, findmnt and ip all answer in JSON

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 50

Nature
: place

Question
: q-whence

Means
: Who created it and when

Today
: At most a creation time inside the filesystem

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 51

Nature
: place

Question
: q-why

Means
: What it is for

Today
: A comment in fstab, if any

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 52

Nature
: place

Question
: q-touch

Means
: What lives there and who is using it

Today
: Listed as text (findmnt, fuser)

Form
: text

Checked
: standard

Day
: 2026-12-02


### Row 53

Nature
: place

Question
: q-until

Means
: How full and how healthy it is

Today
: Free space from the filesystem, health from the disk itself (SMART), each asked differently

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 54

Nature
: place

Question
: q-may

Means
: Who may enter and write

Today
: Mount options and permissions

Form
: asked

Checked
: standard

Day
: 2026-12-02


### Row 55

Nature
: place

Question
: q-proof

Means
: Whether it is sound

Today
: A filesystem check, the disk's self-test, verity hashes where set up

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 56

Nature
: intent

Question
: q-which

Means
: Which setting or declaration this is

Today
: A file path and a key inside it, in that program's own notation

Form
: text

Checked
: standard

Day
: 2026-12-02


### Row 57

Nature
: intent

Question
: q-what

Means
: What values it accepts and what they mean

Today
: A manual page; a few programs can check their own configuration (nginx -t, systemd-analyze verify)

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 58

Nature
: intent

Question
: q-where

Means
: Where the value in force is written

Today
: Several folders searched in an order each program defines; systemd can print the merged result (systemd-analyze cat-config)

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 59

Nature
: intent

Question
: q-whose

Means
: Who set it: the package, the administrator, a tool

Today
: Not recorded; guessed from which folder the file is in

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 60

Nature
: intent

Question
: q-ask

Means
: One way to ask what is in force

Today
: systemctl show for units, typed; every other program its own way or none

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 61

Nature
: intent

Question
: q-whence

Means
: Who changed it, when, from what

Today
: Not recorded, unless the folder happens to be kept in git

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 62

Nature
: intent

Question
: q-why

Means
: Why it is set so

Today
: A comment, if any

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 63

Nature
: intent

Question
: q-touch

Means
: Which program reads it

Today
: Nobody knows which program reads which setting

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 64

Nature
: intent

Question
: q-until

Means
: Whether it is in force yet or waits for a restart

Today
: systemd says whether a reload is needed (NeedDaemonReload); elsewhere unknown

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 65

Nature
: intent

Question
: q-may

Means
: Who may change it

Today
: File permissions

Form
: asked

Checked
: standard

Day
: 2026-12-02


### Row 66

Nature
: intent

Question
: q-proof

Means
: Whether it was applied and is valid

Today
: Each program's own check, where it has one

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 67

Nature
: evidence

Question
: q-which

Means
: Which observation this is

Today
: The journal gives every entry a cursor; test results get whatever name their script chose

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 68

Nature
: evidence

Question
: q-what

Means
: What was observed, in what terms

Today
: The journal's fields are named and typed, but the message itself is a free sentence

Form
: scattered

Checked
: run

Day
: 2026-12-02


### Row 69

Nature
: evidence

Question
: q-where

Means
: Where it is kept

Today
: The journal, files under /var/log, a build server - each its own

Form
: scattered

Checked
: standard

Day
: 2026-12-02


### Row 70

Nature
: evidence

Question
: q-whose

Means
: Which process and service reported it

Today
: The journal attaches trusted fields it fills in itself: process, unit, user, boot

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 71

Nature
: evidence

Question
: q-ask

Means
: One way to ask

Today
: journalctl -o json, for what went into the journal

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 72

Nature
: evidence

Question
: q-whence

Means
: What produced it, in which run of the machine

Today
: The same trusted fields, including the boot it happened in

Form
: asked

Checked
: run

Day
: 2026-12-02


### Row 73

Nature
: evidence

Question
: q-why

Means
: What question it was meant to settle

Today
: Not recorded

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 74

Nature
: evidence

Question
: q-touch

Means
: What exactly it is evidence about - which version, which configuration

Today
: The boot is recorded; the version of the program and the settings in force are not

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 75

Nature
: evidence

Question
: q-until

Means
: Whether it still holds for what is installed now

Today
: Nothing ties a result to the version it was observed on

Form
: nobody

Checked
: standard

Day
: 2026-12-02


### Row 76

Nature
: evidence

Question
: q-may

Means
: Who may read it

Today
: Group membership for the journal

Form
: asked

Checked
: standard

Day
: 2026-12-02


### Row 77

Nature
: evidence

Question
: q-proof

Means
: Whether the record itself can be trusted

Today
: The journal can seal its entries; test results are plain files

Form
: scattered

Checked
: standard

Day
: 2026-12-02
