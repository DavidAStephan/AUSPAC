#!/bin/zsh
# rv_w2_r0_diag.sh -- BATCH RV without row WK failed wall W2 on the price expectation state at a screen-grade read (late/peak 0.019, wall 0.01), and the
# monetary shock's consumption deviation at Q190 is ten times the record's. Which row leaves the late tail? R0 first (a minute a variant): the paths
# of eight variables after the +100 bp shock to Q190, in the DEV WORKSPACE, the rows switched off one at a time. A read.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv
S=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad; BASE=$S/rv3_candidate_joint.mod; J=$WS/auspac/model/consumption_joint.mod
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
[ "$(git hash-object $BASE | cut -c1-12)" = 5949306f3c01 ] || { say "STOP: the base is not the three-row candidate"; exit 1; }
run() {   # $1 label, $2 RK switch ('' or 0), rest: variant options
    lab=$1; rk=$2; shift 2
    python3 $P/tools/a3/rv_variant_joint.py $BASE $J "$@" || exit 1
    ( cd $WS/auspac/model; env AUSPAC_REBASE_RPK=$rk SD_IMP=$LIVE/auspac/probes/class_table_report.txt SD_CERTS=eps_i SD_VARS=AU_HH_COR,AU_PQ_NM,AU_NFA_GDP,AU_PH_GAP,AU_S_GAP,AU_Y_GAP,AU_U_GAP,AU_IH SD_Q=8,40,100,150,190 SD_OUT=$EV/w2r0_$lab.txt \
        $AUSPAC_MATLAB -batch "addpath('$WS/auspac'); addpath(auspac_paths('dynare')); addpath('$P/tools/a3'); shock_dump_probe" > $EV/w2r0_$lab.log 2>&1 )
    say "$lab ($*; RK switch '$rk'): $(tail -1 $EV/w2r0_$lab.txt)"; sed -n '/^== /,$p' $EV/w2r0_$lab.txt | grep -v DONE | cut -c1-90
}
run three ''
run noRK 0
run noNR '' nr_off
run noPHT '' pht_off
run none 0 nr_off pht_off
run four '' wk_on
cp $BASE $J; say "the workspace joint is the three-row candidate again ($(git hash-object $J | cut -c1-12))"
say "RV W2 R0 DIAG END"
