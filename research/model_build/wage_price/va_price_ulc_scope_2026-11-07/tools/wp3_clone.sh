#!/bin/zsh
# wp3_clone.sh -- WP3's clone run (rulings R423/R424, register §1.-1153/-1154): the live tree cloned, apply_WP3b.py, the pilot (re-estimation +
# re-mint) + gate + Check H, then IN THE CLONE: the light battery (run_light.sh, tag WPC1, pilot reused), the R0 no-shock drift check, the R0 LR
# mini (4 arms, the permanent target arm among them) and the monetary FX read from the class table. The live tree is not touched. Tokens only.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/wage_price/va_price_ulc_scope_2026-11-07
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/wp3c; C=$SCR/AUSPAC
EV=$D/evidence/wp3_clone; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "WP3 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "WP3 CLONE START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data; rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD/ $C/research/$RD/; }
done
mkdir -p $C/research/comparators/comparator_overlays_2026-09-29; cp $REPO/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $C/research/comparators/comparator_overlays_2026-09-29/
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore; mkdir -p $C/auspac/ledger/logs
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $D/tools/apply_WP3b.py --root $C >> $LOG 2>&1 || stop "apply_WP3b"
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
say "---- $(date '+%H:%M:%S') clone pilot"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -h "ROW WP3\|anchor coefficient\|ANCHOR TEST au_ecm_pac_pq\|ANCHOR TEST au_pq_pac_L1" $EV/pilot.log | sort -u | cut -c1-240 >> $LOG
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT: ABORTED (read pilot.log)"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | cut -c1-200 >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate"
(cd $C/auspac && python3 aux/check_identity_histories.py) > $EV/check_H.txt 2>&1; grep -E "CHECK H" $EV/check_H.txt | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') light battery in the clone (pilot reused)"
( cd $C && LIGHT_PILOT_REUSE=$EV/pilot.log zsh auspac/run_light.sh WPC1 > $EV/light.log 2>&1 )
grep -h "^L[0-9]\|^LIGHT" $C/auspac/ledger/logs/WPC1.light.txt | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') R0 no-shock drift"
$M -batch "addpath('$D/tools'); wp2_baseline_drift('$C')" > $EV/drift.log 2>&1; sed -n '/^BASELINE DRIFT (R0/,/DONE/p' $EV/drift.log >> $LOG
say "---- $(date '+%H:%M:%S') R0 LR mini"
( cd $C && MINI_REGIMES=R0 MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm zsh auspac/run_mini.sh WPC1M > $EV/lr.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/lr.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/lr.log | grep "Q(T)" | sort -u | cut -c1-170 >> $LOG
say "---- $(date '+%H:%M:%S') LR, the permanent inflation-target arm in MCE and HY (the anchor term's homogeneity, forward regimes)"
( cd $C && MINI_REGIMES=MCE,HY MINI_ARMS=eps_pibar_perm zsh auspac/run_mini.sh WPC1F > $EV/lr_fwd.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/lr_fwd.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/lr_fwd.log | grep "Q(T)" | sort -u | cut -c1-170 >> $LOG
say "---- FX read (eps_i real exchange rate, the class table)"
awk '/^-- eps_i /{f=1} f&&/real_exchange_rate_pct/{print; exit}' $C/auspac/probes/class_table_report.txt | cut -c1-200 >> $LOG
say "WP3 CLONE END $(date '+%m-%d %H:%M:%S') | clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
