#!/usr/bin/env python3
"""check_ca_account.py -- CHECK CA, the external-account identity guard (programme CO, CO8 spec step E5, row CO8.E1). Promoted from the draft
research/model_build/programmes/close_out_2026-11-13/tools/check_ca_draft.py. READS auspac/probes/ca_account_dump.csv (auspac/probes/ca_account_probe.m, run by
auspac/run_sector_probe.sh after io_account_probe), the compiled parameters and the generated joints; RUNS NOTHING, WRITES NOTHING.

USAGE   python3 auspac/aux/check_ca_account.py [dump.csv] [--root REPO] [--s4-wall] [--report]
        python3 auspac/aux/check_ca_account.py --selftest                 (synthetic dump built here; no repo dump needed)
EXIT    0 PASS, 1 FAIL, 2 NOT MEASURED (S0 failed: never a pass). The last printed line is the verdict, 'CHECK CA: ...'.

INPUT FORMAT (written by ca_account_probe.m, the Check IOA layout):
    line 1   '# ca_account_probe | <timestamp> | T=<T> | model_md5=<md5 of auspac/model/consumption_joint.mod>'
    line 2   'arm,q,<column>,<column>,...'        (comment lines start with '#'; q = 1..T; one row per arm and quarter, %.17g)
    last     '# CA ACCOUNT PROBE: DONE'
  arms     base, eps_i, eps_c, eps_s, eps_pibar_au, eps_tot_perm, eps_pbulk   (every non-base arm is a one-quarter-1 impulse or a level shift
           that starts at q=1, so all lagged values at q=0 are IDENTICAL across arms: the deviations d(.) at q=0 are taken as 0)
  columns  AU_NFA_GDP AU_TB_EFF AU_TBN_GDP AU_EN_X AU_EN_M AU_YEN AU_INC_OUT_GAP AU_GOS_M AU_VN_M AU_REV_RES_GAP AU_GOS_DIST AU_S_GAP AU_S_BAR
           AU_CA_GAP AU_B_ROW res_AU_NFA_GDP res_AU_INC_OUT_GAP X_AU_TBNREF       (always)
           AU_OWN_GAP AU_OWN_N X_AU_OWNREF                                         (required once row CO8.E1 is in the compiled object: au_own_on)
           AU_P_IB_L AU_P_STAR_L AU_PADJ_IB AU_KM_L_LAG                            (required once row C2 is in the compiled object: au_owd_on, register §1.-1179;
                                                                                   AU_KM_L_LAG is AU_KM_L one quarter earlier, so q=1 carries the launch stock)
  The spec's E3 'live interest' leg needs AU_I10Y_GAP and AU_PITAR_DEV, which its column list omits: S3 prints that leg as NOT IN DUMP.
PARAMETERS are read from <root>/auspac/aux/auspac_model_object.json (theta, chi, i_ss, tp_ss, v, phi, cit, roy, g_y, pi_ss); nothing is typed
here except NFA_MU (the E3 mean, a spec constant, used in a REPORT line only) and the walls (CO8 spec E5; NOT calibrated on a live control run yet: a wall that fails on the
first landing run must be read against the solver tolerance of the backward simulation (dynatol.f 1e-9) before it is called a model defect).

LEGS  (levels, % of quarterly GDP; N = AU_NFA_GDP, chi_i = chi*(i_ss+tp_ss)/100, rho_N = 1 - theta + chi_i)
  model   N_q = TB_EFF_q + (1-theta) N_{q-1} - INC_OUT_q + v (S_GAP_q - S_GAP_{q-1}) + res_NFA_q
  INC_OUT = OWN_part - chi_i N_{q-1} + res_INC_OUT       => OWN_part := INC_OUT + chi_i N_{q-1} - res_INC_OUT (read from the dump, any model)
  S1  levels: the model equation, every arm, q >= 2 (N_0 is not in the dump); residual walls 1e-10.  res_NFA and res_INC_OUT identical across arms (1e-12)
  S2  deviations: d(N_q) - rho_N d(N_{q-1}) - d(TBN*_q) + d(OWN_q) - v d(dS_GAP_q) [- v d(dS_BAR_q) if au_vb_on is compiled]  (wall 1e-8)
      TBN* = 100 (EN_X - EN_M)/YEN   and   OWN* = 100 phi ((1-cit) (GOS_M_q - DEP_q)/YEN_q - roy VN_M_{q-1}/YEN_{q-1})  recomputed from the DUMPED $ LEVELS.
      ROW C2 (register §1.-1179): DEP_q = au_owd_on * au_delta_k_m * exp(KM_L_{q-1} + (P_IB_L_q + P_STAR_L_q + PADJ_IB_q)/100), mining depreciation at the
      business-investment price; 0 before the row. The first run after the row failed S2 by 7.7e-02 on the OLD formula: the guard, not the model.
      OWN_q is OWN* once au_own_on is compiled (the substance); before E1 it is the model's own owners' leg (OWN_part) and the departure
      d(OWN_part) - d(OWN*) is PRINTED (REPORT).
  S3  decomposition at Q4/Q20/Q120/Q200 (REPORT), S4 shares (REPORT; WALL with --s4-wall, i.e. after E6), S5 equation text R0 = MCE = HY,
  S6  negative control: S2 with phi*1.01 must FAIL (needs E1; before E1 phi does not enter S2). S6b (ADDITION, not in the spec): v*1.01 must FAIL.
      S6c (row C2): S2 with the depreciation term dropped must FAIL.
      ROW CT (register §1.-1181): once au_cti_on is compiled the owners also pay their share of a change in company tax,
      OWN* -= 100 au_cti_on au_w_bG_cit (TAU_CIT_GAP - X_AU_CITREF) (1 - GOS_DIST/(GOS_DIST + phi GOS_M)); the dump then carries AU_TAU_CIT_GAP, X_AU_CITREF and a
      seventh arm, eps_cit (a company-tax impulse), the only arm on which the term moves. S6d: S2 without the term must FAIL.
      ROW NR (register §1.-1203): the valuation leg reads the change of the WHOLE real exchange rate, v (d S_GAP + d S_BAR). The row has no switch, so E2 is
      read from the compiled equation (the AU_NFA_GDP line of the joint model names AU_S_BAR) as well as from au_vb_on; S1 and S2 then carry the S_BAR leg.
      The first run after the row failed S1 by 9.3e-04 and S2 by 9.2e-01 on the OLD formula: the guard, not the model. S6e: S2 without the leg must FAIL.
STATED LIMIT: S2 proves the bookkeeping, not the shares' values (phi, cit, roy), and not the theta flow's economics (CO8 spec E5)."""
import csv, collections, hashlib, json, math, os, re, subprocess, sys
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))      # auspac/aux/ -> auspac/ -> repo

