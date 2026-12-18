#!/bin/zsh
# Full LR probe (18 arms x 3 regimes, T=200) on the light record FTL1, joint c29f29fc0bbb (principal 2026-12-18 "run the full LR probe"), then D0 against lr_pin.txt (R514, HML1). No repin.
cd /Users/davidstephan/Documents/AUSPAC
source auspac/aux/auspac_env.sh
E=research/model_build/programmes/feer_theta_2026-12-18/evidence
echo "FT LR START $(date '+%m-%d %H:%M:%S') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
env -u LR_ARMS -u LR_T caffeinate -ims "$AUSPAC_MATLAB" -batch "run('auspac/probes/run_lr_probe.m')" > $E/ft_lr_matlab.log 2>&1
echo "FT LR END $(date '+%m-%d %H:%M:%S') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
grep -E "^LR NEUTRALITY PROBE|run stamp" auspac/probes/lr_neutrality_report.txt
python3 auspac/aux/check_lr_neutrality.py > $E/ft_lr_D0.txt 2>&1; echo "D0 exit $?"; head -12 $E/ft_lr_D0.txt
