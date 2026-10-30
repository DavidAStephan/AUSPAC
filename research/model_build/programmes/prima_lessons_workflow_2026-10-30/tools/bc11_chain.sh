#!/bin/zsh
# bc11_chain.sh -- Programme BC row BC1.1 (R386/R387): clone -> apply_BC11 -> syntax -> clone pilot (joint blob must equal the live one:
# a null row by construction) -> R387 CONTROL (clone pilot with R376's 0.85-alone rule must ABORT on the R387 error) -> restore ->
# live apply -> live pilot (blob unchanged). No battery: an identical joint owes none (R97). A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/prima_lessons_workflow_2026-10-30
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/bc11; C=$SCR/AUSPAC
EV=$P/evidence/bc11; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "BC11 CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
LIVE=$(git hash-object auspac/model/consumption_joint.mod)
say "BC11 CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $LIVE"
rm -rf $SCR; mkdir -p $C
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
mkdir -p $C/research/comparators
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' --exclude 'auspac_ddform*.csv' --exclude 'glance_r0/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_BC11.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
$M -batch "r=checkcode('$C/auspac/blocks/policy.m','-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('SYNTAX L%d %s\\n', e(j).line, e(j).message); end; fprintf('SYNTAX CHECK: %d issue(s)\\n', numel(e));" > $EV/syntax.log 2>&1
grep -h SYNTAX $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax"
say "---- $(date '+%H:%M:%S') clone pilot"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && stop "clone PILOT: ABORTED (read clone_pilot.log)"
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "clone pilot gate"
CB=$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod); say "clone joint blob $CB"
[[ $CB == $LIVE ]] || stop "the clone joint DIFFERS from the live one -- BC1.1 is not null"
grep -h "policy BC1.1\|TAYLOR PRINCIPLE\|PRIMA''s\|PRIMA's\|phi_pi" $C/auspac/blocks/policy_block_report.txt $EV/clone_pilot.log | head -8 >> $LOG
cp $C/auspac/blocks/policy_block_report.txt $EV/clone_policy_block_report.txt
say "---- $(date '+%H:%M:%S') R387 CONTROL: R376's rule (rho 0.85 alone) in the clone must STOP the pilot"
cp $C/auspac/blocks/policy.m $SCR/policy_bc11.m
python3 - $C/auspac/blocks/policy.m <<'PY' || stop "control edit"
import sys; p = sys.argv[1]; s = open(p).read()
o = "port.au_taylor_rho = 0.92; port.au_taylor_pi_r = pir_est*(1 - 0.92)/(1 - rho_est);"
assert s.count(o) == 1; s = s.replace(o, "port.au_taylor_rho = 0.85;   % BC1.1 R387 CONTROL ONLY (R376 attempt 2: rho alone)"); open(p, 'w').write(s)
PY
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/control_pilot.log 2>&1 )
if grep -q "policy R387" $EV/control_pilot.log; then say "R387 CONTROL: FIRED as required ($(grep -o 'policy R387[^\\]*' $EV/control_pilot.log | head -1 | cut -c1-160))"; else stop "R387 CONTROL did NOT fire (read control_pilot.log)"; fi
cp $SCR/policy_bc11.m $C/auspac/blocks/policy.m
say "---- $(date '+%H:%M:%S') LIVE apply + pilot"
python3 $P/apply_BC11.py --root $REPO/auspac >> $LOG 2>&1 || stop "live apply"
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "live PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "live pilot gate"
LB=$(git hash-object auspac/model/consumption_joint.mod); say "live joint blob after BC1.1: $LB"; [[ $LB == $LIVE ]] || stop "live blob moved"
python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
say "BC11 CHAIN: DONE -- null row, joint unchanged $LB $(date '+%H:%M:%S')"
