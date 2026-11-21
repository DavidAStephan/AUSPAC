#!/bin/zsh
# fq_check.sh -- ROW FQ follow-up (2026-11-19): (1) in the FQ workspace as the test left it: the no-shock path with the switch ON run twice
# (is it repeatable?) and the mining-trend extra arm at four weights (the test's call lacked the probes path); (2) a fresh sync of the live tree
# (no row) and the record's own no-shock path, to say which of the test's two paths is the model before the row. Evidence evidence/a3/fq/.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/fq
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
grep -q X_AU_QMREF $WS/auspac/model/consumption_joint.mod || { say "STOP: the workspace is not the FQ tree"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
NDV="AU_FEER_L,AU_S_BAR,AU_S_GAP,AU_NFA_GDP,AU_YER,AU_HH_COR,AU_PI_AU,AU_U_GAP,AU_ABS_L,AU_PCOM_BAR"
ND() { ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS ND_T=200 ND_VARS=$NDV ND_SET="$2" ND_OUT=$EV/$1.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); noshock_dump" > $EV/$1.log 2>&1 ); say "$1: $(grep -c NOSHOCK_DUMP $EV/$1.log) done | NFA $(grep AU_NFA_GDP $EV/$1.txt | awk '{print $2, $6, $NF}')"; }
ND fq_on_again ""
ND fq_off_again "au_feer_qm_on=0"
for W in 1 0.5 0.25 0; do
  ( cd $WS/auspac/model && env EXTRA_ARMS=eps_qm_trend EXTRA_SET="au_feer_qm=$W" EXTRA_OUT=$EV/qm_trend_w$W.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/qm_trend_w$W.log 2>&1 )
  say "weight $W: $(grep -c . $EV/qm_trend_w$W.txt 2>/dev/null) report lines"
done
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cmp -s $LIVE/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod && say "workspace = live tree"
ND record_noshock ""
say "FQ CHECK END"
