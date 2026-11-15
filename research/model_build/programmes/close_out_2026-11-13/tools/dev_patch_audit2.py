#!/usr/bin/env python3
"""dev_patch_audit2.py -- Tier D patches for audit 2 (2026-11-15), chosen by the environment variable AUDIT2_ROWS (comma list).
Usage (run_dev.sh DEV_PATCH): AUDIT2_ROWS=G2,G3 python3 dev_patch_audit2.py <joint.mod>. Each edit asserts its anchor once.
  A1  the household income ratio is taken from potential: AU_YH_RATIO reads ... - AU_KDEEP (capital deepening counted once)
  G2  mining's growth-neutrality term multiplies the trend part of the target only (the efficiency-labour leg), not commodity-price changes
  G3  the mining expectation's target slot nets the public-absorption part of AU_S_BAR, as it nets the FEER part (row MF)
  B4  the CPI rent leg adds the inflation TARGET to the dwelling price inflation (which is net of the target), not the anchor AU_PIBAR
  A5  the household saving gap carries the income-tax payable leg that disposable income carries (row TX1's au_dis_tax)
  F6  the market price's belief target reads the GST gap with the *100 bridge row FC3 gave the consumer-price law
  F2  product taxes read the GST gap: AU_TLS_N + AU_TAU_GST_GAP*AU_EN_C, so a GST rise is not booked as market surplus
"""
import os, sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
rows = [r.strip() for r in os.environ.get('AUDIT2_ROWS', '').split(',') if r.strip()]
assert rows, 'AUDIT2_ROWS is empty'
E = {
 'A1': ('AU_YH_RATIO =', 'au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF);', 'au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-AU_KDEEP);'),
 'G2': ('diff(log(AU_IB_M)) =', 'pac_mining_pac_growth_neutrality_correction*diff(AU_IB_M_O(-1))', 'pac_mining_pac_growth_neutrality_correction*diff(AU_ELS_L(-1))'),   # au_ibm_leff = 1 (asserted below); this form keeps build_joint_mce's reader (row 4b-M5)
 'G3': ('pac_expectation_pac_mining =', '+au_theta_feer*AU_FEER_L(-1)))', '+au_theta_feer*AU_FEER_L(-1)+au_ga_on*au_ga_theta*AU_ABS_L(-1)))'),
 'B4': ('AU_PI_AU_RENT =', 'AU_PIBAR+AU_PI_Q_DW+res_AU_PI_AU_RENT;', 'au_piss_au+AU_PITAR_DEV+AU_PI_Q_DW+res_AU_PI_AU_RENT;'),
 'A5': ('AU_S_H_GAP =', 'AU_PROP_H_REAL_GAP*au_w_sav_p-au_c_share_sav*', 'AU_PROP_H_REAL_GAP*au_w_sav_p+(au_w_sav_l+au_w_sav_t+au_w_sav_p)*au_dis_tax*AU_TAU_PAYG_GAP-au_c_share_sav*'),
 'F6': ('AU_PQ_HAT =', 'AU_TAU_GST_GAP(-1)*au_pq_hat_gst', '100*AU_TAU_GST_GAP(-1)*au_pq_hat_gst'),
 'F2': ('AU_TLS_N =', 'au_tlsp_inv*AU_IV_L*AU_PGDP);', 'au_tlsp_inv*AU_IV_L*AU_PGDP) + AU_TAU_GST_GAP*AU_EN_C;'),
}
if 'G2' in rows:
    import re
    m = re.search(r'^au_ibm_leff\s*=\s*([0-9.eE+-]+)\s*;', t, re.M); assert m and float(m.group(1)) == 1.0, 'G2: au_ibm_leff is not 1'
for r in rows:
    head, old, new = E[r]
    assert t.count(old) == 1, '%s: the anchor occurs %d times' % (r, t.count(old))
    i = t.index(old); ln = t[t.rfind('\n', 0, i) + 1:i]
    assert ln.lstrip().startswith(head), '%s: the anchor is not on the "%s" line' % (r, head)
    t = t.replace(old, new); print('%s: applied' % r)
open(p, 'w', encoding='utf-8').write(t)
