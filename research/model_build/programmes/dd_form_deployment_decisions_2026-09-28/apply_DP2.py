#!/usr/bin/env python3
"""apply_DP2.py -- ROW DP2 (R139, PREREG_DP2.md): the foreign-owned mining deduction in household income re-weighted to potential's own
mining elasticity: phi_fo_w_qn_m := phi_fo * eps_mining, eps_mining READ from evidence/dp2/tier0.txt's 'RULE eps_mining(Q100) = x' line
(the arm and statistic named in specs/SPEC_DP2_mining_arm.md, committed before the measurement), never typed.
Two anchors: blocks/consumption.m (the port line) and blocks/consumption.mod (the placeholder, set to the derived value).
Every anchor asserted exactly once; a sentinel refuses a second run. Usage: apply_DP2.py [--root <dd_twin dir>] [--dry]"""
import sys, pathlib, re
args = sys.argv[1:]; dry = '--dry' in args
here = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else here.parents[1] / 'dd_twin'
SENT = 'ROW DP2 (R139'
m = re.search(r'^RULE eps_mining\(Q100\) = ([0-9.]+)\s+-> phi_fo_w_qn_m := au_phi_fo \* eps_mining = ([0-9.]+) \* [0-9.]+ = ([0-9.]+)',
              (here / 'evidence' / 'dp2' / 'tier0.txt').read_text(), re.M)
if not m: sys.exit('apply_DP2: REFUSED -- the RULE line is absent from evidence/dp2/tier0.txt')
eps, phi_fo, val = m.group(1), float(m.group(2)), float(m.group(3))
if abs(phi_fo * float(eps) - val) > 1e-6: sys.exit('apply_DP2: REFUSED -- the RULE line does not multiply out')
C = root / 'blocks' / 'consumption.m'; CM = root / 'blocks' / 'consumption.mod'
tc, tm = C.read_text(), CM.read_text()
if SENT in tc or SENT in tm: sys.exit('apply_DP2: REFUSED -- sentinel present (already applied)')
EC = [("port.phi_fo_w_qn_m          = pprod('phi_fo') * pprod('w_qn_m');   % P63: the mining slice of the income base",
       f"port.phi_fo_w_qn_m          = pprod('phi_fo') * {eps};   % ROW DP2 (R139, register 1.-681): the foreign-owned mining slice weighted by "
       f"POTENTIAL's own mining elasticity eps_mining = dlog Y*/dq at Q100 on a permanent +0.01 res_AU_IB_M arm "
       f"(research/model_build/programmes/dd_form_deployment_decisions_2026-09-28/evidence/dp2/tier0.txt; spec committed before the measurement); was phi_fo*w_qn_m "
       f"(P63), which subtracted more than mining adds to potential (F-DH5a)")]
EM = [("phi_fo_w_qn_m = 0.0826;   % P63: phi_fo*w_qn_m, the foreign-owned mining slice of the income base (READ)",
       f"phi_fo_w_qn_m = {val:.6f};   % ROW DP2 (R139, register 1.-681): phi_fo*eps_mining, derived in consumption.m (was P63 phi_fo*w_qn_m 0.0826)")]
for name, t, E in (('consumption.m', tc, EC), ('consumption.mod', tm, EM)):
    for old, new in E:
        n = t.count(old)
        if n != 1: sys.exit(f'apply_DP2: REFUSED -- anchor found {n}x in {name}: {old[:70]}')
BAD = re.compile(r'(?i)\b(feeds nothing|reporting[- ]only|read by nothing|has no driver|inert)\b')
for _, new in EC + EM:
    if BAD.search(new): sys.exit('apply_DP2: REFUSED -- a new line carries a Check T claim phrase')
print(f'apply_DP2: E0 PASS -- 1 + 1 anchors found exactly once; eps_mining {eps} READ from tier0.txt; phi_fo_w_qn_m = {phi_fo} * {eps} = {val:.6f}')
if dry: sys.exit(0)
for old, new in EC: tc = tc.replace(old, new, 1)
for old, new in EM: tm = tm.replace(old, new, 1)
C.write_text(tc); CM.write_text(tm)
print(f'apply_DP2: applied to {C} and {CM}')
