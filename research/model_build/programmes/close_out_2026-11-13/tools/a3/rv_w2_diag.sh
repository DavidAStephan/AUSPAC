#!/bin/zsh
# rv_w2_diag.sh -- BATCH RV without row WK passed W3e and FAILED W2 on the price expectation state (late/peak 0.019, wall 0.01; record 0.0095) at a
# screen-grade read. The R0 tail read (rv_w2_r0_diag.sh) names no single row. Forward read in the DEV WORKSPACE (the live tree is not written):
# rows RK and NR alone (AUSPAC_WK=ported, AUSPAC_PHT=notrend; workspace pilot, the forward walls alone). No sync: the workspace is as rv_w3e_diag.sh left it.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv; L=RVW2
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
J=$WS/auspac/model/consumption_joint.mod; cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export AUSPAC_WK=ported AUSPAC_PHT=notrend
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${L}_pilot.log 2>&1
say "$L pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/${L}_pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200) | joint $(git hash-object $J | cut -c1-12)"
grep -q "PILOT: ABORTED" $EV/${L}_pilot.log && { say "STOP: the pilot aborted"; exit 1; }
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) | grep '^>' | grep -v 'h_pac' | cut -c1-140
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 )
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates.txt
say "$L walls (run stamp $(grep -m1 'run stamp' $EV/${L}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${L}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "^  PE_MCE_|consumption IRF: peak" $EV/${L}_pf_gates.txt | cut -c1-110
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
say "RV W2 DIAG END"
