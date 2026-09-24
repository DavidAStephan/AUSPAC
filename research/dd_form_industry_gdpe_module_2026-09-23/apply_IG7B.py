#!/usr/bin/env python3
"""apply_IG7B.py -- ROW IG7b (ROW_IG7B_SPEC.md; register 1.-571): mining corporate cash flow from mining GOS.
  identities  AU_CF_M = log(AU_GOS_M) - (AU_P_IB_L + AU_P_STAR_L + AU_PADJ_IB)/100 - AU_KM_L   (the mining profit rate on capital)
  mining.mod  AU_CF_IBM_GAP = (1 - au_s_rent_m)*AU_CF_M + AU_CFADJ    (AU_CFADJ time-varying on history so the CF history IS the proxy's)
  build_sector_layer  AU_CF_M history by its identity; AU_CFADJ = proxy - (1 - s_rent)*AU_CF_M on history, carried, held at launch
Anchors asserted with their EXPECTED COUNT; a sentinel refuses a second application. Usage: python3 apply_IG7B.py [--root <dd_twin dir>]."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW IG7b (register 1.-571)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_IG7B: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_IG7B: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_IG7B: edited {rel} ({len(pairs)} anchors)')


edit('simulation/identities/endogenous.inc', [("\n\tAU_HH_DIR\n", "\n\tAU_HH_DIR\n\tAU_CF_M\n", 1, 'endogenous')])
edit('simulation/identities/model.inc', [
    ("[name='AU_GOS_AG', type='longrun']\nAU_GOS_AG = AU_VN_AG - AU_COE_AG;\n",
     "[name='AU_GOS_AG', type='longrun']\nAU_GOS_AG = AU_VN_AG - AU_COE_AG;\n\n"
     "[name='AU_CF_M', type='longrun']\n"
     "AU_CF_M = log(AU_GOS_M) - (AU_P_IB_L + AU_P_STAR_L + AU_PADJ_IB)/100 - AU_KM_L;   // " + SENT + ": the mining profit rate on capital, log -- mining GOS at the actual investment-goods price over the mining capital stock\n",
     1, 'CF_M identity'),
])
edit('data/build_sector_layer.m', [
    ("gdpi = cm + cn + ca + ck + gm + gnm + gnk + VN(:, 4) + gag + tlsn; dbase.AU_GDPI_N = dseries(gdpi, d0, 'AU_GDPI_N');\n",
     "gdpi = cm + cn + ca + ck + gm + gnm + gnk + VN(:, 4) + gag + tlsn; dbase.AU_GDPI_N = dseries(gdpi, d0, 'AU_GDPI_N');\n"
     "% " + SENT + ": the mining profit rate and the cash-flow adjuster. AU_CFADJ is TIME-VARYING on history, so AU_CF_IBM_GAP's history stays the\n"
     "% ported proxy (1 - s_rent)*AU_PCOM_L that mining.m built; carried backward and forward, held at launch -- the projection's cash flow\n"
     "% moves with the profit rate from the proxy's launch level. s_rent READ (production's s_rent_m, as mining.m ports it).\n"
     "cfm = log(gm) - (g('AU_P_IB_L') + g('AU_P_STAR_L') + PA.IB)/100 - g('AU_KM_L'); dbase.AU_CF_M = dseries(cfm, d0, 'AU_CF_M');\n"
     "cfadj = g('AU_CF_IBM_GAP') - (1 - pprod('s_rent_m'))*cfm; f1c = find(isfinite(cfadj), 1); f2c = find(isfinite(cfadj), 1, 'last');\n"
     "assert(~isempty(f1c) && f2c - f1c > 60, 'build_sector_layer ROW IG7b: the cash-flow adjuster has too few finite quarters');\n"
     "cfadj(1:f1c-1) = cfadj(f1c); cfadj(f2c+1:end) = cfadj(f2c); dbase.AU_CFADJ = dseries(cfadj, d0, 'AU_CFADJ');\n"
     "fprintf('build_sector_layer ROW IG7b: AU_CF_M %s..%s, sd %.4f; AU_CFADJ held at %+.4f\\n', char(dq(f1c)), char(dq(f2c)), std(cfm(isfinite(cfm))), cfadj(end));\n",
     1, 'CF_M history'),
])
edit('blocks/mining.mod', [
    ("  AU_CF_IBM_GAP = (1 - au_s_rent_m)*AU_PCOM_L;",
     "  // " + SENT + ": the cash flow is the mining PROFIT RATE (identities AU_CF_M: mining GOS at investment-goods prices over mining\n"
     "  // capital), of which the non-rent share accrues to reproducible capital. AU_CFADJ (time-varying on history) keeps the history the\n"
     "  // ported proxy (1 - s_rent)*AU_PCOM_L. Mining capital now feeds back through the profit rate, a departure from production.\n"
     "  AU_CF_IBM_GAP = (1 - au_s_rent_m)*AU_CF_M + AU_CFADJ;", 1, 'CF equation'),
])
edit('blocks/mining.m', [
    ("dbase.AU_CF_IBM_GAP = dseries(l1_cf, dbase.dates(1), 'AU_CF_IBM_GAP');",
     "dbase.AU_CF_IBM_GAP = dseries(l1_cf, dbase.dates(1), 'AU_CF_IBM_GAP');\n"
     "% " + SENT + ": placeholder histories for the two new reads, satisfying the new law EXACTLY (CF_M = PCOM_L, CFADJ = 0 gives the proxy);\n"
     "% build_sector_layer.m (pilot step 6z, after mining GOS exists) overwrites both with the true series, the law still holding.\n"
     "dbase.AU_CF_M = dseries(dbase.AU_PCOM_L.data, dbase.dates(1), 'AU_CF_M'); dbase.AU_CFADJ = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_CFADJ');", 1, 'placeholders'),
])
t = (R / 'blocks/mining.mod').read_text()
# the two foreign reads: after the block's AU_PCOM_L varexo line if it is one, else at the top of the first varexo block
import re
m = re.search(r'\nvarexo\n', t)
if not m: sys.exit('apply_IG7B: mining.mod has no varexo block')
t = t[:m.end()] + 'AU_CF_M    // ' + SENT + ': the mining profit rate (identities) and the cash-flow adjuster -- foreign reads\nAU_CFADJ\n' + t[m.end():]
(R / 'blocks/mining.mod').write_text(t); print('apply_IG7B: mining.mod varexo AU_CF_M, AU_CFADJ')
print('apply_IG7B: done')
