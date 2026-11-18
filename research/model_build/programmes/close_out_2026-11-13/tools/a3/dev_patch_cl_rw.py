#!/usr/bin/env python3
"""dev_patch_cl_rw.py -- Tier D patch, programme A3 group CL, finding 9 (audit 3, A1 F2; spec specs/a3/CL.md section F9).

Labour demand has no live real-wage reader: au_n_rw = 0 since review row 3.2a (R434, register 1.-1168). FR-BDF 2019 eq. 55 (p. 54) and
FR-BDF 2026 eq. 29 (p. 41): n* = b0 + q - e - h - sigma*(w - pQ - e - h), sigma = 0.53 imposed from the CES; ECB-BASE eq. 42 (p. 32) and
ECB-MC eq. 34: n* = mc + log(1-alpha) + y - w (unit elasticity). AUSPAC's object: AU_RW_L = AU_PQ_O - log(AU_PQ_NM) with
AU_PQ_O = log(AU_W) + au_pq_c0 - AU_PROD_LAB - au_kd_on*AU_KDEEP(-1) + res: the wage per head over trend productivity per head
(efficiency x trend hours per head, AU_PROD_LAB = AU_EFF_L + AU_LSUP_L - AU_NSUP_L) over the market VA price = FR-BDF's w - pQ - e - h,
net of capital deepening. SIGN: a higher real wage LOWERS the hours target, so the loading is -sigma. UNITS: AU_RW_L is a difference of
logs (FRACTION class) and AU_L_HAT / AU_L_TARGET are logs (FRACTION class): no bridge, asserted below from the equations' text.

  CL_RW_FORM  = hat (default) | target
    hat     the record's existing switch: au_n_rw = -sigma*(1 - au_l_hat_rho) inside AU_L_HAT (an AR(au_l_hat_rho) accumulator), so the long
            run of the hours target in the real wage is -sigma, reached with persistence au_l_hat_rho (N1.14b's form). build_joint_mce.m already
            references this leg (X_AU_RWREF), so MCE reads deviations from the no-shock real wage. Equivalent to DEV_SET="au_n_rw=<value>".
    target  FR-BDF's form: AU_L_TARGET gains + au_cl_rwt*AU_RW_L, CONTEMPORANEOUS (the host reads AU_L_TARGET(-1)), au_cl_rwt = -sigma;
            au_n_rw stays 0. Not referenced in MCE: the term is in levels, so the variant's no-shock path moves with the no-shock real wage.
  CL_RW_SIGMA = the elasticity (default: au_ces_sigma read from the joint, 0.5366); CL_RW_SCALE multiplies it (default 1; 0 is a null control).
The R0 belief companion is NOT re-minted (the hat leg is read through pe_l_hat's AU_L_HAT(-1) loading as minted at au_n_rw = 0; the target
form has no companion counterpart): the landing form goes through the pilot. Usage (run_dev.sh DEV_PATCH): python3 dev_patch_cl_rw.py <joint.mod>"""
import os, re, sys

p = sys.argv[1]; t = open(p, encoding='utf-8').read()
form = os.environ.get('CL_RW_FORM', 'hat'); assert form in ('hat', 'target'), 'CL_RW_FORM must be hat or target'

def pval(name):
    m = re.findall(r'(?m)^%s\s*=\s*([-+0-9.eE]+)\s*;' % re.escape(name), t)
    assert len(m) == 1, 'CL RW: %s has %d numeric assignment lines' % (name, len(m)); return float(m[0])

sigma = float(os.environ['CL_RW_SIGMA']) if os.environ.get('CL_RW_SIGMA') else pval('au_ces_sigma')
sigma *= float(os.environ.get('CL_RW_SCALE', '1'))
rho = pval('au_l_hat_rho'); assert 0 <= rho < 1, 'CL RW: au_l_hat_rho %.4f' % rho
assert pval('au_n_rw') == 0.0, 'CL RW: au_n_rw is not 0 on this joint; the record moved'

# sign and unit checks, from the equations' own text
assert t.count('AU_RW_L =  AU_PQ_O-log(AU_PQ_NM);') == 1, 'CL RW: AU_RW_L is no longer AU_PQ_O - log(AU_PQ_NM)'
m = re.findall(r'(?m)^\tAU_PQ_O =  (.*);$', t); assert len(m) == 1, 'CL RW: AU_PQ_O equation not found once'
assert '+log(AU_W)' in m[0] and '-AU_PROD_LAB' in m[0], 'CL RW: AU_PQ_O no longer reads +log(AU_W) - AU_PROD_LAB (the sign premise)'
assert t.count('AU_PROD_LAB =  AU_EFF_L+AU_LSUP_L-AU_NSUP_L;') == 1, 'CL RW: AU_PROD_LAB is no longer efficiency x trend hours per head'
hat = re.findall(r'(?m)^\tAU_L_HAT =  (.*);$', t); assert len(hat) == 1
assert '+au_n_rw*AU_RW_L(-1))' in hat[0] and hat[0].startswith('au_l_hat_rho*AU_L_HAT(-1)+'), 'CL RW: AU_L_HAT lost its real-wage slot'
tgt = 'AU_L_TARGET =  AU_L_O+AU_L_HAT*au_l_hat_w;'; assert t.count(tgt) == 1, 'CL RW: AU_L_TARGET is not O + hat'

if form == 'hat':
    n_rw = -sigma * (1 - rho)
    t, n = re.subn(r'(?m)^au_n_rw\s*=\s*[^;]*;', 'au_n_rw = %.10g;' % n_rw, t); assert n == 1
    print('CL RW patch (hat): au_n_rw = -%.4f*(1-%.3f) = %+.6f; long run of the hours target in AU_RW_L = %+.4f' % (sigma, rho, n_rw, n_rw / (1 - rho)))
else:
    t = t.replace(tgt, 'AU_L_TARGET =  AU_L_O+AU_L_HAT*au_l_hat_w+au_cl_rwt*AU_RW_L;')
    t, n = re.subn(r'(?m)^parameters\n', 'parameters\n\tau_cl_rwt\n', t, count=1); assert n == 1
    t, n = re.subn(r'(?m)^model;', 'au_cl_rwt = %.10g;   // A3 CL F9 (Tier D): FR-BDF eq. 29 real-wage elasticity in the hours target, -sigma\nmodel;' % (-sigma), t, count=1)
    assert n == 1
    print('CL RW patch (target): AU_L_TARGET += au_cl_rwt*AU_RW_L, au_cl_rwt = %+.6f (contemporaneous; au_n_rw stays 0)' % (-sigma))
open(p, 'w', encoding='utf-8').write(t)
