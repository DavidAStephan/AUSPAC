#!/usr/bin/env python3
"""apply_IG6.py -- ROW IG6 (ROW_IG6_SPEC.md): the non-market shock recast as a non-market EFFICIENCY shock. Anchors asserted once; a sentinel."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
SENT = 'ROW IG6 (register 1.-555)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_IG6: {rel} already carries the sentinel')
    for old, new, what in pairs:
        n = t.count(old)
        if n != 1: sys.exit(f'apply_IG6: {rel}: anchor for {what} found {n} times')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_IG6: edited {rel}')


edit('blocks/fiscal.mod', [('                  - au_w_qn_nmk*AU_QN_NMK_L + au_w_qn_nmk*AU_EPS_NMK;\n',
     f'                  - au_w_qn_nmk*AU_QN_NMK_L;   // {SENT}: production\'s + w_qn_nmk*eps_nmk is GONE -- under P-4 non-market GVA is set by G and IG;\n'
     '                  // the shock is a non-market EFFICIENCY shock now (AU_NMKS in supply.mod, read by the non-market employment leaf). DEPARTURE.\n', 'the eps leg')])
edit('blocks/fiscal.m', [('    d8_raw(t) = d8_qd(t) - d8_wnmk*d8_qn(t) + d8_wnmk*d8_eps(t);\n',
     f'    d8_raw(t) = d8_qd(t) - d8_wnmk*d8_qn(t);   % {SENT}: the eps leg left the law (d8_eps is identically 0 here anyway, C-D1)\n', 'the history law')])
edit('blocks/supply.mod', [
    ('AU_NLEAF_M AU_NLEAF_NMK AU_NLEAF_AG   // ROW IG5', f'AU_NMKS   // {SENT}: non-market EFFICIENCY, the persistent carrier of the non-market shock\nAU_NLEAF_M AU_NLEAF_NMK AU_NLEAF_AG   // ROW IG5', 'var'),
    ('AU_Q_M AU_Q_NMK AU_Q_AG AU_KM_L   // STAGE M3', f'AU_EPS_NMK   // {SENT}: the non-market shock innovation (fiscal block, identically 0 on history), foreign read\nAU_Q_M AU_Q_NMK AU_Q_AG AU_KM_L   // STAGE M3', 'varexo'),
    ('  AU_NLEAF_NMK = au_n_q_nmk*(log(AU_Q_NMK) - AU_ELS_L) + AU_NADJ_NMK;\n',
     f'  // {SENT}: sector EFFICIENCY enters where aggregate efficiency (AU_EFF_L inside AU_ELS_L) does -- a positive non-market shock means\n'
     '  // fewer workers for the same G (PEER-A c1nehuc*deffhuc). AU_NMKS is 0 on history and on every no-shock path, so it carries no residual.\n'
     "  [name='AU_NMKS']\n  AU_NMKS = au_rho_nmk*AU_NMKS(-1) + AU_EPS_NMK;\n"
     '  AU_NLEAF_NMK = au_n_q_nmk*(log(AU_Q_NMK) - AU_ELS_L - AU_NMKS) + AU_NADJ_NMK;\n', 'the leaf'),
])
edit('blocks/supply.m', [
    ("for ph34 = {'AU_NLEAF_M',0;", f"for ph34 = {{'AU_EPS_NMK',0; 'AU_NMKS',0; 'AU_NLEAF_M',0;", 'the placeholders'),
    ("     'AU_DWS'}, false);", "     'AU_DWS', 'AU_NMKS'}, false);   % ROW IG6: RULE 15", 'the cherrypick list'),
])
cm = R / 'aux/coverage_map_pin.txt'; L = cm.read_text().split('\n')
k = [i for i, x in enumerate(L) if x.startswith('yhat_nmk_dem | AU_YHAT_NMK_DEM | PORT |')]; assert len(k) == 1
L[k[0]] = L[k[0]].replace('yhat_nmk_dem | AU_YHAT_NMK_DEM | PORT |', 'yhat_nmk_dem | AU_YHAT_NMK_DEM | DDFORM | ⭐ ROW IG6 (register §1.-555, 2026-09-24): the w_qn_nmk*eps_nmk term REMOVED -- under P-4 non-market GVA is set by public demand, and the shock is a non-market EFFICIENCY shock in the employment leaf (AU_NMKS); a departure from production. [superseded 2026-09-24] PORT:', 1)
cm.write_text('\n'.join(L)); print('apply_IG6: coverage row yhat_nmk_dem PORT -> DDFORM')
cp = R / 'aux/coverage_pin.txt'; t = cp.read_text(); assert t.count('COVERAGE | 159') == 1
cp.write_text(t.replace('COVERAGE | 159', 'COVERAGE | 158   # RE-BASED 159 -> 158 by register §1.-555 (ROW IG6: yhat_nmk_dem PORT -> DDFORM, a departure)'))
print('apply_IG6: done')
