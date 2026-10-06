"""D1 -- AUSPAC balance-of-payments / net-lending block vs the ABS 5302 data
already in the repo (abs_5302_bop_summary, abs_5302_iip_niip, abs_5302_foreign_debt_levels),
which had ZERO consuming scripts before this file.

Measures, in commensurate units, the four objects the model calibrates by assertion:
  nfa_gdp unit class, nfa_reval, theta_nfa, and the missing net-income term.
"""
import openpyxl, datetime, math
import numpy as np

ABS = 'data/abs_rba/'

def load(fn, sheet='Data1'):
    """One pass with values_only=True -- read_only ws.cell() is quadratic."""
    ws = openpyxl.load_workbook(ABS+fn, read_only=True, data_only=True)[sheet]
    ids, dates, rows = {}, [], []
    for i, row in enumerate(ws.iter_rows(values_only=True), start=1):
        if i == 10:
            ids = {v: c for c, v in enumerate(row, start=1) if v}
        elif i > 10 and isinstance(row[0], datetime.datetime):
            dates.append(row[0]); rows.append(list(row))
    return dates, rows, ids

def col(dates, rows, ids, sid):
    c = ids[sid]
    return {d: (r[c-1] if isinstance(r[c-1], (int,float)) else None) for d,r in zip(dates,rows)}

# ---- nominal GDP (SA real x SA IPD) ------------------------------------------
dv, rv, iv = load('abs_5206_vol.xlsx')
di, ri, ii = load('abs_5206_ipd.xlsx')
rgdp = col(dv, rv, iv, 'A2304402X')      # real GDP, SA, $m
ipd  = col(di, ri, ii, 'A2303730T')      # GDP IPD, SA, index
ngdp = {d: rgdp[d]*ipd[d]/100.0 for d in rgdp if d in ipd and rgdp[d] and ipd[d]}

# ---- BoP summary --------------------------------------------------------------
db, rb, ib = load('abs_5302_bop_summary.xlsx')
CA   = col(db, rb, ib, 'A3533808F')   # current account
GS   = col(db, rb, ib, 'A3533958L')   # goods & services balance
PRIM = col(db, rb, ib, 'A3533978W')   # primary income balance
SEC  = col(db, rb, ib, 'A3533782V')   # secondary income balance

# ---- NIIP ---------------------------------------------------------------------
dn, rn, inn = load('abs_5302_iip_niip.xlsx')
# ABS 5302 T2 publishes the NIIP net-LIABILITY-positive (Australia is a net debtor, so
# the published level is +$708bn in 2026Q1).  The model's nfa_gdp is ASSET-positive
# (tb_gap enters with a + sign).  Flip level AND every change component together.
flip = lambda d: {k: (-v if v is not None else None) for k, v in d.items()}
NIIP_end = flip(col(dn, rn, inn, 'A3484240C'))
NIIP_beg = flip(col(dn, rn, inn, 'A3484235K'))
d_trans  = flip(col(dn, rn, inn, 'A3484236L'))
d_price  = flip(col(dn, rn, inn, 'A3484237R'))
d_fx     = flip(col(dn, rn, inn, 'A3484238T'))
d_other  = flip(col(dn, rn, inn, 'A3484239V'))

# ---- net interest income on foreign debt --------------------------------------
dd, rd, idd = load('abs_5302_foreign_debt_levels.xlsx')
NII      = col(dd, rd, idd, 'A3483832R')   # net interest income on foreign debt
NFD      = col(dd, rd, idd, 'A3374925K')   # net foreign debt level

