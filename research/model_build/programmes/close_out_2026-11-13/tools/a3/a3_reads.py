#!/usr/bin/env python3
"""a3_reads.py <evidence/a3/reads folder> -- programme A3 (2026-11-19): the three reads on the A3F4 record, decomposed EXACTLY.

Input: the CSVs tools/a3/a3_reads.m wrote (no-shock level and deviation of named variables, every quarter). Parameters come from the compiled
object (auspac/aux/auspac_model_object.json), never typed. Each host is linear in the deviations of its own variables, so a response is the sum
of the responses to each forcing leg passed through the host's own lags; every decomposition prints its CONTROL (the legs' sum against the
simulated path) and a control that fails means the leg map is wrong, not the model.

READ 1  home-only supply rise, R0, 100 years: the long-run gap of non-mining capital against proportional, from the target's own algebra.
READ 2  +100 bp, the term premium, believed trend inflation: non-mining business investment by leg (cost of capital by source, output,
        expected policy rate, the stock's own feedback), R0 and MCE.
READ 3  the cost push: house-price growth and dwelling investment by leg, R0 and MCE, at the landed and the earlier house-price loading.
"""
import csv, json, os, sys
import numpy as np

EV = sys.argv[1]
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
PJ = json.load(open(os.path.join(ROOT, 'auspac', 'aux', 'auspac_model_object.json')))
PAR = {p['name']: p['value'] for p in PJ['param']}


def pv(n):
    assert n in PAR, 'parameter %s is not in the compiled object' % n
    return float(PAR[n])


def load(name):
    D, notes = {}, set()
    for r in csv.DictReader(open(os.path.join(EV, name))):
        if r['q'] == '0':
            notes.add((r['regime'], r['variant'], r['cert'], r['var'], r['dev'])); continue
        D.setdefault((r['regime'], r['variant'], r['cert']), {}).setdefault(r['var'], []).append((int(r['q']), float(r['base']), float(r['dev'])))
    out = {}
    for k, vs in D.items():
        out[k] = {}
        for v, rows in vs.items():
            rows.sort(); out[k][v] = (np.array([x[1] for x in rows]), np.array([x[2] for x in rows]))
    return out, notes


def lag(a, n=1):
    return np.concatenate([np.zeros(n), a[:-n]]) if n else a


def dlog(P, v):
    b, d = P[v]; return np.log((b + d) / b)


def dev(P, v):
    return P[v][1]


def ar1(inp, rho):
    o = np.zeros(len(inp))
    for t in range(len(inp)):
        o[t] = (rho * o[t - 1] if t else 0.0) + inp[t]
    return o


def host(Tg, F, ec, L1, L2=0.0):
    """x_t - x_{t-1} = ec (Tg_{t-1} - x_{t-1}) + L1 dx_{t-1} + L2 dx_{t-2} + F_t, from rest."""
    n = len(Tg); x = np.zeros(n); dx = np.zeros(n)
    for t in range(n):
        x1 = x[t - 1] if t >= 1 else 0.0
        dx[t] = ec * ((Tg[t - 1] if t >= 1 else 0.0) - x1) + L1 * (dx[t - 1] if t >= 1 else 0.0) + L2 * (dx[t - 2] if t >= 2 else 0.0) + F[t]
        x[t] = x1 + dx[t]
    return x


def fwd(dTg, ec, beta=0.98):
    """PE_t = (1-ec) beta PE_{t+1} + ec dTg_t, PE beyond the horizon taken as zero."""
    n = len(dTg); pe = np.zeros(n)
    for t in range(n - 1, -1, -1):
        pe[t] = (1 - ec) * beta * (pe[t + 1] if t + 1 < n else 0.0) + ec * dTg[t]
    return pe


def diff(a):
    return a - lag(a)


def row(lab, a, qs, scale=100.0, w=44):
    print('  %-*s' % (w, lab) + ''.join('%+9.3f' % (scale * a[q - 1]) for q in qs))


