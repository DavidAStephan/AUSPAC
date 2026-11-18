#!/usr/bin/env python3
"""dev_patch_pr_gst.py -- Tier D patch, programme A3 group PR, finding 12 (price part; audit 3 part D finding 7; spec specs/a3/PR.md F12).

The consumption deflator law (joint, name AU_PI_C) reads the GST rate gap as a LEVEL in an inflation equation:
    AU_PI_C = ... + AU_TAU_GST_GAP*100*au_pc_gst + au_b_ecm_pc*( IO sector-content target - AU_P_C_L - ... - au_pc_lvl0 ) + ...
so a sustained gap g raises the price LEVEL by au_pc_gst/au_b_ecm_pc*100*g = 0.05/0.0579 = 0.86 of the tax in the long run and 5 % of it in
the first quarter, while AU_TLS_N books the whole gap on nominal consumption (+AU_TAU_GST_GAP*AU_EN_C): the rest comes out of market value
added, the residual (AU_VN_NM). FR-BDF (wp736 eq 78; 2026 update p.57) models the deflator EXCLUDING VAT and adds the tax by the identity
P_C+vat = (1 + tau_C)*P_C: pass-through 1 on impact and in the long run.

  PR_GST_FORM=record  no change in the law (the NULL CONTROL); the patch only asserts its anchors and writes the file back unchanged
  PR_GST_FORM=lvl     (default) the gap moves INTO the level the error correction closes on, and the impact term becomes a change:
      AU_PI_C = ... + pr_gst_sr*100*(diff(AU_TAU_GST_GAP) - au_pc_rho*diff(AU_TAU_GST_GAP(-1)))
                    + au_b_ecm_pc*( ... - au_pc_lvl0 + pr_gst_lr*100*AU_TAU_GST_GAP(-1) ) + ...
      Long run: AU_P_C_L moves by pr_gst_lr*100*g BY CONSTRUCTION (the EC gap is zero there). Impact: pr_gst_sr*100*g in the quarter; the
      quasi-difference (au_pc_rho, the law's own lag) stops the own lag from carrying the impact on, so pr_gst_sr = pr_gst_lr reproduces
      FR-BDF's identity exactly (a level step, no overshoot, the EC idle); pr_gst_sr < pr_gst_lr leaves the rest to the EC (au_b_ecm_pc).
ENV  PR_GST_LR  the long-run pass-through (default 1.0: by the model's accounting, see spec F12.4; 1/(1 - tau_C) about 1.1 is the exact
                tax-inclusive-base value, 1 the first-order one, as FR-BDF's (1 + tau) identity)
     PR_GST_SR  the impact pass-through (default = PR_GST_LR, the FR-BDF identity; the data test pr_gst_t0.m estimates it)
     PR_GST_QD  1 (default) quasi-difference the impact term on au_pc_rho; 0 = plain difference
Units: AU_TAU_GST_GAP is a FRACTION (revenue over nominal consumption, within-regime gap); AU_PI_C %/q and AU_P_C_L are PERCENT: the x100 is
visible. The no-shock path moves slightly (the launch gap, 0.0014, decays at au_tau_gst_rho 0.9 and the level now follows it); the landing
form is a re-estimation of prices.m ROW DF (3a), spec F12.4.
Usage: python3 dev_patch_pr_gst.py <joint.mod>      (DEV_PATCH of auspac/run_dev.sh)"""
import os, sys
sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
import inv_common as C

OLD_SR = '+AU_TAU_GST_GAP*100*au_pc_gst+au_b_ecm_pc*('
OLD_EC = '-AU_P_C_L(-1)-AU_P_STAR_L(-1)-au_pc_lvl0)'


def apply(t):
    form = (os.environ.get('PR_GST_FORM', '') or 'lvl').strip()
    assert form in ('record', 'lvl'), 'PR GST: PR_GST_FORM must be record or lvl'
    ln = C.line_of(t, 'AU_PI_C', 'PR GST')
    C.once(ln, OLD_SR, 'PR GST (impact term)'); C.once(ln, OLD_EC, 'PR GST (EC bracket end)')
    C.once(t, ln, 'PR GST (the AU_PI_C line)')
    assert 'pr_gst_lr' not in t, 'PR GST: the joint already carries pr_gst_lr (applied twice?)'
    if form == 'record':
        print('PR GST: form record -- the law is unchanged (null control); AU_PI_C: %s' % ln.strip()[:160])
        return t
    lr = C.envf('PR_GST_LR', 1.0)
    sr = C.envf('PR_GST_SR', lr)
    qd = (os.environ.get('PR_GST_QD', '') or '1').strip()
    assert qd in ('0', '1'), 'PR GST: PR_GST_QD must be 0 or 1'
    assert 0.0 <= lr <= 1.5 and 0.0 <= sr <= 1.5, 'PR GST: pass-through out of range [0, 1.5]'
    dterm = '(diff(AU_TAU_GST_GAP)-au_pc_rho*diff(AU_TAU_GST_GAP(-1)))' if qd == '1' else 'diff(AU_TAU_GST_GAP)'
    new = ln.replace(OLD_SR, '+pr_gst_sr*100*%s+au_b_ecm_pc*(' % dterm)
    new = new.replace(OLD_EC, '-AU_P_C_L(-1)-AU_P_STAR_L(-1)-au_pc_lvl0+pr_gst_lr*100*AU_TAU_GST_GAP(-1))')
    assert new.count('(') == new.count(')'), 'PR GST: unbalanced AU_PI_C line'
    assert 'au_pc_gst' not in new, 'PR GST: the old level loading is still read'
    t = t.replace(ln, new)
    params = [('pr_gst_lr', repr(lr), 'A3 PR F12 (Tier D): long-run GST pass-through into the consumption deflator level (inside the EC level)'),
              ('pr_gst_sr', repr(sr), 'A3 PR F12 (Tier D): impact GST pass-through (%s change)' % ('quasi-differenced' if qd == '1' else 'plain'))]
    t = C.declare_params(t, [p[0] for p in params], 'PR GST')
    t = C.assign_params(t, params, 'PR GST')
    print('PR GST: done (form lvl, LR %g, impact %g, quasi-difference %s); au_pc_gst is no longer read' % (lr, sr, qd))
    print('PR GST: AU_PI_C now: %s' % C.line_of(t, 'AU_PI_C', 'PR GST').strip())
    return t


if __name__ == '__main__':
    p = sys.argv[1]
    t = apply(open(p, encoding='utf-8').read())
    C.write(p, t, 'PR GST')
