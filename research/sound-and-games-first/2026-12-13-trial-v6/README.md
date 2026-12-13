# Trial v6, 2026-12-13 20:01-20:05 (Helldivers 2, fps cap 48)

One MangoHud log (`helldivers2_2026-12-13_20-01-26.csv.gz`, starts 20:01:26 = epoch 1797188486, `elapsed` in ns)
split by `phases.txt`, 5 s dropped at each switch. Windows in seconds from the log's start:
BASE 9.7-59.7, P 69.7-140.0, Q 152.4-222.5.

- BASE: the game alone; installed packages (weights 10000, scx_lavd gaming since boot); EasyEffects running.
- P: one sha256sum per CPU thread (12), the installed setup.
- Q: the same load; the game's scope a cgroup v2 remote cpuset partition on CCX1 (3-5,9-11), everything else on 0-2,6-8.

Beside it: walleye's keeper ran `osfact install` from 20:02:33 (P and Q), with USB reconnects of the phone at
20:02:44-51; BASE was clean of it.

The same windows for trial v5 (`../2026-12-13-trial-v5/`, log starts 00:19:37 = epoch 1797117577): BASE 7.2-57.2,
A 67.2-137.4, B 147.5-217.7, C 230.7-300.9.
