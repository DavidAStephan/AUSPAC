#!/bin/zsh
# sp_p4_clone.sh -- ROW SP.P3+P4 (R267/R268, PREREG_SP_P3.md Addendum D): the VA-price history AND the estimated speeds (EC 0.08, L1 0.00) in ONE SCRATCH CLONE. Pilot (with a
# pre-prices snapshot for M3), C1, Check RC, the PF leg + Check MF, the mini, then SP.P0 on the clone's snapshot. Stops at the first failed bar.
# One MATLAB at a time; judge by tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spp4_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_p/clone_p4; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.P4 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.P4 CLONE START $(date '+%m-%d %H:%M:%S') | record blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_P3.py --root $C/auspac >> $LOG 2>&1 || stop "apply P3"
python3 $P/apply_SP_P4.py --root $C/auspac >> $LOG 2>&1 || stop "apply P4"
python3 - $C/auspac/run_pilot.m <<'PY' >> $LOG 2>&1 || stop "snapshot patch"
import sys; f = sys.argv[1]; s = open(f).read(); a = "    prices;\n"; assert s.count(a) == 1
open(f, 'w').write(s.replace(a, "    copyfile(fullfile(root, 'data', 'dbase_updated.mat'), fullfile(root, 'data', 'dbase_pre_prices.mat'));   % SP.P3 scratch snapshot\n" + a)); print('patched run_pilot.m: snapshot before prices')
PY
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -q "C1 verdict: PASS" $EV/c1_decl_diff.txt || stop "C1: a declaration changed"; say "C1: PASS (no declaration change)"
python3 -c "import re,sys; t=open(sys.argv[1]).read(); g=lambda n: float(re.search(r'(?m)^'+n+r' = ([^;]+);', t).group(1)); sys.exit(0 if abs(g('au_ecm_pac_pq')-0.08)<1e-12 and abs(g('au_pq_pac_L1'))<1e-12 else 1)" $C/auspac/model/consumption_joint.mod || stop "P1: price speeds not 0.08 / 0.00"
say "P1: PASS (au_ecm_pac_pq 0.08, au_pq_pac_L1 0.00)"
for b in prices wages; do say "  $b block report (clone vs record):"; diff <(grep -h "native\|NATIVE\|ANCHOR TEST" $REPO/auspac/blocks/${b}_block_report.txt | head -8) <(grep -h "native\|NATIVE\|ANCHOR TEST" $C/auspac/blocks/${b}_block_report.txt | head -8) | cut -c1-220 >> $LOG; done
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
cp $C/auspac/data/dbase_updated.mat $C/auspac/data/dbase_post_pilot.mat
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1 || stop "Check RC"
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPP4 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') export + PF battery leg (landing tier) + Check MF"
( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/clone_export.log 2>&1 )
( cd $C && env PF2_TIER=landing HYB_TIER=landing PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_battery.m')" > $EV/clone_pf.log 2>&1 )
grep -h "WITNESS\|WALL W3e" $C/auspac/gates/pf_gates_auspac_report.txt >> $LOG
grep -h "^PF GATES" $C/auspac/gates/pf_gates_auspac_report.txt >> $LOG; grep -h "^HYB PARITY" $C/auspac/parity/hyb_monetary_irf_report.txt >> $LOG
( cd $C && python3 auspac/aux/check_mce_form.py | tail -1 | cut -c1-200 ) >> $LOG; ( cd $C && python3 auspac/aux/check_mce_form.py >/dev/null ) || stop "Check MF"
grep -q "^PF GATES (auspac, §6.5 PF half): ALL WALLS PASS" $C/auspac/gates/pf_gates_auspac_report.txt || stop "PF GATES not ALL WALLS PASS"
grep -q "^HYB PARITY.*TIER 1 STRUCTURAL WALLS PASS" $C/auspac/parity/hyb_monetary_irf_report.txt || stop "HY exhibit TIER 1 not PASS"
say "PF leg: PASS (W3e true, HY TIER 1 PASS), Check MF PASS"
say "---- $(date '+%H:%M:%S') mini in the clone"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_tot_perm,eps_g,eps_i,eps_pQ_nm zsh auspac/run_mini.sh SPP4C > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -hE "FAIL|MOVING" $EV/clone_mini.log | grep "Q(T)" | sort -u | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') R0 measurement on the combined clone (control row = the landed speeds)"
( caffeinate -i $M -batch "addpath('$P/tools'); sp_p4_knockout('$EV/clone_knockout.txt', '$C/auspac', '$P/evidence/sp_p/clone_p3/sp_p0_pacnls_H.mat')" > $EV/clone_knockout.log 2>&1 ); grep -v BGP $EV/clone_knockout.txt | sed -n 3,4p | cut -c1-230 >> $LOG
say "SP.P4 CLONE END $(date '+%H:%M:%S')"