# ---- RBA TWI (monthly, spliced pre2009 + post2009 -> quarterly average) --------
# Column layout DIFFERS between the two files (DATA_DICTIONARY.md:169); assert the ID.
import xlrd
twi_m = {}
for fn, tc in [('rba_f11_pre2009.xls', 14), ('rba_f11_exchange.xls', 2)]:
    ws = xlrd.open_workbook(ABS+fn).sheet_by_index(0)
    assert ws.cell_value(10, tc) == 'FXRTWI', fn
    for r in range(11, ws.nrows):
        d, v = ws.cell_value(r, 0), ws.cell_value(r, tc)
        if not isinstance(d, float) or not isinstance(v, float): continue
        y, mo = xlrd.xldate_as_tuple(d, 0)[:2]
        twi_m[(y, mo)] = v          # post2009 file overwrites the overlap
# ABS labels a quarter by its LAST month (3/6/9/12), so the TWI must be labelled the
# same way -- ((mo-1)//3)*3+3, not +1.  Getting this wrong silently empties the join.
twi_q = {}
for (y, mo), v in twi_m.items():
    twi_q.setdefault(datetime.datetime(y, ((mo-1)//3)*3+3, 1), []).append(v)
twi = {q: sum(v)/len(v) for q, v in twi_q.items()}
assert len(twi) > 100, len(twi)

# ================================================================================
qs = sorted(d for d in NIIP_end if NIIP_end[d] is not None and d in ngdp)
print("ABS 5302 NIIP sample: %s .. %s  (%d quarters)" % (qs[0].date(), qs[-1].date(), len(qs)))

def ann(d, series):
    """4-quarter rolling sum ending at d."""
    out = 0.0
    for k in range(4):
        dd_ = datetime.datetime(d.year, d.month, 1)
        m = d.month - 3*k; y = d.year
        while m <= 0: m += 12; y -= 1
        v = series.get(datetime.datetime(y, m, 1))
        if v is None: return None
        out += v
    return out

print("\n=== 1. NIIP/GDP unit class ============================================")
print("%-9s %12s %12s %12s" % ("quarter","NIIP $m","/annualGDP%","/qtrlyGDP%"))
for d in [qs[0], qs[len(qs)//3], qs[2*len(qs)//3], qs[-9], qs[-1]]:
    a = ann(d, ngdp)
    if a is None: continue
    print("%-9s %12.0f %12.1f %12.1f" % (d.strftime('%YQ%m'), NIIP_end[d], 100*NIIP_end[d]/a, 100*NIIP_end[d]/ngdp[d]))

vals_a = [100*NIIP_end[d]/ann(d,ngdp) for d in qs if ann(d,ngdp)]
print("\nNIIP/ANNUAL GDP  : mean %7.2f%%  min %7.2f  max %7.2f  sd %6.2f" %
      (np.mean(vals_a), np.min(vals_a), np.max(vals_a), np.std(vals_a)))
print("NIIP/QUARTERLY GDP: mean %7.2f%% (exactly 4x)  " % (4*np.mean(vals_a)))

print("\n=== 2. Current-account decomposition (% of annual GDP) ================")
print("%-24s %8s %8s %8s" % ("", "mean", "min", "max"))
for nm, s in [("Current account", CA), ("  Goods & services", GS),
              ("  Primary income", PRIM), ("  Secondary income", SEC)]:
    v = [100*ann(d,s)/ann(d,ngdp) for d in qs if ann(d,s) is not None and ann(d,ngdp)]
    print("%-24s %8.2f %8.2f %8.2f" % (nm, np.mean(v), np.min(v), np.max(v)))

print("\n=== 3. nfa_reval: regress ABS FX-revaluation on the TWI change ========")
# ABS d_fx is $m; express as pp of GDP.  dln TWI: TWI UP = APPRECIATION,
# so the model's s_gap (up = depreciation) maps to -dln(TWI).
X, Ya, Yq = [], [], []
for d in qs:
    if d not in twi: continue
    pm = datetime.datetime(d.year if d.month>3 else d.year-1, d.month-3 if d.month>3 else 12, 1)
    if pm not in twi or d_fx[d] is None: continue
    a = ann(d, ngdp)
    if not a: continue
    dep_pct = -100.0*math.log(twi[d]/twi[pm])          # +ve = depreciation, %
    X.append(dep_pct); Ya.append(100*d_fx[d]/a); Yq.append(100*d_fx[d]/ngdp[d])
X = np.array(X)
for lab, Y in [("pp of ANNUAL GDP", np.array(Ya)), ("pp of QUARTERLY GDP", np.array(Yq))]:
    A = np.column_stack([np.ones_like(X), X])
    b, *_ = np.linalg.lstsq(A, Y, rcond=None)
    e = Y - A@b; n=len(Y)
    s2 = e@e/(n-2); se = math.sqrt(s2*np.linalg.inv(A.T@A)[1,1])
    r2 = 1 - e@e/((Y-Y.mean())@(Y-Y.mean()))
    print("  %-22s  nfa_reval = %6.3f  (se %.3f, t %5.2f)  R2 %.3f  n=%d"
          % (lab, b[1], se, b[1]/se, r2, n))

print("\n=== 4. theta_nfa: mean reversion of NIIP/GDP ==========================")
y = np.array([100*NIIP_end[d]/ann(d,ngdp) for d in qs if ann(d,ngdp)])
Y1, Y0 = y[1:], y[:-1]
A = np.column_stack([np.ones_like(Y0), Y0])
b, *_ = np.linalg.lstsq(A, Y1, rcond=None)
e = Y1 - A@b; n=len(Y1)
se = math.sqrt((e@e/(n-2))*np.linalg.inv(A.T@A)[1,1])
print("  AR(1) rho = %.4f (se %.4f)  =>  implied theta_nfa = %.4f  [model 0.05]"
      % (b[1], se, 1-b[1]))
print("  ADF-style t on (rho-1) = %.2f  (n=%d)" % ((b[1]-1)/se, n))

print("\n=== 5. the missing net-income term ===================================")
v_ii  = [100*ann(d,NII)/ann(d,ngdp)  for d in qs if ann(d,NII) is not None and ann(d,ngdp)]
v_pr  = [100*ann(d,PRIM)/ann(d,ngdp) for d in qs if ann(d,PRIM) is not None and ann(d,ngdp)]
v_gs  = [100*ann(d,GS)/ann(d,ngdp)   for d in qs if ann(d,GS) is not None and ann(d,ngdp)]
print("  net INTEREST income on foreign debt : mean %6.2f%% of annual GDP" % np.mean(v_ii))
print("  total PRIMARY income balance        : mean %6.2f%% of annual GDP" % np.mean(v_pr))
print("  => equity/dividend residual         : mean %6.2f%%" % (np.mean(v_pr)-np.mean(v_ii)))
print("  goods & services balance            : mean %6.2f%% of annual GDP" % np.mean(v_gs))
print("  |primary income| / |G&S|            : %.2fx" % (abs(np.mean(v_pr))/abs(np.mean(v_gs))))

print("\n=== 6. does the primary-income balance track the NIIP stock? =========")
# NIIP_beg is the START-of-period stock, so this is a stock(-1) -> income-flow relation.
pairs = [(100*NIIP_beg[d]/ann(d,ngdp), 100*ann(d,PRIM)/ann(d,ngdp))
         for d in qs if ann(d,PRIM) is not None and ann(d,ngdp) and NIIP_beg[d] is not None]
S = np.array([p[0] for p in pairs]); P = np.array([p[1] for p in pairs])
A = np.column_stack([np.ones_like(S), S])
b, *_ = np.linalg.lstsq(A, P, rcond=None)
e = P - A@b; n=len(P)
se = math.sqrt((e@e/(n-2))*np.linalg.inv(A.T@A)[1,1])
r2 = 1 - e@e/((P-P.mean())@(P-P.mean()))
print("  primary_income/Y = %.3f + %.4f * (NIIP/Y)   se %.4f  t %5.2f  R2 %.3f"
      % (b[0], b[1], se, b[1]/se, r2))
print("  => implied effective net return on the NIIP stock: %.2f%% per year" % (100*b[1]))

print("\n=== 7. nfa_reval ROBUSTNESS: timing, basket, and valuation concept =====")
# The revaluation of an END-of-quarter stock depends on the END-to-END FX change.
# Using quarter-AVERAGE TWI attenuates the coefficient (time aggregation).
twi_eoq, usd_eoq = {}, {}
for (y, mo), v in twi_m.items():
    if mo % 3 == 0: twi_eoq[datetime.datetime(y, mo, 1)] = v
usd_m = {}
for fn, uc in [('rba_f11_pre2009.xls', 2), ('rba_f11_exchange.xls', 1)]:
    ws = xlrd.open_workbook(ABS+fn).sheet_by_index(0)
    assert ws.cell_value(10, uc) == 'FXRUSD', (fn, ws.cell_value(10, uc))
    for r in range(11, ws.nrows):
        d, v = ws.cell_value(r, 0), ws.cell_value(r, uc)
        if not isinstance(d, float) or not isinstance(v, float): continue
        y, mo = xlrd.xldate_as_tuple(d, 0)[:2]
        if mo % 3 == 0: usd_eoq[datetime.datetime(y, mo, 1)] = v

def prevq(d):
    return datetime.datetime(d.year if d.month > 3 else d.year-1,
                             d.month-3 if d.month > 3 else 12, 1)

def reg(xs, ys, lab):
    X, Y = np.array(xs), np.array(ys)
    A = np.column_stack([np.ones_like(X), X])
    b, *_ = np.linalg.lstsq(A, Y, rcond=None)
    e = Y - A@b; n = len(Y)
    se = math.sqrt((e@e/(n-2))*np.linalg.inv(A.T@A)[1,1])
    r2 = 1 - e@e/((Y-Y.mean())@(Y-Y.mean()))
    print("  %-46s %6.3f  (se %.3f, t %5.2f)  R2 %.3f  n=%d"
          % (lab, b[1], se, b[1]/se, r2, n))
    return b[1]

for fxlab, fxs in [("TWI avg", twi), ("TWI end-of-qtr", twi_eoq), ("AUD/USD end-of-qtr", usd_eoq)]:
    for vlab, comp in [("fx only", lambda d: d_fx[d]),
                       ("fx+price", lambda d: (d_fx[d] or 0)+(d_price[d] or 0))]:
        xs, ys = [], []
        for d in qs:
            p = prevq(d)
            if d not in fxs or p not in fxs or d_fx[d] is None: continue
            a = ann(d, ngdp)
            if not a: continue
            xs.append(-100.0*math.log(fxs[d]/fxs[p]))     # +ve = depreciation, %
            ys.append(100*comp(d)/ngdp[d])                # pp of QUARTERLY GDP
        reg(xs, ys, "nfa_reval [qtrly-GDP class]  %-19s %-9s" % (fxlab, vlab))

print("\n=== 8. peer AU models structure: does income scale with the DEBT stock? ===")
NFD_lvl = {k: (-v if v is not None else None) for k, v in NFD.items()}   # asset-positive
NFE_beg = flip(col(dn, rn, inn, 'A3484241F'))    # net foreign EQUITY, start of period
xs, ys = [], []
for d in qs:
    a = ann(d, ngdp); s = ann(d, NII)
    if a and s is not None and NFD_lvl.get(d) is not None:
        xs.append(100*NFD_lvl[d]/a); ys.append(100*s/a)
r_debt = reg(xs, ys, "net INTEREST income/Y on net foreign DEBT/Y")
print("     => implied net interest rate on the debt stock: %5.2f%% per year" % (100*r_debt))

EQI = {d: ((PRIM[d] - NII[d]) if PRIM.get(d) is not None and NII.get(d) is not None else None) for d in PRIM}
xs, ys = [], []
for d in qs:
    a = ann(d, ngdp); s = ann(d, EQI)
    if a and s is not None and NFE_beg.get(d) is not None:
        xs.append(100*NFE_beg[d]/a); ys.append(100*s/a)
r_eq = reg(xs, ys, "EQUITY/other primary income/Y on net foreign EQUITY/Y")
print("     => implied net equity yield: %5.2f%% per year" % (100*r_eq))

print("\n=== 9. how much of the primary-income deficit could AUSPAC's mining leg carry? ===")
# inc_out_gap = phi_fo*w_qn_m*(pcom_level + 100*q_m_gap): a MINING-EQUITY dividend leg only.
print("  phi_fo*w_qn_m (foreign-owned mining VA share of GDP) = 0.70 * ~0.10 = ~0.070")
print("  equity/other primary income deficit to explain      = %6.2f%% of annual GDP" % (np.mean(v_pr)-np.mean(v_ii)))
print("  net INTEREST leg with NO model counterpart at all   = %6.2f%% of annual GDP" % np.mean(v_ii))

print("\n=== 10. income = STOCK x RATE (PEER-A D19 / PEER-B YDEZ / ECB-MC eq.64-65) ===")
# S8's perverse sign is the RATE TREND, not a stock elasticity: over 1988-2026 the debt
# stock GREW while yields FELL from ~13% to ~2%.  The reference models all write
# income = stock(-1) x rate, so test that product form.
import csv as _csv
i10 = {}
with open('data/manual_data_quarterly.csv', newline='') as f:
    for row in _csv.DictReader(f):
        y, mo = int(row['date'][:4]), int(row['date'][5:7])
        i10[datetime.datetime(y, mo+2, 1)] = float(row['au_10y'])   # Jan->Mar quarter label

qs10 = [d for d in qs if d in i10 and NFD_lvl.get(d) is not None
        and ann(d, NII) is not None and ann(d, ngdp)]
print("  sample with au_10y: %s .. %s (n=%d)" % (qs10[0].date(), qs10[-1].date(), len(qs10)))

# implied effective net rate paid on the net foreign debt stock
eff = [(d, 100*ann(d, NII)/NFD_lvl[d]) for d in qs10]     # both asset-positive => +ve rate
print("  implied effective net rate on net foreign debt: mean %5.2f%%  (10y bond mean %5.2f%%)"
      % (np.mean([e[1] for e in eff]), np.mean([i10[d] for d in qs10])))
r_beta = reg([i10[d] for d in qs10], [e[1] for e in eff],
             "eff. net debt rate on the 10y bond yield")

# the structural form the model would need:  NII/Y = beta * (i10/400*4) * (NFD/Y)
xs = [(i10[d]/100.0) * (100*NFD_lvl[d]/ann(d, ngdp)) for d in qs10]
ys = [100*ann(d, NII)/ann(d, ngdp) for d in qs10]
b_prod = reg(xs, ys, "NII/Y on (i10 x NFD/Y)  [pass-through beta]")
print("     => a $1 net foreign debt position pays %.2f x the 10y yield" % b_prod)

# and for equity
xs2, ys2 = [], []
for d in qs10:
    if NFE_beg.get(d) is None or ann(d, EQI) is None: continue
    xs2.append(100*NFE_beg[d]/ann(d, ngdp)); ys2.append(100*ann(d, EQI)/ann(d, ngdp))
b_eqy = reg(xs2, ys2, "equity income/Y on net foreign EQUITY/Y")
print("     => implied net equity yield %.2f%%/yr  (sign: -ve = perverse, as for debt)" % (100*b_eqy))

print("\n=== 11. WHAT WOULD AN r x NFA TERM DO TO THE nfa_gdp EIGENVALUE? =======")
print("  model recursion: nfa_gdp = (1 - theta_nfa)*nfa_gdp(-1) + flows")
print("  adding -r*nfa_gdp(-1) with r = i/400 per quarter (asset-positive stock EARNS r):")
for i_ann in [2.0, 4.0, 6.0]:
    r_q = i_ann/400.0
    print("    i=%4.1f%%/yr -> r_q=%.5f -> eigenvalue 1-0.05+%.5f = %.5f  (%s)"
          % (i_ann, r_q, r_q, 1-0.05+r_q, "stable" if 1-0.05+r_q < 1 else "UNSTABLE"))
print("  => theta_nfa=0.05 dominates r_q<=0.015, so an r x NFA term is BK-safe here;")
print("     but note theta_nfa itself has NO empirical support (S4: rho=1.008, ADF t=+0.52).")

print("\n=== 12. CALIBRATION CONSTANTS for the interest leg =====================")
# AUSPAC unit class: nfa_gdp is pp of QUARTERLY GDP (tb_gap = 100*share*log-gap of a
# QUARTERLY flow), and i_10y is %/QUARTER (i_ss=1.0491 => 4.2%/yr).  So the income flow
# in pp of quarterly GDP per quarter is  chi * (i_10y/100) * nfa_gdp.
nfd_a = [100*NFD_lvl[d]/ann(d,ngdp) for d in qs if NFD_lvl.get(d) is not None and ann(d,ngdp)]
nfe_a = [100*NFE_beg[d]/ann(d,ngdp) for d in qs if NFE_beg.get(d) is not None and ann(d,ngdp)]
print("  net foreign DEBT   / annual GDP : mean %7.2f%%   => quarterly-GDP class %8.2f" % (np.mean(nfd_a), 4*np.mean(nfd_a)))
print("  net foreign EQUITY / annual GDP : mean %7.2f%%   => quarterly-GDP class %8.2f" % (np.mean(nfe_a), 4*np.mean(nfe_a)))
print("  total NIIP         / annual GDP : mean %7.2f%%   => quarterly-GDP class %8.2f" % (np.mean(vals_a), 4*np.mean(vals_a)))
# last 10 years, the relevant regime for a forward-looking calibration
recent = [d for d in qs[-40:]]
print("  net foreign DEBT / annual GDP, last 40q: mean %7.2f%%  => qtrly class %8.2f"
      % (np.mean([100*NFD_lvl[d]/ann(d,ngdp) for d in recent if NFD_lvl.get(d) is not None and ann(d,ngdp)]),
         4*np.mean([100*NFD_lvl[d]/ann(d,ngdp) for d in recent if NFD_lvl.get(d) is not None and ann(d,ngdp)])))

print("\n=== 13. ROBUSTNESS of the 0.50 pass-through ===========================")
def reg_hac(xs, ys, lab, L=8):
    X, Y = np.array(xs), np.array(ys)
    A = np.column_stack([np.ones_like(X), X])
    b, *_ = np.linalg.lstsq(A, Y, rcond=None)
    e = Y - A@b; n = len(Y); XtXi = np.linalg.inv(A.T@A)
    S = (A*e[:,None]).T @ (A*e[:,None])
    for l in range(1, L+1):
        w = 1 - l/(L+1)
        G = (A[l:]*e[l:,None]).T @ (A[:-l]*e[:-l,None])
        S += w*(G+G.T)
    V = XtXi @ S @ XtXi
    print("  %-42s %6.3f  (HAC se %.3f, t %5.2f)  n=%d" % (lab, b[1], math.sqrt(V[1,1]), b[1]/math.sqrt(V[1,1]), n))
    return b[1]

def build(sub):
    xs = [(i10[d]/100.0)*(100*NFD_lvl[d]/ann(d,ngdp)) for d in sub]
    ys = [100*ann(d,NII)/ann(d,ngdp) for d in sub]
    return xs, ys
reg_hac(*build(qs10), "full sample 1993Q1-2026Q1")
half = len(qs10)//2
reg_hac(*build(qs10[:half]), "first half")
reg_hac(*build(qs10[half:]), "second half")
reg_hac(*build([d for d in qs10 if not (datetime.datetime(2020,3,1) <= d <= datetime.datetime(2021,12,1))]), "ex-COVID 2020Q1-2021Q4")
