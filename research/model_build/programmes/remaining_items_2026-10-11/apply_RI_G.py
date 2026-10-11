#!/usr/bin/env python3
"""apply_RI_G.py -- ROW RI.G (PREREG_RI_G.md): the pandemic quarters (2020Q1-2021Q4) treated EXACTLY (one free dummy per quarter, row LB1's
device) in the two estimators G1 found carrying the post-COVID failure: E1-pq (prices.m, the conditional NLS of the price host's lag) and
E1-w (wages.m, the OLS of the wage lag under dynamic homogeneity). Each adoption rule is unchanged (|t| >= 1.96 else the ported value) and
now reads the ex-2020Q1-2021Q4 estimate; the full-sample estimate is printed beside it as the comparator.
Usage: python3 apply_RI_G.py [--root <auspac dir>] [--dry]. Anchors asserted once; a second run refuses on the sentinel ROW RI.G."""
import sys, pathlib, shutil
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
dry = '--dry' in sys.argv
texts = {}
def rep(rel, old, new):
    p = root / rel
    if rel not in texts:
        texts[rel] = p.read_text(encoding='utf-8')
        assert 'ROW RI.G' not in texts[rel], (rel, 'sentinel ROW RI.G already present -- refusing a second run')
    s = texts[rel]; assert s.count(old) == 1, (rel, s.count(old), old[:90]); texts[rel] = s.replace(old, new)
# (a) prices.m E1-pq: the adoption reads the ex-2020Q1-2021Q4 conditional NLS
rep('blocks/prices.m',
    "L1p_tag = sprintf('b1_pQ, ported (ROW E1-pq: conditional NLS %+.4f, t %.2f < 1.96)', cL1p, tL1p);\n"
    "if abs(tL1p) >= 1.96, port_host.au_pq_pac_L1 = cL1p; L1p_tag = sprintf('ESTIMATED (ROW E1-pq, R89: NLS conditional on the fixed EC and ULC legs, t %.2f)', tL1p); end\n",
    "% ⭐ ROW RI.G (register §1.-796, PREREG_RI_G.md): the lag is decided on the ex-2020Q1-2021Q4 sample (row LB1's device: one free dummy per\n"
    "% quarter, prices_xcovid_nls.m); the full-sample conditional NLS above is the printed comparator. On the cut sample to 2022Q2 the\n"
    "% full-sample fit gave 2.23 (t 81.7), an explosive lag that made the pilot gate's WALL 3 counterfactual fail (G1).\n"
    "xp = prices_xcovid_nls(dbase, rangePAC, eparams_pc);\n"
    "L1p_tag = sprintf('b1_pQ, ported (ROW RI.G: ex-2020Q1-2021Q4 conditional NLS %+.4f, t %.2f < 1.96; full-sample comparator %+.4f, t %.2f)', xp.cL1, xp.tL1, cL1p, tL1p);\n"
    "if abs(xp.tL1) >= 1.96, port_host.au_pq_pac_L1 = xp.cL1; L1p_tag = sprintf('ESTIMATED (ROW RI.G, R89: NLS conditional on the fixed EC and ULC legs, ex-2020Q1-2021Q4, t %.2f; full-sample comparator %+.4f, t %.2f)', xp.tL1, cL1p, tL1p); end\n")
# (b) wages.m E1-w: the eight pandemic quarters dropped from the OLS (= eight free dummies)
rep('blocks/wages.m',
    "kW = isfinite(yW) & isfinite(xW); yW = yW(kW); xW = xW(kW);\n"
    "bW = xW \\ yW; eW = yW - xW*bW; tW = bW / sqrt(((eW'*eW)/(numel(yW) - 1))/(xW'*xW));\n",
    "kW = isfinite(yW) & isfinite(xW);\n"
    "% ⭐ ROW RI.G (register §1.-796, PREREG_RI_G.md): the lag is decided on the ex-2020Q1-2021Q4 sample (row LB1's device; in OLS one free\n"
    "% dummy per quarter = the quarter's row dropped); the full-sample OLS is the printed comparator (bWf, tWf).\n"
    "bWf = xW(kW) \\ yW(kW); eWf = yW(kW) - xW(kW)*bWf; tWf = bWf / sqrt(((eWf'*eWf)/(nnz(kW) - 1))/(xW(kW)'*xW(kW)));\n"
    "covW = ismember(string(strings(rangeOLS)), [\"2020Q1\",\"2020Q2\",\"2020Q3\",\"2020Q4\",\"2021Q1\",\"2021Q2\",\"2021Q3\",\"2021Q4\"]); kW = kW & ~covW(:);\n"
    "yW = yW(kW); xW = xW(kW);\n"
    "bW = xW \\ yW; eW = yW - xW*bW; tW = bW / sqrt(((eW'*eW)/(numel(yW) - 1))/(xW'*xW));\n")
rep('blocks/wages.m',
    "wTag = sprintf('lambda_w, ported (ROW E1-w: OLS %+.4f, t %.2f < 1.96)', bW, tW);\n",
    "wTag = sprintf('lambda_w, ported (ROW E1-w/RI.G: ex-2020Q1-2021Q4 OLS %+.4f, t %.2f < 1.96; full-sample comparator %+.4f, t %.2f)', bW, tW, bWf, tWf);\n")
rep('blocks/wages.m',
    "    wTag = sprintf('ESTIMATED (ROW E1-w, R89: OLS in the equation''s form under dynamic homogeneity, t %.2f, T %d)', tW, numel(yW));\n",
    "    wTag = sprintf('ESTIMATED (ROW E1-w, R89: OLS in the equation''s form under dynamic homogeneity, ex-2020Q1-2021Q4 (ROW RI.G), t %.2f, T %d; full-sample comparator %+.4f, t %.2f)', tW, numel(yW), bWf, tWf);\n")
if dry:
    print('apply_RI_G: DRY -- %d file(s) edited in memory, every anchor once; would install blocks/prices_xcovid_nls.m' % len(texts)); sys.exit(0)
for rel, s in texts.items():
    (root / rel).write_text(s, encoding='utf-8'); print('edited', root / rel)
shutil.copy(HERE / 'staged' / 'prices_xcovid_nls.m', root / 'blocks' / 'prices_xcovid_nls.m'); print('installed', root / 'blocks' / 'prices_xcovid_nls.m')
