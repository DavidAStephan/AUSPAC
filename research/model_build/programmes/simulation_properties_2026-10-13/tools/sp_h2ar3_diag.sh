#!/bin/zsh
# sp_h2ar3_diag.sh -- ROW SP.H2aR3 (PREREG_SP_H2aR2.md Addendum A; R324): on the record clone, variant B (IB only) rebuilt (apply, pilot,
# recalibration), then C0 (export + pf_gates alone on B) and four parameter switches (all / rkb / hpac / rest), each export + pf_gates alone.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h2ar3; mkdir -p $EV; LOG=$EV/diag.log; : > $LOG
say() { echo "$*" >> $LOG; }
gates() {   # $1 = label
  ( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/export_$1.log 2>&1 && env PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/pfg_$1.log 2>&1 )
  cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/pf_gates_$1.txt
  say "[$1] $(date '+%H:%M') $(grep -h 'W3E-R WITNESS (v2' $C/auspac/gates/pf_gates_auspac_report.txt | cut -c1-150) | $(grep -h 'witness AU_HH_COR' $C/auspac/gates/pf_gates_auspac_report.txt | grep -o 'v2 [0-9.e+-]*') | $(grep -h 'WALL W3e' $C/auspac/gates/pf_gates_auspac_report.txt | xargs)"
}
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
say "SP.H2aR3 START $(date '+%m-%d %H:%M:%S') | clone $(git -C $C log --oneline -1) | blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
REC=$EV/record_joint.mod; cp $C/auspac/model/consumption_joint.mod $REC
python3 $P/apply_SP_H2aR2.py --root $C/auspac --ib-only >> $LOG 2>&1 || { say "STOP apply"; exit 1; }
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || { say "STOP pilot"; exit 1; }
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1 | cut -c1-160 ) >> $LOG
B=$EV/b_joint.mod; cp $C/auspac/model/consumption_joint.mod $B
python3 $P/tools/sp_h2ar3_switch.py diff $REC $B > $EV/param_diff.txt 2>&1; head -3 $EV/param_diff.txt >> $LOG; grep -c "^   " $EV/param_diff.txt | xargs echo "differing parameters listed:" >> $LOG
gates C0
for g in all rkb hpac rest; do
  python3 $P/tools/sp_h2ar3_switch.py apply $REC $B $C/auspac/model/consumption_joint.mod $g >> $LOG 2>&1
  gates S-$g
done
cp $B $C/auspac/model/consumption_joint.mod
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
say "SP.H2aR3 END $(date '+%H:%M:%S') | clone back at $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod | cut -c1-12)"
