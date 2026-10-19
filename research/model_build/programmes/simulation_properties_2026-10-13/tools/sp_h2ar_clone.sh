#!/bin/zsh
# sp_h2ar_clone.sh -- ROW SP.H2a-R (PREREG_SP_H2aR.md): IB and M on data with relative prices net of their trends, in a SCRATCH CLONE. Pilot,
# C1 (three trend exogenous added), P1 (dbase identities), Check RC, the PF leg + Check MF, the mini. Stops at the first failed bar.
# One MATLAB at a time; judge by tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/sph2ar_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h2/clone_h2ar${H2AR_TAG:-}; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.H2a-R CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.H2a-R CLONE START $(date '+%m-%d %H:%M:%S') | record blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_H2aR.py --root $C/auspac ${H2AR_FLAGS:-} >> $LOG 2>&1 || stop "apply H2a-R"
# diagnosis only (clone): print the W3e witness per host
python3 - $C/auspac/gates/pf_gates_auspac.m <<'PY'
import sys
f=sys.argv[1]; s=open(f).read()
a="         w3h{w3k}, w3ec(w3k), w3rho(1,w3k,1), w3rho(1,w3k,2), w3E(1,w3k,1), w3E(1,w3k,2), w3E(1,w3k,3), w3n2, w3v);\nend\n"
b=a[:-4]+"    frep('      witness %-12s dust %d/%d  E(T*) %.3e %.3e %.3e  E(T*+60) %.3e %.3e %.3e  rel move %.3e\\n', w3h{w3k}, w3dust(1,w3k), w3dust(2,w3k), squeeze(w3E(1,w3k,:)), squeeze(w3E(2,w3k,:)), max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))));\nend\n"
assert s.count(a)==1; open(f,'w').write(s.replace(a,b))
PY
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the three trend terms"
import re, sys, os
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or (add and (m.group(1) != 'varexo' or add != ({'AU_RPK_TR'} if os.environ.get('H2AR_FLAGS', '') == '--ib-only' else {'AU_RPK_TR', 'AU_RPM_NE_TR', 'AU_RPM_E_TR'}))): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (only the three trend exogenous added)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 - $C/auspac/data/dbase_updated.mat $REPO/data/abs_expenditure_deflators_q.csv <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, csv, numpy as np, scipy.io as sio
d = sio.loadmat(sys.argv[1]); nm = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; y0 = str(d['INIT__'][0]); n = D.shape[0]
qs = ['%dQ%d' % (int(y0[:4]) + (int(y0[-1]) - 1 + i) // 4, (int(y0[-1]) - 1 + i) % 4 + 1) for i in range(n)]
g = lambda v: D[:, nm.index(v)].astype(float)
R = {r['date']: r for r in csv.DictReader(open(sys.argv[2]))}
def pi(col):
    lv = np.array([float(R[q][col]) if q in R and R[q][col] else np.nan for q in qs]); return np.r_[np.nan, 100 * np.diff(np.log(lv))]
ok = True
import os; ibo = os.environ.get('H2AR_FLAGS', '') == '--ib-only'
for v, col in [('AU_PI_IB', 'ipd_ib'), ('AU_PI_IH', 'ipd_ih'), ('AU_PI_X', 'ipd_x')] + ([] if ibo else [('AU_PI_M_E', 'mpi_fuel'), ('AU_PI_M', 'ipd_m')]):
    a, b = g(v), pi(col); m = np.isfinite(a) & np.isfinite(b); e = np.max(np.abs(a[m] - b[m]))
    print(f'P1 {v:10s} = 100 dlog {col:8s}: max |diff| {e:.2e} on {m.sum()} quarters'); ok &= e < 1e-10 and m.sum() > 100
raw = g('AU_P_IB_L') + g('AU_P_STAR_L') - g('AU_P_QNM_L'); rk = g('AU_RP_K') + g('AU_RPK_TR'); m = np.isfinite(raw) & np.isfinite(rk)
i0 = np.where(np.isfinite(g('AU_RP_K')))[0][0]; e = np.max(np.abs((raw[m] - raw[i0]) - rk[m]))
print(f'P1 AU_RP_K + AU_RPK_TR = re-centred raw relative price: max {e:.2e}; AU_RP_K(i0) {g("AU_RP_K")[i0]:+.2e}; trend slope {np.diff(g("AU_RPK_TR"))[-1]:+.4f} %/q')
ok &= e < 1e-10 and abs(g('AU_RP_K')[i0]) < 1e-12
for k in ([] if 'AU_RPM_NE_TR' not in nm else ['NE', 'E']):
    raw = (g('AU_P_M_%s_L' % k) + g('AU_P_STAR_L') - g('AU_P_QNM_L')) / 100; x = g('AU_RPM_%s_GAP' % k) + g('AU_RPM_%s_TR' % k); m = np.isfinite(raw) & np.isfinite(x)
    e = np.max(np.abs(raw[m] - x[m])); print(f'P1 AU_RPM_{k}_GAP + trend = raw: max {e:.2e}; slope {np.diff(g("AU_RPM_%s_TR" % k))[-1]:+.6f} /q'); ok &= e < 1e-10
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
for b in prices imports financial dwelling fiscal; do say "  $b block report (clone vs record):"; diff <(grep -h "native\|NATIVE\|ANCHOR TEST" $REPO/auspac/blocks/${b}_block_report.txt | head -8) <(grep -h "native\|NATIVE\|ANCHOR TEST" $C/auspac/blocks/${b}_block_report.txt | head -8) | cut -c1-220 >> $LOG; done
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1 || stop "Check RC"
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH2AR >/dev/null 2>&1)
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
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_tot_perm,eps_g,eps_i,eps_pQ_nm zsh auspac/run_mini.sh SPH2ARC > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -hE "FAIL|MOVING" $EV/clone_mini.log | grep "Q(T)" | sort -u | cut -c1-200 >> $LOG
say "SP.H2a-R CLONE END $(date '+%H:%M:%S')"