def head(qs, w=44, what=''):
    print('  %-*s' % (w, what) + ''.join('%9s' % ('Q%d' % q) for q in qs))


# ------------------------------------------------------------------------------------------------ the non-mining investment block
def inv_block(P, regime):
    ec, L1, L2, hw = pv('au_ecm_pac_binv'), pv('au_ib_nm_pac_L1'), pv('au_ib_nm_pac_L2'), pv('au_binv_hat_w')
    rho, sg, wq = pv('rho_ib_aux_w'), pv('sigma_nm_w'), pv('au_w_qn_nm')
    b = pv('au_inv_k_on') * pv('au_binv_k'); thuc = pv('au_theta_kq') / pv('au_uc_k_ss'); yon = pv('au_inv_y_on')
    x = dlog(P, 'AU_IB_NM'); k = dlog(P, 'AU_KB_NM'); els = dev(P, 'AU_ELS_L'); O = dev(P, 'AU_IB_NM_O'); R = dev(P, 'AU_RKB_GAP')
    YN = dev(P, 'AU_YHAT_NM'); YD = dev(P, 'AU_YHAT_NM_DEM'); I = dev(P, 'AU_I_GAP'); IL = dev(P, 'AU_I_GAP_LAG'); DFG = dev(P, 'AU_DF_G')
    # the cost-of-capital gap by source (its own AR)
    ar, ai, wc = pv('au_rkb_ar_L1'), pv('au_rkb_i10y'), pv('au_rkb_wcash')
    Rl = {'cash rate': ar1(ai * wc * I, ar), '10-year yield': ar1(ai * (1 - wc) * dev(P, 'AU_I10Y_GAP'), ar),
          'believed trend inflation': ar1(-pv('au_rkb_fisher') * (dev(P, 'AU_PIBAR') - dev(P, 'AU_PITAR_EFF')), ar),
          'capital-goods price': ar1(pv('au_rkb_rpk') * dev(P, 'AU_RP_K') / 100 - pv('au_rkb_cgk') * dev(P, 'AU_CG_K'), ar),
          'company tax': ar1(pv('au_rkb_cit') * dev(P, 'AU_TAU_CIT_GAP'), ar)}
    cR = np.max(np.abs(sum(Rl.values()) - R))
    yin = (1 - yon) * YN + yon * YD / wq

    def legs_from(Rpath, yin_, Opath, stock, Ipath, ILpath, dfg):
        Huc = ar1((1 - rho) * sg * lag(Rpath), rho); Hy = ar1((1 - rho) * lag(yin_), rho)
        Tg = {'cost of capital': hw * Huc - b * thuc * lag(Rpath), 'output': hw * Hy, 'stock and scale': Opath + b * lag(stock)}
        if regime == 'R0':
            h = lambda v: pv('h_pac_binv_component1_var_%s_lag_1' % v) + hw * pv('h_pac_binv_component2_var_%s_lag_1' % v)
            gn = pv('pac_binv_component1_pac_growth_neutrality_correction')
            F = {'cost of capital': h('AU_RKB_GAP') * lag(Rpath) + h('AU_IB_NM_HAT') * lag(Huc),
                 'output': h('AU_YHAT_NM') * lag(YN if yin_ is yin else 0 * YN) + h('AU_IB_NM_HAT') * lag(Hy) + pv('au_binv_df') * dfg,
                 'expected policy rate': h('AU_I_GAP') * lag(Ipath) + h('AU_I_GAP_LAG') * lag(ILpath),
                 'stock and scale': (h('AUX_DIFF_10') + gn) * lag(diff(Opath))}
            Tg['expected policy rate'] = 0 * Rpath
        else:
            F = {n: fwd(diff(Tg[n]), ec) for n in Tg}
            F['output'] = F['output'] + pv('au_binv_df') * dfg
            Tg['expected policy rate'] = 0 * Rpath; F['expected policy rate'] = 0 * Rpath   # MCE: the expectation is the target's own lead, split by leg
        return Tg, F, Huc + Hy

    Tg, F, Hsum = legs_from(R, yin, O, els - k, I, IL, DFG)
    if regime == 'R0':   # the expectation terms read the whole belief state: inflation named, the rest (ten other gaps) as the remainder of the simulated terms
        hh = lambda v: pv('h_pac_binv_component1_var_%s_lag_1' % v) + hw * pv('h_pac_binv_component2_var_%s_lag_1' % v)
        gn_ = pv('pac_binv_component1_pac_growth_neutrality_correction'); pe_tot = dev(P, 'pe_ibnm_o') + hw * dev(P, 'pe_ibhat')
        F['expected inflation (belief terms)'] = hh('AU_PIBAR') * lag(dev(P, 'AU_PIBAR')) + hh('AU_PI_GAP') * lag(dev(P, 'AU_PI_GAP'))
        F['other belief states'] = pe_tot - (sum(F.values()) - pv('au_binv_df') * DFG - gn_ * lag(diff(O)))
        Tg['expected inflation (belief terms)'] = 0 * R; Tg['other belief states'] = 0 * R
    X = {n: host(Tg[n], F[n], ec, L1, L2) for n in Tg}
    ctl = {'cost-of-capital legs vs AU_RKB_GAP': cR, 'hat legs vs AU_IB_NM_HAT': np.max(np.abs(Hsum - dev(P, 'AU_IB_NM_HAT'))),
           'target legs vs AU_IB_NM_TARGET': np.max(np.abs(sum(Tg.values()) - dev(P, 'AU_IB_NM_TARGET'))),
           'investment legs vs log AU_IB_NM': np.max(np.abs(sum(X.values()) - x))}
    if regime != 'R0':
        ctl['expectation legs vs PE_MCE_AU_IB_NM'] = np.max(np.abs(sum(F.values()) - pv('au_binv_df') * DFG - dev(P, 'PE_MCE_AU_IB_NM')))
    # the cost-of-capital leg by the gap's own source (linear in the gap's path)
    z = 0 * R; Xs = {}
    for n, rp in Rl.items():
        Tg1, F1, _ = legs_from(rp, z, z, z, z, z, z)
        Xs[n] = host(Tg1['cost of capital'], F1['cost of capital'], ec, L1, L2)
    ctl['cost-of-capital sources vs the leg'] = np.max(np.abs(sum(Xs.values()) - X['cost of capital']))
    return dict(x=x, k=k, els=els, R=R, Rl=Rl, X=X, Xs=Xs, ctl=ctl, Tg=Tg, F=F)


