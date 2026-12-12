# Sound first, then games, on the CPU — CachyOS (2026-12-12)

Machine: Ryzen 5 3600 (6c/12t, 2 LLCs), 31 GiB RAM, zram swap 31 GiB, desktop (no
battery; `hidpp_battery_0` is a Logitech mouse). Kernel 7.3.8-1-cachyos.
All of this was read and measured only; nothing on the system was changed.

## The question, in better words

Not "highest priority" but two latency goals and one fairness goal:

1. **Audio never misses its deadline**: PipeWire's graph cycle (quantum/rate, here
   256/48000 = 5.3 ms while the game plays, 1024/48000 = 21 ms idle) finishes every
   time — zero xruns (pw-top ERR stays put) under full build load.
2. **A game's frames stay even**: its frame-time 1% lows and frame-time variance do
   not get worse when builds run beside it.
3. **Nothing starves**: builds and agents still finish, only slower while the game
   plays; no runaway real-time thread can lock a CPU.

## What is already there (measured)

| Tool | State | What it does here |
|---|---|---|
| Kernel scheduler | EEVDF (no `CONFIG_SCHED_BORE`; default linux-cachyos dropped BORE in Oct 2025, BORE is `linux-cachyos-bore`) | `CONFIG_PREEMPT=y` (full), HZ=1000, `CONFIG_RT_GROUP_SCHED` off, autogroup on |
| sched-ext | installed (scx-scheds 1.1.5, scx-manager, scx_loader), **not running** (`/sys/kernel/sched_ext/state` = disabled, scx_loader inactive) | — |
| RT throttling | `sched_rt_runtime_us` = `sched_rt_period_us` = 1 000 000 (no classic throttle); kernel ≥6.12's fair dl_server still reserves time for normal tasks | — |
| PipeWire module-rt | in `/usr/share/pipewire/pipewire.conf`: `rt.prio 88`, `nice -11` | data-loop threads **SCHED_FIFO**: pipewire 88, wireplumber 83 (×2), pipewire-pulse 83; main threads nice -12 |
| rtkit 0.14 | active | grants RT to clients: Chromium/Electron audio threads RR 8/10, the game's audio thread FIFO 83 |
| Limits | user `mll` in `audio` (cachyos-settings `20-audio.conf`: rtprio 99, nice -11, **no memlock**), **not** in `realtime` (rtprio 98, memlock unlimited) nor `gamemode` | `ulimit -r` 99, `-l` 8192 KiB; pipewire `VmLck 0`, `VmSwap 9 MB` |
| ananicy-cpp 1.2.0 + cachyos-ananicy-rules 1.1.50 | enabled, active, 15 818 rules | pipewire, pipewire-pulse, wireplumber, easyeffects, wineserver, gamescope → `LowLatency_RT` (nice -12); ~13 500 games → `Game` (nice -5); steam → Launcher (nice 16); steamwebhelper → Doc-View (-4); node, bun → BG_CPUIO; nothing for cargo/rustc/cc1/ld/docker |
| Steam | each game runs in its own **systemd user scope** `app-steam-app<APPID>-<PID>.scope` under `app.slice` | helldivers2.exe nice -5 (ananicy matched it), 614 threads |
| gamemode 1.8.2 | installed, `gamemoded` inactive; `gamemoderun` in 3 of 9 launch options | no ini overrides |
| game-performance (cachyos-settings) | in every launch option | holds power-profiles-daemon at `performance` while the game runs (now: performance, amd-pstate-epp) |
| cgroup weights | session.slice 100, app.slice 100, background.slice 30, system.slice 100, user.slice 100; `user@.service` delegates cpu, cpuset, io, memory, pids (cachyos-settings) | the agents' builds run in `app-com.anthropic.Claude-*.scope` (app.slice) and in `docker-*.scope` (system.slice) |
| EasyEffects | **not installed** | its ananicy rule exists already |

### What "which wins" means here

- **SCHED_FIFO beats everything normal.** The audio data-loop threads are in the RT
  class, above EEVDF and above any sched-ext scheduler, and with `RT_GROUP_SCHED` off,
  no cgroup weight touches them. The deadline path of audio is already covered.