S1_WALL, RES_WALL, S2_WALL, S4_WALL = 1e-10, 1e-12, 1e-8, 1e-8        # CO8 spec E5 (S1, S2); S4 = spec 'wall 1e-8'
NFA_MU = -197.9                                                         # CO8 spec 1.2/E3: sample mean of -NIIP/GDP; report line only
ARMS = ['base', 'eps_i', 'eps_c', 'eps_s', 'eps_pibar_au', 'eps_tot_perm', 'eps_pbulk']
COLS = ['AU_NFA_GDP', 'AU_TB_EFF', 'AU_TBN_GDP', 'AU_EN_X', 'AU_EN_M', 'AU_YEN', 'AU_INC_OUT_GAP', 'AU_GOS_M', 'AU_VN_M', 'AU_REV_RES_GAP', 'AU_GOS_DIST',
        'AU_S_GAP', 'AU_S_BAR', 'AU_CA_GAP', 'AU_B_ROW', 'res_AU_NFA_GDP', 'res_AU_INC_OUT_GAP', 'X_AU_TBNREF']
COLS_E1 = ['AU_OWN_GAP', 'AU_OWN_N', 'X_AU_OWNREF']
COLS_C2 = ['AU_P_IB_L', 'AU_P_STAR_L', 'AU_PADJ_IB', 'AU_KM_L_LAG']
COLS_CT = ['AU_TAU_CIT_GAP', 'X_AU_CITREF']
EQNS = ['AU_NFA_GDP', 'AU_INC_OUT_GAP', 'AU_OWN_GAP', 'AU_OWN_N', 'AU_TB_EFF', 'AU_CA_GAP']
DONE = '# CA ACCOUNT PROBE: DONE'


