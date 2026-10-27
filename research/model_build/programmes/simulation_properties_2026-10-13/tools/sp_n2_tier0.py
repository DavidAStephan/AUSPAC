#!/usr/bin/env python3
"""SP.N2 Tier 0 (R351, register 1.-1042): candidate HISTORIES for the 12 insulated belief states AU_BS_*.

Offline, MATLAB-free, edits nothing. Reads auspac/data/dbase_updated.mat (the live dbase after batch SP.D) and the
equations / parameter values of auspac/model/consumption_joint.mod (parsed, never re-typed).

C0   reproduce the CURRENT dbase AU_PV_YH / AU_PV_I / AU_PV_I_UIP histories from the zero AU_BS_* histories.
A    control: zero (ROW B2 / R31).
B    observable counterparts: AU_BS_X := dbase AU_X (the live gap the belief is ABOUT; the mapping the ROW B2 history
     probe itself used, auspac/probes/b2_history_probe.m:27-28); lags exact; AU_BS_G_GAP held at 0 (frozen_states_pin
     M5/CLOSED); res_bs_* = state - law(state) (the companion's innovations on data).
B8   B with the three sector-gap beliefs (QM, NMK, DW: N1's law histories) held at 0.
BG   B plus AU_BS_G_GAP := AU_G_GAP (sensitivity only: touches the M5/CLOSED freeze).
C    the companion law run from 0 on its realised inputs (AU_PI_M, AU_PIBAR, AU_DPCOM), zero innovations.
R31b R31 option (b): the law fed the partnered live residuals (res_bs_i_gap := res_AU_I_GAP, res_bs_s_gap := res_AU_S_GAP,
     B1b's two partners), every other innovation 0; res_AU_S_GAP is recursive in AU_PV_I_UIP, solved quarter by quarter.

Per variant: each state's sd and launch value, its residual (sd, launch), P1 (re-running the law with those residuals
reproduces the states to 1e-12), the three PV histories (sd, last-history value, forecast-Q1 value) and an open-loop
20-quarter forward difference against A (beliefs decay by the homogeneous companion; first-round 10-year gap = dPV_I,
consumption target = dPV_YH, real-exchange-rate first round = -au_s_uip*100*dPV_I_UIP accumulated at au_s_rho).
"""
import re, sys, json, pathlib
import numpy as np
import scipy.io as sio

ROOT = pathlib.Path(__file__).resolve().parents[5]
MOD = ROOT / 'auspac/model/consumption_joint.mod'
DB = ROOT / 'auspac/data/dbase_updated.mat'
OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence/sp_n2_t0'
OUT.mkdir(parents=True, exist_ok=True)
txt = MOD.read_text()

# ---------------------------------------------------------------- the dbase
d = sio.loadmat(DB)
names = [str(n[0][0]) for n in d['NAMES__']]
X = d['DATA__']
init = str(d['INIT__'][0])
nT = X.shape[0]
S = {n: X[:, i].astype(float) for i, n in enumerate(names)}
y0, q0 = int(init[:4]), int(init[5])
qlab = lambda t: f"{y0 + (q0 - 1 + t)//4}Q{(q0 - 1 + t) % 4 + 1}"

# ---------------------------------------------------------------- the model text
params = {m.group(1): float(m.group(2)) for m in re.finditer(r'(?m)^\s*([A-Za-z_]\w*)\s*=\s*([-+0-9.eE]+)\s*;', txt)}

def eqn(name):
    m = re.search(r"\[blockname='',name='" + name + r"'\]\s*\n\s*" + name + r"\s*=(.*?);", txt, re.S)
    assert m, f'equation {name} not found'
    return m.group(1).strip()

IDENT = re.compile(r'(?<![0-9.])\b([A-Za-z_]\w*)\b(\(-(\d+)\))?')

def compile_rhs(rhs):
    used = set()
    def rep(m):
        nm, lag = m.group(1), m.group(3)
        if nm in params and not lag:
            return repr(params[nm])
        used.add(nm)
        return f"L({nm!r},{int(lag)})" if lag else f"V({nm!r})"
    return IDENT.sub(rep, rhs), used

