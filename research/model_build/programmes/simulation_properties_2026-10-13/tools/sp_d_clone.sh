#!/bin/zsh
# sp_d_clone.sh -- BATCH SP.D (R349; PREREG_SP_D.md) on the scratch clone synced to the live HEAD, R349's lean chain: NO control pilot (the control is the
# record's launch path, measured on the identical model by the SP.H5F-b clone: evidence/sp_h5fb2/clone/launch_row.log; the live blob and YUP equal it);
# apply the six rows (N8, N4, N5, N6, N7a, N3; DN5/DN6/DN7a with --data); ONE pilot; C1; Check H; ONE recalibration + Check RC; the launch path;
# clone commit; the ROW SCREEN with SCREEN_SKIP_PILOT=1 SCREEN_SKIP_RECAL=1. One MATLAB at a time; tokens, not exit codes. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/sp_d/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "SP.D CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
yup() { grep -h -E '^(YUP_REF|NADD_REF|MUP_REF)=' $C/auspac/parity/rebase_calibration.txt | tr '\n' ' '; }
say "SP.D CLONE START $(date '+%m-%d %H:%M:%S') | live HEAD $(git -C $REPO log --oneline -1 | cut -c1-12) | live blob $(git -C $REPO hash-object $REPO/auspac/model/consumption_joint.mod | cut -c1-12)"
say "CONTROL (the record's launch path, SP.H5F-b clone row = live): $P/evidence/sp_h5fb2/clone/launch_row.log"
grep -h "^LAUNCH\|^LC " $P/evidence/sp_h5fb2/clone/launch_row.log | cut -c1-200 | sed 's/^/CONTROL /' >> $LOG
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac data >/dev/null 2>&1
git -C $C fetch -q $REPO HEAD && git -C $C reset -q --hard FETCH_HEAD || stop "sync fetch"
( cd $REPO && git ls-files --others --ignored --exclude-standard data | while read f; do [ -f "$C/$f" ] || { mkdir -p "$C/$(dirname "$f")"; cp -p "$f" "$C/$f"; }; done )
cp $C/auspac/model/consumption_joint.mod $EV/base_joint.mod
for r in DN8 DN4 DN5 DN6 DN7a DN3; do
  a=""; case $r in DN5|DN6|DN7a) a="--data";; esac
  python3 $P/apply_SP_$r.py --root $C/auspac $a >> $LOG 2>&1 || stop "apply $r"
done
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.DN\|ROW SP.H5F-b\|ROW SP.H2b2: mining" $EV/clone_pilot.log | sort -u | cut -c1-230 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B3 -A10 "PILOT: ABORTED" $EV/clone_pilot.log | head -16 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1; grep -h "^C1 " $EV/c1_decl_diff.txt | head -5 >> $LOG
grep -q "^C1 var .*added \['AU_PI_AU_RENT'\] | removed \[\]" $EV/c1_decl_diff.txt || stop "C1 var: not exactly +AU_PI_AU_RENT"
grep -E "^C1 varexo " $EV/c1_decl_diff.txt | grep -q "res_AU_DLN_KM" && grep -E "^C1 varexo " $EV/c1_decl_diff.txt | grep -q "res_AU_PI_AU_RENT" && grep -E "^C1 varexo " $EV/c1_decl_diff.txt | grep -q "removed \[\]" || stop "C1 varexo: not exactly +res_AU_DLN_KM +res_AU_PI_AU_RENT"
grep -q "^C1 parameters .*added \[\] | removed \[\]" $EV/c1_decl_diff.txt || stop "C1 parameters changed"
diff <(grep -E "^ *[a-z_0-9]+ *= *[-+0-9.eE]+ *;" $EV/base_joint.mod) <(grep -E "^ *[a-z_0-9]+ *= *[-+0-9.eE]+ *;" $C/auspac/model/consumption_joint.mod) | grep "^[<>]" | head -30 | sed 's/^/PARAM /' >> $LOG
( cd $C && python3 auspac/aux/check_identity_histories.py ) 2>&1 | tail -1 >> $LOG
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) 2>&1 | tail -1 >> $LOG
( cd $C && python3 auspac/aux/check_rebase_calibration.py > /dev/null 2>&1 ) || stop "Check RC not PASS"
say "ROW calibration: $(yup)"; say "---- ROW launch path"
( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('$C/auspac/model'); addpath('$P/tools/launchdiag'); launch_comp" > $EV/launch_row.log 2>&1 ); grep -h "^LAUNCH\|^LC " $EV/launch_row.log | cut -c1-200 >> $LOG
(cd $C && git add -A auspac data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPD >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284, R349 lean) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_SKIP_RECAL=1 SCREEN_RECORD_CT=$REPO/auspac/probes/class_table_report.txt zsh auspac/run_screen.sh SPD ) >> $LOG 2>&1
say "SP.D CLONE END $(date '+%H:%M:%S')"
