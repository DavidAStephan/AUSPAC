#!/usr/bin/env python3
"""
Extend decompose_hfce_domestic.py to the OTHER final-demand expenditure categories
of ABS 5209 Table 2 (I-O use table, 2018-19), to assess whether their deflators
warrant the same domestic-VA treatment as the consumption deflator.

For each final-demand column we report
  (a) TOTAL (direct+indirect) IMPORT CONTENT at basic prices, computed as
        import_content = [ direct imported final demand
                          + m_coef' (I-A)^-1 (domestically-sourced final demand) ] / total
      where m_coef = (intermediate imports used by industry j) / output_j  (Table 3).
      Validated against HFCE -> 0.205 (cf. the reported omega_pc=0.216).
  (b) the DOMESTIC-VA composition split across the 5 AUSPAC model sectors via the
      VA-embodied bridge  B = V_hat (I-A)^-1  (same as the HFCE script).

Final-demand column map (openpyxl 0-indexed row-tuple positions), verified below by
additivity + magnitude + product composition:
  116 Total intermediate use
  117 HFCE                              (1,284,660)  direct-imp 0.142
  118 General government final consum.  (  593,514)  direct-imp 0.015
  119 Private GFCF  [biz + dwellings]   (  457,042)  direct-imp 0.172
  120 Public corporations GFCF          (   41,224)  direct-imp 0.091
  121 General government GFCF           (  108,042)  direct-imp 0.134
  122 Changes in inventories            (    6,409)  direct-imp 0.738
  123 Exports                           (  644,385)  direct-imp 0.000
  124 Total final use   125 Total use
NOTE: ABS Table 2 has NO standalone dwellings-GFCF column; dwellings investment is
bundled inside Private GFCF (col 119), dominated by product 3001 Residential building
construction (120,553). We split col 119 into HOUSING (product 3001) vs BUSINESS (rest).
"""
import os, numpy as np, openpyxl

HERE = os.path.dirname(os.path.abspath(__file__))
XLSX = os.path.join(HERE, "io_tables_australia.xlsx")
COL_TOTUSE = 125
ROW_GVA_LABEL = "V1"

# ---- 5-sector code groupings (identical to decompose_hfce_domestic.py) -------
MINING      = [601, 701, 801, 802, 901, 1001]
AGRICULTURE = [101, 102, 103, 201, 301, 401, 501]
DWELLING    = [6700, 6701]
NONMARKET   = [7501, 7601, 7701, 8010, 8110, 8210, 8401, 8601]
# NON-MINING MARKET = residual.

# product code of residential building construction = housing-investment proxy
RESIDENTIAL_CONSTRUCTION = 3001

def num(v):
    return float(v) if isinstance(v, (int, float)) else 0.0

wb = openpyxl.load_workbook(XLSX, read_only=True, data_only=True)
codes = [int(r[0]) for r in wb["code"].iter_rows(values_only=True) if r[0] is not None]
assert len(codes) == 115
name = {int(r[0]): r[1] for r in wb["code"].iter_rows(values_only=True) if r[0] is not None}
t2 = list(wb["Table 2"].iter_rows(values_only=True))
t3 = list(wb["Table 3"].iter_rows(values_only=True))
t7 = list(wb["Table 7"].iter_rows(values_only=True))

def code_idx(clist):
    return [codes.index(c) for c in clist]

idx = {"MINING": code_idx(MINING), "AGRICULTURE": code_idx(AGRICULTURE),
       "DWELLING": code_idx(DWELLING), "NONMARKET": code_idx(NONMARKET)}
assigned = set(sum(idx.values(), []))
idx["NONMINING_MARKET"] = [i for i in range(115) if i not in assigned]
SECTORS = ["NONMINING_MARKET", "NONMARKET", "MINING", "AGRICULTURE", "DWELLING"]

# ---- VA-embodied bridge  B = V_hat (I-A)^-1 ---------------------------------
x = np.array([num(t2[i+1][COL_TOTUSE]) for i in range(115)])
va_row = next(i for i in range(len(t2)) if str(t2[i][0]).strip() == ROW_GVA_LABEL)
v = np.array([num(t2[va_row][c]) for c in range(1, 116)])
with np.errstate(divide="ignore", invalid="ignore"):
    v_ratio = np.where(x > 0, v / x, 0.0)
V_hat = np.diag(v_ratio)
L = np.array([[num(t7[i+1][c]) for c in range(1, 116)] for i in range(115)]) / 100.0
with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
    B = np.asarray(V_hat, np.float64) @ np.asarray(L, np.float64)