def load(path):
    """-> (comment/raw lines, {arm: {col: [values by q=1..T]}})"""
    t = open(path, encoding='utf-8').read().splitlines(); D = collections.OrderedDict(); H = None; rows = collections.defaultdict(list)
    for r in csv.reader(l for l in t if l and not l.startswith('#')):
        if r[0] == 'arm': H = r[2:]; continue
        rows[r[0]].append((int(r[1]), dict(zip(H, map(float, r[2:])))))
    for arm, rs in rows.items():
        rs.sort(key=lambda z: z[0]); qs = [q for q, _ in rs]
        if qs != list(range(1, len(qs) + 1)): raise ValueError('arm %s: quarters are not 1..T consecutive' % arm)
        D[arm] = {c: [d[c] for _, d in rs] for c in H}
    return t, D


def params(obj):
    p = {x['name']: x['value'] for x in obj['param']}
    P = dict(theta=p['au_theta_nfa'], chi=p['au_chi_nfa_i'], iss=p['au_i_ss'], tpss=p['au_tp_ss'], v=p['au_nfa_reval'], phi=p['au_phi_fo'],
             cit=p['au_chi_cit_gos'], roy=p['au_chi_roy_vn'], gy=p['au_g_y'], piss=p['au_pi_ss'], e1='au_own_on' in p, e2='au_vb_on' in p)
    P['chi_i'] = P['chi'] * (P['iss'] + P['tpss']) / 100; P['rho'] = 1 - P['theta'] + P['chi_i']
    P['owd'] = p.get('au_owd_on', 0.0); P['dkm'] = p.get('au_delta_k_m', 0.0); P['c2'] = 'au_owd_on' in p     # ROW C2 (register §1.-1179)
    P['cti'] = p.get('au_cti_on', 0.0); P['wcit'] = p.get('au_w_bG_cit', 0.0); P['ct'] = 'au_cti_on' in p    # ROW CT (register §1.-1181)
    return P


# ---- the stock-flow identity, from arrays (importable) -------------------------------------------------------------------------------------
lag = lambda x: [0.0] + x[:-1]                        # value at q-1, for the deviations (q=0 deviation = 0)
lagv = lambda x: [None] + x[:-1]                      # value at q-1 for LEVELS (q=1 unavailable)
dev = lambda a, b: [u - w for u, w in zip(a, b)]


def s1_levels_residual(NFA, TB_EFF, INC_OUT, S_GAP, res_NFA, P, S_BAR=None):
    """N_q - [TB_EFF_q + (1-theta) N_{q-1} - INC_OUT_q + v (S_q - S_{q-1}) + res_q], q = 2..T (list of T-1 residuals). S = S_GAP, plus S_BAR once E2 (row NR)."""
    if P.get('e2') and S_BAR is not None: S_GAP = [g + s for g, s in zip(S_GAP, S_BAR)]
    return [NFA[q] - (TB_EFF[q] + (1 - P['theta']) * NFA[q - 1] - INC_OUT[q] + P['v'] * (S_GAP[q] - S_GAP[q - 1]) + res_NFA[q]) for q in range(1, len(NFA))]


def tbn_star(x): return [100 * (a - b) / y for a, b, y in zip(x['AU_EN_X'], x['AU_EN_M'], x['AU_YEN'])]


def dep_m(x, P, owd=None):
    """ROW C2: mining depreciation in $ at the business-investment price, owd * delta_k_m * exp(KM_L_{q-1} + (P_IB_L + P_STAR_L + PADJ_IB)_q/100); zeros before the row."""
    owd = P.get('owd', 0.0) if owd is None else owd
    if not P.get('c2') or not owd: return [0.0] * len(x['AU_GOS_M'])
    return [owd * P['dkm'] * math.exp(k + (a + s + j) / 100) for k, a, s, j in zip(x['AU_KM_L_LAG'], x['AU_P_IB_L'], x['AU_P_STAR_L'], x['AU_PADJ_IB'])]


def arms_of(P): return ARMS + (['eps_cit'] if P.get('ct') else [])


