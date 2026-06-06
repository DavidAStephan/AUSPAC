#!/usr/bin/env python3
"""estimate_nmk_employment.py  --  n_q_nmk producing script (non-market employment leg, 2026-06-06)

Estimates the NON-MARKET (public services: ABS divisions O Public Administration & Safety,
P Education & Training, Q Health Care & Social Assistance) employment elasticity to non-market
value-added, n_q_nmk, in the model's intended OWN form (au_pac.mod, to be wired):

    ln_N_nmk = ln_N_nmk(-1) + n_q_nmk * dln_Q_nmk     =>    dln_N_nmk = c + n_q_nmk * dln_Q_nmk

This is the PEER-A HUC employment leg `nehuceq` (.scratch_refs/peera_equations.txt:986-994): a
LEONTIEF labour-requirement that error-corrects employment to output (and efficiency) with NO
factor-price term — public services have no factor substitution, so labour is (near) unit-elastic
to output. The structural prior is n_q_nmk ~ 1, BUT per the no-calibration rule this is a PRIOR to
be TESTED, not asserted: the value is OLS-estimated and written back verbatim (the only committed
analog, mining n_q_m=0.2241, warns against assuming ~1).

WHY THIS LEG EXISTS: AUSPAC currently has NO non-market employment at all — ~25-31% of the AU
workforce (O+P+Q) is silently folded into the 0.98 "non-mining" slice of ln_n_level (au_pac.mod).
This script produces the elasticity for the new ln_N_nmk leaf.

DATA (read from source, mirroring estimate_nmk_gap.py — q_nmk is NOT in supply_data_sector.mat):
  - Employment: data/abs_rba/abs_labour_acct_q_nonmarket_OPQ_sa.csv  (NEW download 2026-06-06,
    ABS Labour Account LABOUR_ACCT_Q, MEASURE M19=persons / M28=hours, IND O+P+Q, SA TSEST=20,
    SDMX: .../data/ABS,LABOUR_ACCT_Q/M19+M28.AUS.O+P+Q.20.Q?startPeriod=1994-Q1). Non-market
    employment N_nmk = O+P+Q persons; labour input = persons*hours (robustness). 127 obs 1994Q3..2026Q1.
  - Value-added: data/abs_rba/abs_5206_industry_gva.xlsx, sheet Data1 (chain-volume SA $M):
    Q_nmk = "Public administration and safety" + "Education and training"
            + "Health care and social assistance"  (CVM SA), identical to estimate_nmk_gap.py.

NOTE on shares (surfaced by the new employment download): the non-market PERSONS share of total
employment is ~25% mean / ~31% latest — MUCH larger than the VA share w_qn_nmk=0.185, because these
divisions are labour-intensive. So when ln_N_nmk is wired into ln_n_level the carve-out weight
share_n_nmk must be the PERSONS share (~0.30), NOT 0.19 (the scoping doc sized it to the VA share).

Run: python3 data/pac_blocks/estimate_nmk_employment.py
"""
from pathlib import Path
import csv
import numpy as np
import openpyxl

ROOT = Path(__file__).resolve().parents[2]
ABS = ROOT / "data" / "abs_rba"


def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None)
    e = y - X @ b
    n, k = X.shape
    s2 = (e @ e) / (n - k)
    se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean()))
    dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return b, b / se, r2, dw, n


