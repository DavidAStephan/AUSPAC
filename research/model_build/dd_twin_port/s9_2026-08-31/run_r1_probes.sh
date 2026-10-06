#!/bin/zsh
# run_r1_probes.sh — S9 STAGE R1: the per-host NATIVE-SPEED probes.
#
# One host per invocation argument; ONE MATLAB AT A TIME (run-rule 6). Each probe is a
# PILOT-only run (run_pilot already produces pilot_gate + all four parity exercises), with
# AUSPAC_R1_NATIVE naming the host so its block declines the port overwrite.
#
# ⛔ NOTHING HERE IS EVER COMMITTED. The stage re-runs the DEFAULT battery afterwards.
# Judge by the reader's output and the report tokens, never by the exit code (§1.-66).
set -u
cd "$(dirname "$0")/../../../.."
M=/Applications/MATLAB_R2026a.app/bin/matlab
OUT=research/model_build/dd_twin_port/s9_2026-08-31/probes
mkdir -p $OUT
for H in "$@"; do
  echo "=== R1 PROBE: $H  ($(date '+%H:%M:%S')) ==="
  AUSPAC_R1_NATIVE=$H $M -batch "run('dd_twin/run_pilot.m')" > $OUT/${H}_pilot.log 2>&1
  printf 'ABORT LINES: '; grep -c "PILOT: ABORTED\|ABORTED" $OUT/${H}_pilot.log
  grep -m3 "PILOT: ABORTED" -A6 $OUT/${H}_pilot.log 2>/dev/null | head -12
  grep -m1 "S9 R1 PROBE ACTIVE" -A3 $OUT/${H}_pilot.log 2>/dev/null | head -4
  python3 research/model_build/dd_twin_port/s9_2026-08-31/r1_read_probe.py "$H" 2>&1 | tee $OUT/${H}_read.txt
  echo
done
echo "=== R1 PROBES DONE $(date '+%H:%M:%S') ==="
