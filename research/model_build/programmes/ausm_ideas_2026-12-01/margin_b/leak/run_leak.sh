#!/bin/zsh
cd /Users/davidstephan/Documents/AUSPAC
source auspac/aux/auspac_env.sh
export PF_SETUP_CACHE=1
D=research/model_build/programmes/ausm_ideas_2026-12-01/margin_b/leak
echo "LEAK START $(date '+%m-%d %H:%M:%S') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$PWD/auspac'); addpath(auspac_paths('dynare')); addpath('$PWD/auspac'); addpath('$PWD/auspac/probes'); addpath('$PWD/auspac/parity'); addpath('$PWD/auspac/gates'); addpath('$PWD/auspac/model'); addpath('$PWD/$D'); cd('$PWD/auspac/model'); w3e_leak_dump" > $D/w3e_leak_dump.log 2>&1
echo "LEAK END $(date '+%m-%d %H:%M:%S')"
grep -E "^LEAK" $D/w3e_leak_dump.log
