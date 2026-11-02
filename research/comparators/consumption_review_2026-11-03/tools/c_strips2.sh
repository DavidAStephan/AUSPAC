#!/bin/zsh
# c_strips.sh -- consumption review: R0 arms on the CT clone (joint = live record with comments stripped), each slow channel closed by a parameter override. Deviations are s1-s0 under the same override. Touches nothing live.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; G=$REPO/research/comparators/consumption_review_2026-11-03; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/cte/AUSPAC
ARMS=mon_100bp,fisc_1pct_rho09_ruleoff_neerw,costpush_1pct_ruleoff_neerw
LOG=$G/evidence/strips2.log; : > $LOG
for v in "RULE:au_taylor_rho=0.85,au_taylor_pi_r=0.152890,au_taylor_u_r=-0.051198" "WRULE:au_c_w=0,au_taylor_rho=0.85,au_taylor_pi_r=0.152890,au_taylor_u_r=-0.051198"; do L=${v%%:*}; ST=${v#*:}
  mkdir -p $G/evidence/$L/dump
  COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$G/evidence/$L COMPARM_SUFFIX=$L COMPARM_DUMP=$G/evidence/$L/dump COMPARM_SET="$ST" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $G/evidence/$L.log 2>&1
  echo "[$(date '+%H:%M:%S')] $L ($ST): $(tail -1 $G/evidence/$L/comparator_arms_report_$L.txt | cut -c1-100)" >> $LOG
done
echo "STRIPS DONE $(date '+%H:%M:%S')" >> $LOG
