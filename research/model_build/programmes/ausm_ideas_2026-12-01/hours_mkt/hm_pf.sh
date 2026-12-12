#!/bin/zsh
# hm_pf.sh -- the PF gates on row HM's model 87a34d84bad6 (principal 2026-12-12 "do option (a), hours law on the market gap"; confirm W3e under the real gate): run_pf_battery.m alone,
# with run_step_fast.sh's landing settings (PF2_TIER, HYB_TIER, PF_SETUP_CACHE). One MATLAB. Judge each leg by its report token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export PF2_TIER=landing HYB_TIER=landing PF_SETUP_CACHE=1
L=auspac/ledger/logs/HMPF1_pf.log
echo "HMPF1 START $(date '+%m-%d %H:%M:%S') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_battery.m')" > $L 2>&1
echo "HMPF1 END $(date '+%m-%d %H:%M:%S') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
for f in probes/pf_phase0_report.txt probes/pf_phase2_report.txt parity/pf_monetary_irf_report.txt parity/pf_e2_e3_report.txt gates/pf_gates_auspac_report.txt parity/hyb_monetary_irf_report.txt; do
  printf '%-36s [%s] %s\n' $f "$(stat -f '%Sm' -t '%m-%d %H:%M' auspac/$f)" "$(grep -aE '^[A-Z].*(PASS|FAIL|ABORT|WALL|VERDICT)' auspac/$f | tail -1 | cut -c1-170)"
done
