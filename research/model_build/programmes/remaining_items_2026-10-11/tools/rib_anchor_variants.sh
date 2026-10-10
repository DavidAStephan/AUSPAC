#!/bin/zsh
# rib_anchor_variants.sh -- ROW RI.B Tier 0 (diagnosis, scratch clone only): ri_b_mce_legs under the UIP PV anchor's rho = record (clone
# control: must reproduce the live report), 1 (anchor inert) and 0.98. The clone's build_joint_mce.m carries a diagnostic knob
# AUSPAC_UIP_ANCHOR_RHO touching ONLY the UIP anchor (rho_uip_anchor); the live tree is never written.
set -u
P=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/remaining_items_2026-10-11
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/rib_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
LOG=$P/evidence/ri_b/anchor_variants_chain.log; : > $LOG
for V in control 1 0.98; do
  echo "---- $(date '+%H:%M:%S') variant $V" >> $LOG
  if [ $V = control ]; then unset AUSPAC_UIP_ANCHOR_RHO; else export AUSPAC_UIP_ANCHOR_RHO=$V; fi
  ( cd $C/auspac/model && PF_SETUP_CACHE=1 RIB_TAG=clone_rho_$V $M -batch "addpath('$DYN'); addpath('$P/tools'); ri_b_mce_legs" > $P/evidence/ri_b/clone_rho_$V.log 2>&1 )
  grep -h "DIAGNOSTIC UIP anchor\|Error in\|Error using" $P/evidence/ri_b/clone_rho_$V.log | head -3 >> $LOG
  grep -h "RI_B MCE LEGS: DONE\|W2 ratio" -A1 $P/evidence/ri_b/ri_b_mce_legs_clone_rho_$V.txt 2>/dev/null | head -3 >> $LOG
  grep -c AU_PV_ANCHOR_UIP $C/auspac/model/consumption_joint_mce.mod >> $LOG; grep "AU_PV_ANCHOR_UIP =" $C/auspac/model/consumption_joint_mce.mod | cut -c1-120 >> $LOG
done
echo "RIB ANCHOR VARIANTS: END $(date '+%H:%M:%S')" >> $LOG