BS = ['AU_BS_YHAT_NM', 'AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP',
      'AU_BS_YHAT_DW_GAP', 'AU_BS_I_GAP', 'AU_BS_I_GAP_LAG', 'AU_BS_PI_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_US']
RES = {b: 'res_bs_' + b[6:].lower().replace('yhat_nm', 'yhat_nm') for b in BS}
RES.update({'AU_BS_QM_GAP': 'res_bs_qm_gap', 'AU_BS_PI_GAP': 'res_bs_pi_gap'})
LAW = {b: compile_rhs(eqn(b)) for b in BS}
for b in BS:
    assert RES[b] in LAW[b][1], f'{b}: residual {RES[b]} not in its law'
PV = {p: compile_rhs(eqn(p)) for p in ['AU_PV_YH', 'AU_PV_I', 'AU_PV_I_UIP']}
SGAP = compile_rhs(eqn('AU_S_GAP'))
IGAP = compile_rhs(eqn('AU_I_GAP'))

def ev(code, series, t):
    def V(n):
        return series[n][t]
    def L(n, k):
        return series[n][t - k] if t - k >= 0 else np.nan
    return eval(code, {'V': V, 'L': L, 'np': np})

def ev_series(code, series):
    return np.array([ev(code, series, t) for t in range(nT)])

def with_states(states, extra=None):
    s = dict(S)
    s.update(states)
    for b in BS:
        s.setdefault(RES[b], np.zeros(nT))
    if extra:
        s.update(extra)
    return s

def residuals_of(states):
    """res_bs_x(t) = state(t) - law(t) with the residual itself set to 0 (what calibrateresiduals solves)."""
    s = with_states(states, {RES[b]: np.zeros(nT) for b in BS})
    return {b: states[b] - ev_series(LAW[b][0], s) for b in BS}

def run_law(res, start=None):
    """Simulate the 12 laws forward from `start` (zeros) given residual paths; AU_BS_U_GAP is contemporaneous in
    QM/YHAT_NM/NMK and AU_BS_I_GAP contemporaneous in U, so the order below is the triangular one."""
    order = ['AU_BS_YHAT_US', 'AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_YHAT_NM', 'AU_BS_QM_GAP',
             'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP', 'AU_BS_U_GAP', 'AU_BS_PI_GAP', 'AU_BS_I_GAP', 'AU_BS_I_GAP_LAG']
    st = {b: np.full(nT, np.nan) for b in BS}
    s = with_states(st, {RES[b]: res[b] for b in BS})
    for b in BS:
        s[b] = st[b]
    t0 = 1   # the realised inputs (AU_PI_M, AU_DPCOM) start at index 1, so the laws start at index 2 from 0
    for b in BS:
        s[b][:t0 + 1] = 0.0 if start is None else start[b]
    for t in range(t0 + 1, nT):
        for b in order:
            v = ev(LAW[b][0], s, t)
            s[b][t] = v
    return {b: s[b] for b in BS}

def nz(x):
    y = np.array(x, float).copy(); y[~np.isfinite(y)] = 0.0; return y

def finite_stats(x, a=None):
    x = np.asarray(x, float); f = np.isfinite(x)
    if a is not None:
        f &= (np.arange(nT) >= a)
    return (float(np.std(x[f])) if f.any() else np.nan, float(np.mean(x[f])) if f.any() else np.nan)

LOG = []
P = lambda *a: (LOG.append(' '.join(str(x) for x in a)), print(*a))

# ---------------------------------------------------------------- C0
P(f'SP.N2 Tier 0 -- dbase {DB.relative_to(ROOT)} ({nT} obs {qlab(0)}..{qlab(nT-1)}), model {MOD.relative_to(ROOT)}')
zero = {b: np.zeros(nT) for b in BS}
for b in BS:
    assert np.all(S[b] == 0.0), f'{b} is not zero on the record dbase'