def own_star(x, P, phi=None, owd=None, cti=None):
    """100 phi ((1-cit) (GOS_M_q - DEP_q)/YEN_q - roy VN_M_{q-1}/YEN_{q-1}); the q=0 ratio is set to the q=1 value's lag-free stand-in 0 and ONLY used inside deviations,
    where it cancels because q=0 is common to every arm (the caller subtracts base)."""
    phi = P['phi'] if phi is None else phi
    g = [(m - d) / y for m, d, y in zip(x['AU_GOS_M'], dep_m(x, P, owd), x['AU_YEN'])]; vl = [None] + [m / y for m, y in zip(x['AU_VN_M'][:-1], x['AU_YEN'][:-1])]
    own = [100 * phi * ((1 - P['cit']) * g[q] - P['roy'] * (vl[q] if vl[q] is not None else 0.0)) for q in range(len(g))]
    cti = P.get('cti', 0.0) if cti is None else cti
    if P.get('ct') and cti:     # ROW CT: the foreign owners' share of a change in company tax (the resident share is paid out of property income)
        own = [o - 100 * cti * P['wcit'] * (c - r) * (1 - d / (d + P['phi'] * m)) for o, c, r, d, m in zip(own, x['AU_TAU_CIT_GAP'], x['X_AU_CITREF'], x['AU_GOS_DIST'], x['AU_GOS_M'])]
    return own


def owner_part_model(x, P):
    """the model's own owners' leg: INC_OUT_q + chi_i N_{q-1} - res_INC_OUT_q (q=1: N_0 is common, so it is set 0 and cancels in deviations)."""
    nl = lag(x['AU_NFA_GDP']); return [x['AU_INC_OUT_GAP'][q] + P['chi_i'] * nl[q] - x['res_AU_INC_OUT_GAP'][q] for q in range(len(nl))]


def s2_residual(x, b, P, e1, phi=None, v=None, owd=None, cti=None, vb=True):
    """d(N_q) - rho d(N_{q-1}) - d(TBN*_q) + d(OWN_q) - v d(dS_GAP_q) [- v d(dS_BAR_q) if E2]. The q=1 lags are common to all arms (deviation 0)."""
    v = P['v'] if v is None else v
    dN = dev(x['AU_NFA_GDP'], b['AU_NFA_GDP']); dTB = dev(tbn_star(x), tbn_star(b))
    own = (lambda z: own_star(z, P, phi, owd, cti)) if e1 else (lambda z: owner_part_model(z, P)); dOWN = dev(own(x), own(b))
    dS = dev(x['AU_S_GAP'], b['AU_S_GAP']); ddS = [dS[q] - (dS[q - 1] if q else 0.0) for q in range(len(dS))]
    out = [dN[q] - P['rho'] * (dN[q - 1] if q else 0.0) - dTB[q] + dOWN[q] - v * ddS[q] for q in range(len(dN))]
    if P['e2'] and vb:
        dB = dev(x['AU_S_BAR'], b['AU_S_BAR']); out = [o - v * (dB[q] - (dB[q - 1] if q else 0.0)) for q, o in enumerate(out)]
    return out


def s4_residual(x, b, P):
    """d(OWN*) + d(REV_RES_GAP) + (1-phi) d(100((1-cit)G - roy V')) + phi (1-cit) d(100 DEP/YEN) - d(100 G): zero iff the claims sum to the mining surplus
    share. The fourth claim (row C2) is the depreciation allowance on the foreign share, which the owners are no longer paid; 0 before the row."""
    g = lambda z: [m / y for m, y in zip(z['AU_GOS_M'], z['AU_YEN'])]; vl = lambda z: [0.0] + [m / y for m, y in zip(z['AU_VN_M'][:-1], z['AU_YEN'][:-1])]
    dG = dev(g(x), g(b)); dV = dev(vl(x), vl(b)); dOWN = dev(own_star(x, P), own_star(b, P)); dREV = dev(x['AU_REV_RES_GAP'], b['AU_REV_RES_GAP'])
    dp = lambda z: [d / y for d, y in zip(dep_m(z, P), z['AU_YEN'])]; dD = dev(dp(x), dp(b))
    res = [dOWN[q] + dREV[q] + 100 * (1 - P['phi']) * ((1 - P['cit']) * dG[q] - P['roy'] * dV[q]) + 100 * P['phi'] * (1 - P['cit']) * dD[q] - 100 * dG[q] for q in range(len(dG))]
    excess = [100 * (1 - P['phi']) * (P['cit'] * dG[q] + P['roy'] * dV[q]) for q in range(len(dG))]   # what a GROSS resident booking (AU_GOS_DIST, :3634) claims twice
    return res, excess, [100 * dg for dg in dG]


