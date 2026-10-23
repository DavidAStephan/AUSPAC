#!/bin/zsh
# sp_h2ar3_diag2.sh -- ROW SP.H2aR3 re-run (PREREG_SP_H2aR2.md Addendum B): S1 = B's history with the record's au_rkb_*, S2 = the record's history with
# B's au_rkb_*; each edit, recompile, export, pf_gates; a report is accepted only if newer than the switch.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/sp_h2ar3; LOG=$EV/diag2.log; : > $LOG; REC=$EV/record_joint.mod; B=$EV/b_joint.mod
say() { echo "$*" >> $LOG; }
gates() {
  touch $EV/.stamp_$1; sleep 1
  ( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('auspac/model'); dynare('consumption_joint','stochastic','nopreprocessoroutput','notime')" > $EV/compile_$1.log 2>&1 )
  ( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/export_$1.log 2>&1 ) || { say "[$1] EXPORT FAILED: $(grep -m1 -i 'error\|STALE' $EV/export_$1.log | cut -c1-120)"; return 1; }
  ( cd $C && env PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/pfg_$1.log 2>&1 )
  R=$C/auspac/gates/pf_gates_auspac_report.txt
  [ $R -nt $EV/.stamp_$1 ] || { say "[$1] VOID: the pf_gates report is not newer than the switch"; return 1; }
  cp $R $EV/pf_gates_$1.txt
  say "[$1] $(date '+%H:%M') blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod | cut -c1-12) | $(grep -h 'W3E-R WITNESS (v2' $R | cut -c60-150) | HH_COR $(grep -h 'witness AU_HH_COR' $R | grep -o 'v2 [0-9.e+-]*') | $(grep -h 'WALL W3e' $R | xargs)"
}
say "SP.H2aR3 diag2 START $(date '+%m-%d %H:%M:%S')"
# S1: B's history (rebuild B: apply, pilot, recalibration), then the record's au_rkb_*
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
python3 $P/apply_SP_H2aR2.py --root $C/auspac --ib-only >> $LOG 2>&1 || { say "STOP apply"; exit 1; }
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/pilot2.log 2>&1 ); grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || { say "STOP pilot"; exit 1; }
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal2.log 2>&1 )
cmp -s $C/auspac/model/consumption_joint.mod $B && say "B rebuilt identically ($(git -C $REPO hash-object $B | cut -c1-12))" || say "WARNING: B rebuilt differs from run 1's"
python3 $P/tools/sp_h2ar3_switch.py apply $REC $B $C/auspac/model/consumption_joint.mod rkb >> $LOG 2>&1
gates S1
# S2: the record's history (clone reset; its own pilot + recalibration), then B's au_rkb_*
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/pilot_rec.log 2>&1 ); grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || { say "STOP record pilot"; exit 1; }
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal_rec.log 2>&1 )
cmp -s $C/auspac/model/consumption_joint.mod $REC && say "record rebuilt identically" || say "WARNING: the record rebuilt differs"
python3 $P/tools/sp_h2ar3_switch.py apply $B $REC $C/auspac/model/consumption_joint.mod rkb >> $LOG 2>&1
gates S2
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
say "SP.H2aR3 diag2 END $(date '+%H:%M:%S') | clone back at $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod | cut -c1-12)"
