#!/bin/zsh
# sw_s2b.sh -- PROGRAMME SW S2, Tier D on the B survivors (B3, B2e), against S1's control 1CTL (S2's panel CTL equals S1's to every printed digit;
# sw_B_patch.py inert is the same model). ~25 min.
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
zsh $D/tools/sw_tierd.sh 2B3 "sw_c_r=0.06093,sw_g_r=0.6995" $D/tools/sw_B_patch.py || exit 1
zsh $D/tools/sw_tierd.sh 2B2E "sw_k_r=0.05,sw_rho_r=0.98" $D/tools/sw_B_patch.py || exit 1
for v in 2B3 2B2E; do echo "== $v against CTL"; python3 /Users/davidstephan/Documents/AUSPAC/auspac/aux/dev_panel_diff.py $D/evidence/td_1CTL_panel.csv $D/evidence/td_${v}_panel.csv | tail -1; done
echo "SW S2b END"
