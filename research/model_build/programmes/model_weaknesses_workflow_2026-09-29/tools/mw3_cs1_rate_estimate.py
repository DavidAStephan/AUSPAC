#!/usr/bin/env python3
"""mw3_cs1_rate_estimate.py -- R154's Tier-0 (register §1.-708): is the consumption target's real-rate semi-elasticity identified on AU data?

The consumption host (dd_twin/model/consumption_joint.mod, AU_HH_COR) with every PORTED coefficient held at its compiled value and the
rate pair tied (a_c_i = -a_c_pi: au_c_tw_i_live = au_c_tw_i = theta, au_c_tw_pi_live = au_c_tw_pi = -theta):
    y_t := dlog C_t - [ecm*(TARGET_norate_{t-1} - log C_{t-1}) + L1*dlog C_{t-1} + b3*Y_GAP_t + wagebill + dsr + dep + transfers
                      + pe_ocor_t + gn*dOCOR_{t-1} + tw_yh*pe_yh_t + tw_tau*pe_c_tau_t]
    y_t  = c + theta * x_t + e_t,     x_t := ecm*(I_GAP - PI_GAP)_{t-1} + (pe_i_gap - pe_pi_gap)_t
TARGET_norate = the dbase AU_HH_TARGET minus the record's rate terms. The pe_* are EVALUATED on the history from their own equations in
the compiled joint model (h-literals parsed from it). CONTROL: at theta = the record, e_t must reproduce the dbase res_AU_HH_COR history
(printed: max |diff|). Record theta = au_c_tw_i = -0.0114558 (FR-BDF's LR anchor, -0.29 % per 100 bp). Samples: full and excl. 2020-21.
R154's rule: adopt iff |t| >= 1.96 AND the value moves the R0 +100 bp consumption trough by >= 0.05 (a Tier-0 R0 run, done only if the
first condition holds). Prints.
"""
import os, re
import numpy as np
import scipy.io as sio

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
mod = open(os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint.mod')).read()
PV = {k: float(v) for k, v in re.findall(r'^([A-Za-z_][A-Za-z0-9_]*) = ([-+0-9.eE]+);$', mod, re.M)}
m = sio.loadmat(os.path.join(REPO, 'dd_twin', 'data', 'dbase_updated.mat'), squeeze_me=True)
N = list(m['NAMES__']); D = m['DATA__']
y0 = int(str(m['INIT__'])[:4]); q0 = int(str(m['INIT__'])[-1])
dates = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(D.shape[0])]
S = {k: D[:, i].astype(float) for i, k in enumerate(N)}
lag = lambda x, k=1: np.r_[np.full(k, np.nan), x[:-k]]
diff = lambda x: np.r_[np.nan, np.diff(x)]


def evaluate(rhs):
    """Evaluate a Dynare RHS on the history: X(-k) -> lag, diff(.), params -> values."""
    expr = rhs
    expr = re.sub(r'\b(AU_[A-Z0-9_]+|AUX_[A-Z0-9_]+)\((-\d+)\)', lambda mm: 'lag(S["%s"],%d)' % (mm.group(1), -int(mm.group(2))), expr)
    expr = re.sub(r'(?<![\w"])(AU_[A-Z0-9_]+)(?![\w"(])', lambda mm: 'S["%s"]' % mm.group(1), expr)
    expr = re.sub(r'\b([a-z][A-Za-z0-9_]*)\b', lambda mm: repr(PV[mm.group(1)]) if mm.group(1) in PV else mm.group(1), expr)
    expr = expr.replace('^', '**')
    return eval(expr, {'lag': lag, 'diff': diff, 'np': np, 'S': S, 'log': np.log, 'exp': np.exp})


def pe(name):
    mm = re.search(r'^\s*%s =\s*(.+);$' % name, mod, re.M); assert mm, name
    return evaluate(mm.group(1))


# the auxiliary diff history the pe equations read
if 'AUX_DIFF_10' not in S:
    S['AUX_DIFF_10'] = np.full(D.shape[0], np.nan)
p = lambda k: PV[k]
ecm, L1 = p('au_ecm_pac_consumption'), p('au_hh_cor_pac_L1')
lc = np.log(S['AU_HH_COR']); dlc = diff(lc)
th0 = p('au_c_tw_i_live'); assert abs(th0 - p('au_c_tw_i')) < 1e-15 and abs(p('au_c_tw_pi_live') + th0) < 1e-15
tgt_norate = S['AU_HH_TARGET'] - th0 * S['AU_I_GAP'] - p('au_c_tw_pi_live') * S['AU_PI_GAP']
pe_ocor, pe_i, pe_pi, pe_yh, pe_tau = pe('pe_ocor'), pe('pe_i_gap'), pe('pe_pi_gap'), pe('pe_yh'), pe('pe_c_tau')
known = (ecm * (lag(tgt_norate) - lag(lc)) + L1 * lag(dlc) + p('b3_c') * S['AU_Y_GAP']
         + p('alpha_c_wb') * lag(diff(S['AU_WB_L'])) + p('au_c_dsr') * diff(S['AU_DSR_GAP']) + p('au_c_dep') * diff(S['AU_DEP_INC_GAP'])
         + p('au_c_trwb') * lag(diff(S['AU_TR_H_REAL_GAP'])) + pe_ocor
         + p('pac_consumption_component1_pac_growth_neutrality_correction') * lag(diff(S['AU_HH_OCOR_L']))
         + p('au_c_tw_yh') * pe_yh + p('au_c_tw_tau') * pe_tau)
y = dlc - known
x = ecm * lag(S['AU_I_GAP'] - S['AU_PI_GAP']) + (pe_i - pe_pi)
res_rec = y - th0 * x
ok = np.isfinite(res_rec) & np.isfinite(S['res_AU_HH_COR'])
if ok.sum():
    print('CONTROL: at theta = record %.7f, implied residual vs dbase res_AU_HH_COR: max |diff| %.2e over %d quarters'
          % (th0, np.max(np.abs(res_rec[ok] - S['res_AU_HH_COR'][ok])), ok.sum()))
else:
    f = np.isfinite(res_rec); r = res_rec[f]
    print('CONTROL NOT AVAILABLE: dbase res_AU_HH_COR is all NaN (residuals are computed inside twin_baseline, not stored). Stated')
    print('instead: implied residual at theta = record: n %d, mean %+.5f, sd %.5f (sd of dlog C %.5f), AR(1) %.3f'
          % (f.sum(), r.mean(), r.std(), np.nanstd(dlc[f]), np.corrcoef(r[1:], r[:-1])[0, 1]))
covid = np.array([2020 <= yy <= 2021 for yy, qq in dates])
for excl in (False, True):
    ok = np.isfinite(y) & np.isfinite(x)
    if excl: ok &= ~covid
    X = np.column_stack([np.ones(ok.sum()), x[ok]]); Y = y[ok]
    b, *_ = np.linalg.lstsq(X, Y, rcond=None); e = Y - X @ b; n = len(Y)
    se = np.sqrt(np.diag((e @ e / (n - 2)) * np.linalg.inv(X.T @ X)))
    print('%-14s n %3d | theta %+.6f (s.e. %.6f, t %+.2f) | record %+.6f | ratio to record %.2f | LR effect per 100bp %+.3f %%'
          % ('excl. 2020-21' if excl else 'full', n, b[1], se[1], b[1] / se[1], th0, b[1] / th0, 100 * b[1] * 0.25))
