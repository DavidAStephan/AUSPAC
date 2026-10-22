#!/bin/zsh
# sp_m2_clone.sh -- ROW SP.M2 (PREREG_SP_M2.md), on the SP.M7 clone (= the record SPM5L1, f3858af7c52c; reset to its SPM7 commit 17164e7); derived from sp_m7_clone.sh: apply M2; pilot, C1 (no declaration change), P1 (tools/sp_m2_p1.py) + Check H, then the ROW SCREEN.
# move with the data), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_m2/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.M2 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.M2 CLONE START $(date '+%m-%d %H:%M:%S') | record clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/m2_base_joint.mod; cp $C/auspac/data/dbase_updated.mat $EV/../m2_base_dbase.mat
git -C $C reset -q --hard 17164e7 && cp $REPO/data/tax_rates_q.csv $REPO/data/build_tax_rates_q.py $C/data/ && cp $REPO/data/abs_rba/abs_5206_income_from_gdp.xlsx $C/data/abs_rba/ || stop "clone prep"
python3 $P/apply_SP_M2.py --root $C/auspac >> $LOG 2>&1 || stop "apply M2"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.M2" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/m2_base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the M2 set"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add != {}.get(m.group(1), set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (no declaration change)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 $P/tools/sp_m2_p1.py $C/auspac/data/dbase_updated.mat $C/auspac/model/consumption_joint.mod $C >> $LOG 2>&1 || stop "P1"
( cd $C && python3 auspac/aux/check_identity_histories.py ) 2>&1 | tail -1 >> $LOG; grep -q "CHECK H: PASS" $LOG || stop "Check H"
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM2 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM2 ) >> $LOG 2>&1
say "SP.M2 CLONE END $(date '+%H:%M:%S')"
