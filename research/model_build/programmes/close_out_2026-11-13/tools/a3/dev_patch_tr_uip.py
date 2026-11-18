#!/usr/bin/env python3
"""dev_patch_tr_uip.py -- Tier D patch, programme A3 group TR, finding 11 (audit 3, C X1; spec specs/a3/TRADE.md section X1).

R0's UIP present value AU_PV_I_UIP (joint [name='AU_PV_I_UIP']; source auspac/blocks/financial.mod:556-571, history financial.m:565-619) is the
frozen reference's belief-companion literal pv_i_uip (archive/au_pac.mod:2864), minted by archive/aux/build_pv_var.m:62-82 as
    h = wt*e_i'(I - beta*Phi)^-1*Phi  -  wt*e_us'((I - beta*Phi)^-1 - I),   beta = beta_uip = 0.92, wt = 1 - beta = 0.08,
with e_us = (alpha_i_us on pi_us_gap, beta_i_us on yhat_us) = (0.5, 0.5) and the companion's US block (archive/aux/aux_consumption.mod:54, 198-201)
    yhat_us   = 0.8954*yhat_us(-1)                          (the belief posterior, = the live AU_BS_YHAT_US law)
    pi_us_gap = 0.6529*pi_us_gap(-1) + 0.0131*yhat_us(-1)
in which yhat_us is a FRACTION (the reference's US rule i_us = ibar_us + 0.5*pi_us_gap(-1) + 0.5*yhat_us(-1), au_pac.mod:3339, read a fraction gap).
The dd port carries the state in PERCENT with a /100 bridge (AU_BS_YHAT_US(-1)/100*0.042706705601). Row RV2.2 (R354, register 1.-1050/-1054) made
the LIVE US rule and Phillips curve read the PERCENT gap with no bridge (AU_I_US = ... + au_beta_i_us*AU_YHAT_US(-1); AU_PI_US_GAP = ... +
au_kappa_pi_us*AU_YHAT_US(-1)), i.e. 100x the reference's US response, but left this literal on the reference's fraction rule.

The US block is triangular and exogenous to the domestic states, so the yhat_us loading splits EXACTLY into
    L_dom (the domestic belief rows' response to yhat_us, untouched by RV2.2, FRACTION-gap loading)  and
    L_us  = -wt*[a*M12 + b*(M22 - 1)],  M22 = 1/(1-beta*rho_b),  M12 = beta*kappa/((1-beta*lam_pi)(1-beta*rho_b)),  a = alpha_i_us, b = beta_i_us,
and the pi_us_gap loading is -wt*a*beta*lam_pi/(1-beta*lam_pi) with no domestic part. This script RECOMPUTES the pi_us_gap loading from the live
parameters and ASSERTS it reproduces the literal's -0.060167279357 to 1e-9 (the decomposition's control), then L_us, then L_dom = literal - L_us.
Re-minted on the LIVE rule (percent gap, no bridge), the loading on AU_BS_YHAT_US(-1) is L_dom/100 + L_us (L_us now per PERCENT of gap).

  TR_UIP_MODE = remint (default) | null | drop100 | struct
    remint   AU_BS_YHAT_US(-1)/100*au_tr_uip_dom + au_tr_uip_us*AU_BS_YHAT_US(-1); au_tr_uip_us = L_us (live rule, belief AR 0.8954)
    null     the same split with au_tr_uip_us = L_us/100 (the reference's fraction rule): ALGEBRAICALLY the record -- a control for the split;
             the Tier D panel must read 0 change (to solver tolerance) on every arm
    drop100  the naive fix, the whole literal without its /100 (-0.0427*AU_BS_YHAT_US(-1)): WRONG (it scales the domestic leg by 100 too);
             kept only so the main session can show the difference
    struct   remint with the US leg at the STRUCTURAL AR au_lambda_q_us (0.8057) in place of the belief 0.8954 -- a sensitivity only (the state it
             multiplies still decays at 0.8954, so this is not a consistent mint)
  TR_UIP_SCALE multiplies au_tr_uip_us (default 1; for a sweep).
R0 only: build_joint_mce.m:268-278 replaces this equation by the forward PV in MCE and HY, so the patch moves nothing there. The NO-SHOCK path in R0
moves (AU_BS_YHAT_US launches at the last data value of the US gap and decays at 0.8954), so the tier's deviations are against the variant's own
no-shock path; no class arm shocks the US gap, so every class cell is expected unchanged up to the nonlinearity of the moved no-shock path.
Usage (run_dev.sh DEV_PATCH, or tr_ws_run.sh TR_PATCH): python3 dev_patch_tr_uip.py <joint.mod>"""
import os, re, sys

p = sys.argv[1]; t = open(p, encoding='utf-8').read()
mode = os.environ.get('TR_UIP_MODE', 'remint'); assert mode in ('remint', 'null', 'drop100', 'struct'), 'TR_UIP_MODE: remint|null|drop100|struct'
scale = float(os.environ.get('TR_UIP_SCALE', '1'))

