#!/bin/zsh
# sp_ld5a_clone.sh -- ROW SP.LD5a (PREREG_SP_LD5a.md; R346) on the scratch clone: sync to the live HEAD, pilot, recalibration, the CONTROL launch path
# and YUP; apply; pilot (log); C1; parameter diff; Check H; recalibration; the ROW launch path and YUP; clone commit; the ROW SCREEN. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/sp_ld5a/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "SP.LD5a CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
yup() { grep -h -E '^(YUP_REF|NADD_REF|MUP_REF)=' $C/auspac/parity/rebase_calibration.txt | tr '\n' ' '; }
lc() { ( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('$C/auspac/model'); addpath('$P/tools/launchdiag'); launch_comp" > $EV/launch_$1.log 2>&1 ); grep -h "^LAUNCH\|^LC " $EV/launch_$1.log | cut -c1-200 >> $LOG; }
gp() { $M -batch "addpath('$P/tools'); sp_ld3_gaps('$EV/gaps_$1.txt', '$C/auspac')" > $EV/gaps_$1.log 2>&1; grep -h -v "^law\|^launch\|^SP_LD3" $EV/gaps_$1.txt | cut -c1-200 >> $LOG; }
fx() { $M -batch "addpath('$P/tools'); sp_ld4_fx('$EV/fx_$1.txt', '$C/auspac')" > $EV/fx_$1.log 2>&1; grep -h "^dAU_E_L\|^AU_S_GAP\|^  persistence" $EV/fx_$1.txt | cut -c1-120 >> $LOG; }
say "SP.LD5a CLONE START $(date '+%m-%d %H:%M:%S') | live HEAD $(git -C $REPO log --oneline -1 | cut -c1-12)"
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
git -C $C fetch -q $REPO HEAD && git -C $C reset -q --hard FETCH_HEAD || stop "sync fetch"
( cd $REPO && git ls-files --others --ignored --exclude-standard data | while read f; do [ -f "$C/$f" ] || { mkdir -p "$C/$(dirname "$f")"; cp -p "$f" "$C/$f"; }; done )   # the ignored data files the clone must carry (lost once, 10-26)
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/sync_pilot.log 2>&1 ); grep -q "PILOT: ABORTED" $EV/sync_pilot.log && stop "sync pilot aborted"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/sync_recal.log 2>&1 )
B=$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod); L=$(git -C $REPO hash-object $REPO/auspac/model/consumption_joint.mod)
say "synced clone blob $B | live $L"; [ "$B" = "$L" ] || stop "the synced clone is not at the live record"
say "CONTROL calibration: $(yup)"; say "---- CONTROL launch path"; lc control; gp control; fx control
cp $C/auspac/model/consumption_joint.mod $EV/base_joint.mod
python3 $P/apply_SP_LD5a.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod) (a baseline-only row: unchanged)"
cmp -s $EV/base_joint.mod $C/auspac/model/consumption_joint.mod && say "C1: PASS (joint .mod unchanged)" || stop "C1: the joint .mod changed"
( cd $C && python3 auspac/aux/check_identity_histories.py ) 2>&1 | tail -1 >> $LOG
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) 2>&1 | tail -1 >> $LOG
say "ROW calibration: $(yup)"; say "---- ROW launch path"; lc row; gp row; fx row
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPLD5A >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$REPO/auspac/probes/class_table_report.txt zsh auspac/run_screen.sh SPLD5A ) >> $LOG 2>&1
say "SP.LD5a CLONE END $(date '+%H:%M:%S')"