c0 = {}
for p, (code, used) in PV.items():
    h = ev_series(code, with_states(zero))
    rec = S[p]
    same_nan = np.array_equal(np.isfinite(h), np.isfinite(rec))
    f = np.isfinite(h) & np.isfinite(rec)
    dmax = float(np.max(np.abs(h[f] - rec[f])))
    c0[p] = (dmax, same_nan)
    P(f'C0 {p:12s} reproduced from the ZERO states: max|d| = {dmax:.3e} over {f.sum()} obs, NaN pattern equal: {same_nan}')
C0_PASS = all(v[0] < 1e-12 and v[1] for v in c0.values())
P('C0:', 'PASS' if C0_PASS else 'FAIL')

# launch = last quarter where every PV input and every counterpart is finite (auspac_baseline's rule is all model vars;
# the dbase's last row is 2026Q2 and every series used here is finite there)
LAST = nT - 1
for n in ['AU_YHAT_NM', 'AU_S_GAP', 'AU_I_GAP', 'AU_PI_GAP', 'AU_U_GAP', 'AU_YHAT_US', 'AU_QM_GAP', 'AU_YHAT_NMK_GAP',
          'AU_YHAT_DW_GAP', 'AU_G_GAP', 'AU_PI_M', 'AU_PIBAR', 'AU_DPCOM']:
    assert np.isfinite(S[n][LAST]), f'{n} not finite at {qlab(LAST)}'
P(f'launch quarter (last dbase row): {qlab(LAST)}; forecast Q1 = {qlab(LAST+1)} reads AU_BS_*({qlab(LAST)})')

# ---------------------------------------------------------------- variants
CP = {'AU_BS_YHAT_NM': 'AU_YHAT_NM', 'AU_BS_S_GAP': 'AU_S_GAP', 'AU_BS_QM_GAP': 'AU_QM_GAP',
      'AU_BS_YHAT_NMK_GAP': 'AU_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP': 'AU_YHAT_DW_GAP', 'AU_BS_I_GAP': 'AU_I_GAP',
      'AU_BS_PI_GAP': 'AU_PI_GAP', 'AU_BS_U_GAP': 'AU_U_GAP', 'AU_BS_YHAT_US': 'AU_YHAT_US'}

def observable(include_sector=True, include_g=False):
    st = {}
    for b in BS:
        if b in CP and (include_sector or b not in ('AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP')):
            st[b] = S[CP[b]].copy()
        else:
            st[b] = np.zeros(nT)
    if include_g:
        st['AU_BS_G_GAP'] = S['AU_G_GAP'].copy()
    # the two lag states are EXACT copies of the lagged level state
    st['AU_BS_S_GAP_LAG'] = np.r_[np.nan, st['AU_BS_S_GAP'][:-1]]
    st['AU_BS_I_GAP_LAG'] = np.r_[np.nan, st['AU_BS_I_GAP'][:-1]]
    return st

V = {}
V['A'] = zero
V['B'] = observable(True, False)
V['B8'] = observable(False, False)
V['BG'] = observable(True, True)
V['C'] = run_law({b: np.zeros(nT) for b in BS})

# R31(b): partnered live residuals. res_AU_I_GAP is explicit; res_AU_S_GAP needs AU_PV_I_UIP(t), which reads AU_BS_*(t-1).
res_i = np.array([S['AU_I_GAP'][t] - ev(IGAP[0], dict(S, res_AU_I_GAP=np.zeros(nT)), t) for t in range(nT)])
order = ['AU_BS_YHAT_US', 'AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_YHAT_NM', 'AU_BS_QM_GAP',
         'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP', 'AU_BS_U_GAP', 'AU_BS_PI_GAP', 'AU_BS_I_GAP', 'AU_BS_I_GAP_LAG']
st = {b: np.full(nT, np.nan) for b in BS}
rr = {b: np.zeros(nT) for b in BS}
s = with_states(st, {RES[b]: rr[b] for b in BS})
s['AU_PV_I_UIP'] = np.full(nT, np.nan); s['res_AU_S_GAP'] = np.zeros(nT)
res_s = np.full(nT, np.nan)
for b in BS:
    s[b][:2] = 0.0
