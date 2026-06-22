#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
derive_w_nm_g.py -- Fix A (GOVT_NONMARKET_WORKPLAN_2026-06-14): re-derive the NON-MARKET
value-added content of government final demand (GFCE) from the ABS 5209 I-O B-matrix.

THE BUG: au_pac.mod consumes w_nm_g=0.886118 as the NON-MARKET routing share, but that
number is build_io_bridge.py line 560's nonmin_va_per_dollar([COL_G]) = the non-MINING VA
content (market non-mining + non-market public services). It over-attributes G to the
non-market POTENTIAL by including the market non-mining VA that G induces.

THE FIX: w_nm_g should be the NON-MARKET (public admin/defence/order/edu/health) VA content
of G, EXCLUDING dwellings (the model carves dwellings into a separate w_qn_dw block, so the
non-market sector w_qn_nmk=0.1849 is public-services only). This script computes it directly
off the same bridge B = V_hat (I-A)^-1 used by build_io_bridge.py, and cross-checks the
constraints in the workplan.
"""
import os
import numpy as np
import openpyxl

HERE = os.path.dirname(os.path.abspath(__file__))
XLSX = os.path.join(HERE, "io_tables_australia.xlsx")

MINING_CODES = [601, 701, 801, 802, 901, 1001]
# Non-market split as the model uses it: PUBLIC SERVICES only (dwellings are a SEPARATE
# w_qn_dw block in au_pac.mod, so they must NOT be in the non-market routing for theta_g_nmk).
PUBSERV_CODES = [7501, 7601, 7701, 8010, 8110, 8210, 8401, 8601]  # pubadm/defence/order/edu/health
DWELLINGS_CODES = [6700, 6701]                                     # imputed + actual rent
NONMARKET_INCL_DW = PUBSERV_CODES + DWELLINGS_CODES                # build_io_bridge.py's NONMARKET_CODES

COL_C, COL_G = 117, 118
COL_I = [119, 120, 121]
COL_INV, COL_X, COL_TFD, COL_TOTUSE = 122, 123, 124, 125

wb = openpyxl.load_workbook(XLSX, read_only=True, data_only=True)
ws_code = wb["code"]
codes = [int(r[0]) for r in ws_code.iter_rows(min_row=1, max_row=200, values_only=True)
         if r[0] is not None and str(r[0]).strip() != ""]
# DATA-AUDIT 2026-06-22 (INV-LOW-1): IO-matrix structural-integrity guard (the I-O table has no ABS Series Type, so the
# relevant check is the industry-count/layout, not SA). All reads below assume the 115-industry layout via range(115) +
# codes.index(c); assert it so a different I-O release can't silently mis-map columns. Mirrors decompose_*.py:53/56.
assert len(codes) == 115, f"io_tables_australia.xlsx 'code' sheet has {len(codes)} industries, expected 115 (layout changed?)"
t2 = list(wb["Table 2"].iter_rows(values_only=True))
t7 = list(wb["Table 7"].iter_rows(values_only=True))


def num(v):
    return float(v) if isinstance(v, (int, float)) else 0.0


x = np.array([num(t2[i + 1][COL_TOTUSE]) for i in range(115)], dtype=float)
va_row_idx = next(i for i in range(len(t2)) if str(t2[i][0]).strip() == "V1")
v = np.array([num(t2[va_row_idx][c]) for c in range(1, 116)], dtype=float)
with np.errstate(divide="ignore", invalid="ignore"):
    v_ratio = np.where(x > 0, v / x, 0.0)
V_hat = np.diag(v_ratio)
L100 = np.array([[num(t7[i + 1][c]) for c in range(1, 116)] for i in range(115)], dtype=float)
L = L100 / 100.0
with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
    B = np.asarray(V_hat, dtype=np.float64) @ np.asarray(L, dtype=np.float64)

mining_idx = [codes.index(c) for c in MINING_CODES]
non_mining_idx = [i for i in range(115) if i not in mining_idx]
pubserv_idx = [codes.index(c) for c in PUBSERV_CODES]
dwell_idx = [codes.index(c) for c in DWELLINGS_CODES]
nonmkt_incl_dw_idx = [codes.index(c) for c in NONMARKET_INCL_DW]
market_idx = [i for i in non_mining_idx if i not in nonmkt_incl_dw_idx]


def fd(col):
    return np.array([num(t2[i + 1][col]) for i in range(115)], dtype=float)


fG = fd(COL_G)
spendG = float(fG.sum())
with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
    ivG = B @ fG  # induced VA by product from $G of govt final demand

mining_g = float(ivG[mining_idx].sum()) / spendG
market_g = float(ivG[market_idx].sum()) / spendG
pubserv_g = float(ivG[pubserv_idx].sum()) / spendG
dwell_g = float(ivG[dwell_idx].sum()) / spendG
nonmin_g = float(ivG[non_mining_idx].sum()) / spendG
nonmkt_incl_dw_g = float(ivG[nonmkt_incl_dw_idx].sum()) / spendG
va_g = mining_g + nonmin_g
leak_g = 1.0 - va_g  # import + product-tax

# model params (au_pac.mod)
w_g = 0.24
w_qn_nmk = 0.1849  # CHAIN-VOLUME non-market (public services) share, excludes dwellings

print("=" * 78)
print("Fix A: NON-MARKET VA content of government final demand (GFCE), ABS 5209 B-matrix")
print("=" * 78)
print(f"  G spend (col118 total)             = {spendG:,.0f}")
print(f"  VA-content decomposition per $ of G (sums to 1 with leakage):")
print(f"    mining VA               mining_g  = {mining_g:.6f}")
print(f"    market non-mining VA    market_g  = {market_g:.6f}   (= m_g in CSV, was 0.303879)")
print(f"    PUBLIC-SERVICES VA      pubserv_g = {pubserv_g:.6f}   <== the CORRECT w_nm_g (excl dwellings)")
print(f"    dwellings VA            dwell_g   = {dwell_g:.6f}")
print(f"    import+tax leakage      leak_g    = {leak_g:.6f}")
print(f"    --------------------------------------------------")
print(f"    sum                               = {mining_g+market_g+pubserv_g+dwell_g+leak_g:.6f}  (=1)")
print()
print(f"  non-mining VA content   nonmin_g           = {nonmin_g:.6f}  <== OLD (WRONG) w_nm_g = 0.886118")
print(f"  non-market incl dwell   nonmkt_incl_dw_g   = {nonmkt_incl_dw_g:.6f}  (= nonmin - market = pubserv + dwell)")
print()
print("-" * 78)
print("  CANDIDATE w_nm_g values + downstream theta_g_nmk = w_nm_g*w_g/w_qn_nmk:")
for name, val in [("pubserv-only (EXCL dwellings, model-consistent)", pubserv_g),
                  ("incl dwellings", nonmkt_incl_dw_g),
                  ("OLD non-mining (the bug)", nonmin_g)]:
    contrib = val * w_g
    theta = contrib / w_qn_nmk
    ok = "OK  " if contrib <= w_qn_nmk else "FAIL"
    print(f"    {name:48s} w_nm_g={val:.6f}")
    print(f"        GDP-P contribution w_nm_g*w_g = {contrib:.6f}  vs w_qn_nmk={w_qn_nmk:.4f}  [{ok} contrib<=w_qn_nmk]")
    print(f"        theta_g_nmk = {theta:.6f}   (nmk grows {theta:.3f}x per pp of G)")
print("=" * 78)
wb.close()
