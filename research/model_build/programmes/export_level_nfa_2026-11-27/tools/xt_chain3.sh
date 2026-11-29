#!/bin/zsh
# xt_chain3.sh -- a DIAGNOSTIC of XT4's two failing W3e hosts: the same forward solve with net foreign wealth OFF in the consumption target (au_nfw_on = 0).
# Walls once to build the workspace, the terminal re-solved on that model (secant at T = 320), walls again at the solved value.
set -u
P=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
XT_K=-40.63519675 zsh $P/tools/xt_fwd_walls.sh XT7a "au_nfw_on=0"
XT_TS=320 zsh $P/tools/xt_probe.sh XT7_probe -40.63519675 320
K=$(grep -m1 "^SOLVED XT_K" $EV/XT7_probe.txt | awk '{print $3}')
[ -n "$K" ] || { echo "STOP: no solved XT_K"; exit 1; }
echo "solved XT_K $K"
XT_K=$K zsh $P/tools/xt_fwd_walls.sh XT7 "au_nfw_on=0"
echo "XT CHAIN3 END"