for t in range(2, nT):
    s['AU_PV_I_UIP'][t] = ev(PV['AU_PV_I_UIP'][0], s, t)
    s['res_AU_S_GAP'][t] = 0.0
    rs = S['AU_S_GAP'][t] - ev(SGAP[0], s, t)
    res_s[t] = rs
    s['res_bs_i_gap'][t] = res_i[t] if np.isfinite(res_i[t]) else 0.0
    s['res_bs_s_gap'][t] = rs if np.isfinite(rs) else 0.0
    for b in order:
        s[b][t] = ev(LAW[b][0], s, t)
V['R31b'] = {b: s[b].copy() for b in BS}
P(f'R31b inputs: res_AU_I_GAP sd {np.nanstd(res_i):.4f} (launch {res_i[LAST]:+.4f}); res_AU_S_GAP sd {np.nanstd(res_s):.4f} (launch {res_s[LAST]:+.4f})')

# ---------------------------------------------------------------- per-variant report
A1995 = next(t for t in range(nT) if qlab(t) == '1995Q1')
summary = {}
for vn, st in V.items():
    P(f'\n=== variant {vn}')
    res = residuals_of(st)
    # P1: re-run the law from the variant's own first finite values with these residuals -> reproduces the states
    p1 = 0.0
    s2 = with_states(st, {RES[b]: res[b] for b in BS})
    for b in BS:
        h = ev_series(LAW[b][0], s2)
        f = np.isfinite(h) & np.isfinite(st[b])
        if f.any():
            p1 = max(p1, float(np.max(np.abs(h[f] - st[b][f]))))
    P(f'P1 law(state, res) - state: max|d| = {p1:.2e}')
    P(f'  {"state":20s} {"sd(1995+)":>10s} {"launch":>11s} | {"res sd(1995+)":>13s} {"res launch":>11s}')
    rows = {}
    for b in BS:
        sd, _ = finite_stats(st[b], A1995); rsd, _ = finite_stats(res[b], A1995)
        rows[b] = dict(sd=sd, launch=float(st[b][LAST]), res_sd=rsd, res_launch=float(res[b][LAST]))
        P(f'  {b:20s} {sd:10.5f} {st[b][LAST]:+11.5f} | {rsd:13.5f} {res[b][LAST]:+11.5f}')
    pv = {}
    sv = with_states(st)
    for p, (code, _) in PV.items():
        h = ev_series(code, sv)
        # forecast Q1: the equation at LAST+1 reads AU_BS_*(LAST); report only the belief part's change vs A
        sd, _ = finite_stats(h, A1995)
        pv[p] = dict(sd=sd, last=float(h[LAST]), series=h)
    summary[vn] = dict(states=rows, pv=pv, p1=p1, res=res)
    for p in PV:
        P(f'  {p:12s} sd(1995+) {pv[p]["sd"]:.5f}  value at {qlab(LAST)} {pv[p]["last"]:+.6f}')

# ---------------------------------------------------------------- forecast-Q1 belief contribution (h' * AU_BS(LAST))
def belief_part(p, bs_last):
    """The belief-state part of PV p at forecast Q1: evaluate the literal with every non-AU_BS input at 0."""
    code = PV[p][0]
    s = {n: np.zeros(2) for n in set(S) | set(PV[p][1])}
    base = ev(code, s, 1)          # the literal's constants (e.g. -au_iss_dom, -au_pi_ss legs) at zero beliefs
    for b in BS:
        s[b] = np.array([bs_last[b], np.nan])
    return ev(code, s, 1) - base

P('\n=== forecast Q1 (' + qlab(LAST+1) + '): belief part of each PV literal = h . AU_BS(' + qlab(LAST) + ')')
q1 = {}
for vn, st in V.items():
    bl = {b: float(st[b][LAST]) for b in BS}
    q1[vn] = {p: belief_part(p, bl) for p in PV}
    P(f'  {vn:5s} ' + '  '.join(f'{p} {q1[vn][p]:+.6f}' for p in PV))

# leg-by-leg for B at Q1
P('\n=== variant B, forecast Q1, leg by leg (h_k * AU_BS_k(launch), with the bridges)')
for p in PV:
    parts = []
    for b in BS:
        one = {bb: 0.0 for bb in BS}; one[b] = float(V['B'][b][LAST])
        c = belief_part(p, one)
        if abs(c) > 0:
            parts.append((abs(c), b, c))
    parts.sort(reverse=True)
    P(f'  {p}: ' + '; '.join(f'{b[6:]} {c:+.6f}' for _, b, c in parts))

