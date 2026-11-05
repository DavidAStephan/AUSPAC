#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # the one config file (AUSPAC_MATLAB, ...), as run_mini.sh / run_screen.sh
# run_dev.sh <label> -- TIER D, THE DEV LOOP (2026-11-05; research/model_build/programmes/dev_loop_2026-11-05/DESIGN.md). A design question in minutes:
# an edit to the GENERATED joint model is tested against the live record WITHOUT a clone, a pilot, a recalibration or a battery. NOT SCOREABLE: it never
# writes a .done, never touches the live tree, and its token says what it did not run. Landing evidence stays the screen + the landing battery.
#   1 SYNC   the live auspac/, data/ and archive/ into a PERSISTENT workspace ($AUSPAC_DEV_WS, default ~/AUSPAC_devws; outside the repo, so no guard
#            or grep ever sees a second copy of the model) -- incremental rsync, seconds after the first run
#   2 EDIT   DEV_SET="name=value,..."   rewrites each parameter's assignment line in the workspace joint (asserted: exactly one line per name)
#            DEV_PATCH=<script.py>      run as `python3 script.py <workspace joint path>` for equation edits (assert its anchors; the apply_*.py idiom)
#   3 R0     the R0 class table (CT_REGIMES=R0, every class shock, two-pass normalised) + class_table_diff.py against the LIVE record's report
#   4 LR     the R0 LR mini (DEV_LR_ARMS, default the mini's four), FAIL rows printed for comparison with auspac/aux/lr_pin.txt
# NOT RUN (stated in the token): the pilot (no re-estimation: a coefficient the edit should change must be set by DEV_SET), the recalibration (a stale
# launch calibration moves LEVELS, not the differenced IRFs), MCE/HY, the PF walls, the examples. DEV_SKIP_LR=1 skips step 4.
set -u
L=${1:?label}; M=$AUSPAC_MATLAB; LIVE=$AUSPAC_ROOT; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; t0=$(date +%s)
lap() { echo "$(( $(date +%s) - t0 ))s"; }
mkdir -p $WS/research/comparators/comparator_overlays_2026-09-29
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cp $LIVE/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $WS/research/comparators/comparator_overlays_2026-09-29/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do   # the clone recipe's research inputs (nw_clone.sh)
  [ -d $LIVE/research/$RD ] && { mkdir -p $WS/research/$(dirname $RD); rsync -a --delete --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $LIVE/research/$RD/ $WS/research/$RD/; }
done
OUT=$WS/auspac/ledger/logs/DEV_${L}_$(date +%Y%m%d_%H%M%S).log; mkdir -p $WS/auspac/ledger/logs; : > $OUT
say() { echo "$*" | tee -a $OUT; }
J=$WS/auspac/model/consumption_joint.mod
say "DEV ${L} START $(date '+%m-%d %H:%M:%S') | record $(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12) | sync $(lap)"
if [ -n "${DEV_SET:-}" ]; then
  python3 - "$J" "$DEV_SET" <<'PY' | tee -a $OUT || exit 1
import re, sys
p, kv = sys.argv[1], sys.argv[2]; t = open(p).read()
for item in kv.split(','):
    n, v = [s.strip() for s in item.split('=')]
    rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
    assert len(hits) == 1, f'DEV_SET: {n} has {len(hits)} assignment lines in the joint (expected 1)'
    print(f'DEV_SET {n}: {hits[0][1].strip()} -> {v}'); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
open(p, 'w').write(t)
PY
fi
if [ -n "${DEV_PATCH:-}" ]; then python3 "$DEV_PATCH" "$J" 2>&1 | tee -a $OUT; [ ${pipestatus[1]} -eq 0 ] || { say "DEV ${L}: STOP -- the patch failed"; exit 1; }; fi
say "edited joint $(git -C $LIVE hash-object $J | cut -c1-12) ($(diff $LIVE/auspac/model/consumption_joint.mod $J | grep -c '^>') line(s) changed) | $(lap)"
( cd $WS && CT_REGIMES=R0 $M -batch "run('auspac/probes/run_class_table_probe.m')" > ${OUT%.log}_ct.log 2>&1 )
grep -q "CLASS TABLE R0 SCREEN: DONE" $WS/auspac/probes/class_table_r0_screen.txt || { say "DEV ${L}: STOP -- the R0 class table did not finish (read ${OUT%.log}_ct.log)"; exit 1; }
( cd $WS && python3 auspac/aux/class_table_diff.py --record $LIVE/auspac/probes/class_table_report.txt ) | tee -a $OUT
say "R0 panel: $(lap)"
if [ "${DEV_SKIP_LR:-0}" != 1 ]; then
  ( cd $WS && MINI_REGIMES=R0 MINI_ARMS=${DEV_LR_ARMS:-eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm} zsh auspac/run_mini.sh DEV_${L} > ${OUT%.log}_lr.log 2>&1 )
  grep -h "LR NEUTRALITY PROBE" ${OUT%.log}_lr.log | tail -1 | cut -c1-160 | tee -a $OUT; grep -hE "FAIL" ${OUT%.log}_lr.log | grep "Q(T)" | sort -u | cut -c1-160 | tee -a $OUT
  say "R0 LR: $(lap)"
fi
say "DEV ${L}: DONE ($(lap)) -- NOT SCOREABLE: no pilot, no recalibration, R0 only, no PF walls, no examples; log $OUT"
