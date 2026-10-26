#!/usr/bin/env python3
"""sp_d_n5_wnmk.py -- SP.D row N5 Tier 0 (R349, register 1.-1038; audit N5). Offline, no MATLAB. Run from anywhere; reads only.

AU_PI_W_NMK (prices.m:1675-1682, joint :2663) = au_rho_wnmk*AU_PI_W_NMK(-1) + (1-au_rho_wnmk)*100*dlog(AU_W) + res_AU_PI_W_NMK, residual 0 on history
(prices.m:1714): a smoothing of ECONOMY-WIDE compensation per employee (AU_W, SP.H7). Its one reader is AU_PI_G (joint :2666), the non-market VA
deflator law  AU_PI_G = au_rho_pg*AU_PI_G(-1) + au_alpha_pg*(AU_PI_W_NMK - au_prod_pub) + (1-au_rho_pg-au_alpha_pg)*AU_PIBAR + res_AU_PI_G, whose
history is DATA (SP.H2b) with res_AU_PI_G = data minus the law.
Candidates for the non-market wage on data (100*dlog, %/q):
  WPI_PUB  ABS 6345 WPI, total hourly rates of pay excl. bonuses (THRPEB), SECTOR 2 = Public, SA (data/abs_6345_wpi_sector_public_private_sa.csv;
           the code->name map is the ABS:WPI(1.2.0) codelist CL_SECTOR, saved at evidence/sp_d_t0/raw_abs/abs_wpi_1.2.0_structure.xml: 1 Private,
           2 Public, 7 Private and Public). 1997Q3.. ; the repo file ends 2026Q1, the 2026Q2 point is read from the fetched raw file (marked).
  WPI_TOT  the same, SECTOR 7 (cross-check: equals data/abs_rba/abs_6345_wpi_total_sa.csv)
  CPE_NMK  compensation per NON-MARKET employee: ABS Labour Account (6150.0.55.003) COE, SA, industries O+P+Q (data/abs_rba/labour_account_2026q2/
           DO016-DO018.xlsx), over Labour Account employed persons O+P+Q x the LFS national-accounts employee share of the non-market sector
           (data/lfs_employee_shares_by_sector_q.csv share_nmk_sa) -- the SP.H7 construction of AU_W, restricted to the sector AU_PI_G prices.
Output evidence/sp_d_t0/sp_d_n5_wnmk.txt / .csv. Token 'SP.D N5 T0: DONE'.
"""
import csv, json, pathlib, re, zipfile, datetime, xml.etree.ElementTree as ET
import numpy as np, scipy.io as sio

ROOT = pathlib.Path(__file__).resolve().parents[5]
OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_d_t0'; OUT.mkdir(parents=True, exist_ok=True)
d = sio.loadmat(ROOT / 'auspac' / 'data' / 'dbase_updated.mat', squeeze_me=True)
names = [str(n) for n in d['NAMES__']]; D = np.asarray(d['DATA__'], float)
y0, q0 = str(d['INIT__']).split('Q'); k0 = int(y0) * 4 + int(q0) - 1
T = D.shape[0]; dates = [f'{(k0 + i) // 4}Q{(k0 + i) % 4 + 1}' for i in range(T)]; kr = np.arange(k0, k0 + T)
db = {n: D[:, i] for i, n in enumerate(names)}
J = json.load(open(ROOT / 'auspac' / 'aux' / 'auspac_model_object.json')); P = {p['name']: p['value'] for p in J['param']}
L = []; pr = lambda s='': (L.append(s), print(s))
qk = lambda s: (lambda y, q: int(y) * 4 + int(q) - 1)(*s.replace('-', '').split('Q'))
onq = lambda dct: np.array([dct.get(k, np.nan) for k in kr], float)
g100 = lambda lv: np.r_[np.nan, 100 * np.diff(np.log(lv))]
def st(x, m=None):
    f = np.isfinite(x) if m is None else np.isfinite(x) & m
    return f"n {f.sum():3d}  mean {np.mean(x[f]):+.4f}  sd {np.std(x[f], ddof=1):.4f}  min {np.min(x[f]):+.4f}  max {np.max(x[f]):+.4f}"
def cr(a, b, m=None):
    f = np.isfinite(a) & np.isfinite(b)
    if m is not None: f &= m
    return float(np.corrcoef(a[f], b[f])[0, 1])

