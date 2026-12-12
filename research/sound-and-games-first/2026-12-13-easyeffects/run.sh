#!/bin/sh
# EasyEffects under load: part A its unit at weight 100, part B at 10000 by a template drop-in (probed, then removed).
# Both chains run on silence: playback of /dev/zero into easyeffects_sink, capture of easyeffects_source into /dev/null.
set -eu
W=/tmp/claude-1000/s/222420380768/scratchpad/ee
U=$(systemctl --user list-units --plain --no-legend 'app-com.github.wwmm.easyeffects@*' | cut -d' ' -f1)
CG=/sys/fs/cgroup/user.slice/user-1000.slice/user@1000.service/app.slice/$U
D=$HOME/.config/systemd/user/app-com.github.wwmm.easyeffects@.service.d
N=$(nproc)
mark() { echo "$(date +%s) $(date +%T) $*" >> "$W/phases.txt"; }
cleanup() {
  rm -f "$D/50-sagf-probe.conf"; rmdir "$D" 2>/dev/null || true
  systemctl --user daemon-reload
  echo 100 > "$CG/cpu.weight" 2>/dev/null || true
  kill $PL $RC 2>/dev/null || true
  systemctl --user stop sagf-ee-load-A.scope sagf-ee-load-B.scope 2>/dev/null || true
  mark "cleaned up: weight $(cat $CG/cpu.weight), dropins: $(systemctl --user show $U -p DropInPaths --value)"
}
: > "$W/phases.txt"
timeout 240 pw-cat -p --raw --format s16 --rate 48000 --channels 2 --target easyeffects_sink - < /dev/zero &
PL=$!
timeout 240 pw-cat -r --raw --format s16 --rate 48000 --channels 1 --target easyeffects_source - > /dev/null &
RC=$!
trap cleanup EXIT INT TERM
sleep 5
for P in A B; do
  if [ $P = A ]; then echo 100 > "$CG/cpu.weight"; else
    mkdir -p "$D"; printf '%s\n' '[Service]' 'CPUWeight=10000' 'IOWeight=10000' > "$D/50-sagf-probe.conf"
    systemctl --user daemon-reload
    mark "probe: DropInPaths=$(systemctl --user show $U -p DropInPaths --value) CPUWeight=$(systemctl --user show $U -p CPUWeight --value)"
  fi
  pw-top -b > "$W/$P.pwtop" 2>&1 &
  T=$!
  mark "start $P weight=$(cat $CG/cpu.weight) scheduler=$(scxctl get)"
  systemd-run --user --scope --quiet --collect --unit="sagf-ee-load-$P" -p RuntimeMaxSec=80 \
    sh -c "for i in \$(seq $N); do sha256sum /dev/zero & done; wait" > /dev/null 2>&1 || true
  mark "end $P"
  kill $T 2>/dev/null || true
  sleep 3
done
