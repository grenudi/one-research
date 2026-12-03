<!-- Generated from data/ by tad. Do not edit by hand. -->

# Examples

### Row 1

About
: model-not-askable

Says
: A script needs this machine's network address, or how much disk space is left. It runs the command a person would run and cuts the answer out of the text with grep and awk. It works for years - until the tool's output gains a column or changes a word, and the script quietly returns nonsense. The kernel knew the number exactly all along.

Before label
: Guessing from the text meant for people

Before
: # the address: line 3, second word, minus the part after the slash
ip addr show wlan0 | grep 'inet ' | awk '{print $2}' | cut -d/ -f1

# free space: last line, fourth column - "423G", for a person to read
df -h / | tail -1 | awk '{print $4}'

After label
: Asking for the fact itself

After
: # the same two facts, asked for as data
ip -j addr show wlan0 | jq -r '.[0].addr_info[] | select(.family=="inet") | .local'

findmnt -bno AVAIL /        # free bytes, a plain number

Lang
: sh

Tried
: 2026-12-02


### Row 2

About
: fact-kept-as-copies

Says
: A project is at version 1.4.2. That number sits in its build file, again in the README\'s install line, and again in a test. On release day someone updates two of the three. The README now tells every new user to install a version that no longer exists - and nothing fails to say so.

Before label
: The same version, written three times

Before
: grep -rn '1\.4\.' .
# Cargo.toml:3:      version = "1.4.2"
# README.md:12:      cargo install mytool --version 1.4.1
# tests/cli.rs:8:    assert_eq!(output, "mytool 1.4.2");

After label
: Written once, asked for everywhere else

After
: # one place holds it: the build file. Everything else asks.
cargo metadata --no-deps --format-version 1 | jq -r '.packages[0].version'

# in the program and its tests (Rust): the compiler hands it over
#   assert_eq!(output, concat!("mytool ", env!("CARGO_PKG_VERSION")));

Lang
: sh

Tried
: 2026-12-02


### Row 3

About
: state-as-text

Says
: A comment in a configuration file says the nightly backup is switched off until a disk is replaced. The disk was replaced in spring. Is the backup on? The comment cannot know; the person who wrote it has moved on; the machine has known the answer the whole time.

Before label
: State as somebody wrote it down

Before
: # /etc/backup.conf
# NOTE (Jan): nightly backup DISABLED until the disk in bay 2 is replaced

# wiki page "Servers": web-3 - currently on release 2.8 (I think)

After label
: State as the system knows it

After
: systemctl is-enabled backup.timer      # enabled
systemctl show -p ActiveState --value backup.timer

git -C /srv/app describe --tags        # the release actually deployed

Lang
: sh

Tried
: 2026-12-02


### Row 4

About
: place-assumed

Says
: A script works on its author\'s laptop and nowhere else, because it says where everything is instead of asking: a program in one fixed folder, the project in the author\'s home directory. On the next machine the folders differ, and the script fails at its first line - or worse, finds an old copy and uses that.

Before label
: Assuming where things are

Before
: /usr/local/bin/mytool --check
cd /home/alice/projects/app && make
cp report.pdf /home/alice/Downloads/

After label
: Asking where things are

After
: "$(command -v mytool)" --check          # wherever it is installed
cd "$(git rev-parse --show-toplevel)" && make   # the project you are in
cp report.pdf "$(xdg-user-dir DOWNLOAD)"/

Lang
: sh

Tried
: 2026-12-02


### Row 5

About
: once-per-variant

Says
: One small background program must start at boot. On a Linux that uses systemd it needs a unit file; on one that uses OpenRC it needs an init script. They say the same four things in two dialects, somebody writes both, and the second one is the one that gets forgotten when the first changes.

Before label
: The same service, written out twice by hand

Before
: # systemd:  /usr/lib/systemd/system/mytool.service
[Unit]
After=network.target
[Service]
ExecStart=/usr/bin/mytool --serve
Restart=on-failure

# OpenRC:   /etc/init.d/mytool
#!/sbin/openrc-run
command=/usr/bin/mytool
command_args="--serve"
supervisor=supervise-daemon
depend() { need net; }

After label
: Said once (a sketch, not an existing format); both files printed from it

After
: [service.mytool]
run     = ["/usr/bin/mytool", "--serve"]
needs   = ["network"]
restart = "on-failure"

Lang
: ini

After lang
: toml

Tried
: 2026-12-02


### Row 6

About
: limits-nobody-owns

