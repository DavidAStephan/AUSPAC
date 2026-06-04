#!/usr/bin/env python3
"""build_construction_data.py -- Construction-in-AU-data scoping calc (2026-06-04)

Quantifies, for the AUSPAC industry-split scoping question, where ANZSIC-E Construction
sits relative to the 4-way GVA partition (mining 0.1180 / non-mining-MARKET 0.6043 /
non-market-public 0.1849 / dwellings 0.0928) and how cyclical it is.

Mirrors data/build_dwelling_data.py (full-descriptor column match, never index) and the
dwelling cyclicality calc (HP-gap std + beta on the AGGREGATE GVA cycle).

Outputs (printed):
  (1) Construction (E) GVA share of total GVA and of non-mining-market.
  (2) Construction-OUTPUT cyclicality: HP-gap std, beta & corr vs the aggregate GVA gap.
      Also the sub-components (Building / Heavy&civil engineering / Construction services).
  (3) Residential-vs-non-residential CONSTRUCTION-OUTPUT split, and how construction GVA
      relates to the dwelling-INVESTMENT flow (dln_ih = Private Dwellings-Total GFCF) the
      model already carries.
  (4) Construction employment cyclicality -- only an ANNUAL NOMINAL proxy exists in-repo
      (5204 Compensation of employees, Construction); reported with caveats.

Sources (all SA chain-volume $M unless noted):
  abs_5206_industry_gva.xlsx Data1
    Construction (E) total           A2716179J   [col 133]  1974Q3+
    Construction (E) Building        A...         [col 130]  1994Q3+
    Construction (E) Heavy & civil   A...         [col 131]  1994Q3+
    Construction (E) Constr services A...         [col 132]  1994Q3+
    Mining (B) total                 A2716163R    [col 119]
    GVA at basic prices total        A2303597K    [col 161]  <- aggregate cycle ref
  abs_5206_vol.xlsx Data1
    Private Dwellings - Total                       [col 90]   = dln_ih / au_gfcf_dwelling
    Private Non-dwelling constr - New building      [col 92]
    Private Non-dwelling constr - New engineering   [col 93]
    Private Non-dwelling constr - Total             [col 95]
  abs_5204_compensation.xlsx Data1
    Compensation of employees, Construction         [col 45]   ANNUAL nominal, 1990-2025

Run: python3 data/build_construction_data.py
"""
from pathlib import Path
import math
import openpyxl

ROOT = Path(__file__).resolve().parents[1]
ABS = ROOT / "data" / "abs_rba"


def read_series(path, sheet, must_have, must_not=("Percentage changes", "Contributions",
                "Trend", "Revision"), need=("$ Millions",)):
    """Return (dates,(y,m)) , values for the ONE column whose concatenated header matches
    all `must_have`, all `need`, none of `must_not`. Fails loudly on 0 or >1 matches."""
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
                            + "\n".join(f"  [{c}] {hdr[c][:120]}" for c in cand))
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


# ---------- HP filter (lambda=1600 quarterly), the project's cycle definition ----------
def hp_filter(y, lam=1600.0):
    """Return cyclical gap (log dev) of log-level via Hodrick-Prescott (lambda=1600).
    Banded Cholesky solve of (I + lam D'D) trend = y; numerically stable on long series."""
    import numpy as np
    from scipy.linalg import solveh_banded
    n = len(y)
    yv = np.log(np.asarray(y, float))
    # (I + lam D'D) is symmetric pentadiagonal; build upper bands [d2; d1; d0]
    d0 = np.ones(n); d1 = np.zeros(n); d2 = np.zeros(n)
    # D is (n-2) x n second-difference; A = I + lam D'D
    for i in range(n - 2):           # row i of D hits cols i,i+1,i+2 with 1,-2,1
        for (a, ca) in ((i, 1.0), (i + 1, -2.0), (i + 2, 1.0)):
            for (b, cb) in ((i, 1.0), (i + 1, -2.0), (i + 2, 1.0)):
                v = lam * ca * cb
                if b == a:
                    d0[a] += v
                elif b == a + 1:
                    d1[a + 1] += v
                elif b == a + 2:
                    d2[a + 2] += v
    ab = np.vstack([d2, d1, d0])     # upper-diagonal ordered banded form
    trend = solveh_banded(ab, yv, lower=False)
    return yv - trend