def read2():
    D, notes = load('read2_cost_of_capital.csv')
    print('\n' + '=' * 150 + '\nREAD 2 -- non-mining business investment by leg: +100 bp (eps_i), the term premium (eps_tp), believed trend inflation (eps_pibar_au)')
    print('  units: investment %, deviation from the no-shock path; the cost-of-capital gap in annual percentage points (4 x AU_RKB_GAP)')
    for n in sorted(notes):
        if n[4] != 'NOT-IN-MODEL': print('  NOTE', n)
    qs = [1, 2, 4, 8, 12, 16, 20, 30, 40, 60, 80]
    summ = []
    for reg in ('R0', 'MCE'):
        for cert in ('eps_i', 'eps_tp', 'eps_pibar_au'):
            if (reg, 'base', cert) not in D: print('\n  %s %s: NOT SOLVED' % (reg, cert)); continue
            B = inv_block(D[(reg, 'base', cert)], reg); x = B['x']; n = min(80, len(x)); qp = int(np.argmax(np.abs(x[:n]))) + 1
            print('\n  --- %s  %s   (largest move of investment in the first 20 years: %+.3f %% at Q%d)' % (reg, cert, 100 * x[qp - 1], qp))
            print('  controls (max abs gap, should be ~0): ' + '; '.join('%s %.1e' % kv for kv in B['ctl'].items()))
            q2 = [q for q in qs if q <= len(x)]; head(q2)
            row('investment, simulated', x, q2)
            for nm in B['X']:
                row('  leg: ' + nm, B['X'][nm], q2)
            for nm, a in B['Xs'].items():
                if np.max(np.abs(a)) > 1e-6: row('    cost of capital from the ' + nm, a, q2)
            row('cost-of-capital gap, annual pp', B['R'], q2, 4.0)
            for nm, a in B['Rl'].items():
                if np.max(np.abs(a)) > 1e-7: row('    from the ' + nm, a, q2, 4.0)
            R = B['R']; qr = int(np.argmax(np.abs(R[:n]))) + 1
            summ.append((reg, cert, 100 * x[qp - 1], qp, 4 * R[qr - 1], qr, 4 * np.sum(R[:40]) / 4, 100 * B['X']['cost of capital'][qp - 1], 100 * B['X']['output'][qp - 1],
                         100 * B['X']['expected policy rate'][qp - 1], 100 * B['X']['stock and scale'][qp - 1], 100 * np.min(B['X']['cost of capital'][:n]) if x[qp - 1] < 0 else 100 * np.max(B['X']['cost of capital'][:n])))
    print('\n  SUMMARY (at the quarter of investment\'s largest move)')
    print('  %-4s %-13s %10s %4s | %12s %4s %14s | %10s %8s %10s %8s | %22s' % ('reg', 'shock', 'invest %', 'Q', 'gap peak pp', 'Q', 'gap pp-years', 'cost cap', 'output', 'exp. rate', 'stock', 'cost-cap leg / pp-year'))
    for s in summ:
        print('  %-4s %-13s %+10.3f %4d | %+12.3f %4d %+14.3f | %+10.3f %+8.3f %+10.3f %+8.3f | %+22.3f' % (s[:11] + (s[11] / s[6] if abs(s[6]) > 1e-9 else float('nan'),)))
    print('  gap pp-years = the cost-of-capital gap summed over the first ten years, in annual percentage points x years. The last column is the')
    print('  cost-of-capital leg\'s own largest move divided by it: the same filter applies to every shock, so it differs only with the gap\'s time profile.')


