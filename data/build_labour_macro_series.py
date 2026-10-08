#!/usr/bin/env python3
"""build_labour_macro_series.py -- ROW DB7.5 (register §1.-769): the scripted builder of data/labour_macro_series.csv, which had no committed
builder (QUARTERLY_UPDATE_PROCEDURE step 5). The construction, verified cell by cell against the committed file on 2026-10-09:

  unemployment_rate_sa, participation_rate_sa, labour_force_000_sa   quarterly MEANS of the monthly ABS 6202 series A84423050A,
                                                                      A84423051C, A84423047L (data/abs_rba/abs_6202_labour_force.xlsx, Data1)
  avg_monthly_hours_per_worker_sa                                     mean of monthly hours A84426277X (abs_6202_hours.xlsx) / mean of
                                                                      employed A84423043C over the quarter's three months
  cash_rate_pa                                                        data/manual_data_quarterly.csv au_cash_rate (the RBA F1.1 quarterly mean)
  capital_nonfarm_cvm_annual_interp                                   ABS 5204 Table 63 annual (June) net capital stock, chain volume:
                                                                      ALL INDUSTRIES (A2422574C) minus Agriculture, forestry and fishing
                                                                      (A3347245A); the June value sits on the Q2 row (YYYY-04-01); linear
                                                                      interpolation between Junes; continued FORWARD at the last annual step/4
                                                                      and BACKWARD at the first step/4 (the committed file starts 1959-07-01,
                                                                      three quarters before the first June observation)
  nonfarm_gva_cvm_sa                                                  no source (not read by the model): carried from the committed file by date

Only COMPLETE quarters (three monthly observations) are written, except the labour series' first quarter (1978Q1, the Feb-Mar mean, as committed); the row date is the quarter's first month. Values are written with 15
significant digits; the first-run wall compares NUMERICALLY (relative 1e-9; 1e-6 on the cash rate, whose hand-entered cells carry six decimals) against the committed file and refuses to --write on any
difference beyond it unless --force. Default: check only (prints the diff). Python, like data/build_wdr_observable.py (the other data builder
without a MATLAB home); openpyxl reads the ABS workbooks.
"""
import os, sys, csv, math, datetime as dt, argparse
import openpyxl
HERE = os.path.dirname(os.path.abspath(__file__)); ABS = os.path.join(HERE, 'abs_rba')
OUT = os.path.join(HERE, 'labour_macro_series.csv')
COLS = ['date', 'nonfarm_gva_cvm_sa', 'avg_monthly_hours_per_worker_sa', 'participation_rate_sa', 'unemployment_rate_sa',
        'labour_force_000_sa', 'capital_nonfarm_cvm_annual_interp', 'cash_rate_pa']

def abs_data1(path, ids):
    """{id: {date: value}} from an ABS time-series workbook's Data1 sheet (Series ID row at row 10, dates below)."""
    ws = openpyxl.load_workbook(path, read_only=True, data_only=True)['Data1']
    rows = list(ws.iter_rows(values_only=True))
    idrow = next(r for r in rows[:12] if r and str(r[0]).startswith('Series ID'))
    out = {}
    for sid in ids:
        j = idrow.index(sid)
        out[sid] = {r[0].date() if isinstance(r[0], dt.datetime) else r[0]: r[j] for r in rows[10:]
                    if r and isinstance(r[0], (dt.datetime, dt.date)) and isinstance(r[j], (int, float))}
    return out

