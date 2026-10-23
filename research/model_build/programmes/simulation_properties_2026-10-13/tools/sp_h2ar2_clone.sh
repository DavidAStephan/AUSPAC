#!/bin/zsh
# sp_h2ar2_clone.sh -- ROW SP.H2aR2 (PREREG_SP_H2aR2.md; R323): on the record clone (98161965063a), variant A (IB + M) then, only if A's screen fails
# W3e, variant B (--ib-only): apply, pilot, C1 (the new varexo set only), Check H, a clone commit, then the ROW SCREEN (R284; its S6 runs pf_gates/W3e).
# One MATLAB at a time; judged by tokens. Writes evidence/sp_h2ar2/clone_<V>/.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab
run_variant() {
  V=$1; FLAG=$2; WANT=$3; EV=$P/evidence/sp_h2ar2/clone_$V; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
  say() { echo "$*" >> $LOG; }
  git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
  say "SP.H2aR2 $V START $(date '+%m-%d %H:%M:%S') | clone HEAD $(git -C $C log --oneline -1) | blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
  cp $C/auspac/model/consumption_joint.mod $EV/base_joint.mod
  python3 $P/apply_SP_H2aR2.py --root $C/auspac $FLAG >> $LOG 2>&1 || { say "STOP apply"; return 2; }
  ( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
  grep -h "ROW SP.H2a" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
  if grep -q "PILOT: ABORTED" $EV/clone_pilot.log; then grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; say "STOP PILOT: ABORTED"; return 2; fi
  grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || { say "STOP pilot gate"; return 2; }
  grep -h -E "au_rkb_i10y +=|au_rkb_ar_L1 +=|au_ecm_pac_m +=|au_m_pac_L1 +=" $C/auspac/blocks/financial_block_report.txt $C/auspac/blocks/imports_block_report.txt | cut -c1-160 >> $LOG
  say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
  python3 $P/tools/decl_diff.py $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
  python3 - $EV/c1_decl_diff.txt "$WANT" <<'PY' >> $LOG 2>&1 || { say "STOP C1"; return 2; }
import re, sys
t = open(sys.argv[1]).read(); want = set(sys.argv[2].split(',')); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add != (want if m.group(1) == 'varexo' else set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
  ( cd $C && python3 auspac/aux/check_identity_histories.py ) 2>&1 | tail -1 >> $LOG
  (cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m "SPH2AR2$V" >/dev/null 2>&1)
  say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
  ( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPH2AR2$V ) >> $LOG 2>&1
  W=$(grep -h "WALL W3e" $C/auspac/gates/pf_gates_auspac_report.txt | tail -1)
  say "SCREEN W3e: $W"; grep -h "W3E-R WITNESS" $C/auspac/gates/pf_gates_auspac_report.txt >> $LOG
  say "SP.H2aR2 $V END $(date '+%H:%M:%S')"
  [ "$(git -C $C log -1 --format=%s)" = "SPH2AR2$V" ] && (cd $C && git reset -q --hard HEAD~1)   # back to the record, only past our own commit
  echo "$W" | grep -q "true"
}
run_variant A "" "AU_RPK_TR,AU_RPM_NE_TR,AU_RPM_E_TR" && { echo "SP.H2aR2: A passed W3e -- B not run" >> $P/evidence/sp_h2ar2/clone_A/clone_chain.log; exit 0; }
run_variant B "--ib-only" "AU_RPK_TR"
