#!/bin/zsh
# sp_h2ar5_clone.sh -- ROW SP.H2aR5 (PREREG_SP_H2aR5.md; R327) on the clone reset to the NEW record: apply (imports overlay), pilot (from its LOG), C1,
# the parameter diff, Check H, a clone commit, the ROW SCREEN.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h2ar5/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "SP.H2aR5 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.H2aR5 CLONE START $(date '+%m-%d %H:%M:%S') | clone $(git -C $C log --oneline -1) | blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
[ "$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)" = "$(git -C $REPO hash-object $REPO/auspac/model/consumption_joint.mod)" ] || stop "the clone is not at the live record"
cp $C/auspac/model/consumption_joint.mod $EV/base_joint.mod
python3 $P/apply_SP_H2a.py --root $C/auspac --overlay-only --families M >> $LOG 2>&1 || stop "apply"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.H2a\|au_ecm_pac_m  \|au_m_pac_L1  " $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -A6 "PILOT: ABORTED" $EV/clone_pilot.log | head -8 >> $LOG; stop "PILOT: ABORTED"; }
grep -q "PILOT GATE: ALL PASS" $EV/clone_pilot.log || stop "the pilot log carries no ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -q "added \[[^]]\+\]\|removed \[[^]]\+\]" $EV/c1_decl_diff.txt && { cat $EV/c1_decl_diff.txt >> $LOG; stop "C1"; }; say "C1: PASS"
python3 $P/tools/sp_h2ar3_switch.py diff $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/p1_param_diff.txt 2>&1; cat $EV/p1_param_diff.txt >> $LOG
( cd $C && python3 auspac/aux/check_identity_histories.py ) 2>&1 | tail -1 >> $LOG
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH2AR5 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$REPO/auspac/probes/class_table_report.txt zsh auspac/run_screen.sh SPH2AR5 ) >> $LOG 2>&1
say "SP.H2aR5 CLONE END $(date '+%H:%M:%S')"
