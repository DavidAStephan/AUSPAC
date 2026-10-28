#!/bin/zsh
# rve_chain.sh -- PROGRAMME RV batch E (PREREG_RVE.md; principal's rulings R364-R367, R370, register §1.-1059): clone -> apply -> C1 (exact
# declaration sets) -> ROW SCREEN (S1 pilot .. S6 PF gates with the planted control) -> live apply -> pilot (blob = clone's) -> export -> recal
# -> LANDING BATTERY RVEL1 -> landing examples -> sector probe -> sweep. A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=RVEL1
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rve; C=$SCR/AUSPAC
EV=$P/evidence/rve; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "RVE CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "RVE CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
# ---------------- clone
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' --exclude 'auspac_ddform*.csv' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
cp $REPO/auspac/model/consumption_joint.mod $EV/record_joint.mod; cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
python3 $P/apply_RVE.py --root $C/auspac --no-r365 >> $LOG 2>&1 || stop "apply"
say "---- $(date '+%H:%M:%S') ROW SCREEN in the clone (S1 pilot .. S6 PF gates)"
( cd $C && SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh RVE > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG
grep -h "WALL 7" $C/auspac/gates/pilot_gate_report.txt | cut -c1-240 >> $LOG
cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/clone_pf_gates_report.txt 2>/dev/null
python3 $REPO/research/model_build/programmes/simulation_properties_2026-10-13/tools/decl_diff.py $EV/record_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1; cat $EV/c1_decl_diff.txt | head -4 >> $LOG
grep -q "ROW SCREEN RVE: PASS" $EV/screen.log || stop "the row screen did not PASS (read screen.log)"
python3 - $EV/c1_decl_diff.txt >> $LOG 2>&1 <<'PY' || stop "C1: the declaration sets are not the prereg's"
import sys, re, ast
t = open(sys.argv[1]).read(); want = {'var': ({'AU_TAU_PROP_GAP', 'AU_UC_H_GAP', 'AU_DLN_IH_L1'}, 419), 'varexo': ({'res_AU_TAU_PROP_GAP', 'X_AU_PIWEDGE'}, 188), 'parameters': ({'au_c_eg_h', 'au_rho_tau_prop'}, 780)}
ok = True
for k, (rm, n0) in want.items():
    m = re.search(r'^C1 %s\s+record (\d+) clone (\d+) \| added (\[.*?\]) \| removed (\[.*?\])' % k, t, re.M)
    a, r = set(ast.literal_eval(m.group(3))), set(ast.literal_eval(m.group(4)))
    good = (not a) and r == rm and int(m.group(1)) == n0 and int(m.group(2)) == n0 - len(rm); ok &= good
    print('C1 %-10s added %s removed %s -> %s' % (k, sorted(a), sorted(r), 'PASS' if good else 'FAIL'))
print('C1 RVE: %s' % ('PASS' if ok else 'FAIL')); sys.exit(0 if ok else 1)
PY
CB=$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod); say "C1 PASS; clone joint blob $CB"
cp $C/auspac/probes/class_table_r0_screen.txt $EV/ 2>/dev/null
# ---------------- live
say "---- $(date '+%H:%M:%S') LIVE: apply, pilot, export, recalibration"
python3 $P/apply_RVE.py --root $REPO/auspac --no-r365 >> $LOG 2>&1 || stop "live apply"
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "live PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "live pilot gate"
LB=$(git hash-object auspac/model/consumption_joint.mod); say "live joint blob $LB"; [[ $LB == $CB ]] || stop "live blob differs from the clone's"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "live Check RC"
python3 auspac/aux/check_unread_params.py >> $LOG 2>&1
# ---------------- landing battery
say "---- $(date '+%H:%M:%S') LANDING BATTERY $TAG | swap $(sysctl -n vm.swapusage)"
zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
[ -f auspac/ledger/$TAG.done ] || stop "no $TAG.done (read battery_$TAG.log)"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
grep -q "THREE-REGIME SCOREBOARD: NO KILL" auspac/ledger/$TAG.done || stop "$TAG is not NO KILL (read every D-row)"
# ---------------- landing examples (Check SCN S3 live class) + sector probe
say "---- $(date '+%H:%M:%S') landing examples + sector probe"
for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$(basename $s .json).log 2>&1; head -1 auspac/scenario/out/$(python3 -c "import json,sys;print(json.load(open('$s'))['name'])")/report.txt >> $LOG; done
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1
zsh auspac/aux/run_guard_sweep.sh 2>&1 | grep '!\|GUARD SWEEP' >> $LOG
say "RVE CHAIN END $(date '+%m-%d %H:%M:%S')"