def run(D, P, txt_by_regime=None, s4_wall=False, report=False):
    """-> (exit code, [lines]). D = {arm: {col: [..]}}. S0 (md5, model_facts, DONE) is the caller's job; here only columns/arms are checked."""
    F, L = [], []
    need = COLS + (COLS_E1 if P['e1'] else []) + (COLS_C2 if P.get('c2') else []) + (COLS_CT if P.get('ct') else []); ARMS_ = arms_of(P)
    miss = [(a, c) for a in ARMS_ for c in need if a not in D or c not in D[a]]
    if miss: return 2, ['CHECK CA: NOT MEASURED -- the dump lacks %s' % miss[:6]]
    arms = [a for a in ARMS_ if a != 'base']; b = D['base']; T = len(b['AU_NFA_GDP'])
    # S1
    s1 = max(abs(r) for a in ARMS_ for r in s1_levels_residual(D[a]['AU_NFA_GDP'], D[a]['AU_TB_EFF'], D[a]['AU_INC_OUT_GAP'], D[a]['AU_S_GAP'], D[a]['res_AU_NFA_GDP'], P, D[a]['AU_S_BAR']))
    sr = max(abs(u - w) for a in arms for c in ('res_AU_NFA_GDP', 'res_AU_INC_OUT_GAP') for u, w in zip(D[a][c], b[c]))
    if s1 > S1_WALL: F.append('S1 levels residual %.3e (wall %.0e)' % (s1, S1_WALL))
    if sr > RES_WALL: F.append('S1 a shock moved a residual by %.3e (wall %.0e)' % (sr, RES_WALL))
    # S2
    s2 = {a: s2_residual(D[a], b, P, P['e1']) for a in arms}; S2 = max(abs(r) for a in arms for r in s2[a])
    if S2 > S2_WALL: F.append('S2 deviation residual %.3e (wall %.0e) on %s' % (S2, S2_WALL, max(arms, key=lambda a: max(abs(r) for r in s2[a]))))
    depart = {a: dev(dev(owner_part_model(D[a], P), owner_part_model(b, P)), dev(own_star(D[a], P), own_star(b, P))) for a in arms}
    # S6, S6b negative controls
    if P['e1']:
        S6 = max(abs(r) for a in arms for r in s2_residual(D[a], b, P, True, phi=P['phi'] * 1.01))
        if S6 <= S2_WALL: F.append('S6 the phi*1.01 control reads %.3e, inside the S2 wall' % S6)
    else: S6 = None
    S6b = max(abs(r) for a in arms for r in s2_residual(D[a], b, P, P['e1'], v=P['v'] * 1.01))
    if S6b <= S2_WALL: F.append('S6b the v*1.01 control reads %.3e, inside the S2 wall' % S6b)
    S6c = None
    if P['e1'] and P.get('c2') and P.get('owd'):     # ROW C2: the owners' leg without its depreciation term must not close
        S6c = max(abs(r) for a in arms for r in s2_residual(D[a], b, P, True, owd=0.0))
        if S6c <= S2_WALL: F.append('S6c the no-depreciation control reads %.3e, inside the S2 wall' % S6c)
    S6d = None
    if P['e1'] and P.get('ct') and P.get('cti'):     # ROW CT: the owners' leg without their share of the company-tax change must not close
        S6d = max(abs(r) for a in arms for r in s2_residual(D[a], b, P, True, cti=0.0))
        if S6d <= S2_WALL: F.append('S6d the no-company-tax control reads %.3e, inside the S2 wall' % S6d)
    S6e = None
    if P['e2']:     # ROW NR: the valuation leg without the equilibrium rate's change must not close
        S6e = max(abs(r) for a in arms for r in s2_residual(D[a], b, P, P['e1'], vb=False))
        if S6e <= S2_WALL: F.append('S6e the no-S_BAR-valuation control reads %.3e, inside the S2 wall' % S6e)
    # S4
    s4 = {a: s4_residual(D[a], b, P) for a in ('eps_tot_perm', 'eps_pbulk')}; S4 = max(abs(r) for a in s4 for r in s4[a][0])
    if s4_wall and S4 > S4_WALL: F.append('S4 shares residual %.3e (wall %.0e)' % (S4, S4_WALL))
    # S5
    if txt_by_regime is not None:
        for e in EQNS:
            g = [re.findall(r'^\s*' + e + r' =.*$', t, re.M) for t in txt_by_regime]
            if not g[0] and not any(g[1:]) and e in ('AU_OWN_GAP', 'AU_OWN_N') and not P['e1']: continue     # not built yet
            if not g[0] or g[0] != g[1] or g[0] != g[2]: F.append('S5 %s differs across the regime files (or is missing)' % e)
    if True:        # the report lines are always built; main() prints them in full on --report or a FAIL
        qs = [q for q in (4, 20, 120, 200) if q <= T]; gn = (P['gy'] + P['piss']) / 100
        L += ['CHECK CA -- external-account identity (E5). % of quarterly GDP; d(.) = arm - base; q lags common at q=0', 'rho_N %.6f  chi_i %.6f  theta %.4f  v %.4f  E1 %s  E2 %s' % (P['rho'], P['chi_i'], P['theta'], P['v'], P['e1'], P['e2']), '']
        L.append('S3 decomposition of the one-quarter change of d(NFA) (REPORT): trade | owners | ss-interest | valuation | theta flow (NON-ACCOUNTING) | accounting dilution it stands for | E3 level dilution | E3 live interest')
        for a in arms:
            x = D[a]; tb = dev(tbn_star(x), tbn_star(b)); ow = dev(own_star(x, P), own_star(b, P)); dN = dev(x['AU_NFA_GDP'], b['AU_NFA_GDP']); dS = dev(x['AU_S_GAP'], b['AU_S_GAP'])
            if P['e2']: dS = [u + w for u, w in zip(dS, dev(x['AU_S_BAR'], b['AU_S_BAR']))]     # ROW NR: the valuation column is on the whole rate
            for q in qs:
                i = q - 1; nl = dN[i - 1]; lv = lambda z: (z['AU_NFA_GDP'][i - 1] + NFA_MU) * (math.exp(math.log(z['AU_YEN'][i - 1] / z['AU_YEN'][i]) + gn) - 1)
                L.append('  %-12s Q%-3d %9.4f | %9.4f | %9.4f | %9.4f | %9.4f | %9.4f | %9.4f | NOT IN DUMP' % (a, q, tb[i], -ow[i], P['chi_i'] * nl, P['v'] * (dS[i] - dS[i - 1]), -P['theta'] * nl, -(1 - math.exp(-gn)) * nl, lv(x) - lv(b)))
            L.append('  %-12s d(AU_B_ROW) vs d(AU_CA_GAP), RMS over q: %.4f vs %.4f' % (a, math.sqrt(sum(v * v for v in dev(x['AU_B_ROW'], b['AU_B_ROW'])) / T), math.sqrt(sum(v * v for v in dev(x['AU_CA_GAP'], b['AU_CA_GAP'])) / T)))
        L += ['', 'S2 max |residual| per arm: ' + '  '.join('%s %.2e' % (a, max(abs(r) for r in s2[a])) for a in arms),
              'owners: max |d(owner leg the MODEL books) - d(OWN*)| per arm (%s): ' % ('0 by construction after E1' if P['e1'] else 'the gap object departs, REPORT') + '  '.join('%s %.3f' % (a, max(abs(r) for r in depart[a])) for a in arms), '']
        for a, (res, exc, dg) in s4.items():
            L.append('S4 %-12s identity residual %.2e (%s); gross resident booking claims the tax twice: max |excess| %.4f, max |d(100 GOS_M/YEN)| %.4f' % (a, max(abs(r) for r in res), 'WALL' if s4_wall else 'REPORT', max(abs(e) for e in exc), max(abs(g) for g in dg)))
        L.append('')
    L.append('S6 control phi*1.01: %s; S6b control v*1.01: %.3e; S6c control without mining depreciation (row C2): %s; S6d control without the company-tax share of the owners (row CT): %s; S6e control without the equilibrium rate in the valuation leg (row NR): %s' % ('n/a before E1' if S6 is None else '%.3e' % S6, S6b, 'n/a' if S6c is None else '%.3e' % S6c, 'n/a' if S6d is None else '%.3e' % S6d, 'n/a' if S6e is None else '%.3e' % S6e))
    if F: L.append('CHECK CA: FAIL -- ' + ' ; '.join(F)); return 1, L
    L.append('CHECK CA: PASS -- NFA identity: levels %.1e, deviations %.1e (wall %.0e), %d arms, T=%d; controls fire (%s / %.2e)%s' % (s1, S2, S2_WALL, len(arms), T, 'n/a' if S6 is None else '%.2e' % S6, S6b, '' if P['e1'] else '; owners leg NOT yet on the nominal layer (E1 absent)'))
    return 0, L


