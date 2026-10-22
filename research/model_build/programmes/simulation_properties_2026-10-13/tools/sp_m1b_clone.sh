#!/bin/zsh
# sp_m1b_clone.sh -- ROW SP.M1b (PREREG_SP_M1b.md), on the SP.M1c clone (= the record SPM1L1, 488de49328a1; reset to its SPM1C commit); derived from sp_m1c_clone.sh: apply M1b; pilot, C1 (the three residuals added), P1 (tools/sp_m1b_p1.py: histories = data, equations + residuals hold), then the ROW SCREEN.
# move with the data), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_m1b/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.M1b CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.M1b CLONE START $(date '+%m-%d %H:%M:%S') | record clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/m1b_base_joint.mod; cp $C/auspac/data/dbase_updated.mat $EV/../m1b_base_dbase.mat
git -C $C reset -q --hard HEAD && cp $REPO/data/govt_accounts_q.csv $REPO/data/build_govt_accounts_q.py $C/data/ || stop "clone prep"
python3 $P/apply_SP_M1b.py --root $C/auspac >> $LOG 2>&1 || stop "apply M1b"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.M1b" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/m1b_base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the M1b set"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add != {'varexo': {'res_AU_TAU_G', 'res_AU_B_G', 'res_AU_W_G'}}.get(m.group(1), set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (only the three residuals added)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 $P/tools/sp_m1b_p1.py $C/auspac/data/dbase_updated.mat $C/auspac/model/consumption_joint.mod $C >> $LOG 2>&1 || stop "P1"
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM1B >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM1B ) >> $LOG 2>&1
say "SP.M1b CLONE END $(date '+%H:%M:%S')"