# ------------------------------------------------------------------------------------------------ read 1
def read1():
    D, notes = load('read1_home_supply.csv')
    A = {}
    for r in csv.DictReader(open(os.path.join(EV, 'read1_home_supply_all.csv'))):
        A.setdefault(r['cert'], {}).setdefault(r['var'], {})[int(r['q'])] = (float(r['base']), float(r['dev']))
    print('\n' + '=' * 150 + '\nREAD 1 -- a 1 % home-only supply rise, R0, to 100 years: why non-mining capital settles short of proportional')
    hw, b, thuc = pv('au_binv_hat_w'), pv('au_inv_k_on') * pv('au_binv_k'), pv('au_theta_kq') / pv('au_uc_k_ss')
    sg, wq, kn = pv('sigma_nm_w'), pv('au_w_qn_nm'), pv('au_inv_kn_on') * pv('au_inv_kn')
    s_, al, kl0 = pv('au_ces_sigma'), pv('au_ces_alpha'), pv('au_ces_kl0_nm'); rr = (s_ - 1) / s_
    for cert in ('eps_pop_bar', 'eps_eff_bar'):
        key = ('R0', 'base', cert)
        if key not in D: print('  %s: NOT SOLVED' % cert); continue
        P = D[key]; B = inv_block(P, 'R0'); T = len(B['x'])
        print('\n  --- %s   controls: %s' % (cert, '; '.join('%s %.1e' % kv for kv in B['ctl'].items())))
        qs = [20, 40, 80, 120, 160, 200, 300, 400]; qs = [q for q in qs if q <= T]; head(qs)
        row('efficiency labour supply (AU_ELS_L), %', B['els'], qs)
        row('non-mining capital, %', B['k'], qs)
        row('non-mining capital / proportional', B['k'] / np.where(np.abs(B['els']) > 1e-12, B['els'], np.nan), qs, 1.0)
        row('non-mining investment, %', B['x'], qs)
        row('cost-of-capital gap, annual pp', B['R'], qs, 4.0)
        for nm, a in B['Rl'].items():
            if np.max(np.abs(a)) > 1e-8: row('    from the ' + nm, a, qs, 4.0)
        row('relative price of capital goods (AU_RP_K), %', dev(P, 'AU_RP_K'), qs, 1.0)
        row('level market output gap / weight, %', dev(P, 'AU_YHAT_NM_DEM') / wq, qs)
        row('real exchange rate gap (AU_S_GAP), %', dev(P, 'AU_S_GAP'), qs, 1.0)
        row('exchange-rate anchor (AU_S_BAR)', dev(P, 'AU_S_BAR'), qs, 1.0)
        for nm in B['X']:
            row('  investment leg: ' + nm, B['X'][nm], qs)
        # the long-run algebra at the last quarter: (1 - kn sK + b) d = hat_w dHAT - b theta/uc dR, d = dlog K - dELS
        q = T - 1; kb, kd = P['AU_KB_NM']; eb, ed = P['AU_ELS_L']; xx = np.log(kb[q - 1]) - eb[q - 1] - kl0
        sK = al * np.exp(rr * xx) / (1 - al + al * np.exp(rr * xx)); d = B['k'][q] - B['els'][q]; dR = B['R'][q]; dH = dev(P, 'AU_IB_NM_HAT')[q]
        dO = dev(P, 'AU_IB_NM_O')[q]; scale = pv('au_binv_scale')
        Fe = sum(a[q] for a in B['F'].values()) / pv('au_ecm_pac_binv')   # the host's standing growth terms, in target units
        pred = (hw * dH - b * thuc * dR + (scale - 1) * B['els'][q] + Fe) / (1 - kn * sK + b)
        print('  LONG-RUN ALGEBRA at Q%d (the target equation with investment proportional to the stock): capital share in the scale term %.4f;' % (T, sK))
        print('    gap of capital against supply, simulated %+.5f %%; implied by the target %+.5f %% = [ hat (%+.5f) + stock term x cost of capital (%+.5f) + the standing expectation terms of the host / speed (%+.5f) ] / %.4f'
              % (100 * d, 100 * pred, 100 * hw * dH, 100 * (-b * thuc * dR), 100 * Fe, 1 - kn * sK + b))
        print('    of the hat: cost of capital %+.5f, level output gap %+.5f (sum %+.5f against %+.5f)' % (100 * hw * sg * dR, 100 * hw * dev(P, 'AU_YHAT_NM_DEM')[q] / wq, 100 * hw * (sg * dR + dev(P, 'AU_YHAT_NM_DEM')[q] / wq), 100 * hw * dH))
        print('    investment against capital at Q%d: %+.5f %% (zero when the stock has settled); scale term dO %+.5f %%' % (T, 100 * (B['x'][q] - B['k'][q]), 100 * dO))
        # the widest movers at the last quarter, every endogenous
        if cert in A:
            R_ = []
            for v, qq in A[cert].items():
                if T not in qq: continue
                b0, d0 = qq[T]; b2, d2 = qq.get(300, (np.nan, np.nan))
                R_.append((v, d0, d2, 100 * np.log((b0 + d0) / b0) if b0 > 0 and b0 + d0 > 0 else float('nan'), b0))
            pick = ['AU_RP_K', 'AU_P_IB_L', 'AU_P_STAR_L', 'AU_P_QNM_L', 'AU_S_GAP', 'AU_S_BAR', 'AU_RER_PQ_GAP', 'AU_RER_PQ_EQ', 'AU_E_L', 'AU_P_IB_STAR_L', 'AU_KM_L', 'AU_IB_M', 'AU_KB', 'AU_K', 'AU_KDEEP', 'AU_PCM_AUD_L', 'AU_PCM_F_L', 'AU_P_M_L', 'AU_FEER_L', 'AU_I_GAP', 'AU_I10Y_GAP',
                    'AU_RSTAR_GAP', 'AU_NFA_GDP', 'AU_YER', 'AU_Q_NM', 'AU_Q_M', 'AU_KB_NM', 'AU_KB_M', 'AU_KH', 'AU_HH_COR', 'AU_X', 'AU_M', 'AU_Y_GAP', 'AU_YHAT_NM_DEM', 'AU_PIBAR', 'AU_RW_L', 'AU_L_MKT']
            print('    selected variables at Q300 and Q%d (deviation; log %% where the variable is a positive level):' % T)
            for v in pick:
                m = [r for r in R_ if r[0] == v]
                if m: print('      %-18s dev@Q300 %+12.6f  dev@Q%d %+12.6f  log%% %+10.4f' % (v, m[0][2], T, m[0][1], m[0][3]))


