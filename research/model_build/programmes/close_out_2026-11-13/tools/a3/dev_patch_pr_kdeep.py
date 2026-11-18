#!/usr/bin/env python3
"""dev_patch_pr_kdeep.py -- Tier D patch, programme A3 group PR, finding 6 (spec specs/a3/PR.md section F6).

The market VA price target (joint, name AU_PQ_O) is  log(AU_W) + c0 - AU_PROD_LAB - au_kd_on*AU_KDEEP(-1),  AU_KDEEP = AU_YSTAR_L - AU_ELS_L -
X_AU_KDREF: WHOLE-economy potential per efficiency unit of labour (CES on AU_K = AU_KB + AU_KH, dwellings 39 %, mining and farm 16 %) at
coefficient 1. The labour FOC of the model's own CES (the dual price frontier, FR-BDF wp736 eq 38 / 2026 eq 4) gives
    p* = c0 + w - a - (1/sigma)*(y - e),    a = AU_PROD_LAB, (y - e) = the MARKET sector's output per efficiency unit of labour,
so this patch separates the two departures:
  PR_KD_FORM=whole      the record's object at PR_KD_C (default 1): the NULL CONTROL (identical model when PR_KD_C = 1)
  PR_KD_FORM=wholedual  the record's object at 1/sigma: the COEFFICIENT departure alone
  PR_KD_FORM=mkt1       the market object at 1: the CAPITAL-OBJECT departure alone
  PR_KD_FORM=mktdual    the market object at 1/sigma (the preferred fix; default)
The market object is AU_QN_NM_L's own CES term (copied from the live AU_QN_NM_L line, asserted), i.e. market potential less its efficiency-
labour part (AU_ELS_L + the market-heads leg) and less its world-demand capacity add-on (au_kappa_xq*...), less au_ces_gamma_l:
    MKTCES = au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-ELS'-au_ces_kl0_nm)))
In Tier D its reference is a constant (pr_kd_ref, default its value on the dbase's last finite quarter), so the no-shock path MOVES; the
landing form re-points X_AU_KDREF (apply_review_rows.m ROW KD: equation + history fill; auspac_baseline.m: the all-terms-off fill).
Units: all fraction class (log levels); the coefficient is a pure number.
ENV  PR_KD_FORM  whole|wholedual|mkt1|mktdual (default mktdual)
     PR_KD_C     overrides the coefficient (any form)
     PR_KD_REF   overrides the market reference (mkt forms)
     PR_WITH_INV 1 = first apply programme A3 group INV's patches to the same joint (INV_PATCHES, default f2,f3, and its INV_* variables),
                 because the market object inherits AU_KB_NM's slow convergence (INV finding 2) -- see spec F6.5
Usage: python3 dev_patch_pr_kdeep.py <joint.mod>      (DEV_PATCH of auspac/run_dev.sh)"""
import importlib, os, re, sys
sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
import inv_common as C

TGT_OLD = 'AU_PQ_O =  res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*AU_KDEEP(-1);'
TGT_NEW = 'AU_PQ_O =  res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*pr_kd_c*AU_KDEEP(-1);'
KD_OLD = 'AU_KDEEP =  AU_YSTAR_L-AU_ELS_L-X_AU_KDREF;'
CES_HEAD = 'au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-'
CES_TAIL = '-au_ces_kl0_nm)))'


def market_ces(t):
    """The CES term of the live AU_QN_NM_L line, verbatim (contemporaneous, as AU_QN_NM_L carries it)."""
    qn = C.line_of(t, 'AU_QN_NM_L', 'PR KD')
    C.once(qn, CES_HEAD, 'PR KD (AU_QN_NM_L CES head)')
    i0 = qn.index(CES_HEAD); i1 = qn.index(CES_TAIL, i0) + len(CES_TAIL)
    ces = qn[i0:i1]
    assert qn[i1:].startswith('+au_kappa_xq*('), 'PR KD: AU_QN_NM_L no longer ends CES + world-demand add-on: %s' % qn[i1:i1 + 40]
    assert ces.count('(') == ces.count(')'), 'PR KD: unbalanced CES term %s' % ces
    els = ces[len(CES_HEAD):-len(CES_TAIL)]
    assert 'AU_ELS_L' in els and 'au_gm_on' in els, 'PR KD: the CES term no longer reads ELS plus the market-heads leg: %s' % els
    return ces, qn


