#!/bin/zsh
# usage: run_extra.sh <out> [ARMS] [SET]   (runs on the joint in ~/AUSPAC_devws)
source /Users/davidstephan/Documents/AUSPAC/auspac/aux/auspac_env.sh
cp /Users/davidstephan/Documents/AUSPAC/auspac/probes/extra_arms_probe.m ~/AUSPAC_devws/auspac/probes/; cp /Users/davidstephan/Documents/AUSPAC/auspac/model/consumption_joint.mod ~/AUSPAC_devws/auspac/model/   # always the live joint (a Tier D run leaves its edits in the workspace)
cd ~/AUSPAC_devws/auspac/model && env EXTRA_OUT=$1 EXTRA_ARMS=$2 EXTRA_SET=$3 caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > ${1%.txt}.log 2>&1
grep -c "EXTRA ARMS PROBE: DONE" ${1%.txt}.log
