#!/bin/zsh
# sd_chain.sh -- ROW SD (candidate b; the principal 2026-11-29: "switch to b if it passes"): (1) the forward walls on the three switches in the dev workspace
# (XS8b); only if ALL WALLS PASS (2) the landing chain A in the live tree (light battery SDL2, walls, eighteen R0 long-run arms); only if that converges
# and its walls pass (3) the landing tail. One MATLAB at a time.
set -u
P=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
# SDL2 (2026-11-29): SDL1 (three switches, the second commodity part immediate) converged and passed the walls with a D3 KILL; SDL2 keeps au_pcib_rho.
# R493 (2026-11-29): the workspace stage is dropped; the principal: "yes, apply the floor to the witness and land b".
zsh $P/tools/sd_landing_chain.sh
grep -q "LIGHT VERDICT: CONVERGES" /Users/davidstephan/Documents/AUSPAC/auspac/ledger/SDL2.done 2>/dev/null || { echo "SD CHAIN STOP: the light battery did not converge"; exit 0; }
grep -q "^PF GATES (auspac, §6.5 PF half): ALL WALLS PASS" $EV/SDL2_pf_gates.txt || { echo "SD CHAIN STOP: the landed model's walls do not all pass"; exit 0; }
grep -q "D3 KILL" /Users/davidstephan/Documents/AUSPAC/auspac/ledger/SDL2.done && { echo "SD CHAIN STOP: D3 KILL, a newly lost class sign (R434)"; exit 0; }
zsh $P/tools/sd_landing_tail.sh
echo "SD CHAIN END"
