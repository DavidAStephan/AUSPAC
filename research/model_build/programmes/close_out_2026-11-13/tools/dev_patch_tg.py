#!/usr/bin/env python3
"""dev_patch_tg.py -- Tier D patch (2026-11-15 evening, programme CO): two candidate rows on the commodity arm's accounts. Rows by env
TG_ROWS (default 'TR').
  TR  finding F3: household transfers read the WHOLE budget stabiliser (the resource-driven part is no longer netted out), so the public
      share of a windfall reaches households through measured income, as the budget pays it. Read WITH DEV_SET au_c_tg=0 (the target's
      trading-gain term off): the reference models' target carries measured income only.
  C2  finding C2: the foreign owners are paid on the mining surplus NET of depreciation (au_delta_k_m x the mining capital stock at the
      business-investment price). The reference path of the owners' income is filled from the same equation, so only deviations move.
Usage (run_dev.sh DEV_PATCH): python3 dev_patch_tg.py <joint.mod>"""
import os, sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
rows = [r for r in os.environ.get('TG_ROWS', 'TR').split(',') if r]
if 'TR' in rows:
    old = '(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1))/au_tau_G_ss'
    assert t.count(old) == 2, 'TR: the netted stabiliser occurs %d times (expected in AU_TR_H_FISC and AU_TR_H_REAL_GAP)' % t.count(old)
    for head in ('AU_TR_H_FISC =', 'AU_TR_H_REAL_GAP ='):
        assert any(l.lstrip().startswith(head) and old in l for l in t.split('\n')), 'TR: %s does not carry the term' % head
    t = t.replace(old, 'AU_TAU_G_GAP(-1)/au_tau_G_ss'); print('TR applied')
if 'C2' in rows:
    old = '(1-au_chi_cit_gos)*AU_GOS_M/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));'
    assert t.count(old) == 1, 'C2: the owners term occurs %d times' % t.count(old)
    i = t.index(old); assert t[t.rfind('\n', 0, i) + 1:i].lstrip().startswith('AU_OWN_N ='), 'C2: the term is not on the AU_OWN_N line'
    t = t.replace(old, '(1-au_chi_cit_gos)*(AU_GOS_M-au_delta_k_m*exp(AU_KM_L(-1)+(AU_P_IB_L+AU_P_STAR_L+AU_PADJ_IB)/100))/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));')
    print('C2 applied')
open(p, 'w', encoding='utf-8').write(t)
