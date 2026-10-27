#!/bin/zsh
# rv2a_bisect_d0.sh -- PROGRAMME RV batch A: attribute RV2AL1's D0 KILL (LR3/eps_pibar_au/R0/AU_W_G_GAP dev@T -0.0502, tol 0.05; record -0.0496)
# to RV2.2 or RV2.3 (overnight term 5: revert THAT row only). In the batch-A clone, one arm at a time: restore the other row's files to the
# record (clone HEAD = live HEAD for every row file, checked), pilot, recalibration + Check RC, R0 LR mini on eps_pibar_au alone. One MATLAB.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; C=${RV2A_CLONE:?}; EV=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27/evidence/rv2a
LOG=$EV/bisect_d0.log; : > $LOG; say() { echo "$*" | tee -a $LOG; }
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
R22=(auspac/blocks/financial.mod auspac/blocks/financial.m auspac/blocks/mining.mod auspac/blocks/mining.m)
R23=(auspac/blocks/supply.mod auspac/gates/pilot_gate.m)
cd $C; mkdir -p $EV/bisect_both; for f in $R22 $R23; do cp $f $EV/bisect_both/$(basename $f); done   # the batch as applied
arm() {   # $1 label, $2.. files to restore to the record
  local L=$1; shift; say "---- $(date '+%H:%M:%S') ARM $L | restore to record: $* | swap $(sysctl -n vm.swapusage | cut -c1-60)"
  for f in $R22 $R23; do cp $EV/bisect_both/$(basename $f) $f; done; git checkout HEAD -- "$@"
  $M -batch "run('auspac/run_pilot.m')" > $EV/bisect_${L}_pilot.log 2>&1
  grep -q "PILOT: ABORTED" $EV/bisect_${L}_pilot.log && { say "ARM $L: PILOT ABORTED"; return; }
  say "  joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | $(grep -h '^PILOT GATE' auspac/gates/pilot_gate_report.txt | head -1)"
  zsh auspac/run_unconditional.sh 200 > $EV/bisect_${L}_recal.log 2>&1
  say "  $(python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1 | cut -c1-170)"
  MINI_REGIMES=R0 MINI_ARMS=eps_pibar_au zsh auspac/run_mini.sh BIS_${L} > $EV/bisect_${L}_lr.log 2>&1
  say "  $(grep -h 'LR NEUTRALITY PROBE' $EV/bisect_${L}_lr.log | tail -1 | cut -c1-140)"
  grep -h "LRROW | LR3 | eps_pibar_au | R0 | AU_W_G_GAP\|LRROW | LR3 | eps_pibar_au | R0 | AU_IB " auspac/probes/lr_neutrality_report.txt | tee -a $LOG
}
say "RV2A D0 BISECT START $(date '+%m-%d %H:%M:%S') | clone $C"
arm RV23ONLY $R22
arm RV22ONLY $R23
for f in $R22 $R23; do cp $EV/bisect_both/$(basename $f) $f; done   # leave the clone as the batch
say "RV2A D0 BISECT END $(date '+%m-%d %H:%M:%S')"
