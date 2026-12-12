# Draft issue for CachyOS/CachyOS-Settings

Not sent. The author reads it, changes what he likes, and posts it himself. CONTRIBUTING.md asks for a
discussion in an issue before a pull request, so this is an issue. The pull request comes after.

---

**Title:** Proposal: CPUWeight for PipeWire's user services and Steam's game scopes (nice does not cross cgroups)

**Body:**

On a CachyOS desktop with `Delegate=cpu` for `user@.service` (shipped here in `delegate.conf`), every user process
sits in a non-root cgroup. Because of that, autogroup is bypassed, and a process's nice value only ranks it against
the other processes **in the same cgroup**. Between cgroups, `cpu.weight` decides, and today every user slice, service
and scope has the default weight of 100.

In practice, the nice values ananicy-rules gives games (`Game`, -5) and audio (`LowLatency_RT`, -12) do nothing
against a heavy job in another scope. That job can be a `cargo`/`make -j` build started from a terminal or IDE scope
under `app.slice`, or a container build in `system.slice`. Under load, a game and a build get equal CPU shares.

Measured on linux-cachyos 7.3.8 (EEVDF), Ryzen 5 3600, cachyos-settings 1.4.9, cachyos-ananicy-rules 1.1.50,
with Helldivers 2 (Proton) running and builds at load average 8–11 on 12 threads:

- `helldivers2.exe` had nice -5 from ananicy, in `app.slice/app-steam-app553850-….scope` (`cpu.weight` 100).
- The build ran in `app.slice/app-<terminal or IDE>-….scope` (`cpu.weight` 100) and in `system.slice/docker-….scope` (100).
- `session.slice` (pipewire, wireplumber, pipewire-pulse) had `cpu.weight` 100.
- PipeWire's data-loop threads are SCHED_FIFO (module-rt and rtkit). They are unaffected and had 0 xruns over 60 s.
  The proposal is about everything around them: wireplumber's main loop, pipewire-pulse protocol handling, filter
  apps such as EasyEffects, and the game.

Steam already starts every game in its own transient user scope, `app-steam-app<APPID>-<PID>.scope`. That makes a
single drop-in enough to cover the game and every process Proton/Wine spawns, because children stay in their cgroup.

**Proposed files** (no scripts):

```ini
# usr/lib/systemd/user/pipewire.service.d/10-cpu-weight.conf
# (same for pipewire-pulse.service.d and wireplumber.service.d)
[Service]
CPUWeight=1000
IOWeight=1000
```

```ini
# usr/lib/systemd/user/app-steam-.scope.d/10-cpu-weight.conf
[Scope]
CPUWeight=500
IOWeight=500
```

These are weights, not caps. An idle CPU stays fully usable by builds. Only under contention does a build's scope get
about 1/6 of a game scope's share. Nothing gains real-time priority, and nothing can starve.

**Before a PR, I will check:**
1. That the prefix drop-in `app-steam-.scope.d` applies to Steam's transient scopes: `cpu.weight` reads 500 inside
   the game's scope.
2. Before and after, with the same build load: pw-top ERR per node over 5 minutes, MangoHud frame-time 1% low and
   p99 for one game, and the wall time of one fixed build. I will post the numbers here.

Questions for you: is CachyOS-Settings the right home for this, or should it stay a user choice? Would you prefer
other values? Should `session.slice` as a whole get the weight instead of the three services?

---

## Notes for the author (not part of the issue)
- Docker's `docker-.scope.d` weight is **not** proposed upstream. It depends on how this machine runs builds, so it
  stays ours if you want it.
- If CachyOS takes the weights, our own package `sound-and-games-first` is not needed at all. If they decline, the
  same files go into our package unchanged.
- Run check 1 before posting. The command is in the report in the notes folder.
