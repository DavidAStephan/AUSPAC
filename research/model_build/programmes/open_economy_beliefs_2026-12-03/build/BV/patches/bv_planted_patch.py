#!/usr/bin/env python3
"""bv_planted_patch.py -- row BV, run R5 (BV_SPEC sections 6 and 9): the PLANTED MODEL control. Tier D (DEV_PATCH). Usage: python3 bv_planted_patch.py <joint.mod>

The believed policy-rate persistence a1_i is set to 0.85 (from the ported 0.93) in the scratch companion; probes/bv_pv.m re-derives AU_PV_I on it
and writes evidence/BV_literals_PLANT_A1.json. This patch writes into the joint copy:
  * the AU_BS_I_GAP law with 0.85 (the record's print form, the other values the reference's);
  * AU_PV_I's thirteen gap loadings from BV_literals_PLANT_A1.json (MC5 form: 0.03*AU_I_GAP + 0.97*(...) + 1*(AU_IBAR-au_iss_dom)).
Nothing else (AU_PV_I_UIP, AU_PV_PID, AU_PV_FRB stay the record's), so the read isolates the ten-year channel.
PREDICTION, printed: the R0 eps_i ten-year response at Q1 = 0.03 + 0.97*h_i(0.85) pp annualised (+-0.002), and below the record's 0.2296.
Token: 'BV PLANTED PATCH: DONE'."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L

p = sys.argv[1]
t = L.rd(p)
vp = os.path.join(L.REPO, L.VALS_REL)
assert L.vals_set_tag(vp) is None, 'bv_planted_patch: the live core carries an estimate overlay; the plant is defined on the reference core'
V = L.read_vals(vp)
assert V['bc_a1_i'] == 0.93, 'bv_planted_patch: the reference a1_i is not 0.93'
V['bc_a1_i'] = 0.85
J = L.literals_json('PLANT_A1')
assert J.get('set') == 'PLANT_A1' and abs(float(J.get('a1_i', 0)) - 0.85) < 1e-15, 'bv_planted_patch: BV_literals_PLANT_A1.json is not the a1_i 0.85 plant'
rhs, _ = L.bs_rhs(V)
t = L.set_joint_line(t, 'AU_BS_I_GAP', rhs['AU_BS_I_GAP'])
_, r = L.joint_line(t, 'AU_PV_I')
Lp = L.parse_lit('AU_PV_I', r)
new = {k: J['pv_i'][k] for k in L.R31_KEYS if k != 'AU_IBAR'}
assert set(new) == set(L.lit_values(Lp)), 'bv_planted_patch: the AU_PV_I terms are not the thirteen of the JSON'
t = L.set_joint_line(t, 'AU_PV_I', L.rebuild_lit(Lp, new))
L.wr(p, t)
h = J['pv_i']['AU_I_GAP']
print('bv_planted_patch: AU_BS_I_GAP law at a1_i 0.85: %s' % rhs['AU_BS_I_GAP'])
print('bv_planted_patch: AU_PV_I loading on AU_I_GAP %.12f (record 0.206162049959)' % h)
print('BV PLANT PREDICTION: R0 eps_i i10y_ann_pp at Q1 = 0.03 + 0.97*%.6f = %.4f (band +-0.002; must FALL from the record 0.2296)' % (h, 0.03 + 0.97 * h))
print('BV PLANTED PATCH: DONE')
