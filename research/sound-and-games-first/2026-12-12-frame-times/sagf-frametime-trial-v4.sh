#!/bin/sh
# sound-and-games-first trial v4. TOTAL: about 5.5 minutes - a 60 s game-only baseline, then three 80 s parts under full CPU load.
# It asks for your password ONCE, right at the start, in this terminal (for switching the CPU scheduler in part C).
# Then go to the game, in a steady scene. Keys: Shift_L+F4 once when told; then Shift_L+F2 once in each of the four
# parts, when it says PRESS ... NOW.
#   BASE: the game alone, no load.
#   A: generic all-core load, all weights default (100), the kernel's own scheduler (EEVDF).
#   B: the same load, game and audio at the maximum weight (10000), EEVDF.
#   C: the same load, maximum weights, scx_lavd in its gaming mode.
# The load is one busy process per CPU thread (sha256sum of /dev/zero) in its own scope at the default weight,
# stopped by systemd at 80 s: it stands for any other load. MangoHud logs 55 s.
# Changes, all undone at the end or on any failure (trap): three lines appended to ~/.config/MangoHud/MangoHud.conf
# (a copy kept and put back); cpu.weight written to the game scope and audio services (set back to the drop-ins'
# 10000); scx_lavd started for part C and always stopped again (scxctl stop - back to the kernel's scheduler).
set -eu
OUT=$HOME/.local/share/sagf-trial/$(date +%Y%m%d-%H%M%S)
M=$HOME/.config/MangoHud/MangoHud.conf
C=/sys/fs/cgroup/user.slice/user-1000.slice/user@1000.service
G=$(ls -d $C/app.slice/app-steam-app*.scope | head -1)
N=$(nproc)

weights() { # game audio
  echo "$1" > "$G/cpu.weight"
  for s in pipewire pipewire-pulse wireplumber; do echo "$2" > "$C/session.slice/$s.service/cpu.weight"; done
}
restore() {
  [ -f "$M.sagf-backup" ] && mv "$M.sagf-backup" "$M"
  weights 10000 10000 2>/dev/null || true
  systemctl --user stop sagf-load-A.scope sagf-load-B.scope sagf-load-C.scope 2>/dev/null || true
  sudo -n scxctl stop >/dev/null 2>&1 || true
}
press() { sleep 10; echo ">>> PRESS Shift_L+F2 NOW ($1). MangoHud stops by itself after 55 s."; }
part() { # name game audio
  weights "$2" "$3"
  echo; echo "== PART $1 (game $2, audio $3, scheduler: $(scxctl get 2>&1)): load starts now, 80 s."
  pw-top -b > "$OUT/$1.pwtop" 2>&1 &
  P=$!
  systemd-run --user --scope --quiet --collect --unit="sagf-load-$1" -p RuntimeMaxSec=80 \
    sh -c "for i in \$(seq $N); do sha256sum /dev/zero & done; wait" > /dev/null 2>&1 &
  B=$!
  press "part $1"
  wait $B || true
  kill $P 2>/dev/null || true
  sudo -n true 2>/dev/null || true   # keeps the password fresh, so nothing asks again inside the game
  echo "== PART $1 done."
}

echo "Total about 5.5 minutes: baseline 60 s, parts A, B, C 80 s each."
echo "Your password, once, for switching the scheduler in part C:"
sudo -v
mkdir -p "$OUT"
cp "$M" "$M.sagf-backup"
trap restore EXIT INT TERM
printf '\n%s\n%s\n%s\n' "output_folder=$OUT" 'log_duration=55' 'toggle_logging=Shift_L+F2' >> "$M"
echo "Now go to the game. Game scope: $G"
sleep 10
echo ">>> PRESS Shift_L+F4 NOW (MangoHud reloads its config)."
sleep 8

echo; echo "== PART BASE (the game alone, no load): 60 s."
pw-top -b > "$OUT/BASE.pwtop" 2>&1 &
P=$!
press "baseline"
sleep 50
kill $P 2>/dev/null || true
sudo -n true 2>/dev/null || true
echo "== PART BASE done."

part A 100 100
part B 10000 10000
sudo -n scxctl start --sched lavd --mode gaming
sleep 3
part C 10000 10000
sudo -n scxctl stop || true
echo "Scheduler back to the kernel's own: $(scxctl get 2>&1)"

echo
echo "== ALL DONE. You can stop pressing keys. Logs in $OUT (by time: baseline, A, B, C)."
echo "The kernel's scheduler is back. If part C was clearly best, keeping scx_lavd is one more step; the numbers decide."
ls -l "$OUT"
