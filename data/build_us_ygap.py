#!/usr/bin/env python3
"""build_us_ygap.py -- ROW DB7.5 (register §1.-769): the DOCUMENTED construction of the `us_ygap` column of data/manual_data_quarterly.csv
as code (QUARTERLY_UPDATE_PROCEDURE step 4, the §1.-700 vintage's carry-forward), with the FRED/CBO route behind --route fred.

  history (while FRED/CBO were reachable):   us_ygap_t = 100 * (GDPC1_t / GDPPOT_t - 1)   -- the stored cells up to --cut (default 2025Q4)
  carry-forward (the documented construction): real GDP grows with BEA A191RX (NIPA 1.1.6 line 1, data/wdr_raw/bea_A191RX.csv, refreshed by
      --fetch from apps.bea.gov NipaDataQ.txt); potential grows at the MEAN of its last four IMPLIED quarterly growth rates, implied from the
      stored gap and A191RX over the four quarters before the cut:  (1 + g_t) / ((1 + gap_t/100) / (1 + gap_{t-1}/100)) - 1;
      then gap_t = 100 * ((1 + g_t) / (1 + pbar) * (1 + gap_{t-1}/100) - 1)  quarter by quarter after the cut.
  --route fred: if data/abs_rba/fred_gdpc1.csv and data/abs_rba/fred_gdppot.csv exist (FRED CSV format), the direct formula on every quarter.

⚠ WHAT THIS CANNOT REPRODUCE: the carried cells of a past vintage (2026Q1-Q2 at §1.-700) were built on THAT month's BEA release; BEA revises
the recent quarters at every release (the annual update in particular), so a rebuild from today's A191RX differs from the stored cells. The
builder prints rebuilt against stored for the carried quarters and REFUSES to --write unless --force; the difference is a vintage disclosure,
not a construction error. Default: check only. Writes nothing without --write.
"""
import os, sys, csv, argparse, urllib.request
HERE = os.path.dirname(os.path.abspath(__file__)); MAN = os.path.join(HERE, 'manual_data_quarterly.csv')
BEA = os.path.join(HERE, 'wdr_raw', 'bea_A191RX.csv'); NIPA_URL = 'https://apps.bea.gov/national/Release/TXT/NipaDataQ.txt'

def qlabel(d): return f'{d[:4]}Q{(int(d[5:7]) - 1) // 3 + 1}'
def qdate(lab): return f'{lab[:4]}-{3 * (int(lab[-1]) - 1) + 1:02d}-01'
def nextq(lab):
    y, n = int(lab[:4]), int(lab[-1]); return f'{y + (n == 4)}Q{1 if n == 4 else n + 1}'

def fetch_bea():
    txt = urllib.request.urlopen(NIPA_URL, timeout=600).read().decode('latin-1')
    rows = [l.split(',', 2) for l in txt.splitlines() if l.startswith('A191RX,')]
    with open(BEA, 'w') as f:
        f.write('# BEA NIPA Table 1.1.6 line 1, real GDP chained (2017) dollars, SAAR, quarterly; extracted from ' + NIPA_URL +
                ' by data/build_us_ygap.py --fetch\nperiod,A191RX\n')
        for _, per, val in rows: f.write(f'{per},{val.strip(chr(34)).replace(",", "")}\n')
    print(f'fetched {len(rows)} A191RX quarters -> {os.path.relpath(BEA, HERE)} (last {rows[-1][1]})')

def read_bea():
    A = {}
    for line in open(BEA):
        if line.startswith('#') or line.startswith('period'): continue
        per, val = line.strip().split(','); A[per] = float(val)
    return A

def read_fred(path):
    out = {}
    for r in csv.DictReader(open(path)):
        k = [c for c in r if c.lower() in ('date', 'observation_date')][0]; v = [c for c in r if c != k][0]
        if r[v] not in ('', '.'): out[qlabel(r[k])] = float(r[v])
    return out

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--cut', default='2025Q4', help='last quarter of the FRED/CBO history in the manual file')
    ap.add_argument('--route', choices=['bea', 'fred'], default='bea'); ap.add_argument('--fetch', action='store_true')
    ap.add_argument('--write', action='store_true'); ap.add_argument('--force', action='store_true'); a = ap.parse_args()
    if a.fetch: fetch_bea()
    rows = list(csv.DictReader(open(MAN))); gap = {qlabel(r['date']): float(r['us_ygap']) for r in rows if r['us_ygap'] not in ('', 'NaN')}
    hist = sorted(q for q in gap if q <= a.cut); carried = sorted(q for q in gap if q > a.cut)
    rebuilt = {}
    if a.route == 'fred':
        G = read_fred(os.path.join(HERE, 'abs_rba', 'fred_gdpc1.csv')); P = read_fred(os.path.join(HERE, 'abs_rba', 'fred_gdppot.csv'))
        rebuilt = {q: 100 * (G[q] / P[q] - 1) for q in G if q in P}
        route = 'FRED/CBO direct: 100*(GDPC1/GDPPOT-1)'
    else:
        A = read_bea(); last4 = hist[-4:]
        pots = []
        for q in last4:
            prev = hist[hist.index(q) - 1]; g = A[q] / A[prev] - 1
            pots.append((1 + g) / ((1 + gap[q] / 100) / (1 + gap[prev] / 100)) - 1)
        pbar = sum(pots) / len(pots)
        route = (f'BEA carry-forward from {a.cut}: implied potential growth {", ".join("%.4f%%" % (100 * p) for p in pots)} (mean {100 * pbar:.5f}%/q), '
                 f'A191RX to {max(A)}')
        q = a.cut; g0 = gap[q]
        while nextq(q) in A:
            n = nextq(q); gr = A[n] / A[q] - 1; g0 = 100 * ((1 + gr) / (1 + pbar) * (1 + g0 / 100) - 1); rebuilt[n] = g0; q = n
    print('BUILD us_ygap --', route)
    nd = 0
    for q in sorted(rebuilt):
        if q in gap:
            d = rebuilt[q] - gap[q]; flag = 'carried' if q in carried else 'history'
            if abs(d) > 1e-6: nd += 1
            print(f'  {q} stored {gap[q]:+.6f} rebuilt {rebuilt[q]:+.6f} diff {d:+.4f} pp ({flag})')
        else:
            print(f'  {q} rebuilt {rebuilt[q]:+.6f} (NEW quarter, not in the manual file)')
    print(f'  {nd} compared quarter(s) differ by more than 1e-6 -- ' + ('REPRODUCES' if nd == 0 else 'DIFFERS (a vintage difference when BEA has revised the quarters since the stored cells were built)'))
    if a.write:
        if nd and not a.force: print('  refused to write (differences; --force overrides and the register must say so)'); return 2
        for r in rows:
            q = qlabel(r['date'])
            if q in rebuilt and (q > a.cut or a.route == 'fred'): r['us_ygap'] = '%.6f' % rebuilt[q]
        with open(MAN, 'w', newline='') as f:
            w = csv.DictWriter(f, fieldnames=rows[0].keys()); w.writeheader(); w.writerows(rows)
        print(f'  wrote {MAN}')
    return 0 if nd == 0 else 1

if __name__ == '__main__':
    sys.exit(main())
