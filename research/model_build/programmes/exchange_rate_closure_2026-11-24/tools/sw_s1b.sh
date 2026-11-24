#!/bin/zsh
# sw_s1b.sh -- PROGRAMME SW S1, Tier D on the survivors (A1e, A1c, A2d) and their control CTL (B0 + the patch, anchor off). ~50 min.
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
zsh $D/tools/sw_tierd.sh 1CTL "" || exit 1
zsh $D/tools/sw_tierd.sh 1A1E "sw_a1=0.5" || exit 1
zsh $D/tools/sw_tierd.sh 1A1C "sw_a1=0.1" || exit 1
zsh $D/tools/sw_tierd.sh 1A2D "sw_theta_x=0.5" || exit 1
for v in 1A1E 1A1C 1A2D; do echo "== $v against CTL"; python3 /Users/davidstephan/Documents/AUSPAC/auspac/aux/dev_panel_diff.py $D/evidence/td_1CTL_panel.csv $D/evidence/td_${v}_panel.csv | tail -1; done
echo "SW S1b END"
