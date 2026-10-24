#!/bin/zsh
# sp_h2ar4_clone.sh -- ROW SP.H2aR4 (PREREG_SP_H2aR4.md; R326) on the record clone: apply, pilot (judged from its LOG), C1 (no change), P1 (the
# au_rkb_* equal the record's; the full parameter diff), Check H, a clone commit, then the ROW SCREEN.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h2ar4/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "SP.H2aR4 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
say "SP.H2aR4 CLONE START $(date '+%m-%d %H:%M:%S') | clone $(git -C $C log --oneline -1) | blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/base_joint.mod
python3 $P/apply_SP_H2aR4.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.H2a" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -A6 "PILOT: ABORTED" $EV/clone_pilot.log | head -8 >> $LOG; stop "PILOT: ABORTED"; }
grep -q "PILOT GATE: ALL PASS" $EV/clone_pilot.log || stop "the pilot log carries no ALL PASS"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -q "added \[[^]]\+\]\|removed \[[^]]\+\]" $EV/c1_decl_diff.txt && { cat $EV/c1_decl_diff.txt >> $LOG; stop "C1: a declaration changed"; }; say "C1: PASS (no declaration change)"
python3 $P/tools/sp_h2ar3_switch.py diff $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/p1_param_diff.txt 2>&1; cat $EV/p1_param_diff.txt >> $LOG
grep -q "^rkb: 0 differ" $EV/p1_param_diff.txt && say "P1: au_rkb_* equal the record's" || stop "P1: au_rkb_* differ from the record"
( cd $C && python3 auspac/aux/check_identity_histories.py ) 2>&1 | tail -1 >> $LOG
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH2AR4 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$REPO/auspac/probes/class_table_report.txt zsh auspac/run_screen.sh SPH2AR4 ) >> $LOG 2>&1
say "SP.H2aR4 CLONE END $(date '+%H:%M:%S')"
