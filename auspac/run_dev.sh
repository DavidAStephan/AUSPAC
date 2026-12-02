#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # the one config file (AUSPAC_MATLAB, ...), as run_mini.sh / run_screen.sh
# run_dev.sh <label> -- TIER D, THE DEV LOOP (2026-11-05; research/model_build/programmes/dev_loop_2026-11-05/DESIGN.md). A design question in minutes:
# an edit to the GENERATED joint model is tested against the live record WITHOUT a clone, a pilot, a recalibration or a battery. NOT SCOREABLE: it never
# writes a .done, never touches the live tree, and its token says what it did not run. Landing evidence stays the screen + the landing battery.
#   SYNC   the live auspac/, data/, archive/ and the clone recipe's research inputs into a PERSISTENT workspace ($AUSPAC_DEV_WS, default ~/AUSPAC_devws;
#          outside the repo, so no guard or grep ever sees a second copy of the model) -- incremental rsync, seconds
#   EDIT   DEV_SET="name=value,..."   rewrites each parameter's assignment line in the workspace joint (asserted: exactly one line per name)
#          DEV_PATCH=<script.py>      run as `python3 script.py <workspace joint path>` for equation edits (assert its anchors; the apply_*.py idiom)
#          DEV_SWEEP="set1;set2;..."  several DEV_SET variants in turn, each against the same cached record (DEV_MCE route only)
#   PHASE 1 (default)  the R0 class table (CT_REGIMES=R0) + class_table_diff.py against the LIVE record's report, then the R0 LR mini   ~2.5 min
#   PHASE 2 (DEV_MCE=1) dev_panel.m: every class shock in R0 (T = DEV_RT, 200) AND MCE (T = DEV_MT, 100; no 2T ramp, no fallbacks) in one session,
#          against the RECORD's dev_panel at the same settings (cached by the record joint's hash) via dev_panel_diff.py; then the R0 LR mini
#          (DEV_SKIP_LR=1 skips it). DEV_CERTS=eps_i,eps_s,... restricts the shocks.
# NOT RUN (stated in the token): the pilot (no re-estimation: a coefficient the edit should change must be set by DEV_SET), the recalibration (a stale
# launch calibration moves LEVELS, not the differenced IRFs), HY, the PF walls (LEG C, W3e, D3 in the battery's form), the examples.
set -u
L=${1:?label}; M=$AUSPAC_MATLAB; LIVE=$AUSPAC_ROOT; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}; t0=$(date +%s)
lap() { echo "$(( $(date +%s) - t0 ))s"; }
mkdir -p $WS/research/comparators/comparator_overlays_2026-09-29 $WS/devcache
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cp $LIVE/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $WS/research/comparators/comparator_overlays_2026-09-29/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do   # the clone recipe's research inputs (nw_clone.sh)
  [ -d $LIVE/research/$RD ] && { mkdir -p $WS/research/$(dirname $RD); rsync -a --delete --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $LIVE/research/$RD/ $WS/research/$RD/; }
