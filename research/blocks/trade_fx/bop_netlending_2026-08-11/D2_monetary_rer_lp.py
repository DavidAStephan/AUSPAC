"""D2 -- the comparator M7 has never had: the MONETARY -> RER response profile in AU data.

Every M7 comparator built so far (m7_rer_horizon_lp.m, m7_model_vs_data.m) measures the
COMMODITY -> RER elasticity. The quantity that now binds is different and unmeasured: the
MONETARY FX PHASE BALANCE -- the model's |Q20 depreciation hump| / |Q7 appreciation trough|,
pinned in check_bk_var.m at 0.999298 and in check_bk.m per regime.

This builds its data-side counterpart.

Identification: recursive SOE VAR, foreign block ordered first and treated as exogenous to AU,
policy rate ordered after output and prices, exchange rate LAST so a policy shock moves it
within the quarter. Shock = the cash-rate equation residual. Response measured by local
projection on the log TWI LEVEL -- NOT an HP gap: register 5.33 established that an HP1600
numerator shrinks the measured response over exactly the medium-horizon window under test.

LP form follows the repo idiom (m7_rer_horizon_lp.m):
    y_{t+h} = a + b_h*u_t + c1*u_{t-1} + c2*u_{t-2} + d*y_{t-1} + e ,  HAC-NW L = h+4

Writes D2_monetary_rer_lp_out.txt. Reads nothing the model writes; no .mod edit.
"""
import csv, datetime, math, warnings
warnings.filterwarnings("ignore", category=RuntimeWarning)  # spurious Accelerate BLAS FP flags; lstsq verified against normal equations to 8.7e-14
import numpy as np
import xlrd, openpyxl

ROOT = '/Users/davidstephan/Documents/AUSPAC/'
ABS = ROOT + 'data/abs_rba/'
H_MAX = 28
NLAG = 2

