#!/usr/bin/env python3
"""build_dwelling_data.py  --  Milestone-A / Phase D1 dwelling-quasi-industry data (2026-06-04)

Assembles the three series the dwellings Production-of-Rent block needs, selecting columns by
FULL DESCRIPTOR MATCH (not fragile index — the trade-b1 lesson: always check the Series-Type row):

  Q_dw  ownership-of-dwellings VALUE ADDED, chain-volume SA, quarterly
        <- abs_5206_industry_gva.xlsx Data1, "Ownership of dwellings ; $ Millions Seasonally Adjusted" (A2529209F)
        [DATA-AUDIT 2026-06-22 HD-1: was mislabeled A2529206X = the TREND series; runtime correctly selects the SA
         one via must_have=("Ownership of dwellings","Seasonally Adjusted") below — mnemonic now matches the read.]
  I_dw  private dwelling GROSS FIXED CAPITAL FORMATION (total), chain-volume SA, quarterly
        <- abs_5206_vol.xlsx Data1, "Private ; ... Dwellings - Total ; Seasonally Adjusted $ Millions"
        (this is the SAME flow the model already carries as au_gfcf_dwelling / ih)
  K_dw  ALL-INDUSTRIES dwellings NET CAPITAL STOCK, chain-volume, ANNUAL (June-dated)
        <- abs_5204_net_capital_stock.xlsx Data1, "ALL INDUSTRIES ; Dwellings ; Net capital stock: Chain volume measures"

Writes data/dwelling_data_quarterly.csv (Q_dw, I_dw quarterly + K_dw annual on the June quarter) and
asserts units/signs. Mirrors build_mining_investment_quarterly.py conventions.

Run: python3 data/build_dwelling_data.py
"""
from pathlib import Path
import csv
import openpyxl

ROOT = Path(__file__).resolve().parents[1]
ABS = ROOT / "data" / "abs_rba"


def read_series(path, sheet, must_have, must_not=("Percentage changes", "Contributions", "Trend"),
                need=("$ Millions",)):
    """Return (dates, values) for the ONE column whose concatenated header matches all `must_have`
    tokens and none of `must_not`. Fails loudly if 0 or >1 columns match."""
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet]
    grid = [r for r in ws.iter_rows(min_row=1, max_row=11, values_only=True)]
    ncol = max(len(r) for r in grid)
    hdr = []
    for c in range(ncol):
        txt = " ".join(str(grid[ri][c]) for ri in range(len(grid))
                       if c < len(grid[ri]) and grid[ri][c] is not None)
        hdr.append(txt)
    cand = [c for c in range(ncol)
            if all(t in hdr[c] for t in must_have)
            and all(t in hdr[c] for t in need)
            and not any(t in hdr[c] for t in must_not)]
    assert len(cand) == 1, (f"{path.name}[{sheet}] {must_have}: matched {len(cand)} cols {cand}\n"
                            + "\n".join(f"  [{c}] {hdr[c][:110]}" for c in cand))
    col = cand[0]
    dates, vals = [], []
    for r in ws.iter_rows(min_row=11, values_only=True):
        d = r[0]
        if d is None or not hasattr(d, "year"):
            continue
        v = r[col] if col < len(r) else None
        if isinstance(v, (int, float)):
            dates.append((d.year, d.month))
            vals.append(float(v))
    wb.close()
    return dates, vals


# ---- Q_dw : ownership-of-dwellings GVA, CVM SA, quarterly ----
qd_dates, qd = read_series(ABS / "abs_5206_industry_gva.xlsx", "Data1",
                           must_have=("Ownership of dwellings", "Seasonally Adjusted"))
# ---- I_dw : private dwelling GFCF total, CVM SA, quarterly ----
id_dates, idw = read_series(ABS / "abs_5206_vol.xlsx", "Data1",
                            must_have=("Dwellings - Total", "Seasonally Adjusted"))
# ---- K_dw : all-industries dwellings net capital stock, CVM, annual (June) ----
kd_dates, kdw = read_series(ABS / "abs_5204_net_capital_stock.xlsx", "Data1",
                            must_have=("ALL INDUSTRIES", "Dwellings", "Net capital stock: Chain volume measures"),
                            must_not=("Percentage changes", "Contributions"))
# ---- rent deflator : HFCE "Rent and other dwelling services" current price / CVM (incl. imputed rent) ----
#      the dwelling-services price the ownership-of-dwellings VA deflator (pi_Q_dw) tracks.
rc_dates, rent_cp = read_series(ABS / "abs_5206_hfce.xlsx", "Data1",
                                must_have=("Rent and other dwelling services", "Current prices", "Seasonally Adjusted"),
                                must_not=("Percentage", "Trend", "Original"))
rv_dates, rent_cvm = read_series(ABS / "abs_5206_hfce.xlsx", "Data1",
                                 must_have=("Rent and other dwelling services", "Chain volume measures", "Seasonally Adjusted"),
                                 must_not=("Percentage", "Trend", "Original"))
assert rc_dates == rv_dates, "HFCE rent CP/CVM grids differ"
rent_defl_raw = [(d, cp / cv) for d, cp, cv in zip(rc_dates, rent_cp, rent_cvm) if cv]

# quarter key helper
def qkey(y, m):
    return (y, (m - 1) // 3 + 1)

Q = {qkey(*d): v for d, v in zip(qd_dates, qd)}
I = {qkey(*d): v for d, v in zip(id_dates, idw)}
# K is annual June-dated -> attach to the June quarter (Q2)
K = {(y, 2): v for (y, m), v in zip(kd_dates, kdw) if m == 6}
# rent deflator (normalised to recent-mean ~1), quarterly
Pr = {qkey(*d): r for d, r in rent_defl_raw}
_pn = [Pr[k] for k in sorted(Pr)[-40:]]
_pm = sum(_pn) / len(_pn)
Pr = {k: v / _pm for k, v in Pr.items()}

# sanity
assert all(v > 0 for v in Q.values()), "Q_dw must be strictly positive"
assert all(v > 0 for v in I.values()), "I_dw must be strictly positive"
assert all(v > 0 for v in K.values()), "K_dw must be strictly positive"

# common quarterly grid (sorted), 1974Q3.. for Q/I; K only on June quarters
allq = sorted(set(Q) | set(I))
y0, q0 = allq[0]
y1, q1 = allq[-1]
print(f"Q_dw : {len(Q)} q  ({min(Q)}..{max(Q)})  latest={Q[max(Q)]:.0f} $M")
print(f"I_dw : {len(I)} q  ({min(I)}..{max(I)})  latest={I[max(I)]:.0f} $M")
print(f"K_dw : {len(K)} annual June  ({min(K)}..{max(K)})  latest={K[max(K)]:.0f} $M")
print(f"Implied K/I (annual flow) latest ~ {K[max(K)]/(4*I[max(I)]):.1f}x  (dwelling stock ~ {K[max(K)]/1e6:.2f}tn)")

out = ROOT / "data" / "dwelling_data_quarterly.csv"
with open(out, "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["year", "quarter", "Q_dw_cvm_sa", "I_dw_cvm_sa", "K_dw_cvm_annual_june", "rent_defl"])
    yy, qq = y0, q0
    while (yy, qq) <= (y1, q1):
        w.writerow([yy, qq, Q.get((yy, qq), ""), I.get((yy, qq), ""), K.get((yy, qq), ""), Pr.get((yy, qq), "")])
        qq += 1
        if qq > 4:
            qq, yy = 1, yy + 1
print(f"wrote {out}  (incl. rent_defl from HFCE A2302223F/A2303254R)")