assert np.isfinite(B).all()

# ---- total import-content multiplier  m_coef' (I-A)^-1 ----------------------
Mimp_by_industry = np.array([sum(num(t3[i+1][c]) for i in range(115)) for c in range(1, 116)])
with np.errstate(divide="ignore", invalid="ignore"):
    m_coef = np.where(x > 0, Mimp_by_industry / x, 0.0)
with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
    bM = np.asarray(m_coef, np.float64) @ np.asarray(L, np.float64)
assert np.isfinite(bM).all()

# ---- final-demand vectors ---------------------------------------------------
def fd(col):
    return np.array([num(t2[i+1][col]) for i in range(115)])
def fd_imp(col):
    return np.array([num(t3[i+1][col]) for i in range(115)])

priv_gfcf       = fd(119)
priv_gfcf_imp   = fd_imp(119)
res_mask        = np.array([1.0 if codes[i] == RESIDENTIAL_CONSTRUCTION else 0.0 for i in range(115)])
housing_tot     = priv_gfcf * res_mask
housing_imp     = priv_gfcf_imp * res_mask
business_tot    = priv_gfcf * (1 - res_mask)
business_imp    = priv_gfcf_imp * (1 - res_mask)

CATS = [
    ("BUSINESS INVESTMENT (Priv GFCF ex-dwellings)", business_tot, business_imp),
    ("HOUSING INVESTMENT  (Priv GFCF dwellings=3001)", housing_tot, housing_imp),
    ("EXPORTS                          (col 123)",   fd(123), fd_imp(123)),
    ("GENERAL GOVT CONSUMPTION         (col 118)",   fd(118), fd_imp(118)),
]

def import_content(f_tot, f_imp_direct):
    f_dom_direct = f_tot - f_imp_direct
    tot = f_tot.sum()
    direct = f_imp_direct.sum()
    with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
        indirect = float(bM @ np.asarray(f_dom_direct, np.float64))
    return tot, direct/tot, (direct + indirect)/tot

def sector_split(f_tot):
    with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
        va = np.asarray(B @ np.asarray(f_tot, np.float64), np.float64)
    out = {s: float(va[idx[s]].sum()) for s in SECTORS}
    tot = sum(out.values())
    return {s: out[s]/tot for s in SECTORS}, tot

# ---- sanity-check the column identification ---------------------------------
print("="*78)
print("COLUMN IDENTIFICATION (additivity + magnitude + top product)")
print("="*78)
print("  117+...+123 =", round(sum(fd(c).sum() for c in range(117,124))),
      " vs col124 total final use =", round(fd(124).sum()))
for c,nm in [(117,"HFCE"),(118,"Govt FCE"),(119,"Private GFCF"),(120,"Pub-corp GFCF"),
             (121,"Gen-govt GFCF"),(122,"Inventories"),(123,"Exports")]:
    col=[(codes[i],num(t2[i+1][c])) for i in range(115)]; col.sort(key=lambda kv:-abs(kv[1]))
    top=col[0]
    print(f"  col{c} {nm:14s} total={fd(c).sum():12,.0f}  top={top[0]} {str(name[top[0]])[:32]}")

# ---- HFCE validation of the import-content method ---------------------------
h_tot,h_d,h_t = import_content(fd(117), fd_imp(117))
print(f"\nHFCE import-content validation: direct={h_d:.3f}  TOTAL={h_t:.3f}  (cf omega_pc=0.216)")

# ---- DELIVERABLE TABLE ------------------------------------------------------
print("\n" + "="*78)
print("DELIVERABLE: import content + domestic-VA sector shares (sum to 1)")
print("="*78)
hdr = f"{'category':46s} {'imp':>6s} | {'nm-mkt':>7s} {'nm-pub':>7s} {'mining':>7s} {'agric':>6s} {'dwell':>6s}"
print(hdr); print("-"*len(hdr))
for label, ftot, fimp in CATS:
    tot, d, t = import_content(ftot, fimp)
    sh, _ = sector_split(ftot)
    print(f"{label:46s} {t:6.3f} | {sh['NONMINING_MARKET']*100:6.2f}% {sh['NONMARKET']*100:6.2f}% "
          f"{sh['MINING']*100:6.2f}% {sh['AGRICULTURE']*100:5.2f}% {sh['DWELLING']*100:5.2f}%")
print("\n(import = TOTAL direct+indirect import content at basic prices;"
      " sector shares are of domestic VA embodied, normalised to 1)")
