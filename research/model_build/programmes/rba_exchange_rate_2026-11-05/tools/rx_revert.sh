#!/bin/zsh
# rx_revert.sh -- RX1 NOT LANDED (RXL1 D3 kill, register §1.-1132): the tracked tree is restored from HEAD (git checkout); this rebuilds the GITIGNORED
# state (dbase_updated.mat, the compiled joint, the rebase calibration) at the record: pilot, export, recalibration + Check RC; then the joint blob, a
# tracked-diff check, and the guard sweep. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/rba_exchange_rate_2026-11-05
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; EV=$P/evidence/rx1_revert; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "RX REVERT: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
say "RX REVERT START $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
$M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "pilot joint blob $(git hash-object auspac/model/consumption_joint.mod)"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
say "tracked files differing from HEAD after the rebuild:"; git status --short -- auspac documentation >> $LOG
say "RX REVERT: DONE $(date '+%H:%M:%S')"
