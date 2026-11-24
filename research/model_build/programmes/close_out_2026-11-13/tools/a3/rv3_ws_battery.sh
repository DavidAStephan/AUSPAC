#!/bin/zsh
# rv3_ws_battery.sh -- BATCH RV WITHOUT ROW WK (rows RK, PHT, NR) at BATTERY GRADE in the DEV WORKSPACE, the live tree untouched (it keeps the four
# rows of light battery RVL1 until the principal rules): workspace pilot (AUSPAC_WK=ported), the launch recalibration (run_unconditional.sh 200,
# Check RC), then the forward walls alone on the fresh calibration. The screen-grade read (stale calibration) printed W2 false on the price
# expectation state, 0.019 against 0.01; this run says whether that survives the recalibration. A read: no record, no pin, no .done moves.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv; L=RV3W
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
J=$WS/auspac/model/consumption_joint.mod; cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export AUSPAC_WK=ported
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${L}_pilot.log 2>&1
H=$(git hash-object $J | cut -c1-12)
say "$L pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/${L}_pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200) | joint $H"
[ "$H" = 5949306f3c01 ] || { say "STOP: the joint is not the three-row candidate 5949306f3c01"; exit 1; }
caffeinate -ims zsh $WS/auspac/run_unconditional.sh 200 > $EV/${L}_recal.log 2>&1
RC=$(cd $WS && python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1); say "$L ${RC:0:230}"
echo "$RC" | grep -q "CHECK RC: PASS" || { say "STOP: Check RC"; tail -5 $EV/${L}_recal.log | cut -c1-200; exit 1; }
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 )
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates.txt
say "$L walls (run stamp $(grep -m1 'run stamp' $EV/${L}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${L}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -c "STALE" $EV/${L}_pfg.log | sed 's/^/STALE lines in the wall log: /'
grep -E "^  PE_MCE_|consumption IRF: peak" $EV/${L}_pf_gates.txt | cut -c1-110
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep -E "W3E-R WITNESS \(|W3E-R WARN" $EV/${L}_pf_gates.txt | cut -c1-220
say "RV3 WS BATTERY END"
