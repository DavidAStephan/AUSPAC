#!/bin/zsh
# Full LR probe (18 arms x 3 regimes, T=200) on the light record HML1, joint 87a34d84bad6.
cd /Users/davidstephan/Documents/AUSPAC
source auspac/aux/auspac_env.sh
echo "HM LR START $(date '+%m-%d %H:%M:%S')"
env -u LR_ARMS -u LR_T caffeinate -ims "$AUSPAC_MATLAB" -batch "run('auspac/probes/run_lr_probe.m')"
echo "HM LR END $(date '+%m-%d %H:%M:%S')"
grep -E "^LR NEUTRALITY PROBE|run stamp" auspac/probes/lr_neutrality_report.txt
