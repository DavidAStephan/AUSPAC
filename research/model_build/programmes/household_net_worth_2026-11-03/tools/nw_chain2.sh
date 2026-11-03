#!/bin/zsh
# nw_chain2.sh -- row NW + the income-reference fix + item 5 (apply_NW_ref.py) on the NW clone (apply_NW.py already applied): syntax -> ROW SCREEN -> R0 arms.
# The class table and scoreboard are left to the landing battery (lean). Touches nothing live. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/household_net_worth_2026-11-03; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/nw; C=$SCR/AUSPAC; EV=$P/evidence/clone2; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "NW CHAIN2: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
ARMS=mon_100bp,fisc_1pct_rho09_ruleoff_neerw,costpush_1pct_ruleoff_neerw,prod_1pct_phased_ruleoff_neerw
say "NW CHAIN2 START $(date '+%m-%d %H:%M:%S')"
grep -q "au_kappa_nwy" $C/auspac/blocks/fiscal.mod || stop "the clone does not carry apply_NW.py"
python3 $P/tools/apply_NW_ref.py --root $C >> $LOG 2>&1 || stop "apply_NW_ref"
$M -batch "r=checkcode('$C/auspac/model/apply_income_ratio_gap.m','-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%d %s\n',e(j).line,e(j).message); end; fprintf('SYNTAX CHECK: %d issue(s)\n',numel(e));" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check"
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_RECORD_CT=$P/evidence/clone/record_class_table.txt zsh auspac/run_screen.sh NWR > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null
grep -h "ROW NW: res_AU_WEALTH" $C/auspac/ledger/logs/*.log $EV/screen.log 2>/dev/null | tail -2 >> $LOG
grep -qE "ROW SCREEN NWR: (PASS|STOP at S6)" $EV/screen.log || stop "the screen did not reach S6 (read screen.log)"
mkdir -p $SCR/arms2/dump
COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$SCR/arms2 COMPARM_SUFFIX=NW2 COMPARM_DUMP=$SCR/arms2/dump COMPARM_SET="" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $EV/arms.log 2>&1
say "[$(date '+%H:%M:%S')] arms: $(tail -1 $SCR/arms2/comparator_arms_report_NW2.txt | cut -c1-80)"
cp $C/auspac/model/consumption_joint.mod $SCR/nw2_joint.mod; say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
say "NW CHAIN2: DONE $(date '+%H:%M:%S')"
