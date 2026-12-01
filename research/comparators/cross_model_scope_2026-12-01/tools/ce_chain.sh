#!/bin/zsh
# ce_chain.sh -- design reads for issues C and E (register 1.-1233; the principal 2026-12-01: "implement the decisions as you recommend"). Tier D and a
# no-shock read in the dev workspace. Reads only: nothing lands, the live tree is not edited.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; X=$REPO/research/comparators/cross_model_scope_2026-12-01; EV=$X/evidence; WS=/Users/davidstephan/AUSPAC_devws
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
say "CE START | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | $(pmset -g batt | head -1)"
$AUSPAC_MATLAB -batch "m = checkcode('$X/tools/e1_host_read.m'); disp(numel(m)); for k=1:numel(m), disp(m(k).message); end" 2>&1 | tail -8
# ---- C: the dwelling companion reads expected inflation (R0 + MCE, long-run rows read)
rm -f $EV/C1_paths.txt
DEV_PATCH=$X/patches/C1_ih_hat_expected_inflation.py DEV_MCE=1 DEV_PATHS=$EV/C1_paths.txt caffeinate -ims zsh auspac/run_dev.sh XC1 > $EV/C1_dev.out 2>&1
say "C1: $(grep 'DEV PANEL DIFF:' $EV/C1_dev.out | tail -1) | $(grep 'LR NEUTRALITY' $EV/C1_dev.out | tail -1 | cut -c1-140)"
# ---- E: the no-shock path with and without constant references on pe_ibhat's two level reads (the dev workspace's joint)
cp auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod
( cd $WS/auspac/model && caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$X/tools'); e1_host_read" 2>&1 | grep "^E1" > $EV/E1_base.txt )
python3 $X/patches/E1_pe_ibhat_reference_design.py $WS/auspac/model/consumption_joint.mod 0.0855465 -0.0185601
( cd $WS/auspac/model && caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$X/tools'); e1_host_read" 2>&1 | grep "^E1" > $EV/E1_ref.txt )
cp auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod
say "E1 base: $(grep -c '' $EV/E1_base.txt) lines; ref: $(grep -c '' $EV/E1_ref.txt) lines"
say "CE END"
