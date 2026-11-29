#!/usr/bin/env python3
"""review 2026-11-29 F09 -- the energy import price has no error correction; oil and fuel follow the export commodity index.

Run as:  python3 F09.py <path to a joint .mod>     (edits the generated joint text in place)

TWO TEST ARMS, chosen by the environment variable F09_MODE (one script serves every Tier D run):
  off  (DEFAULT) no edit. The evidence (F09a, F09b, F09_probe.out, F09_sim_*.out) supports neither arm: see the header notes below.
  a    AU_PI_M_E becomes the sibling import-price form: partial pass-through of the A$ fuel price change (au_pme_sr) plus an error
       correction (au_pme_ecm) on the built target AU_P_M_E_STAR_L, both speeds COPIED from the non-energy import law (au_pmne_sr,
       au_pmne_ecm: no estimate exists for energy), with a launch constant au_pme_c0 so the gap is zero at the launch quarter.
       REVERSES row DF's identity (ruling R427, register 1.-1158).
  b    the loading of oil and fuel on the commodity index CALIBRATED at F09_BETA (default 0.40, the rough LNG + coal + crude share of the
       export commodity index; CALIBRATED, not estimated). Goes AGAINST the estimate (fuel 1.05, t 6.6; oil 1.02, t 5.6; F09_probe.out).
  ab   both.

WHY THE DEFAULT IS OFF
  (a) the energy import deflator and the A$ fuel price are THE SAME ABS SERIES (6457 SITC-3 mineral fuels import price): the fit of one on
      the other is 1.02 (t 184), prices.m (1b). An error correction would put a lag between a series and itself. The pass-through lag
      ECB-MC writes in its import deflator sits one stage on in this model, in the energy CPI law (au_en_rho, au_en_ecm on AU_P_EN_STAR_L).
  (b) the loading is an ESTIMATE that is not different from one, and AU_P_OIL_USD_L reaches only AU_P_FOOD_STAR_L at au_food_omega = 0.
UNIT CLASSES: every price level here is PERCENT class (100*log); AU_PCOM_L is FRACTION, so the *100 bridge stays visible in the two laws.
"""
import os, re, sys

p = sys.argv[1]
t = open(p).read()
mode = os.environ.get('F09_MODE', 'off').strip()
assert mode in ('off', 'a', 'b', 'ab'), f'F09: F09_MODE must be off, a, b or ab, got {mode!r}'
beta = float(os.environ.get('F09_BETA', '0.40'))
c0 = os.environ.get('F09_C0', '-30.457110').strip()   # the launch gap on the record SDL2 (F09_sim_record.out); the pilot must compute it in prices.m
float(c0)

def once(old, new, what):
    global t
    n = t.count(old)
    assert n == 1, f'F09: anchor for {what} matches {n} times (expected exactly 1): {old!r}'
    t = t.replace(old, new)
    print(f'F09: {what}')

if mode == 'off':
    print('F09: F09_MODE=off, no edit (neither arm is supported; see the header)')

if 'a' in mode:
    for n in ('au_pme_sr', 'au_pme_ecm', 'au_pme_c0'):
        assert n not in t, f'F09: {n} already exists in the joint'
    def val(n):   # the sibling's value as a LITERAL: its assignment line comes after au_pme_w's, so a reference by name would read an unset parameter
        m = re.findall(r'^' + n + r' = ([-+0-9.eE]+);', t, re.M)
        assert len(m) == 1, f'F09: {n} has {len(m)} literal assignment lines (expected 1)'
        return m[0]
    sr, ecm = val('au_pmne_sr'), val('au_pmne_ecm')
    once('\tau_pme_w\n',
         '\tau_pme_w\n\tau_pme_sr\n\tau_pme_ecm\n\tau_pme_c0\n',
         'declared au_pme_sr, au_pme_ecm, au_pme_c0')
    once('au_pme_w = 0.8;\n',
         'au_pme_w = 0.8;\n'
         f'au_pme_sr = {sr};   // review 2026-11-29 F09: short-run pass-through, COPIED from the non-energy import law (calibrated, not estimated)\n'
         f'au_pme_ecm = {ecm};   // review 2026-11-29 F09: error-correction speed, COPIED from the non-energy import law (calibrated, not estimated)\n'
         f'au_pme_c0 = {c0};   // review 2026-11-29 F09: the launch value of the gap (PERCENT class), so the new term is zero at launch\n',
         f'assigned au_pme_sr = {sr}, au_pme_ecm = {ecm}, au_pme_c0 = {c0}')
    once('\tAU_PI_M_E =  AU_PITAR_DEV+au_piss_au+AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1)+res_AU_PI_M_E;',
         '\tAU_PI_M_E =  AU_PITAR_DEV+au_piss_au+au_pme_sr*(AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1))'
         '+au_pme_ecm*(AU_P_M_E_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_M_E_L(-1)-au_pme_c0)+res_AU_PI_M_E;'
         '   // review 2026-11-29 F09: partial pass-through and an error correction on the built target, the sibling import-price form (reverses R427)',
         'AU_PI_M_E: partial pass-through + error correction on AU_P_M_E_STAR_L')

if 'b' in mode:
    assert 'au_beta_oilp' not in t, 'F09: au_beta_oilp already exists in the joint'
    once('\tau_beta_fp\n', '\tau_beta_fp\n\tau_beta_oilp\n', 'declared au_beta_oilp')
    once('au_beta_fp = 0.9253;\n',
         f'au_beta_fp = {beta:.4f};   // review 2026-11-29 F09: CALIBRATED loading of the fuel price on the commodity index (was 0.9253, estimated)\n'
         f'au_beta_oilp = {beta:.4f};   // review 2026-11-29 F09: CALIBRATED loading of the oil price on the commodity index (was 1, implicit)\n',
         f'au_beta_fp and au_beta_oilp = {beta:.4f}')
    once('\tAU_P_OIL_USD_L =  AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))+res_AU_P_OIL_USD_L;',
         '\tAU_P_OIL_USD_L =  AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))*au_beta_oilp+res_AU_P_OIL_USD_L;'
         '   // review 2026-11-29 F09: a loading on the export commodity index, not one for one (*100: AU_PCOM_L is FRACTION, the price level PERCENT)',
         'AU_P_OIL_USD_L: loading au_beta_oilp')

open(p, 'w').write(t)
print(f'F09: DONE (mode {mode})')