Says
: A script makes itself a scratch folder, does its work and ends. The folder stays. Run it every hour for a year and the disk is full of nine thousand scratch folders nobody remembers creating - each one harmless, none of them anybody\'s.

Before label
: Taken, and never given back

Before
: work=$(mktemp -d)
build-something --out "$work"
cp "$work/result" .
# ...and the script ends; $work stays for ever

After label
: Given back by whoever took it

After
: work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT      # whoever takes it, ends it
build-something --out "$work"
cp "$work/result" .

Lang
: sh

Tried
: 2026-12-02


### Row 7

About
: nearest-instruction-wins

Says
: A team decides that scripts must stop on the first error, and writes it in the guidelines. The repository holds two hundred older scripts that do not. A newcomer writing script two hundred and one opens the nearest one as a template - and copies its habits, not the guideline nobody has open.

Before label
: The rule lives in a document; the example lives next door

Before
: # CONTRIBUTING.md, page 4:
#   "Every script starts with: set -eu"

head -2 scripts/deploy.sh        # the neighbour everyone copies
# #!/bin/sh
# cd /srv/app

After label
: The rule lives where the work is checked

After
: # the rule runs on every change, so breaking it is harder than keeping it
shellcheck scripts/*.sh
grep -L '^set -eu' scripts/*.sh   # lists the scripts that lack the line

Lang
: sh

Tried
: 2026-12-02


### Row 8

About
: one-owner-per-fact

Says
: The internet\'s name system is the everyday proof that this works. Nobody keeps their own list of which name has which address any more; one owner publishes it and every program looks it up. Where people still keep private copies - a hosts file on each server - they go stale exactly as you would expect.

Before label
: A copy on every machine

Before
: # on each of forty servers, by hand:
grep db /etc/hosts
# 10.0.3.17   db.internal     <- moved last month; six servers still say this

After label
: One place answers; everyone asks it

After
: getent hosts db.internal      # asks the one place that owns the answer

Lang
: sh

Tried
: 2026-12-02


### Row 9

About
: asking-nearer-than-deriving

Says
: Which branch am I on? Git keeps that in a file anyone can read, and scripts do read it. Git also offers a command that is shorter than reading the file. Where the short command exists, people use it, and nothing breaks when the file's layout changes. The right way wins by being the easy way.

Before label
: Possible, undocumented, and everyone does it

Before
: sed 's|ref: refs/heads/||' .git/HEAD

After label
: One short command, so nobody bothers to guess

After
: git branch --show-current

Lang
: sh

Tried
: 2026-12-02


### Row 10

About
: reference-by-identity

Says
: An order has to say which customer it belongs to. Write the customer\'s name into the order, and a renamed or misspelt customer leaves orders pointing at nobody - silently. Point at the customer\'s row instead, and the database refuses to store an order for a customer that does not exist.

Before label
: Pointing by name: nothing notices a typo or a rename

Before
: CREATE TABLE orders (
  id       INTEGER PRIMARY KEY,
  customer TEXT            -- "ACME Ltd", "Acme Ltd.", "ACME" ...
);

After label
: Pointing by key: the database refuses a link to nothing

After
: CREATE TABLE orders (
  id          INTEGER PRIMARY KEY,
  customer_id INTEGER NOT NULL REFERENCES customers(id)
);

Lang
: sql

Tried
: 2026-12-02


### Row 11

About
: text-is-a-rendering

Says
: A service manager can tell you about a service in a paragraph laid out for human eyes, or hand over one exact value. Both come from the same knowledge inside it. Trouble starts only when a program reads the paragraph.

Before label
: Text for a person to read

Before
: systemctl status nginx
# * nginx.service - A high performance web server
#      Active: active (running) since Tue 2026-12-01 09:14:02 CET; 1 day ago

After label
: The same knowledge, as the value a program needs

After
: systemctl show -p ActiveState --value nginx      # active

Lang
: sh

Tried
: 2026-12-02


### Row 12

About
: programs-are-views

Says
: A spreadsheet cell holding a formula is a view: you never retype the total, it follows the numbers. A saved database query is the same. The alternative is the monthly report that was true on the day someone made it.

Before label
: A report somebody recomputes and pastes

Before
: -- run once, paste the result into the report, forget
SELECT customer_id, sum(amount) FROM invoices
 WHERE paid = false GROUP BY customer_id;

After label
: A view: the question is kept, the answer is always current

After
: CREATE VIEW unpaid AS
SELECT customer_id, sum(amount) AS owed FROM invoices
 WHERE paid = false GROUP BY customer_id;

SELECT * FROM unpaid;      -- true whenever it is asked

Lang
: sql

Tried
: 2026-12-02


### Row 13

About
: whole-known-before-it-runs

Says
: Edit a web server\'s configuration, restart it, and learn about the typo from the outage. Or let the server read the new configuration first and refuse it at the desk. Compilers do this for programs; the better system tools do it for configuration.

Before label
: Find out by starting it

Before
: vi /etc/nginx/nginx.conf
systemctl restart nginx          # ...and the site is down: unexpected "}"

After label
: Have it checked before anything starts

After
: vi /etc/nginx/nginx.conf
nginx -t && systemctl reload nginx    # checked whole; applied only if it holds

sshd -t                          # the same idea for the ssh server
systemd-analyze verify mytool.service

Lang
: sh

Tried
: 2026-12-02


### Row 14

About
: pays-on-day-one

Says
: A code checker that can be switched on for one file today, and finds a real bug in it this afternoon, spreads through a team by itself. A new framework that pays off once the whole code base has been moved onto it usually never gets that far.

Lang
: sh

Tried
: 2026-12-02


### Row 15

About
: thing-that-runs

Says
: Something on your computer is running and you want to know what it is, who started it, and why. You can find out - by collecting the answers one at a time, from different corners of the system. And the last one, why, usually is not there at all.

Before label
: Five answers, from five places, in five forms

Before
: ps -o pid,ppid,lstart,user -p 857     # which, when, as whom
readlink /proc/857/exe                 # what program
cat /proc/857/cgroup                   # whose: a path that hints at a service
ss -tnp | grep pid=857                 # what it touches on the network
# why it runs: no command

After label
: One owner answers in one go - but only for what the service manager itself started

After
: systemctl show dbus-broker.service \
  -p Id,Description,FragmentPath,TriggeredBy,ExecMainStartTimestamp,InvocationID
# Id=dbus-broker.service
# TriggeredBy=dbus.socket
# Description=D-Bus System Message Bus
# FragmentPath=/usr/lib/systemd/system/dbus-broker.service

Lang
: sh

Tried
: 2026-12-02


### Row 16

About
: thing-at-rest

Says
: You find a file in a system folder and wonder what put it there and whether you may delete it. The machine can tell you who owns it and when it last changed. It cannot tell you what program wrote it, or why - unless the file came out of a package, in which case one tool does know.

Before label
: A file made while the system ran: three facts, no origin

Before
: stat -c '%U %y %s' /etc/hostname
# root 2026-10-04 00:31:19 +0200 5
# ...owner, time, size. What wrote it? For what? Nothing says.

After label
: A file a package shipped: its owner can be asked

After
: pacman -Qo /usr/bin/git      # /usr/bin/git is owned by git 2.56.1-1.1
pacman -Qkk git              # git: 757 total files, 0 altered files
# (Debian: dpkg -S and dpkg -V; Alpine: apk info --who-owns)

Lang
: sh

Tried
: 2026-12-02


### Row 17

About
: thing-that-arrives

Says
: A program wants key presses. A machine has a dozen input devices - a power button, a lid switch, a mouse, a keyboard. Which one is the keyboard, and where does one listen for it? The system knows; it can say so in a page of text, or as data.

Before label
: A page of text to read through

Before
: cat /proc/bus/input/devices
# I: Bus=0019 Vendor=0000 Product=0001 Version=0000
# N: Name="Power Button"
# H: Handlers=kbd event0
# ...a dozen such blocks; pick the right one by eye

After label
: The device describes itself

After
: udevadm info --json=short /dev/input/event0 | jq '{DEVNAME, ID_INPUT_KEY, DEVPATH}'
# {"DEVNAME":"/dev/input/event0","ID_INPUT_KEY":"1",
#  "DEVPATH":"/devices/platform/PNP0C0C:00/input/input0/event0"}

Lang
: sh

Tried
: 2026-12-02


### Row 18

About
: what-is-known-has-an-age-and-a-width

Says
: A weather app shows 18 degrees. Is that the temperature now, or this morning's? The same number is a different truth. A good app shows when it was read and from which station.

Before label
: A bare figure (a sketch, no real app)

Before
: 18°C

After label
: A figure with its age and source (a sketch)

After
: 18°C - read 10:42, airport station

Lang
: text

Tried
: 2026-12-03
