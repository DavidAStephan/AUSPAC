#!/bin/zsh
# ct_chain3.sh -- TEST ROW CT, variant E: income-only PV and au_c_tg = 0 set at the BUILD (the two trading-gain terms out of the target, re-based, not a parameter switch): the FW clone -> apply -> ROW SCREEN -> arms -> three-regime class table -> scoreboard read. Touches nothing live. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/consumption_target_test_2026-11-02; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad; FWC=$SCR/fw/AUSPAC; C=$SCR/cte/AUSPAC
EV=$P/evidence/cloneE; mkdir -p $EV/E/dump; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "CTE CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
ARMS=oil_10pct_8q_ruleoff_neerw,oil_10pct_sustained_fxfix_neerw,mon_100bp,fisc_1pct_rho09_ruleoff_neerw,wdr_1pct_rho09_ruleoff_neerw,fx_10pct_8q_ruleoff,costpush_1pct_ruleoff_neerw,prod_1pct_phased_ruleoff_neerw
say "CTE CHAIN START $(date '+%m-%d %H:%M:%S') | swap $(sysctl -n vm.swapusage)"
[ -f $FWC/auspac/auspac_fuel_lookup.m ] || stop "no FW clone"
rm -rf $SCR/cte; mkdir -p $SCR/cte; cp -R $FWC $C
(cd $C && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m fw >/dev/null 2>&1)
cp $C/auspac/model/consumption_joint.mod $EV/fw_joint.mod; cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
python3 $P/apply_CT.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
sed -i '' "s/au_c_tg = 1;   \/\/ ROW DH5.2/au_c_tg = 0;   \/\/ TEST ROW CT variant E, ROW DH5.2/" $C/auspac/model/apply_tg_income.m; grep -q "au_c_tg = 0;" $C/auspac/model/apply_tg_income.m || stop "tg sed"
CHG=$(cd $C && git diff --name-only -- '*.m'; cd $C && git ls-files -o --exclude-standard -- '*.m'); CHG=$(echo "$CHG" | sed "s#^#$C/#" | paste -sd, -)
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax"
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh CTE > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null; cp $C/auspac/parity/rebase_calibration.txt $EV/ 2>/dev/null
cp $C/auspac/model/consumption_joint.mod $EV/ct_joint.mod; say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
grep -q "ROW SCREEN CTE: PASS" $EV/screen.log || say "SCREEN DID NOT PASS -- arms still run for the read"
for v in "E:"; do L=${v%%:*}; ST=${v#*:}
  COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$EV/$L COMPARM_SUFFIX=$L COMPARM_DUMP=$EV/$L/dump COMPARM_SET="$ST" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $EV/$L.log 2>&1
  say "[$(date '+%H:%M:%S')] arms $L: $(tail -1 $EV/$L/comparator_arms_report_$L.txt | cut -c1-80)"
done
say "---- $(date '+%H:%M:%S') class table, three regimes"
( cd $C && $M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/class_table.log 2>&1 ); cp $C/auspac/probes/class_table_report.txt $EV/ct_class_table.txt
grep -h "CLASS TABLE PROBE" $EV/ct_class_table.txt | tail -1 | cut -c1-160 >> $LOG
( cd $C && python3 auspac/aux/check_three_regime.py > $EV/three_regime.txt 2>&1 ); grep -E "^ *D[0-9]'?:|SCOREBOARD:" $EV/three_regime.txt | cut -c1-200 >> $LOG
say "CTE CHAIN: DONE $(date '+%H:%M:%S')"
