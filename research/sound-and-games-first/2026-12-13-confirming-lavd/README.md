# Confirming run, 2026-12-13 21:45-21:49 (hung after LAVD-CARGO; stopped by Ctrl+C at 22:00, restored)

One MangoHud log (starts 21:45:32 = epoch 1797194732, 630 s), split by `phases.txt`, 5 s dropped at each switch:
BASE 9.5-59.5, LAVD-DOCKER 69.7-130.5, LAVD-CARGO 140.8-200.8, and IDLE-AFTER 213-600 (the game under lavd gaming
with no trial load, while the script hung). Background at the start: 0.87 CPU, of which EasyEffects 42% and kwin 26%
(the desktop); the parts' counters show no system-side load beyond the trial's own build (system.slice minus the
docker build: 0.06 CPU in LAVD-DOCKER). The hang: a bare `wait` in the cargo part waited for the part's pw-top too
(fixed in grenudi/low-latency-arch ed75e05; pw-top line-buffered in 2863d97).
