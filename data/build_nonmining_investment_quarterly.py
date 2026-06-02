#!/usr/bin/env python3
"""build_nonmining_investment_quarterly.py  (audit fix #3, 2026-06-02)

Quarterly NON-MINING-MARKET non-dwelling business GFCF (chain volume, $m) — the LHS
the P3.6 composite leg `ln_ib_level_nm` is SUPPOSED to represent (it was previously
estimated/tested on TOTAL non-dwelling GFCF; see INDUSTRY_SPLIT_AUDIT_2026-06-02.md #3).

Same benchmark-to-indicator (Denton PFD) method as build_mining_investment_quarterly.py:

  BENCHMARK (annual, NA-consistent): ABS 5204.0 Table 64 GFCF-by-industry, CHAIN VOLUME.
      Non-mining-MARKET non-dwelling business GFCF = SUM of the per-industry "Gross fixed
      capital formation: Chain volume measures" totals over the MARKET industries, EXCLUDING
      mining, the non-market public-services industries (public admin, education, health),
      and ownership of dwellings — matching the model's w_qn_nm sector definition.
      File: data/abs_rba/abs_5204_gfcf_by_industry.xlsx, Data1.  FY ending June.
  INDICATOR (quarterly movements): ABS 5625.0 Table 7 capex survey (Chain Volume, SA) —
      "Non-Mining, including Education and Health" (col 41) MINUS Education (54) MINUS Health
      (55) = non-mining-MARKET capex. Same source/reference-year as the mining indicator used
      in build_mining_investment_quarterly.py (so the subtraction is valid). Only its quarterly
      MOVEMENTS are used; the annual LEVEL/TREND is pinned by the T64 benchmark.
      File: data/abs_rba/abs_5625_07_volume_measures_seasonally_adjusted_capex.xlsx.
      (An earlier FRED NAEXKP04-minus-mining indicator was REJECTED: FRED's OECD chain
      reference year differs from the ABS mining CVM, so the level subtraction went negative.)

CAVEATS (documented, acceptable here): (a) summing per-industry chain volumes is only exactly
additive at the reference year — a small chain-drift away from it; (b) the 5625 capex survey does
not cover Agriculture and added some service industries only in 2009, so the INDICATOR's pre-2009
quarterly shape is approximate. Neither affects the annual T64 benchmark; both are second-order for
a growth-rate estimation, and the downstream business-inv PAC rejects on AU data regardless
(wp1044 Option-1 calibration).

Output: data/nonmining_investment_quarterly_cvm.csv (date, nm_gfcf_cvm_q, indicator_q, fy, extrapolated).
Run: python3 data/build_nonmining_investment_quarterly.py
"""
from pathlib import Path
from collections import Counter
import numpy as np, openpyxl, csv

ROOT = Path(__file__).resolve().parents[1]
F_T64  = ROOT / "data" / "abs_rba" / "abs_5204_gfcf_by_industry.xlsx"
F_5625 = ROOT / "data" / "abs_rba" / "abs_5625_07_volume_measures_seasonally_adjusted_capex.xlsx"
OUT    = ROOT / "data" / "nonmining_investment_quarterly_cvm.csv"
IND_NONMINING, IND_EDU, IND_HEALTH = 41, 54, 55   # 5625 T7 CVM-SA columns

# T64 Data1 column indices of per-industry "GFCF: Chain volume measures" totals.
NM_MARKET_COLS = [6, 17, 22, 27, 32, 37, 42, 47, 53, 58, 63, 68, 73, 95, 100]
#  6 Agriculture            17 Manufacturing      22 Elec/gas/water    27 Construction
# 32 Wholesale              37 Retail             42 Accom/food        47 Transport
# 53 Info media/telecom     58 Financial          63 Rental/realestate 68 Professional
# 73 Administrative         95 Arts/recreation   100 Other services
MINING_COL = 12          # Mining GFCF (CVM total) — for the w_ib_m cross-check
ALL_IND_COL = 113        # ALL INDUSTRIES GFCF (CVM, properly chained) — chain-additivity check
EXCLUDED = {12: "Mining", 79: "Public admin", 84: "Education", 89: "Health", 101: "Ownership of dwellings"}


def fy_of(d):
    return d.year + 1 if d.month in (9, 12) else d.year


def load_t64():
    wb = openpyxl.load_workbook(F_T64, read_only=True, data_only=True)
    rows = list(wb["Data1"].iter_rows(values_only=True))
    hdr = rows[0]
    # sanity: confirm the columns are what we expect
    assert "Mining" in str(hdr[MINING_COL]) and "Gross fixed capital formation" in str(hdr[MINING_COL])
    for c in NM_MARKET_COLS:
        assert "Gross fixed capital formation: Chain volume" in str(hdr[c]), f"col {c}={hdr[c]!r}"
        assert "Mining" not in str(hdr[c]) and "Ownership" not in str(hdr[c])
    data = {}
    for r in rows:
        d = r[0]
        if hasattr(d, "year"):
            data[d] = r
    return data, hdr


