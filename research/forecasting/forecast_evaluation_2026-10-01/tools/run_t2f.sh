#!/bin/zsh
# run_t2f.sh -- T2-F (PREREG amendment A1): origins that pass T2 keep their T2 run (copied); an origin that FAILED T2 after its pilot gate
# passed (walls 2 or 5: the backward solver) is re-run on its kept T2 clone with AUSPAC_SOLVE_ALGO=9 for the re-fit and the forecast.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/e89b6c86-858e-4907-a701-40f64d212f8c/scratchpad/fe_clones
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
caffeinate -i -w $$ &
LOG=$FE/runs/exante_F/batch.log; mkdir -p $FE/runs/exante_F/T2
ORGS=($@); (( ${#ORGS} )) || ORGS=($(python3 -c "import sys; sys.path.insert(0,'$FE/tools'); import score; print(' '.join(score.origins_all()))"))
for O in $ORGS; do
  SRC=$FE/runs/exante/T2/$O; OUT=$FE/runs/exante_F/T2/$O; C=$SCR/T2_$O/AUSPAC
  if grep -q 'WALLS PASS' $SRC/walls.txt 2>/dev/null; then rm -rf $OUT; cp -R $SRC $OUT; echo "$(date '+%F %T') $O T2 pass (copied)" >> $LOG; continue; fi
  # eligible: the masked-Newton signature in the failing stage, and the pilot reached the gate (step 8)
  if [[ ! -d $C ]] || ! grep -q '=== PILOT step 8' $SRC/pilot.log 2>/dev/null || ! cat $SRC/pilot.log $SRC/uc.log $SRC/fe.log 2>/dev/null | grep -q 'Newton failed'; then
    echo "$(date '+%F %T') $O not eligible (no solver signature, pilot did not reach the gate, or no clone)" >> $LOG; continue; fi
  rm -rf $OUT; mkdir -p $OUT
  cp $REPO/auspac/probes/unconditional_close.m $C/auspac/probes/unconditional_close.m; cp $REPO/auspac/gates/pilot_gate.m $C/auspac/gates/pilot_gate.m
  T0=$(date +%s)
  ABL=$(grep -n 'PILOT: ABORTED' $SRC/pilot.log | head -1 | cut -d: -f1); S9L=$(grep -n '=== PILOT step 9' $SRC/pilot.log | head -1 | cut -d: -f1)
  GATEFAIL=0; grep -q '^PILOT GATE: ALL PASS' $SRC/pilot_gate_report.txt 2>/dev/null || GATEFAIL=1
  [[ -n "$ABL" && ( -z "$S9L" || $ABL -lt ${S9L:-0} ) ]] && GATEFAIL=1
  if [[ $GATEFAIL == 1 ]]; then
    (cd $C && AUSPAC_SOLVE_ALGO=9 AUSPAC_DATA_END=$O $M -batch "run('auspac/gates/run_gate_only.m')" > $OUT/gate.log 2>&1)
    GR=$C/auspac/gates/pilot_gate_report.txt; cp $GR $OUT/pilot_gate_report.txt 2>/dev/null
    if [[ $(stat -f %m $GR) -le $T0 ]] || ! grep -q '^PILOT GATE: ALL PASS' $GR; then echo "FE_DONE $O T2 $(date '+%F %T') A WALL FAILED (T2-F gate not ALL PASS / not fresh)" > $OUT/walls.txt; echo "$(date '+%F %T') $O T2-F: gate failed" >> $LOG; continue; fi
  else cp $SRC/pilot_gate_report.txt $OUT/; fi
  (cd $C && AUSPAC_SOLVE_ALGO=9 AUSPAC_DATA_END=$O UC_T=200 UC_ITERS=30 $M -batch "addpath('$DYN'); dynare_config; r=fullfile(pwd,'auspac'); addpath(r); addpath([r '/parity']); addpath([r '/probes']); cd([r '/model']); unconditional_close" > $OUT/uc.log 2>&1)
  CAL=$C/auspac/parity/rebase_calibration.txt; cp $CAL $OUT/
  CONV=$(python3 -c "
import re;s=open('$CAL').read();g=lambda k: abs(float(re.search(r'(?m)^'+k+r'=([-+0-9.eE]+)',s).group(1)))
print(int(max(g('terminal_Y_GAP_pct'),g('terminal_U_GAP_pp'),g('terminal_YHAT_NM_DEM_x100'))<0.005))")
  if [[ $(stat -f %m $CAL) -le $T0 || $CONV != 1 ]]; then echo "FE_DONE $O T2 $(date '+%F %T') A WALL FAILED (T2-F re-fit fresh/converged: $CONV)" > $OUT/walls.txt
  else (cd $C && AUSPAC_SOLVE_ALGO=9 AUSPAC_DATA_END=$O FE_ORIGIN=$O FE_TIER=T2 FE_OUT=$OUT $M -batch "addpath('$FE/tools'); cd('auspac/model'); forecast_eval_origin" > $OUT/fe.log 2>&1); fi
  echo "$(date '+%F %T') $O T2-F: $(tail -1 $OUT/walls.txt | cut -c1-120)" >> $LOG
done
echo "T2-F done $(date '+%F %T')" >> $LOG
