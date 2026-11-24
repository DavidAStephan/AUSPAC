#!/bin/zsh
# sw_s0.sh -- PROGRAMME SW STAGE S0 (pre-registered in ../stages/S0.md): the null control, the panel on ABL1 and on the base B0, then the internal and
# external solves on B0 (and on ABL1 for reference). About 20 minutes; each leg judged by its own token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; D=$LIVE/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence
say() { echo "[$(date '+%H:%M:%S')] $*"; }
SHK="eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01"
B0="B0:au_ga_on=0,au_pcib_theta=0"
say "S0.1 null control (Tier D, R0 + MCE)"
cd $LIVE; DEV_PATCH=$D/tools/sw_null_patch.py DEV_MCE=1 caffeinate -ims zsh auspac/run_dev.sh SW0NULL > $EV/S0_1_null.log 2>&1
grep -E "DEV PANEL DIFF|LR NEUTRALITY PROBE|^DEV SW0NULL" $EV/S0_1_null.log | cut -c1-220; grep -q "^DEV SW0NULL: DONE" $EV/S0_1_null.log || { say "S0.1 NOT MEASURED"; exit 1; }
say "S0.2/S0.3 panel (no solve): ABL1 and B0, six shocks"
zsh $D/tools/sw_run.sh S0_2_panel none "$SHK;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1" "ABL1:|$B0" || exit 1
say "S0.4 internal solve (unemployment gap) on B0 and ABL1"
zsh $D/tools/sw_run.sh S0_4_ugap ugap "$SHK" "$B0|ABL1:" || exit 1
say "S0.4 external solve (NFA) on B0 and ABL1"
zsh $D/tools/sw_run.sh S0_4_nfa nfa "$SHK" "$B0|ABL1:" || exit 1
say "SW S0 END"
