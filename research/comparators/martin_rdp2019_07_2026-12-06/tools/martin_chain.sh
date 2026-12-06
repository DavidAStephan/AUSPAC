#!/bin/zsh
# martin_chain.sh -- programme RW (register §1.-1244), the principal 2026-12-06: overlay AUSPAC on MARTIN's responses (RDP 2019-07 graph data,
# references/rdp-2019-07-graph-data.xlsx). (0) the new OPTIONAL spec field 'extra' is inert: EXAMPLE_policy_rate (R0) re-run, its deviations.csv
# byte-identical to the committed one (STOP otherwise); (1) the 12 MARTIN specs, R0 first; out/ folders moved into evidence/ (Check SCN never sees them).
cd "$(dirname "$0")/../../../.." || exit 1
source auspac/aux/auspac_env.sh
D=research/comparators/martin_rdp2019_07_2026-12-06; EV=$D/evidence; LOG=$EV/martin_chain.log
echo "martin chain start $(date '+%F %T') model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)" > $LOG
zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/EXAMPLE_policy_rate.json > $EV/inert_EXAMPLE_policy_rate.log 2>&1
head -1 auspac/scenario/out/EXAMPLE_policy_rate/report.txt >> $LOG
if git diff --quiet -- auspac/scenario/out/EXAMPLE_policy_rate/deviations.csv; then echo "(0) INERT: EXAMPLE_policy_rate deviations.csv byte-identical to HEAD" >> $LOG
else echo "(0) NOT INERT: EXAMPLE_policy_rate deviations.csv differs from HEAD -- STOP" >> $LOG; exit 1; fi
for R in R0 MCE HY; do for K in mp fx hpfix hpflex; do
  N=MARTIN_${K}_$R; echo "(1) $N $(date '+%T')" >> $LOG
  zsh auspac/scenario/run_scenario.sh $D/specs/$N.json > $EV/$N.log 2>&1
  head -1 auspac/scenario/out/$N/report.txt >> $LOG 2>/dev/null
  rm -rf $EV/out_$N; mv auspac/scenario/out/$N $EV/out_$N 2>/dev/null
done; done
echo "martin chain end $(date '+%F %T')" >> $LOG
# re-run of MARTIN_hpfix_R0 (its first run failed in condition_path: two legs of unequal window length; the house-price leg now starts at Q1
# with a zero change, the same experiment)
if [[ ! -d $EV/out_MARTIN_hpfix_R0 ]]; then
  N=MARTIN_hpfix_R0; echo "(2) $N re-run $(date '+%T')" >> $LOG
  zsh auspac/scenario/run_scenario.sh $D/specs/$N.json > $EV/$N.log 2>&1
  head -1 auspac/scenario/out/$N/report.txt >> $LOG 2>/dev/null
  rm -rf $EV/out_$N; mv auspac/scenario/out/$N $EV/out_$N 2>/dev/null
  echo "martin chain re-run end $(date '+%F %T')" >> $LOG
fi
