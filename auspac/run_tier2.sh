#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
# run_tier2.sh — TIER 2 of R73 (register §1.-495, STANDING_CLAUSES v11; ledger row W0.4).
#
# WHAT IT IS. The LR neutrality probe ALONE — every arm, all three regimes, T = 200 — i.e. the one leg of
# run_step_fast.sh that produces the D0 count, without the ~2.5 h of PF exhibits around it. It answers
# "how many long-run wall rows are open on THIS model?" at the end of a stage.
#
# ⚖ WHAT IT IS NOT. It is NOT a landing: it writes no .done token, moves no pin and re-pins nothing. The
#   report it writes IS scoreable (no LR_ARMS, T = 200, so the probe does not downgrade its token), and
#   check_lr_neutrality.py is run at the end to show the count against the pin — but a NEW failure here is
#   information for the stage, not a kill; kills are adjudicated at a Tier 4 battery. It measures NO D1–D5.
#
# ⚠ THE PREVIOUS REPORT IS ARCHIVED, NOT DELETED: auspac/probes/lr_neutrality_report.txt is the scoreable
#   record of the last battery, and this run REPLACES it. The archive path is printed. To put the battery's
#   report back:  cp <archive> auspac/probes/lr_neutrality_report.txt
#
# USAGE:  zsh auspac/run_tier2.sh [label]
set -u
# ⚠ KEEP THE MACHINE AWAKE (register §1.-505, 2026-09-21). This Mac's idle-sleep timer is ONE MINUTE (`pmset -g`: sleep 1). MEASURED: battery
#   L111A logged 35 sleep events in 3 h and woke only when someone looked at it -- its '2.5 h PF phase' was mostly SUSPENSION (solver time 24 min),
#   and a Tier 2 run lost 43 min the same way. caffeinate -dims (auspac_keepawake, RV0.4) holds the sleep assertions for exactly as long as THIS script lives.
auspac_keepawake
cd "$(dirname "$0")/.."
L=${1:-tier2}
STAMP=$(date '+%Y%m%d_%H%M%S')
OUT=auspac/TIER2_${L}_${STAMP}.log
M=$AUSPAC_MATLAB
REP=auspac/probes/lr_neutrality_report.txt
ARCH=auspac/probes/lr_neutrality_report.before_${L}_${STAMP}.txt
{
echo "=============================================================================="
echo "TIER 2 '$L'  —  $(date '+%Y-%m-%d %H:%M:%S')   (the LR probe alone, all arms, T = 200)"
echo "  model: $(md5 -q auspac/model/consumption_joint.mod | cut -c1-12) (md5)   swap: $(sysctl -n vm.swapusage)"
echo "=============================================================================="
} | tee "$OUT"
if [ -f "$REP" ]; then cp "$REP" "$ARCH"; echo "previous report archived -> $ARCH" | tee -a "$OUT"; fi
rm -f "$REP"
t0=$(date +%s)
env -u LR_ARMS -u LR_T $M -batch "run('auspac/probes/run_lr_probe.m')" >> "$OUT" 2>&1
t1=$(date +%s)
# ⚠ MATLAB may exit "fatal error" at TEARDOWN after a PF run (§1.-66): judge by the report, never the exit code.
echo "== TIER 2 '$L': $(( t1 - t0 )) s wall clock ==" | tee -a "$OUT"
if [ ! -f "$REP" ]; then echo "⛔ NO REPORT WRITTEN — read $OUT" | tee -a "$OUT"; exit 1; fi
{
echo "-- wall failures by wall x regime --"
grep "LRROW" "$REP" | grep -E "\| *(FAIL|MOVING)" | awk -F'|' '{gsub(/ /,"",$2); gsub(/ /,"",$4); c[$2" "$4]++} END{for(k in c) print "  " k, c[k]}' | sort
echo "-- wall failures by arm --"
grep "LRROW" "$REP" | grep -E "\| *(FAIL|MOVING)" | awk -F'|' '{gsub(/ /,"",$3); c[$3]++} END{for(k in c) print "  " k, c[k]}' | sort
echo "-- wall rows FAILING (FAIL or MOVING): $(grep LRROW "$REP" | grep -cE "\| *(FAIL|MOVING)")   R75 CONVERGING (accepted, disclosed): $(grep LRROW "$REP" | grep -cE "\| *CONVERGING")   (pinned open: $(grep -c '^LR_OPEN' auspac/aux/lr_pin.txt))"
} | tee -a "$OUT"
python3 auspac/aux/check_lr_neutrality.py 2>&1 | grep -E 'R75 CONVERGING|wall row|D0:|NEW FAILURE' | cut -c1-220 | tee -a "$OUT"
