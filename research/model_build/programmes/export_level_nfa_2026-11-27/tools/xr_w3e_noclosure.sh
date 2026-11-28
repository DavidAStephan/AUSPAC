#!/bin/zsh
# xn_w3e_strip.sh -- ROW XN, chain XN3: wall W3e FAILED on two hosts (AU_HH_COR rho2 1.00000, AU_PQ_NM rho1 = rho2 = 1.00000, a constant
# target-growth offset) where the record UFF1 has all six PASS. Which part? In the DEV WORKSPACE only (the live tree is read, never written but
# for evidence/): the joint's own switch is set to 0 in the workspace copy (pf_exhibit_setup regenerates the MCE variant from it and keys its
# cache on its bytes) and the forward walls run alone. No pilot, no recalibration: a screen-grade read against XN3's own run.
#   XS2  without B1 (au_nfx_on = 0): A3 and A2 only
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
REC=$EV/XN_record_pf_gates.txt
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
J=$WS/auspac/model/consumption_joint.mod
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
say "workspace synced from the live tree; joint $(git hash-object $J | cut -c1-12)"
for n in au_ga_on au_pd_on au_wd_on au_em_on; do [[ $(grep -c "^$n = 1;" $J) == 1 ]] || { say "STOP: $n"; exit 1; }; done; [[ $(grep -c '^au_pcib_theta = 0.185552;' $J) == 1 ]] || { say 'STOP: au_pcib_theta'; exit 1; }
for n in au_ga_on au_pd_on au_wd_on au_em_on; do sed -i '' "s/^$n = 1;/$n = 0;/" $J; done; sed -i '' 's/^au_pcib_theta = 0.185552;/au_pcib_theta = 0;/' $J
say "XS2: au_nfx_on = 0 in the workspace joint ($(grep '^au_nfx_on' $J | cut -c1-20)); joint $(git hash-object $J | cut -c1-12)"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/XS2_pfg.log 2>&1 )
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/XS2_pf_gates.txt
say "XS2 walls (run stamp $(grep -m1 'run stamp' $EV/XS2_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/XS2_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/XS2_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep -E "W3E-R WITNESS \(v2|^PF GATES" $EV/XS2_pf_gates.txt | cut -c1-220
say "XS2 screen reader: $(python3 $LIVE/auspac/aux/screen_w3e_read.py $EV/XS2_pf_gates.txt $REC 2>&1 | tail -1 | cut -c1-260)"
say "XN W3E STRIP END"
