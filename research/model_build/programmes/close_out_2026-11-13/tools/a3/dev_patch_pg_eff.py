#!/usr/bin/env python3
"""dev_patch_pg_eff.py -- Tier D patch, row PG (the principal, 2026-11-21: "reopen r110. we cant have any deflator growing<>2.5% in the
long-run, check FR-BDF maybe for their equation"; register 1.-1197 for the finding).

The public price law (joint, name AU_PI_G) passes public-wage inflation through with no productivity offset:
    AU_PI_G = au_rho_pg*AU_PI_G(-1) + au_alpha_pg*(AU_PI_W_NMK - au_prod_pub) + (1-au_rho_pg-au_alpha_pg)*100*diff(log(AU_PQ_NM)) + res
with au_prod_pub at zero, so the public deflator outruns every other price by au_alpha_pg times trend productivity growth for ever
(Baumol, kept by R110). FR-BDF (wp736 eq 92) reads the EFFICIENT wage:
    pi_G,t = 0.54*(pi_W,t-1 - d ebar_t-1) + (1 - 0.54)*pibar_t-1 + eps
so in the long run pi_W - d ebar = pibar and the public deflator grows with the others. ECB-BASE (section 3, appendix B.3) makes the
public consumption deflator a function of the public wage AND government-sector productivity.

  PG_FORM=record  no change (the NULL CONTROL): asserts the anchor and writes the file back
  PG_FORM=eff     (default) the efficient wage: AU_PI_W_NMK - au_prod_pub - pg_eff_on*100*diff(AU_PROD_LAB)
AU_PROD_LAB (AU_EFF_L + AU_LSUP_L - AU_NSUP_L, exogenous legs) is the trend the wage law itself grows with (AU_PQ_O, AU_RW_L).
Units: AU_PI_W_NMK and AU_PI_G are PERCENT a quarter, AU_PROD_LAB a FRACTION-class log level: the x100 is visible.
Not in Tier D: the block's history residual and its estimation frame (auspac/blocks/prices.m rows SP.H2b and DF (2)) still carry the
old law, so the launch residual is the old one; the landing form changes prices.mod and prices.m.
ENV  PG_FORM  record|eff (default eff);  PG_EFF_ON  the switch's value (default 1)
Usage: python3 dev_patch_pg_eff.py <joint.mod>      (DEV_PATCH of auspac/run_dev.sh)"""
import os, sys
sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
import inv_common as C

OLD = 'au_alpha_pg*(AU_PI_W_NMK-au_prod_pub)'
NEW = 'au_alpha_pg*(AU_PI_W_NMK-au_prod_pub-pg_eff_on*100*diff(AU_PROD_LAB))'


def apply(t):
    form = (os.environ.get('PG_FORM', '') or 'eff').strip()
    assert form in ('record', 'eff'), 'PG: PG_FORM must be record or eff'
    ln = C.line_of(t, 'AU_PI_G', 'PG'); C.once(ln, OLD, 'PG (the wage term)'); C.once(t, ln, 'PG (the AU_PI_G line)')
    C.line_of(t, 'AU_PROD_LAB', 'PG (the trend)')
    assert 'pg_eff_on' not in t, 'PG: the joint already carries pg_eff_on (applied twice?)'
    if form == 'record':
        print('PG: form record -- the law is unchanged (null control); AU_PI_G: %s' % ln.strip()[:200]); return t
    on = C.envf('PG_EFF_ON', 1.0)
    new = ln.replace(OLD, NEW); assert new.count('(') == new.count(')'), 'PG: unbalanced AU_PI_G line'
    t = t.replace(ln, new)
    t = C.declare_params(t, ['pg_eff_on'], 'PG')
    t = C.assign_params(t, [('pg_eff_on', repr(on), 'row PG (Tier D): 1 = the public price law reads the efficient wage (FR-BDF wp736 eq 92)')], 'PG')
    print('PG: done (form eff, switch %g); AU_PI_G now: %s' % (on, C.line_of(t, 'AU_PI_G', 'PG').strip()))
    return t


if __name__ == '__main__':
    p = sys.argv[1]
    t = apply(open(p, encoding='utf-8').read())
    C.write(p, t, 'PG')
