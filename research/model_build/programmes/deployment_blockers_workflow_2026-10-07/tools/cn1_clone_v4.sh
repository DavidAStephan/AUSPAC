#!/bin/zsh
# cn1_clone.sh -- ROW CN1 on a SCRATCH CLONE (db5_3_clone.sh's pattern; PREREG_CN1.md): clone -> apply_CN1.py -> pilot -> T0B (C-Q1 STOP,
# construction check, purpose and sides, all read by cn1_t0b in one session against the live record.
# Nothing in the main tree is written except evidence and the live tree's own Dynare compile artefacts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/cn1_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$DB/evidence/cn1/v4_RIC; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
echo "CN1 CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> $LOG
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/   # the WHOLE archive: pf_e2_e3 reads archive/pf/pf_e2_report.txt (register §1.-785, CN1C4)
rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/comparators/comparator_overlays_2026-09-29 $C/research/comparators/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"   # RI.B (§1.-790): class_table_probe.m:495 greps the register; without it the D2/D3 leg ABORTS
cp "$REPO/.gitignore" "$C/.gitignore"   # RI.B: hyb_monetary_irf C-H9 counts git-status lines outside the gitignored set
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)   # export_auspac_model_object asserts git rev-parse HEAD; echo "clone ready $(date '+%H:%M:%S')" >> $LOG
python3 $DB/apply_CN1.py --root $C/auspac >> $LOG 2>&1 || { echo "CN1 CLONE: STOP -- apply failed" >> $LOG; exit 1; }
echo "---- $(date '+%H:%M:%S') PILOT in the clone" >> $LOG
$M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { echo "PILOT: ABORTED (see clone_pilot.log)" >> $LOG; echo "CN1 CLONE: STOP $(date '+%H:%M:%S')" >> $LOG; exit 1; }
grep -h "PILOT GATE" $C/auspac/gates/pilot_gate_report.txt 2>/dev/null | head -2 >> $LOG
grep -h "apply_commodity_aud_income" $EV/clone_pilot.log | head -2 | cut -c1-200 >> $LOG
echo "clone joint blob: $(cd $C && git hash-object auspac/model/consumption_joint.mod) | X_AU_SREF lines: $(grep -c X_AU_SREF $C/auspac/model/consumption_joint.mod)" >> $LOG
echo "---- $(date '+%H:%M:%S') T0B (C-Q1, construction, purpose, sides)" >> $LOG
$M -batch "addpath('$DB/tools'); cn1_t0b('$REPO/auspac', '$C/auspac', '$EV/t0b_clone.txt', 'clone before recalibration, vs the live record')" > $EV/clone_t0b.log 2>&1
grep -h "C-Q1\|construction\|PURPOSE\|SIDE\|T0B: DONE" $EV/t0b_clone.txt >> $LOG 2>&1 || echo "T0B report missing (see clone_t0b.log)" >> $LOG
grep -q "C-Q1 verdict: PASS" $EV/t0b_clone.txt 2>/dev/null || { echo "CN1 CLONE: STOP at C-Q1 $(date '+%H:%M:%S')" >> $LOG; exit 0; }
echo "---- $(date '+%H:%M:%S') mini in the clone (v2: the LR probe before any live step)" >> $LOG
( cd $C && zsh auspac/run_mini.sh CN1C > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/clone_mini.log | grep "^   " | cut -c1-200 >> $LOG
echo "---- $(date '+%H:%M:%S') LANDING BATTERY IN THE CLONE (v3: W2/W3e and the NFA rows are battery-only) | swap: $(sysctl -n vm.swapusage)" >> $LOG
( cd $C && zsh auspac/run_step_fast.sh CN1C4 > $EV/clone_battery_CN1C4.log 2>&1 )
[ -f $C/auspac/ledger/CN1C4.done ] && grep -h "THREE-REGIME SCOREBOARD: \|D0: \|D5: \|2x-EDGE\|BATTERY KEY" $C/auspac/ledger/CN1C4.done | cut -c1-200 >> $LOG || echo "clone battery: no CN1C4.done" >> $LOG
[ -f $C/auspac/ledger/CN1C4.done ] && cp $C/auspac/ledger/CN1C4.done $EV/CN1C4.done
echo "CN1 CLONE END $(date '+%H:%M:%S') | clone blob $(cd $C && git hash-object auspac/model/consumption_joint.mod)" >> $LOG
