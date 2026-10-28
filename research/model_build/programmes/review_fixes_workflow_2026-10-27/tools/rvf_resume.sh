#!/bin/zsh
# rvf_resume.sh -- PREREG_RVF Addendum B: resume at the launch trigger (the clone and its PASSED screen stand). Derived from rvf_chain.sh: -- PROGRAMME RV batch F (PREREG_RVF.md; principal rulings R368, R369, register §1.-1059): clone -> apply -> C1 (exact
# declaration sets) -> ROW SCREEN (S1 pilot .. S6 PF gates with the planted control) -> live apply -> pilot (blob = clone's) -> export -> recal
# -> LANDING BATTERY RVEL1 -> landing examples -> sector probe -> sweep. A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=RVFL1
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rvf; C=$SCR/AUSPAC
EV=$P/evidence/rvf; mkdir -p $EV; LOG=$EV/chain.log
say() { echo "$*" >> $LOG; }
stop() { say "RVF RESUME: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "RVF RESUME START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
CB=e8eeaa56ced8c3ccfe283702d12242cbee4c51ca; [[ $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod) == $CB ]] || stop "clone joint is not the screened e8eeaa56ced8"
say "---- $(date '+%H:%M:%S') LAUNCH TRIGGER (record = live, clone = batch F)"
LD=$REPO/research/model_build/programmes/simulation_properties_2026-10-13/tools/launchdiag
DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
( cd $REPO && $M -batch "addpath('$DYN'); dynare_config; cd('$REPO/auspac/model'); addpath('$LD'); launch_comp" > $EV/launch_record.log 2>&1 )
( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('$C/auspac/model'); addpath('$LD'); launch_comp" > $EV/launch_clone.log 2>&1 )
for f in launch_record launch_clone; do grep -q '^LC AU_YER' $EV/$f.log || stop "launch instrument INCOMPLETE ($f.log has no LC rows) -- not a measurement"; done
python3 - $EV/launch_record.log $EV/launch_clone.log $REPO/auspac/parity/rebase_calibration.txt $C/auspac/parity/rebase_calibration.txt >> $LOG 2>&1 <<'PY' || stop "LAUNCH TRIGGER fired -- STOP to the principal"
import sys, re
def lc(f):
    d = {}
    for l in open(f):
        m = re.match(r'LC (\S+)\s+(.*?)\s+\| dlog', l)
        if m: d[m.group(1)] = [float(x) for x in m.group(2).split()]
    return d
def yup(f): return float(re.search(r'^YUP=([-+0-9.eE]+)', open(f).read(), re.M).group(1))
a, b = lc(sys.argv[1]), lc(sys.argv[2]); ya, yb = yup(sys.argv[3]), yup(sys.argv[4]); ok = abs(yb) <= 2*abs(ya)
print('LAUNCH YUP record %+.6f clone %+.6f -> %s' % (ya, yb, 'ok' if ok else 'FIRES'))
for v in ['AU_YER', 'AU_HH_COR']:
    mv = [100*(bb/aa - 1) for aa, bb in zip(a[v][2:6], b[v][2:6])]   # rows lastB-1, lastB, Q1..Q5 -> Q1..Q4 = cols 2..5
    ok &= max(abs(x) for x in mv) <= 1.0
    print('LAUNCH %-9s Q1-Q4 level vs record (%%): %s' % (v, ' '.join('%+.3f' % x for x in mv)))
for v in ['AU_IB_M', 'AU_IB_NM', 'AU_M', 'AU_X']:
    if v in a and v in b: print('LAUNCH %-9s Q1-Q4 level vs record (%%): %s' % (v, ' '.join('%+.3f' % (100*(bb/aa - 1)) for aa, bb in zip(a[v][2:6], b[v][2:6]))))
print('LAUNCH TRIGGER: %s' % ('PASS' if ok else 'FIRES')); sys.exit(0 if ok else 1)
PY
# ---------------- live
say "---- $(date '+%H:%M:%S') LIVE: apply, pilot, export, recalibration"
python3 $P/apply_RVF.py --root $REPO/auspac >> $LOG 2>&1 || stop "live apply"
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
say "RVF RESUME END $(date '+%m-%d %H:%M:%S')"
