#!/bin/zsh
# usage: run_ws.sh <label> [ENV=VAL ...]   Tier D on a PILOT-BUILT joint: sync live -> devws, the full pilot there, dev panel (R0+MCE) vs the cached record panel, R0 LR mini.
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; S=${0:A:h}; L=$1; shift
source $LIVE/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/; rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
mkdir -p $WS/research/comparators/comparator_overlays_2026-09-29; cp $LIVE/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $WS/research/comparators/comparator_overlays_2026-09-29/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $LIVE/research/$RD ] && { mkdir -p $WS/research/$(dirname $RD); rsync -a --delete --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $LIVE/research/$RD/ $WS/research/$RD/; }
done
( cd $WS && env "$@" caffeinate -dims $M -batch "run('auspac/run_pilot.m')" > $S/$L.pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $S/$L.pilot.log && { echo "PILOT: ABORTED"; grep -n "ABORTED\|rror" $S/$L.pilot.log | head -8 | cut -c1-300; exit 1; }
grep -h "PILOT GATE\|WALL 1" $WS/auspac/gates/pilot_gate_report.txt | head -4 | cut -c1-200
grep -h "REVIEW ROW" $S/$L.pilot.log | cut -c1-260
echo "joint $(git -C $LIVE hash-object $WS/auspac/model/consumption_joint.mod | cut -c1-12)"
REC=$(git -C $LIVE hash-object $LIVE/auspac/model/consumption_joint.mod); [ -n "${RECHASH:-}" ] && REC=$RECHASH; RCSV=$WS/devcache/record_${REC:0:12}_R200_M100_R0MCE_all.csv; VCSV=$S/$L.panel.csv
[ -s $RCSV ] || { echo "no cached record panel $RCSV"; exit 1; }
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$VCSV DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_PATHS=$S/$L.paths.txt caffeinate -dims $M -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $S/$L.panel.log 2>&1 )
grep -q "DEV PANEL: DONE" $S/$L.panel.log || { echo "panel did not finish"; grep -vE "WARNING|^$|^\[" $S/$L.panel.log | tail -15; exit 1; }
python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $VCSV > $S/$L.diff.txt; tail -1 $S/$L.diff.txt
( cd $WS && MINI_REGIMES=R0 MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm zsh auspac/run_mini.sh DEV_$L > $S/$L.lr.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $S/$L.lr.log | tail -1 | cut -c1-160; grep -hE "FAIL" $S/$L.lr.log | grep "Q(T)" | sort -u | cut -c1-160