# ---------------------------------------------------------------- open-loop forward difference vs A
H = 20
def forward_diff(st):
    """dz evolves by the HOMOGENEOUS companion (realised inputs identical across variants open-loop; residuals 0)."""
    s = {b: np.zeros(H + 2) for b in BS}
    for b in BS:
        s[b][0] = float(st[b][LAST]) - 0.0
    s0 = {n: np.zeros(H + 2) for n in set().union(*[LAW[b][1] for b in BS], *[PV[p][1] for p in PV])}
    s0.update(s)
    for t in range(1, H + 2):
        for b in order:
            s0[b][t] = ev(LAW[b][0], s0, t)
    out = {}
    for p in PV:
        pathp = []
        for t in range(1, H + 1):
            sp = {n: np.zeros(H + 2) for n in set(S) | set(PV[p][1])}
            base = ev(PV[p][0], sp, t)
            for b in BS:
                sp[b] = s0[b]
            pathp.append(ev(PV[p][0], sp, t) - base)
        out[p] = np.array(pathp)
    out['states'] = {b: s0[b][:H + 1] for b in BS}
    return out

rho_s, uip = params['au_s_rho'], params['au_s_uip']
P(f'\n=== open-loop forward difference vs A, Q1..Q{H} (au_s_uip {uip}, au_s_rho {rho_s}); AU_HH_TARGET loads AU_PV_YH at 1, AU_I10Y_GAP = AU_PV_I + ...')
fwd = {}
for vn in ['B', 'B8', 'BG', 'C', 'R31b']:
    f = forward_diff(V[vn]); fwd[vn] = f
    ds = np.zeros(H); prev = 0.0
    for h in range(H):
        prev = rho_s * prev - uip * 100 * f['AU_PV_I_UIP'][h]; ds[h] = prev
    f['dS_first_round'] = ds
    P(f'  {vn:5s} dPV_YH Q1 {f["AU_PV_YH"][0]:+.6f} Q4 {f["AU_PV_YH"][3]:+.6f} Q8 {f["AU_PV_YH"][7]:+.6f} | '
      f'dPV_I Q1 {f["AU_PV_I"][0]:+.5f} Q4 {f["AU_PV_I"][3]:+.5f} Q8 {f["AU_PV_I"][7]:+.5f} (%/q; x4 annual) | '
      f'dPV_I_UIP Q1 {f["AU_PV_I_UIP"][0]:+.5f} Q4 {f["AU_PV_I_UIP"][3]:+.5f} | dS first-round Q1 {ds[0]:+.4f} Q4 {ds[3]:+.4f} Q8 {ds[7]:+.4f} max|.| {np.max(np.abs(ds)):.4f} %')

# ---------------------------------------------------------------- history diagnostics: does the belief history explain the 10-year gap?
P('\n=== history diagnostic (1995Q1+): the 10-year residual AU_I10Y_GAP - AU_PV_I - AU_TP_GAP, and corr(AU_PV_I, AU_I10Y_GAP)')
for vn in V:
    h = summary[vn]['pv']['AU_PV_I']['series']
    r = S['AU_I10Y_GAP'] - h - S['AU_TP_GAP']
    f = np.isfinite(r) & (np.arange(nT) >= A1995)
    c = np.corrcoef(h[f], S['AU_I10Y_GAP'][f])[0, 1] if np.std(h[f]) > 0 else np.nan
    P(f'  {vn:5s} res_AU_I10Y sd {np.std(r[f]):.4f} mean {np.mean(r[f]):+.4f} launch {r[LAST]:+.4f} | corr {c:+.3f}')


