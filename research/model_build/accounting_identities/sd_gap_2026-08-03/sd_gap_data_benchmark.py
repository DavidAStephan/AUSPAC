#!/usr/bin/env python3
"""sd_gap data benchmark v2 (item D) -- ABS 5206 E-vs-P discrepancy, four comparators, repo raw files.

SIGN (v2 fix, review 2026-08-03): ABS convention is SD(x) = GDP - components(x) (the balancing
item ADDED to the components), so SD(E) - SD(P) = components(P) - components(E) = GDP(P) - GDP(E).
The model counterpart of 100*(SD(E)-SD(P))/GDP is therefore MINUS sd_gap (= -(ln_Q_E - ln_Q)).
Irrelevant for std/max; load-bearing for any mean or correlation use. The P-side additivity is
verified below; the E-side does NOT add up in chain volumes (chain non-additivity), which is why
the direct chain-volume comparator (2) is also computed.

Comparators printed (model pins from E14 post-rescale: std(sd_gap)=2.0692, max=7.4744,
std(yhat_au)=2.4668 -- research/model_build/accounting_identities/weight_closure_2026-08-02/E14_measurement_pair.md):
  (1) published-SD:   100*(SD(E)-SD(P))/GDP  -- std/mean/max, ACF(1..4), sub-period thirds,
                      first-difference std. NB post-supply-use-balancing, essentially white.
  (2) chain-volume direct: 100*ln((GNE+X-M)/(GVA+TLS)) -- the object ln_Q_E - ln_Q actually
                      corresponds to; raw + linearly detrended std, max, first-diff std.
  (3) scale-free:     discrepancy std / cycle std, model vs data (data cycle = HP(1600) of
                      100*ln GDP; model cycle = std(yhat_au)). Controls for the model's
                      overall over-volatility.
  (4) innovation:     data (1)'s own std IS its innovation std (white); the model counterpart
                      is std(dD) -- MEASURED by W1.M6, printed here as the target line.

Series (SA, chain volume, $m), Data1 sheets, located BY SERIES ID (fails loudly on relayout):
  vol  = data/abs_rba/abs_5206_vol.xlsx:          SD(E) A2304116K, GDP A2304402X,
                                                  GNE A2304113C, X A2304114F, M A2304115J
  gva  = data/abs_rba/abs_5206_industry_gva.xlsx: SD(P) A2303471K, GVA A2303469X, TLS A2323353V

Output vintage 2026-08-03, 1993Q2-2026Q1, n=132 (reproduces the three review computations):
  (1) std=0.5151 mean=-0.0207 max=1.6205; ACF(1)~-0.01 (white); thirds ~0.54/0.65/0.29
  (2) raw std~1.494, detrended std~0.757, max~2.627
  (3) data ratio ~0.51 vs model 0.839  -> ~1.6x
Run from the repo root."""
import sys, datetime, statistics as st
from pathlib import Path

try:
    import openpyxl
except ImportError:
    sys.exit("needs openpyxl (available in the repo environment)")

ROOT = Path(__file__).resolve().parents[2]
SAMPLE_START = datetime.datetime(1993, 4, 1)   # 1993Q2, the estimation panel start
MODEL_SD_STD, MODEL_SD_MAX, MODEL_YHAT_STD = 2.0692, 7.4744, 2.4668   # E14 post-rescale pins

def col_by_id(rows, series_id, want_type="Seasonally Adjusted"):
    ids, types = rows[9], rows[2]
    for i, sid in enumerate(ids):
        if sid == series_id:
            if types[i] != want_type:
                sys.exit(f"{series_id}: found but Series Type is {types[i]!r}, want {want_type!r}")
            return i
    sys.exit(f"series id {series_id} not found -- ABS layout changed; re-locate by header")

def load(fname):
    wb = openpyxl.load_workbook(ROOT / fname, read_only=True)
    rows = list(wb["Data1"].iter_rows(values_only=True))
    wb.close()
    return rows

def acf(x, k):
    n = len(x); m = st.mean(x)
    den = sum((v - m) ** 2 for v in x)
    return sum((x[t] - m) * (x[t - k] - m) for t in range(k, n)) / den

def detrend(x):
    n = len(x); tbar = (n - 1) / 2.0; m = st.mean(x)
    b = sum((t - tbar) * (x[t] - m) for t in range(n)) / sum((t - tbar) ** 2 for t in range(n))
    return [x[t] - m - b * (t - tbar) for t in range(n)], b

def hp_cycle(y, lam=1600.0):
    import numpy as np
    n = len(y)
    D = np.zeros((n - 2, n))
    for i in range(n - 2):
        D[i, i], D[i, i + 1], D[i, i + 2] = 1.0, -2.0, 1.0
    with np.errstate(all="ignore"):   # macOS Accelerate matmul emits spurious FP warnings; result asserted finite below
        tau = np.linalg.solve(np.eye(n) + lam * (D.T @ D), np.asarray(y, float))
    cyc = list(np.asarray(y, float) - tau)
    assert all(math.isfinite(c) for c in cyc), "HP solve produced non-finite cycle"
    return cyc

v = load("data/abs_rba/abs_5206_vol.xlsx")
g = load("data/abs_rba/abs_5206_industry_gva.xlsx")
cv = {k: col_by_id(v, sid) for k, sid in
      [("sde", "A2304116K"), ("gdp", "A2304402X"), ("gne", "A2304113C"),
       ("x", "A2304114F"), ("m", "A2304115J")]}
