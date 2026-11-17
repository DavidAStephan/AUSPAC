#!/bin/zsh
# phr_ws_test.sh <label> <au_alpha_ph_r value> -- programme CO (2026-11-17; R445 item 2: "test moving after landing the dwelling plus stock feedback").
# A TEST, not a landing: the house-price law's rate loading set on the workspace joint (run_dev.sh's DEV_SET; the dev tier: no pilot, no
# recalibration), the R0 + MCE panel against the record's, then the forward walls alone on that workspace joint, then a three-regime long-run
# mini on the rate arm and two supply arms. One MATLAB at a time. Evidence: evidence/ih/<label>_*.
set -u
L=$1; V=$2
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/ih
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
cd $LIVE; DEV_MCE=1 DEV_SKIP_LR=1 DEV_SET="au_alpha_ph_r=$V" DEV_PATHS=$EV/${L}_paths.txt caffeinate -dims zsh auspac/run_dev.sh $L > $EV/${L}_tierD.txt 2>&1
say "$(grep 'DEV_SET au_alpha_ph_r\|DEV PANEL DIFF:' $EV/${L}_tierD.txt | tr '\n' '|' | cut -c1-200)"
grep "eps_i .*\(dwelling\|gdp_pct\|consumption_pct\|imports_pct\|cpi_inflation_yy\|unemployment_rate\)" $EV/${L}_tierD.txt | cut -c1-150
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
grep -n "^au_alpha_ph_r" auspac/model/consumption_joint.mod | cut -c1-80
env PF_SETUP_CACHE=1 caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1; cp auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates_workspace.txt
say "forward walls (workspace): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|W3E-R WITNESS \(v2|^PF GATES' $EV/${L}_pf_gates_workspace.txt | tr '\n' '|' | cut -c1-420)"
grep "PE_MCE_AU_PQ_NM  " $EV/${L}_pf_gates_workspace.txt | cut -c1-170
say "W3e by host (EVERY host; the ruling opens the price host only):"; grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates_workspace.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
[ "${3:-}" = nolr ] && { say "PHR TEST END ($L; no long-run mini)"; exit 0; }
MINI_REGIMES=R0,MCE,HY MINI_ARMS=eps_i,eps_eff_bar,eps_hours_bar caffeinate -dims zsh auspac/run_mini.sh DEV_${L}LR > $EV/${L}_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${L}_lr_mini_report.txt
say "long-run mini: $(grep 'LR NEUTRALITY' $EV/${L}_lr_mini.log | tail -1 | cut -c1-160)"; grep "LRROW" $EV/${L}_lr_mini_report.txt | grep "FAIL\|MOVING" | cut -c1-170
say "PHR TEST END ($L)"
