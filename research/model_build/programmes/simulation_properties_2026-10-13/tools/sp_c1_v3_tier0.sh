#!/bin/zsh
# sp_c1_v3_tier0.sh -- ROW SP.C1 v3 TIER 0 (diagnostic, before any v3 prereg; §1.-811): the hours host's growth leg on diff(AU_Y_GAP).
# Clone reset to its committed C1v2+C2 state -> apply_SP_C1v3 -> pilot -> T0 (P1, R0 cells, C-Q1) -> recalibration + Check RC ->
# the class table (all three regimes: the D2/D3 instrument) -> the mini (+eps_pibar_au for the AU_M rows, eps_i). Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spc1/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_c/v3; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
say "SP.C1 v3 TIER 0 START $(date '+%H:%M:%S')"
(cd $C && git checkout -q -- auspac && git clean -qfd auspac/ledger 2>/dev/null); python3 $P/apply_SP_C1v3.py --root $C/auspac > $EV/apply.log 2>&1 || { say "STOP: apply"; exit 1; }
say "---- $(date '+%H:%M:%S') pilot"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/pilot.log && { say "PILOT: ABORTED"; grep -A8 "PILOT: ABORTED" $EV/pilot.log | head -10 >> $LOG; exit 1; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -1 >> $LOG; say "gate report $(date -r $C/auspac/gates/pilot_gate_report.txt '+%H:%M')"
grep -h "employment ROW SP.C1 v2\|au_ecm_pac_l  \|au_l_pac_L1  \|au_l_dy  \|ANCHOR TEST au_" $EV/pilot.log $C/auspac/blocks/employment_block_report.txt | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') T0 (before recalibration)"
( cd $P/tools && $M -batch "sp_c1_t0('$REPO/auspac', '$C/auspac', '$EV/t0_pre_recal.txt')" > $EV/t0_pre.log 2>&1 )
grep -h "P1 (a)\|P1 VERDICT\|u peak\|^=== eps.*CLONE" $EV/t0_pre_recal.txt | cut -c1-200 >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=c@l -c user.name=c commit -q -m SPC1v3)
say "---- $(date '+%H:%M:%S') class table (all regimes)"
( cd $C && $M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/classtab.log 2>&1 ); cp $C/auspac/probes/class_table_report.txt $EV/class_table_report.txt 2>/dev/null
grep -h "CLASS TABLE.*DONE\|class_table_probe.*DONE" $C/auspac/probes/class_table_report.txt | tail -1 >> $LOG
say "---- $(date '+%H:%M:%S') mini"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_i zsh auspac/run_mini.sh SPC3 > $EV/mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/mini.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/mini.log | grep "^   " | grep "req" | cut -c1-200 >> $LOG
say "SP.C1 v3 TIER 0 END $(date '+%H:%M:%S')"