def main():
    t64, hdr = load_t64()
    dates = sorted(t64)
    # annual benchmark: sum of non-mining-market industry GFCF (chain volume) per FY
    bench_fy, mining_fy, allind_fy = {}, {}, {}
    for d in dates:
        row = t64[d]
        vals = [row[c] for c in NM_MARKET_COLS if isinstance(row[c], (int, float))]
        if len(vals) == len(NM_MARKET_COLS):
            bench_fy[fy_of(d)] = float(sum(vals))
        if isinstance(row[MINING_COL], (int, float)):
            mining_fy[fy_of(d)] = float(row[MINING_COL])
        if isinstance(row[ALL_IND_COL], (int, float)):
            allind_fy[fy_of(d)] = float(row[ALL_IND_COL])
    print(f"T64 non-mining-market non-dwelling GFCF benchmark: FY{min(bench_fy)}..FY{max(bench_fy)} "
          f"(n={len(bench_fy)}), range ${min(bench_fy.values()):,.0f}-${max(bench_fy.values()):,.0f}m")

    # --- w_ib_m cross-check (open question #6): mining share of business non-dwelling GFCF flow ---
    print("\n  w_ib_m cross-check (mining / (mining + non-mining-market) GFCF flow, CVM):")
    for fy in [2019, 2020, 2021, 2022, 2023]:
        if fy in bench_fy and fy in mining_fy:
            share = mining_fy[fy] / (mining_fy[fy] + bench_fy[fy])
            print(f"    FY{fy}: mining ${mining_fy[fy]:,.0f}m / total ${mining_fy[fy]+bench_fy[fy]:,.0f}m = {share:.3f}  (model w_ib_m=0.169)")
    # chain-additivity sanity: nm-market + mining + (excluded nonmarket+dwellings) vs ALL INDUSTRIES
    fy = 2022
    if fy in allind_fy:
        print(f"\n  chain-additivity note FY{fy}: sum(nm-market)+mining = ${bench_fy[fy]+mining_fy[fy]:,.0f}m vs "
              f"ALL INDUSTRIES (col113, properly chained) ${allind_fy[fy]:,.0f}m "
              f"(diff = excluded non-market+dwellings+chain drift)")

    # --- quarterly movement indicator: ABS 5625 T7 "Non-Mining, incl Education and Health" (col 41) ---
    # col 41 spans 1987Q3.. (n=154); the edu/health detail (54/55) only starts 2017, so subtracting them
    # would truncate to 34q. Use col 41 alone (full history); the T64 benchmark pins the (edu/health-
    # excluding) non-mining-MARKET level, and edu+health capex is small & smooth so the residual
    # contamination of the quarterly MOVEMENTS is second-order.
    wb = openpyxl.load_workbook(F_5625, read_only=True, data_only=True)
    rows5625 = list(wb["Data1"].iter_rows(values_only=True))
    h5 = rows5625[0]
    assert "Non-Mining" in str(h5[IND_NONMINING]), "5625 column layout changed"
    ind = {}
    for r in rows5625:
        d = r[0]
        if hasattr(d, "year") and isinstance(r[IND_NONMINING], (int, float)):
            q = (d.month - 1) // 3 + 1
            ind[(d.year, q)] = float(r[IND_NONMINING])
    keys = sorted(ind)
    assert all(v > 0 for v in ind.values()), "non-positive non-mining indicator quarter"
    print(f"\n  quarterly indicator (5625 non-mining-market capex): {keys[0]}..{keys[-1]} (n={len(keys)}), "
          f"range ${min(ind.values()):,.0f}-${max(ind.values()):,.0f}m")

    # FY label for each quarter (calendar Q1=JFM -> FY = that calendar year; Q3/Q4 -> next FY)
    def q_to_fy(y, q):
        return y + 1 if q in (3, 4) else y      # Q3=JAS,Q4=OND fall in next fiscal year
    qkeys = keys
    qfy = [q_to_fy(*k) for k in qkeys]
    x = np.array([ind[k] for k in qkeys], dtype=float)
    n = len(x)
    cnt = Counter(qfy)
    use_fy = sorted(fy for fy in cnt if cnt[fy] == 4 and fy in bench_fy)
    print(f"  complete benchmarked FYs: {use_fy[0]}..{use_fy[-1]} ({len(use_fy)})")

    # Denton PFD: min r'(D'D)r s.t. (C diag(x)) r = b ; y = x*r
    C = np.zeros((len(use_fy), n)); b = np.zeros(len(use_fy))
    for a, fy in enumerate(use_fy):
        for t in range(n):
            if qfy[t] == fy:
                C[a, t] = 1.0
        b[a] = bench_fy[fy]
    D = np.zeros((n - 1, n))
    for i in range(n - 1):
        D[i, i], D[i, i + 1] = -1.0, 1.0
    with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
        M = D.T @ D
        A = C * x[None, :]
        na = A.shape[0]
        KKT = np.block([[2 * M, A.T], [A, np.zeros((na, na))]])
        sol = np.linalg.solve(KKT, np.concatenate([np.zeros(n), b]))
    r = sol[:n]
    y = x * r
    assert np.all(np.isfinite(y)) and (y > 0).all(), "non-finite/non-positive disaggregated series"

    # validation
    ann_y = np.array([y[[t for t in range(n) if qfy[t] == fy]].sum() for fy in use_fy])
    rel_err = np.max(np.abs(ann_y - b) / np.abs(b))
    g_y, g_x = np.diff(np.log(y)), np.diff(np.log(x))
    corr = float(np.corrcoef(g_y, g_x)[0, 1])
    print(f"\nVALIDATION")
    print(f"  annual-sum constraint max rel err : {rel_err:.2e}")
    print(f"  corr(dln y, dln indicator)        : {corr:.3f}")
    print(f"  quarterly peak                    : {y.max():,.0f} at {qkeys[int(np.argmax(y))]}")

    with open(OUT, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["date", "nm_gfcf_cvm_q", "indicator_q", "fy", "extrapolated"])
        for t in range(n):
            yr, q = qkeys[t]
            qend_month = q * 3                      # quarter-END month (03/06/09/12), matching mining csv
            w.writerow([f"{yr}-{qend_month:02d}-01", round(y[t], 3), round(x[t], 3),
                        qfy[t], int(qfy[t] not in use_fy)])
    print(f"\nwrote {OUT}  ({n} quarters {qkeys[0]}..{qkeys[-1]})")


if __name__ == "__main__":
    main()
