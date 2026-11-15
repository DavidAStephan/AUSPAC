#!/bin/zsh
# a1_landing_chain.sh -- batch A1 (rows A1 and GA3; specs/ROW_A1.md), 2026-11-15, the principal: "implement what you recommend on those decisions": ONE light battery, then the short landing tail,
# then two READS on the landed model: wall W1 alone (tools/w1_only.m) and row GA's sustained-spending control in R0
# (tools/comparator_arms_probe_x.m). One MATLAB at a time; every leg is judged by its own token, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; E=$P/evidence; TAG=YTL1
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f MATLAB_R2026a > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
echo "CHAIN START $(date '+%m-%d %H:%M:%S')"
caffeinate -dims zsh auspac/run_light.sh $TAG > $E/$TAG.out 2>&1
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || { echo "LIGHT BATTERY DID NOT CONVERGE -- TAIL NOT RUN $(date '+%H:%M:%S')"; tail -5 auspac/ledger/logs/$TAG.light.txt; exit 0; }
echo "LIGHT OK $(date '+%H:%M:%S')"; cat auspac/ledger/logs/$TAG.light.txt
caffeinate -dims zsh $P/tools/co_landing_tail.sh; cp $E/t3_close/landing_tail.log $E/t3_close/landing_tail_$TAG.log; cp $E/t3_close/sweep.txt $E/t3_close/sweep_${TAG}_tail.txt
echo "TAIL DONE $(date '+%H:%M:%S')"; tail -25 $E/t3_close/landing_tail.log
( cd auspac/model && env PF_SETUP_CACHE=1 W1_OUT=$E/W1_only_$TAG.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$REPO/auspac'); addpath('$P/tools'); w1_only" > $E/W1_only_$TAG.log 2>&1 )
echo "W1 $(date '+%H:%M:%S')"; cat $E/W1_only_$TAG.txt 2>/dev/null
mkdir -p $E/gsus_$TAG
( cd auspac/model && env COMPARM_ONLY=fisc_1pct_sustained_endo COMPARM_REGIMES=R0 COMPARM_OUTDIR=$E/gsus_$TAG COMPARM_SUFFIX=landed caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); comparator_arms_probe_x" > $E/gsus_$TAG/run.log 2>&1 )
echo "SUSTAINED-G CONTROL $(date '+%H:%M:%S')"; tail -3 $E/gsus_$TAG/comparator_arms_report_landed.txt 2>/dev/null | cut -c1-220
echo "CHAIN END $(date '+%m-%d %H:%M:%S')"
