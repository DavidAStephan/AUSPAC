#!/bin/zsh
# sp_c1_v2_chain.sh -- ROW SP.C1 v2 in the development clone (PREREG_SP_C1.md §5): reset the clone's auspac/ to the record, apply v2, pilot,
# T0 (before recalibration), recalibration + Check RC, T0 again (after recalibration). Judge by tokens. One MATLAB at a time.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spc1/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_c/v2; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
say "SP.C1 v2 START $(date '+%H:%M:%S')"
(cd $C && git checkout -q -- auspac) && python3 $P/apply_SP_C1.py --root $C/auspac > $EV/apply.log 2>&1 || { say "STOP: apply"; exit 1; }
say "---- $(date '+%H:%M:%S') pilot"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/pilot.log && { say "PILOT: ABORTED"; grep -A8 "PILOT: ABORTED" $EV/pilot.log | head -10 >> $LOG; exit 1; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -1 >> $LOG; say "gate report $(date -r $C/auspac/gates/pilot_gate_report.txt '+%H:%M')"
grep -h "ROW SP.C1" $EV/pilot.log | cut -c1-260 >> $LOG
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
say "---- $(date '+%H:%M:%S') T0 before recalibration"
( cd $P/tools && $M -batch "sp_c1_t0('$REPO/auspac', '$C/auspac', '$EV/t0_pre_recal.txt')" > $EV/t0_pre.log 2>&1 )
grep -h "C1 construction\|P1 (a)\|P1 VERDICT\|u peak\|^=== eps\|SP_C1 T0: DONE" $EV/t0_pre_recal.txt | cut -c1-200 >> $LOG 2>&1 || say "T0 missing"
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') T0 after recalibration"
( cd $P/tools && $M -batch "sp_c1_t0('$REPO/auspac', '$C/auspac', '$EV/t0_post_recal.txt')" > $EV/t0_post.log 2>&1 )
grep -h "P1 VERDICT\|SP_C1 T0: DONE" $EV/t0_post_recal.txt >> $LOG 2>&1; sed -n '/S1 C-Q1/,/DONE/p' $EV/t0_post_recal.txt >> $LOG 2>&1
say "SP.C1 v2 END $(date '+%H:%M:%S')"
