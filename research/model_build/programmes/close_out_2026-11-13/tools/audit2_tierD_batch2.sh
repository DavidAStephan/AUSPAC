#!/bin/zsh
# audit2_tierD_batch2.sh -- audit 2 (2026-11-15): equation-level dev-tier reads (tools/dev_patch_audit2.py, AUDIT2_ROWS), R0, in turn.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/audit2
cd $REPO
run() {   # label, DEV_SET, AUDIT2_ROWS (may be empty)
  pgrep -f MATLAB_R2026a > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
  if [ -n "$3" ]; then DEV_SKIP_LR=1 DEV_SET="$2" AUDIT2_ROWS="$3" DEV_PATCH=$P/tools/dev_patch_audit2.py caffeinate -dims zsh auspac/run_dev.sh $1 > $EV/tierD_$1.txt 2>&1
  else DEV_SKIP_LR=1 DEV_SET="$2" DEV_PATCH= caffeinate -dims zsh auspac/run_dev.sh $1 > $EV/tierD_$1.txt 2>&1; fi
  echo "[$(date '+%H:%M:%S')] $1 ($2 | $3): $(grep 'R0 SCREEN DIFF' $EV/tierD_$1.txt)"
}
run G2a "" "G2"
run G23a "" "G2,G3"
run B4a "" "B4"
run A5a "" "A5"
run B1b "au_pq_rer=0.0013" ""
run F26a "" "F2,F6"
echo "BATCH2 END $(date '+%H:%M:%S')"
