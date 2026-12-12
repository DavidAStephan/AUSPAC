#!/bin/zsh
# hm_tail.sh -- row HM (register 1.-1251, R513) landing tail on light record HML1 (copied from mb_tail.sh): baseline paths, history contributions, the eight EXAMPLE
# scenarios, the sector / IO / CA probes, the 12 MARTIN overlay runs, the Tier D null control. One MATLAB at a time; each leg judged by its token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
EV=$REPO/research/model_build/programmes/ausm_ideas_2026-12-01/hours_mkt/tail; TAG=HML1; M=$AUSPAC_MATLAB; mkdir -p $EV
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || { say "STOP: no converged record"; exit 1; }
say "TAIL START | model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
caffeinate -ims $M -batch "run('auspac/probes/run_baseline_paths_dump.m')" > $EV/baseline_dump.log 2>&1; say "baseline: $(grep -a 'BASELINE PATHS DUMP' $EV/baseline_dump.log | tail -1 | cut -c1-160)"
caffeinate -ims $M -batch "run('auspac/probes/run_contrib_dump.m')" > $EV/contrib_dump.log 2>&1; say "contrib: $(grep -a 'CONTRIB' $EV/contrib_dump.log | tail -1 | cut -c1-160)"
for s in auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); caffeinate -ims zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; say "$n: $(tail -1 $EV/ex_$n.log | cut -c1-160)"; done
say "$(python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-240)"
caffeinate -ims zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
say "$(python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-200)"; say "$(python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-200)"; say "$(python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-200)"
D=research/comparators/martin_rdp2019_07_2026-12-06; MEV=$D/evidence
for R in R0 MCE HY; do for K in mp fx hpfix hpflex; do
  N=MARTIN_${K}_$R
  caffeinate -ims zsh auspac/scenario/run_scenario.sh $D/specs/$N.json > $MEV/$N.log 2>&1
  say "$N: $(head -1 auspac/scenario/out/$N/report.txt 2>/dev/null | cut -c1-140)"
  [ -d auspac/scenario/out/$N ] && { rm -rf $MEV/out_$N; mv auspac/scenario/out/$N $MEV/out_$N; }
done; done
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
DEV_LR_ARMS=$ARMS caffeinate -ims zsh auspac/run_dev.sh NULL_${TAG} > $EV/NULL_dev_${TAG}.out 2>&1
say "$(grep -E 'SCREEN DIFF|DEV PANEL DIFF:|LR NEUTRALITY|DONE' $EV/NULL_dev_${TAG}.out | cut -c1-170 | tr '\n' '|')"
say "HM TAIL END"
