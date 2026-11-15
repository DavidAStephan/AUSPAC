#!/bin/zsh
# a1_ws_test.sh <grid|final> [theta] -- batch A1 (2026-11-15): the LANDING FORM built in the dev workspace, not the live tree.
#   grid          fresh sync, tools/apply_A1.py (row A1 only), the workspace pilot, the joint diff against the live joint (a gap-form row must
#                 change only its own lines: no re-estimated coefficient), the R0 no-shock path against the live tree's, and row GA's control arm
#                 on the workspace form at four loadings (COMPARM_SET).
#   final <theta> fresh sync, apply_A1.py --ga <theta>, pilot, joint diff, row GA's control at the landed loading, the R0 + MCE panel against
#                 the cached record panel, the sector / input-output / current-account probes.
# One MATLAB at a time; each leg judged by its token.
set -u
MODE=${1:?grid|final}; TH=${2:-}
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a1; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12)
mkdir -p $WS/research/comparators/comparator_overlays_2026-09-29 $WS/devcache
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cp $LIVE/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $WS/research/comparators/comparator_overlays_2026-09-29/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $LIVE/research/$RD ] && { mkdir -p $WS/research/$(dirname $RD); rsync -a --delete --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $LIVE/research/$RD/ $WS/research/$RD/; }
done
if [ $MODE = final ]; then python3 $P/tools/apply_A1.py --root $WS --ga $TH > $EV/ws_apply_$MODE.txt 2>&1; else python3 $P/tools/apply_A1.py --root $WS > $EV/ws_apply_$MODE.txt 2>&1; fi
[ $? -eq 0 ] || { say "STOP: apply failed"; tail -5 $EV/ws_apply_$MODE.txt; exit 1; }
say "$(tail -1 $EV/ws_apply_$MODE.txt | cut -c1-200)"
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/ws_pilot_$MODE.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/ws_pilot_$MODE.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "PILOT GATE: ALL PASS" $EV/ws_pilot_$MODE.log || { say "STOP: the workspace pilot did not pass"; exit 0; }
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WS/auspac/model/consumption_joint.mod) > $EV/ws_joint_diff_$MODE.txt; say "joint diff: $(grep -c '^[<>]' $EV/ws_joint_diff_$MODE.txt) changed lines"
if [ $MODE = grid ]; then
  ( cd $LIVE/auspac/model && env AUSPAC_ROOT=$LIVE ND_OUT=$EV/noshock_live.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); noshock_dump" > $EV/noshock_live.log 2>&1 )
  ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS ND_OUT=$EV/noshock_ws.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); noshock_dump" > $EV/noshock_ws.log 2>&1 )
  say "no-shock path, live against workspace: $(python3 - <<PY
import re
a=[l.split() for l in open('$EV/noshock_live.txt')]; b=[l.split() for l in open('$EV/noshock_ws.txt')]
m=0; w=''
for x,y in zip(a,b):
    assert x[0]==y[0]
    for u,v in zip(x[1:],y[1:]):
        d=abs(float(u)-float(v))/max(1e-12,abs(float(u)))
        if d>m: m=d; w=x[0]
print('largest relative difference %.2e (%s) over %d variables' % (m,w,len(a)))
PY
)"
  mkdir -p $EV/gsus_grid
  for th in 1.2 1.0 0.9 0.8; do
    ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS COMPARM_ONLY=fisc_1pct_sustained_endo COMPARM_REGIMES=R0 COMPARM_OUTDIR=$EV/gsus_grid COMPARM_SUFFIX=th$th COMPARM_SET="au_ga_theta=$th" caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); comparator_arms_probe_x" > $EV/gsus_grid/run_th$th.log 2>&1 )
    say "control at $th: year-25 GDP $(python3 -c "
import csv
for r in csv.DictReader(open('$EV/gsus_grid/auspac_ddform_th$th.csv')):
    if r['h']=='99' and r['variable']=='gdp': print(r['value'])")"
  done
else
  mkdir -p $EV/gsus_final
  ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS COMPARM_ONLY=fisc_1pct_sustained_endo COMPARM_REGIMES=R0 COMPARM_OUTDIR=$EV/gsus_final COMPARM_SUFFIX=ws caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); comparator_arms_probe_x" > $EV/gsus_final/run.log 2>&1 )
  say "control on the final form: year-25 GDP $(python3 -c "
import csv
for r in csv.DictReader(open('$EV/gsus_final/auspac_ddform_ws.csv')):
    if r['h']=='99' and r['variable']=='gdp': print(r['value'])")"
  rm -f $EV/paths_R0_MCE_A1_landing_form.txt
  ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/A1_landing_form_R0_MCE_panel.csv DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
      DEV_PATHS=$EV/paths_R0_MCE_A1_landing_form.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/ws_panel.log 2>&1 )
  say "panel: $(grep -c 'DEV PANEL: DONE' $EV/ws_panel.log) done"
  python3 $WS/auspac/aux/dev_panel_diff.py $WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv $EV/A1_landing_form_R0_MCE_panel.csv > $EV/A1_landing_form_panel_diff.txt 2>&1; say "$(tail -1 $EV/A1_landing_form_panel_diff.txt)"
  caffeinate -dims zsh auspac/run_sector_probe.sh > $EV/ws_sector_probe.log 2>&1
  say "$(python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-220)"; say "$(python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-220)"; say "$(python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-200)"
fi
say "WS TEST END ($MODE)"
