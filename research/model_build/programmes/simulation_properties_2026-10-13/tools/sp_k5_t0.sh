#!/bin/zsh
# sp_k5_t0.sh -- ROW SP.K5 Tier 0 (PREREG_SP_K5.md): a scratch copy of auspac/ + data/, then sp_k_pacnls in ONE caffeinated MATLAB.
# Judge by the token 'SP_K PACNLS: DONE' in evidence/sp_k/sp_k_pacnls.txt and its mtime, never the exit code.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
S=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spk5/AUSPAC
EV=$P/evidence/sp_k; mkdir -p $EV; LOG=$EV/sp_k5_t0.log
rm -rf $S; mkdir -p $S
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $S/auspac/; cp -R $REPO/data $S/data
rsync -a --exclude '*.log' $REPO/archive/ $S/archive/   # business_inv.m reads an archived satellite (psat: archive/aux/aux_business_inv_nm.mod)
echo "SP_K5 T0 START $(date +%H:%M:%S) root $S/auspac" > $LOG
caffeinate -i /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('$P/tools'); sp_k5_mining('$EV/sp_k5_mining.txt', '$S/auspac')" >> $LOG 2>&1
echo "SP_K5 T0 END $(date +%H:%M:%S)" >> $LOG
