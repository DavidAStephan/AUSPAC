#!/usr/bin/env python3
"""dev_patch_inv_f1.py -- Tier D patch, programme A3 group INV, finding 1 (spec specs/a3/INV.md section F1).

The two investment companion ("hat") laws read AU_YHAT_NM(-1), a filter of demand GROWTH with persistence au_rho_ynm 0.3. This patch puts
the LEVEL market output gap G = AU_YHAT_NM_DEM/au_w_qn_nm (log non-mining market output less its potential; fraction class, the same object
as the hours hat AU_L_HAT since review row 3.1) in its place, with a weight inv_f1_w on the level gap and (1 - inv_f1_w) left on the old
object (inv_f1_w = 0 reproduces the record exactly: the null control).

ENV
  INV_F1_LAWS  both (default) | ib (business-investment hat AU_IB_NM_HAT only) | ih (dwelling hat AU_IH_HAT only)
               | state (re-define the live AU_YHAT_NM itself as G: every reader moves, incl. the R0/HY expectation vectors and AU_PQ_HAT)
  INV_F1_W     weight on the level gap, default 1 (a dial for the W3e margin; 'state' requires 1)
  INV_F1_S     smoothing of the level gap inside the hat:
                 own (default) = the hat's own partial adjustment (rho_ib_aux_w 0.694 / au_ih_hat_rho 0.699): an object swap only
                 0             = unsmoothed: the hat's output part equals G(-1) exactly (the device of the hours hat, R375 'gapt' / row 3.1:
                                 quasi-difference G(-1) - rho*G(-2), so that HAT - G(-1) = rho*(HAT(-1) - G(-2)) for that part)
                 a number s in (0,1) = G smoothed at s: new state AU_INV_YLS_IB / AU_INV_YLS_IH = s*own(-1) + (1-s)*G(-1), read in the hat as
                                 (YLS - rho*YLS(-1)), so the hat's output part equals YLS. NEEDS AUSPAC_SCRATCH_ZERO_FILL=1 (no dbase history).
                 s = rho reproduces 'own' and s = 0 reproduces '0' exactly.
No unit bridge: G, AU_YHAT_NM and the hats are all fraction class (log gaps). The no-shock path moves (the market gap's no-shock path is
small since the rebase but not zero, and the hats' history was built on the old object); the dev tier reads deviations from the variant's
own no-shock path. The h vectors are NOT re-minted (the R0 expectation still forecasts the old hat law: Check N's class, see the spec).
Usage: python3 dev_patch_inv_f1.py <joint.mod>   (or through dev_patch_inv.py)"""
import os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import inv_common as C

G = 'AU_YHAT_NM_DEM(-1)/au_w_qn_nm'
G2 = '(AU_YHAT_NM_DEM(-1)-%s*AU_YHAT_NM_DEM(-2))/au_w_qn_nm'

IB_OLD = 'AU_IB_NM_HAT =  rho_ib_aux_w*AU_IB_NM_HAT(-1)+(1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)+res_b_ibhat;'
IH_OLD_Y = 'AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)'
IH_LINE_START = 'AU_IH_HAT =  au_ih_hat_rho*AU_IH_HAT(-1)+(bc_w_qn_m*AU_QM_GAP(-1)+'
ST_OLD = 'AU_YHAT_NM =  au_rho_ynm*AU_YHAT_NM(-1)+AU_EPS_Q+AU_YHAT_DOM-diff(log(AU_IB_M))*au_ldsh_ibm;'


