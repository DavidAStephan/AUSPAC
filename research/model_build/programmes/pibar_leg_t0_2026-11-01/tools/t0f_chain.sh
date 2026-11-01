#!/bin/zsh
# Tier 0 chain: t0f_make, control, three cumulative variants on every arm, single legs on the trend arms, the no-shock measure and the history test. R0 only. No model change.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/pibar_leg_t0_2026-11-01; T=$P/tools; EV=$P/evidence; LOG=$EV/chain.log
source $REPO/auspac/aux/auspac_env.sh; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
print "T0F CHAIN START $(date '+%H:%M:%S') blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod | cut -c1-12)" > $LOG
python3 $T/t0f_make.py >> $LOG 2>&1 || exit 1
rm -f $EV/dump.csv; cd $REPO/auspac/model
run() { # tag legs arms
  T0F_TAG=$1 T0F_LEGS=$2 LR_ARMS=$3 LR_REGIMES=R0 T0F_DUMP=$EV/dump.csv T0F_REPORT=$EV/lr_$1.txt $AUSPAC_MATLAB -batch "addpath('$DY'); addpath('$T'); t0f_lr" > $EV/run_$1.log 2>&1
  print "$1 done $(date '+%H:%M:%S') | $(grep -c 'T0F FP' $EV/run_$1.log) arms | worst FP $(grep 'T0F FP' $EV/run_$1.log | sed 's/.*change //' | sort -g | tail -1) | $(grep -h 'SUMMARY' $EV/lr_$1.txt | cut -c1-100)" >> $LOG
}
run V0 "" ""
run V1 M_NE ""
run V2 M_NE,M_E ""
run V3 M_NE,M_E,IB,IH,X,G ""
for l in M_E IB IH X G; do run S_$l $l eps_pibar_au,eps_pibar_perm; done
T0F_BASE=$EV/base_and_history.txt $AUSPAC_MATLAB -batch "addpath('$DY'); addpath('$T'); t0f_base" > $EV/run_base.log 2>&1
print "base $(tail -1 $EV/base_and_history.txt)" >> $LOG
print "T0F CHAIN END $(date '+%H:%M:%S') blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod | cut -c1-12)" >> $LOG
