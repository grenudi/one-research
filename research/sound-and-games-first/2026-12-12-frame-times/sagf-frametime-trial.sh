#!/bin/sh
# sound-and-games-first: frame times with and without the weights, under a full-CPU build.
# Run it while Helldivers 2 is running (MANGOHUD=1 is already in its launch options) and you are in a steady scene.
# It runs two clean rust-analyzer release builds on all cores (about 2.5 min each):
#   phase A: the game scope and audio services at the default weight 100 (as before the trial),
#   phase B: game scope 500, audio services 1000 (the trial's drop-ins).
# In each phase, press Shift_L+F2 in the game when told to; MangoHud logs 90 s, then stops by itself.
# What it changes, and how it is undone at the end: three lines appended to ~/.config/MangoHud/MangoHud.conf
# (a copy is kept as MangoHud.conf.sagf-backup and put back), and cpu.weight written to the running game scope
# and the audio services' cgroups (set back to the drop-ins' values). No root, no system file.
set -eu
S=/tmp/claude-1000/s/222420380768/scratchpad/trial
OUT=$HOME/.local/share/sagf-trial
M=$HOME/.config/MangoHud/MangoHud.conf
C=/sys/fs/cgroup/user.slice/user-1000.slice/user@1000.service
G=$(ls -d $C/app.slice/app-steam-app*.scope | head -1)
mkdir -p "$OUT"
cp "$M" "$M.sagf-backup"
trap '[ -f "$M.sagf-backup" ] && mv "$M.sagf-backup" "$M"' EXIT INT TERM
printf '\n%s\n%s\n%s\n' "output_folder=$OUT" 'log_duration=90' 'toggle_logging=Shift_L+F2' >> "$M"
echo "game scope: $G"; echo ">>> press Shift_L+F4 in the game now (MangoHud reloads its config), then wait"; sleep 5

echo 100 > "$G/cpu.weight"
for s in pipewire pipewire-pulse wireplumber; do echo 100 > "$C/session.slice/$s.service/cpu.weight"; done
echo "PHASE A (weights 100). Starting the build; press Shift_L+F2 in the game in 20 s."
timeout -k 30s 20m sh "$S/run.sh" frames-A > "$OUT/A.out" 2>&1 &
sleep 20; echo ">>> press Shift_L+F2 now (phase A)"; wait; cat "$OUT/A.out"

echo 500 > "$G/cpu.weight"
for s in pipewire pipewire-pulse wireplumber; do echo 1000 > "$C/session.slice/$s.service/cpu.weight"; done
echo "PHASE B (game 500, audio 1000). Starting the build; press Shift_L+F2 in the game in 20 s."
timeout -k 30s 20m sh "$S/run.sh" frames-B > "$OUT/B.out" 2>&1 &
sleep 20; echo ">>> press Shift_L+F2 now (phase B)"; wait; cat "$OUT/B.out"

mv "$M.sagf-backup" "$M"
echo "done: MangoHud.conf restored; logs in $OUT (the first CSV is phase A, the second phase B)"
ls -l "$OUT"
