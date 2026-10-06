#!/bin/zsh
# run_repair.sh "<regime>:<suffix>:<arm,arm>" ... -- re-run named batches in separate MATLAB processes (after run_batches.sh has
# finished; never concurrently with it). Same contract as run_batches.sh.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
LOG=$HERE/batch_logs; mkdir -p $LOG
M=/Applications/MATLAB_R2026a.app/bin/matlab
export PF_SETUP_CACHE=1
for spec in "$@"; do
  reg=${spec%%:*}; rest=${spec#*:}; sfx=${rest%%:*}; arms=${rest#*:}
  echo "[$(date '+%H:%M:%S')] repair $sfx ($reg): $arms"
  COMPARM_REGIMES=$reg COMPARM_SUFFIX=$sfx COMPARM_ONLY=$arms caffeinate -i $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/dd_twin/model'); comparator_arms_probe" > $LOG/$sfx.log 2>&1
  echo "[$(date '+%H:%M:%S')] repair $sfx exit $? : $(grep -c 'relres' $HERE/comparator_arms_report_$sfx.txt 2>/dev/null) solved"
done
echo "[$(date '+%H:%M:%S')] REPAIRS DONE"
