#!/usr/bin/env python3
"""review 2026-11-29 F02: the US policy rule satisfies the Taylor principle (au_alpha_i_us 0.5 -> 1.5).

Run as: python3 F02.py <path to a joint .mod>   (edits the generated joint text in place)

AU_I_US = AU_IBAR_US + au_alpha_i_us*AU_PI_US_GAP(-1) + au_beta_i_us*AU_YHAT_US(-1) + res (both rates %/q, the
US output gap in percent). AU_IBAR_US is the NOMINAL anchor (it does not move with the inflation gap), so the
loading on the inflation gap is the whole nominal response: at the ported 0.5 the US real rate FALLS by half the
inflation gap, and the expected real spread AU_PV_FRB RISES on a US inflation shock (the Australian dollar
appreciates). The 0.5 is Taylor's (1993) coefficient on the inflation gap with the one-for-one inflation term
dropped: i = r* + pi + 0.5*(pi - pi*) + 0.5*y is ibar + 1.5*(pi - pi*) + 0.5*y. IMPOSED (theory target), disclosed:
row USR's static regression on the funds rate gives -0.085 (NW t -0.78), which supports neither value.

Every literal minted on the rule's inflation loading is re-derived (beta 0.92, lambda = au_lambda_pi_us 0.6529,
kappa = au_kappa_pi_us 0.0131, belief US-gap root 0.8954; the forward regimes read the rule itself):
  AU_PV_FRB    AU_PI_US_GAP      (lambda - 0.92*alpha)/(1 - 0.92*lambda)                  +0.483056704697 -> -1.820790720503
  AU_PV_FRB    AU_BS_YHAT_US     - (alpha - 0.5)*0.92^2*kappa/((1-0.92*lambda)(1-0.92*0.8954)) per PERCENT of gap
                                 (the live rule's units, row RV2.2) = -0.157553504293, i.e. -15.7553504293 on the /100 form
  AU_PV_I_UIP  AU_PI_US_GAP(-1)  -0.08*alpha*(1/(1-0.92*lambda) - 1)                      -0.060167279357 -> -0.180501838070
  AU_PV_I_UIP  AU_BS_YHAT_US(-1) au_uip_us_x is an expression in au_alpha_i_us (row UIP): it follows the parameter.
"""
import re, sys

p = sys.argv[1]
t = open(p).read()
B, LAM, KAP, RHO, A0, A1 = 0.92, 0.6529, 0.0131, 0.8954, 0.5, 1.5


def once(old, new, what):
    global t
    n = t.count(old)
    assert n == 1, f'F02: expected exactly one "{old}" ({what}), found {n}'
    t = t.replace(old, new)


def line_of(name):
    m = re.findall(r'(?m)^\t' + re.escape(name) + r' =  [^\n]*;$', t)
    assert len(m) == 1, f'F02: expected exactly one {name} equation, found {len(m)}'
    return m[0]


# the derivations hold only on the values they were made on
for nm, v in (('au_lambda_pi_us', LAM), ('au_kappa_pi_us', KAP)):
    m = re.findall(r'(?m)^' + nm + r'\s*=\s*([^;]+);', t)
    assert len(m) == 1 and abs(float(m[0]) - v) < 1e-12, f'F02: {nm} is not the {v} the literals are derived on ({m})'
assert t.count('\tAU_BS_YHAT_US =  AU_BS_YHAT_US(-1)*0.8954+res_bs_yhat_us;') == 1, 'F02: the belief US-gap law is not AR(0.8954)'
assert t.count('\tAU_I_US =  AU_IBAR_US+AU_PI_US_GAP(-1)*au_alpha_i_us+AU_YHAT_US(-1)*au_beta_i_us+res_AU_I_US;') == 1, 'F02: the US rule is not the form the literals are derived on'
# CONTROL: the formulas reproduce the stored literals at the ported 0.5
f_frb = lambda a: (LAM - B * a) / (1 - B * LAM)
f_uip = lambda a: -0.08 * a * (1 / (1 - B * LAM) - 1)
f_y = lambda a: -(a - A0) * B * B * KAP / ((1 - B * LAM) * (1 - B * RHO))
assert abs(f_frb(A0) - 0.483056704697) < 5e-13 and abs(f_uip(A0) + 0.060167279357) < 5e-13, 'F02: CONTROL failed, the formulas do not reproduce the stored literals at 0.5'

