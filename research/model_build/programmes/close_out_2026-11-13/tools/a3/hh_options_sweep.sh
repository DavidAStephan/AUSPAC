#!/bin/zsh
# hh_options_sweep.sh -- the household framework review's OPTIONS SWEEP (the principal, 2026-11-19: "why dont you test a bunch of different
# consumption options?"). Tier D, R0 + MCE dev panel, each variant against the record's panel; nothing in the live tree is written but evidence.
#   TR0      the transfers leg of the host at zero (the data reject the imposed +0.031)
#   SR       the three short-run legs at their model-frame estimates (output gap 0.18, labour income 0.10, transfers 0)
#   R20      the direct real-rate term at 0.20 % of consumption per point (the Australian cash-flow estimate plus MARTIN's substitution effect)
#   R05      the direct real-rate term at 0.05 % per point (MARTIN's imposed value)
#   W        the wealth loading at 0.232 (a house-price elasticity of 0.16, the RBA's state-panel estimate)
#   null     the dev patch tools/a3/hh_dev_patch_np.py alone with HH_NP=1 (a control: must read 0 moves)
#   NP       the patch with HH_NP=0: non-property income in the target (property income and the dwelling surplus out; saving keeps them)
#   NPW      NP + W
#   DES      the proposed design on the present structure: NP + W + R20 + TR0
#   DESSR    DES with the short-run legs at their estimates
# run_dev.sh applies DEV_SET before DEV_PATCH, so the patch's switches come from HH_NP and the sweep is three calls.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/hh/options; mkdir -p $EV
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
R20="au_c_tw_i=-0.008,au_c_tw_pi=0.008,au_c_tw_i_live=-0.008,au_c_tw_pi_live=0.008"; R05="au_c_tw_i=-0.002,au_c_tw_pi=0.002,au_c_tw_i_live=-0.002,au_c_tw_pi_live=0.002"
W="au_c_w=0.232"; TR0="au_c_trwb=0"; SR="b3_c=0.18,alpha_c_wb=0.10,au_c_trwb=0"; SAME="au_c_w=0.1"
cd $LIVE; ARGS=()
RUN() {   # $1 = label, $2 = names (space list), $3 = the sweep; the patch and HH_NP come from the environment of the call
  DEV_MCE=1 DEV_SKIP_LR=1 DEV_SWEEP="$3" zsh auspac/run_dev.sh $1 > $EV/$1.log 2>&1
  local LOG=$(ls -t $WS/auspac/ledger/logs/DEV_$1_*.log | grep -v '_v[0-9]*\.log\|_ct\.log' | head -1); cp $LOG $EV/$1_dev.log
  local i=0; for n in ${=2}; do i=$((i+1)); f=${LOG%.log}_v$i.csv; [ -s $f ] && { cp $f $EV/$n.csv; ARGS+=("$n=$EV/$n.csv"); }; done
  grep -E "^---- variant|DEV PANEL DIFF|STOP|did not finish|DONE" $EV/$1_dev.log | cut -c1-200
}
RUN HHOPTA "TR0 SR R20 R05 W" "$TR0;$SR;$R20;$R05;$W"
export DEV_PATCH=$P/tools/a3/hh_dev_patch_np.py
HH_NP=1 RUN HHOPTB "null" "$SAME"
HH_NP=0 RUN HHOPTC "NP NPW DES DESSR" "$SAME;$W;$W,$R20,$TR0;$W,$R20,$SR"
REC=$(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12); cp $WS/devcache/record_${REC}_R200_M100_R0MCE_all.csv $EV/record_panel.csv
python3 $P/tools/a3/hh_options_table.py $EV/record_panel.csv $ARGS > $EV/OPTIONS_TABLE.txt 2>&1
cat $EV/OPTIONS_TABLE.txt
