#!/bin/zsh
# sp_m8_clone.sh -- ROWS SP.M8 then SP.M6R (PREREG_SP_M8.md, PREREG_SP_M6R.md), on the SP.M9 clone (= the record SPM2L1, 4322e661e7aa; HEAD c8c205c).
# Stage 1: apply M8; pilot, C1, P1 (tools/sp_m8_p1.py --ref the record dbase), ROW SCREEN SPM8. Stage 2: apply M6 (the R307 reconciliation) on top; pilot,
# C1, P1 (tools/sp_m6_p1.py and tools/sp_m8_p1.py), ROW SCREEN SPM6R. A stage-2 abort leaves stage 1 screened. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_m8/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.M8 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
c1() {   # $1 = the base .mod, $2 = tag
python3 $P/tools/decl_diff.py $1 $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff_$2.txt 2>&1
python3 - $EV/c1_decl_diff_$2.txt <<'PY' >> $LOG 2>&1
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add: ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (no declaration change)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
}
pilot() {   # $1 = tag
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot_$1.log 2>&1 )
grep -h "ROW SP.M8\|ROW SP.M6\|au_ces_gamma\|au_ces_kl0_nm" $EV/clone_pilot_$1.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot_$1.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot_$1.log | head -14 >> $LOG; stop "PILOT ($1): ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate ($1)"
say "clone joint blob ($1) $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
}
say "SP.M8 CLONE START $(date '+%m-%d %H:%M:%S') | record clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
git -C $C reset -q --hard c8c205c || stop "clone reset"
cp $REPO/data/business_investment_q.csv $REPO/data/build_business_investment_q.py $C/data/ || stop "clone prep"
cp $C/auspac/model/consumption_joint.mod $EV/m8_base_joint.mod; cp $C/auspac/data/dbase_updated.mat $EV/../m8_base_dbase.mat
grep -h "au_ces_gamma \|au_ces_kl0_nm " $C/auspac/blocks/supply_block_report.txt | head -3 | cut -c1-200 | sed 's/^/RECORD /' >> $LOG
# ---- stage 1: SP.M8
python3 $P/apply_SP_M8.py --root $C/auspac >> $LOG 2>&1 || stop "apply M8"
pilot M8
c1 $EV/m8_base_joint.mod M8 || stop "C1 (M8)"
python3 $P/tools/sp_m8_p1.py $C/auspac/data/dbase_updated.mat $C/auspac/model/consumption_joint.mod $C --ref $EV/../m8_base_dbase.mat >> $LOG 2>&1 || stop "P1 (M8)"
grep -h "au_ces_gamma \|au_ces_kl0_nm " $C/auspac/blocks/supply_block_report.txt | head -3 | cut -c1-200 | sed 's/^/M8 /' >> $LOG
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM8 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone: SP.M8"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM8 ) >> $LOG 2>&1
grep -q "ROW SCREEN SPM8: PASS" $LOG || stop "SCREEN SPM8 not PASS"
# ---- stage 2: SP.M6R (the R307 reconciliation on the launch-anchored stocks)
cp $C/auspac/model/consumption_joint.mod $EV/m6r_base_joint.mod
python3 $P/apply_SP_M6.py --root $C/auspac >> $LOG 2>&1 || stop "apply M6R"
pilot M6R
c1 $EV/m6r_base_joint.mod M6R || stop "C1 (M6R)"
python3 $P/tools/sp_m6_p1.py $C/auspac/data/dbase_updated.mat $C >> $LOG 2>&1 || stop "P1 (M6R)"
python3 $P/tools/sp_m8_p1.py $C/auspac/data/dbase_updated.mat $C/auspac/model/consumption_joint.mod $C >> $LOG 2>&1 || stop "P1 (M6R, the M8 anchors)"
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM6R >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone: SP.M6R"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM6R ) >> $LOG 2>&1
say "SP.M8 CLONE END $(date '+%H:%M:%S')"
