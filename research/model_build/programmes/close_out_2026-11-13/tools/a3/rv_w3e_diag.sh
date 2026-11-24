#!/bin/zsh
# rv_w3e_diag.sh -- BATCH RV, the light battery RVL1 converged and wall W3e FAILED on two hosts (AU_PQ_NM rho2 0.99961, AU_L_MKT rho1 1.00000). Which row?
# In the DEV WORKSPACE only (the live tree is read, never written but for evidence/a3/rv/): the rows are switched off one at a time by their own
# switches, the workspace pilot rewrites the joint, and the forward walls run alone (the row screen's leg: no recalibration, so the launch
# calibration is the live tree's -- a screen-grade read). It stops at the first variant on which W3e prints true.
#   V1  without row WK  (AUSPAC_WK=ported)
#   V2  without rows WK and PHT (AUSPAC_PHT=notrend as well)
#   V3  without rows WK, PHT and RK (AUSPAC_REBASE_RPK=0 as well; no pilot, the row is in the baseline)
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv
REC=$P/evidence/a3/tr2/TR2L1_pf_gates.txt
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
J=$WS/auspac/model/consumption_joint.mod
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
say "workspace synced from the live tree; joint $(git hash-object $J | cut -c1-12)"
walls() {   # $1 = variant label
    ( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/$1_pfg.log 2>&1 )
    cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/$1_pf_gates.txt
    say "$1 walls (run stamp $(grep -m1 'run stamp' $EV/$1_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/$1_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
    grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/$1_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $9, $11, $13, $NF}'
    grep -A2 "d(dlog AU_W)" $EV/$1_pf_gates.txt | head -1 | cut -c1-120
    say "$1 screen reader: $(python3 $LIVE/auspac/aux/screen_w3e_read.py $EV/$1_pf_gates.txt $REC 2>&1 | tail -1 | cut -c1-260)"
    grep -q "WALL W3e : true" $EV/$1_pf_gates.txt
}
pilot() {   # $1 = variant label
    caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/$1_pilot.log 2>&1
    say "$1 pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/$1_pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200) | joint $(git hash-object $J | cut -c1-12)"
    grep -q "PILOT: ABORTED" $EV/$1_pilot.log && { say "STOP: the pilot aborted"; exit 1; }
    diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) | grep '^>' | grep -v 'h_pac' | cut -c1-140
}
export AUSPAC_WK=ported
pilot RVW1; cp $J /private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/rv3_candidate_joint.mod
if walls RVW1; then say "V1 (without row WK): W3e true -- the failing row is WK"; say "RV W3E DIAG END"; exit 0; fi
export AUSPAC_PHT=notrend
pilot RVW2
if walls RVW2; then say "V2 (without rows WK and PHT): W3e true"; say "RV W3E DIAG END"; exit 0; fi
export AUSPAC_REBASE_RPK=0
if walls RVW3; then say "V3 (without rows WK, PHT and RK): W3e true"; else say "V3: W3e still false -- row NR, or the calibration"; fi
say "RV W3E DIAG END"