done
OUT=$WS/auspac/ledger/logs/DEV_${L}_$(date +%Y%m%d_%H%M%S).log; mkdir -p $WS/auspac/ledger/logs; : > $OUT
say() { echo "$*" | tee -a $OUT; }
J=$WS/auspac/model/consumption_joint.mod; REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod)
say "DEV ${L} START $(date '+%m-%d %H:%M:%S') | record ${REC:0:12} | sync $(lap)"
apply_edits() {   # $1 = a DEV_SET string ('' = none); DEV_PATCH from the environment. Always starts from the pristine live joint.
  # $2 = 'record': THE RECORD's panel -- no DEV_PATCH, and the joint must be the live one byte for byte. ⚠ (2026-11-08, register §1.-1159) the
  # record step applied DEV_PATCH too, so with DEV_MCE=1 a structural patch sat in BOTH panels (the diff showed only DEV_SET) and the patched
  # panel was cached under the record's hash: R426A's '0 sign / 0 move' and DFA's '3 sign / 9 move' compared the patch with itself.
  cp $LIVE/auspac/model/consumption_joint.mod $J
  if [ -n "$1" ]; then
    python3 - "$J" "$1" <<'PY' | tee -a $OUT || return 1
import re, sys
p, kv = sys.argv[1], sys.argv[2]; t = open(p).read()
for item in kv.split(','):
    n, v = [s.strip() for s in item.split('=')]
    rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
    assert len(hits) == 1, f'DEV_SET: {n} has {len(hits)} assignment lines in the joint (expected 1)'
    print(f'DEV_SET {n}: {hits[0][1].strip()} -> {v}'); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
open(p, 'w').write(t)
PY
    # ⚠ (2026-12-02, RDP review D22) `|| return 1` above tests tee, not python: a failed DEV_SET assertion (a misspelled name) ran the NULL
    # silently and reported 0 cells moved (RVCG1R / RVCG2R). Test python's own status, as the DEV_PATCH branch does.
    [ ${pipestatus[1]} -eq 0 ] || { echo "DEV_SET FAILED (see the assertion above)" | tee -a $OUT; return 1; }
  fi
  if [ -n "${DEV_PATCH:-}" ] && [ "${2:-}" != record ]; then python3 "$DEV_PATCH" "$J" 2>&1 | tee -a $OUT; [ ${pipestatus[1]} -eq 0 ] || return 1; fi
  if [ "${2:-}" = record ] && ! cmp -s $LIVE/auspac/model/consumption_joint.mod $J; then say "DEV ${L}: STOP -- the record panel's joint is not the live joint"; return 1; fi
  say "edited joint $(git -C $LIVE hash-object $J | cut -c1-12) ($(diff $LIVE/auspac/model/consumption_joint.mod $J | grep -c '^>') line(s) changed) | $(lap)"
}
run_lr() {
  [ "${DEV_SKIP_LR:-0}" = 1 ] && return
  ( cd $WS && MINI_REGIMES=R0 MINI_ARMS=${DEV_LR_ARMS:-eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm} zsh auspac/run_mini.sh DEV_${L}$1 > ${OUT%.log}_lr$1.log 2>&1 )
  grep -h "LR NEUTRALITY PROBE" ${OUT%.log}_lr$1.log | tail -1 | cut -c1-160 | tee -a $OUT; grep -hE "FAIL" ${OUT%.log}_lr$1.log | grep "Q(T)" | sort -u | cut -c1-160 | tee -a $OUT
  say "R0 LR: $(lap)"
}
if [ "${DEV_MCE:-0}" != 1 ]; then
  # ---------------------------------------------------------------- PHASE 1: the R0 class table against the live record's report
  apply_edits "${DEV_SET:-}" || { say "DEV ${L}: STOP -- the edit failed"; exit 1; }
  ( cd $WS && CT_REGIMES=R0 $M -batch "run('auspac/probes/run_class_table_probe.m')" > ${OUT%.log}_ct.log 2>&1 )
  grep -q "CLASS TABLE R0 SCREEN: DONE" $WS/auspac/probes/class_table_r0_screen.txt || { say "DEV ${L}: STOP -- the R0 class table did not finish (read ${OUT%.log}_ct.log)"; exit 1; }
  ( cd $WS && python3 auspac/aux/class_table_diff.py --record $LIVE/auspac/probes/class_table_report.txt ) | tee -a $OUT
  say "R0 panel: $(lap)"
  run_lr ""
  say "DEV ${L}: DONE ($(lap)) -- NOT SCOREABLE: no pilot, no recalibration, R0 only, no PF walls, no examples; log $OUT"
  exit 0
fi
# ---------------------------------------------------------------- PHASE 2: dev_panel (R0 + MCE), record cached, variant(s) against it
RT=${DEV_RT:-200}; MT=${DEV_MT:-100}; RG=${DEV_REGIMES:-R0,MCE}; CS=${DEV_CERTS:-all}
PANEL() {   # $1 = output csv. The panel runs in the workspace tree on whatever joint is there.
  ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$1 DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=$RG DEV_RT=$RT DEV_MT=$MT \
      DEV_CERTS=${DEV_CERTS:-} $M -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > ${1%.csv}.log 2>&1 )
  grep -q "DEV PANEL: DONE" ${1%.csv}.log
}
RCSV=$WS/devcache/record_${REC:0:12}_R${RT}_M${MT}_${RG//,/}_${CS//,/-}.csv
if [ ! -s $RCSV ]; then
  apply_edits "" record || exit 1
  PANEL $RCSV || { say "DEV ${L}: STOP -- the record's dev panel did not finish (read ${RCSV%.csv}.log)"; rm -f $RCSV; exit 1; }
  say "record dev panel computed and cached ($RG, R0 T=$RT, MCE T=$MT): $(lap)"
else
  say "record dev panel CACHED: $(basename $RCSV)"
fi
VARS=("${DEV_SET:-}"); [ -n "${DEV_SWEEP:-}" ] && VARS=("${(@s:;:)DEV_SWEEP}")
i=0
for V in "${VARS[@]}"; do
  i=$((i+1)); say "---- variant $i: ${V:-<DEV_PATCH only>}"
  apply_edits "$V" || { say "DEV ${L}: STOP -- the edit failed"; exit 1; }
  VCSV=${OUT%.log}_v$i.csv
  PANEL $VCSV || { say "DEV ${L}: variant $i -- the dev panel did not finish (read ${VCSV%.csv}.log)"; continue; }
  python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $VCSV | tee -a $OUT
  say "variant $i panel: $(lap)"
  run_lr "_v$i"
done
say "DEV ${L}: DONE ($(lap)) -- NOT SCOREABLE: no pilot, no recalibration, R0 (T=$RT) + MCE (T=$MT, no 2T ramp, no fallbacks), no HY, no PF walls, no examples; log $OUT"
