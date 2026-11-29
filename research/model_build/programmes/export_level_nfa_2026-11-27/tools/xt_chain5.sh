#!/bin/zsh
# xt_chain5.sh -- ruling R492 (the materiality floor in W3E-R): (1) the PF gates alone on the LIVE landed model; (2) the forward solve's walls (XT11) with the
# planted wedge restated for its closure. One MATLAB at a time.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
cd $LIVE; source auspac/aux/auspac_env.sh
( caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/R492_live_pfg.log 2>&1 )
cp auspac/gates/pf_gates_auspac_report.txt $EV/R492_live_pf_gates.txt
echo "[$(date '+%m-%d %H:%M')] LIVE: $(grep -m1 'run stamp' $EV/R492_live_pf_gates.txt) | $(grep -E 'WALL W1 |WALL W2 |WALL W3e|^PF GATES' $EV/R492_live_pf_gates.txt | tr '\n' '|' | cut -c1-260)"
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1|W3E-R SMALL|W3E-R NC-R|W3E-R WITNESS" $EV/R492_live_pf_gates.txt | cut -c1-230
grep -n "ABORTED" $EV/R492_live_pfg.log | head -3
XT_K=-40.63519675 zsh $P/tools/xt_fwd_walls.sh XT11
grep -E "W3E-R SMALL|W3E-R NC-R|XT PLANT" $EV/XT11_pf_gates.txt $EV/XT11_pfg.log | sort -u | cut -c1-260 | head
echo "XT CHAIN5 END"
