#!/bin/zsh
# Tier 0 chain, R0 only, no model change: control, row A, row B, both, on all 16 long-run arms.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/belief_gap_rows_2026-11-01; T=$P/tools; EV=$P/evidence; LOG=$EV/chain.log
source $REPO/auspac/aux/auspac_env.sh; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
print "T0H CHAIN START $(date '+%H:%M:%S') blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod | cut -c1-12)" >> $LOG
python3 $T/t0h_make.py >> $LOG 2>&1 || exit 1
cd $REPO/auspac/model
run() { # tag rows
  T0H_TAG=$1 T0H_ROWS=$2 LR_ARMS= LR_REGIMES=R0 T0H_DUMP=$EV/dump.csv T0F_REPORT=$EV/lr_$1.txt $AUSPAC_MATLAB -batch "addpath('$DY'); addpath('$T'); t0h_lr" > $EV/run_$1.log 2>&1
  print "$1 done $(date '+%H:%M:%S') | $(grep -c 'T0H FP' $EV/run_$1.log) arms | worst FP $(grep 'T0H FP' $EV/run_$1.log | sed 's/.*change //' | sort -g | tail -1) | $(grep -h 'SUMMARY' $EV/lr_$1.txt | cut -c1-100)" >> $LOG
}
case "$1" in
  addendum) run VD D; run VE DB ;;
  wage) run VF AD ;;
  wage3) run VG ADB ;;
  *) rm -f $EV/dump.csv; run V0 ""; run VA A; run VB B; run VC AB ;;
esac
print "T0H CHAIN END $(date '+%H:%M:%S') blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod | cut -c1-12)" >> $LOG
