#!/bin/zsh
# dw1_clone.sh -- ROW DW1 on a SCRATCH CLONE (db5_3_clone.sh's pattern; PREREG_DW1.md): clone -> apply_DW1.py -> pilot -> T0B (C-Q1 STOP,
# eps_i dwellings) -> the fuel arm on the built clone (the purpose statistic against the Tier-0 record dump dw1_live_oil_10pct_8q_ruleoff).
# Nothing in the main tree is written except evidence and the live tree's own Dynare compile artefacts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/dw1_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$DB/evidence/dw1; LOG=$EV/clone_chain.log; : > $LOG
echo "DW1 CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> $LOG
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/   # the WHOLE archive: pf_e2_e3 reads archive/pf/pf_e2_report.txt (register §1.-785, CN1C3)
rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/comparators/comparator_overlays_2026-09-29 $C/research/comparators/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
(cd $C && git init -q . 2>/dev/null); echo "clone ready $(date '+%H:%M:%S')" >> $LOG
python3 $DB/apply_DW1.py --root $C/auspac >> $LOG 2>&1 || { echo "DW1 CLONE: STOP -- apply failed" >> $LOG; exit 1; }
echo "---- $(date '+%H:%M:%S') PILOT in the clone" >> $LOG
$M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { echo "PILOT: ABORTED (see clone_pilot.log)" >> $LOG; echo "DW1 CLONE: STOP $(date '+%H:%M:%S')" >> $LOG; exit 1; }
grep -h "PILOT GATE" $C/auspac/gates/pilot_gate_report.txt 2>/dev/null | head -2 >> $LOG
grep -h "apply_dwelling_expected_inflation" $EV/clone_pilot.log | head -2 | cut -c1-200 >> $LOG
echo "clone joint blob: $(cd $C && git hash-object auspac/model/consumption_joint.mod) | X_AU_PIWEDGE lines: $(grep -c X_AU_PIWEDGE $C/auspac/model/consumption_joint.mod)" >> $LOG
echo "---- $(date '+%H:%M:%S') T0B (C-Q1, eps_i dwellings)" >> $LOG
$M -batch "addpath('$DB/tools'); dw1_t0b('$REPO/auspac', '$C/auspac', '$EV/t0b_clone.txt', 'clone before recalibration, vs the live record')" > $EV/clone_t0b.log 2>&1
grep -h "C-Q1\|trough\|T0B: DONE" $EV/t0b_clone.txt >> $LOG 2>&1 || echo "T0B report missing (see clone_t0b.log)" >> $LOG
grep -q "C-Q1 verdict: PASS" $EV/t0b_clone.txt 2>/dev/null || { echo "DW1 CLONE: STOP at C-Q1 $(date '+%H:%M:%S')" >> $LOG; exit 0; }
echo "---- $(date '+%H:%M:%S') fuel arm on the built clone" >> $LOG
( cd $C/auspac/model && IRP_ARM="comp:oil_10pct_8q_ruleoff" IRP_TAG="dw1_built_oil_10pct_8q_ruleoff" $M -batch "addpath('$DYN'); dynare_config; addpath('$C/auspac/model'); addpath('$DB/tools'); ir_probe" > $EV/clone_fuel.log 2>&1 )
tail -1 $DB/evidence/probe/dw1_built_oil_10pct_8q_ruleoff/STAMP.txt >> $LOG
python3 - >> $LOG <<'EOF'
import csv, glob, math, os
EV = '/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/probe'
def st(tag):
    d = os.path.join(EV, tag, 'dump'); a = list(csv.DictReader(open(glob.glob(d + '/*_R0_s1.csv')[0]))); b = list(csv.DictReader(open(glob.glob(d + '/*_R0_s0.csv')[0])))
    x = {int(float(r['h'])): 100*(math.log(float(r['AU_IH'])) - math.log(float(q['AU_IH']))) for r, q in zip(a, b)}
    return max(x[h] for h in range(1, 13)), [round(x[h], 3) for h in range(1, 13)]
c, cp = st('dw1_live_oil_10pct_8q_ruleoff'); b, bp = st('dw1_built_oil_10pct_8q_ruleoff')
print(f'PURPOSE (built clone): fuel arm max h1..h12 dwellings {b:+.4f} % vs control {c:+.4f} (bar {0.5*c:+.4f}) -> {"PASS" if b <= 0.5*c else "FAIL"} | path {bp}')
EOF
echo "DW1 CLONE END $(date '+%H:%M:%S') | clone blob $(cd $C && git hash-object auspac/model/consumption_joint.mod)" >> $LOG
