#!/bin/zsh
# wp3_clone2.sh -- WP3's third clone run (R423/R424/R425, register §1.-1153..): apply_WP3b.py with the timing fix (the CURRENT wage in the target), the
# speed 0.05 (R425), and the MCE anchor coefficient CALIBRATED here: the MCE LR4 real wage is linear in au_pq_pitar_mce, so two MCE LR4 runs (0 and the
# backward-derived au_pq_pitar) give the value that zeroes it; a third run verifies it. Then the light battery, the R0 LR mini and HY LR4. Live untouched.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/wage_price/va_price_ulc_scope_2026-11-07
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/wp3c2; C=$SCR/AUSPAC
EV=$D/evidence/wp3_clone2; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "WP3 CLONE2: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
setp() { python3 - $C/auspac/model/consumption_joint.mod "$1" "$2" <<'PY'
import re, sys
p, n, v = sys.argv[1:4]; t = open(p).read(); rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M)
assert len(rx.findall(t)) == 1, n; open(p, 'w').write(rx.sub(lambda m: m.group(1) + v + m.group(3), t))
PY
}
setmce() {   # $1 value -> the MEASURED MCE anchor coefficient, a literal in the clone's build_joint_mce.m (aggregate drops it from the R0 joint)
  python3 - $C/auspac/model/build_joint_mce.m "$1" <<'PY'
import re, sys
p, v = sys.argv[1:3]; t = open(p).read(); rx = re.compile(r'^wp3_pitar_mce = [^;]+;', re.M)
assert len(rx.findall(t)) == 1; open(p, 'w').write(rx.sub('wp3_pitar_mce = ' + v + ';', t))
PY
}
rw_mce() {   # $1 tag -> prints the MCE LR4 real wage at Q(T)
  ( cd $C && MINI_REGIMES=MCE MINI_ARMS=eps_pibar_perm zsh auspac/run_mini.sh $1 > $EV/$1.log 2>&1 )
  grep "LRROW | LR4 | eps_pibar_perm | MCE | real_wage" $C/auspac/probes/lr_neutrality_report.txt | awk -F'|' '{gsub(/ /,"",$11); print $11}'
}
say "WP3 CLONE2 START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data; rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD/ $C/research/$RD/; }
done
mkdir -p $C/research/comparators/comparator_overlays_2026-09-29; cp $REPO/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $C/research/comparators/comparator_overlays_2026-09-29/
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore; mkdir -p $C/auspac/ledger/logs
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $D/tools/apply_WP3b.py --root $C --pitar-mce 0 >> $LOG 2>&1 || stop "apply_WP3b"
say "---- $(date '+%H:%M:%S') clone pilot"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -h "ROW WP3\|anchor coefficient\|ANCHOR TEST au_ecm_pac_pq\|ANCHOR TEST au_pq_pac_L1" $EV/pilot.log | sort -u | cut -c1-230 >> $LOG
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT: ABORTED (read pilot.log)"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | cut -c1-200 >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate"
(cd $C/auspac && python3 aux/check_identity_histories.py) > $EV/check_H.txt 2>&1; grep -E "CHECK H" $EV/check_H.txt | cut -c1-200 >> $LOG
C1=$(grep -h "anchor coefficient au_pq_pitar = " $EV/pilot.log | head -1 | sed -E 's/.*au_pq_pitar = ([-+0-9.]+).*/\1/'); [ -n "$C1" ] || stop "no derived au_pq_pitar"
say "---- $(date '+%H:%M:%S') MCE calibration of au_pq_pitar_mce (backward-derived au_pq_pitar $C1)"
X0=$(rw_mce WPK0); say "  au_pq_pitar_mce 0     -> MCE LR4 real wage $X0"; [ -n "$X0" ] || stop "WPK0 measured nothing (read WPK0.log)"
setmce $C1; X1=$(rw_mce WPK1); say "  au_pq_pitar_mce $C1 -> MCE LR4 real wage $X1"; [ -n "$X1" ] || stop "WPK1 measured nothing"
CS=$(python3 -c "x0=float('$X0'); x1=float('$X1'); c1=float('$C1'); print('%.6f' % (-x0*c1/(x1-x0)))"); [ -n "$CS" ] || stop "calibration"
setmce $CS; X2=$(rw_mce WPK2); say "  au_pq_pitar_mce $CS (interpolated) -> MCE LR4 real wage $X2 (verification)"
echo "$CS" > $EV/pitar_mce.txt
say "---- $(date '+%H:%M:%S') light battery in the clone (pilot reused; au_pq_pitar_mce $CS set in build_joint_mce)"
( cd $C && LIGHT_PILOT_REUSE=$EV/pilot.log zsh auspac/run_light.sh WPD1 > $EV/light.log 2>&1 )
grep -h "^L[0-9]\|^LIGHT" $C/auspac/ledger/logs/WPD1.light.txt | grep -v "^L5   SIGN\|^L5   MOVE\|more SIGN\|more MOVE" | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') R0 no-shock drift"
$M -batch "addpath('$D/tools'); wp2_baseline_drift('$C')" > $EV/drift.log 2>&1; sed -n '/^BASELINE DRIFT (R0/,/DONE/p' $EV/drift.log | sed -n '1p;8p;10p;12p;14p' >> $LOG
say "---- $(date '+%H:%M:%S') R0 LR mini (4 arms) and HY LR4"
( cd $C && MINI_REGIMES=R0 MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm zsh auspac/run_mini.sh WPD1M > $EV/lr.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/lr.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/lr.log | grep "Q(T)" | sort -u | cut -c1-170 >> $LOG
( cd $C && MINI_REGIMES=HY MINI_ARMS=eps_pibar_perm zsh auspac/run_mini.sh WPD1H > $EV/lr_hy.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/lr_hy.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/lr_hy.log | grep "Q(T)" | sort -u | cut -c1-170 >> $LOG
say "---- FX read (eps_i real exchange rate)"; awk '/^-- eps_i /{f=1} f&&/real_exchange_rate_pct/{print; exit}' $C/auspac/probes/class_table_report.txt | cut -c1-200 >> $LOG
cp $C/auspac/probes/class_table_report.txt $EV/class_table_report.txt
say "WP3 CLONE2 END $(date '+%m-%d %H:%M:%S') | clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
