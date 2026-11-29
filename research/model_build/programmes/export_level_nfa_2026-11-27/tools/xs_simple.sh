#!/bin/zsh
# xs_simple.sh <label> "<name=value,...>" -- STEP 2b (2026-11-28, the principal: "a simpler specification that might fail slightly on some legs"):
# simpler equilibrium real exchange rates, forward walls alone in the DEV WORKSPACE, parameters rewritten in the workspace joint (screen-grade:
# no pilot, no recalibration; a change of au_theta_rer_com moves the level of AU_S_BAR at launch, so the no-shock path is not the record's).
# cache on its bytes) and the forward walls run alone. No pilot, no recalibration: a screen-grade read against XN3's own run.
#   $LAB  exchange rate carries the commodity trend, the trade part and the leaky integral only. Forward walls alone, dev workspace.
set -u
LAB=$1; SETS=$2
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
REC=$EV/LGL1_pf_gates.txt
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
J=$WS/auspac/model/consumption_joint.mod
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
say "workspace synced from the live tree; joint $(git hash-object $J | cut -c1-12)"
typeset -A OLD; OLD=(au_theta_rer_com "0.214" au_pcib_theta "0.185552" au_wd_on "1" au_em_a "1.0" au_theta_feer "0.5894640047284505" au_pcib_rho "0.944")
for kv in ${(s:,:)SETS}; do n=${kv%%=*}; v=${kv#*=}; [[ $(grep -c "^$n = ${OLD[$n]};" $J) == 1 ]] || { say "STOP: $n is not ${OLD[$n]} in the joint"; exit 1; }; sed -i '' "s/^$n = ${OLD[$n]};/$n = $v;/" $J; done
say "$LAB: $SETS ($(grep -E "^au_(theta_rer_com|pcib_theta|wd_on|em_a|theta_feer) =" $J | cut -d';' -f1 | tr "\n" ";")); joint $(git hash-object $J | cut -c1-12)"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${LAB}_pfg.log 2>&1 )
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${LAB}_pf_gates.txt
say "$LAB walls (run stamp $(grep -m1 'run stamp' $EV/${LAB}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${LAB}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${LAB}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep -E "W3E-R WITNESS \(v2|^PF GATES" $EV/${LAB}_pf_gates.txt | cut -c1-220
say "$LAB screen reader: $(python3 $LIVE/auspac/aux/screen_w3e_read.py $EV/${LAB}_pf_gates.txt $REC 2>&1 | tail -1 | cut -c1-260)"
say "XN W3E STRIP END"
