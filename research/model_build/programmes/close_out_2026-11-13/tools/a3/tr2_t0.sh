#!/bin/zsh
# tr2_t0.sh -- BATCH TR2 Tier 0 for the two PAC hosts (tools/a3/tr_pac_t0.m) in the dev workspace: sync, then the dwelling and the mining host, one
# MATLAB at a time. Nothing in the live tree is written but evidence (evidence/a3/tr2/). Judged by each report's token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/tr2; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
for h in ${=TR2_HOSTS:-dwelling mining}; do
  caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$P/tools/a3'); tr_pac_t0('$EV/tr_pac_t0_$h.txt', '$WS/auspac', '$h')" > $EV/tr_pac_t0_$h.log 2>&1
  say "$h: $(grep -c "TR2 PAC T0 ($h): DONE" $EV/tr_pac_t0_$h.txt) token(s); $(grep -E 'CONTROL|C-H|C-V' $EV/tr_pac_t0_$h.txt | cut -c1-150 | tr '\n' ' ')"
done
say "TR2 T0 END"