# ------------------------------------------------------------------------------------------------ read 3
def dwl_block(P, regime, alpha):
    ec, L1, hw = pv('au_ecm_pac_ih'), pv('au_ih_pac_L1'), pv('au_ih_hat_w'); bk = pv('au_ihk_on') * pv('au_ih_k'); rh = pv('au_ih_hat_rho')
    x = dlog(P, 'AU_IH'); kh = dlog(P, 'AU_KH'); els = dev(P, 'AU_ELS_L'); O = dev(P, 'AU_IH_O'); Y = dev(P, 'AU_Y_GAP'); I = dev(P, 'AU_I_GAP'); PI = dev(P, 'AU_PI_GAP')
    p = dev(P, 'AU_DLN_PH'); on = pv('au_dwei_on')
    # MCE: the realised quarter (R370) or, with ROW DW2, the lag of the carried expectation AU_PIE_DW (zero deviation in the shock quarter)
    mce_e = lag(dev(P, 'AU_PIE_DW')) if 'AU_PIE_DW' in P else PI
    pistar = on * (lag(dev(P, 'AU_BS_PI_GAP')) if regime == 'R0' else mce_e) + (1 - on) * lag(PI)
    lam, rph = pv('au_lambda_ph'), pv('au_rho_ph')
    f = {'output gap': pv('au_alpha_ph_y') * lag(Y), 'policy rate': alpha * lag(I) / 100, 'expected inflation': -alpha * pistar / 100,
         'equilibrium price': lam * lag(dev(P, 'AU_PH_EQ')), 'housing demand gap': pv('au_alpha_ph_hd') * lag(dev(P, 'AU_HD_GAP'))}

    def phfilt(fc):
        n = len(fc); pp = np.zeros(n); G = np.zeros(n)
        for t in range(n):
            pp[t] = rph * (pp[t - 1] if t else 0.0) + fc[t] - lam * (G[t - 1] if t else 0.0); G[t] = (G[t - 1] if t else 0.0) + pp[t]
        return pp
    pl = {n: phfilt(a) for n, a in f.items()}
    ctl = {'house-price legs vs AU_DLN_PH': np.max(np.abs(sum(pl.values()) - p))}
    yin = pv('au_ih_hat_y') * (pv('bc_w_qn_m') * dev(P, 'AU_QM_GAP') + (pv('bc_w_qn_nm') + pv('bc_w_qn_ag')) * dev(P, 'AU_YHAT_NM') + pv('bc_w_qn_nmk') * dev(P, 'AU_YHAT_NMK_GAP')
                              + pv('bc_w_qn_dw') * dev(P, 'AU_YHAT_DW_GAP'))
    H = {'activity': ar1(lag(yin), rh), 'policy rate': ar1(pv('au_ih_hat_i') * lag(I), rh), 'inflation': ar1(pv('au_ih_hat_pi') * lag(PI), rh)}
    ctl['hat legs vs AU_IH_HAT'] = np.max(np.abs(sum(H.values()) - dev(P, 'AU_IH_HAT')))
    z = 0 * x
    Tg = {'activity and income': hw * H['activity'], 'policy rate (companion)': hw * H['policy rate'], 'inflation (companion)': hw * H['inflation'], 'stock and scale': O - bk * lag(kh - els)}
    ctl['target legs vs AU_IH_TARGET'] = np.max(np.abs(sum(Tg.values()) - dev(P, 'AU_IH_TARGET')))
    F = {n: z.copy() for n in Tg}
    F['activity and income'] = F['activity and income'] + pv('au_ih_ygap_sr') * diff(Y) + pv('au_ih_dy') * diff(dlog(P, 'AU_YER')) + 0 * x   # population is exogenous and unshocked on this arm (au_ih_pop * diff(AU_POP_L) = 0)
    if regime == 'R0':
        Tg['expectation terms (not split)'] = z; F['expectation terms (not split)'] = dev(P, 'pe_ih_o') + hw * dev(P, 'pe_ih_hat') + pv('pac_ih_component1_pac_growth_neutrality_correction') * lag(diff(O))
    else:
        tot = z.copy()
        for n in list(Tg):
            pe = fwd(diff(Tg[n]), ec); F[n] = F[n] + pe; tot = tot + pe
        ctl['expectation legs vs PE_MCE_AU_IH'] = np.max(np.abs(tot - dev(P, 'PE_MCE_AU_IH')))
    X = {n: host(Tg[n], F[n], ec, L1) for n in Tg}
    ceg = pv('au_ih_ceg')
    for n, a in pl.items():
        X['house prices: ' + n] = host(z, ceg * lag(a), ec, L1)
    ctl['dwelling legs vs log AU_IH'] = np.max(np.abs(sum(X.values()) - x))
    return dict(x=x, p=p, pl=pl, X=X, ctl=ctl, I=I, PI=PI, pistar=pistar, Y=Y)


