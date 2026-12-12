#!/bin/zsh
cd /Users/davidstephan/Documents/AUSPAC
source auspac/aux/auspac_env.sh
export REQUIRE_AC=0
D=research/model_build/programmes/ausm_ideas_2026-12-01/hours_mkt
echo "HML1 START $(date '+%m-%d %H:%M:%S')"
caffeinate -ims zsh auspac/run_light.sh HML1 > $D/HML1_light.log 2>&1
echo "HML1 END $(date '+%m-%d %H:%M:%S') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
tail -40 $D/HML1_light.log
