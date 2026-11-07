# m9_read.py -- row M9(a) Tier 0 bars (PREREG_ISB.md Addendum K, ruling R416), record vs clone R0 dumps from m9_t0.m, plus K1 (the dbase histories) on the
# clone tree. Usage: python3 m9_read.py <record.csv> <clone.csv> <clone tree> <record tree> <pilot.log>. Token 'M9 T0 BARS: PASS|KILL'.
import csv, collections, sys, re
import numpy as np, scipy.io as sio
def load(f):
    D = collections.defaultdict(dict)
    for r in csv.DictReader(open(f)): D[r['arm']][int(r['q'])] = {k: float(v) for k, v in r.items() if k not in ('arm', 'q')}
    return D
R, C = load(sys.argv[1]), load(sys.argv[2]); ct, rt, plog = sys.argv[3], sys.argv[4], sys.argv[5]; L = []; ok = True
pc = lambda D, arm, v, q: 100*(D[arm][q][v]/D['base'][q][v] - 1)
# K0 is read by the chain (pilot gate, Check H); the pilot's M9a and SP.H2b2 lines are printed here
for l in open(plog, errors='replace'):
    if 'ROW M9a' in l or 'ROW SP.H2b2: mining commodity elasticity' in l: L.append('K0/K4 pilot: ' + l.strip()[:300])
# K0: the joint's AU_PI_Q_M law, evaluated on the CLONE's dbase with the clone's estimated coefficients, reproduces res_AU_PI_Q_M (Check H covers only
#     residual-free identities, so this is the test that the history regressor m9_ra IS the joint's S_GAP + S_BAR + 100*XUSD_W + PQ_NM_CYC)
def pv(t):
    d = {}
    for l in open(t + '/auspac/simulation/estimation/prices/parameter-values.inc'):
        m = re.match(r'\s*(au_pqm_\w+)\s*=\s*([-+0-9.eE]+);', l)
        if m: d[m.group(1)] = float(m.group(2))
    return d
def lawres(t):
    m = sio.loadmat(t + '/auspac/data/dbase_updated.mat', squeeze_me=True, struct_as_record=False); D = dict(zip(list(m['NAMES__']), m['DATA__'].T)); c = pv(t)
    X = D['AU_S_GAP'] + D['AU_S_BAR'] + 100*D['AU_XUSD_W'] + D['AU_PQ_NM_CYC']; dp, bar, pi, cyc = D['AU_DPCOM'], D['AU_PCOM_BAR'], D['AU_PI_Q_M'], D['AU_PQ_NM_CYC']
    lag = lambda v, k: np.r_[np.full(k, np.nan), v[:-k]]
    law = (c['au_pqm_rho']*lag(pi, 1) + c['au_pqm_alpha0']*(100*dp + 100*(bar - lag(bar, 1)) + X - lag(X, 1))
           + c['au_pqm_alpha1']*(100*lag(dp, 1) + lag(X, 1) - lag(X, 2)) - (c['au_pqm_rho'] + c['au_pqm_alpha0'] + c['au_pqm_alpha1'] - 1)*(cyc - lag(cyc, 1)) + D['res_AU_PI_Q_M'])
    e = pi - law; f = np.isfinite(e); return (np.max(np.abs(e[f])) if f.any() else np.nan), int(f.sum()), c
k0, n0, c0 = lawres(ct); k0ok = np.isfinite(k0) and k0 < 1e-8 and n0 >= 100; ok &= bool(k0ok)
L.append('K0 the joint AU_PI_Q_M law on the clone history: max |data - law - res| %.3e over %d quarters (alpha0 %.4f alpha1 %.4f rho %.4f): %s' % (k0, n0, c0['au_pqm_alpha0'], c0['au_pqm_alpha1'], c0['au_pqm_rho'], 'PASS' if k0ok else 'KILL'))
# K1: THE DATA WALL
def db(t):
    m = sio.loadmat(t + '/auspac/data/dbase_updated.mat', squeeze_me=True, struct_as_record=False); return dict(zip(list(m['NAMES__']), m['DATA__'].T))
A, B = db(rt), db(ct); moved = []
for k in sorted(set(A) & set(B)):
    x, y = A[k], B[k]; f = np.isfinite(x) & np.isfinite(y)
    if (np.isfinite(x) != np.isfinite(y)).any(): moved.append((k, float('inf'))); continue
    if f.any():
        d = np.max(np.abs(y[f] - x[f]) / np.maximum(np.abs(x[f]), 1e-6))
        if d > 1e-9: moved.append((k, d))
extra = [k for k, d in moved if k != 'res_AU_PI_Q_M']
L.append('K1 dbase histories moved (rel > 1e-9): %s' % (', '.join('%s %.2e' % (k, d) for k, d in moved) or 'none'))
k1 = not extra; ok &= k1; L.append('K1 THE DATA WALL (only res_AU_PI_Q_M may move): %s' % ('PASS' if k1 else 'KILL -- ' + ', '.join(extra)))
# K2: the purpose, the US-inflation arm
k2 = pc(C, 'eps_pibar_us', 'AU_VN_M', 200); vd = 'PASS' if abs(k2) < 0.5 else ('KILL' if abs(k2) > 1.0 else 'DISCLOSE'); ok &= vd != 'KILL'
L.append('K2 eps_pibar_us AU_VN_M Q200 record %+.4f %% clone %+.4f %%: %s' % (pc(R, 'eps_pibar_us', 'AU_VN_M', 200), k2, vd))
# K3: the no-shock launch path
for v, bar, kill in (('AU_YER', 0.05, 0.10), ('AU_HH_COR', None, None), ('AU_P_QM_L', None, None), ('AU_VN_M', None, None)):
    if v == 'AU_P_QM_L': m = max(abs(C['base'][q][v] - R['base'][q][v]) for q in range(1, 41)); u = 'pp (level, percent class)'
    else: m = max(abs(100*(C['base'][q][v]/R['base'][q][v] - 1)) for q in range(1, 41)); u = '%'
    vd = 'printed' if bar is None else ('PASS' if m < bar else ('KILL' if m > kill else 'DISCLOSE')); ok &= vd != 'KILL'
    L.append('K3 no-shock %-10s max |clone - record| Q1-40 %.4f %s: %s' % (v, m, u, vd))
# K4: disclosures
for arm in ('eps_tot_perm', 'eps_s', 'eps_pibar_us'):
    for v in ('AU_YER', 'AU_HH_COR', 'AU_VN_M'):
        L.append('K4 %-13s %-10s ' % (arm, v) + ' | '.join('Q%d rec %+.4f clone %+.4f' % (q, pc(R, arm, v, q), pc(C, arm, v, q)) for q in (8, 40, 200)) + ' (% of the no-shock path)')
L.append('M9 T0 BARS: %s' % ('PASS' if ok else 'KILL'))
print('\n'.join(L))
