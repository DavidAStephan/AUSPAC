#!/usr/bin/env python3
"""build_farm_series.py -- ROW FS1 (programme FS, R412, register §1.-1134): farm exports and farm inventories as quarterly SA chain-volume data.
READS (raw, ABS data API, fetched 2026-11-05):
  data/abs_bop_rural_exports_cvm_ipd_2026q2.csv  BOP_GOODS exports, MEASURE 2 (CVM) and 3 (IPD), TSEST 10 (original; ABS publishes no SA for these items)
  data/abs_ana_inventories_2026q2.csv            ANA_EXP changes in inventories, VCH: farm (IST_FARM/PSS), private non-farm, public authorities, total, original;
                                                 total also SA (A2304112A). ABS publishes no SA farm series.
WRITES data/farm_series_q.csv ($m, chain volume; IPD index): the R412 farm-export bundle (cereals 1200, wool 1250, live animals 00, fruit and vegetables 05,
  oil-seeds 22, textile fibres 26) chain-aggregated and seasonally adjusted, farm inventories SA, and non-farm inventories SA = ABS total SA - farm SA.
BARS (WORKFLOW_FARM_STOCKS.md §3 + Addendum A, fixed before the first run), each an assert:
  B1   the bundle's nominal value = the sum of its components' nominal values (1e-9 relative), and the chained CVM's growth = the prior-year-price
       share-weighted component growth (0.1 pp/q)
  B1c' the same aggregator on 1150+1200+1250+1300 reproduces ABS's rural aggregate 1100: quarterly growth RMS from 1986 < 0.3 pp (R413; 0.1 on
       the whole sample failed at 1.70, driven by 1974-86, before the bundle)
  B2   the seasonal component (original - SA) sums to 0 within every financial year (1e-9 of the series' sd)
  B2s  no residual seasonality (R413, replaces B2q/B2y): quarter dummies on the SA series, F-test p > 0.05 on the whole sample and the last 40 q;
       the same test on the original fires (p < 0.01) -- levels as % of GDP for inventory flows, dlog for the bundle. ABS's own SA of total
       inventories is printed beside it as a disclosure only: ABS's SA does not preserve annual totals (0.134 % of GDP) and its total is not the
       sum of its parts (chain non-additivity 0.37), so it is no target for a filter
  B3   bundle FY2022 nominal / 26.103 $bn (IO 2021-22 Table 5 farm-sourced exports, basic prices) within 1.250 (IO Table 4 farm-export purchasers'/basic) +-10 %
THE FILTER: an X-11-type two-pass filter (2x4 trend, 3x3 seasonal; Henderson-5 trend, 3x5 seasonal), additive for inventory flows (they change sign),
  multiplicative (in logs) for exports, then the seasonal component forced to sum to zero within each financial year. Not X-13: no trading-day,
  outlier or ARIMA end-extension; the ends use renormalised asymmetric weights, so the last two years revise as data arrive. Disclosed in the CSV header."""
import collections, csv, math, os, sys
from scipy.stats import f as fdist
HERE = os.path.dirname(os.path.abspath(__file__))
BOP = os.path.join(HERE, 'abs_bop_rural_exports_cvm_ipd_2026q2.csv'); ANA = os.path.join(HERE, 'abs_ana_inventories_2026q2.csv')
VOL = os.path.join(HERE, 'abs_rba', 'abs_5206_vol.csv'); OUT = os.path.join(HERE, 'farm_series_q.csv')
BUNDLE = ('1200', '1250', '00', '05', '22', '26'); RURAL = ('1150', '1200', '1250', '1300')
IO_X_AG_BASIC, IO_MARGIN = 26.103, 1.250                       # $bn and ratio, IO 2021-22 (Addendum A)

def qkey(s):                                                    # '1985-Q3' -> (1985, 3)
    y, q = s.split('-Q'); return int(y), int(q)
def fy(k): return k[0] + (1 if k[1] >= 3 else 0)                # financial year ending June: Sep/Dec quarters belong to the next year
def nxt(k): return (k[0] + (k[1] == 4), k[1] % 4 + 1)

