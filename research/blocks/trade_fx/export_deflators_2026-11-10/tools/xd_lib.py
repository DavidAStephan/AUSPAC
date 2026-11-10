"""xd_lib.py -- programme XD estimation helpers: OLS, Newey-West(4) s.e., DOLS(+-L), Engle-Granger ADF on a residual, single-equation ECM."""
import numpy as np, pandas as pd, pathlib
EV = pathlib.Path(__file__).resolve().parents[1] / 'evidence'

def frame():
    F = pd.read_csv(EV / 'xd_frame.csv', index_col='q'); F.index = pd.PeriodIndex(F.index, freq='Q'); return F

def nw(X, e, m=4):
    k = X*e[:, None]; S = k.T @ k
    for j in range(1, m + 1):
        G = k[j:].T @ k[:-j]; S += (1 - j/(m + 1))*(G + G.T)
    B = np.linalg.inv(X.T @ X); return np.sqrt(np.diag(B @ S @ B))

def ols(y, X, names, m=4):
    ok = np.isfinite(y) & np.all(np.isfinite(X), 1); y, X = y[ok], X[ok]
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b; s = nw(X, e, m)
    r2 = 1 - e.var()/y.var()
    return dict(b=dict(zip(names, b)), s=dict(zip(names, s)), t=dict(zip(names, b/s)), e=e, ok=ok, n=len(y), sd=e.std(ddof=len(b)), r2=r2)

def adf_t(u, p=4):
    """ADF t on a residual (no constant, the EG convention), lag order by AIC up to p."""
    u = np.asarray(u, float); u = u[np.isfinite(u)]; best = None
    for k in range(p + 1):
        du = np.diff(u); y = du[k:]; X = [u[k:-1]] + [du[k - j:-j] for j in range(1, k + 1)]
        X = np.column_stack(X); b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b; n = len(y)
        s2 = e @ e/(n - X.shape[1]); se = np.sqrt(s2*np.linalg.inv(X.T @ X)[0, 0]); aic = n*np.log(e @ e/n) + 2*X.shape[1]
        if best is None or aic < best[0]: best = (aic, b[0]/se, k)
    return best[1], best[2]

# MacKinnon (2010) 5 % critical values for the EG residual test, constant (c) / constant+trend (ct), by number of I(1) regressors incl. y
EG5 = {('c', 2): -3.34, ('c', 3): -3.74, ('c', 4): -4.10, ('ct', 2): -3.78, ('ct', 3): -4.12, ('ct', 4): -4.43}

def dols(F, y, xs, trend=False, L=2, sample=None, extra=None):
    """Long run y = c + b'x (+ d t) by DOLS(+-L) with NW s.e.; returns coefficients, s.e., the long-run residual on the full frame."""
    D = F if sample is None else F.loc[sample[0]:sample[1]]
    Y = D[y].values; cols = [D[x].values for x in xs]; names = list(xs)
    cols.append(np.ones(len(D))); names.append('const')
    if trend: cols.append(np.arange(len(D), dtype=float)); names.append('trend')
    for x in xs:
        dx = np.r_[np.nan, np.diff(D[x].values)]
        for j in range(-L, L + 1):
            cols.append(np.roll(dx, -j)); names.append(f'd{x}[{j:+d}]')
    if extra:
        for nm, v in extra.items(): cols.append(D[nm].values if isinstance(v, str) else v); names.append(nm)
    X = np.column_stack(cols); X[:L + 1] = np.nan; X[-L:] = np.nan
    r = ols(Y, X, names)
    lr = F[y].values - sum(r['b'][x]*F[x].values for x in xs) - r['b']['const'] - (r['b']['trend']*(np.arange(len(F)) - F.index.get_loc(D.index[0])) if trend else 0)
    r['lr'] = pd.Series(lr, F.index); return r

def fmt(r, keys):
    return '  '.join(f'{k} {r["b"][k]:+.4f} (t {r["t"][k]:+.2f})' for k in keys)
