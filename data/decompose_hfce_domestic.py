#!/usr/bin/env python3
"""
Decompose the DOMESTIC content of household final consumption (HFCE) into the
5 AUSPAC model sectors, for (a) total HFCE and (b) CORE HFCE (ex food/energy/rent).

Two complementary bases are reported:
  BASIS-A  VALUE-ADDED-EMBODIED:  induced domestic VA by producing sector
           = rowblock-sum of  B @ f_HFCE ,  B = V_hat (I-A)^{-1}  (Table 2 + Table 7).
           This is the theoretically correct basis for a DOMESTIC VA DEFLATOR:
           it attributes each $ of HFCE to the sector that actually PRODUCES the
           embodied value added, net of import leakage, with margins/intermediates
           routed to their true producing sector.
  BASIS-B  DIRECT DOMESTIC USE:  product-level (Table2 HFCE - Table3 imported HFCE),
           mapped to the sector of the FINAL PRODUCT. Reported as a cross-check.

Reuses the exact column map + matrix construction from build_io_bridge.py.
"""
import os, numpy as np, openpyxl

HERE = os.path.dirname(os.path.abspath(__file__))
XLSX = os.path.join(HERE, "io_tables_australia.xlsx")

COL_C, COL_INTERMED, COL_TOTUSE = 117, 116, 125
ROW_GVA_LABEL = "V1"

# ---- 5-sector code groupings ------------------------------------------------
MINING      = [601, 701, 801, 802, 901, 1001]
AGRICULTURE = [101, 102, 103, 201, 301, 401, 501]
# Ownership of dwellings = imputed rent (6700) + actual rent for housing (6701).
# 6702 = non-residential property operators & real estate svcs -> NON-MINING MARKET.
DWELLING    = [6700, 6701]
# Non-market public services: ANZSIC O (public admin/defence/order), P (education),
# Q (health/residential care/social assistance).
NONMARKET   = [7501, 7601, 7701,        # public admin, defence, public order
               8010, 8110, 8210,        # primary/sec, tertiary, arts/adult education
               8401, 8601]              # health care, residential care/social assist
# NON-MINING MARKET = residual.

# ---- food / energy / rent product groups (for CORE = ex food/energy/rent) ---
# FOOD = agricultural produce consumed + food & beverage manufacturing products.
FOOD = [101, 102, 103, 201, 301, 401, 501,            # ag/forestry/fishing produce
        1101, 1102, 1103, 1104, 1105, 1106, 1107, 1108, 1109,  # food mfg 11xx
        1201, 1202, 1205]                              # soft drinks, beer, wine/spirits/tobacco
# ENERGY = electricity, gas, petroleum/coal fuel products.
ENERGY = [2601, 2605, 2701,   # electricity gen, elec T&D, gas supply
          1701]               # petroleum & coal product manufacturing (motor fuel etc.)
# RENT = ownership of dwellings.
RENT = [6700, 6701]

def num(v):
    return float(v) if isinstance(v, (int, float)) else 0.0

# ----------------------------------------------------------------------------
wb = openpyxl.load_workbook(XLSX, read_only=True, data_only=True)
codes = [int(r[0]) for r in wb["code"].iter_rows(values_only=True) if r[0] is not None]
assert len(codes) == 115
t2 = list(wb["Table 2"].iter_rows(values_only=True))
t3 = list(wb["Table 3"].iter_rows(values_only=True))
t7 = list(wb["Table 7"].iter_rows(values_only=True))

# product axis 0..114 ; product row in t2/t3 = index+1 ; t7 same offset
def code_idx(clist):
    return [codes.index(c) for c in clist]

idx = {
    "MINING": code_idx(MINING),
    "AGRICULTURE": code_idx(AGRICULTURE),
    "DWELLING": code_idx(DWELLING),
    "NONMARKET": code_idx(NONMARKET),
}
assigned = set(sum(idx.values(), []))
idx["NONMINING_MARKET"] = [i for i in range(115) if i not in assigned]
SECTORS = ["MINING", "AGRICULTURE", "DWELLING", "NONMARKET", "NONMINING_MARKET"]

# ---- build the VA-content bridge B = V_hat (I-A)^{-1} -----------------------
x = np.array([num(t2[i+1][COL_TOTUSE]) for i in range(115)])
va_row = next(i for i in range(len(t2)) if str(t2[i][0]).strip() == ROW_GVA_LABEL)
v = np.array([num(t2[va_row][c]) for c in range(1, 116)])
with np.errstate(divide="ignore", invalid="ignore"):
    v_ratio = np.where(x > 0, v / x, 0.0)
