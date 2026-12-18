#!/bin/zsh
# ft_tail.sh -- row FT (register 1.-1257, R515) landing tail on light record FTL1 (from hours_mkt/hm_tail.sh): the paper/doc generators,
# baseline paths, history contributions and their figures, the eight EXAMPLE scenarios, the sector / IO / CA probes, the Tier D null control.
# NOT RUN here: the 12 MARTIN overlay runs (about 4 h; ask first). One MATLAB at a time; each leg judged by its token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
EV=$REPO/research/model_build/programmes/feer_theta_2026-12-18/evidence/tail; TAG=FTL1; M=$AUSPAC_MATLAB; mkdir -p $EV
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || { say "STOP: no converged record"; exit 1; }
say "TAIL START | model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
G=$EV/generators.out; : > $G
for c in "auspac/aux/make_auspac_regime_table.py" "auspac/aux/check_paper_response_tables.py --write" \
         "research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/make_known_limitations.py" \
         "research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/make_dd_model_description.py" \
         "documentation/rdp/tools/make_dd_irf_figs.py" "documentation/rdp/tools/make_pac_policy_tables.py" \
         "documentation/rdp/tools/make_equation_estimate_tables.py" "documentation/rdp/tools/make_equation_variable_tables.py" \
         "documentation/rdp/tools/make_supply_tables.py" "documentation/rdp/tools/make_regime_table_rw.py"; do
  echo "== $c" >> $G; python3 ${=c} >> $G 2>&1; echo "exit $?" >> $G
done
say "generators: $(grep -c '^exit 0' $G) of $(grep -c '^exit' $G) exit 0"
caffeinate -ims $M -batch "run('auspac/probes/run_baseline_paths_dump.m')" > $EV/baseline_dump.log 2>&1; say "baseline: $(grep -a 'BASELINE PATHS DUMP' $EV/baseline_dump.log | tail -1 | cut -c1-160)"
caffeinate -ims $M -batch "run('auspac/probes/run_contrib_dump.m')" > $EV/contrib_dump.log 2>&1; say "contrib: $(grep -a 'CONTRIB' $EV/contrib_dump.log | tail -1 | cut -c1-160)"
for c in make_baseline_figure.py make_contrib_figs.py make_structure_figs.py; do
  echo "== $c" >> $G; python3 documentation/rdp/tools/$c >> $G 2>&1; r=$?; echo "exit $r" >> $G; say "$c exit $r"
done
for s in auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); caffeinate -ims zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; say "$n: $(head -1 auspac/scenario/out/$n/report.txt 2>/dev/null | cut -c1-120) | $(tail -1 $EV/ex_$n.log | cut -c1-100)"; done
say "$(python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-240)"
caffeinate -ims zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
say "$(python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-200)"; say "$(python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-200)"; say "$(python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-200)"
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
DEV_LR_ARMS=$ARMS caffeinate -ims zsh auspac/run_dev.sh NULL_${TAG} > $EV/NULL_dev_${TAG}.out 2>&1
say "$(grep -E 'SCREEN DIFF|DEV PANEL DIFF:|LR NEUTRALITY|DONE' $EV/NULL_dev_${TAG}.out | cut -c1-170 | tr '\n' '|')"
say "FT TAIL END"