def read_bop():
    g = collections.defaultdict(dict)
    for r in csv.DictReader(open(BOP)):
        assert r['TSEST'] == '10' and r['EXP_IMP'] == 'EXP'
        if r['OBS_VALUE'].strip(): g[(r['MEASURE'], r['DATA_ITEM'])][qkey(r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
    return g
def read_ana():
    g = collections.defaultdict(dict)
    for r in csv.DictReader(open(ANA)):
        if r['MEASURE'] == 'VCH' and r['OBS_VALUE'].strip(): g[(r['DATA_ITEM'], r['SECTOR'], r['TSEST'])][qkey(r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
    return g

def abs_ref_year(g):                                            # ABS's CVM reference year: the financial year where rural goods' nominal/CVM = 1
    ys = collections.defaultdict(list)
    for k in g[('2', '1100')]:
        if k in g[('3', '1100')]: ys[fy(k)].append((g[('2', '1100')][k], g[('3', '1100')][k]))
    r = {y: sum(v*p for v, p in a)/sum(v for v, _ in a)/100 for y, a in ys.items() if len(a) == 4}
    y = min(r, key=lambda y: abs(r[y] - 1)); assert abs(r[y] - 1) < 2e-3, 'no ABS reference year found (closest FY%d %.4f)' % (y, r[y]); return y

def chain(items, g, ref=None):
    """Annual-overlap chain Laspeyres over financial years, the ABS construction: quarters of year Y valued at year Y-1 average prices, linked
    through the annual totals, referenced to year `ref`'s nominal value (default the last complete year). Returns {quarter: (cvm, nominal)} on the common span."""
    ks = sorted(set.intersection(*[set(g[('2', i)]) & set(g[('3', i)]) for i in items]))
    assert ks and ks[0][1] == 3 and ks[-1][1] == 2, 'the span must be whole financial years'
    vol = {i: {k: g[('2', i)][k] for k in ks} for i in items}; nom = {i: {k: vol[i][k]*g[('3', i)][k]/100 for k in ks} for i in items}
    yrs = sorted(set(fy(k) for k in ks)); byy = {y: [k for k in ks if fy(k) == y] for y in yrs}
    assert all(len(byy[y]) == 4 for y in yrs)
    price = {(i, y): sum(nom[i][k] for k in byy[y]) / sum(vol[i][k] for k in byy[y]) for i in items for y in yrs}   # annual unit value per CVM unit
    raw = {}; lvl = {}
    for j, y in enumerate(yrs):
        p = y if j == 0 else yrs[j - 1]                         # the first year at its own prices
        for k in byy[y]: raw[k] = sum(vol[i][k]*price[(i, p)] for i in items)
        if j == 0: link = 1.0
        else:
            prev_at_own = sum(nom[i][k] for i in items for k in byy[p])   # year Y-1 at its own prices = its nominal
            link = lvl[p] / prev_at_own
        for k in byy[y]: raw[k] *= link
        lvl[y] = sum(raw[k] for k in byy[y])
    ref = ref or yrs[-1]; s = sum(nom[i][k] for i in items for k in byy[ref]) / lvl[ref]
    out = {k: (raw[k]*s, sum(nom[i][k] for i in items)) for k in ks}
    for k in ks:                                                # B1, by construction checked rather than assumed
        assert abs(out[k][1] - sum(nom[i][k] for i in items)) <= 1e-9*abs(out[k][1])
    for j, k in enumerate(ks[1:], 1):
        y = fy(k); p = yrs[max(yrs.index(y) - 1, 0)]; kp = ks[j - 1]
        if fy(kp) != y: continue                                # the link quarter changes price base; growth is tested within years
        w = {i: vol[i][kp]*price[(i, p)] for i in items}; W = sum(w.values())
        gw = sum(w[i]/W*(vol[i][k]/vol[i][kp] - 1) for i in items)
        assert abs((out[k][0]/out[kp][0] - 1) - gw) < 1e-3, 'B1: chained growth departs from the share-weighted component growth at %s' % (k,)
    return out

def wma(x, w):                                                  # centred weighted MA, renormalised at the ends (asymmetric)
    h = len(w)//2; n = len(x); y = []
    for t in range(n):
        a = [(w[j], x[t + j - h]) for j in range(len(w)) if 0 <= t + j - h < n]
        y.append(sum(c*v for c, v in a)/sum(c for c, _ in a))
    return y
def by_quarter(x, w):                                           # the same MA applied to each quarter's own sub-series
    y = [0.0]*len(x)
    for q in range(4):
        idx = list(range(q, len(x), 4)); s = wma([x[i] for i in idx], w)
        for i, v in zip(idx, s): y[i] = v
    return y
def seasonal(x, keys, mult):
    """Returns the SA series. Two X-11 passes; the seasonal component (x - SA, in levels) forced to sum to zero within each financial year."""
    z = [math.log(v) for v in x] if mult else list(x)
    M24 = [1/8, 1/4, 1/4, 1/4, 1/8]; S33 = [v/9 for v in (1, 2, 3, 2, 1)]; S35 = [v/15 for v in (1, 2, 3, 3, 3, 2, 1)]
    H5 = [-0.073, 0.294, 0.558, 0.294, -0.073]
    t1 = wma(z, M24); s1 = by_quarter([a - b for a, b in zip(z, t1)], S33); s1 = [a - b for a, b in zip(s1, wma(s1, M24))]
    a1 = [a - b for a, b in zip(z, s1)]
    t2 = wma(a1, H5); s2 = by_quarter([a - b for a, b in zip(z, t2)], S35); s2 = [a - b for a, b in zip(s2, wma(s2, M24))]
    sa = [math.exp(a - b) for a, b in zip(z, s2)] if mult else [a - b for a, b in zip(z, s2)]
    seas = [a - b for a, b in zip(x, sa)]                       # levels
    for y in sorted(set(fy(k) for k in keys)):
        idx = [i for i, k in enumerate(keys) if fy(k) == y]; m = sum(seas[i] for i in idx)/len(idx)
        for i in idx: seas[i] -= m
    return [a - b for a, b in zip(x, seas)], seas

def season_p(v, keys):                                         # p of the F-test that three quarter dummies add nothing to a constant
    n = len(v); m = sum(v)/n; rss0 = sum((a - m)**2 for a in v)
    qm = {q: [a for a, k in zip(v, keys) if k[1] == q] for q in (1, 2, 3, 4)}
    rss1 = sum((a - sum(qm[k[1]])/len(qm[k[1]]))**2 for a, k in zip(v, keys))
    F = ((rss0 - rss1)/3)/(rss1/(n - 4)); return fdist.sf(F, 3, n - 4)
def sd(v): m = sum(v)/len(v); return math.sqrt(sum((a - m)**2 for a in v)/len(v))
def rms(v): return math.sqrt(sum(a*a for a in v)/len(v))

def gdp_sa():                                                   # ABS 5206 GDP SA, chain volume, $m (the GDP the 5206 file carries; B2 scales by it)
    rows = list(csv.reader(open(VOL, encoding='latin-1'))); assert rows[0][123].strip().startswith('GROSS DOMESTIC PRODUCT') and rows[2][123] == 'Seasonally Adjusted'
    out = {}
    for r in rows[10:]:
        if r[0].strip() and r[123].strip():
            d, m, y = r[0].strip().split('/'); out[(int(y), {3: 1, 6: 2, 9: 3, 12: 4}[int(m)])] = float(r[123])
    return out

def main():
    g = read_bop(); a = read_ana(); Y = gdp_sa(); L = []
    # B1c: the aggregator against ABS's own rural aggregate
    rur = chain(RURAL, g); ks = sorted(rur); abs1100 = g[('2', '1100')]
    gr = [(rur[k][0]/rur[kp][0] - 1) - (abs1100[k]/abs1100[kp] - 1) for kp, k in zip(ks, ks[1:]) if k[0] >= 1986]
    b1c = rms(gr)*100
    L.append("B1c' chain aggregator on 1150+1200+1250+1300 vs ABS 1100: quarterly growth RMS %.4f pp from 1986 (bar 0.3) over %d q" % (b1c, len(gr)))
    assert b1c < 0.3, "B1c' FAILS: %.4f pp" % b1c
    # the bundle
    REF = abs_ref_year(g); bun = chain(BUNDLE, g, REF); kb = sorted(bun)
    x_o = [bun[k][0] for k in kb]; x_n = [bun[k][1] for k in kb]; ipd = [100*n/v for n, v in zip(x_n, x_o)]
    x_sa, x_se = seasonal(x_o, kb, mult=True)
    fy22 = sum(bun[k][1] for k in kb if fy(k) == 2022)/1000; r3 = fy22/IO_X_AG_BASIC
    L.append('     reference year FY%d (ABS rural goods nominal/CVM = 1 there), so the bundle is in the units of AU_X (A2304114F)' % REF)
    L.append('B1   bundle %s..%s, %d q; nominal = sum of components (asserted 1e-9); chained growth = share-weighted growth (asserted 0.1 pp)' % (kb[0], kb[-1], len(kb)))
    L.append('B3   bundle FY2022 nominal %.3f $bn / IO %.3f = %.3f against the IO export margin %.3f +-10 %% [%.3f, %.3f]' % (fy22, IO_X_AG_BASIC, r3, IO_MARGIN, 0.9*IO_MARGIN, 1.1*IO_MARGIN))
    assert 0.9*IO_MARGIN <= r3 <= 1.1*IO_MARGIN, 'B3 FAILS: %.3f' % r3
    # inventories
    F = a[('IST_FARM', 'PSS', '10')]; T = a[('IST', 'SSS', '10')]; TS = a[('IST', 'SSS', '20')]
    ki = sorted(set(F) & set(T) & set(TS) & set(Y)); assert ki[0][1] == 3 and ki[-1][1] == 2
    t_sa, t_se = seasonal([T[k] for k in ki], ki, mult=False)
    dq = [100*(s - TS[k])/Y[k] for s, k in zip(t_sa, ki)]
    ye = [100*(sum(t_sa[i - 3:i + 1]) - sum(TS[k] for k in ki[i - 3:i + 1]))/sum(Y[k] for k in ki[i - 3:i + 1]) for i in range(3, len(ki))]
    era = lambda lo, hi: rms([v for v, k in zip(dq, ki) if lo <= k[0] < hi])
    L.append('DISC filter on ABS total inventories (orig) vs ABS SA (not a wall, R413): quarterly RMS %.4f %% of GDP (1974-90 %.3f, 1990-05 %.3f, 2005-20 %.3f, 2020- %.3f); year-ended %.4f' % (
        rms(dq), era(1974, 1990), era(1990, 2005), era(2005, 2020), era(2020, 2100), rms(ye)))
    f_o = [F[k] for k in ki]; f_sa, f_se = seasonal(f_o, ki, mult=False)
    nf_sa = [TS[k] - f for k, f in zip(ki, f_sa)]
    for name, keys, se, ser in (('bundle', kb, x_se, x_o), ('farm inventories', ki, f_se, f_o), ('total inventories', ki, t_se, [T[k] for k in ki])):
        worst = max(abs(sum(se[i] for i, k in enumerate(keys) if fy(k) == y)) for y in set(fy(k) for k in keys))
        assert worst <= 1e-9*sd(ser), 'B2 FAILS on %s: %.3e' % (name, worst)
        L.append('B2   %s: seasonal sums to zero within every financial year, worst %.2e (sd %.1f $m)' % (name, worst, sd(ser)))
    pc = lambda s, ks_: [100*v/Y[k] for v, k in zip(s, ks_)]
    dl = lambda s: [math.log(b/a) for a, b in zip(s, s[1:])]
    for name, so, ss, keys in (('farm inventories (% of GDP)', pc(f_o, ki), pc(f_sa, ki), ki), ('total inventories (% of GDP)', pc([T[k] for k in ki], ki), pc(t_sa, ki), ki),
                               ('bundle (dlog)', dl(x_o), dl(x_sa), kb[1:])):
        po, ps, pl = season_p(so, keys), season_p(ss, keys), season_p(ss[-40:], keys[-40:])
        L.append('B2s  %s: original p %.2e (control: < 0.01), SA p %.3f whole / %.3f last 40 q (bar > 0.05)' % (name, po, ps, pl))
        assert po < 0.01, 'B2s CONTROL DOES NOT FIRE on %s: p %.3f' % (name, po)
        assert ps > 0.05 and pl > 0.05, 'B2s FAILS on %s: p %.3f / %.3f' % (name, ps, pl)
    L.append('     farm inventories %% of GDP: sd original %.3f, SA %.3f; bundle seasonal amplitude (sd of log original - log SA) %.3f' % (
        sd([100*F[k]/Y[k] for k in ki]), sd([100*v/Y[k] for v, k in zip(f_sa, ki)]), sd([math.log(o/s) for o, s in zip(x_o, x_sa)])))
    with open(OUT, 'w', newline='') as fh:
        fh.write('# build_farm_series.py (ROW FS1, R412): $m chain volume (reference FY%d, the ABS reference year), IPD index; SA by an X-11-type two-pass filter with financial-year zero-sum seasonals, NOT X-13 (no trading-day, outliers or ARIMA ends: the last two years revise)\n' % REF)
        fh.write('# non-farm inventories SA = ABS total SA (A2304112A) - farm SA: chain volumes are non-additive, the difference is approximate\n')
        w = csv.writer(fh); w.writerow(['TIME_PERIOD', 'x_ag_cvm_o', 'x_ag_cvm_sa', 'x_ag_nom_o', 'x_ag_ipd', 'iv_farm_o', 'iv_farm_sa', 'iv_tot_sa_abs', 'iv_nonfarm_sa'])
        X = {k: (o, s, n, p) for k, o, s, n, p in zip(kb, x_o, x_sa, x_n, ipd)}; I = {k: (o, s, TS[k], n) for k, o, s, n in zip(ki, f_o, f_sa, nf_sa)}
        for k in sorted(set(X) | set(I)):
            xr = ['%.6f' % v for v in X[k]] if k in X else ['']*4; ir = ['%.6f' % v for v in I[k]] if k in I else ['']*4
            w.writerow(['%d-Q%d' % k] + xr + ir)
    L.append('FS1 BARS: PASS -- wrote %s' % os.path.relpath(OUT, os.path.dirname(HERE)))
    print('\n'.join(L))
main()
