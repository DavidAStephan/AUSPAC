#!/bin/zsh
# xs4_integral_only.sh -- STEP 2 (2026-11-28): on row LG's joint, the commodity slower-part leg and the world-demand leg off as well, so the equilibrium
# target-growth offset) where the record UFF1 has all six PASS. Which part? In the DEV WORKSPACE only (the live tree is read, never written but
# for evidence/): the joint's own switch is set to 0 in the workspace copy (pf_exhibit_setup regenerates the MCE variant from it and keys its
# cache on its bytes) and the forward walls run alone. No pilot, no recalibration: a screen-grade read against XN3's own run.
#   XS4  exchange rate carries the commodity trend, the trade part and the leaky integral only. Forward walls alone, dev workspace.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
REC=$EV/LGL1_pf_gates.txt
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
J=$WS/auspac/model/consumption_joint.mod
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
say "workspace synced from the live tree; joint $(git hash-object $J | cut -c1-12)"
[[ $(grep -c "^au_wd_on = 1;" $J) == 1 && $(grep -c "^au_pcib_theta = 0.185552;" $J) == 1 && $(grep -c "^au_ga_on = 0;" $J) == 1 && $(grep -c "^au_pd_on = 0;" $J) == 1 ]] || { say "STOP: the joint is not row LG's"; exit 1; }
sed -i '' -e "s/^au_wd_on = 1;/au_wd_on = 0;/" -e "s/^au_pcib_theta = 0.185552;/au_pcib_theta = 0;/" $J
say "XS4: INTEGRAL ONLY, all four calibrated legs off ($(grep -E "^au_(ga|pd|wd|em)_on|^au_pcib_theta" $J | cut -c1-18 | tr "\n" " ")); joint $(git hash-object $J | cut -c1-12)"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/XS4_pfg.log 2>&1 )
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/XS4_pf_gates.txt
say "XS4 walls (run stamp $(grep -m1 'run stamp' $EV/XS4_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/XS4_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/XS4_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep -E "W3E-R WITNESS \(v2|^PF GATES" $EV/XS4_pf_gates.txt | cut -c1-220
say "XS4 screen reader: $(python3 $LIVE/auspac/aux/screen_w3e_read.py $EV/XS4_pf_gates.txt $REC 2>&1 | tail -1 | cut -c1-260)"
say "XN W3E STRIP END"
