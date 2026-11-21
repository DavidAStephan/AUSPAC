#!/bin/zsh
# dw2_ws_test.sh -- ROW DW2 (R454 item 2; tools/a3/apply_DW2.py) in the DEV WORKSPACE, before anything is applied to the live tree.
#   0  the live tree copied to the workspace (run_dev.sh's rsync lines); the RECORD's R0 + MCE dev panel computed there if it is not cached
#   1  apply_DW2.py --root <workspace>; both edited files syntax-checked
#   2  the forward walls alone (W1, W2, W3e host by host, the witness under R452) on the workspace
#   3  the R0 + MCE dev panel against the record's (R0 must not move: the row is MCE only)
#   4  read 3 again (the cost push, R0 and MCE, both house-price loadings) and its decomposition
# A read, not a landing. Evidence: evidence/a3/dw2/.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/dw2; mkdir -p $EV $WS/devcache
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
cd $LIVE; source auspac/aux/auspac_env.sh
grep -q "AU_PIE_DW" $LIVE/auspac/model/build_joint_mce.m && { say "STOP: the live tree already carries the row"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12); say "DW2 WS TEST START | record joint $REC"
PANEL() { ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$1 DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0,MCE DEV_RT=200 DEV_MT=100 DEV_CERTS= \
    caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > ${1%.csv}.log 2>&1 ); grep -c "DEV PANEL: DONE" ${1%.csv}.log; }
RCSV=$WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv
if [ ! -s $RCSV ]; then say "record panel: $(PANEL $RCSV) done (computed)"; else say "record panel CACHED"; fi
cp $RCSV $EV/record_panel.csv
python3 $P/tools/a3/apply_DW2.py --root $WS || { say "STOP: the patch did not apply"; exit 1; }
( cd $WS/auspac/model && $AUSPAC_MATLAB -batch "for f = {'build_joint_mce.m','pf_solve_auspac.m'}, m = checkcode(f{1}, '-id'); m = m(contains({m.message}, 'arse') | contains({m.message}, 'nvalid syntax')); fprintf('CHECKCODE %s: %d syntax message(s)\n', f{1}, numel(m)); end" 2>&1 | grep CHECKCODE )
( cd $WS && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/pf_gates_workspace.txt
say "forward walls (run stamp $(grep -m1 'run stamp' $EV/pf_gates_workspace.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|W3E-R WITNESS|^PF GATES' $EV/pf_gates_workspace.txt | tr '\n' '|' | cut -c1-700)"
grep -c "AU_PIE_DW" $WS/auspac/model/consumption_joint_mce.mod | xargs -I{} echo "  AU_PIE_DW occurrences in the workspace MCE joint: {}"
say "W3e by host:"; grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/pf_gates_workspace.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
say "variant panel: $(PANEL $EV/dw2_panel.csv) done"
python3 $WS/auspac/aux/dev_panel_diff.py $RCSV $EV/dw2_panel.csv > $EV/dw2_panel_diff.txt 2>&1; say "$(tail -1 $EV/dw2_panel_diff.txt)"
export RD_CERTS=eps_pQ_nm RD_REGIMES=R0,MCE RD_RT=200 RD_MT=100 RD_ALLQ= RD_SETS="base;phr_old:au_alpha_ph_r=-0.1360440740202348"
export RD_VARS=AU_IH,AU_KH,AU_IH_O,AU_IH_TARGET,AU_IH_HAT,AU_DLN_PH,AU_PH_GAP,AU_PH_EQ,AU_HD_GAP,AU_I_GAP,AU_PI_GAP,AU_BS_PI_GAP,AU_PIE_DW,AU_Y_GAP,AU_YER,AU_ELS_L,AU_UC_TREND,AU_TAU_STAMP_GAP,pe_ih_o,pe_ih_hat,PE_MCE_AU_IH,AU_QM_GAP,AU_YHAT_NM,AU_YHAT_NMK_GAP,AU_YHAT_DW_GAP,AU_PIBAR,AU_HH_COR,AU_PQ_NM
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 RD_OUT=$EV/read3_cost_push.csv RD_IMPULSES=$LIVE/auspac/probes/class_table_report.txt caffeinate -ims $AUSPAC_MATLAB -batch \
    "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools/a3'); addpath('../probes'); a3_reads" > $EV/read3_cost_push.log 2>&1 )
say "read 3 on the row: $(grep -c 'A3 READS: DONE' $EV/read3_cost_push.log) done | $(grep -c 'REFUSED\|NOT-MAPPED' $EV/read3_cost_push.csv) refused"
python3 $P/tools/a3/a3_reads.py $EV 3 > $EV/READ3_ON_DW2.txt 2>&1; grep -E "^  --- |controls|dwelling investment, simulated|house-price level, simulated|real rate the law" $EV/READ3_ON_DW2.txt | cut -c1-200
say "DW2 WS TEST END (the workspace keeps the row; the live tree is untouched)"
