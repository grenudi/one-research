#!/bin/sh
# sound-and-games-first trial v6. TOTAL: about 4.5 minutes. Press Shift+F4, then Shift+F2, once each, at the start. That's all.
# It asks for your password ONCE, right at the start, in this terminal (part Q writes root-owned cgroup files).
# Then go to the game, in a steady scene, press the two keys when told, and just play. MangoHud records the whole
# run as one log and stops by itself; the parts are told apart afterwards by the times in phases.txt:
#   BASE 60 s: the game alone, as installed now (packages: weights 10000, scx_lavd gaming).
#   P 80 s: generic load on every thread, the installed setup as it is.
#   Q 80 s: the same load, and the game keeps one whole CCX for itself (cpus 3-5,9-11: three cores, their
#           hyperthread siblings, their own L3) by a cgroup v2 cpuset partition; every other process, whatever it is,
#           is moved off those CPUs by the kernel at once and runs on 0-2,6-8.
# The load is one busy process per CPU thread (sha256sum of /dev/zero) in its own scope, stopped by systemd at 80 s.
# Changes, all undone at the end or on any failure (trap): three lines appended to ~/.config/MangoHud/MangoHud.conf
# (a copy kept and put back); for part Q only, cpuset.cpus.exclusive on the game's ancestors and the game scope as a
# partition root, written back to empty and "member"; AllowedCPUs on the game scope at runtime, reset. No file under
# /etc and nothing that outlives the run.
set -eu
OUT=$HOME/.local/share/sagf-trial/$(date +%Y%m%d-%H%M%S)
PH=$OUT/phases.txt
M=$HOME/.config/MangoHud/MangoHud.conf
R=/sys/fs/cgroup
U1=$R/user.slice
U2=$U1/user-1000.slice
U3=$U2/user@1000.service
U4=$U3/app.slice
GU=$(systemctl --user list-units --plain --no-legend 'app-steam-app*.scope' | cut -d' ' -f1 | head -1)
G=$U4/$GU
KEEP=3-5,9-11
N=$(nproc)

mark() { echo "$(date +%s.%N) $(date +%T.%3N) $*" >> "$PH"; }
unpartition() {
  echo member | sudo -n tee "$G/cpuset.cpus.partition" >/dev/null 2>&1 || true
  for d in "$G" "$U4" "$U3" "$U2" "$U1"; do echo "" | sudo -n tee "$d/cpuset.cpus.exclusive" >/dev/null 2>&1 || true; done
  systemctl --user set-property --runtime "$GU" AllowedCPUs= 2>/dev/null || true
}
restore() {
  [ -f "$M.sagf-backup" ] && mv "$M.sagf-backup" "$M"
  systemctl --user stop sagf-load-P.scope sagf-load-Q.scope 2>/dev/null || true
  unpartition
  mark "restored: game partition=$(cat $G/cpuset.cpus.partition 2>/dev/null) game cpus=$(cat $G/cpuset.cpus.effective 2>/dev/null) scheduler=$(scxctl get 2>&1)"
}
part() { # name
  pw-top -b > "$OUT/$1.pwtop" 2>&1 &
  P=$!
  mark "start $1 load=$N-threads scheduler=$(scxctl get 2>&1) game-cpus=$(cat $G/cpuset.cpus.effective 2>/dev/null || echo all) partition=$(cat $G/cpuset.cpus.partition 2>/dev/null || echo none)"
  echo "== PART $1: 80 s."
  systemd-run --user --scope --quiet --collect --unit="sagf-load-$1" -p RuntimeMaxSec=80 \
    sh -c "sleep 2; cat /sys/fs/cgroup\$(cut -d: -f3 /proc/self/cgroup)/cpuset.cpus.effective > $OUT/$1.load-cpus 2>/dev/null; for i in \$(seq $N); do sha256sum /dev/zero & done; wait" > /dev/null 2>&1 || true
  mark "end $1 load-cpus=$(cat $OUT/$1.load-cpus 2>/dev/null || echo unknown) scheduler=$(scxctl get 2>&1)"
  kill $P 2>/dev/null || true
  sudo -n true 2>/dev/null || true   # keeps the password fresh, so nothing asks again inside the game
}

[ -n "$GU" ] || { echo "No Steam game scope found: start the game first."; exit 1; }
echo "Total about 4.5 minutes. Press Shift+F4, then Shift+F2, once each, at the start. That's all."
echo "Your password, once, for part Q:"
sudo -v
mkdir -p "$OUT"
cp "$M" "$M.sagf-backup"
trap restore EXIT INT TERM
printf '\n%s\n%s\n%s\n' "output_folder=$OUT" 'log_duration=300' 'toggle_logging=Shift_L+F2' >> "$M"
mark "trial v6 game=$GU weight=$(cat $G/cpu.weight 2>/dev/null) scheduler=$(scxctl get 2>&1)"
echo "Now go to the game (steady scene)."
sleep 10
mark "told to press Shift_L+F4"
echo ">>> PRESS Shift_L+F4 NOW (MangoHud reloads its config)."
sleep 6
mark "told to press Shift_L+F2 (one recording starts)"
echo ">>> PRESS Shift_L+F2 NOW - once. Then just play; no more keys."
sleep 8

pw-top -b > "$OUT/BASE.pwtop" 2>&1 &
P=$!
mark "start BASE load=none scheduler=$(scxctl get 2>&1)"
echo "== PART BASE (the game alone): 60 s."
sleep 60
mark "end BASE"
kill $P 2>/dev/null || true
sudo -n true 2>/dev/null || true

part P

# Q: the game keeps CCX1. systemd keeps the cpuset controller on down to the game (AllowedCPUs at runtime);
# then a remote partition: every ancestor below the root lends KEEP as exclusive, the game becomes a partition root.
systemctl --user set-property --runtime "$GU" AllowedCPUs=0-11
for d in "$U1" "$U2" "$U3" "$U4" "$G"; do echo "$KEEP" | sudo -n tee "$d/cpuset.cpus.exclusive" >/dev/null; done
echo root | sudo -n tee "$G/cpuset.cpus.partition" >/dev/null
sleep 2
PS=$(cat "$G/cpuset.cpus.partition")
mark "partition: game=$PS game-cpus=$(cat $G/cpuset.cpus.effective) others(app.slice)=$(cat $U4/cpuset.cpus.effective) system.slice=$(cat $R/system.slice/cpuset.cpus.effective 2>/dev/null)"
case "$PS" in root) ;; *) echo "Part Q could not be applied (partition: $PS); restoring."; exit 1 ;; esac
part Q
unpartition
mark "unpartitioned: game partition=$(cat $G/cpuset.cpus.partition) game-cpus=$(cat $G/cpuset.cpus.effective)"

echo
echo "== ALL DONE. You can stop playing for the test; MangoHud stops its log by itself. Logs in $OUT."
echo "Everything is back as installed (weights 10000, scx_lavd gaming, all CPUs for everyone)."
cat "$PH"