# ---------------------------------------------------------------- extra diagnostics
P('\n=== counterpart persistence vs the companion own-lag (1995Q1+): lag-1 autocorrelation of the history, and res sd / state sd under B')
own = {'AU_BS_YHAT_NM': 0.6769, 'AU_BS_S_GAP': 0.775, 'AU_BS_QM_GAP': 0.6301, 'AU_BS_YHAT_NMK_GAP': 0.2134, 'AU_BS_YHAT_DW_GAP': 0.945,
       'AU_BS_I_GAP': 0.93, 'AU_BS_PI_GAP': 0.2578, 'AU_BS_U_GAP': 0.8261, 'AU_BS_YHAT_US': 0.8954}
for b, rho in own.items():
    x = V['B'][b]; f = np.isfinite(x) & (np.arange(nT) >= A1995)
    xx = x[f]; ac = np.corrcoef(xx[1:], xx[:-1])[0, 1]
    r = summary['B']['res'][b]; rsd = np.nanstd(r[f]); ssd = np.nanstd(xx)
    P(f'  {b:20s} AR1(data) {ac:+.3f}  companion own-lag {rho:.4f}  res/state sd {rsd/ssd:.3f}')

P('\n=== history diagnostic (1995Q1+): res_AU_S_GAP (data - the FX law with each variant\'s AU_PV_I_UIP)')
for vn in V:
    sv = with_states(V[vn]); sv['AU_PV_I_UIP'] = summary[vn]['pv']['AU_PV_I_UIP']['series']; sv['res_AU_S_GAP'] = np.zeros(nT)
    r = np.array([S['AU_S_GAP'][t] - ev(SGAP[0], sv, t) for t in range(nT)])
    f = np.isfinite(r) & (np.arange(nT) >= A1995)
    P(f'  {vn:5s} res_AU_S_GAP sd {np.std(r[f]):.4f} launch {r[LAST]:+.4f}')

P('\n=== the 10-year launch seam: AU_PV_I at forecast Q1 (realised legs at their launch values) vs the launch data AU_I10Y_GAP')
for vn in ['A', 'B', 'B8']:
    s1 = {n: np.r_[S[n][LAST], np.nan] if n in S else np.zeros(2) for n in set(PV['AU_PV_I'][1])}
    for b in BS:
        s1[b] = np.r_[V[vn][b][LAST], np.nan]
    q = ev(PV['AU_PV_I'][0], s1, 1)
    P(f'  {vn:5s} AU_PV_I(Q1) {q:+.5f}  AU_I10Y_GAP({qlab(LAST)}) data {S["AU_I10Y_GAP"][LAST]:+.5f}  seam (Q1 model - launch data, TP 0, res 0) {q - S["AU_I10Y_GAP"][LAST] - S["AU_TP_GAP"][LAST]:+.5f} %/q')

# ---------------------------------------------------------------- save
OUT.joinpath('sp_n2_tier0.txt').write_text('\n'.join(LOG) + '\n')
cols = ['quarter'] + [f'{vn}:{b}' for vn in V for b in BS] + [f'{vn}:{p}' for vn in V for p in PV] + \
       [f'{vn}:{RES[b]}' for vn in V for b in BS]
with OUT.joinpath('sp_n2_histories.csv').open('w') as fh:
    fh.write(','.join(cols) + '\n')
    for t in range(nT):
        row = [qlab(t)] + [f'{V[vn][b][t]:.12g}' for vn in V for b in BS] + \
              [f'{summary[vn]["pv"][p]["series"][t]:.12g}' for vn in V for p in PV] + \
              [f'{summary[vn]["res"][b][t]:.12g}' for vn in V for b in BS]
        fh.write(','.join(row) + '\n')
with OUT.joinpath('sp_n2_forward_open_loop.csv').open('w') as fh:
    keys = [(vn, k) for vn in fwd for k in ['AU_PV_YH', 'AU_PV_I', 'AU_PV_I_UIP', 'dS_first_round']]
    fh.write('h,' + ','.join(f'{vn}:{k}' for vn, k in keys) + '\n')
    for h in range(H):
        fh.write(f'{h+1},' + ','.join(f'{fwd[vn][k][h]:.10g}' for vn, k in keys) + '\n')
P(f'\nwritten: {OUT.relative_to(ROOT)}/sp_n2_tier0.txt, sp_n2_histories.csv, sp_n2_forward_open_loop.csv')
sys.exit(0 if C0_PASS else 1)
