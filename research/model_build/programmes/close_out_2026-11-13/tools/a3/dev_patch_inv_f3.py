#!/usr/bin/env python3
"""dev_patch_inv_f3.py -- Tier D patch, programme A3 group INV, finding 3 (spec specs/a3/INV.md section F3).

The business-investment target scales on trend labour AU_ELS_L, which carries no capital; FR-BDF (eq 63 / 2026 eq 44) and ECB-BASE / ECB-MC
(K* = S^K*Y/UC) scale on output, which does. This patch adds the CAPITAL part of non-mining market potential, in deviation form (row KD's
device), so that the scale becomes AU_ELS_L + phi*(capital contribution):

  INV_F3_OBJ=k (default)  : + inv_f3_phi*( CESK(-1) - inv_f3_ref ),
                            CESK = au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*
                                   (log(AU_KB_NM)-AU_ELS_L-au_ces_kl0_nm)))
                            = AU_QN_NM_L's CES term on the non-mining capital stock (without its market-heads leg and world-demand capacity leg)
  INV_F3_OBJ=qn           : + inv_f3_phi*( AU_QN_NM_L(-1) - AU_ELS_L(-1) - inv_f3_ref ), the whole of market potential less trend labour
                            (adds the market-heads share leg and the world-demand capacity leg to the scale)
  INV_F3_PHI   phi, default 1 (the references' unit scale on output; 0 = the record, the null control)
  INV_F3_SITE  O (default: AU_IB_NM_O, so the R0/HY expectation's diff(AU_IB_NM_O(-1)) and the growth-neutrality term read its changes, as a
               scale component; the brief's site) | TARGET (AU_IB_NM_TARGET, invisible to the R0/HY expectation, as row IHK's term)
  INV_F3_REF   the reference (a constant in Tier D); default = the object's value on the dbase's last finite quarter
LONG RUN (spec F3.3): the stock's elasticity to a permanent user-cost change becomes sigma/(1 - phi*s_K) (0.83 at phi 1, s_K 0.35, against
0.54), and any long-run wedge between investment and its target is multiplied by 1/(1 - phi*s_K) (1.55). Units: all fraction class (logs).
The no-shock path moves (a constant reference; the landing form is X_AU_KNMREF filled from the all-terms-off no-shock path, as X_AU_KDREF).
Usage: python3 dev_patch_inv_f3.py <joint.mod>   (or through dev_patch_inv.py)"""
import os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import inv_common as C

CESK = ('au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*'
        '(log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_ces_kl0_nm)))')


def apply(t, joint):
    obj = os.environ.get('INV_F3_OBJ', 'k').strip() or 'k'
    site = os.environ.get('INV_F3_SITE', 'O').strip() or 'O'
    assert obj in ('k', 'qn') and site in ('O', 'TARGET'), 'INV F3: INV_F3_OBJ must be k or qn, INV_F3_SITE O or TARGET'
    phi = C.envf('INV_F3_PHI', 1.0)
    assert 0.0 <= phi <= 1.5, 'INV F3: INV_F3_PHI out of range [0, 1.5]'
    assert 'inv_f3_phi' not in t, 'INV F3: the joint already carries inv_f3_phi (applied twice?)'
    # the CES term must still be AU_QN_NM_L's (same parameters, same normalisation)
    qn = C.line_of(t, 'AU_QN_NM_L', 'F3')
    assert 'au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-' in qn and 'au_ces_kl0_nm' in qn, \
        'INV F3: AU_QN_NM_L no longer carries the CES term this patch copies'
    ref = os.environ.get('INV_F3_REF', '').strip()
    if ref == '':
        import numpy as np
        S, init, p = C.dbase_series(joint, ['AU_KB_NM', 'AU_ELS_L', 'AU_QN_NM_L'])
        if obj == 'k':
            sg, al, kl0 = C.param_value(t, 'au_ces_sigma'), C.param_value(t, 'au_ces_alpha'), C.param_value(t, 'au_ces_kl0_nm')
            z = np.log(S['AU_KB_NM']) - S['AU_ELS_L'] - kl0
            x = sg/(sg-1)*np.log(1-al+al*np.exp((sg-1)/sg*z))
            i, v = C.last_finite(x); _, zl = C.last_finite(z)
            sk = al*np.exp((sg-1)/sg*zl)/(1-al+al*np.exp((sg-1)/sg*zl))
            print('INV F3: launch capital share s_K = %.4f (z %.4f; alpha %g, sigma %g)' % (sk, zl, al, sg))
        else:
            i, v = C.last_finite(S['AU_QN_NM_L'] - S['AU_ELS_L'])
        ref = repr(v); print('INV F3: inv_f3_ref (%s) at dbase row %d (start %s) = %s (%s)' % (obj, i, init, ref, p))
    term = ('+inv_f3_phi*(%s-inv_f3_ref)' % CESK) if obj == 'k' else '+inv_f3_phi*(AU_QN_NM_L(-1)-AU_ELS_L(-1)-inv_f3_ref)'
    lhs = 'AU_IB_NM_O' if site == 'O' else 'AU_IB_NM_TARGET'
    t, ln = C.append_term(t, lhs, term, 'F3')
    params = [('inv_f3_phi', repr(phi), 'A3 INV F3 (Tier D): weight on the capital part of market potential in the business-investment scale (0 = the record)'),
              ('inv_f3_ref', ref, 'A3 INV F3 (Tier D): its reference, a constant (the landing form: X_AU_KNMREF)')]
    t = C.declare_params(t, [p[0] for p in params], 'F3')
    t = C.assign_params(t, params, 'F3')
    print('INV F3: done (object %s, site %s, phi %g); %s now: %s' % (obj, site, phi, lhs, C.line_of(t, lhs, 'F3').strip()))
    return t


if __name__ == '__main__':
    p = sys.argv[1]
    t = apply(open(p, encoding='utf-8').read(), p)
    C.write(p, t, 'INV F3')