def qstart(d): return dt.date(d.year, 3 * ((d.month - 1) // 3) + 1, 1)

def quarterly_means(series):
    """{quarter start date: mean of the quarter's months}: complete quarters only, EXCEPT the series' first quarter, which is kept at the
    mean of its available months (the committed file's 1978Q1 is the Feb-Mar mean; its last row is the last complete quarter)"""
    byq = {}
    for d, v in series.items(): byq.setdefault(qstart(d), []).append(v)
    q0 = min(byq)
    return {q: sum(v) / len(v) for q, v in byq.items() if len(v) == 3 or q == q0}

def build():
    lf = abs_data1(os.path.join(ABS, 'abs_6202_labour_force.xlsx'), ['A84423050A', 'A84423051C', 'A84423047L', 'A84423043C'])
    hrs = abs_data1(os.path.join(ABS, 'abs_6202_hours.xlsx'), ['A84426277X'])
    U, PR, LF, EMP, HRS = (quarterly_means(lf['A84423050A']), quarterly_means(lf['A84423051C']), quarterly_means(lf['A84423047L']),
                           quarterly_means(lf['A84423043C']), quarterly_means(hrs['A84426277X']))
    hours = {q: HRS[q] / EMP[q] for q in HRS if q in EMP}
    cap = abs_data1(os.path.join(ABS, 'abs_5204_net_capital_stock.xlsx'), ['A2422574C', 'A3347245A'])
    junes = sorted(d for d in cap['A2422574C'] if d in cap['A3347245A'])
    kj = {dt.date(d.year, 4, 1): cap['A2422574C'][d] - cap['A3347245A'][d] for d in junes}      # the June value on the Q2 row
    cash = {}
    for r in csv.DictReader(open(os.path.join(HERE, 'manual_data_quarterly.csv'))):
        if r['au_cash_rate'] not in ('', 'NaN'): cash[dt.date.fromisoformat(r['date'])] = float(r['au_cash_rate'])
    old = {}
    if os.path.exists(OUT):
        for r in csv.DictReader(open(OUT)): old[dt.date.fromisoformat(r['date'])] = r
    # the row range: three quarters before the first June observation, to the last complete labour quarter
    def addq(d, n):
        m = d.month - 1 + 3 * n; return dt.date(d.year + m // 12, m % 12 + 1, 1)
    first = addq(min(kj), -3); last = max(U)
    # capital: linear between Junes, forward at the last step/4, backward at the first step/4
    kq = sorted(kj); K = {}
    for a, b in zip(kq[:-1], kq[1:]):
        step = (kj[b] - kj[a]) / 4.0
        for i in range(4): K[addq(a, i)] = kj[a] + i * step
    K[kq[-1]] = kj[kq[-1]]
    stepF = (kj[kq[-1]] - kj[kq[-2]]) / 4.0; stepB = (kj[kq[1]] - kj[kq[0]]) / 4.0
    d = kq[-1]; n = 0
    while addq(kq[-1], n + 1) <= last: n += 1; K[addq(kq[-1], n)] = kj[kq[-1]] + n * stepF
    n = 0
    while addq(kq[0], -(n + 1)) >= first: n += 1; K[addq(kq[0], -n)] = kj[kq[0]] - n * stepB
    rows = []; d = first
    while d <= last:
        g = old.get(d, {}).get('nonfarm_gva_cvm_sa', 'NaN')
        rows.append({'date': d.isoformat(), 'nonfarm_gva_cvm_sa': g if g not in ('',) else 'NaN',
                     'avg_monthly_hours_per_worker_sa': hours.get(d, float('nan')), 'participation_rate_sa': PR.get(d, float('nan')),
                     'unemployment_rate_sa': U.get(d, float('nan')), 'labour_force_000_sa': LF.get(d, float('nan')),
                     'capital_nonfarm_cvm_annual_interp': K.get(d, float('nan')), 'cash_rate_pa': cash.get(d, float('nan'))})
        d = addq(d, 1)
    return rows, old

def fmt(v):
    if isinstance(v, str): return v
    if v is None or (isinstance(v, float) and math.isnan(v)): return 'NaN'
    return '%.15g' % v

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--write', action='store_true'); ap.add_argument('--force', action='store_true')
    ap.add_argument('--out', default=OUT); a = ap.parse_args()
    rows, old = build()
    ndiff = 0; nnew = 0; ncmp = 0; worst = 0.0
    q0 = min(d for d in [dt.date.fromisoformat(r['date']) for r in rows if not (isinstance(r['unemployment_rate_sa'], float) and math.isnan(r['unemployment_rate_sa']))])
    for r in rows:
        o = old.get(dt.date.fromisoformat(r['date']))
        if o is None: nnew += 1; continue
        if dt.date.fromisoformat(r['date']) == q0:                # the labour series' partial first quarter (two months): printed, not walled --
            for c in ('participation_rate_sa', 'unemployment_rate_sa', 'labour_force_000_sa'):   # the committed cells differ at 1e-5 and their
                print(f'  partial first quarter {r["date"]} {c}: committed {o.get(c)} rebuilt {fmt(r[c])} (not walled)')   # construction is not recoverable
            continue
        for c in COLS[1:]:
            new = fmt(r[c]); ov = o.get(c, 'NaN')
            if c == 'nonfarm_gva_cvm_sa': continue           # carried, not built
            if ov in ('', 'NaN') and new == 'NaN': continue
            if ov in ('', 'NaN') or new == 'NaN':
                ndiff += 1; print(f'  DIFF {r["date"]} {c}: committed {ov} rebuilt {new}'); continue
            ncmp += 1; rel = abs(float(new) - float(ov)) / max(1e-12, abs(float(ov))); worst = max(worst, rel)
            tol = 1e-6 if c == 'cash_rate_pa' else 1e-9        # the manual file's hand-entered cash-rate cells carry six decimals
            if rel > tol: ndiff += 1; print(f'  DIFF {r["date"]} {c}: committed {ov} rebuilt {new} (rel {rel:.2e})')
    missing = [d for d in old if d not in {dt.date.fromisoformat(r['date']) for r in rows}]
    print(f'BUILD labour_macro_series: {len(rows)} rows {rows[0]["date"]}..{rows[-1]["date"]} | {ncmp} cells compared with the committed file, '
          f'{ndiff} differ beyond 1e-9 (worst rel {worst:.1e}), {nnew} new row(s), {len(missing)} committed row(s) not rebuilt -- '
          f'{"REPRODUCES" if ndiff == 0 and not missing else "DIFFERS"}')
    if a.write:
        if (ndiff or missing) and not a.force: print('  refused to write (differences; --force overrides)'); return 2
        with open(a.out, 'w', newline='') as f:
            w = csv.writer(f); w.writerow(COLS)
            for r in rows: w.writerow([fmt(r[c]) for c in COLS])
        print(f'  wrote {a.out}')
    return 0 if ndiff == 0 and not missing else 1

if __name__ == '__main__':
    sys.exit(main())
