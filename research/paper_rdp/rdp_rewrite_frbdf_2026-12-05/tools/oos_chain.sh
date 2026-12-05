#!/bin/zsh
# oos_chain.sh -- programme RW (register §1.-1244), the principal 2026-12-05: "re-run the out-of-sample evaluation on the model of record".
# (D) C1 DIAGNOSIS: control C1 (origin 2026Q2, T2) FAILED on f6c35d675e6f (runs/rw_oos/T2/2026Q2): the only cause in the pilot logs is the
#     reference year -- under AUSPAC_DATA_END the pre-registered A2 rule (PREREG A2, 2026-10-01) re-bases at the latest complete year (2025-26),
#     while the record since ROW IS1 (§1.-1139, 2026-11-06) re-bases at the ABS reference year it finds (2023-24). To prove the CLONE itself is
#     sound, one clone built exactly as run_origin.sh builds it runs the pilot with NO cut-off; its joint must be byte-identical to the record.
# (B) THE BATCH: oos_rerun.sh (T2 at the 58 origins + 2026Q2, then the unchanged scorer). Log: runs/rw_oos/batch.log.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01; RW=$REPO/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/fe_clones
source $REPO/auspac/aux/auspac_env.sh
OUT=$FE/runs/rw_oos_diag/nocut; mkdir -p $OUT; LOG=$OUT/diag.log
C=$SCR/nocut/AUSPAC; rm -rf $SCR/nocut; mkdir -p $C/archive
echo "(D) no-cut clone start $(date '+%F %T')" > $LOG
rsync -a --exclude '*.log' --exclude 'ledger/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
cp $REPO/archive/au_pac.mod $C/archive/; cp -R $REPO/archive/aux $C/archive/aux
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' "$REPO/research/$RD" "$C/research/$(dirname $RD)/"
done
( cd $C && unset AUSPAC_DATA_END AUSPAC_LAUNCH && "$AUSPAC_MATLAB" -batch "run('auspac/run_pilot.m')" > $OUT/pilot.log 2>&1 )
grep -h 'ABS reference year' $OUT/pilot.log | head -1 >> $LOG
grep -h '^PILOT GATE' $C/auspac/gates/pilot_gate_report.txt >> $LOG 2>/dev/null
if cmp -s $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod; then
  echo "(D) NO-CUT CLONE: joint BYTE-IDENTICAL to the record $(date '+%F %T')" >> $LOG
else
  echo "(D) NO-CUT CLONE: joint DIFFERS from the record ($(diff $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod | grep -c '^[<>]') lines) -- STOP $(date '+%F %T')" >> $LOG
  exit 1
fi
rm -rf $SCR/nocut $SCR/T2_2026Q2 $SCR/T2_2026Q3
echo "(B) batch start $(date '+%F %T')" >> $LOG
zsh $RW/tools/oos_rerun.sh
echo "(B) batch end $(date '+%F %T')" >> $LOG
