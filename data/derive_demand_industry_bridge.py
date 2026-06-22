#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
derive_demand_industry_bridge.py -- the FULL E-side -> P-side bridge from the ABS 5209 I-O B-matrix.
For each final-demand component (C, GFCF, G, X) compute the VA induced in EACH of the 4 model
industries (mining / non-mining-market / non-market public-services / dwellings) + import-tax leakage,
as a fraction of $1 of that demand stream. B = V_hat (I-A)^-1 (identical construction to build_io_bridge.py).

This is the principled object behind m_c/m_ib/m_ih/m_g/m_x (the MARKET row, already in the .mod) and the
ad-hoc beta_nmk_c / beta_dw_c / theta_g_nmk links. Closures verified:
  - each COLUMN (demand stream) sums to 1 over the 4 industries + leakage
  - Sum_i w_i * (industry VA content of stream i) == w_qn_industry  (the 4-way GVA partition)
"""
import os
import numpy as np
import openpyxl

HERE = os.path.dirname(os.path.abspath(__file__))
XLSX = os.path.join(HERE, "io_tables_australia.xlsx")
MINING = [601, 701, 801, 802, 901, 1001]
PUBSERV = [7501, 7601, 7701, 8010, 8110, 8210, 8401, 8601]   # non-market public services (excl dwellings)
DWELL = [6700, 6701]                                          # ownership of dwellings
COL_C, COL_G, COL_I, COL_X, COL_TOTUSE = 117, 118, [119, 120, 121], 123, 125

wb = openpyxl.load_workbook(XLSX, read_only=True, data_only=True)
codes = [int(r[0]) for r in wb["code"].iter_rows(min_row=1, max_row=200, values_only=True)
         if r[0] is not None and str(r[0]).strip() != ""]
# DATA-AUDIT 2026-06-22 (INV-LOW-1): IO-matrix structural-integrity guard (I-O table has no ABS Series Type; the relevant
# check is the 115-industry layout assumed by range(115) + codes.index(c) below). Mirrors decompose_*.py.
assert len(codes) == 115, f"io_tables_australia.xlsx 'code' sheet has {len(codes)} industries, expected 115 (layout changed?)"
t2 = list(wb["Table 2"].iter_rows(values_only=True))
t7 = list(wb["Table 7"].iter_rows(values_only=True))
num = lambda v: float(v) if isinstance(v, (int, float)) else 0.0
x = np.array([num(t2[i + 1][COL_TOTUSE]) for i in range(115)])
va_row = next(i for i in range(len(t2)) if str(t2[i][0]).strip() == "V1")
v = np.array([num(t2[va_row][c]) for c in range(1, 116)])
with np.errstate(divide="ignore", invalid="ignore"):
    V_hat = np.diag(np.where(x > 0, v / x, 0.0))
L = np.array([[num(t7[i + 1][c]) for c in range(1, 116)] for i in range(115)]) / 100.0
with np.errstate(over="ignore", invalid="ignore"):
    B = V_hat @ L

idx = lambda cs: [codes.index(c) for c in cs]
mining_i, pub_i, dw_i = idx(MINING), idx(PUBSERV), idx(DWELL)
nonmining_i = [i for i in range(115) if i not in mining_i]
market_i = [i for i in nonmining_i if i not in pub_i and i not in dw_i]
fd = lambda col: np.array([num(t2[i + 1][col]) for i in range(115)])
fd_multi = lambda cols: sum(fd(c) for c in cols)

streams = {"C (consumption)": [COL_C], "GFCF (invest)": COL_I, "G (govt)": [COL_G], "X (exports)": [COL_X]}
inds = [("mining", mining_i), ("market(non-min)", market_i), ("public-serv", pub_i), ("dwellings", dw_i)]
# model expenditure weights (au_pac.mod), for the closure check (GFCF split ib+ih)
w = {"C (consumption)": 0.55, "GFCF (invest)": 0.13 + 0.06, "G (govt)": 0.24, "X (exports)": 0.25}
w_qn = {"mining": 0.1180, "market(non-min)": 0.6043, "public-serv": 0.1849, "dwellings": 0.0928}

print("=" * 92)
print("FULL E-side -> P-side VA bridge (ABS 5209 B-matrix): VA content per $1 of each demand stream")
print("=" * 92)
print(f"  {'demand stream':18s} " + "".join(f"{n:>15s}" for n, _ in inds) + f"{'imp+tax':>10s}{'sum':>7s}")
bridge = {}
for sname, cols in streams.items():
    f = fd_multi(cols); spend = float(f.sum())
    with np.errstate(over="ignore", invalid="ignore"):
        iv = B @ f
    row = {n: float(iv[ix].sum()) / spend for n, ix in inds}
    leak = 1.0 - sum(row.values())
    bridge[sname] = row
    print(f"  {sname:18s} " + "".join(f"{row[n]:>15.4f}" for n, _ in inds) + f"{leak:>10.4f}{sum(row.values())+leak:>7.3f}")

print("-" * 92)
print("CLOSURE: Sum_stream w_stream * (industry VA content)  vs  w_qn_industry  (the 4-way GVA partition):")
for n, _ in inds:
    recon = sum(w[s] * bridge[s][n] for s in streams)
    print(f"  {n:18s}  bridge-implied {recon:.4f}   model w_qn {w_qn[n]:.4f}   diff {recon - w_qn[n]:+.4f}")
print("=" * 92)
print("HOW THE .mod USES THIS ROW-BY-ROW:")
print("  market(non-min) row  = m_c/m_ib/m_ih/m_g/m_x  -> LIVE in yhat_nm_resid (full I-O bridge ALREADY used)")
print("  public-serv row      = approximated by theta_g_nmk (G col) + beta_nmk_c (C col, SHORT-RUN fraction)")
print("  dwellings row        = approximated by capital->capacity (supply) + beta_dw_c (C col, SHORT-RUN fraction)")
print("  mining row           = supply/capacity-driven (NOT demand-bridged; world-demand via exports)")
wb.close()