def selftest_dump(P, T=60, break_what=None):
    """a synthetic dump that satisfies every identity with E1 live; break_what in {None,'trade','owners','phi'} plants an error."""
    import random; random.seed(7); D = {}; mu_e = [random.uniform(-.2, .2) for _ in range(T)]
    base_paths = None
    for k, a in enumerate(arms_of(P)):
        sh = 0.0 if a == 'base' else 1.0; x = collections.defaultdict(list); N = 98.8; S = 0.0
        for q in range(T):
            ph = math.sin(q / 6.0) * sh
            yen = 750 * math.exp(0.0118 * q + 0.002 * ph); exv = 140 * (1 + 0.01 * q ** .5 + 0.03 * ph); imv = 138 * (1 + 0.008 * q ** .5 - 0.02 * ph)
            gos = 62 * (1 + 0.004 * q + 0.05 * ph * (k % 3)); vn = 68 * (1 + 0.004 * q + 0.04 * ph * (k % 3)); s = -1.5 * ph * (1 if k % 2 else -1); sb = 0.3 * ph
            x['AU_EN_X'].append(exv); x['AU_EN_M'].append(imv); x['AU_YEN'].append(yen); x['AU_GOS_M'].append(gos); x['AU_VN_M'].append(vn); x['AU_S_GAP'].append(s); x['AU_S_BAR'].append(sb)
            x['AU_GOS_DIST'].append(300 + (1 - P['phi']) * gos); x['AU_TAU_CIT_GAP'].append(0.004 + (0.01 * 0.94 ** q if a == 'eps_cit' else 0.0)); x['X_AU_CITREF'].append(0.004)   # ROW CT
            x['AU_KM_L_LAG'].append(math.log(1150.0) + 0.003 * q + 0.01 * ph * (k % 2)); x['AU_P_IB_L'].append(0.5 * ph); x['AU_P_STAR_L'].append(0.6 * q); x['AU_PADJ_IB'].append(0.0)   # ROW C2
        T_ = {c: x[c] for c in x}; tbn = tbn_star(T_); own = own_star(T_, P)
        if break_what == 'trade' and a == 'eps_c': tbn = [t * 1.0001 for t in tbn]
        if break_what == 'phi': own = own_star(T_, P, phi=P['phi'] * 1.01) if a == 'eps_tot_perm' else own
        xtb, xow = 0.3, 1.1
        for q in range(T):
            tbe = tbn[q] - xtb
            inc = own[q] - xow + 0.0 - P['chi_i'] * N + 0.01 * (q % 5 == 0)      # OWN_N - X_ref - chi_i N(-1) + res_INC  (X_ref = xow stands for OWN_GAP+X)
            res_inc = 0.01 * (q % 5 == 0); res_n = 0.05 * mu_e[q]
            Nn = tbe + (1 - P['theta']) * N - inc + P['v'] * (x['AU_S_GAP'][q] - (x['AU_S_GAP'][q - 1] if q else 0.0)) + res_n
            if break_what == 'owners' and a == 'eps_pbulk': Nn += 1e-6
            x['AU_NFA_GDP'].append(Nn); x['AU_TB_EFF'].append(tbe); x['AU_TBN_GDP'].append(tbn[q]); x['AU_INC_OUT_GAP'].append(inc); x['res_AU_NFA_GDP'].append(res_n); x['res_AU_INC_OUT_GAP'].append(res_inc)
            x['X_AU_TBNREF'].append(xtb); x['AU_OWN_N'].append(own[q]); x['AU_OWN_GAP'].append(own[q] - xow); x['X_AU_OWNREF'].append(xow); N = Nn
        g = [m / y for m, y in zip(x['AU_GOS_M'], x['AU_YEN'])]; vl = [0.0] + [m / y for m, y in zip(x['AU_VN_M'][:-1], x['AU_YEN'][:-1])]
        x['AU_REV_RES_GAP'] = [100 * (P['cit'] * (g[q] - .048) + P['roy'] * (vl[q] - .058)) for q in range(T)]
        x['AU_CA_GAP'] = [x['AU_TB_EFF'][q] - x['AU_INC_OUT_GAP'][q] for q in range(T)]; x['AU_B_ROW'] = [-c for c in x['AU_CA_GAP']]
        D[a] = {c: list(v) for c, v in x.items()}
    return D