# 1. the rule's inflation loading
once('\nau_alpha_i_us = 0.5;', '\nau_alpha_i_us = 1.5;   // review 2026-11-29 F02: IMPOSED, the Taylor principle (ibar is the nominal anchor, so 1.5 = 1 + 0.5; ported 0.5 let the US real rate fall when US inflation rose)', 'the assignment')

# 2. AU_PV_FRB: the two loadings minted on the rule's inflation coefficient
frb = line_of('AU_PV_FRB')
assert frb.count('+0.483056704697*AU_PI_US_GAP') == 1 and frb.count('-2.037272256055*AU_BS_YHAT_US/100') == 1, 'F02: AU_PV_FRB does not carry the two US loadings once each'
new_pi = f'{f_frb(A1):+.12f}*AU_PI_US_GAP'
new_y = f'{-2.037272256055 + 100 * f_y(A1):+.12f}*AU_BS_YHAT_US/100'   # the increment is per PERCENT of gap (live rule, row RV2.2): *100 onto the /100 form
frb2 = frb.replace('+0.483056704697*AU_PI_US_GAP', new_pi).replace('-2.037272256055*AU_BS_YHAT_US/100', new_y)
once(frb, frb2, 'the AU_PV_FRB equation')
once("\t[blockname='',name='AU_PV_FRB']\n",
     "\t// review 2026-11-29 F02: the US legs re-derived on au_alpha_i_us 1.5: AU_PI_US_GAP (lambda-0.92*alpha)/(1-0.92*lambda) = %+.12f (was +0.483056704697); AU_BS_YHAT_US/100 the stored -2.037272256055 plus 100*(-(alpha-0.5)*0.92^2*kappa/((1-0.92*lambda)*(1-0.92*0.8954))) = %+.12f (the *100 puts a per-percent loading on the /100 form)\n\t[blockname='',name='AU_PV_FRB']\n" % (f_frb(A1), 100 * f_y(A1)),
     'the AU_PV_FRB tag')

# 3. AU_PV_I_UIP: the lagged US inflation-gap loading (its US output-gap leg, au_uip_us_x, is an expression in au_alpha_i_us)
uip = line_of('AU_PV_I_UIP')
assert uip.count('-0.060167279357*AU_PI_US_GAP(-1)') == 1, 'F02: AU_PV_I_UIP does not carry the US inflation-gap loading once'
once(uip, uip.replace('-0.060167279357*AU_PI_US_GAP(-1)', f'{f_uip(A1):+.12f}*AU_PI_US_GAP(-1)'), 'the AU_PV_I_UIP equation')
once("\t[blockname='',name='AU_PV_I_UIP']\n",
     "\t// review 2026-11-29 F02: the US inflation-gap loading re-derived on au_alpha_i_us 1.5: -0.08*alpha*(1/(1-0.92*lambda)-1) = %+.12f (was -0.060167279357)\n\t[blockname='',name='AU_PV_I_UIP']\n" % f_uip(A1),
     'the AU_PV_I_UIP tag')
assert len(re.findall(r'(?m)^au_uip_us_x = [^\n]*au_alpha_i_us\*', t)) == 1, 'F02: au_uip_us_x no longer reads au_alpha_i_us'
# nothing else in the joint may hold a literal minted on the rule: the rule's rate is read by exactly these equations
readers = sorted(set(re.findall(r'(?m)^\t(\w+) =  [^\n]*AU_I_US\b', t)))
assert readers == ['AU_I_US', 'AU_PV_FRB', 'AU_PV_I_UIP', 'AU_SPR'], f'F02: the equations reading AU_I_US changed: {readers}'
open(p, 'w').write(t)
print(f'F02: au_alpha_i_us 0.5 -> 1.5; AU_PV_FRB {new_pi}, {new_y}; AU_PV_I_UIP {f_uip(A1):+.12f}*AU_PI_US_GAP(-1)')