def read3():
    D, notes = load('read3_cost_push.csv')
    print('\n' + '=' * 150 + '\nREAD 3 -- the cost push (eps_pQ_nm): house-price growth and dwelling investment by leg')
    print('  units: dwelling investment and the house-price LEVEL in %, deviation from the no-shock path; rates and inflation in annual percentage points')
    qs = [1, 2, 3, 4, 5, 6, 8, 10, 12, 16, 20, 30, 40]
    for reg in ('MCE', 'R0'):
        for var, alpha in (('base', pv('au_alpha_ph_r')), ('phr_old', -0.1360440740202348)):
            key = (reg, var, 'eps_pQ_nm')
            if key not in D: print('\n  %s %s: NOT SOLVED' % (reg, var)); continue
            B = dwl_block(D[key], reg, alpha); x = B['x']; qp = int(np.argmax(np.abs(x[:80]))) + 1
            print('\n  --- %s, house-price real-rate loading %.4f   (dwellings\' largest move in 20 years: %+.3f %% at Q%d)' % (reg, alpha, 100 * x[qp - 1], qp))
            print('  controls (max abs gap, should be ~0): ' + '; '.join('%s %.1e' % kv for kv in B['ctl'].items()))
            head(qs)
            row('policy rate, annual pp', B['I'], qs, 4.0); row('quarterly inflation, annual pp', B['PI'], qs, 4.0)
            row('inflation the house-price law reads, annual pp', B['pistar'], qs, 4.0); row('real rate the law reads, annual pp', lag(B['I']) - B['pistar'], qs, 4.0)
            row('output gap, %', B['Y'], qs)
            row('house-price level, simulated', np.cumsum(B['p']), qs)
            for n, a in B['pl'].items(): row('  leg: ' + n, np.cumsum(a), qs)
            row('dwelling investment, simulated', x, qs)
            for n, a in B['X'].items(): row('  leg: ' + n, a, qs)


if __name__ == '__main__':
    which = sys.argv[2:] or ['1', '2', '3']
    if '1' in which: read1()
    if '2' in which: read2()
    if '3' in which: read3()
