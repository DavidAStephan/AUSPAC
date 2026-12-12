#!/bin/zsh
cd /Users/davidstephan/Documents/AUSPAC
source auspac/aux/auspac_env.sh
export PF_SETUP_CACHE=1
echo "HMW START $(date '+%m-%d %H:%M:%S') | ws joint $(cd /Users/davidstephan/AUSPAC_devws && git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('/Users/davidstephan/AUSPAC_devws/auspac'); addpath(auspac_paths('dynare')); addpath('/Users/davidstephan/AUSPAC_devws/auspac/probes'); addpath('/Users/davidstephan/AUSPAC_devws/auspac/parity'); addpath('/Users/davidstephan/AUSPAC_devws/auspac/gates'); addpath('/Users/davidstephan/AUSPAC_devws/auspac/model'); addpath('/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/ausm_ideas_2026-12-01/hours_mkt'); cd('/Users/davidstephan/AUSPAC_devws/auspac/model'); hm_w3e_cf" > /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/ausm_ideas_2026-12-01/hours_mkt/hm_w3e_cf.log 2>&1
echo "HMW END $(date '+%m-%d %H:%M:%S')"; grep -E "^LEAK" /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/ausm_ideas_2026-12-01/hours_mkt/hm_w3e_cf.log; cat /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/ausm_ideas_2026-12-01/hours_mkt/hm_w3e_cf.txt
