#!/bin/zsh
# rx_chain.sh -- programme RX, row RX1 (R409, register §1.-1131; PREREG_RX1.md) on a FRESH CLONE (the nw_clone.sh recipe), touching nothing live except
# the record's own R0 dump (rx_t0 compiles the live joint in auspac/model, as fx_t0 did). Order: clone, apply_RX1, syntax, clone pilot + gate, rx_t0 on the
# record and on the clone, the three comparator arms on the clone (R0), rx_read.py (the Tier 0 bars); ONLY IF 'RX T0 BARS: PASS': the row screen. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/rba_exchange_rate_2026-11-05; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rx; C=$SCR/AUSPAC; EV=$P/evidence/rx1; mkdir -p $EV; LOG=$EV/chain.log; : >> $LOG
say() { echo "$*" >> $LOG; }; stop() { say "RX CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "RX CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
if [ "${RX_RESUME:-}" != comp ]; then   # RX_RESUME=comp: resume at the comparator step on this chain's own clone and dumps
# ---- clone (nw_clone.sh recipe)
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data; rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD/ $C/research/$RD/; }
done
mkdir -p $C/research/comparators/comparator_overlays_2026-09-29; cp $HERE/twin_arm_map.csv $C/research/comparators/comparator_overlays_2026-09-29/
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
say "clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
# ---- apply + syntax
python3 $P/tools/apply_RX1.py --root $C >> $LOG 2>&1 || stop "apply"
(cd $C && git diff --stat) >> $LOG
CHG=$(cd $C && git diff --name-only -- '*.m' | sed "s#^#$C/#" | paste -sd, -)
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check"
# ---- clone pilot
say "---- $(date '+%H:%M:%S') clone pilot"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -h "ROW RX1" $EV/pilot.log | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT: ABORTED (read pilot.log)"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"; cp $C/auspac/model/consumption_joint.mod $SCR/rx1_joint.mod
grep -n "AU_S_GAP =\|AU_E_L =" $C/auspac/model/consumption_joint.mod | cut -c1-400 >> $LOG
# ---- Tier 0 dumps (record, clone)
say "---- $(date '+%H:%M:%S') rx_t0 record + clone"
$M -batch "addpath('$P/tools'); rx_t0('$REPO', '$EV/t0_record.csv')" > $EV/t0_record.log 2>&1; grep -q "RX T0 DUMP: DONE" $EV/t0_record.log || stop "rx_t0 record"
$M -batch "addpath('$P/tools'); rx_t0('$C', '$EV/t0_clone.csv')" > $EV/t0_clone.log 2>&1; grep -q "RX T0 DUMP: DONE" $EV/t0_clone.log || stop "rx_t0 clone"
else say "RESUMED at the comparator step (RX_RESUME=comp) on clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"; fi
# ---- comparator arms on the clone, R0
say "---- $(date '+%H:%M:%S') comparator arms (clone, R0)"
mkdir -p $SCR/comp
COMPARM_ONLY=fx_10pct_8q_ruleoff,fx_10pct_8q_ruleoff_neerw,fx_10pct_16q_ruleoff_fxfix_neerw,mon_100bp COMPARM_REGIMES=R0 COMPARM_OUTDIR=$SCR/comp COMPARM_SUFFIX=rx1 $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $EV/comp.log 2>&1
cp $SCR/comp/auspac_ddform_rx1.csv $EV/comp_clone.csv 2>/dev/null; say "comparator: $(tail -1 $SCR/comp/comparator_arms_report_rx1.txt 2>/dev/null | cut -c1-120)"
python3 $P/tools/rx_read.py $EV/t0_record.csv $EV/t0_clone.csv $HERE/auspac_ddform.csv $EV/comp_clone.csv > $EV/rx_t0.txt 2>&1
tail -1 $EV/rx_t0.txt >> $LOG
grep -q "RX T0 BARS: PASS" $EV/rx_t0.txt || stop "Tier 0 bars (read rx_t0.txt)"
# ---- the row screen
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh RX1 > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null
grep -qE "ROW SCREEN RX1: (PASS|STOP at S6)" $EV/screen.log || stop "the screen did not reach S6 (read screen.log)"
say "RX CHAIN: DONE $(date '+%H:%M:%S')"
