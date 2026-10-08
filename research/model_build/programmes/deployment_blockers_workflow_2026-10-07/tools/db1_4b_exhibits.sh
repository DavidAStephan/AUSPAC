#!/bin/zsh
# db1_4b_exhibits.sh -- DB1.4 landing exhibits after battery DB1L1: (1) the model object export (the battery's leg left model_facts STALE);
# (2) the three pre-registered comparator families re-run IN FULL (eps_i = ENDO1 mon_100bp*, eps_g = FX1 fiscal, eps_s = RF1 fx; the R0
# batch solves every arm in one process, as run_rerun_ir10.sh does) and merged; (3) the six landing examples re-run on the new
# DISCLOSURES (Check SCN S8). One MATLAB at a time. Judge each batch by its report rows, never the exit code.
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; M=/Applications/MATLAB_R2026a.app/bin/matlab
LOG=$DB/evidence/db1/exhibits_chain_b.log; : > "$LOG"; BL=$HERE/batch_logs; mkdir -p $BL; export PF_SETUP_CACHE=1
echo "DB1.4b EXHIBITS START $(date '+%H:%M:%S')" >> "$LOG"
cd "$REPO"; $M -batch "addpath('auspac/aux'); export_auspac_model_object" > "$DB/evidence/db1/live_export_b.log" 2>&1
python3 auspac/aux/model_facts.py --check 2>&1 | head -1 >> "$LOG"
run_batch() { echo "[$(date '+%H:%M:%S')] batch $2 ($1): ${3:-ALL}" >> "$LOG"
  COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_ONLY=${3:-} $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/auspac/model'); comparator_arms_probe" > $BL/$2.log 2>&1
  echo "[$(date '+%H:%M:%S')] batch $2 : $(grep -c 'relres\|^R0 ' $HERE/comparator_arms_report_$2.txt 2>/dev/null) rows, $(grep -c 'FAILED\|REFUSED\|ABSENT' $HERE/comparator_arms_report_$2.txt 2>/dev/null) failed" >> "$LOG"; }
run_batch R0 ir10_r0
run_batch MCE ir10_mce_ENDO1 "mon_100bp,mon_m100bp,mon_100bp_ant20"; run_batch MCE ir10_mce_FX1 "mon_100bp_fxfix,fisc_1pct_sustained_fxfix,fisc_1pct_ant20_fxfix"; run_batch MCE ir10_mce_RF1 "fx_10pct_8q_ruleoff,mon_100bp_16q_ruleoff,fisc_1pct_16q_ruleoff"
run_batch HY ir10_hy_ENDO1 "mon_100bp,mon_m100bp,mon_100bp_ant20"; run_batch HY ir10_hy_FX1 "mon_100bp_fxfix,fisc_1pct_sustained_fxfix,fisc_1pct_ant20_fxfix"; run_batch HY ir10_hy_RF1 "fx_10pct_8q_ruleoff,mon_100bp_16q_ruleoff,fisc_1pct_16q_ruleoff"
( cd "$HERE" && python3 merge_batches.py --only ir10_ > "$DB/evidence/db1/merge_b.log" 2>&1 ); tail -3 "$DB/evidence/db1/merge_b.log" >> "$LOG"
echo "---- $(date '+%H:%M:%S') the six landing examples on the new DISCLOSURES" >> "$LOG"
for s in $REPO/auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > "$DB/evidence/db1/live_example2_$(basename $s .json).log" 2>&1; echo "$(basename $s): $(grep -h 'WALLS' "$DB/evidence/db1/live_example2_$(basename $s .json).log" | tail -1)" >> "$LOG"; done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 >> "$LOG"
echo "DB1.4b EXHIBITS END $(date '+%H:%M:%S')" >> "$LOG"
