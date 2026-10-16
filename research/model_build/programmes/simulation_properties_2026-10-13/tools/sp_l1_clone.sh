#!/bin/zsh
# sp_l1_clone.sh -- ROW SP.L1 (dwelling EC 0.05, L1 0.20; R259/R261; PREREG_SP_L0.md Addendum E) on a SCRATCH CLONE, with Check MF, the PF leg and an eps_tot_perm mini.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spl1_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab
EV=$P/evidence/sp_l/clone_l1; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.L1 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.L1 CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_L1.py --root $C/auspac >> $LOG 2>&1 || stop "apply L1"
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -10 >> $LOG; stop "PILOT: ABORTED"; }
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"; say "PILOT GATE: ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -q "C1 verdict: PASS" $EV/c1_decl_diff.txt || stop "C1: a declaration changed"; say "C1: PASS (no declaration change)"
python3 -c "import re,sys; t=open(sys.argv[1]).read(); g=lambda n: float(re.search(r'(?m)^'+n+r' = ([^;]+);', t).group(1)); sys.exit(0 if abs(g('au_ecm_pac_ih')-0.05)<1e-12 and abs(g('au_ih_pac_L1')-0.20)<1e-12 else 1)" $C/auspac/model/consumption_joint.mod || stop "P1: dwelling speeds not 0.05 / 0.20"
say "P1: PASS (au_ecm_pac_ih 0.05, au_ih_pac_L1 0.20)"
python3 -c "
import re,sys,scipy.io as io
t=open(sys.argv[1]).read(); d=io.loadmat(sys.argv[2]); EC=d['EC'].ravel(); L1=d['L1'].ravel(); hn=[str(x[0]) if hasattr(x,'__len__') else str(x) for x in d['hn'].ravel()]
i=abs(EC-0.05).argmin(); j=abs(L1-0.20).argmin(); m=0
for k,n in enumerate(hn): m=max(m,abs(float(re.search(r'(?m)^'+n+r' = ([^;]+);',t).group(1))-d['H'][k,i,j]))
print('H1: max|h_clone - h_grid(0.05,0.20)| %.2e over %d' % (m,len(hn))); sys.exit(0 if m<1e-9 else 1)" $C/auspac/model/consumption_joint.mod $P/evidence/sp_l/sp_l0_pacnls_H.mat >> $LOG 2>&1 || stop "H1: the minted h differs from the grid"
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1 || stop "Check RC"
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPL1 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') export + PF battery leg (landing tier) + Check MF"
( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/clone_export.log 2>&1 )
( cd $C && env PF2_TIER=landing HYB_TIER=landing PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_battery.m')" > $EV/clone_pf.log 2>&1 )
grep -h "WITNESS\|WALL W3e" $C/auspac/gates/pf_gates_auspac_report.txt >> $LOG
grep -h "^PF GATES" $C/auspac/gates/pf_gates_auspac_report.txt >> $LOG; grep -h "^HYB PARITY" $C/auspac/parity/hyb_monetary_irf_report.txt >> $LOG
( cd $C && python3 auspac/aux/check_mce_form.py | tail -1 | cut -c1-200 ) >> $LOG; ( cd $C && python3 auspac/aux/check_mce_form.py >/dev/null ) || stop "Check MF"
grep -q "^PF GATES (auspac, §6.5 PF half): ALL WALLS PASS" $C/auspac/gates/pf_gates_auspac_report.txt || stop "PF GATES not ALL WALLS PASS"
grep -q "^HYB PARITY.*TIER 1 STRUCTURAL WALLS PASS" $C/auspac/parity/hyb_monetary_irf_report.txt || stop "HY exhibit TIER 1 not PASS"
say "PF leg: PASS (W3e true, HY TIER 1 PASS), Check MF PASS"
say "---- $(date '+%H:%M:%S') mini in the clone (+eps_pibar_au, eps_tot_perm, eps_g, eps_i)"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_tot_perm,eps_g,eps_i zsh auspac/run_mini.sh SPL1C > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -hE "FAIL|MOVING" $EV/clone_mini.log | grep "req" | cut -c1-200 >> $LOG
say "SP.L1 CLONE END $(date '+%H:%M:%S')"