def market_ref(t, joint):
    """MKTCES on the dbase's last finite quarter (lags as the equation reads them), and a control that ELS' + gamma + MKTCES + the
    world-demand add-on reproduces the dbase's AU_QN_NM_L there."""
    import numpy as np
    S, init, p = C.dbase_series(joint, ['AU_KB_NM', 'AU_ELS_L', 'AU_NSTAR_MKT_L', 'AU_NSTAR_L', 'X_AU_NMSREF', 'AU_QN_NM_L', 'AU_WDR_DD', 'AU_WDR_CAP'])
    v = lambda n: C.param_value(t, n)
    sg, al, kl0, gm, gl, kx, ch = v('au_ces_sigma'), v('au_ces_alpha'), v('au_ces_kl0_nm'), v('au_gm_on'), v('au_ces_gamma_l'), v('au_kappa_xq'), v('au_chi_wdrcap')
    lag = lambda x: np.r_[np.nan, x[:-1]]
    elsp = S['AU_ELS_L'] + gm*(lag(S['AU_NSTAR_MKT_L']) - lag(S['AU_NSTAR_L']) - S['X_AU_NMSREF'])
    z = np.log(S['AU_KB_NM']) - elsp - kl0
    ces = sg/(sg - 1)*np.log(1 - al + al*np.exp((sg - 1)/sg*z))
    i, ref = C.last_finite(ces)
    sk = al*np.exp((sg - 1)/sg*z[i])/(1 - al + al*np.exp((sg - 1)/sg*z[i]))
    qn = elsp + gl + ces + kx*(S['AU_WDR_DD']*(1 - ch) + S['AU_WDR_CAP']*ch)
    if np.isfinite(qn[i]) and np.isfinite(S['AU_QN_NM_L'][i]):
        d = abs(qn[i] - S['AU_QN_NM_L'][i])
        print('PR KD: control -- rebuilt AU_QN_NM_L on dbase row %d minus the dbase series = %.2e' % (i, d))
        assert d < 1e-8, 'PR KD: the CES reconstruction does not reproduce the dbase AU_QN_NM_L (%.3e): the reference would be off' % d
    print('PR KD: market capital share at launch s_K = %.5f (z %.5f); pr_kd_ref = %r (dbase row %d, start %s, %s)' % (sk, z[i], ref, i, init, p))
    return repr(ref)


def apply(t, joint):
    form = (os.environ.get('PR_KD_FORM', '') or 'mktdual').strip()
    assert form in ('whole', 'wholedual', 'mkt1', 'mktdual'), 'PR KD: PR_KD_FORM must be whole, wholedual, mkt1 or mktdual'
    assert 'pr_kd_c' not in t, 'PR KD: the joint already carries pr_kd_c (applied twice?)'
    C.once(t, TGT_OLD, 'PR KD (target)'); C.once(t, KD_OLD, 'PR KD (AU_KDEEP)')
    sg = C.param_value(t, 'au_ces_sigma'); assert 0.0 < sg < 1.0, 'PR KD: au_ces_sigma %g outside (0,1)' % sg
    c = 1.0/sg if form in ('wholedual', 'mktdual') else 1.0
    if os.environ.get('PR_KD_C', '').strip():
        c = float(os.environ['PR_KD_C'])
    assert 0.0 <= c <= 3.0, 'PR KD: coefficient %g out of range [0, 3]' % c
    t = t.replace(TGT_OLD, TGT_NEW)
    params = [('pr_kd_c', repr(c), 'A3 PR F6 (Tier D): coefficient on capital deepening in the price target (1 = record; 1/au_ces_sigma = the CES dual)')]
    if form.startswith('mkt'):
        ces, _ = market_ces(t)
        ref = os.environ.get('PR_KD_REF', '').strip() or market_ref(t, joint)
        t = t.replace(KD_OLD, 'AU_KDEEP =  %s-pr_kd_ref+pr_kd_zero*X_AU_KDREF;' % ces)   # the reference exogenous stays READ at a zero PARAMETER (Dynare refuses an unused varexo and folds a literal 0* away)
        params.append(('pr_kd_zero', '0', 'A3 PR F6 (Tier D): keeps X_AU_KDREF read'))
        params.append(('pr_kd_ref', ref, 'A3 PR F6 (Tier D): the market CES term on the dbase launch quarter (landing form: X_AU_KDREF re-pointed)'))
    t = C.declare_params(t, [p[0] for p in params], 'PR KD')
    t = C.assign_params(t, params, 'PR KD')
    for lhs in ('AU_PQ_O', 'AU_KDEEP'):
        ln = C.line_of(t, lhs, 'PR KD'); assert ln.count('(') == ln.count(')'), 'PR KD: unbalanced %s' % lhs
        print('PR KD: %s now: %s' % (lhs, ln.strip()))
    print('PR KD: done (form %s, coefficient %.6f; 1/sigma = %.6f)' % (form, c, 1.0/sg))
    return t


if __name__ == '__main__':
    p = sys.argv[1]
    t = open(p, encoding='utf-8').read()
    if os.environ.get('PR_WITH_INV', '').strip() == '1':
        sel = [s.strip() for s in (os.environ.get('INV_PATCHES') or 'f2,f3').split(',') if s.strip()]
        assert sel and all(s in ('f1', 'f2', 'f3') for s in sel), 'PR KD: INV_PATCHES must list f1, f2, f3'
        for s in ('f1', 'f2', 'f3'):
            if s in sel:
                t = importlib.import_module('dev_patch_inv_' + s).apply(t, p)
        print('PR KD: INV patches applied first (%s)' % ','.join(sel))
    t = apply(t, p)
    C.write(p, t, 'PR KD')
