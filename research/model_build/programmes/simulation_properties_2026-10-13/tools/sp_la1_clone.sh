#!/bin/zsh
# sp_la1_clone.sh -- ROW SP.LA1 (PREREG_SP_LA1.md), on the SP.M8 clone after its screen (HEAD SPM8b); derived from sp_m9_clone.sh: apply L1; pilot, C1 (no declaration change), P1 (tools/sp_la1_p1.py), then the ROW SCREEN.
# move with the data), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_la1/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.LA1 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.LA1 CLONE START $(date '+%m-%d %H:%M:%S') | record clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/l1_base_joint.mod; cp $C/auspac/data/dbase_updated.mat $EV/../l1_base_dbase.mat
git -C $C reset -q --hard HEAD || stop "clone prep"
python3 $P/apply_SP_LA1.py --root $C/auspac >> $LOG 2>&1 || stop "apply L1"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.LA1" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/l1_base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the L1 set"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add != {}.get(m.group(1), set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (no declaration change)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 $P/tools/sp_la1_p1.py $C/auspac/data/dbase_updated.mat $C >> $LOG 2>&1 || stop "P1"
grep -h "au_rkb_i10y    =\|au_rkb_ar_L1   =" $C/auspac/blocks/financial_block_report.txt | head -2 | cut -c1-160 >> $LOG
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPL1 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPL1 ) >> $LOG 2>&1
say "SP.LA1 CLONE END $(date '+%H:%M:%S')"
