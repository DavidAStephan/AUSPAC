#!/usr/bin/env python3
"""dev_patch_fi.py -- Tier D patch (2026-11-16, programme CO, batch FI): two candidate income-flow closures. Rows by env FI_ROWS
(default 'GI,CT'). SIZING FORM, NOT THE LANDING FORM: the terms are written in levels, so the variant's no-shock path carries their
launch values; every read is a difference from the variant's own no-shock path.
  GI  interest reaches a private account. Households' property income (AU_PROPN, $) gains the private sector's net interest income:
      what the budget pays on its debt (the interest term of AU_B_G, sign reversed) plus what the country earns on its net foreign
      assets (the interest term of AU_INC_OUT_GAP). Private net financial assets are national less government, so a deficit financed
      at home returns its interest to households and one financed abroad does not.
  CT  company tax is paid by owners. The budget books au_w_bG_cit*AU_TAU_CIT_GAP of GDP; resident owners pay their share out of
      property income and the foreign owners of mining pay the rest out of their income (AU_OWN_N).
Usage (run_dev.sh DEV_PATCH): python3 dev_patch_fi.py <joint.mod>"""
import os, sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
rows = [r for r in os.environ.get('FI_ROWS', 'GI,CT').split(',') if r]
GOVINT = ('((AU_I_G_GAP+au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*(AU_W_G_GAP(-1)+au_w_G_ss)*AU_YEN(-1)/AU_YEN'
          '-au_w_G_ss*(au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*exp((-(AU_PITAR_DEV+au_g_y+au_pi_ss))/100))')
assert GOVINT[1:-1] in t, 'the budget interest term is not in AU_B_G as written here'
SR = 'AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M)'
old = 'AU_PROPN =  exp(AU_PROPADJ + (AU_SH_DIST - au_sh_dist0)/au_sh_dist0)*AU_VA_DIST;'
assert t.count(old) == 1, 'AU_PROPN occurs %d times' % t.count(old)
add = ''
if 'GI' in rows:
    add += ' + AU_YEN*(-%s + AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100/100)' % GOVINT; print('GI applied')
if 'CT' in rows:
    add += ' - AU_YEN*au_w_bG_cit*AU_TAU_CIT_GAP*%s' % SR
    o2 = '-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));'
    i = t.index(o2); assert t.count(o2) == 1 and t[t.rfind('\n', 0, i) + 1:i].lstrip().startswith('AU_OWN_N ='), 'CT: AU_OWN_N anchor'
    t = t.replace(o2, o2[:-1] + ' - 100*au_w_bG_cit*AU_TAU_CIT_GAP*(1-%s);' % SR); print('CT applied')
t = t.replace(old, old[:-1] + add + ';')
open(p, 'w', encoding='utf-8').write(t)
