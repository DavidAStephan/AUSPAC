#!/bin/zsh
# au2_ws_test.sh -- audit 2 (2026-11-15): the LANDING FORM of batch AU2 built in the dev workspace, not the live tree: fresh sync,
# tools/apply_AU2.py, the workspace pilot, the R0 + MCE panel against the cached record panel, the sector / input-output probes.
# One MATLAB at a time; each leg judged by its token. Rows may be restricted: AU2_ROWS=G1,G2,...
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/audit2
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
mkdir -p $WS/research/comparators/comparator_overlays_2026-09-29 $WS/devcache
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cp $LIVE/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $WS/research/comparators/comparator_overlays_2026-09-29/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $LIVE/research/$RD ] && { mkdir -p $WS/research/$(dirname $RD); rsync -a --delete --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $LIVE/research/$RD/ $WS/research/$RD/; }
done
python3 $P/tools/apply_AU2.py --root $WS ${AU2_ROWS:+--rows $AU2_ROWS} > $EV/ws_apply_AU2.txt 2>&1 || { say "STOP: apply failed"; tail -5 $EV/ws_apply_AU2.txt; exit 1; }
say "applied: $(grep -c -i 'applied\|edit' $EV/ws_apply_AU2.txt) lines"
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/ws_pilot_AU2.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/ws_pilot_AU2.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "PILOT GATE: ALL PASS" $EV/ws_pilot_AU2.log || { say "STOP: the workspace pilot did not pass"; exit 0; }
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $WS/auspac/model/consumption_joint.mod) > $EV/ws_joint_diff_AU2.txt; say "joint diff: $(grep -c '^[<>]' $EV/ws_joint_diff_AU2.txt) changed lines"
rm -f $EV/paths_R0_MCE_AU2_landing_form.txt
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$EV/AU2_landing_form_R0_MCE_panel.csv DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
    DEV_PATHS=$EV/paths_R0_MCE_AU2_landing_form.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/ws_panel_AU2.log 2>&1 )
say "panel: $(grep -c 'DEV PANEL: DONE' $EV/ws_panel_AU2.log) done"
python3 $WS/auspac/aux/dev_panel_diff.py $WS/devcache/record_634281e35e8f_R200_M100_R0MCE_all.csv $EV/AU2_landing_form_R0_MCE_panel.csv > $EV/AU2_landing_form_panel_diff.txt 2>&1; say "$(tail -1 $EV/AU2_landing_form_panel_diff.txt)"
caffeinate -dims zsh auspac/run_sector_probe.sh > $EV/ws_sector_probe_AU2.log 2>&1
say "$(python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-220)"; say "$(python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-220)"; say "$(python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-200)"
say "WS TEST END"
