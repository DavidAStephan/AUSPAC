#!/bin/zsh
# tr_full_chain.sh <TAG> <PILOT_LOG> -- programme CO, batch TR (2026-11-16). The full landing battery on a FRESH launch calibration.
# run_step_fast.sh does not recalibrate (run_light.sh does, leg L3): battery TGF1 was launched straight after the batch was applied, its
# pilot rebuilt the joint, and every later leg printed the calibration as STALE (the defect of COF1, LOG.md stage F). This chain:
#   (1) recalibrates on the live joint (auspac/run_unconditional.sh 200) and requires Check RC PASS;
#   (2) runs run_step_fast.sh <TAG>, reusing the pilot log of the battery that built this joint (R417; the joint blob must match);
#   (3) counts the STALE lines in the new battery's logs (must be 0).
# One MATLAB at a time; judge each leg by its token, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13
TAG=$1; PLOG=$2
cd $REPO; source auspac/aux/auspac_env.sh
pgrep -f MATLAB_R2026a > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
echo "CHAIN START $(date '+%m-%d %H:%M:%S') | $(pmset -g batt | tail -1 | cut -c1-80)"
BLOB=$(git hash-object auspac/model/consumption_joint.mod)
caffeinate -dims zsh auspac/run_unconditional.sh 200 > $P/evidence/${TAG}_recal.log 2>&1
RC=$(python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1); echo "[$(date '+%H:%M:%S')] recalibration: ${RC:0:200}"
case "$RC" in *PASS*) ;; *) echo "STOP: Check RC is not PASS; battery not run"; exit 1 ;; esac
grep -n "YUP\|NADD" auspac/parity/rebase_calibration.txt | cut -c1-160
[ "$(git hash-object auspac/model/consumption_joint.mod)" = "$BLOB" ] || { echo "STOP: the recalibration changed the joint"; exit 1; }
PILOT_REUSE_LOG=$PLOG PILOT_REUSE_BLOB=$BLOB caffeinate -dims zsh auspac/run_step_fast.sh $TAG
echo "[$(date '+%H:%M:%S')] battery $TAG ended | $(pmset -g batt | tail -1 | cut -c1-80)"
echo "STALE lines in the battery's logs (must be 0): $(cat auspac/ledger/logs/${TAG}_pf.log auspac/ledger/logs/${TAG}_classtab.log auspac/ledger/logs/${TAG}_lr.log auspac/ledger/logs/${TAG}_coherence.log auspac/ledger/logs/${TAG}_sens.log 2>/dev/null | grep -c 'STALE')"
grep -n "THREE-REGIME SCOREBOARD:\|D0 long-run\|D1 solves\|D2' plaus\|D3 class\|D5 walls\|NEW FAILURE\|GUARD SWEEP:" auspac/ledger/$TAG.done | cut -c1-230
echo "CHAIN END $(date '+%m-%d %H:%M:%S')"
