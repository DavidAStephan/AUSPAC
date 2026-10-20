#!/bin/zsh
# sp_h2b2_clone.sh -- ROW SP.H2b2 (R290, PREREG_SP_H2b2.md): on the SP.H2b clone (screened), apply H2b2; pilot, C1 (no declaration change), P1 (the
# estimate reproduces the Tier 0's s 0.3763 to 1e-3 and the fit slope equals the data's), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/sph2b_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h2b/clone_h2b2; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.H2b2 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.H2b2 CLONE START $(date '+%m-%d %H:%M:%S') | H2b clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/h2b_joint.mod
python3 $P/apply_SP_H2b2.py --root $C/auspac >> $LOG 2>&1 || stop "apply H2b2"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.H2b" $EV/clone_pilot.log | sort -u | cut -c1-260 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/h2b_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -h "^C1 " $EV/c1_decl_diff.txt | head -4 >> $LOG
grep -E "^C1 (var|varexo|parameters) " $EV/c1_decl_diff.txt | grep -qv "added \[\] | removed \[\]" && stop "C1: a declaration changed"
python3 - $EV/clone_pilot.log <<'PY' >> $LOG 2>&1 || stop "P1"
import re, sys
t = open(sys.argv[1]).read(); m = re.findall(r"ROW SP\.H2b2: mining commodity elasticity -- ESTIMATED \(.*?FY slope [\d.]+ se ([\d.]+).*?s ([\d.]+) x ported\); data FY slope ([\d.]+) fit FY slope ([\d.]+)", t)
assert m, 'the H2b2 estimate line is missing or not ESTIMATED'
se, s, sl, fit = map(float, m[-1]); ok = abs(s - 0.3763) <= 1e-3 and abs(fit - sl) <= 1e-6
print(f'P1 s {s:.4f} (Tier 0 0.3763, tol 1e-3); fit FY slope {fit:.10f} vs data {sl:.10f}: {"PASS" if ok else "STOP"}'); sys.exit(0 if ok else 1)
PY
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH2B2 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPH2B2 ) >> $LOG 2>&1
say "SP.H2b2 CLONE END $(date '+%H:%M:%S')"