- **Across cgroups, nice does nothing; cpu.weight decides.** Because every process
  sits in a non-root cgroup (systemd + cpu controller delegated), autogroup is
  bypassed and a task's nice only ranks it against tasks *in its own cgroup*. The
  game's nice -5 ranks it against wineserver and Steam's helpers inside its scope —
  not against a `cargo build` in the Claude scope or a docker build in system.slice.
  Between those, the scopes' `cpu.weight` (all 100 today) decides.
- **ananicy vs module-rt vs gamemode**: ananicy sets nice -12 on pipewire's main
  thread, module-rt sets -11: same end, harmless. gamemode would renice and set
  the governor; game-performance and ananicy already do both. Adding gamemode adds a
  third setter — rejected.
- **sched-ext**: a BPF scheduler replaces EEVDF for normal tasks. Most of them
  (bpfland, lavd) do not honour cgroup `cpu.weight` the way EEVDF does, so they would
  undo the cgroup design below. RT threads stay above them either way.

## Baseline numbers (before), 2026-12-12 22:43–22:45

Load: load average 8.3/9.6/11.1 on 12 threads; vmstat 26–59 % user CPU, run queue
up to 16; CPU PSI some avg10 7.5–9.9 %, avg300 15 %; memory and IO PSI ≈ 0.
Helldivers 2 running (Proton-CachyOS, NTSYNC, MangoHud, game-performance).

pw-top, 60 one-second samples (`pwtop-60s-nodes.txt`):

- driver `alsa_output.usb-Apple EarPods` quantum 256 @ 48 kHz, ERR **0**;
  wait 35–64 µs, busy 9–22 µs per 5.3 ms cycle (B/Q ≈ 0.00).
- game playback streams (ids 84, 100): ERR **0**.
- game capture stream (id 91, 24 kHz mono, the voice-chat input): ERR **247 → 249**
  in 60 s (249 since it started ~27 min earlier). Not known yet whether audible, nor
  whether CPU is the cause: the driver and all playback streams had none.
- PipeWire logs no xruns to the journal (0 matches this boot, 7 days).

Not measured yet: frame times (MangoHud logging), a known build's time, the same
with a build pinned to all cores. See the backlog's test item.

## The proposed package

Name: **`sound-and-games-first`** (repository `grenudi/sound-and-games-first`, Arch
package of the same name, served from grenudi/arch-repository). Rejected names:
`cpu-priority` (says the route, not the end; and it is weights, not priority),
`gaming-tweaks` (vague, and audio comes first), `cachyos-...` (not CachyOS's own
package; must not look like it).

Files (no scripts, no install hooks):

```
/usr/lib/systemd/user/pipewire.service.d/50-sound-first.conf
/usr/lib/systemd/user/pipewire-pulse.service.d/50-sound-first.conf
/usr/lib/systemd/user/wireplumber.service.d/50-sound-first.conf
    [Service]
    CPUWeight=1000
    IOWeight=1000
/usr/lib/systemd/user/app-steam-.scope.d/50-games-first.conf
    [Scope]
    CPUWeight=500
    IOWeight=500
/usr/lib/systemd/system/docker-.scope.d/50-builds-yield.conf   (optional, see choices)
    [Scope]
    CPUWeight=50
/usr/share/licenses/sound-and-games-first/LICENSE              (0BSD)
```

`depends=(systemd ananicy-cpp)`, `optdepends=(cachyos-ananicy-rules)`. No ananicy
rules of our own in the first version: CachyOS's rules already name every process
of ours (pipewire, wireplumber, easyeffects, wineserver, gamescope, the games). If a
gap shows (e.g. a game not in the list), the rule goes upstream to
CachyOS/ananicy-rules, not into our package — one place for names.

Why weights and not nice/RT: weights are proportional, so nothing starves (idle CPU
is always usable by a build; under contention a build with weight 100 gets 1/6 of
what a game scope with 500 gets). Children inherit their cgroup automatically:
everything Proton spawns stays in the Steam scope. RT is kept for what has a
deadline in µs — audio — and already set by PipeWire and rtkit with reset-on-fork.

Open, to verify before building (the failing test): that a prefix drop-in
`app-steam-.scope.d` applies to Steam's transient scopes (systemd documents prefix
drop-ins for all units, transient ones included — not yet seen on this machine).