def main():
    A = sys.argv[1:]; root = REPO
    if '--root' in A: i = A.index('--root'); root = os.path.abspath(A[i + 1]); del A[i:i + 2]
    flags = {f for f in A if f.startswith('--')}; pos = [a for a in A if not a.startswith('--')]
    obj_p = os.path.join(root, 'auspac', 'aux', 'auspac_model_object.json')
    if not os.path.isfile(obj_p): print('CHECK CA: NOT MEASURED -- no model object at %s (pass --root)' % obj_p); return 2
    P = params(json.load(open(obj_p)))
    if '--selftest' in flags:
        rc = 0; P = dict(P, e1=True)   # the live object has no au_own_on yet: the self-test builds the post-E1 world
        for what, want in ((None, 0), ('trade', 1), ('owners', 1), ('phi', 1)):
            r, L = run(selftest_dump(P, break_what=what), P); ok = (r == want); rc |= (not ok)
            print('selftest %-7s -> exit %d (want %d) %s | %s' % (what or 'clean', r, want, 'OK' if ok else 'BAD', L[-1][:110]))
        P0 = dict(P, e1=False); r, L = run(selftest_dump(P), P0); print('selftest pre-E1 reading (owners leg = the model\'s own; departure printed) of the clean dump -> exit %d | %s' % (r, L[-1][:110]))
        print('SELFTEST', 'PASS' if not rc else 'FAIL'); return rc
    if len(pos) > 1: print('usage: check_ca_account.py [dump.csv] [--root R] [--s4-wall] [--report] | --selftest'); return 2
    dump = pos[0] if pos else os.path.join(root, 'auspac', 'probes', 'ca_account_dump.csv')
    if not os.path.isfile(dump): print('CHECK CA: NOT MEASURED -- run zsh auspac/run_sector_probe.sh (no dump at %s)' % dump); return 2
    t, D = load(dump)
    if t[-1] != DONE: print('CHECK CA: NOT MEASURED -- the dump is truncated (no DONE token)'); return 2
    m = re.search(r'model_md5=([0-9a-f]{32})', t[0]); live = hashlib.md5(open(os.path.join(root, 'auspac', 'model', 'consumption_joint.mod'), 'rb').read()).hexdigest()
    if not m or m.group(1) != live: print('CHECK CA: NOT MEASURED -- the dump was made on model %s, the live model is %s' % (m.group(1)[:12] if m else '?', live[:12])); return 2
    mf = subprocess.run([sys.executable, os.path.join(root, 'auspac', 'aux', 'model_facts.py'), '--check'], capture_output=True, text=True)
    if mf.returncode != 0: print('CHECK CA: NOT MEASURED -- model_facts is not fresh: %s' % mf.stdout.strip()[:120]); return 2
    txt = [open(os.path.join(root, 'auspac', 'model', 'consumption_joint%s.mod' % s), encoding='utf-8').read() for s in ('', '_mce', '_hyb')]
    P['e2'] = P['e2'] or bool(re.search(r'^\s*AU_NFA_GDP =.*AU_S_BAR', txt[0], re.M))     # ROW NR: no switch, the compiled equation says which valuation leg is live
    rc, L = run(D, P, txt, s4_wall='--s4-wall' in flags, report='--report' in flags)
    print('\n'.join(L if ('--report' in flags or rc != 0) else L[-2:])); return rc


if __name__ == '__main__':
    sys.exit(main())
