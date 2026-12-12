# Draft issue (and a held rule PR) for CachyOS/ananicy-rules

Not sent. The author reads it, changes what he likes, and posts it himself.

## What this research found in the rules

| Process | Rule today (1.1.50) | Verdict |
|---|---|---|
| pipewire, pipewire-pulse, wireplumber | `LowLatency_RT` (audioserver.rules) | correct; nothing to send |
| easyeffects | `LowLatency_RT` (easyeffects.rules) | correct; nothing to send |
| wineserver | `LowLatency_RT` (wineserver.rules) | rule is right, but **measured not applied**: an observation for the issue |
| Steam client `steam` | `Launcher` (nice 16, idle I/O, sched normal), per #580 | fine: Steam starts games through systemd scopes, and the game tree measured nice 0, not 16 |
| Steam's `reaper` (root of every game's tree) | matches `reaper` = REAPER DAW, `Player-Audio` (-4) | name collision; it can't be fixed by name: an observation |
| Wine's `services.exe`, `explorer.exe`, `plugplay.exe` | `BG_CPUIO` (nice 16, idle I/O, **SCHED_IDLE**) | questionable inside a game's tree: an observation now, a PR held until a counted harm |
| Proton's script `python3`, `pv-adverb`, `srt-bwrap` | none | no rule needed: they idle after launch |
| JACK (`jackd`, `jackdbus`) | none | possibly missing, but not used or measured here: nothing to send |

So no rule is missing for the author's processes. Upstream already covers audio and games by name. What it
cannot express is cgroup weight (ananicy cgroups take only `CPUQuota`). That part goes to CachyOS-Settings instead;
see `upstream/cachyos-settings/sagf-settings-weights/issue.md`.

---

**Title:** Observations in a Proton game's process tree: wineserver rule not applied, Wine's own nice wins, services.exe runs SCHED_IDLE

**Body:**

Measured on CachyOS, linux-cachyos 7.3.8, ananicy-cpp 1.2.0, cachyos-ananicy-rules 1.1.50, proton-cachyos-slr
11.0-20261015, with Helldivers 2 running. Every process in the game's scope (`app-steam-app553850-….scope`), as
`ps -o ni=,cls=` and `/proc/PID/comm` show:

```
reaper            ni 0     (rule: reaper -> Player-Audio, -4)
srt-bwrap         ni 0
pv-adverb         ni 0
python3           ni 0     (Proton's script)
wineserver        ni 0     (rule: LowLatency_RT, -12)
services.exe      SCHED_IDLE   (rule: BG_CPUIO)
explorer.exe      ni -1    (rule: BG_CPUIO, 16)
plugplay.exe      ni -1    (rule: BG_CPUIO, 16)
tabtip.exe        ni 16    (rule: BG_CPUIO)
steam.exe, lsass.exe, rpcss.exe, svchost.exe, winedevice.exe, xalia.exe, crs-handler.exe   ni -1
helldivers2.exe   ni -5    (rule: Game)
```

`ananicy-cpp dump rules` lists `wineserver` and `reaper`, and `comm` matches, so the rules are loaded.

1. **wineserver stays at nice 0**, although its rule says -12. `helldivers2.exe` in the same tree did get its rule.
   I don't know the cause yet.
2. **Wine seems to set its own nice after ananicy.** Most Wine processes sit at -1 whatever their rule says
   (explorer.exe and plugplay.exe should be 16). Recent Wine maps Windows thread priorities to nice when RLIMIT_NICE
   allows it, and CachyOS's `@audio` limits allow -11. Is that a known interaction?
3. **services.exe is SCHED_IDLE inside the game's tree.** Wine's services.exe, plugplay.exe and explorer.exe answer
   RPCs and window messages that game threads sometimes wait on. Within the game's own cgroup, SCHED_IDLE gives them
   a weight of about 3 against the game's hundreds of threads at nice -5, which risks priority inversion. I haven't
   counted any harm yet. Would `IN_DIFF` be the safer type for these three?
4. **Steam's `reaper`** (the root of every game's process tree under the Steam Linux Runtime) has the same name as
   REAPER's binary, so the REAPER rule (`Player-Audio`) would apply to Steam's reaper and be inherited by the whole
   game tree. Here it measured nice 0, so it was not applied. Name-only matching can't tell the two apart. I'm
   noting it in case someone sees -4 on a game's tree and wonders why.

Happy to test a change on this machine and report numbers.

---

## Held: the rule PR, only after a counted harm (decision `2026-12-12-no-own-ananicy-rules`, practice 25)

File `00-default/Games/wine.rules`, the three lines changed from `BG_CPUIO` to `IN_DIFF`:

```diff
-{ "name": "explorer.exe", "type": "BG_CPUIO" }
+{ "name": "explorer.exe", "type": "IN_DIFF" }
-{ "name": "plugplay.exe", "type": "BG_CPUIO" }
+{ "name": "plugplay.exe", "type": "IN_DIFF" }
-{ "name": "services.exe", "type": "BG_CPUIO" }
+{ "name": "services.exe", "type": "IN_DIFF" }
```

PR description, if the numbers back it:

> **Wine helper processes: BG_CPUIO → IN_DIFF**
>
> `services.exe`, `plugplay.exe` and `explorer.exe` run inside every Proton game's process tree and answer requests
> that game threads wait on. `BG_CPUIO` makes them SCHED_IDLE with idle I/O, so under load they get almost no CPU
> inside the game's cgroup. Measured on <game>, under <load>, before → after: <frame-time 1% low / p99, hitch count>.
> `IN_DIFF` keeps them neutral, the same reasoning as #634 for launchers. `make lint` passes.

The measurement that would back it: the same game, the same build load, MangoHud frame-time log, with the three
processes switched to SCHED_OTHER by hand (`chrt -o -p 0 PID` for each, no root needed for your own processes),
compared against leaving them as they are.
