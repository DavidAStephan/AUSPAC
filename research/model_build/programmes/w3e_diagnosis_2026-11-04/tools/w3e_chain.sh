#!/bin/zsh
# w3e_chain.sh -- W3e diagnosis + R407 (register §1.-1129): (1) the dump copy of the live PF gate (T* deviations of every variable); (2) the live PF gate
# alone under R407's 3e-3 bar (auspac/probes/run_pf_gates_only.m), which rewrites auspac/gates/pf_gates_auspac_report.txt. One MATLAB at a time; judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/w3e_diagnosis_2026-11-04; EV=$P/evidence; LOG=$EV/chain.log; : > $LOG
cd $REPO; source auspac/aux/auspac_env.sh
say() { echo "$*" >> $LOG; }
pgrep -f MATLAB > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
say "W3E CHAIN START $(date '+%m-%d %H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
python3 $P/tools/make_w3e_dump.py >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') (1) dump"
$AUSPAC_MATLAB -batch "run('$P/tools/run_w3e_dump.m')" > $EV/dump_run.log 2>&1
grep -h "W3E DUMP\|WALL W3e\|W3E-R WITNESS\|PF GATES (" $EV/dump_run.log $EV/w3e_gates_report.txt 2>/dev/null | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') (2) live PF gate under R407"
$AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/gates_run.log 2>&1
grep -h "run stamp\|WALL W\|W3E-R WITNESS\|AU_HH_COR    ec\|PF GATES (" auspac/gates/pf_gates_auspac_report.txt | cut -c1-200 >> $LOG
say "W3E CHAIN END $(date '+%m-%d %H:%M:%S')"