# ---------------------------------------------------------------- data
def quarters(y, m):
    return datetime.datetime(y, ((m - 1) // 3) * 3 + 3, 1)      # label by LAST month, as ABS does

# manual panel (1993Q1-2026Q1)
man = {}
with open(ROOT + 'data/manual_data_quarterly.csv', newline='') as f:
    for r in csv.DictReader(f):
        y, m = int(r['date'][:4]), int(r['date'][5:7])
        man[quarters(y, m)] = {k: (float(v) if v not in ('', None) else None)
                               for k, v in r.items() if k != 'date'}

# RBA F11 TWI, monthly -> quarterly average (column layout differs between the two files)
twi_m = {}
for fn, tc in [('rba_f11_pre2009.xls', 14), ('rba_f11_exchange.xls', 2)]:
    ws = xlrd.open_workbook(ABS + fn).sheet_by_index(0)
    assert ws.cell_value(10, tc) == 'FXRTWI', fn
    for r in range(11, ws.nrows):
        d, v = ws.cell_value(r, 0), ws.cell_value(r, tc)
        if not isinstance(d, float) or not isinstance(v, float):
            continue
        yy, mm = xlrd.xldate_as_tuple(d, 0)[:2]
        twi_m[(yy, mm)] = v
tq = {}
for (yy, mm), v in twi_m.items():
    tq.setdefault(quarters(yy, mm), []).append(v)
twi = {q: sum(v) / len(v) for q, v in tq.items()}

# RBA i02 commodity prices in US$ (AU-exogenous world price -- the same choice
# estimate_rer_commodity.m makes, so the FX is not embedded in the regressor)
wb = openpyxl.load_workbook(ABS + 'rba_i02_commodity.xlsx', read_only=True, data_only=True)
ws = wb['Data']
pcom_m = {}
hdr, col = None, None
for i, row in enumerate(ws.iter_rows(values_only=True), start=1):
    if col is None:
        if row and 'GRCPAIUSD' in [str(x) for x in row]:
            col = [str(x) for x in row].index('GRCPAIUSD')
        continue
    if isinstance(row[0], datetime.datetime) and isinstance(row[col], (int, float)):
        pcom_m.setdefault(quarters(row[0].year, row[0].month), []).append(row[col])
pcom = {q: sum(v) / len(v) for q, v in pcom_m.items()}

qs = sorted(q for q in man if q in twi and q in pcom)
print("sample: %s .. %s  (n=%d)" % (qs[0].date(), qs[-1].date(), len(qs)))

g = lambda k: np.array([man[q][k] for q in qs], dtype=float)
lnY   = np.log(g('au_gdp_cvm'))
lnP   = np.log(g('au_cpi'))
cash  = g('au_cash_rate')                       # % per annum
lnTWI = np.log(np.array([twi[q] for q in qs]))
lnPC  = np.log(np.array([pcom[q] for q in qs]))
usy   = g('us_ygap')
uspi  = g('us_pi')

d = lambda x: np.concatenate([[np.nan], 100 * np.diff(x)])
dlnY, dlnP, dlnPC, dlnTWI = d(lnY), d(lnP), d(lnPC), d(lnTWI)

# ---------------------------------------------------------------- VAR -> policy shock
# Ordering: [us_ygap, us_pi, dln_pcom]  ->  dlnY, dlnP  ->  cash  ->  dlnTWI.
# The cash-rate equation therefore conditions on contemporaneous foreign block, output and
# prices, and on NLAG lags of everything; its residual is the policy shock.
VARS = [usy, uspi, dlnPC, dlnY, dlnP, cash, dlnTWI]
NAMES = ['us_ygap', 'us_pi', 'dln_pcom', 'dlnY', 'dlnP', 'cash', 'dlnTWI']
I_CASH = NAMES.index('cash')

n = len(qs)
rows, tidx = [], []
for t in range(NLAG, n):
    row = [1.0]
    for L in range(1, NLAG + 1):
        row += [v[t - L] for v in VARS]
    row += [VARS[j][t] for j in range(I_CASH)]      # contemporaneous, ordered BEFORE cash
    if not np.isfinite(row).all() or not np.isfinite(VARS[I_CASH][t]):
        continue
    rows.append(row); tidx.append(t)
X = np.array(rows); y = np.array([VARS[I_CASH][t] for t in tidx])
beta, *_ = np.linalg.lstsq(X, y, rcond=None)
resid = y - X @ beta

shock = np.full(n, np.nan)
for k, t in enumerate(tidx):
    shock[t] = resid[k]
print("policy shock: n=%d  sd=%.4f pp  (cash-rate equation R2=%.3f)"
      % (len(resid), resid.std(ddof=1),
         1 - resid @ resid / ((y - y.mean()) @ (y - y.mean()))))

# ---------------------------------------------------------------- local projections
def hac_lp(yv, u, h, L, dctl=None):
    """Jorda CUMULATIVE form: (y_{t+h} - y_{t-1}) = a + b*u_t + c1*u_{t-1} + c2*u_{t-2}
    + controls in DIFFERENCES + e.  Regressing the I(1) LEVEL instead makes the LP variance
    grow with h and was what made the first pass uninformative."""
    R, Y = [], []
    for t in range(3, len(yv) - h):
        r = [1.0, u[t], u[t - 1], u[t - 2], yv[t - 1] - yv[t - 2], yv[t - 2] - yv[t - 3]]
        if dctl is not None:
            r += [dctl[j][t - 1] for j in range(len(dctl))]
        if np.isfinite(r).all() and np.isfinite(yv[t + h]) and np.isfinite(yv[t - 1]):
            R.append(r); Y.append(yv[t + h] - yv[t - 1])
    A, Yv = np.array(R), np.array(Y)
    b, *_ = np.linalg.lstsq(A, Yv, rcond=None)
    e = Yv - A @ b
    XtXi = np.linalg.inv(A.T @ A)
    S = (A * e[:, None]).T @ (A * e[:, None])
    for l in range(1, L + 1):
        w = 1 - l / (L + 1)
        G = (A[l:] * e[l:, None]).T @ (A[:-l] * e[:-l, None])
        S += w * (G + G.T)
    V = XtXi @ S @ XtXi
    return b[1], math.sqrt(V[1, 1]), len(Yv)

def profile(mask, label, lhs, lhs_name):
    """Cumulative log-TWI response, in per cent, to a +100bp policy shock."""
    u = np.where(mask, shock, np.nan)
    out = []
    for h in range(H_MAX + 1):
        b, se, nn = hac_lp(lhs, u, h, h + 4, dctl=[dlnY, dlnP, dlnPC])
        out.append((h, b, se, nn))
    return out

# LHS = log TWI level in per cent, SIGN-FLIPPED to the model's convention:
# model s_gap UP = DEPRECIATION, while TWI up = appreciation.
s_data = -100.0 * lnTWI

SUBS = [("full 1993Q1-2026Q1", np.ones(n, bool)),
        ("ex-COVID (2020Q1-2021Q4 shocks dropped)",
         ~np.array([datetime.datetime(2020, 3, 1) <= q <= datetime.datetime(2021, 12, 1) for q in qs])),
        ("pre-GFC 1993-2007", np.array([q <= datetime.datetime(2007, 12, 1) for q in qs]))]

L = []
L.append("===== D2: MONETARY -> RER PHASE PROFILE, AU DATA =====")
L.append("the comparator M7 has never had: every prior M7 comparator measures COMMODITY->RER")
L.append("shock = recursive SOE VAR cash-rate residual; ordering %s" % " < ".join(NAMES))
L.append("LHS = -100*ln(TWI)  (model convention: s_gap UP = DEPRECIATION), LEVEL not HP gap")
L.append("LP: y_{t+h} = a + b*u_t + c1*u_{t-1} + c2*u_{t-2} + d*y_{t-1} + e ; HAC-NW L=h+4")
L.append("responses normalised to a +100bp (annualised) cash-rate shock")
L.append("")

for label, mask in SUBS:
    prof = profile(mask, label, s_data, 's')
    scale = 1.0 / 1.0     # shock already in pp of the annualised cash rate
    bs = np.array([p[1] for p in prof]) * scale
    ses = np.array([p[2] for p in prof]) * scale
    # trough = most NEGATIVE s (max appreciation); hump = most POSITIVE s after the trough
    tq_ = int(np.argmin(bs)); trough = bs[tq_]
    after = bs[tq_:]
    hq_ = tq_ + int(np.argmax(after)); hump = bs[hq_]
    ratio = max(hump, 0) / max(abs(trough), 1e-12)
    L.append("--- %s  (n at h=0: %d) ---" % (label, prof[0][3]))
    L.append("  h :  b(%%)   se     t")
    for h, b, se, nn in prof:
        if h % 2 == 0 or h in (7, 20):
            L.append("  %2d : %+7.3f %6.3f %+6.2f%s" % (h, b * scale, se * scale,
                     (b * scale) / (se * scale) if se > 0 else 0,
                     "   <- trough" if h == tq_ else ("   <- hump" if h == hq_ else "")))
    L.append("  TROUGH (max appreciation) %+.3f%% @h%d   se %.3f  t %+.2f"
             % (trough, tq_, ses[tq_], trough / ses[tq_]))
    L.append("  HUMP   (max later deprec) %+.3f%% @h%d   se %.3f  t %+.2f"
             % (hump, hq_, ses[hq_], hump / ses[hq_]))
    L.append("  >>> PHASE RATIO |hump|/|trough| = %.3f" % ratio)
    # is the hump distinguishable from zero, and from the model's ~1.0?
    for nm, rr in [("R0 0.999", 0.999), ("HYBRID 0.612", 0.612),
                   ("FIX-A 0.443", 0.443), ("full-MCE 0.137", 0.137)]:
        implied = rr * abs(trough)
        L.append("    vs model %-14s implied hump %+7.3f  =>  t = %+5.2f  %s"
                 % (nm, implied, (implied - hump) / ses[hq_],
                    "REJECTED" if abs((implied - hump) / ses[hq_]) > 1.96 else "not rejected"))
    L.append("    POWER: 1.96*se(hump)/|trough| = %.3f  <- the SMALLEST ratio difference this"
             % (1.96 * ses[hq_] / max(abs(trough), 1e-12)))
    L.append("           sample can resolve. If that exceeds the model spread, the test is mute.")
    L.append("")

txt = "\n".join(L)
open(ROOT + 'research/blocks/trade_fx/bop_netlending_2026-08-11/D2_monetary_rer_lp_out.txt', 'w').write(txt + "\n")
print(txt)

# =====================================================================================
# THE SCALE-FREE TEST.
# A LEVEL comparison is invalid here and repeating it would repeat the 5.33 error: the
# data's impact response (~-4.8% per 100bp) is an order of magnitude larger than the
# model's (-0.56%), as VAR-identified FX responses always are. The RATIO test above has no
# power (it cannot resolve differences below ~1.6 when the whole model spread is 0.86).
# What IS both scale-free and discriminating is the SIGN of the response at the horizon
# where the model puts its depreciation hump: the model says s_gap > 0 (AUD BELOW baseline)
# at Q20; the data say the AUD is still ABOVE baseline there. Sign needs no normalisation.
# =====================================================================================
L2 = ["", "="*78,
      "SIGN TEST AT THE HUMP HORIZON (scale-free; no magnitude matching)",
      "model REGIME=0 puts s_gap = +0.5605% (DEPRECIATION) at Q20.",
      "H0: the data response at h in 18..22 is >= 0 (depreciated). s_data = -100*ln(TWI).",
      "="*78]

def orderings():
    """Robustness over identification, not just sample."""
    base = ['us_ygap','us_pi','dln_pcom','dlnY','dlnP','cash','dlnTWI']
    yield ('baseline (cash after y,p; FX last)', base, 2)
    yield ('cash BEFORE y,p (tighter timing)', ['us_ygap','us_pi','dln_pcom','cash','dlnY','dlnP','dlnTWI'], 2)
    yield ('4 lags', base, 4)
    yield ('no foreign block', ['dlnY','dlnP','cash','dlnTWI'], 2)

SERIES = {'us_ygap':usy,'us_pi':uspi,'dln_pcom':dlnPC,'dlnY':dlnY,'dlnP':dlnP,'cash':cash,'dlnTWI':dlnTWI}

for oname, names, nlag in orderings():
    V = [SERIES[k] for k in names]; ic = names.index('cash')
    rr, ti = [], []
    for t in range(nlag, n):
        row = [1.0]
        for Lg in range(1, nlag+1):
            row += [v[t-Lg] for v in V]
        row += [V[j][t] for j in range(ic)]
        if np.isfinite(row).all() and np.isfinite(V[ic][t]):
            rr.append(row); ti.append(t)
    Xo = np.array(rr); yo = np.array([V[ic][t] for t in ti])
    bo, *_ = np.linalg.lstsq(Xo, yo, rcond=None)
    ro = yo - Xo @ bo
    sh = np.full(n, np.nan)
    for k, t in enumerate(ti): sh[t] = ro[k]
    globals()['shock'] = sh
    seg = []
    for h in range(18, 23):
        b, se, _ = hac_lp(s_data, sh, h, h+4, dctl=[dlnY, dlnP, dlnPC])
        seg.append((h, b, se))
    worst = max(seg, key=lambda z: z[1]/z[2])       # least-negative t = weakest evidence
    L2.append("  %-36s h18..h22 t: %s" % (oname, " ".join("%+.2f" % (b/se) for _, b, se in seg)))
    L2.append("      %-32s weakest h%d: b=%+.3f%% se %.3f  t=%+.2f  %s"
              % ("", worst[0], worst[1], worst[2], worst[1]/worst[2],
                 "AUD still ABOVE baseline (model sign REJECTED)" if worst[1]/worst[2] < -1.96
                 else "not significant"))

txt2 = "\n".join(L2)
open(ROOT + 'research/blocks/trade_fx/bop_netlending_2026-08-11/D2_monetary_rer_lp_out.txt', 'a').write(txt2 + "\n")
print(txt2)
