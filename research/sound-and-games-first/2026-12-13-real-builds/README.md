# Real-builds trial, 2026-12-13 20:49-20:58 (Helldivers 2, cap 48 fps)

One MangoHud log (starts 20:50:20 = epoch 1797191420; `elapsed` in ns), split by `phases.txt`, 5 s dropped at each
switch. Windows in seconds from the log's start: BASE 5-39.9 (the log began 16 s into BASE), LAVD-DOCKER 50.1-111.0,
LAVD-CARGO 121.2-181.5, TOP-DOCKER 193.7-254.9, TOP-CARGO 265.1-325.3, LAYERED-DOCKER 339.6-401.3,
LAYERED-CARGO 411.6-471.8. Statistics with LC_ALL=C: median = sorted[floor(N/2)], p99 = sorted[floor(0.99 N)].

Background per part, read afterwards (journal, nix-daemon's log and CPU counter, files written in agent worktrees):
- BASE: light - lab-tools builder's workspace tests started 20:50:17 (no recompile; duration not known).
- LAVD-DOCKER, LAVD-CARGO, TOP-CARGO: clean of anything recorded.
- TOP-DOCKER: light - lpoco host releases, 4 s at 20:54:31.
- LAYERED-DOCKER: heavy - nix-daemon burst 20:55:51-20:57:47 (about 200 clients; the daemon's CPU counter grew about
  750 s since 20:30 over two bursts, this and 20:46-47), lpoco host clones 3 s of CPU.
- LAYERED-CARGO: light to heavy in its first 40 s (the nix burst's tail), lpoco host follow 20:57:58-20:58:02.
Builds run by agents inside the Claude app's scope leave no journal line; none wrote to any agent worktree in a part.
