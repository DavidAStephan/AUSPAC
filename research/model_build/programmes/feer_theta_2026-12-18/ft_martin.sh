#!/bin/zsh
# ft_martin.sh -- the 12 MARTIN overlay runs on FTL1 (joint c29f29fc0bbb, register 1.-1257), from hours_mkt/hm_tail.sh's MARTIN loop,
# then make_martin_overlay.py and its check. One MATLAB at a time; each run judged by its report's first line.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
EV=$REPO/research/model_build/programmes/feer_theta_2026-12-18/evidence; LOG=$EV/ft_martin.log
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" >> $LOG; }
say "MARTIN START | model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
D=research/comparators/martin_rdp2019_07_2026-12-06; MEV=$D/evidence
for R in R0 MCE HY; do for K in mp fx hpfix hpflex; do
  N=MARTIN_${K}_$R
  caffeinate -ims zsh auspac/scenario/run_scenario.sh $D/specs/$N.json > $MEV/$N.log 2>&1
  say "$N: $(head -1 auspac/scenario/out/$N/report.txt 2>/dev/null | cut -c1-140)"
  [ -d auspac/scenario/out/$N ] && { rm -rf $MEV/out_$N; mv auspac/scenario/out/$N $MEV/out_$N; }
done; done
python3 documentation/rdp/tools/make_martin_overlay.py > $EV/martin_overlay.out 2>&1; say "make_martin_overlay exit $?: $(tail -1 $EV/martin_overlay.out | cut -c1-160)"
say "$(python3 documentation/rdp/tools/make_martin_overlay.py --check 2>&1 | grep -E '^CHECK MARTIN-OVERLAY' | cut -c1-200)"
say "MARTIN END"
