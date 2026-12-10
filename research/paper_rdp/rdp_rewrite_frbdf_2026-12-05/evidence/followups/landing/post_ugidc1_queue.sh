#!/bin/zsh
# post_ugidc1_queue.sh -- the "Not done" list after row UGID (R508, register §1.-1245), at the principal's request 2026-12-10
# ("do all the 'not done' sections"). One MATLAB at a time: waits for the close-tier battery UGIDC1 to finish, then runs, in order:
#   (1) the Section 7.1 counterfactuals on the live joint: fu_run_p1.sh (R0: interest-flow channel + mining split) and fu_run_tierd.sh a_mce (MCE);
#   (2) the PHASE set on the new close anchor: the three band twins (Check SCN S8) and the seven optimal-control reports (S6), then
#       oc_cite.py snapshot and Check SCN;
#   (3) the glance page's R0 response lines (run_glance_r0.sh, then glance_irfs.py);
#   (4) Appendix G's relaunch-tier out-of-sample evaluation (oos_t1_chain.sh: the no-cut clone check (D), 59 origins, the unchanged scorer).
# Judge each step by its own token in this log, never by an exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO; source auspac/aux/auspac_env.sh
L=$REPO/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/followups/landing
LOG=$L/post_ugidc1_queue.log
F=$REPO/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/followups/runs
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" >> $LOG; }
auspac_keepawake 2>/dev/null || { caffeinate -ims -w $$ & }
say "QUEUE START | waiting for the UGIDC1 battery"
while pgrep -f 'run_step_fast.sh UGIDC1' > /dev/null; do sleep 30; done
say "UGIDC1 finished: $(ls auspac/ledger/UGIDC1.done 2>/dev/null || echo 'NO .done') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"

# (1) Section 7.1
say "(1a) $(zsh $F/fu_run_p1.sh 2>&1 | tail -1)"
zsh $F/fu_run_tierd.sh a_mce > $L/post_fu_amce.out 2>&1
say "(1b) $(grep -h 'DEV FU_AMCE' $L/post_fu_amce.out | tail -1)"
cp $F/tierd/FU_AMCE_paths.txt $L/post_FU_AMCE_paths.txt 2>/dev/null

# (2) the PHASE set
for S in PHASE_EXAMPLE_commodity_price_bands PHASE_EXAMPLE_policy_rate_bands PHASE_EXAMPLE_world_demand_bands \
         PHASE_OC_EXAMPLE_R0 PHASE_OC_EXAMPLE_R0_ELB PHASE_OC_EXAMPLE_SCN_R0 PHASE_OC_EXAMPLE_MCE PHASE_OC_EXAMPLE_SCN_MCE \
         PHASE_OC_EXAMPLE_SCN_MCE_FLOOR PHASE_OC_EXAMPLE_HY; do
  say "(2) $S start"
  zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/$S.json > $L/post_$S.out 2>&1
  say "(2) $S: $(grep -h '^SCENARIO' $L/post_$S.out | tail -1) | $(grep -h 'model sha1' auspac/scenario/out/$S/report.txt 2>/dev/null | head -1 | cut -c1-80)"
done
say "(2) oc_cite snapshot: $(python3 auspac/scenario/oc_cite.py snapshot 2>&1 | tail -1)"
say "(2) $(python3 auspac/aux/check_scenario_tool.py 2>&1 | grep -E '^CHECK' | tail -1)"

# (3) the glance page's R0 lines
say "(3) $(zsh research/comparators/comparator_overlays_2026-09-29/run_glance_r0.sh 2>&1 | tail -1)"
( cd research/comparators/comparator_overlays_2026-09-29 && python3 glance_irfs.py --auspac glance_r0/auspac_ddform_glance_r0.csv \
    --report glance_r0/comparator_arms_report_glance_r0.txt > $L/post_glance_irfs.out 2>&1 )
say "(3) glance_irfs.py: $(tail -1 $L/post_glance_irfs.out)"

# (4) Appendix G
say "(4) OOS T1 start"
zsh research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/tools/oos_t1_chain.sh > $L/post_oos.out 2>&1
say "(4) OOS: $(tail -3 research/forecasting/forecast_evaluation_2026-10-01/runs/rw_oos/batch.log | tr '\n' ' ')"
say "QUEUE DONE"
