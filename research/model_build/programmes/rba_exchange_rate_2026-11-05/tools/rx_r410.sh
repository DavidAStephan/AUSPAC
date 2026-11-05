#!/bin/zsh
# rx_r410.sh -- ruling R410 (register §1.-1132; PREREG_RX1.md Addendum A) on the RX1 clone: apply_R410 (the W3E-R second plant), re-run the PF gates ALONE (the
# screen's S6 leg), read the planted-control line and the token; ONLY IF the control FIRES and the token is WALLS MISS: the landing chain rx_land.sh. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/rba_exchange_rate_2026-11-05
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rx/AUSPAC; EV=$P/evidence/r410; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "R410 CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "R410 CHAIN START $(date '+%m-%d %H:%M:%S') | clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod) | live $(git -C $REPO hash-object $REPO/auspac/model/consumption_joint.mod)"
python3 $P/tools/apply_R410.py --root $C >> $LOG 2>&1 || stop "apply_R410"
( cd $C && env PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/pfg.log 2>&1 )
cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/pf_gates_auspac_report_r410.txt
grep -hE "WITNESS-NEG|W3E-R WITNESS \(|WALL W|^PF GATES" $EV/pf_gates_auspac_report_r410.txt | cut -c1-300 >> $LOG
grep -q "WITNESS-NEG.*: FIRES" $EV/pf_gates_auspac_report_r410.txt || stop "the planted control does not fire with either plant: (a) FAILED"
grep -q "^PF GATES (auspac, §6.5 PF half): WALLS MISS" $EV/pf_gates_auspac_report_r410.txt || stop "PF token is not WALLS MISS"
say "R410 CHAIN: CONTROL FIRES, token WALLS MISS -- launching rx_land.sh $(date '+%H:%M:%S')"
zsh $P/tools/rx_land.sh
say "R410 CHAIN: rx_land.sh returned $? $(date '+%H:%M:%S')"