V_hat = np.diag(v_ratio)
L = np.array([[num(t7[i+1][c]) for c in range(1, 116)] for i in range(115)]) / 100.0
# errstate guard: numpy-2.0 emits spurious matmul warnings on openpyxl read-only
# float arrays (same artifact as build_io_bridge.py); result verified finite below.
with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
    B = np.asarray(V_hat, dtype=np.float64) @ np.asarray(L, dtype=np.float64)
assert np.isfinite(B).all(), "bridge matrix B has non-finite entries"

# ---- HFCE final-demand vectors ---------------------------------------------
f_tot = np.array([num(t2[i+1][COL_C]) for i in range(115)])          # total HFCE by product
f_imp = np.array([num(t3[i+1][COL_C]) for i in range(115)])          # imported HFCE by product
f_dom_direct = f_tot - f_imp                                         # direct domestic HFCE

def core_mask(prodlist_excl):
    excl = set(code_idx(prodlist_excl))
    return np.array([0.0 if i in excl else 1.0 for i in range(115)])

mask_core = core_mask(FOOD + ENERGY + RENT)
f_tot_core = f_tot * mask_core

def sector_split(va_vector):
    with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
        va_vector = np.asarray(va_vector, dtype=np.float64)
    assert np.isfinite(va_vector).all()
    out = {s: float(va_vector[idx[s]].sum()) for s in SECTORS}
    tot = sum(out.values())
    return out, tot

def report(title, va_vector):
    out, tot = sector_split(va_vector)
    print(f"\n=== {title} ===  (total = {tot:,.0f})")
    for s in SECTORS:
        print(f"   {s:18s} {out[s]:14,.0f}   {out[s]/tot*100:7.3f}%")
    return out, tot

print("="*72)
print("CODE -> SECTOR ASSIGNMENTS")
print("="*72)
name = {int(r[0]): r[1] for r in wb["code"].iter_rows(values_only=True) if r[0] is not None}
for s in SECTORS:
    cs = [codes[i] for i in idx[s]]
    print(f"\n{s} ({len(cs)} codes):")
    if s == "NONMINING_MARKET":
        print(f"   [residual of 115; e.g. {cs[:6]} ... {cs[-4:]}]")
    else:
        for c in cs:
            print(f"   {c:5d}  {name[c]}")
print("\nFOOD product codes:", FOOD)
print("ENERGY product codes:", ENERGY)
print("RENT product codes:", RENT)

print("\n" + "="*72)
print("BASIS-A  VALUE-ADDED-EMBODIED  (B @ f_HFCE) -- the deflator-relevant basis")
print("="*72)
with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
    va_tot, va_core = B @ f_tot, B @ f_tot_core
a_tot, a_tot_sum = report("(a) TOTAL HFCE  domestic VA by sector", va_tot)
a_core, a_core_sum = report("(b) CORE HFCE (ex food/energy/rent)  domestic VA by sector", va_core)

print("\n" + "="*72)
print("BASIS-B  DIRECT DOMESTIC USE  (Table2 HFCE - Table3 imported HFCE), by final product")
print("="*72)
b_tot, b_tot_sum = report("(a) TOTAL HFCE  direct-domestic by final-product sector", f_dom_direct)
b_core, b_core_sum = report("(b) CORE HFCE  direct-domestic by final-product sector",
                            f_dom_direct * mask_core)

# leakage check
print("\nLeakage / coverage checks:")
print(f"   Total HFCE (purchasers, product sum)        = {f_tot.sum():,.0f}")
print(f"   Imported HFCE (Table 3)                      = {f_imp.sum():,.0f}  "
      f"({f_imp.sum()/f_tot.sum()*100:.2f}% import content, direct)")
print(f"   Direct domestic HFCE                         = {f_dom_direct.sum():,.0f}")
print(f"   VA-embodied domestic content (B@f_tot)       = {a_tot_sum:,.0f}  "
      f"({a_tot_sum/f_tot.sum()*100:.2f}% of HFCE is domestic VA; rest=import+tax leakage)")

print("\n" + "="*72)
print("(c) KEY NUMBER: CORE split  NON-MINING-MARKET vs NON-MARKET-PUBLIC")
print("    (normalised to sum to 1, dropping tiny ag/mining/dwelling residual)")
print("="*72)
for basis, d in [("VA-embodied (BASIS-A)", a_core), ("direct-domestic (BASIS-B)", b_core)]:
    nm = d["NONMINING_MARKET"]; pub = d["NONMARKET"]
    s = nm + pub
    print(f"\n  {basis}:")
    print(f"     NON-MINING-MARKET = {nm/s*100:6.3f}%")
    print(f"     NON-MARKET-PUBLIC = {pub/s*100:6.3f}%")
    print(f"     (residual ag+mining+dwelling dropped = "
          f"{(sum(d.values())-s)/sum(d.values())*100:.3f}% of core)")
