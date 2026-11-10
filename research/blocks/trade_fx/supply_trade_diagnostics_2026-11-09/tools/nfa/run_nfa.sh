#!/bin/zsh
# Tier D for the NFA variants, one after the other (one MATLAB at a time). Each variant's LR report is copied out (the next run overwrites it).
source /Users/davidstephan/Documents/AUSPAC/auspac/aux/auspac_env.sh
H=/Users/davidstephan/Documents/AUSPAC/research/blocks/trade_fx/supply_trade_diagnostics_2026-11-09/tools/nfa
E=/Users/davidstephan/Documents/AUSPAC/research/blocks/trade_fx/supply_trade_diagnostics_2026-11-09/evidence/nfa; mkdir -p $E
for V in ${=VARS:-usd2 rcpt_fx rcpt_all}; do
  NFA_VARIANT=$V DEV_PATCH=$H/${PATCH:-nfa_patch2.py} DEV_LR_ARMS=eps_eff_bar,eps_eff_wdr,eps_wdr_perm,eps_tot_perm,eps_pop_bar_B \
    caffeinate -dims zsh /Users/davidstephan/Documents/AUSPAC/auspac/run_dev.sh NFA_$V
  cp $HOME/AUSPAC_devws/auspac/probes/lr_neutrality_report.txt $E/lr_report_$V.txt
  cp $(ls -t $HOME/AUSPAC_devws/auspac/ledger/logs/DEV_NFA_${V}_*.log | grep -v '_lr\|_ct' | head -1) $E/tierD_$V.txt
done
