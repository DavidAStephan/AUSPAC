#!/bin/zsh
# sp_h2ar3_diag3.sh -- ROW SP.H2aR3, Addendum C (R325): S3 (trend zero at the launch) and S4 (no trend), each with its own user cost ("o") and the
# record's ("r"); rebuild, recompile, export, pf_gates, freshness-checked.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/sp_h2ar3; LOG=$EV/diag3.log; : > $LOG; REC=$EV/record_joint.mod
say() { echo "$*" >> $LOG; }
gates() {
  touch $EV/.stamp_$1; sleep 1
  ( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('auspac/model'); dynare('consumption_joint','stochastic','nopreprocessoroutput','notime')" > $EV/compile_$1.log 2>&1 )
  ( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/export_$1.log 2>&1 ) || { say "[$1] EXPORT FAILED"; return 1; }
  ( cd $C && env PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/pfg_$1.log 2>&1 )
  R=$C/auspac/gates/pf_gates_auspac_report.txt
  [ $R -nt $EV/.stamp_$1 ] || { say "[$1] VOID: report not newer than the switch"; return 1; }
  cp $R $EV/pf_gates_$1.txt
  say "[$1] $(date '+%H:%M') blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod | cut -c1-12) | $(grep -h 'W3E-R WITNESS (v2' $R | cut -c60-150) | HH_COR $(grep -h 'witness AU_HH_COR' $R | grep -o 'v2 [0-9.e+-]*') | $(grep -h 'WALL W3e' $R | xargs)"
}
say "SP.H2aR3 diag3 START $(date '+%m-%d %H:%M:%S')"
for V in launch none; do
  git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
  python3 $P/apply_SP_H2aR2.py --root $C/auspac --ib-only --trend $V >> $LOG 2>&1 || { say "STOP apply $V"; continue; }
  ( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/pilot_$V.log 2>&1 )
  grep -h "ROW SP.H2a-R" $EV/pilot_$V.log | sort -u | cut -c1-200 >> $LOG
  grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || { say "STOP pilot $V"; continue; }
  grep -h -E "au_rkb_i10y +=|au_rkb_ar_L1 +=" $C/auspac/blocks/financial_block_report.txt | head -2 | cut -c1-120 >> $LOG
  ( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal_$V.log 2>&1; python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1 | cut -c1-140 ) >> $LOG
  OWN=$EV/${V}_joint.mod; cp $C/auspac/model/consumption_joint.mod $OWN
  gates ${V}_o
  python3 $P/tools/sp_h2ar3_switch.py apply $REC $OWN $C/auspac/model/consumption_joint.mod rkb >> $LOG 2>&1
  gates ${V}_r
done
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
say "SP.H2aR3 diag3 END $(date '+%H:%M:%S') | clone back at $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod | cut -c1-12)"
