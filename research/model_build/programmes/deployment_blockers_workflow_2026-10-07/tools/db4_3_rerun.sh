#!/bin/zsh
# db4_3_rerun.sh -- re-run the two episodes whose history re-simulation failed under the plain backward call (gfc, boom), now that the harness
# routes WALL4 and the unconditional forecast through auspac_simul_bw (R180: default solver, then the fallbacks, the Newton helper on the path).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
export FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/fe_db43
export FE_EXTRA=AU_IB_M,AU_S_GAP,AU_E_L,AU_Q_NM
LOG=$DB/evidence/db4/episodes/chain.log; cd "$REPO"
echo "---- RERUN $(date '+%H:%M:%S') gfc/boom with auspac_simul_bw in the harness" >> "$LOG"
typeset -A ORG; ORG[gfc]=2008Q2; ORG[boom]=2003Q4
for ep in gfc boom; do
  o=${ORG[$ep]}; LEGS=$DB/evidence/db4/episodes/$ep/legs.txt; H=$(grep -o "t+1..t+[0-9]*" "$LEGS" | head -1 | sed 's/.*t+//'); export FE_H=$H
  for mode in cond uncond; do
    OUT=$DB/evidence/db4/episodes/$ep/$mode; mkdir -p "$OUT"; echo "---- $(date '+%H:%M:%S') $ep $o H=$H $mode" >> "$LOG"
    if [[ $mode == cond ]]; then FE_LEGS=$LEGS zsh $FE/tools/run_origin.sh T0 $o "$OUT" >> "$LOG" 2>&1; else FE_LEGS= zsh $FE/tools/run_origin.sh T0 $o "$OUT" >> "$LOG" 2>&1; fi
    tail -1 "$OUT/walls.txt" 2>/dev/null | cut -c1-160 >> "$LOG"; grep -h "AUSPAC_SIMUL_BW\|WALL4\|CONDITIONAL\|leg .* hit\|ERROR" "$OUT/walls.txt" 2>/dev/null | head -14 | cut -c1-160 >> "$LOG"
  done
  python3 "$DB/tools/score_episode.py" $ep >> "$LOG" 2>&1
done
echo "RERUN END $(date '+%H:%M:%S')" >> "$LOG"
