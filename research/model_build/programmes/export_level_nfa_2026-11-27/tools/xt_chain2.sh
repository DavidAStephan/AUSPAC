#!/bin/zsh
# xt_chain2.sh -- solve the terminal on the forward model (secant at T = 320), read the paths, then the forward walls at the solved XT_K.
set -u
P=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
/Applications/MATLAB_R2026a.app/bin/matlab -batch "c = checkcode('$P/tools/xt_probe.m'); n = 0; for j = 1:numel(c), if contains(c(j).message, {'Parse error','Invalid syntax','might be invalid'}), n = n + 1; disp(c(j).message); end, end, fprintf('XT CHECKCODE: %d parse message(s)\n', n);" 2>&1 | grep -E "XT CHECKCODE|Parse|nvalid"
zsh $P/tools/xt_probe.sh XT4_probe -41.9212 320
K=$(grep -m1 "^SOLVED XT_K" $EV/XT4_probe.txt | awk '{print $3}')
[ -n "$K" ] || { echo "STOP: no solved XT_K"; exit 1; }
echo "solved XT_K $K"
XT_K=$K zsh $P/tools/xt_fwd_walls.sh XT4
echo "XT CHAIN2 END"
