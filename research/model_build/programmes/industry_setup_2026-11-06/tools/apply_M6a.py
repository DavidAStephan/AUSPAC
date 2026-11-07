#!/usr/bin/env python3
"""apply_M6a.py -- row M6(a) (ruling R418, register §1.-1146; DESIGNS_FOR_PRINCIPAL.md §7): apply_M6.py (batch C, killed at its G3 seam) with the
redesign: only the published FYs are re-interpolated; the extrapolated quarters keep the record's values. apply_M6.py's own description follows.
Row M6 (programme IS batch C, ruling R416, register §1.-1142; review M6; PREREG_ISB.md Addendum G) on a tree. The MARKET group's
quarterly nominal GVA is interpolated on its OWN domestic indicator (market chain volume x the ABS 5206 domestic final demand IPD) and benchmarked
to its own FY totals (5204 all industries less the four groups), instead of being the residual of a total interpolated on the GDP IPD (which carries
the mining terms of trade within each year). The total becomes the sum of the five groups (FY sums unchanged: the benchmarks add up). The CPI
excluding volatile items, the design's first choice, is not in the repo's ABS CPI dataflow (codes 999902/999903 absent from the quarterly flow,
data/build_cpi_rents_q.py:5); the DFD IPD is option (a)'s other domestic indicator. New control C6 prints the commodity correlation.
Usage: python3 apply_M6.py --root <tree>. Every anchor is asserted exactly once; nothing is written unless every edit applies."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new): E.setdefault(path, []).append((old, new))
T = 'ROW M6 / M6(a) (rulings R416 / R418, register §1.-1142 / §1.-1146)'
p = 'data/build_industry_deflators_q.py'
ed(p, "gdp = {}\nfor r in csv.DictReader(open(HERE / 'au_domestic_deflators_q.csv')):\n    d = datetime.date(int(r['date'][:4]), int(r['date'][5:7]), 1); gdp[f'{d.year}Q{(d.month - 1) // 3 + 1}'] = float(r['gdp_ipd'])\n",
      "gdp, dfd = {}, {}\nfor r in csv.DictReader(open(HERE / 'au_domestic_deflators_q.csv')):\n    d = datetime.date(int(r['date'][:4]), int(r['date'][5:7]), 1); gdp[f'{d.year}Q{(d.month - 1) // 3 + 1}'] = float(r['gdp_ipd'])\n"
      "    dfd[f'{d.year}Q{(d.month - 1) // 3 + 1}'] = float(r['dfd_ipd'])   # " + T + ": the market group's domestic indicator\n")
ed(p, "acc = {'GRCPNRAD': {}, 'GRCPRCAD': {}}", "acc = {'GRCPNRAD': {}, 'GRCPRCAD': {}, 'GRCPAIAD': {}}   # GRCPAIAD: C6's all-commodities A$ index (" + T + ")")
ed(p, """nom['market'] = nom['total'] - sum(nom[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings'])
vol['market'] = vol['total'] - sum(vol[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings'])
""", """vol['market'] = vol['total'] - sum(vol[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings'])
# ⭐ """ + T + """: market is interpolated on its OWN indicator, market volume x the DFD IPD, and benchmarked to its own FY totals (all industries less
# the four groups); the total is then the sum of the five, so its FY sums are still 5204's. [superseded 2026-11-06, ROW M6] market = the residual of a
# total interpolated on the GDP IPD, whose within-year path carries the mining terms of trade (review M6: market q/q corr -0.20 with A$ commodities).
IDF = np.array([dfd.get(k, np.nan) for k in qs])
if np.isnan(IDF).any(): sys.exit('build_industry_deflators_q ROW M6: the DFD IPD has missing quarters')
bench_m = {f: add(ann_nom['total'], f'{f}Q2') - sum(add(ann_nom[g], f'{f}Q2') for g in ['mining', 'agriculture', 'nonmarket', 'dwellings']) for f in pub_fys}
m6_rec = nom['total'] - sum(nom[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings'])   # the record's market (residual of the GDP-IPD total)
nom['market'] = denton(vol['market'] * IDF, fy_idx, bench_m)
# ⭐ ROW M6(a) (ruling R418, register §1.-1146; DESIGNS_FOR_PRINCIPAL.md §7): ONLY the published FYs are re-interpolated. The extrapolated quarters
# keep the record's values (its within-year path, r held), so the launch price level does not move (M6's G3 kill: 2026Q2 +0.78 %, au_rpk_launch).
nom['market'][ext] = m6_rec[ext]
p(f'  M6(a) the {int(ext.sum())} extrapolated quarter(s) keep the record market value; step at the splice {100 * (nom["market"][ext][0] / nom["market"][~ext][-1] / (m6_rec[ext][0] / m6_rec[~ext][-1]) - 1):+.3f} % against the record step')
c1m = max(abs(nom['market'][fy_idx == f].sum() / b - 1) for f, b in bench_m.items())
p(f'  C1 market     : max relative FY error {c1m:.1e} -> {"PASS" if c1m < 1e-9 else "FAIL"}   (ROW M6: its own benchmark)')
if c1m >= 1e-9: sys.exit('C1 FAIL')
nom['total'] = sum(nom[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings', 'market'])
c1t = max(abs(nom['total'][fy_idx == f].sum() / add(ann_nom['total'], f'{f}Q2') - 1) for f in pub_fys)
p(f'  C1 total (sum): max relative FY error {c1t:.1e} -> {"PASS" if c1t < 1e-9 else "FAIL"}   (ROW M6: the total is the sum of the five)')
if c1t >= 1e-9: sys.exit('C1 FAIL')
""")
ed(p, "# annual-average growth summary\n", """# C6 (""" + T + """): each group's deflator against the A$ all-commodities index (RBA I02 GRCPAIAD), q/q log changes and FY-average log changes
ca = np.array([comm['GRCPAIAD'].get(k, np.nan) for k in qs])
for g in ['market', 'nonmarket', 'dwellings', 'total']:
    dq = np.diff(np.log(defl[g])); dc = np.diff(np.log(ca)); f = np.isfinite(dq) & np.isfinite(dc) & ~ext[1:]
    fa = [np.log(defl[g][fy_idx == y].mean()) for y in pub_fys]; fc = [np.log(ca[fy_idx == y].mean()) for y in pub_fys]
    p(f'  C6 {g:11s}: corr with A$ commodity prices, q/q {np.corrcoef(dq[f], dc[f])[0, 1]:+.3f} | FY {np.corrcoef(np.diff(fa), np.diff(fc))[0, 1]:+.3f}')
# annual-average growth summary
""")
new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw in edits:
        c = t.count(old); assert c == 1, '%s: anchor found %d times: %r' % (path, c, old[:90]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_M6a: %-45s %2d edits' % (path, len(E[path])))
print('apply_M6a: DONE')
