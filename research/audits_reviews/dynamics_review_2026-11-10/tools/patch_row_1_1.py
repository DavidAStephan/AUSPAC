#!/usr/bin/env python3
"""Tier D patch, review row 1.1 (finding A1): the mining VA deflator, the oil price and the fuel price follow the OBSERVED commodity
price level. Each law's `100*AU_DPCOM + 100*dAU_PCOM_BAR` (innovation + trend change, never reverting) becomes `100*dAU_PCOM_L`,
the regressor prices.m estimated on (R292: the single-counted change). Usage: python3 patch_row_1_1.py <joint.mod>"""
import sys
p = sys.argv[1]; t = open(p).read()
def sub(old, new, n=1):
    global t
    assert t.count(old) == n, f'anchor count {t.count(old)} != {n}: {old[:70]}'
    t = t.replace(old, new)
# AU_PI_Q_M: the contemporaneous leg, then the lagged leg (which also lacked the trend change)
sub('au_pqm_alpha0*(AU_PQ_NM_CYC+100*AU_DPCOM+100*(AU_PCOM_BAR-AU_PCOM_BAR(-1))+AU_S_GAP',
    'au_pqm_alpha0*(AU_PQ_NM_CYC+100*(AU_PCOM_L-AU_PCOM_L(-1))+AU_S_GAP')
sub('au_pqm_alpha1*(AU_PQ_NM_CYC(-1)+100*AU_DPCOM(-1)+AU_S_GAP(-1)',
    'au_pqm_alpha1*(AU_PQ_NM_CYC(-1)+100*(AU_PCOM_L(-1)-AU_PCOM_L(-2))+AU_S_GAP(-1)')
sub('AU_P_OIL_USD_L =  AU_P_OIL_USD_L(-1)+100*AU_DPCOM+100*(AU_PCOM_BAR-AU_PCOM_BAR(-1))+res_AU_P_OIL_USD_L;',
    'AU_P_OIL_USD_L =  AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))+res_AU_P_OIL_USD_L;')
sub('AU_P_FUEL_USD_L =  AU_P_FUEL_USD_L(-1)+au_beta_fp*(100*AU_DPCOM+100*(AU_PCOM_BAR-AU_PCOM_BAR(-1)))+res_AU_P_FUEL_USD_L;',
    'AU_P_FUEL_USD_L =  AU_P_FUEL_USD_L(-1)+au_beta_fp*(100*(AU_PCOM_L-AU_PCOM_L(-1)))+res_AU_P_FUEL_USD_L;')
open(p, 'w').write(t); print('patch_row_1_1: 4 anchors replaced')
