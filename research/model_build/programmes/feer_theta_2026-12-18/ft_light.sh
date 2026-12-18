#!/bin/zsh
# ft_light.sh -- ROW FT (R515, register 1.-1257): the light battery FTL1 on the live tree after apply_FT.py. Judge by the .done token.
cd /Users/davidstephan/Documents/AUSPAC
source auspac/aux/auspac_env.sh
D=research/model_build/programmes/feer_theta_2026-12-18/evidence
echo "FTL1 START $(date '+%m-%d %H:%M:%S') | $(pmset -g batt | head -1)"
caffeinate -ims zsh auspac/run_light.sh FTL1 > $D/FTL1_light.log 2>&1
echo "FTL1 END $(date '+%m-%d %H:%M:%S') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
tail -45 $D/FTL1_light.log
