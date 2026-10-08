#!/bin/zsh
# db4_3_gfc8.sh -- ROW DB4.3: the GFC episode conditioned on the eight foreign/fiscal drivers only (rule on, FX endogenous), the variant that
# the conditioning loop hits exactly; the ten-leg run (cash rate and exchange rate as legs) missed its two partnered legs by 0.09 %/q and
# 0.23 pp after the loop's 60 Gauss-Seidel iterations and is reported as indicative. Its unconditional twin is gfc/uncond (linked).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
export FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/fe_db43
export FE_EXTRA=AU_IB_M,AU_S_GAP,AU_E_L,AU_Q_NM; export FE_H=12
LOG=$DB/evidence/db4/episodes/chain.log; cd "$REPO"; OUT=$DB/evidence/db4/episodes/gfc8/cond
echo "---- $(date '+%H:%M:%S') gfc8 2008Q2 H=12 cond (the eight drivers only)" >> "$LOG"
FE_LEGS=$DB/evidence/db4/episodes/gfc8/legs.txt zsh $FE/tools/run_origin.sh T0 2008Q2 "$OUT" >> "$LOG" 2>&1
tail -1 "$OUT/walls.txt" | cut -c1-160 >> "$LOG"; grep -h "CONDITIONAL\|leg .* hit" "$OUT/walls.txt" | head -10 | cut -c1-160 >> "$LOG"
python3 "$DB/tools/score_episode.py" gfc8 >> "$LOG" 2>&1; echo "GFC8 END $(date '+%H:%M:%S')" >> "$LOG"
