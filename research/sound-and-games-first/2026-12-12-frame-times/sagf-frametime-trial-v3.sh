#!/bin/sh
# sound-and-games-first trial v3. TOTAL: about 4 minutes - a 60 s game-only baseline, then two 80 s phases under full CPU load.
# Run it while the game is running (MANGOHUD=1 in its launch options) and you are in a steady scene.
# Keys: Shift_L+F4 once at the start; then Shift_L+F2 once in each of the three parts, when it says PRESS ... NOW.
#   BASE: no load (the game alone),
#   A: all-core build, everything at weight 100 (as before the trial),
#   B: all-core build that runs idle (CPUWeight=idle), game 500, audio 1000 (the trial's setup).
# The load is a rust-analyzer build in its own scope, stopped by systemd at 80 s with every rustc. MangoHud logs 55 s.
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
press() { sleep 10; echo ">>> PRESS Shift_L+F2 NOW ($1). MangoHud stops by itself after 55 s."; }
phase() { # name game audio build-weight
  weights "$2" "$3"
  rm -rf "$HOME/.cache/sagf-trial-target"
  echo; echo "== PART $1 (game $2, audio $3, build $4): load starts now, 80 s."
  pw-top -b > "$OUT/$1.pwtop" 2>&1 &
  P=$!
  ( cd "$S/ra-src" && systemd-run --user --scope --quiet --collect --unit="sagf-load-$1" -p RuntimeMaxSec=80 -p CPUWeight="$4" \
      cargo build --release --offline --locked -p rust-analyzer --target-dir "$T" > "$OUT/$1.build" 2>&1 ) &
  B=$!
  press "part $1"
  wait $B || true
  kill $P 2>/dev/null || true
  echo "== PART $1 done."
}

mkdir -p "$OUT"
cp "$M" "$M.sagf-backup"
trap restore EXIT INT TERM
printf '\n%s\n%s\n%s\n' "output_folder=$OUT" 'log_duration=55' 'toggle_logging=Shift_L+F2' >> "$M"
echo "Total about 4 minutes: baseline 60 s, part A 80 s, part B 80 s. Game scope: $G"
echo ">>> PRESS Shift_L+F4 NOW (MangoHud reloads its config)."
sleep 8

echo; echo "== PART BASE (the game alone, no load): 60 s."
pw-top -b > "$OUT/BASE.pwtop" 2>&1 &
P=$!
press "baseline"
sleep 50
kill $P 2>/dev/null || true
echo "== PART BASE done."

phase A 100 100 100
phase B 500 1000 idle

echo
echo "== ALL DONE. You can stop pressing keys. Logs in $OUT (by time: baseline, then A, then B)."
ls -l "$OUT"