def pval(name):
    m = re.findall(r'(?m)^%s\s*=\s*([-+0-9.eE]+)\s*;' % re.escape(name), t)
    assert len(m) == 1, 'TR UIP: %s has %d numeric assignment lines' % (name, len(m)); return float(m[0])

# premises, from the equations' own text (RV2.2's percent-gap US rule; the belief law; the literal's two US loadings and its weight)
assert t.count('AU_I_US =  AU_IBAR_US+AU_PI_US_GAP(-1)*au_alpha_i_us+AU_YHAT_US(-1)*au_beta_i_us+res_AU_I_US;') == 1, 'TR UIP: the live US rule changed'
assert t.count('AU_PI_US_GAP =  AU_PI_US_GAP(-1)*au_lambda_pi_us+au_kappa_pi_us*AU_YHAT_US(-1)+res_AU_PI_US_GAP;') == 1, 'TR UIP: the US Phillips curve changed'
assert t.count('AU_BS_YHAT_US =  AU_BS_YHAT_US(-1)*0.8954+res_bs_yhat_us;') == 1, 'TR UIP: the belief US-gap law is no longer AR 0.8954'
L = re.findall(r'(?m)^\tAU_PV_I_UIP =  (.*);$', t); assert len(L) == 1, 'TR UIP: AU_PV_I_UIP equation not found once'
old = '-AU_BS_YHAT_US(-1)/100*0.042706705601'
assert t.count(old) == 1 and old in L[0], 'TR UIP: the anchor %s is not once, inside AU_PV_I_UIP' % old
assert L[0].startswith('(-0.080000000000)*(AU_I_US-AU_IBAR_US)+'), 'TR UIP: the realised term is not -(1-0.92)*(AU_I_US-AU_IBAR_US)'
assert '-0.060167279357*AU_PI_US_GAP(-1)' in L[0], 'TR UIP: the pi_us_gap loading changed'

beta, wt, rho_b = 0.92, 0.08, 0.8954
a, b = pval('au_alpha_i_us'), pval('au_beta_i_us'); lam, kap = pval('au_lambda_pi_us'), pval('au_kappa_pi_us')
assert (a, b, lam, kap) == (0.5, 0.5, 0.6529, 0.0131), 'TR UIP: the US block is no longer the companion''s (0.5, 0.5, 0.6529, 0.0131): re-derive'
def us_leg(rho):
    M22 = 1 / (1 - beta * rho); M12 = beta * kap / ((1 - beta * lam) * (1 - beta * rho)); return -wt * (a * M12 + b * (M22 - 1))
L_pi = -wt * a * (beta * lam / (1 - beta * lam))
assert abs(L_pi - (-0.060167279357)) < 1e-9, 'TR UIP: the decomposition does not reproduce the pi_us_gap loading (%.12f)' % L_pi
L_us = us_leg(rho_b); L_dom = -0.042706705601 - L_us     # both per unit of the FRACTION gap (the reference's state)
print('TR UIP: control pi_us_gap loading %.12f = literal -0.060167279357; US leg %.12f + domestic leg %.12f = -0.042706705601 (per unit fraction gap)' % (L_pi, L_us, L_dom))
if mode == 'drop100':
    new = '-AU_BS_YHAT_US(-1)*0.042706705601'; us = None
else:
    us = {'remint': L_us, 'null': L_us / 100, 'struct': us_leg(pval('au_lambda_q_us'))}[mode] * scale
    new = '+AU_BS_YHAT_US(-1)/100*au_tr_uip_dom+au_tr_uip_us*AU_BS_YHAT_US(-1)'
    t, n = re.subn(r'(?m)^parameters\n', 'parameters\n\tau_tr_uip_dom\n\tau_tr_uip_us\n', t, count=1); assert n == 1
    t, n = re.subn(r'(?m)^model;', ('au_tr_uip_dom = %.12f;   // A3 TR X1 (Tier D): the domestic leg of the US-gap loading, per unit FRACTION gap (the /100 stays)\n'
                                     'au_tr_uip_us = %.12f;   // A3 TR X1 (Tier D, mode %s): the US-rule leg, per unit PERCENT gap (RV2.2 rule, no bridge)\nmodel;')
                    % (L_dom, us, mode), t, count=1); assert n == 1
t = t.replace(old, new)
open(p, 'w', encoding='utf-8').write(t)
eff = -0.042706705601 / 100 if mode == 'null' else (-0.042706705601 if mode == 'drop100' else L_dom / 100 + us)
print('TR UIP patch (%s): %s -> %s; loading per 1 %% belief US gap %+.6f (record %+.6f, x%.1f)' % (mode, old, new, eff, -0.042706705601 / 100, eff / (-0.042706705601 / 100)))
