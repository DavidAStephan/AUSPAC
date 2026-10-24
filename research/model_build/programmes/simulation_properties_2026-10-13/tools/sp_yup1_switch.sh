#!/bin/zsh
# sp_yup1_switch.sh -- ROW SP.YUP1 (PREREG_SP_YUP1.md; R329): YUP under parameter reversions, on the clone at the record.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/sp_yup1; mkdir -p $EV; LOG=$EV/yup1.log; : > $LOG; OLD=$P/evidence/sp_h2ar5/clone/base_joint.mod
say() { echo "$*" >> $LOG; }
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
NEW=$EV/record_joint.mod; cp $C/auspac/model/consumption_joint.mod $NEW
say "SP.YUP1 START $(date '+%m-%d %H:%M:%S') | clone $(git -C $C log --oneline -1) | blob $(git -C $REPO hash-object $NEW | cut -c1-12) | old $(git -C $REPO hash-object $OLD | cut -c1-12)"
recal() {
  touch $EV/.stamp_$1; sleep 1
  ( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('auspac/model'); dynare('consumption_joint','stochastic','nopreprocessoroutput','notime')" > $EV/compile_$1.log 2>&1 )
  ( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal_$1.log 2>&1 )
  R=$C/auspac/parity/rebase_calibration.txt
  [ $R -nt $EV/.stamp_$1 ] || { say "[$1] VOID: rebase_calibration.txt not rewritten"; return 1; }
  say "[$1] $(date '+%H:%M') $(grep -h -E '^(YUP_REF|NADD_REF|MUP_REF|terminal_REF_Y_GAP_pct|terminal_REF_U_GAP_pp)=' $R | tr '\n' ' ')"
}
recal C0
for G in "au_ecm_pac_m,au_m_pac_L1:mspeed" "au_pc_lvl0:pclvl" "au_imp_tar_const:impconst" "au_ecm_pac_m,au_m_pac_L1,au_pc_lvl0,au_imp_tar_const:all4"; do
  NAMES=${G%%:*}; LAB=${G##*:}
  python3 $P/tools/sp_h2ar3_switch.py apply $OLD $NEW $C/auspac/model/consumption_joint.mod "$NAMES" >> $LOG 2>&1
  recal $LAB
done
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
say "SP.YUP1 END $(date '+%H:%M:%S') | clone back at $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod | cut -c1-12)"
