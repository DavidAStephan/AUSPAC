#!/bin/zsh
# sw_s3vb.sh -- PROGRAMME SW, Tier D (R0 + MCE, 18 LR arms) on the EMMA/AUS-M candidates. ~40 min. Patches A (inert, gives AU_NFD_L), E, W.
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
zsh $D/tools/sw_tierd.sh 3E1 "sw_e_a=1,sw_e_b=3" $D/tools/sw_E_patch.py $D/tools/sw_W_patch.py || exit 1
zsh $D/tools/sw_tierd.sh 3V3 "sw_e_a=1,sw_e_b=3,au_theta_nfa=0.0118,sw_c_nfa=0.1" $D/tools/sw_E_patch.py $D/tools/sw_W_patch.py || exit 1
zsh $D/tools/sw_tierd.sh 3V4 "sw_e_a=1,sw_e_b=3,au_theta_nfa=0.0118,sw_c_nfa=0.2" $D/tools/sw_E_patch.py $D/tools/sw_W_patch.py || exit 1
for v in 3E1 3V3 3V4; do echo "== $v against 1CTL"; python3 /Users/davidstephan/Documents/AUSPAC/auspac/aux/dev_panel_diff.py $D/evidence/td_1CTL_panel.csv $D/evidence/td_${v}_panel.csv | tail -1; done
echo "SW S3VB END"
