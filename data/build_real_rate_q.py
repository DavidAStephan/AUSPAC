#!/usr/bin/env python3
"""build_real_rate_q.py -- ROW SP.M5 data (R291 queue item 8; RULING R300, register §1.-945). The real long rate for AU_RKB_GAP's history. From RAW RBA files
(downloaded 2026-10-22):
  data/abs_rba/rba_f2_hist_monthly.xls   F2 historical, monthly to 2013-05 (Australian Government 10 yrs; Indexed)
  data/abs_rba/rba_f2.1_data.csv         F2.1 current, monthly: FCMYGBAG10 (10-year), FCMYGBAGI (indexed; from 2014-11)
  data/abs_rba/rba_g3_data.csv           G3: GMAREXPYY market economists' inflation expectations, 2 years ahead (from 1994Q3)
Quarterly means of the monthly observations (a quarter needs at least one month). Output data/real_rate_q.csv (% p.a.):
  ix10   the 10-year indexed bond yield (R300's real rate, A)
  n10    the 10-year nominal yield;  exp2y  the 2-year expectation;  b = n10 - exp2y (B)
  rr     = ix10 where it exists; inside the hole between the historical and current files (2013Q3..2014Q3) = b + an offset linearly interpolated between
           the mean (ix10 - b) over the 4 quarters before the hole and over the 4 after it (level-matched at the edges, R300); src = A | B-fill.
The model's unit bridge (/4, demeaned) is applied in auspac/data/build_dbase.m. Token 'REAL RATE: DONE'. Run from the repo root."""
import csv, re, datetime, pathlib, numpy as np, pandas as pd
H = pathlib.Path(__file__).resolve().parent; A = H / 'abs_rba'
h = pd.read_excel(A / 'rba_f2_hist_monthly.xls', sheet_name='Data', header=None)
assert str(h.iloc[4, 4]).strip() == '10 yrs' and str(h.iloc[4, 5]).strip() == 'Indexed', 'build_real_rate_q: F2 historical columns moved'
h = h.iloc[11:]; h = h[pd.to_datetime(h[0], errors='coerce').notna()]; h.index = pd.to_datetime(h[0]).dt.to_period('M')
def rba(f, sid):
    rows = list(csv.reader(open(f, encoding='utf-8-sig', errors='replace'))); ids = next(r for r in rows if r and r[0] == 'Series ID'); j = ids.index(sid); out = {}
    for r in rows:
        if r and j < len(r) and r[j] and re.match(r'\d{2}[/-]', r[0]):
            d = datetime.datetime.strptime(r[0], '%d-%b-%Y') if '-' in r[0] else datetime.datetime.strptime(r[0], '%d/%m/%Y')
            try: out[pd.Period(d, freq='M')] = float(r[j])
            except ValueError: pass
    return pd.Series(out, dtype=float)
def join(old, new):
    s = pd.concat([old.dropna(), new.dropna()]); return s[~s.index.duplicated(keep='last')].sort_index()
q = lambda s: s.groupby(s.index.asfreq('Q')).mean()
ix = q(join(pd.to_numeric(h[5], errors='coerce'), rba(A / 'rba_f2.1_data.csv', 'FCMYGBAGI')))
n10 = q(join(pd.to_numeric(h[4], errors='coerce'), rba(A / 'rba_f2.1_data.csv', 'FCMYGBAG10')))
e2 = q(rba(A / 'rba_g3_data.csv', 'GMAREXPYY'))
idx = pd.period_range(min(ix.index.min(), n10.index.min()), max(ix.index.max(), n10.index.max()), freq='Q')
ix, n10, e2 = ix.reindex(idx), n10.reindex(idx), e2.reindex(idx); b = n10 - e2
hole = [p for p in idx if p > pd.Period('1990Q1') and np.isnan(ix[p]) and p < ix.last_valid_index()]
assert hole, 'build_real_rate_q: no hole in the indexed yield -- R300 fill rule has nothing to fill (re-read the RBA files)'
h0, h1 = hole[0], hole[-1]
assert len(hole) == (h1 - h0).n + 1, 'build_real_rate_q: the indexed yield has more than one hole: %s' % hole
before = [h0 - k for k in range(1, 5)]; after = [h1 + k for k in range(1, 5)]
d0 = np.nanmean([ix[p] - b[p] for p in before]); d1 = np.nanmean([ix[p] - b[p] for p in after])
rr = ix.copy(); src = pd.Series(np.where(ix.notna(), 'A', ''), index=idx)
for k, p in enumerate(hole):
    w = (k + 1) / (len(hole) + 1); assert np.isfinite(b[p]), 'build_real_rate_q: B missing inside the hole at %s' % p
    rr[p] = b[p] + (1 - w) * d0 + w * d1; src[p] = 'B-fill'
with open(H / 'real_rate_q.csv', 'w', newline='') as f:
    w_ = csv.writer(f); w_.writerow(['date', 'ix10', 'n10', 'exp2y', 'b', 'rr', 'src'])
    fm = lambda v: '' if v is None or not np.isfinite(v) else '%.6f' % v
    for p in idx: w_.writerow([str(p), fm(ix[p]), fm(n10[p]), fm(e2[p]), fm(b[p]), fm(rr[p]), src[p]])
m = ix.notna() & b.notna()
print('REAL RATE: indexed %s..%s, hole %s..%s (%d q) filled from B with edge offsets %.3f / %.3f pp; corr(ix10, b) %.3f over %d q' % (
    ix.first_valid_index(), ix.last_valid_index(), h0, h1, len(hole), d0, d1, np.corrcoef(ix[m], b[m])[0, 1], m.sum()))
print('wrote data/real_rate_q.csv'); print('REAL RATE: DONE')
