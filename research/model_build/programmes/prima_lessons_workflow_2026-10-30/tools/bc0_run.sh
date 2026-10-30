#!/bin/zsh
# BC0: the Prima family alone, into evidence/bc0 (never the record's CSV). Usage: bc0_run.sh <regimes> <suffix>
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/prima_lessons_workflow_2026-10-30
M=${AUSPAC_MATLAB:-/Applications/MATLAB_R2026a.app/bin/matlab}; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
DUMP=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/bc0_dump
mkdir -p $P/evidence/bc0 $DUMP
cd $REPO
COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_OUTDIR=$P/evidence/bc0 COMPARM_DUMP=$DUMP \
COMPARM_ONLY=mon_100bp,prima_dem_cons_1gdp,prima_dem_hous_1gdp,prima_dem_exp_1gdp,prima_en_2q,prima_en_8q,prima_pop_1pct \
  $M -batch "addpath('$DYN'); addpath('$HERE'); cd('$REPO/auspac/model'); comparator_arms_probe" > $P/evidence/bc0/run_$2.log 2>&1
echo "BC0 RUN $2 END $(date '+%H:%M')"; grep -E "^(R0|MCE|HY) |NORM|ABSENT|FAILED" $P/evidence/bc0/comparator_arms_report_$2.txt | cut -c1-200
