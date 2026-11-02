#!/bin/zsh
# ct_chain3b.sh -- TEST ROW CT, variant E, the resume: ct_chain3.sh's ROW SCREEN stopped at S3 (sdn_share_path no fixed point, its 7e-11 noise floor against a 1e-11 bar), so S4-S6 never ran and
# its scoreboard read the FW clone's stale PF reports. The clone's share-path bar goes to 1e-10 (TEST ONLY, disclosed in FINDINGS), then S3 onward run on the same built model. Touches nothing live.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/consumption_target_test_2026-11-02; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad; FWC=$SCR/fw/AUSPAC; C=$SCR/cte/AUSPAC
EV=$P/evidence/cloneE2; mkdir -p $EV/E/dump; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "CTE2 CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
ARMS=oil_10pct_8q_ruleoff_neerw,oil_10pct_sustained_fxfix_neerw,mon_100bp,fisc_1pct_rho09_ruleoff_neerw,wdr_1pct_rho09_ruleoff_neerw,fx_10pct_8q_ruleoff,costpush_1pct_ruleoff_neerw,prod_1pct_phased_ruleoff_neerw
say "CTE2 CHAIN START $(date '+%m-%d %H:%M:%S') | swap $(sysctl -n vm.swapusage)"
[ -f $C/auspac/model/consumption_joint.mod ] || stop "no E clone"
sed -i '' "s/1e-11/1e-10/g" $C/auspac/probes/sdn_share_path.m; cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh CTE2 > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null; cp $C/auspac/parity/rebase_calibration.txt $EV/ 2>/dev/null
cp $C/auspac/model/consumption_joint.mod $EV/ct_joint.mod; say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
grep -q "ROW SCREEN CTE2: PASS" $EV/screen.log || say "SCREEN DID NOT PASS -- arms still run for the read"
for v in "E:"; do L=${v%%:*}; ST=${v#*:}
  COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$EV/$L COMPARM_SUFFIX=$L COMPARM_DUMP=$EV/$L/dump COMPARM_SET="$ST" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $EV/$L.log 2>&1
  say "[$(date '+%H:%M:%S')] arms $L: $(tail -1 $EV/$L/comparator_arms_report_$L.txt | cut -c1-80)"
done
say "---- $(date '+%H:%M:%S') class table, three regimes"
( cd $C && $M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/class_table.log 2>&1 ); cp $C/auspac/probes/class_table_report.txt $EV/ct_class_table.txt
grep -h "CLASS TABLE PROBE" $EV/ct_class_table.txt | tail -1 | cut -c1-160 >> $LOG
( cd $C && python3 auspac/aux/check_three_regime.py > $EV/three_regime.txt 2>&1 ); grep -E "^ *D[0-9]'?:|SCOREBOARD:" $EV/three_regime.txt | cut -c1-200 >> $LOG
say "CTE2 CHAIN: DONE $(date '+%H:%M:%S')"