def stats(x):
    import numpy as np
    x = np.asarray(x, float)
    return float(x.mean()), float(x.std(ddof=1))


def beta_corr(y_gap, x_gap):
    """OLS slope of y_gap on x_gap (no intercept-needed, both ~mean0) + Pearson corr."""
    import numpy as np
    y = np.asarray(y_gap, float); x = np.asarray(x_gap, float)
    y = y - y.mean(); x = x - x.mean()
    beta = float((x @ y) / (x @ x))
    corr = float((x @ y) / math.sqrt((x @ x) * (y @ y)))
    return beta, corr


def qkey(y, m):
    return (y, (m - 1) // 3 + 1)


# ============================ LOAD SERIES ============================
# total-of-industry columns have a blank 2nd descriptor -> match on unique Series ID
gva_c_d, gva_c = read_series(ABS / "abs_5206_industry_gva.xlsx", "Data1",
                             ("A2716179J", "Seasonally Adjusted"))           # Construction (E) total
gva_tot_d, gva_tot = read_series(ABS / "abs_5206_industry_gva.xlsx", "Data1",
                                 ("A2303469X", "Seasonally Adjusted"))       # GVA at basic prices total (SA)
gva_min_d, gva_min = read_series(ABS / "abs_5206_industry_gva.xlsx", "Data1",
                                 ("A2716163R", "Seasonally Adjusted"))       # Mining (B) total
# sub-components (1994Q3+)
gva_cb_d, gva_cb = read_series(ABS / "abs_5206_industry_gva.xlsx", "Data1",
                               ("Building construction", "Seasonally Adjusted"))
gva_ce_d, gva_ce = read_series(ABS / "abs_5206_industry_gva.xlsx", "Data1",
                               ("Heavy and civil engineering construction", "Seasonally Adjusted"))
gva_cs_d, gva_cs = read_series(ABS / "abs_5206_industry_gva.xlsx", "Data1",
                               ("Construction services", "Seasonally Adjusted"))

# GFCF volume: dwellings-total (= dln_ih) + non-dwelling construction split
idw_d, idw = read_series(ABS / "abs_5206_vol.xlsx", "Data1",
                         ("Dwellings - Total", "Seasonally Adjusted"))
ndb_d, ndb = read_series(ABS / "abs_5206_vol.xlsx", "Data1",
                         ("Non-dwelling construction - New building", "Seasonally Adjusted"))
nde_d, nde = read_series(ABS / "abs_5206_vol.xlsx", "Data1",
                         ("Non-dwelling construction - New engineering construction", "Seasonally Adjusted"))

# annual nominal construction compensation of employees (labour proxy)
comp_d, comp = read_series(ABS / "abs_5204_compensation.xlsx", "Data1",
                           ("Compensation of employees ;  Construction ;",),
                           must_not=("Percentage", "Trend"), need=("$ Millions",))

# index to quarter dicts
C = {qkey(*d): v for d, v in zip(gva_c_d, gva_c)}
TOT = {qkey(*d): v for d, v in zip(gva_tot_d, gva_tot)}
MIN = {qkey(*d): v for d, v in zip(gva_min_d, gva_min)}
CB = {qkey(*d): v for d, v in zip(gva_cb_d, gva_cb)}
CE = {qkey(*d): v for d, v in zip(gva_ce_d, gva_ce)}
CS = {qkey(*d): v for d, v in zip(gva_cs_d, gva_cs)}
IDW = {qkey(*d): v for d, v in zip(idw_d, idw)}
NDB = {qkey(*d): v for d, v in zip(ndb_d, ndb)}
NDE = {qkey(*d): v for d, v in zip(nde_d, nde)}

# ============================ (1) GVA SHARES ============================
# 4-way partition weights (chain-volume FY2022-23, from next_session.md / project memory)
W_MINING, W_NM_MKT, W_NMK, W_DW = 0.1180, 0.6043, 0.1849, 0.0928
print("=" * 78)
print("(1) CONSTRUCTION (E) GVA SHARE")
# latest 4-quarter average share of total GVA (most current structure)
last8 = sorted(set(C) & set(TOT))[-8:]
shr_now = sum(C[k] for k in last8) / sum(TOT[k] for k in last8)
# whole-sample average
allq = sorted(set(C) & set(TOT))
shr_avg = sum(C[k] for k in allq) / sum(TOT[k] for k in allq)
print(f"  Construction GVA / total GVA  : latest-2yr {shr_now*100:.2f}%   whole-sample {shr_avg*100:.2f}%")
# construction is inside non-mining-market; share of that block
print(f"  -> share of non-mining-market block (w={W_NM_MKT}): {shr_now/W_NM_MKT*100:.1f}%")
print(f"  -> for scale: Mining E={W_MINING*100:.1f}% , dwellings={W_DW*100:.1f}% , non-market-public={W_NMK*100:.1f}%")
print(f"  -> Construction ({shr_now*100:.1f}%) is COMPARABLE to mining ({W_MINING*100:.1f}%) and LARGER than dwellings GVA ({W_DW*100:.1f}%)")

# ============================ (2) OUTPUT CYCLICALITY ============================
print("=" * 78)
print("(2) CONSTRUCTION-OUTPUT CYCLICALITY (HP lambda=1600, log gaps)")
# common grid for total Construction vs aggregate cycle: use full 1974Q3+ history
grid = sorted(set(C) & set(TOT))
c_lv = [C[k] for k in grid]
tot_lv = [TOT[k] for k in grid]
c_gap = hp_filter(c_lv)
tot_gap = hp_filter(tot_lv)
# also a NON-MINING-MARKET-ish aggregate cycle proxy = total GVA minus mining
gridm = sorted(set(C) & set(TOT) & set(MIN))
nm_lv = [TOT[k] - MIN[k] for k in gridm]
c_lv_m = [C[k] for k in gridm]
nm_gap = hp_filter(nm_lv)
c_gap_m = hp_filter(c_lv_m)

_, c_std = stats(c_gap)
_, tot_std = stats(tot_gap)
b_tot, r_tot = beta_corr(c_gap, tot_gap)
b_nm, r_nm = beta_corr(c_gap_m, nm_gap)
print(f"  Construction GVA gap std        : {c_std*100:.2f}%   (aggregate GVA gap std {tot_std*100:.2f}%)")
print(f"  -> Construction is {c_std/tot_std:.1f}x as volatile as aggregate GVA")
print(f"  beta(construction gap ~ TOTAL GVA gap) : {b_tot:+.2f}   corr {r_tot:+.2f}")
print(f"  beta(construction gap ~ NON-MINING GVA gap, total-minus-mining) : {b_nm:+.2f}   corr {r_nm:+.2f}")

# sub-component cyclicality (1994Q3+)
print("  -- sub-components (1994Q3+) gap std / beta-on-total / corr --")
sub_grid = sorted(set(CB) & set(CE) & set(CS) & set(TOT))
tot_gap_s = hp_filter([TOT[k] for k in sub_grid])
for nm, dct in [("Building construction", CB), ("Heavy & civil engineering", CE),
                ("Construction services", CS)]:
    g = hp_filter([dct[k] for k in sub_grid])
    _, sd = stats(g); b, r = beta_corr(g, tot_gap_s)
    # share of construction total
    shr = sum(dct[k] for k in last8 if k in dct) / sum(C[k] for k in last8 if k in dct) if all(k in dct for k in last8) else float('nan')
    print(f"    {nm:30s} std {sd*100:5.2f}%  beta {b:+5.2f}  corr {r:+.2f}  (~{shr*100:4.1f}% of E GVA)")

# ============================ (3) RESIDENTIAL vs NON-RESIDENTIAL ============================
print("=" * 78)
print("(3) RESIDENTIAL vs NON-RESIDENTIAL CONSTRUCTION (output, GFCF volume basis)")
g3 = sorted(set(IDW) & set(NDB) & set(NDE))
l8 = g3[-8:]
res = sum(IDW[k] for k in l8)              # dwelling investment = residential construction
nrb = sum(NDB[k] for k in l8)              # non-dwelling new BUILDING (commercial)
nre = sum(NDE[k] for k in l8)              # non-dwelling new ENGINEERING (infrastructure/mining)
tot_con = res + nrb + nre
print(f"  Latest-2yr private construction OUTPUT mix ($M/qtr avg):")
print(f"    Residential (Dwellings-Total, = dln_ih)      {res/8:8.0f}   {res/tot_con*100:5.1f}%")
print(f"    Non-resi BUILDING (commercial/offices)       {nrb/8:8.0f}   {nrb/tot_con*100:5.1f}%")
print(f"    Non-resi ENGINEERING (infra/mining/utils)    {nre/8:8.0f}   {nre/tot_con*100:5.1f}%")
print(f"    => residential = {res/tot_con*100:.0f}% of private construction output;"
      f" non-residential = {(nrb+nre)/tot_con*100:.0f}%")
print(f"    => engineering alone = {nre/tot_con*100:.0f}% (this is the MINING-CAPEX-driven leg)")

# cyclicality of each construction-output flow on the aggregate cycle
print("  -- cyclicality of each construction-OUTPUT flow (HP gap std / beta-on-total / corr) --")
gflow = sorted(set(IDW) & set(NDB) & set(NDE) & set(TOT))
tot_gap_f = hp_filter([TOT[k] for k in gflow])
for nm, dct in [("Residential (Dwellings-Total=ih)", IDW), ("Non-resi New building", NDB),
                ("Non-resi New engineering", NDE)]:
    g = hp_filter([dct[k] for k in gflow])
    _, sd = stats(g); b, r = beta_corr(g, tot_gap_f)
    print(f"    {nm:34s} std {sd*100:5.2f}%  beta {b:+6.2f}  corr {r:+.2f}")

# How construction VA relates to the dwelling-investment flow the model carries
print("  -- relation of Construction GVA to dwelling-INVESTMENT (dln_ih) --")
gva_ih = sorted(set(C) & set(IDW))
# correlation of QUARTERLY GROWTH (the model carries diffs)
import numpy as np
cg = np.diff(np.log([C[k] for k in gva_ih]))
ig = np.diff(np.log([IDW[k] for k in gva_ih]))
corr_growth = float(np.corrcoef(cg, ig)[0, 1])
# also gap-on-gap
c_gap_x = hp_filter([C[k] for k in gva_ih]); i_gap_x = hp_filter([IDW[k] for k in gva_ih])
b_xi, r_xi = beta_corr(c_gap_x, i_gap_x)
print(f"    corr(dln Construction GVA, dln ih)            = {corr_growth:+.2f}")
print(f"    beta(Construction GVA gap ~ dwelling-inv gap) = {b_xi:+.2f}  corr {r_xi:+.2f}")
print(f"    ratio of levels (Construction GVA / dwelling-inv flow, latest-2yr) = "
      f"{sum(C[k] for k in last8)/sum(IDW[k] for k in last8 if k in IDW):.2f}x")

# ============================ (4) EMPLOYMENT (proxy) ============================
print("=" * 78)
print("(4) CONSTRUCTION EMPLOYMENT CYCLICALITY -- ANNUAL NOMINAL PROXY ONLY")
print("    (no quarterly by-industry employment/hours series in-repo; 6202 is aggregate-only,")
print("     labour-account file is mining-only. Using 5204 annual NOMINAL Compensation of employees,")
print("     Construction, 1990-2025, deflated by nothing -> WEAK proxy, growth-corr on annual GVA.)")
comp_y = {y: v for (y, m), v in zip(comp_d, comp)}
# annual construction GVA (sum of 4 quarters) and annual total GVA, for the same years
def annual(dct):
    out = {}
    for (y, q), v in dct.items():
        out.setdefault(y, []).append(v)
    return {y: sum(vs) for y, vs in out.items() if len(vs) == 4}
cga = annual(C); tga = annual(TOT)
yrs = sorted(set(comp_y) & set(cga) & set(tga))
import numpy as np
comp_g = np.diff(np.log([comp_y[y] for y in yrs]))
cga_g = np.diff(np.log([cga[y] for y in yrs]))
tga_g = np.diff(np.log([tga[y] for y in yrs]))
print(f"    corr(d ln nominal-comp, d ln Construction GVA, annual) = {float(np.corrcoef(comp_g, cga_g)[0,1]):+.2f}")
print(f"    corr(d ln nominal-comp, d ln TOTAL GVA, annual)        = {float(np.corrcoef(comp_g, tga_g)[0,1]):+.2f}")
print(f"    (years {yrs[0]}-{yrs[-1]}, n={len(yrs)})")
print("=" * 78)
print("DONE. (No file written -- scoping calc; mirrors build_dwelling_data.py conventions.)")