def read_series(path, sheet, must_have, must_not=("Percentage", "Trend", "Contributions", "Index Points", "Revision"),
                need=("$ Millions",)):
    """Identical column-match logic to estimate_nmk_gap.py: returns {(year,quarter): value}."""
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet]
    grid = [r for r in ws.iter_rows(min_row=1, max_row=11, values_only=True)]
    ncol = max(len(r) for r in grid)
    hdr = [" ".join(str(grid[ri][c]) for ri in range(len(grid)) if c < len(grid[ri]) and grid[ri][c] is not None)
           for c in range(ncol)]
    cand = [c for c in range(ncol) if all(t in hdr[c] for t in must_have) and all(t in hdr[c] for t in need)
            and not any(t in hdr[c] for t in must_not)]
    assert len(cand) == 1, f"{path.name}[{sheet}] {must_have}: matched {len(cand)} cols {cand}"
    col = cand[0]
    d, v = [], []
    for r in ws.iter_rows(min_row=11, values_only=True):
        if r[0] is not None and hasattr(r[0], "year") and isinstance(r[col] if col < len(r) else None, (int, float)):
            d.append((r[0].year, (r[0].month - 1) // 3 + 1)); v.append(float(r[col]))
    wb.close()
    return dict(zip(d, v))


# ---- Non-market VALUE-ADDED (CVM SA $M): O+P+Q, summed (= estimate_nmk_gap.py's nmk) ----
gva = ABS / "abs_5206_industry_gva.xlsx"
pub = read_series(gva, "Data1", ("Public administration and safety", "Seasonally Adjusted"))
edu = read_series(gva, "Data1", ("Education and training", "Seasonally Adjusted"))
hea = read_series(gva, "Data1", ("Health care and social assistance", "Seasonally Adjusted"))
Q_nmk = {q: pub[q] + edu[q] + hea[q] for q in pub if q in edu and q in hea}

# ---- Non-market EMPLOYMENT (persons) + hours: O+P+Q, summed ----
persons, hours = {}, {}
for r in csv.DictReader(open(ABS / "abs_labour_acct_q_nonmarket_OPQ_sa.csv")):
    yr, qq = int(r["TIME_PERIOD"][:4]), int(r["TIME_PERIOD"][-1])
    key, val = (yr, qq), float(r["OBS_VALUE"])
    tgt = persons if r["MEASURE"] == "M19" else hours
    tgt[key] = tgt.get(key, 0.0) + val      # sum O+P+Q

# ---- align on the common quarterly grid ----
grid = sorted(set(Q_nmk) & set(persons) & set(hours))
lnQ = np.log(np.array([Q_nmk[q] for q in grid]))
lnN = np.log(np.array([persons[q] for q in grid]))
lnH = np.log(np.array([hours[q] / persons[q] for q in grid]))   # hours per worker
dlnQ, dlnN, dlnL = np.diff(lnQ), np.diff(lnN), np.diff(lnN + lnH)

# --- headline: model form dln_N_nmk = c + n_q_nmk*dln_Q_nmk (persons; constant absorbs the trend) ---
Xc = np.column_stack([np.ones(len(dlnQ)), dlnQ])
b, t, r2, dw, n = ols(dlnN, Xc)
n_q_nmk = b[1]
print(f"[persons, with const]  n_q_nmk = {b[1]:+.4f} (t={t[1]:+.2f})  const = {b[0]:+.4f} (t={t[0]:+.2f})"
      f"  R2={r2:.3f} DW={dw:.2f} N={n}")

# --- robustness: no constant (folds trend into slope) ---
b2, t2, r22, dw2, n2 = ols(dlnN, dlnQ.reshape(-1, 1))
print(f"[persons, no const]    n_q_nmk = {b2[0]:+.4f} (t={t2[0]:+.2f})  R2={r22:.3f} DW={dw2:.2f} N={n2}")

# --- robustness: labour input (persons*hours) ---
bL, tL, r2L, dwL, nL = ols(dlnL, np.column_stack([np.ones(len(dlnQ)), dlnQ]))
print(f"[hours-incl, w const]  elas    = {bL[1]:+.4f} (t={tL[1]:+.2f})  R2={r2L:.3f} N={nL}")

print(f"\n=> n_q_nmk = {n_q_nmk:.4f}  (write back VERBATIM; Leontief prior was ~1 — TESTED, not asserted)")
print(f"   sample {grid[1]}..{grid[-1]}  (dln N={n})")

out = ROOT / "data/pac_blocks/results_nmk_employment.txt"
with open(out, "w") as f:
    f.write("Non-market (public services O+P+Q) employment elasticity to non-market VA  n_q_nmk\n")
    f.write("intended au_pac.mod leaf: ln_N_nmk = ln_N_nmk(-1) + n_q_nmk*dln_Q_nmk  (PEER-A HUC Leontief, nehuceq)\n")
    f.write("model form: dln_N_nmk = c + n_q_nmk*dln_Q_nmk, O+P+Q persons employment on O+P+Q CVM-SA GVA growth\n")
    f.write("data: abs_labour_acct_q_nonmarket_OPQ_sa.csv (M19 persons, SA) + abs_5206_industry_gva.xlsx (CVM SA)\n\n")
    f.write(f"[persons, with const]  n_q_nmk = {b[1]:+.4f} (t={t[1]:+.2f})  const = {b[0]:+.4f} (t={t[0]:+.2f})"
            f"  R2={r2:.3f} DW={dw:.2f} N={n}\n")
    f.write(f"[persons, no const]    n_q_nmk = {b2[0]:+.4f} (t={t2[0]:+.2f})  R2={r22:.3f} DW={dw2:.2f} N={n2}\n")
    f.write(f"[hours-incl, w const]  elas    = {bL[1]:+.4f} (t={tL[1]:+.2f})  R2={r2L:.3f} N={nL}\n\n")
    f.write(f"=> n_q_nmk = {n_q_nmk:.4f}  (headline = with-constant slope; the constant absorbs the non-market\n")
    f.write("   employment TREND, which the model carries via ln_N_star, so ln_N_nmk holds the cyclical elasticity\n")
    f.write("   only. Written back VERBATIM per the no-calibration rule. The PEER-A Leontief prior (n_q_nmk~1, unit-\n")
    f.write("   elastic) is TESTED here, not asserted.\n")
    f.write("   SHARE NOTE: non-market PERSONS share of total employment ~25% mean / ~31% latest (>> VA share 0.185,\n")
    f.write("   labour-intensive services) => the eventual ln_n_level carve-out weight share_n_nmk must be the\n")
    f.write("   persons share (~0.30), not the scoping doc's 0.19 (which was sized to the VA share).\n")
print(f"\nwrote {out}")
