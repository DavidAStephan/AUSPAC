#!/usr/bin/env python3
"""review 2026-11-29 F08 -- labour demand reads no factor price.

Run as:  python3 F08.py <path to a joint .mod>     (edits the generated joint text in place)

The hours target's cyclical part AU_L_HAT carries au_n_rw*AU_RW_L(-1) with au_n_rw = 0 (review row 3.2a, R434, register 1.-1168; closed again
as finding 9 of programme A3, register 1.-1185). AU_RW_L = AU_PQ_O - log(AU_PQ_NM) is the real product wage against trend productivity
(FRACTION class), which is ECB-MC's DE_G_C_CER/100: the right object for ECB-MC's form, but it falls one for one with a price MARKUP, which is
why the leg "hired into a cost push". The object the CES cost function implies at given output is the RELATIVE FACTOR PRICE:
    d ln L | Y  =  -sigma * s_K * ( d ln(w/eff) - d ln(user cost) ),   s_K = au_ces_alpha
so this patch makes the leg read, INLINE in the AU_L_HAT equation,
    au_n_rw*( AU_RW_L(-1) - au_n_uc_on*AU_RKB_GAP(-1)/au_uc_k_ss )
(AU_RKB_GAP is PERCENT class, %/q; au_uc_k_ss is the steady user cost in the same unit, so the ratio is a log deviation, FRACTION class,
exactly as AU_Q_GAP reads it; no /100 bridge is owed).
NO NEW ENDOGENOUS VARIABLE: run F08a declared a named AU_RFP_L and aborted in auspac_baseline ("Endogenous variable AU_RFP_L is missing in
the database"); a named variable needs its history built in the block pipe (build_dbase / the pilot), so Tier D tests the inline form.

Variants by environment variable (one script serves every Tier D run):
  F08_RW = theory   au_n_rw = -au_ces_sigma*au_ces_alpha*(1-au_l_hat_rho)   (long run -sigma*alpha = -0.188; the AR(au_l_hat_rho) target
                    filter needs the (1-rho) factor, the convention of row N1.14b)
           <number> au_n_rw = that number (the short-run coefficient)
           off      (DEFAULT) au_n_rw stays 0: the object is built and declared, the leg stays inert
  F08_UC = 1 (default) the relative factor price; 0 = the real wage alone (the record's object)
DEFAULT = the object wired, the loading 0 (no change to any path): see the evidence F08a..F08d for why no loading is supported.
"""
import os, sys

p = sys.argv[1]
t = open(p).read()
rw = os.environ.get('F08_RW', 'off').strip()
uc = os.environ.get('F08_UC', '1').strip()
assert uc in ('0', '1'), f'F08: F08_UC must be 0 or 1, got {uc!r}'

def once(old, new, what):
    global t
    n = t.count(old)
    assert n == 1, f'F08: anchor for {what} matches {n} times (expected exactly 1): {old!r}'
    t = t.replace(old, new)
    print(f'F08: {what}')

# 1. declaration: one new parameter (no new variable, see the docstring)
once('\n\tau_n_rw\n', '\n\tau_n_rw\n\tau_n_uc_on\n', 'declare au_n_uc_on (parameter)')

# 2. the parameter values
RW_OLD = ('au_n_rw = 0;   // REVIEW ROW 3.2a (R434, register §1.-1168): the real-wage leg OFF.')
assert t.count(RW_OLD) == 1, 'F08: the au_n_rw assignment is not the record form'
if rw == 'off':
    new_rw = RW_OLD
elif rw == 'theory':
    new_rw = ('au_n_rw = -au_ces_sigma*au_ces_alpha*(1-au_l_hat_rho);   // review 2026-11-29 F08: the CES conditional labour demand, long run '
              '-sigma*s_K on the relative factor price; reverses R434 row 3.2a and A3 finding 9. Was 0: REVIEW ROW 3.2a (R434, register §1.-1168): the real-wage leg OFF.')
else:
    v = float(rw); assert -1 <= v <= 0, f'F08: au_n_rw = {v} outside -1..0'
    new_rw = (f'au_n_rw = {rw};   // review 2026-11-29 F08: the factor-price leg of the hours target, CALIBRATED (test value); reverses R434 row 3.2a. '
              'Was 0: REVIEW ROW 3.2a (R434, register §1.-1168): the real-wage leg OFF.')
once(RW_OLD, f'au_n_uc_on = {uc};   // review 2026-11-29 F08: 1 = the hours target\'s factor-price object nets the user-cost gap (relative factor price); 0 = the real wage alone\n' + new_rw,
     f'au_n_uc_on = {uc}; au_n_rw: {rw}')

# 3. the equations: the target reads the new object; the new object's own equation
EQ_OLD = '/au_w_qn_nm+au_n_rw*AU_RW_L(-1))+au_l_hat_pop*AU_DPOP_BAR(-1)+res_b_lhat;'
EQ_NEW = ('/au_w_qn_nm+au_n_rw*(AU_RW_L(-1)-au_n_uc_on*AU_RKB_GAP(-1)/au_uc_k_ss))+au_l_hat_pop*AU_DPOP_BAR(-1)+res_b_lhat;   // review 2026-11-29 F08: '
          'the factor-price leg reads the RELATIVE factor price: the real product wage gap AU_RW_L (FRACTION) less the log user-cost gap '
          '(AU_RKB_GAP %/q over au_uc_k_ss %/q = FRACTION, as in AU_Q_GAP), not the real wage (markup) gap alone')
once(EQ_OLD, EQ_NEW, 'AU_L_HAT reads the relative factor price (inline)')
open(p, 'w').write(t)
