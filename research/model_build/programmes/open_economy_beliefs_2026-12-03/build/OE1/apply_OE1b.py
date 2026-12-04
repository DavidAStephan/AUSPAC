#!/usr/bin/env python3
"""apply_OE1b.py -- programme OB, row OE1, form (b2): the import target's constant AND the ECM fitted to 2019Q4 (specs/OE1_SPEC.md sections 2, 7 K3,
10; register 1.-1238). BUILT, RUN ONLY IF K1 SENDS THE ROW THERE (P1's token form=b2); K3: (b2) is carried FOR THE PRINCIPAL only, never adopted
provisionally (the register reads the sample cut as conflicting with R272).

    python3 apply_OE1b.py <tree root>          edit <tree>/auspac/blocks/imports.m only
    python3 apply_OE1b.py <tree root> --dry    print the diff, write nothing

Every anchor is a literal asserted EXACTLY ONCE; a tree already carrying 'ROW OE1' or rangeB2 is REFUSED. imports.mod is not edited.
WHAT IT BUILDS: rangeB2 = rangeOLS(1):2019Q4 after rangeOLS (:31); both target passes on rangeB2 (:184, :196-197); AU_M_O then WRITTEN ON THE FULL
RANGE from the fitted constant (dyn_ols writes its fit only over the range it was given -- the spec's open question; this script does not rely on
either answer: it rebuilds the series and asserts it equals dyn_ols's own fit on the fit rows to 1e-12 and covers rangeOLS less its first quarter,
the shipped sample, oe1_probe.m SC7); the ECM rows (:209-211) on rangeB2. The perceived-law companion (:203) stays on rangeOLS.
The grep of tools that rewrite the AU_M_O equation is in apply_OE1c.py's header; (b2) does not change the equation, only the constant.
"""
import argparse, difflib, os, sys
ap = argparse.ArgumentParser(); ap.add_argument('root'); ap.add_argument('--dry', action='store_true'); a = ap.parse_args()
MF = os.path.join(os.path.abspath(a.root), 'auspac', 'blocks', 'imports.m')
mf = open(MF, encoding='utf-8').read()
for nm in ('ROW OE1', 'rangeB2', 'AU_M_SHIFT'):
    if nm in mf: sys.exit('REFUSED: %s already carries %s; restore the tree first' % (MF, nm))
TAG = 'ROW OE1 (b2), programme OB, register 1.-1238'
def sub1(t, anchor, new, where):
    n = t.count(anchor); assert n == 1, '%s: anchor found %d times (expected exactly 1): %r' % (where, n, anchor[:90]); return t.replace(anchor, new)
A_R = "rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));"
N_R = A_R + "\nassert(rangeOLS(end) >= dates('2019Q4'), 'imports ROW OE1 (b2): the block range ends before 2019Q4');\nrangeB2 = rangeOLS(1):dates('2019Q4');   % " + TAG + ": the target constant and the ECM fitted to 2019Q4; AU_M_O written on the full range"
A_P1 = "dyn_ols(dbase, {}, {'AU_IMP_TARGET'}, {}, {{'au_imp_tar_const', 'au_m_abs'}}, rangeOLS);"
N_P1 = "dyn_ols(dbase, {}, {'AU_IMP_TARGET'}, {}, {{'au_imp_tar_const', 'au_m_abs'}}, rangeB2);   % " + TAG
A_P2 = "{{'au_imp_tar_const'}}, rangeOLS);"
N_P2 = "{{'au_imp_tar_const'}}, rangeB2);   % " + TAG + """
% """ + TAG + """: the target on the FULL range from the constant fitted to 2019Q4, checked against dyn_ols's own fit on its rows
oe1_yh = dbase.AU_YHAT_NM_DEM.data; oe1_yh = [NaN; oe1_yh(1:end-1)];
oe1_mo = pval('au_imp_tar_const') + pval('au_m_abs')*dbase.AU_IAD_L.data + pval('au_gamma_m_ne_w')*dbase.AU_RPM_NE_GAP.data ...
       + pval('au_gamma_m_e_w')*dbase.AU_RPM_E_GAP.data + pval('chi_m_cyc_w')*oe1_yh;
oe1_in = false(dbase.nobs, 1); oe1_in((find(dbase.dates == rangeOLS(1)) + 1):find(dbase.dates == rangeOLS(end))) = true; oe1_mo(~oe1_in) = NaN;
oe1_fit = oo_.ols.AU_IMP_TARGET.Yhat; oe1_i0 = find(dbase.dates == oe1_fit.dates(1)); oe1_ft = oe1_fit.data(:);
assert(numel(oe1_i0) == 1 && max(abs(oe1_mo(oe1_i0:oe1_i0 + numel(oe1_ft) - 1) - oe1_ft)) < 1e-12, 'imports ROW OE1 (b2): the full-range target does not reproduce the fit to 2019Q4');
dbase.AU_M_O = dseries(oe1_mo, dbase.dates(1), 'AU_M_O');
assert(isequal(isfinite(dbase.AU_M_O.data), oe1_in & isfinite(oe1_mo)) && sum(isfinite(dbase.AU_M_O.data)) > numel(oe1_ft), 'imports ROW OE1 (b2): AU_M_O is not written on the full range');"""
L209 = "lmE = log(dbase.AU_M(rangeOLS).data); lmL = log(dbase.AU_M(rangeOLS-1).data); lmL2 = log(dbase.AU_M(rangeOLS-2).data); gmE = pval('au_g_m')/100;"
L210 = "yE = (lmE - lmL) - gmE - (dbase.AU_IAD_L(rangeOLS).data - dbase.AU_IAD_L(rangeOLS-1).data - dbase.AU_G_IAD(rangeOLS).data);"
L211 = "XE = [dbase.AU_M_O(rangeOLS-1).data - lmL, (lmL - lmL2) - gmE];"
f2 = mf
f2 = sub1(f2, A_R, N_R, 'imports.m rangeOLS (:31)')
f2 = sub1(f2, A_P1, N_P1, 'imports.m PASS 1 (:184)')
f2 = sub1(f2, A_P2, N_P2, 'imports.m PASS 2 (:196-197)')
for L, w in ((L209, ':209'), (L210, ':210'), (L211, ':211')):
    f2 = sub1(f2, L, L.replace('rangeOLS', 'rangeB2') + ('   % ' + TAG if w == ':209' else ''), 'imports.m ECM rows (%s)' % w)
if a.dry:
    sys.stdout.writelines(difflib.unified_diff(mf.splitlines(True), f2.splitlines(True), MF, MF + ' (OE1b)', n=0)); print('OE1b DRY: no file written'); sys.exit(0)
open(MF, 'w', encoding='utf-8').write(f2); print('OE1b APPLIED to %s (6 edits)' % MF)
