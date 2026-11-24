#!/usr/bin/env python3
"""apply_PHT.py -- ROW PHT (2026-11-22, the review after batch TR2): the house-price law of auspac/blocks/dwelling.m REVIEW ROW 4.3 is fitted with a
constant, a linear trend and a trend that stops at 2003Q3 in the fit (regressors that stay OUT of the law, batch TR2's method). 2003Q3 is the best-fitting
kink on a half-yearly grid 1999-2019 (evidence/a3/rv/pht_kink_t0.txt). The row's own rules then run unchanged on the new estimates: the two speeds are
adopted if they reject the reference, the housing-demand loading keeps the reference's long run, the real-rate loading is ruling R446's -0.47 under its
acceptance test. AUSPAC_PHT=notrend restores the fit before the row.   python3 apply_PHT.py --root <tree>"""
import os, sys
assert sys.argv[1] == '--root'; ROOT = os.path.abspath(sys.argv[2])
p = os.path.join(ROOT, 'auspac', 'blocks', 'dwelling.m'); t = open(p, encoding='utf-8').read(); assert 'ROW PHT' not in t
def sub(t, a, b, what):
    assert t.count(a) == 1, '%s: anchor occurs %d times' % (what, t.count(a)); return t.replace(a, b)
t = sub(t, "ph4_y = ph_dl(ph4_t); ph4_X = [ph_dl(ph4_t-1), uc_rr(ph4_t-1), -(ph_gp(ph4_t-1) - ph_eqh(ph4_t-1)), ph4_hd(ph4_t-1)];\n",
        "ph4_y = ph_dl(ph4_t); ph4_X = [ph_dl(ph4_t-1), uc_rr(ph4_t-1), -(ph_gp(ph4_t-1) - ph_eqh(ph4_t-1)), ph4_hd(ph4_t-1)];\n"
        "% ⭐ ROW PHT (2026-11-22, the review after batch TR2): target trends in the FIT only, batch TR2's method. The level gap carries the long price rise to 2003;\n"
        "% with no trend the fit reads it as slow adjustment (speed 0.030, t 1.9) and finds no rate effect (+0.004). A constant, a linear trend and one that stops\n"
        "% at 2003Q3 (the best-fitting kink, half-yearly grid 1999-2019) are regressors of the fit and stay out of the law. AUSPAC_PHT=notrend restores the fit before.\n"
        "ph4_how = 'no trend in the fit (AUSPAC_PHT=notrend)';\n"
        "if ~strcmp(getenv('AUSPAC_PHT'), 'notrend')\n"
        "    ph4_kq = find(dbase.dates == dates('2003Q3')); assert(isscalar(ph4_kq), 'dwelling ROW PHT: 2003Q3 is not on the data base');\n"
        "    ph4_X = [ph4_X, ones(numel(ph4_t), 1), ph4_t - 1, min(ph4_t - 1, ph4_kq)];\n"
        "    ph4_how = 'ROW PHT: fitted with a constant, a linear trend and a trend that stops at 2003Q3 (regressors of the fit, not in the law)';\n"
        "end\n", 'the regressors')
t = sub(t, "ph4_se = sqrt(diag((ph4_e'*ph4_e)/(numel(ph4_y) - 4) * inv(ph4_X'*ph4_X)));", "ph4_se = sqrt(diag((ph4_e'*ph4_e)/(numel(ph4_y) - size(ph4_X, 2)) * inv(ph4_X'*ph4_X)));", 'degrees of freedom')
a = "fprintf(fid, '    OLS of the house-price law as it ships, 1995Q1 on without 2020Q1-2021Q4, T %d:\\n', numel(ph4_y));\n"
t = sub(t, a, a + "fprintf(fid, '    %s\\n', ph4_how);\n", 'the report line')
open(p, 'w', encoding='utf-8').write(t); print('ROW PHT applied to %s: dwelling.m REVIEW ROW 4.3, the fit with target trends' % ROOT)