def apply(t, joint):
    laws = os.environ.get('INV_F1_LAWS', 'both').strip() or 'both'
    assert laws in ('both', 'ib', 'ih', 'state'), 'INV F1: INV_F1_LAWS must be both, ib, ih or state (got %r)' % laws
    w = C.envf('INV_F1_W', 1.0)
    assert 0.0 <= w <= 1.0, 'INV F1: INV_F1_W must lie in [0, 1]'
    sraw = os.environ.get('INV_F1_S', 'own').strip() or 'own'
    if sraw == 'own':
        mode, s = 'own', None
    else:
        s = float(sraw); assert 0.0 <= s < 1.0, 'INV F1: INV_F1_S must be own or a number in [0, 1)'
        mode = 'qd' if s == 0.0 else 'state_s'
    assert 'inv_f1_w' not in t, 'INV F1: the joint already carries inv_f1_w (applied twice?)'
    params = [('inv_f1_w', repr(w), 'A3 INV F1 (Tier D): weight on the LEVEL market gap AU_YHAT_NM_DEM/au_w_qn_nm in the hat law(s) (0 = the record)')]
    newvars = []
    if laws == 'state':
        assert w == 1.0 and mode == 'own', 'INV F1: INV_F1_LAWS=state takes no weight or smoothing (INV_F1_W=1, INV_F1_S unset)'
        C.once(t, ST_OLD, 'F1 state')
        t = t.replace(ST_OLD, 'AU_YHAT_NM =  inv_f1_w*AU_YHAT_NM_DEM/au_w_qn_nm+(1-inv_f1_w)*(au_rho_ynm*AU_YHAT_NM(-1)+AU_YHAT_DOM-diff(log(AU_IB_M))*au_ldsh_ibm)+AU_EPS_Q;')
        print('INV F1 [state]: AU_YHAT_NM re-defined as the level market gap AU_YHAT_NM_DEM/au_w_qn_nm (+AU_EPS_Q); every reader moves')
    if laws in ('both', 'ib'):
        C.once(t, IB_OLD, 'F1 ib hat')
        if mode == 'own':
            new = ('AU_IB_NM_HAT =  rho_ib_aux_w*AU_IB_NM_HAT(-1)+(1-rho_ib_aux_w)*((1-inv_f1_w)*AU_YHAT_NM(-1)+inv_f1_w*%s'
                   '+AU_RKB_GAP(-1)*sigma_nm_w)+res_b_ibhat;' % G)
        else:
            lev = ('inv_f1_w*' + G2 % 'rho_ib_aux_w') if mode == 'qd' else 'inv_f1_w*(AU_INV_YLS_IB-rho_ib_aux_w*AU_INV_YLS_IB(-1))'
            new = ('AU_IB_NM_HAT =  rho_ib_aux_w*AU_IB_NM_HAT(-1)+(1-rho_ib_aux_w)*((1-inv_f1_w)*AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)'
                   '+%s+res_b_ibhat;' % lev)
        t = t.replace(IB_OLD, new)
        if mode == 'state_s':
            t = t.replace(new, new + "\n\n\t[blockname='',name='AU_INV_YLS_IB']\n\tAU_INV_YLS_IB =  inv_f1_s*AU_INV_YLS_IB(-1)+(1-inv_f1_s)*%s;" % G)
            newvars.append('AU_INV_YLS_IB')
        print('INV F1 [ib, %s]: AU_IB_NM_HAT reads the level market gap at weight %g' % (mode, w))
    if laws in ('both', 'ih'):
        ln = C.line_of(t, 'AU_IH_HAT', 'F1 ih hat')
        assert ln.startswith('\t' + IH_LINE_START) and ln.count(IH_OLD_Y) == 1, 'INV F1: the AU_IH_HAT line changed shape: ' + ln[:160]
        rho_h, y_h = C.param_value(t, 'au_ih_hat_rho'), C.param_value(t, 'au_ih_hat_y')
        if mode == 'own':
            new = ln.replace(IH_OLD_Y, '((1-inv_f1_w)*AU_YHAT_NM(-1)+inv_f1_w*%s)*(bc_w_qn_nm+bc_w_qn_ag)' % G)
        else:
            # the quasi-difference device needs a unit long-run weight on the output bracket: au_ih_hat_y == 1 - au_ih_hat_rho
            assert abs(rho_h + y_h - 1.0) < 1e-12, 'INV F1: au_ih_hat_rho + au_ih_hat_y = %r, not 1 -- the qd/state form would change the long-run weight' % (rho_h + y_h)
            lev = (G2 % 'au_ih_hat_rho') if mode == 'qd' else '(AU_INV_YLS_IH-au_ih_hat_rho*AU_INV_YLS_IH(-1))'
            new = ln.replace(IH_OLD_Y, '(1-inv_f1_w)*AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)')
            new = new[:-1] + '+inv_f1_w*(bc_w_qn_nm+bc_w_qn_ag)*' + lev + ';'
        t = t.replace(ln, new)
        if mode == 'state_s':
            t = t.replace(new, new + "\n\n\t[blockname='',name='AU_INV_YLS_IH']\n\tAU_INV_YLS_IH =  inv_f1_s*AU_INV_YLS_IH(-1)+(1-inv_f1_s)*%s;" % G)
            newvars.append('AU_INV_YLS_IH')
        print('INV F1 [ih, %s]: AU_IH_HAT reads the level market gap at weight %g (au_ih_hat_rho %g, au_ih_hat_y %g)' % (mode, w, rho_h, y_h))
    if mode == 'state_s':
        params.append(('inv_f1_s', repr(s), 'A3 INV F1 (Tier D): smoothing of the level gap inside the hat (own rho reproduces the object swap)'))
        for v in newvars:
            t = C.declare_var(t, v, 'F1')
        print('INV F1: new state(s) %s -- run with AUSPAC_SCRATCH_ZERO_FILL=1' % ', '.join(newvars))
    t = C.declare_params(t, [p[0] for p in params], 'F1')
    t = C.assign_params(t, params, 'F1')
    print('INV F1: done (laws %s, weight %g, smoothing %s)' % (laws, w, sraw))
    return t


if __name__ == '__main__':
    p = sys.argv[1]
    t = apply(open(p, encoding='utf-8').read(), p)
    C.write(p, t, 'INV F1')