cg = {k: col_by_id(g, sid) for k, sid in
      [("sdp", "A2303471K"), ("gva", "A2303469X"), ("tls", "A2323353V")]}

dv = {r[0]: {k: r[c] for k, c in cv.items()} for r in v[10:] if isinstance(r[0], datetime.datetime)}
dg = {r[0]: {k: r[c] for k, c in cg.items()} for r in g[10:] if isinstance(r[0], datetime.datetime)}

import math
sd1, dcv, lgdp, dates = [], [], [], []
resP, resE = [], []   # additivity residuals, $m
for t in sorted(set(dv) & set(dg)):
    if t < SAMPLE_START:
        continue
    a, b = dv[t], dg[t]
    if any(a[k] is None for k in a) or any(b[k] is None for k in b):
        continue
    sd1.append(100.0 * (a["sde"] - b["sdp"]) / a["gdp"])
    dcv.append(100.0 * math.log((a["gne"] + a["x"] - a["m"]) / (b["gva"] + b["tls"])))
    lgdp.append(100.0 * math.log(a["gdp"]))
    resP.append(a["gdp"] - (b["gva"] + b["tls"] + b["sdp"]))
    resE.append(a["gdp"] - (a["gne"] + a["x"] - a["m"] + a["sde"]))
    dates.append(t)

n = len(sd1)
print(f"sample {dates[0]:%Y-%m} .. {dates[-1]:%Y-%m}  n={n}")
print(f"ABS additivity ($m): P-side max|GDP-(GVA+TLS+SDP)| = {max(abs(r) for r in resP):.0f}"
      f"  (holds -> SD(x)=GDP-components(x), so SD(E)-SD(P)=GDP(P)-GDP(E): model counterpart is -sd_gap)")
print(f"                     E-side max|GDP-(GNE+X-M+SDE)| = {max(abs(r) for r in resE):.0f}"
      f"  (chain non-additivity -> published SD(E) is NOT the CVM residual; hence comparator (2))")

print("\n(1) published-SD comparator  100*(SD(E)-SD(P))/GDP :")
print(f"    std={st.pstdev(sd1):.4f}  mean={st.mean(sd1):.4f}  max|.|={max(abs(x) for x in sd1):.4f}")
print(f"    ACF(1..4) = {acf(sd1,1):+.3f} {acf(sd1,2):+.3f} {acf(sd1,3):+.3f} {acf(sd1,4):+.3f}   (white -> its std IS its innovation std)")
k = n // 3
sub = [st.pstdev(sd1[i * k:(i + 1) * k if i < 2 else n]) for i in range(3)]
print(f"    sub-period thirds std = {sub[0]:.4f} / {sub[1]:.4f} / {sub[2]:.4f}"
      f"   -> model/data std ratio range {MODEL_SD_STD/max(sub):.2f}x .. {MODEL_SD_STD/min(sub):.2f}x (full-sample {MODEL_SD_STD/st.pstdev(sd1):.2f}x)")
d1 = [sd1[t] - sd1[t - 1] for t in range(1, n)]
print(f"    std(first difference) = {st.pstdev(d1):.4f}")

dt2, slope = detrend(dcv)
d2 = [dcv[t] - dcv[t - 1] for t in range(1, n)]
print("\n(2) chain-volume direct comparator  100*ln((GNE+X-M)/(GVA+TLS)) :")
print(f"    raw: std={st.pstdev(dcv):.4f}  mean={st.mean(dcv):.4f}  max|.|={max(abs(x) for x in dcv):.4f}"
      f"   (trending: slope {slope:+.5f}/q -- independent data evidence that the free E-vs-P wedge drifts)")
print(f"    linearly detrended: std={st.pstdev(dt2):.4f}  max|.|={max(abs(x) for x in dt2):.4f}   first-diff std={st.pstdev(d2):.4f}")
print(f"    model/data std ratio: raw {MODEL_SD_STD/st.pstdev(dcv):.2f}x   detrended {MODEL_SD_STD/st.pstdev(dt2):.2f}x")

cyc = hp_cycle(lgdp)
print("\n(3) scale-free (discrepancy std / cycle std):")
print(f"    data HP(1600) cycle std of 100*ln GDP = {st.pstdev(cyc):.4f}  -> data ratio {st.pstdev(sd1)/st.pstdev(cyc):.3f}")
print(f"    model ratio = {MODEL_SD_STD}/{MODEL_YHAT_STD} = {MODEL_SD_STD/MODEL_YHAT_STD:.3f}"
      f"   -> scale-free model/data = {(MODEL_SD_STD/MODEL_YHAT_STD)/(st.pstdev(sd1)/st.pstdev(cyc)):.2f}x")

print("\n(4) innovation comparator (like-for-like vs the white data series):")
print(f"    target: model std(dD) (W1.M6 measures it) vs data {st.pstdev(sd1):.4f}"
      f"   [the data series is white, so its std is its innovation std; the model's sd_gap is an AR(1-theta_E) filter of dD]")
print("\nCaveats: (a) published SDs are POST-supply-use-balancing -- the pre-balancing E-vs-P distance is"
      "\n  not published [assumed-absent]; (b) the data discrepancy is measurement error between two"
      "\n  observations of one economy, the model's is specification distance between two aggregators;"
      "\n  (c) the accounts' E-vs-P bridge includes taxes-less-subsidies, which au_pac.mod does not model"
      "\n  as a separate wedge. Use as a yardstick PANEL, never a calibration pin.")
