#!/bin/zsh
# sp_l2_clone.sh -- ROW SP.L2 (the dwelling composite target O + HAT; R264/R265; PREREG_SP_L2.md Addendum C) on a SCRATCH CLONE, with Check MF, the PF leg and an eps_tot_perm mini.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spl2_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab
EV=$P/evidence/sp_l/clone_l2; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.L2 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.L2 CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_L2.py --root $C/auspac >> $LOG 2>&1 || stop "apply L2"
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -10 >> $LOG; stop "PILOT: ABORTED"; }
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"; say "PILOT GATE: ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the four leg parameters"
import re, sys
t = open(sys.argv[1]).read()
if 'C1 verdict: PASS' in t: print('C1: PASS (no declaration change)'); sys.exit(0)
legs = {'au_ih_uc', 'a_ih_hd_w', 'au_ih_ph', 'au_ih_pnew'}; ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if add or (rem and (m.group(1) != 'parameters' or not rem <= legs)): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (only the four leg parameters left the joint)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
grep -q "AU_IH_TARGET =  AU_IH_O+AU_IH_HAT\*au_ih_hat_w;\|AU_IH_TARGET =  AU_IH_O+au_ih_hat_w\*AU_IH_HAT;" $C/auspac/model/consumption_joint.mod || { grep -n "AU_IH_TARGET = " $C/auspac/model/consumption_joint.mod | cut -c1-200 >> $LOG; stop "P1: the joint target is not O + HAT"; }
say "P1: PASS ($(grep -h 'AU_IH_TARGET = ' $C/auspac/model/consumption_joint.mod | tr -d '\t' | cut -c1-80))"
python3 -c "
import re,sys
a,b=[open(x).read() for x in sys.argv[1:3]]; g=lambda t: dict(re.findall(r'(?m)^(h_pac_ih_\w+|pac_ih_component\w+) = ([^;]+);',t))
A,B=g(a),g(b); m=max(abs(float(A[k])-float(B[k])) for k in A); print('H1: max|h_clone - h_record| %.2e over %d (keys equal: %s)' % (m,len(A),set(A)==set(B))); sys.exit(0 if m<1e-12 and set(A)==set(B) else 1)" $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod >> $LOG 2>&1 || stop "H1: the minted h changed"
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1 || stop "Check RC"
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPL2 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') export + PF battery leg (landing tier) + Check MF"
( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/clone_export.log 2>&1 )
( cd $C && env PF2_TIER=landing HYB_TIER=landing PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_battery.m')" > $EV/clone_pf.log 2>&1 )
grep -h "WITNESS\|WALL W3e" $C/auspac/gates/pf_gates_auspac_report.txt >> $LOG
grep -h "^PF GATES" $C/auspac/gates/pf_gates_auspac_report.txt >> $LOG; grep -h "^HYB PARITY" $C/auspac/parity/hyb_monetary_irf_report.txt >> $LOG
( cd $C && python3 auspac/aux/check_mce_form.py | tail -1 | cut -c1-200 ) >> $LOG; ( cd $C && python3 auspac/aux/check_mce_form.py >/dev/null ) || stop "Check MF"
grep -q "^PF GATES (auspac, §6.5 PF half): ALL WALLS PASS" $C/auspac/gates/pf_gates_auspac_report.txt || stop "PF GATES not ALL WALLS PASS"
grep -q "^HYB PARITY.*TIER 1 STRUCTURAL WALLS PASS" $C/auspac/parity/hyb_monetary_irf_report.txt || stop "HY exhibit TIER 1 not PASS"
say "PF leg: PASS (W3e true, HY TIER 1 PASS), Check MF PASS"
say "---- $(date '+%H:%M:%S') R0 knock-out on the clone (the measurement)"
( $M -batch "addpath('$P/tools'); sp_l0_knockout('$EV/clone_knockout.txt', '$C/auspac', 1)" > $EV/clone_knockout.log 2>&1 ); grep -v BGP $EV/clone_knockout.txt | sed -n 3,4p >> $LOG
say "---- $(date '+%H:%M:%S') mini in the clone (+eps_pibar_au, eps_tot_perm, eps_g, eps_i)"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_tot_perm,eps_g,eps_i zsh auspac/run_mini.sh SPL2C > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -hE "FAIL|MOVING" $EV/clone_mini.log | grep "Q(T)" | sort -u | cut -c1-200 >> $LOG
say "SP.L2 CLONE END $(date '+%H:%M:%S')"
