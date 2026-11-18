#!/usr/bin/env python3
"""dev_patch_inv_f2.py -- Tier D patch, programme A3 group INV, finding 2 (spec specs/a3/INV.md section F2).

Non-mining business capital AU_KB_NM has no stock term: the target is a flow target and the host's Tobin-q pull au_binv_kacc*AU_Q_GAP(-1)
is wired at 0 (R242/R248). Row IHK's device for dwellings, carried to business capital: a stock term in the TARGET (not the host).

ENV
  INV_F2_FORM   pure (default) : AU_IB_NM_TARGET += -inv_f2_psi*(log(AU_KB_NM(-1)) - AU_ELS_L(-1) - inv_f2_ref)
                                 the stock over the efficiency-labour trend the target scales on (row IHK's object). LONG RUN: it also scales
                                 down the stock's response to a PERMANENT user-cost change by 1/(1+psi) (spec, algebra F2.3).
                q              : AU_IB_NM_TARGET += +inv_f2_psi*AU_Q_GAP(-1), the existing gap AU_Q_GAP = AU_ELS_L - au_theta_kq*AU_RKB_GAP/
                                 au_uc_k_ss - log(AU_KB_NM) - au_q_gap_launch: the stock against the DESIRED stock. With au_theta_kq =
                                 sigma/(1 - phi*s_K) the long-run user-cost elasticity is left unchanged (phi from finding 3; 0.8255 = the
                                 ported theta_kq = sigma/(1-alpha) fits phi = 1; sigma 0.5366 fits phi = 0).
  INV_F2_PSI    the target loading psi (default 1.0; sweep 0.35 / 1.0 / 1.5; 0 = the record, the null control)
  INV_F2_REF    pure form only: the reference (a constant in Tier D); default = the dbase's last finite log(AU_KB_NM) - AU_ELS_L
  INV_F2_THETA  q form only: rewrites au_theta_kq (AU_Q_GAP's only reader is this term and the zero-loaded host term) and re-centres
                au_q_gap_launch on the dbase's last finite quarter, as business_inv.m does.
Units: log K and AU_ELS_L are fraction class; AU_RKB_GAP is percent per quarter and /au_uc_k_ss is its visible bridge (P67C), already in
AU_Q_GAP. The no-shock path moves (a constant reference, not the landing form's X_AU_KBREF filled from the no-shock path); the dev tier
reads deviations from the variant's own no-shock path. The stock term is not a member of the belief companion, so the R0/HY expectation
does not see it (as row IHK); MCE's PE_MCE recursion on the composite target does.
Usage: python3 dev_patch_inv_f2.py <joint.mod>   (or through dev_patch_inv.py)"""
import os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import inv_common as C


def apply(t, joint):
    form = os.environ.get('INV_F2_FORM', 'pure').strip() or 'pure'
    assert form in ('pure', 'q'), 'INV F2: INV_F2_FORM must be pure or q (got %r)' % form
    psi = C.envf('INV_F2_PSI', 1.0)
    assert psi >= 0.0, 'INV F2: INV_F2_PSI must be >= 0 (a stock ABOVE its reference lowers the target)'
    assert 'inv_f2_psi' not in t, 'INV F2: the joint already carries inv_f2_psi (applied twice?)'
    assert C.param_value(t, 'au_binv_kacc') == 0.0, 'INV F2: au_binv_kacc is not 0 in the joint -- the host q-pull would double the stock term'
    params = [('inv_f2_psi', repr(psi), 'A3 INV F2 (Tier D): the business-investment target loading on the capital stock (0 = the record)')]
    if form == 'pure':
        ref = os.environ.get('INV_F2_REF', '').strip()
        if ref == '':
            import numpy as np
            S, init, p = C.dbase_series(joint, ['AU_KB_NM', 'AU_ELS_L'])
            i, v = C.last_finite(np.log(S['AU_KB_NM']) - S['AU_ELS_L'])
            ref = repr(v); print('INV F2: inv_f2_ref = log(AU_KB_NM) - AU_ELS_L at dbase row %d (start %s) = %s (%s)' % (i, init, ref, p))
        params.append(('inv_f2_ref', ref, 'A3 INV F2 (Tier D): the stock reference, a constant (the landing form: X_AU_KBREF)'))
        t, ln = C.append_term(t, 'AU_IB_NM_TARGET', '-inv_f2_psi*(log(AU_KB_NM(-1))-AU_ELS_L(-1)-inv_f2_ref)', 'F2')
    else:
        th = os.environ.get('INV_F2_THETA', '').strip()
        if th != '':
            import numpy as np
            th = float(th); assert 0.0 <= th < 2.0, 'INV F2: INV_F2_THETA out of range'
            S, init, p = C.dbase_series(joint, ['AU_KB_NM', 'AU_ELS_L', 'AU_RKB_GAP'])
            uc = C.param_value(t, 'au_uc_k_ss')
            i, q0 = C.last_finite(S['AU_ELS_L'] - th*S['AU_RKB_GAP']/uc - np.log(S['AU_KB_NM']))
            print('INV F2: au_theta_kq %s -> %r; au_q_gap_launch %s -> %r (dbase row %d)' % (C.param_value(t, 'au_theta_kq'), th, C.param_value(t, 'au_q_gap_launch'), q0, i))
            t = C.set_param(t, 'au_theta_kq', repr(th), 'F2'); t = C.set_param(t, 'au_q_gap_launch', repr(q0), 'F2')
        t, ln = C.append_term(t, 'AU_IB_NM_TARGET', '+inv_f2_psi*AU_Q_GAP(-1)', 'F2')
    t = C.declare_params(t, [p[0] for p in params], 'F2')
    t = C.assign_params(t, params, 'F2')
    print('INV F2: done (form %s, psi %g); AU_IB_NM_TARGET now: %s' % (form, psi, C.line_of(t, 'AU_IB_NM_TARGET', 'F2').strip()))
    return t


if __name__ == '__main__':
    p = sys.argv[1]
    t = apply(open(p, encoding='utf-8').read(), p)
    C.write(p, t, 'INV F2')
