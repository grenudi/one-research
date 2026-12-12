#!/bin/sh
# sound-and-games-first trial v5. TOTAL: about 5.5 minutes. Press Shift+F4, then Shift+F2, once each, at the start. That's all.
# It asks for your password ONCE, right at the start, in this terminal (for switching the CPU scheduler in part C).
# Then go to the game, in a steady scene, press the two keys when told, and just play. MangoHud records the whole
# run as one log and stops by itself; the parts are told apart afterwards by the times in phases.txt:
#   BASE 60 s: the game alone, no load.
#   A 80 s: generic all-core load, all weights default (100), the kernel's own scheduler (EEVDF).
#   B 80 s: the same load, game and audio at the maximum weight (10000), EEVDF.
#   C 80 s: the same load, maximum weights, scx_lavd in its gaming mode.
# The load is one busy process per CPU thread (sha256sum of /dev/zero) in its own scope at the default weight,
# stopped by systemd at 80 s: it stands for any other load.
# Changes, all undone at the end or on any failure (trap): three lines appended to ~/.config/MangoHud/MangoHud.conf
# (a copy kept and put back); cpu.weight written to the game scope and audio services (set back to the drop-ins'
# 10000); scx_lavd started for part C and always stopped again (scxctl stop - back to the kernel's scheduler).
set -eu
OUT=$HOME/.local/share/sagf-trial/$(date +%Y%m%d-%H%M%S)
PH=$OUT/phases.txt
M=$HOME/.config/MangoHud/MangoHud.conf
C=/sys/fs/cgroup/user.slice/user-1000.slice/user@1000.service
G=$(ls -d $C/app.slice/app-steam-app*.scope | head -1)
N=$(nproc)

mark() { echo "$(date +%s.%N) $(date +%T.%3N) $*" >> "$PH"; }
weights() { # game audio
  echo "$1" > "$G/cpu.weight"
  for s in pipewire pipewire-pulse wireplumber; do echo "$2" > "$C/session.slice/$s.service/cpu.weight"; done
}
restore() {
  [ -f "$M.sagf-backup" ] && mv "$M.sagf-backup" "$M"
  weights 10000 10000 2>/dev/null || true
  systemctl --user stop sagf-load-A.scope sagf-load-B.scope sagf-load-C.scope 2>/dev/null || true
  sudo -n scxctl stop >/dev/null 2>&1 || true
  mark "restored"
}
part() { # name game audio
  weights "$2" "$3"
  S=$(scxctl get 2>&1)
  pw-top -b > "$OUT/$1.pwtop" 2>&1 &
  P=$!
  mark "start $1 game=$2 audio=$3 load=$N-threads scheduler=$S"
  echo "== PART $1 (game $2, audio $3, scheduler: $S): 80 s."
  systemd-run --user --scope --quiet --collect --unit="sagf-load-$1" -p RuntimeMaxSec=80 \
    sh -c "for i in \$(seq $N); do sha256sum /dev/zero & done; wait" > /dev/null 2>&1 || true
  mark "end $1"
  kill $P 2>/dev/null || true
  sudo -n true 2>/dev/null || true   # keeps the password fresh, so nothing asks again inside the game
}

echo "Total about 5.5 minutes. Press Shift+F4, then Shift+F2, once each, at the start. That's all."
echo "Your password, once, for switching the scheduler in part C:"
sudo -v
mkdir -p "$OUT"
cp "$M" "$M.sagf-backup"
trap restore EXIT INT TERM
printf '\n%s\n%s\n%s\n' "output_folder=$OUT" 'log_duration=400' 'toggle_logging=Shift_L+F2' >> "$M"
mark "trial v5 game-scope=$G"
echo "Now go to the game (steady scene)."
sleep 10
mark "told to press Shift_L+F4"
echo ">>> PRESS Shift_L+F4 NOW (MangoHud reloads its config)."
sleep 6
mark "told to press Shift_L+F2 (one recording starts)"
echo ">>> PRESS Shift_L+F2 NOW - once. Then just play; no more keys."
sleep 8

weights 10000 10000
pw-top -b > "$OUT/BASE.pwtop" 2>&1 &
P=$!
mark "start BASE game=10000 audio=10000 load=none scheduler=$(scxctl get 2>&1)"
echo "== PART BASE (the game alone): 60 s."
sleep 60
mark "end BASE"
kill $P 2>/dev/null || true
sudo -n true 2>/dev/null || true

part A 100 100
part B 10000 10000
sudo -n scxctl start --sched lavd --mode gaming
sleep 3
part C 10000 10000
sudo -n scxctl stop || true
mark "scheduler back: $(scxctl get 2>&1)"

echo
echo "== ALL DONE. You can stop playing for the test; MangoHud stops its log by itself. Logs in $OUT."
echo "The kernel's scheduler is back. If part C was clearly best, keeping scx_lavd is one more step; the numbers decide."
cat "$PH"
