#!/bin/zsh
# sp_m6r_stage2.sh -- stage 2 of sp_m8_clone.sh run on its own after stage 1's screen stopped at Check MF and the M8 prose fix was applied in the clone:
# commit the clone (SPM8b), then apply M6 (the R307 reconciliation) on the launch-anchored stocks; pilot, C1, P1 (sp_m6_p1 + sp_m8_p1), ROW SCREEN SPM6R.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_m8/clone; LOG=$EV/clone_chain_stage2.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.M6R STAGE 2: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM8b >/dev/null 2>&1)
say "SP.M6R STAGE 2 START $(date '+%m-%d %H:%M:%S') | clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/m6r_base_joint.mod
python3 $P/apply_SP_M6.py --root $C/auspac >> $LOG 2>&1 || stop "apply M6R"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot_M6R.log 2>&1 )
grep -h "ROW SP.M6\|ROW SP.M8" $EV/clone_pilot_M6R.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot_M6R.log && { grep -A4 "PILOT: ABORTED" $EV/clone_pilot_M6R.log | head -6 >> $LOG; stop "PILOT (M6R): ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate (M6R)"
say "clone joint blob (M6R) $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/m6r_base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff_M6R.txt 2>&1; grep -h "added\|removed" $EV/c1_decl_diff_M6R.txt | head -4 >> $LOG
python3 $P/tools/sp_m6_p1.py $C/auspac/data/dbase_updated.mat $C >> $LOG 2>&1 || stop "P1 (M6R)"
python3 $P/tools/sp_m8_p1.py $C/auspac/data/dbase_updated.mat $C/auspac/model/consumption_joint.mod $C >> $LOG 2>&1 || stop "P1 (M6R, the M8 anchors)"
grep -h "au_ecm_pac_m \|au_m_pac_L1 " $C/auspac/blocks/imports_block_report.txt | head -2 | cut -c1-160 >> $LOG
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM6R >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone: SP.M6R"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM6R ) >> $LOG 2>&1
say "SP.M6R STAGE 2 END $(date '+%H:%M:%S')"
