#!/bin/zsh
# sp_dy1a_clone.sh -- ROW SP.DY1a (PREREG_SP_DY1a.md; R335) on the scratch clone: SYNC the clone to the live HEAD (record dd9b5b93 + SP.FE1), pilot,
# recalibration, require the live blob; the CONTROL read (sp_dy1a_read on the synced clone); apply; pilot (from its LOG); C1; the parameter diff;
# Check H; a clone commit; the ROW SCREEN; the row read. One MATLAB at a time. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_dy1a/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "SP.DY1a CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.DY1a CLONE START $(date '+%m-%d %H:%M:%S') | live HEAD $(git -C $REPO log --oneline -1 | cut -c1-12)"
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
git -C $C fetch -q $REPO HEAD && git -C $C reset -q --hard FETCH_HEAD || stop "sync fetch"
say "clone at $(git -C $C log --oneline -1 | cut -c1-12)"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/sync_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/sync_pilot.log && stop "sync pilot aborted"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/sync_recal.log 2>&1 )
B=$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod); L=$(git -C $REPO hash-object $REPO/auspac/model/consumption_joint.mod)
say "synced clone blob $B | live $L"; [ "$B" = "$L" ] || stop "the synced clone is not at the live record"
git -C $C diff --quiet -- auspac/model/consumption_joint.mod || say "note: the sync pilot left tracked generated files changed: $(git -C $C diff --name-only | wc -l | tr -d ' ') files"
cp $C/auspac/model/consumption_joint.mod $EV/base_joint.mod
$M -batch "addpath('$P/tools'); sp_dy1a_read('$EV/read_control.txt', '$C/auspac')" > $EV/read_control.log 2>&1
grep -q "SP_DY1a READ: DONE" $EV/read_control.txt || stop "control read"; grep "^eps_\|^W-\|^SP_DY1a WALLS" $EV/read_control.txt >> $LOG
python3 $P/apply_SP_DY1a.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.DY1a" $EV/clone_pilot.log | sort -u | cut -c1-240 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -A6 "PILOT: ABORTED" $EV/clone_pilot.log | head -8 >> $LOG; stop "PILOT: ABORTED"; }
grep -q "PILOT GATE: ALL PASS" $EV/clone_pilot.log || stop "the pilot log carries no ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -q "added \[[^]]\+\]\|removed \[[^]]\+\]" $EV/c1_decl_diff.txt && { cat $EV/c1_decl_diff.txt >> $LOG; stop "C1"; }; say "C1: PASS"
python3 $P/tools/sp_h2ar3_switch.py diff $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/p1_param_diff.txt 2>&1; tail -40 $EV/p1_param_diff.txt >> $LOG
( cd $C && python3 auspac/aux/check_identity_histories.py ) 2>&1 | tail -1 >> $LOG
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) 2>&1 | tail -2 >> $LOG
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPDY1A >/dev/null 2>&1)
$M -batch "addpath('$P/tools'); sp_dy1a_read('$EV/read_row.txt', '$C/auspac')" > $EV/read_row.log 2>&1
grep -q "SP_DY1a READ: DONE" $EV/read_row.txt || stop "row read"; grep "^eps_\|^W-\|^SP_DY1a WALLS" $EV/read_row.txt >> $LOG
grep -q "SP_DY1a WALLS: PASS" $EV/read_row.txt || stop "ROW WALL KILL"
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$REPO/auspac/probes/class_table_report.txt zsh auspac/run_screen.sh SPDY1A ) >> $LOG 2>&1
say "SP.DY1a CLONE END $(date '+%H:%M:%S')"
