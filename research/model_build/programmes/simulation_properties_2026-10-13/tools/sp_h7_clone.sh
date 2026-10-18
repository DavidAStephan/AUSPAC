#!/bin/zsh
# sp_h7_clone.sh -- ROW SP.H7 (R277, PREREG_SP_H7.md): AU_W = compensation per EMPLOYEE (LFS employee shares), in a SCRATCH CLONE. Pilot,
# C1 (four new exogenous AU_ESH_*), P1 (dbase identities), Check RC, the PF leg + Check MF, the mini. Stops at the first failed bar.
# One MATLAB at a time; judge by tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/sph7_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h7/clone_h7; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.H7 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.H7 CLONE START $(date '+%m-%d %H:%M:%S') | record blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_H7.py --root $C/auspac >> $LOG 2>&1 || stop "apply H7"
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the four AU_ESH_*"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or (add and (m.group(1) != 'varexo' or add != {'AU_ESH_M', 'AU_ESH_NMK', 'AU_ESH_AG', 'AU_ESH_MKT'})): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (only the four AU_ESH_* added)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 - $REPO/auspac/data/dbase_updated.mat $C/auspac/data/dbase_updated.mat $REPO/data/lfs_employee_shares_by_sector_q.csv <<'PY' >> $LOG 2>&1 || stop "P1: dbase identities"
import sys, csv, numpy as np, scipy.io as sio
def load(f):
    d = sio.loadmat(f); n = [str(x[0]) for x in d['NAMES__'].ravel()]; y0 = str(d['INIT__'][0]); return d['DATA__'], n, y0
R, nr, y0 = load(sys.argv[1]); Cc, nc, y1 = load(sys.argv[2]); assert y0 == y1 and R.shape[0] == Cc.shape[0], 'P1: the panels differ'
g = lambda D, n, v: D[:, n.index(v)].astype(float); ok = True
for v in ['AU_COE', 'AU_N', 'AU_N_MKT', 'AU_N_M', 'AU_N_NMK', 'AU_N_AG']:
    a, b = g(R, nr, v), g(Cc, nc, v); same = np.array_equal(np.isnan(a), np.isnan(b)) and np.array_equal(a[~np.isnan(a)], b[~np.isnan(b)])
    print(f'P1 {v}: byte-identical {same}'); ok &= same
E = {j: g(Cc, nc, 'AU_ESH_' + j) for j in ('M', 'NMK', 'AG', 'MKT')}
esh = (g(Cc, nc, 'AU_N_M') * E['M'] + g(Cc, nc, 'AU_N_NMK') * E['NMK'] + g(Cc, nc, 'AU_N_AG') * E['AG'] + g(Cc, nc, 'AU_N_MKT') * E['MKT']) / g(Cc, nc, 'AU_N')
dw = np.log(g(R, nr, 'AU_W')) - np.log(g(Cc, nc, 'AU_W')) - np.log(esh); m = np.isfinite(dw)
print(f'P1 log W(record) - log W(clone) - log esh: max {np.max(np.abs(dw[m])):.2e} on {m.sum()} quarters; esh first {esh[0]:.4f} launch {esh[-1]:.4f}'); ok &= np.max(np.abs(dw[m])) < 1e-12
inr = all(np.all((E[j] > 0) & (E[j] <= 1)) for j in E); print(f'P1 AU_ESH_* inside (0, 1]: {inr}'); ok &= inr
S = {r['date']: r for r in csv.DictReader(open(sys.argv[3]))}
q0, n0 = int(y0[:4]), int(y0[-1]); qs = ['%dQ%d' % (q0 + (n0 - 1 + i) // 4, (n0 - 1 + i) % 4 + 1) for i in range(R.shape[0])]
ins = [i for i, q in enumerate(qs) if q in S]
e2 = max(abs(E[j][i] - float(S[qs[i]]['share_%s_sa' % j.lower()])) for j in E for i in ins)
print(f'P1 AU_ESH_* vs the CSV SA shares inside {qs[ins[0]]}..{qs[ins[-1]]}: max {e2:.2e}'); ok &= e2 < 1e-12
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
for b in wages prices; do say "  $b block report (clone vs record):"; diff <(grep -h "native\|NATIVE\|ANCHOR TEST" $REPO/auspac/blocks/${b}_block_report.txt | head -8) <(grep -h "native\|NATIVE\|ANCHOR TEST" $C/auspac/blocks/${b}_block_report.txt | head -8) | cut -c1-220 >> $LOG; done
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1 || stop "Check RC"
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH7 >/dev/null 2>&1)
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
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_tot_perm,eps_g,eps_i,eps_pQ_nm zsh auspac/run_mini.sh SPH7C > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -hE "FAIL|MOVING" $EV/clone_mini.log | grep "Q(T)" | sort -u | cut -c1-200 >> $LOG
say "SP.H7 CLONE END $(date '+%H:%M:%S')"