pr(f"SP.D N5 Tier 0 -- AU_PI_W_NMK: current history vs the non-market wage on data | model-sha1 {J['stamp']['mod_sha1']} | dbase {dates[0]}..{dates[-1]}")
# ---- current history and its control --------------------------------------------------------------------------------------------------------------
rho = P['au_rho_wnmk']; piw = g100(db['AU_W']); CUR = db['AU_PI_W_NMK']
rep = np.full(T, np.nan); i0 = np.where(np.isfinite(piw))[0][0]; rep[:i0] = 0
for t in range(i0, T): rep[t] = rho * rep[t - 1] + (1 - rho) * piw[t]
c0 = np.nanmax(np.abs(rep - CUR)); pr(f"C0 reproduce dbase AU_PI_W_NMK from AU_W (rho_wnmk {rho}): max|diff| {c0:.2e} -> {'PASS' if c0 < 1e-9 else 'FAIL'}")
c0r = np.nanmax(np.abs(db['res_AU_PI_W_NMK'])); pr(f"   res_AU_PI_W_NMK on dbase: max|.| {c0r:.2e} (residual-free on history, prices.m:1714)")

# ---- WPI by sector ----------------------------------------------------------------------------------------------------------------------------------
wf = {}
for r in csv.DictReader(open(ROOT / 'data' / 'abs_6345_wpi_sector_public_private_sa.csv')):
    assert r['INDEX'] == 'THRPEB' and r['TSEST'] == '20' and r['INDUSTRY'] == 'TOT'
    wf.setdefault(r['SECTOR'], {})[qk(r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
raw = OUT / 'raw_abs' / 'abs_wpi_1.2.0_sector_sa_q_raw.csv'; wr = {}
if raw.exists():
    for r in csv.DictReader(open(raw)): wr.setdefault(r['SECTOR'], {})[qk(r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
tot = {qk(r['TIME_PERIOD']): float(r['OBS_VALUE']) for r in csv.DictReader(open(ROOT / 'data' / 'abs_rba' / 'abs_6345_wpi_total_sa.csv'))}
cx = max(abs(tot[k] - wf['7'][k]) for k in wf['7'] if k in tot)
pr(f"C1 SECTOR 7 of the sector file == data/abs_rba/abs_6345_wpi_total_sa.csv (Private and Public): max|diff| {cx:.3f} over {sum(k in tot for k in wf['7'])} q -> {'PASS' if cx == 0 else 'FAIL'}")
if wr:
    for s in ('2', '7'):
        com = [k for k in wf[s] if k in wr[s]]
        pr(f"C2 sector {s}: repo file vs fetched 2026-10-27 ABS:WPI(1.2.0): {len(com)} common q, max|level diff| {max(abs(wf[s][k] - wr[s][k]) for k in com):.2f} (SA revisions); "
           f"fetched extends to {max(wr[s]) // 4}Q{max(wr[s]) % 4 + 1}")
    # the public index splices the fetched growth onto the repo level after the repo's last quarter (marked)
    for s in ('2', '7'):
        last = max(wf[s])
        for k in sorted(x for x in wr[s] if x > last): wf[s][k] = wf[s][k - 1] * wr[s][k] / wr[s][k - 1]
    pr("   quarters after the repo file's last (2026Q1) are spliced from the FETCHED file's growth (Tier 0 only; the row's builder must fetch into data/)")
WPUB, WTOT = g100(onq(wf['2'])), g100(onq(wf['7']))
WPRI = g100(onq(wr['1'])) if '1' in wr else np.full(T, np.nan)
pr(f"   first WPI quarter {min(wf['2']) // 4}Q{min(wf['2']) % 4 + 1}: WPI growth from {dates[np.where(np.isfinite(WPUB))[0][0]]}")
pr()

# ---- Labour Account compensation per non-market employee -----------------------------------------------------------------------------------------
NS = '{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'
def xlsx(path):
    z = zipfile.ZipFile(path)
    ss = [''.join(t.text or '' for t in si.iter(NS + 't')) for si in ET.fromstring(z.read('xl/sharedStrings.xml')).iter(NS + 'si')]
    cells = {}
    for c in ET.fromstring(z.read('xl/worksheets/sheet2.xml')).iter(NS + 'c'):
        m = re.match(r'([A-Z]+)(\d+)', c.get('r')); v = c.find(NS + 'v')
        if v is not None: cells[(int(m.group(2)), m.group(1))] = ss[int(v.text)] if c.get('t') == 's' else float(v.text)
    return cells
def la_series(cells, desc):
    col = [c for (r, c), v in cells.items() if r == 1 and isinstance(v, str) and v.startswith(desc) and cells.get((3, c)) == 'Seasonally Adjusted']
    assert len(col) == 1, (desc, col); col = col[0]
    out = {}
    for (r, c), v in cells.items():
        if c == col and r >= 11 and isinstance(v, float) and isinstance(cells.get((r, 'A')), float):
            dt = datetime.date(1899, 12, 30) + datetime.timedelta(days=int(cells[(r, 'A')]))
            out[dt.year * 4 + (dt.month - 1) // 3] = v
    return out, cells[(10, col)]
coe, emp, ids = {}, {}, []
for f, ind in (('DO016.xlsx', 'O'), ('DO017.xlsx', 'P'), ('DO018.xlsx', 'Q')):
    cells = xlsx(ROOT / 'data' / 'abs_rba' / 'labour_account_2026q2' / f)
    c_, ic = la_series(cells, 'Payments; Compensation of employees ;'); e_, ie = la_series(cells, 'Persons; Labour Account employed persons ;')
    ids += [f'{ind}: COE {ic}, employed persons {ie}']
    for k in c_: coe[k] = coe.get(k, 0) + c_[k]
    for k in e_: emp[k] = emp.get(k, 0) + e_[k]
    coe = {k: v for k, v in coe.items() if k in c_}; emp = {k: v for k, v in emp.items() if k in e_}
esh = {qk(r['date']): float(r['share_nmk_sa']) for r in csv.DictReader(open(ROOT / 'data' / 'lfs_employee_shares_by_sector_q.csv'))}
cpe = {k: coe[k] / (emp[k] * esh[k]) for k in coe if k in emp and k in esh}
CPE = g100(onq(cpe))
pr("Labour Account series (SA): " + '; '.join(ids))
pr(f"   COE O+P+Q {min(coe) // 4}Q{min(coe) % 4 + 1}..{max(coe) // 4}Q{max(coe) % 4 + 1}; CPE_NMK growth from {dates[np.where(np.isfinite(CPE))[0][0]]} to {dates[np.where(np.isfinite(CPE))[0][-1]]}")
pr()

est = kr >= qk('1995Q1'); post = np.isfinite(WPUB); xcov = ~((kr >= qk('2020Q1')) & (kr <= qk('2021Q4')))
pr("100*dlog, %/q, on the WPI public window (1997Q4..) unless stated")
rows = (('AU_PI_W_NMK current (smoothed AU_W)', CUR), ('100*dlog AU_W (economy-wide COE/employee)', piw), ('WPI public (SECTOR 2)', WPUB),
        ('WPI total (SECTOR 7)', WTOT), ('WPI private (SECTOR 1, fetched)', WPRI), ('CPE_NMK (LA COE O+P+Q / employees)', CPE))
for lab, x in rows:
    pr(f"  {lab:44s} {st(x, post)}   corr w/ current {cr(x, CUR, post):+.3f}   corr w/ WPI pub {cr(x, WPUB, post):+.3f}")
pr()
pr("drift against the current history (mean difference x4 = pp a year), WPI window; and ex 2020Q1-2021Q4")
for lab, x in rows[2:]:
    dd = x - CUR
    pr(f"  {lab:44s} mean diff {np.nanmean(dd[post]):+.4f} %/q ({4 * np.nanmean(dd[post]):+.2f} pp/yr)   sd diff {np.nanstd(dd[post], ddof=1):.4f}   "
       f"ex-COVID corr w/ current {cr(x, CUR, post & xcov):+.3f}")
pr()
pr("cumulated level over the WPI window (log points x100): " + ', '.join(f"{lab.split(' (')[0]} {np.nansum(x[post]):.1f}" for lab, x in rows))
pr()
# ---- launch window ------------------------------------------------------------------------------------------------------------------------------
for w in (4, 8):
    pr(f"trailing {w}q mean (%/q): " + ', '.join(f"{lab.split(' (')[0]} {np.nanmean(x[-w:]):+.3f}" for lab, x in rows))
pr(f"launch {dates[-1]}: " + ', '.join(f"{lab.split(' (')[0]} {x[-1]:+.3f}" for lab, x in rows))
pr()
# ---- res_AU_PI_W_NMK on data lags and the AU_PI_G residual under each history ------------------------------------------------------------------
G = db['AU_PI_G']; PB = db['AU_PIBAR']; rg_db = db['res_AU_PI_G']
apg, rpg, pp = P['au_alpha_pg'], P['au_rho_pg'], P['au_prod_pub']
def res_g(wn):
    r = np.full(T, np.nan)
    for t in range(1, T):
        r[t] = G[t] - (rpg * G[t - 1] + apg * (wn[t] - pp) + (1 - rpg - apg) * PB[t])
    return r
RG0 = res_g(CUR); m = np.isfinite(RG0) & np.isfinite(rg_db) & (rg_db != 0)
pr(f"C3 reproduce dbase res_AU_PI_G (alpha_pg {apg}, rho_pg {rpg}, prod_pub {pp}) from the current history: max|diff| {np.nanmax(np.abs(RG0[m] - rg_db[m])):.2e}")
def overlay(x):
    """the candidate on data where it exists, the current law history before (the splice); res_AU_PI_W_NMK = data minus the law on data lags."""
    h = CUR.copy(); r = np.zeros(T); fx = np.isfinite(x)
    for t in range(1, T):
        if fx[t]:
            r[t] = x[t] - (rho * h[t - 1] + (1 - rho) * piw[t]); h[t] = x[t]
    return h, r
pr("candidate histories (spliced to the current law before the data start), and what they do to the AU_PI_G residual (the law's fit to the data):")
pr(f"  {'history':44s} res_AU_PI_W_NMK (data window)                          res_AU_PI_G (1995Q1+)")
pr(f"  {'current':44s} {'0 (residual-free)':55s}{st(RG0, est)}")
out = {'current': CUR}
for lab, x in rows[2:]:
    if lab.startswith('WPI private'): continue
    h, r = overlay(x); out[lab] = h; rg = res_g(h)
    pr(f"  {lab:44s} res_AU_PI_W_NMK {st(r, np.isfinite(x))}")
    pr(f"  {'':44s} res_AU_PI_G 1995Q1+ {st(rg, est)}")
    pr(f"  {'':44s} res_AU_PI_G 1997Q4+ {st(rg, est & post)}   (current: {st(RG0, est & post)})")
pr()
ye = lambda x: np.r_[np.full(3, np.nan), x[3:] + x[2:-1] + x[1:-2] + x[:-3]]
yb = post & np.r_[np.full(3, False), post[:-3]]
pr("YEAR-ENDED (4-quarter sums; AU_PI_G is a Denton interpolation of annual 5204 benchmarks, so its quarterly path carries little information), 1998Q3+:")
for lab, x in (('current AU_PI_W_NMK', CUR),) + tuple(r for r in rows[2:]):
    xx = x if lab == 'current AU_PI_W_NMK' else x
    pr(f"  corr(y/e AU_PI_G, y/e {lab.split(' (')[0]:28s}) {cr(ye(G), ye(xx), yb):+.3f}   sd y/e {np.nanstd(ye(xx)[yb], ddof=1):.3f}   corr with y/e current {cr(ye(CUR), ye(xx), yb):+.3f}")
pr(f"  sd y/e AU_PI_G {np.nanstd(ye(G)[yb], ddof=1):.3f}; y/e res_AU_PI_G sd: current {np.nanstd(ye(RG0)[yb], ddof=1):.3f}, " +
   ', '.join(f"{lab.split(' (')[0]} {np.nanstd(ye(res_g(overlay(x)[0]))[yb], ddof=1):.3f}" for lab, x in rows[2:] if not lab.startswith('WPI private')))
pr(f"AU_PI_G (non-market VA deflator, data) {st(G, est)}; corr with current AU_PI_W_NMK {cr(G, CUR, est):+.3f}, WPI public {cr(G, WPUB, est):+.3f}, CPE_NMK {cr(G, CPE, est):+.3f}")
pr('SP.D N5 T0: DONE')
(OUT / 'sp_d_n5_wnmk.txt').write_text('\n'.join(L) + '\n')
with open(OUT / 'sp_d_n5_wnmk.csv', 'w') as fh:
    fh.write('date,AU_PI_W_NMK_cur,dlogAU_W_x100,wpi_public,wpi_total,wpi_private,cpe_nmk,AU_PI_G,AU_PIBAR\n')
    for i, q in enumerate(dates):
        fh.write(','.join([q] + [f'{v[i]:.6f}' if np.isfinite(v[i]) else '' for v in (CUR, piw, WPUB, WTOT, WPRI, CPE, G, PB)]) + '\n')
