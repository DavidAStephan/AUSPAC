#!/bin/zsh
# run_origin.sh TIER ORIGINS [OUTDIR]  -- E4/E5 of the dd forecast evaluation (register §1.-715; PREREG.md §2, §8).
#   TIER     T0 | T1 | T2
#   ORIGINS  YYYYQn, or a comma list (T0 only: one MATLAB session launches each origin with AUSPAC_LAUNCH)
#   OUTDIR   default research/forecasting/forecast_evaluation_2026-10-01/runs/${FE_RUNSET:-exante}/TIER[/ORIGIN]
# Env: FE_DATA=<dir>  use this data/ folder in the clone instead of a copy of the repo's (control C4's perturbed copy)
#      FE_LEGS=<file> conditional run (PREREG §10)     FE_KEEP=1 keep the clone     FE_SCRATCH clone root
# Every origin runs in a SCRATCH CLONE (auspac copied without logs/ledger, data copied, archive/au_pac.mod + archive/aux copied), so
# nothing in the main tree is written; the script proves it by comparing the main tree's model, database and calibration mtimes
# before and after. Judge a run by its walls.txt FE_DONE line and by the mtime of what it wrote, never by an exit code.
set -u
TIER=$1; ORGS=$2
REPO=/Users/davidstephan/Documents/AUSPAC
FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
M=/Applications/MATLAB_R2026a.app/bin/matlab
DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=${FE_SCRATCH:-/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/e89b6c86-858e-4907-a701-40f64d212f8c/scratchpad/fe_clones}
TAG=${TIER}_${ORGS//,/_}; TAG=${TAG:0:40}${FE_TAG:-}
if [[ "$ORGS" == *,* ]]; then OUT=${3:-$FE/runs/${FE_RUNSET:-exante}/$TIER}; else OUT=${3:-$FE/runs/${FE_RUNSET:-exante}/$TIER/$ORGS}; fi
C=$SCR/$TAG/AUSPAC
mkdir -p "$OUT"; OUT=${OUT:A}   # absolute: the script cds into the clone
caffeinate -i -w $$ &
mkdir -p "$OUT"
LOG=$OUT/run_origin.log; : > "$LOG"
say() { echo "$*" | tee -a "$LOG"; }
say "run_origin $TIER $ORGS | $(date '+%Y-%m-%d %H:%M:%S') | clone $C"
WITNESS="$REPO/auspac/data/dbase_updated.mat $REPO/auspac/model/consumption_joint.mod $REPO/auspac/parity/rebase_calibration.txt $REPO/auspac/gates/pilot_gate_report.txt $REPO/auspac/data/dbase.mat"
W0=$(stat -f '%m' ${=WITNESS} | tr '\n' ' ')

rm -rf "$SCR/$TAG"; mkdir -p "$C/archive"
rsync -a --exclude '*.log' --exclude 'ledger/' "${FE_SRC:-$REPO}/auspac/" "$C/auspac/"   # FE_SRC (RI.G, register §1.-796): a PATCHED source tree for a candidate row; unset = the live tree
[[ -n "${FE_SRC:-}" ]] && say "auspac source: FE_SRC=$FE_SRC (a candidate row, not the record)"
if [[ -n "${FE_DATA:-}" ]]; then cp -R "$FE_DATA" "$C/data"; say "data: FE_DATA=$FE_DATA"; else cp -R "$REPO/data" "$C/data"; fi
cp "$REPO/archive/au_pac.mod" "$C/archive/"; cp -R "$REPO/archive/aux" "$C/archive/aux"
# the frozen research artefacts the pilot reads (wages C-EQ snapshot, parity comparators, dh3/dh5 evidence) -- found by the first C1 run
# ROW DB7.3/DB4.1 (2026-10-09, register §1.-762): the three research folders moved at the §1.-733 reorganisation; the old names were still here, the
# clone lacked the frozen L35R report wages.m asserts on, and every T2 origin build aborted at the wages block (found re-running T2 2022Q2).
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' "$REPO/research/$RD" "$C/research/$(dirname $RD)/"
done
cd "$C"
T_START=$(date +%s)
FAIL=""

if [[ $TIER == T2 ]]; then
  say "== pilot (AUSPAC_DATA_END=$ORGS)"
  AUSPAC_DATA_END=$ORGS $M -batch "run('auspac/run_pilot.m')" > "$OUT/pilot.log" 2>&1
  GR=auspac/gates/pilot_gate_report.txt
  GM=$(stat -f '%m' $GR 2>/dev/null || echo 0)
  GV=$(grep -c '^PILOT GATE: ALL PASS' $GR 2>/dev/null)
  cp $GR "$OUT/pilot_gate_report.txt" 2>/dev/null
  ABL=$(grep -n 'PILOT: ABORTED' "$OUT/pilot.log" | head -1 | cut -d: -f1)
  S9L=$(grep -n '=== PILOT step 9' "$OUT/pilot.log" | head -1 | cut -d: -f1)
  if [[ $GM -le $T_START || $GV -ne 1 ]]; then FAIL="WALL1 pilot gate not ALL PASS or not fresh (mtime $GM, start $T_START)"; fi
  if [[ -n "$ABL" ]]; then
    if [[ -z "$S9L" || $ABL -lt $S9L ]]; then FAIL="WALL1 PILOT: ABORTED before step 9 (log line $ABL)"; else say "NOTE pilot aborted in step 9-10 (log line $ABL), after the gate"; fi
    grep -A6 'PILOT: ABORTED' "$OUT/pilot.log" | head -8 >> "$LOG"
  fi
  grep -n '^auspac_cut\|E3\|WALL 1 window' "$OUT/pilot.log" >> "$LOG" 2>/dev/null
  say "pilot: gate ALL PASS lines $GV, gate mtime $GM ${FAIL:+| $FAIL}"
fi

if [[ -z "$FAIL" && ( $TIER == T1 || $TIER == T2 ) ]]; then
  say "== re-fit (unconditional_close, UC_T=200, UC_ITERS=30)"
  CALF=auspac/parity/rebase_calibration.txt; CM0=$(stat -f '%m' $CALF)
  if [[ $TIER == T1 ]]; then LE="AUSPAC_LAUNCH=$ORGS"; else LE="AUSPAC_DATA_END=$ORGS"; fi
  env ${=LE} UC_T=200 UC_ITERS=30 $M -batch "addpath('$DYN'); dynare_config; r=fullfile(pwd,'auspac'); addpath(r); addpath([r '/parity']); addpath([r '/probes']); cd([r '/model']); unconditional_close" > "$OUT/uc.log" 2>&1
  CM1=$(stat -f '%m' $CALF)
  cp $CALF "$OUT/rebase_calibration.txt"; cp auspac/probes/unconditional_close_report.txt "$OUT/" 2>/dev/null
  CONV=$(python3 - "$CALF" <<'EOF'
import sys,re
s=open(sys.argv[1]).read()
g=lambda k: float(re.search(r'(?m)^'+k+r'=([-+0-9.eE]+)',s).group(1))
v=[abs(g('terminal_Y_GAP_pct')),abs(g('terminal_U_GAP_pp')),abs(g('terminal_YHAT_NM_DEM_x100'))]
print('1' if max(v)<0.005 else '0', ' '.join('%.6f'%x for x in v), 'passes', int(g('passes')))
EOF
)
  say "re-fit: calibration mtime $CM0 -> $CM1 | converged/terminal |Y| |U| |NM| : $CONV"
  if [[ $CM1 -le $T_START ]]; then FAIL="WALL2 re-fit did not write a fresh calibration"; elif [[ ${CONV%% *} != 1 ]]; then FAIL="WALL2 re-fit did not converge ($CONV)"; fi
fi

if [[ -z "$FAIL" ]]; then
  say "== forecast"
  if [[ $TIER == T2 ]]; then LE="AUSPAC_DATA_END=$ORGS"; else LE="FE_DUMMY=1"; fi
  env ${=LE} FE_ORIGIN=$ORGS FE_TIER=$TIER FE_OUT=$OUT FE_LEGS=${FE_LEGS:-} $M -batch "addpath('$FE/tools'); cd('auspac/model'); forecast_eval_origin" > "$OUT/fe.log" 2>&1
  grep '^forecast_eval_origin' "$OUT/fe.log" | tee -a "$LOG"
else
  say "FAILED: $FAIL"
  [[ "$ORGS" != *,* ]] && printf 'FE_DONE %s %s %s A WALL FAILED (%s)\n' $ORGS $TIER "$(date '+%Y-%m-%d %H:%M:%S')" "$FAIL" > "$OUT/walls.txt"
fi

W1=$(stat -f '%m' ${=WITNESS} | tr '\n' ' ')
if [[ "$W0" != "$W1" ]]; then say "⛔ MAIN TREE WRITTEN: witness mtimes changed ($W0 -> $W1)"; else say "main tree untouched (witness mtimes unchanged)"; fi
say "elapsed $(( $(date +%s) - T_START )) s"
[[ "${FE_KEEP:-0}" == 1 ]] || rm -rf "$SCR/$TAG"
