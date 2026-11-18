#!/usr/bin/env python3
"""dev_patch_tr_xres.py -- Tier D patch, programme A3 group TR, finding 4 (audit 3, C T1; spec specs/a3/TRADE.md section T1, option (b)).

Resource exports read no price: joint [name='AU_X_RES'] (source auspac/blocks/exports.mod:258)
    diff(log(AU_X_RES)) = diff(AU_X_RES_O(-1)) + au_xres_a*(diff(AU_X_RES_O) - diff(AU_X_RES_O(-1))) + au_ecm_xres*AU_X_RES_GAP(-1) + res_AU_X_RES
with the target AU_X_RES_O = log((AU_Q_M - AU_XR_M*AU_MN_DOM)/(AU_XR_M*au_mn_xres_c)): mining output not used at home (capacity-driven), and the
reference's own resource-export price elasticity b_xres = 0 ("calibrated 0; insig", archive/au_pac.mod:1576; supply.m:162 asserts it).
This patch adds a SHORT-RUN price term to the law, in the CHANGE of a competitiveness measure (a level term in the target is not admissible: the
target is the supply-use residual, so a permanent wedge would be a permanent inventory flow through AU_BUF_M -> AU_IV_L, joint [name='AU_BUF_M']):
    + au_tr_xres_fx*(P(-k) - P(-k-1)),   P per TR_XRES_VAR, k = TR_XRES_LAG (0 or 1)
  TR_XRES_VAR = rer (default)  P = AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100, the non-resource target's competitiveness measure
                                 (FRACTION; + = foreign price in A$ up = a real depreciation; the non-resource loading au_xnr_gamma is on it)
                rtwi           P = (AU_S_GAP + AU_S_BAR)/100, the real exchange rate (PERCENT -> FRACTION, the visible /100; + = depreciation)
                pcomaud        P = AU_PCOM_AUD_L, the A$ commodity price (FRACTION; a supply response, not a demand one)
  TR_XRES_FX  = the loading (default 0.16 = ECB-MC Table 5's alpha3 magnitude on the change of the relative export price, 0.159-0.165, p. 63;
                ECB-BASE Table D.7 beta2 0.197 on the change of the effective rate, p. 99; neither significant). Expected sign: POSITIVE (a
                depreciation raises resource export volumes). 0 is a null control (must reproduce the record exactly).
With au_ecm_xres 0.72 and au_xres_a 0.88 the law returns exports to the supply-use target within about two quarters, and the difference is held in
mining inventories (AU_BUF_M enters AU_IV_L one for one), so GDP moves only through second-round effects: the patch can show the size of a
SHORT-RUN resource-export price channel, not change the Q8 elasticity. The NO-SHOCK path moves (P moves on the projection), so the tier reads
deviations against the variant's own no-shock path; the landing form would difference P against a reference path (gap form).
Usage (run_dev.sh DEV_PATCH): python3 dev_patch_tr_xres.py <joint.mod>"""
import os, re, sys

p = sys.argv[1]; t = open(p, encoding='utf-8').read()
var = os.environ.get('TR_XRES_VAR', 'rer'); assert var in ('rer', 'rtwi', 'pcomaud'), 'TR_XRES_VAR: rer|rtwi|pcomaud'
lag = int(os.environ.get('TR_XRES_LAG', '0')); assert lag in (0, 1), 'TR_XRES_LAG: 0|1'
fx = float(os.environ.get('TR_XRES_FX', '0.16'))

law = 'diff(log(AU_X_RES)) =  diff(AU_X_RES_O(-1))+au_xres_a*(diff(AU_X_RES_O)-diff(AU_X_RES_O(-1)))+au_ecm_xres*AU_X_RES_GAP(-1)+res_AU_X_RES;'
assert t.count(law) == 1, 'TR XRES: the resource export law is not the record form (once)'
# sign and unit premises, from the equations' text
assert t.count('AU_RER_PQ_GAP =  (AU_PCM_AUD_L-AU_PQ_NM_CYC)/100;') == 1, 'TR XRES: AU_RER_PQ_GAP is no longer (PCM_AUD - PQ_NM_CYC)/100'
assert t.count('AU_PCM_AUD_L =  AU_E_L+AU_PCM_F_L;') == 1, 'TR XRES: AU_PCM_AUD_L is no longer E + PCM_F'
assert re.search(r'(?m)^\tAU_E_L =  AU_E_L\(-1\)\+res_AU_E_L\+AU_S_GAP-AU_S_GAP\(-1\)\+AU_S_BAR-AU_S_BAR\(-1\)', t), 'TR XRES: AU_E_L no longer moves 1:1 with S'
assert t.count('AU_PCOM_AUD_L =  AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W;') == 1, 'TR XRES: AU_PCOM_AUD_L form changed'
assert 'au_xnr_gamma*AU_RER_PQ_GAP' in t, 'TR XRES: the non-resource target no longer reads AU_RER_PQ_GAP'

L = lambda k: '' if k == 0 else '(-%d)' % k
if var == 'rer':
    P = lambda k: 'AU_RER_PQ_GAP' + L(k)
elif var == 'rtwi':
    P = lambda k: '(AU_S_GAP%s+AU_S_BAR%s)/100' % (L(k), L(k))
else:
    P = lambda k: 'AU_PCOM_AUD_L' + L(k)
term = '+au_tr_xres_fx*(%s-%s)' % (P(lag), P(lag + 1))
t = t.replace(law, law.replace('+res_AU_X_RES;', term + '+res_AU_X_RES;'))
t, n = re.subn(r'(?m)^parameters\n', 'parameters\n\tau_tr_xres_fx\n', t, count=1); assert n == 1
t, n = re.subn(r'(?m)^model;', 'au_tr_xres_fx = %.10g;   // A3 TR T1(b) (Tier D): short-run price term in resource exports, on the change of %s\nmodel;' % (fx, P(0)), t, count=1)
assert n == 1
open(p, 'w', encoding='utf-8').write(t)
print('TR XRES patch: AU_X_RES law += %s, au_tr_xres_fx = %+.4f (var %s, lag %d; + = a depreciation raises resource exports)' % (term, fx, var, lag))
