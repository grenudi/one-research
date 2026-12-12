#!/bin/sh
# sound-and-games-first: frame times with and without the weights, under full CPU load.
# TOTAL: about 4 minutes - two phases of 110 s each, plus a few seconds between.
# Run it while the game is running (MANGOHUD=1 in its launch options) and you are in a steady scene.
# Keys: Shift_L+F4 once at the start, then Shift_L+F2 once in each phase, when it says so. Nothing else.
#   phase A: game scope and audio services at the default weight 100 (as before the trial),
#   phase B: game scope 500, audio services 1000 (the trial's drop-ins).
# Each phase: an all-core rust-analyzer build cut at 110 s (it is load, not a build to finish); MangoHud logs 90 s.
# Changes, all undone at the end or on any failure (trap): three lines appended to ~/.config/MangoHud/MangoHud.conf
# (a copy kept and put back), cpu.weight written to the game scope and the audio services (set back to the
# drop-ins' 500 and 1000). No root, no system file.
set -eu
S=/tmp/claude-1000/s/222420380768/scratchpad/trial
OUT=$HOME/.local/share/sagf-trial/$(date +%Y%m%d-%H%M%S)
M=$HOME/.config/MangoHud/MangoHud.conf
C=/sys/fs/cgroup/user.slice/user-1000.slice/user@1000.service
G=$(ls -d $C/app.slice/app-steam-app*.scope | head -1)
T=$HOME/.cache/sagf-trial-target

weights() { # game audio
  echo "$1" > "$G/cpu.weight"
  for s in pipewire pipewire-pulse wireplumber; do echo "$2" > "$C/session.slice/$s.service/cpu.weight"; done
}
restore() {
  [ -f "$M.sagf-backup" ] && mv "$M.sagf-backup" "$M"
  weights 500 1000 2>/dev/null || true
  systemctl --user stop sagf-load-A.scope sagf-load-B.scope 2>/dev/null || true
  rm -rf "$HOME/.cache/sagf-trial-target"
}
phase() { # name game audio
  weights "$2" "$3"
  rm -rf "$HOME/.cache/sagf-trial-target"
  echo; echo "== PHASE $1 (game $2, audio $3): load starts now, 110 s."
  pw-top -b > "$OUT/$1.pwtop" 2>&1 &
  P=$!
  # its own scope, stopped by systemd at 110 s with every rustc it started (timeout alone would leave rustc running)
  ( cd "$S/ra-src" && systemd-run --user --scope --quiet --collect --unit="sagf-load-$1" -p RuntimeMaxSec=110 \
      cargo build --release --offline --locked -p rust-analyzer --target-dir "$T" > "$OUT/$1.build" 2>&1 ) &
  B=$!
  sleep 10
  echo ">>> PRESS Shift_L+F2 NOW (phase $1). MangoHud stops by itself after 90 s."
  wait $B || true
  kill $P 2>/dev/null || true
  echo "== PHASE $1 done."
}

mkdir -p "$OUT"
cp "$M" "$M.sagf-backup"
trap restore EXIT INT TERM
printf '\n%s\n%s\n%s\n' "output_folder=$OUT" 'log_duration=90' 'toggle_logging=Shift_L+F2' >> "$M"
echo "Total about 4 minutes. Game scope: $G"
echo ">>> PRESS Shift_L+F4 NOW (MangoHud reloads its config)."
sleep 8

phase A 100 100
phase B 500 1000

echo
echo "== ALL DONE. You can stop pressing keys. Logs in $OUT (the earlier CSV is phase A, the later phase B)."
ls -l "$OUT"
