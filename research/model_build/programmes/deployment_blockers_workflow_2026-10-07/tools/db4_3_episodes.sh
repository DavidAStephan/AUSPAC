#!/bin/zsh
# db4_3_episodes.sh -- ROW DB4.3: the four episode replications on the RECORD model (T0: the record's estimates and calibration launched at
# the episode's origin in a scratch clone by run_origin.sh), each twice: conditioned on the outturn legs (FE_LEGS) and unconditional. Outputs
# evidence/db4/episodes/<ep>/{cond,uncond}/ (paths.csv, walls.txt). Then score_episode.py per episode. One MATLAB at a time; judge each run
# by its walls.txt FE_DONE line, never the exit code. The harness writes the extra variables named in FE_EXTRA (mining investment, the
# exchange-rate gap and level, non-mining output) beside its standard list.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
export FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/fe_db43
export FE_EXTRA=AU_IB_M,AU_S_GAP,AU_E_L,AU_Q_NM
LOG=$DB/evidence/db4/episodes/chain.log; mkdir -p $DB/evidence/db4/episodes; : > "$LOG"
cd "$REPO"
echo "DB4.3 EPISODES START $(date '+%H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
typeset -A ORG; ORG[gfc]=2008Q2; ORG[boom]=2003Q4; ORG[unwind]=2012Q2; ORG[pandemic]=2019Q4
for ep in gfc boom unwind pandemic; do
  o=${ORG[$ep]}; LEGS=$DB/evidence/db4/episodes/$ep/legs.txt
  H=$(grep -o "t+1..t+[0-9]*" "$LEGS" | head -1 | sed 's/.*t+//'); export FE_H=$H
  for mode in cond uncond; do
    OUT=$DB/evidence/db4/episodes/$ep/$mode; mkdir -p "$OUT"
    echo "---- $(date '+%H:%M:%S') $ep $o H=$H $mode" >> "$LOG"
    if [[ $mode == cond ]]; then FE_LEGS=$LEGS zsh $FE/tools/run_origin.sh T0 $o "$OUT" >> "$LOG" 2>&1
    else FE_LEGS= zsh $FE/tools/run_origin.sh T0 $o "$OUT" >> "$LOG" 2>&1; fi
    tail -1 "$OUT/walls.txt" 2>/dev/null | cut -c1-160 >> "$LOG"; grep -h "CONDITIONAL\|leg .* hit" "$OUT/walls.txt" 2>/dev/null | head -14 | cut -c1-160 >> "$LOG"
  done
  python3 "$DB/tools/score_episode.py" $ep >> "$LOG" 2>&1
done
echo "DB4.3 EPISODES END $(date '+%H:%M:%S')" >> "$LOG"
