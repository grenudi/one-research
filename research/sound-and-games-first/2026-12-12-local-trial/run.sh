#!/bin/sh
# One trial run: a clean release build of rust-analyzer on all cores, with pw-top and vmstat logged beside it.
# Usage: run.sh LABEL   (writes $S/LABEL.*; the build target lives in ~/.cache/sagf-trial-target, removed after the trial)
set -eu
S=/tmp/claude-1000/s/222420380768/scratchpad/trial
L=$1
T=$HOME/.cache/sagf-trial-target
rm -rf "$T"
pw-top -b > "$S/$L.pwtop" 2>&1 &
P=$!
vmstat 5 > "$S/$L.vmstat" &
V=$!
cat /proc/pressure/cpu > "$S/$L.psi"
date +%s > "$S/$L.start"
cd "$S/ra-src"
\
  timeout 1500 cargo build --release --offline --locked -p rust-analyzer --target-dir "$T" > "$S/$L.build" 2>&1
date +%s > "$S/$L.end"
cat /proc/pressure/cpu >> "$S/$L.psi"
kill $P $V
echo "$(( $(cat $S/$L.end) - $(cat $S/$L.start) )) s wall"; tail -2 "$S/$L.build"
