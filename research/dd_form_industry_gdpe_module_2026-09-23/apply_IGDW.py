#!/usr/bin/env python3
"""apply_IGDW.py -- ROW IGDW (ROW_IGDW_SPEC.md): the dwelling supply-gap SHOCK is delivered as rent consumption.
Anchors asserted ONCE; a sentinel refuses a second run on an edited tree. Never run with stderr suppressed.
  supply.mod      AU_DWS (the gap law's own AR on its residual, recovered from the law's terms) + res_AU_DWS
  supply.m        AU_DWS history = 0 (so res_AU_DWS carries history and AU_DWS is 0 on every projection); cherrypicked (RULE 15)
  identities      AU_C_RDEV = AU_Q_DW*(1 - exp(-AU_DWS))/au_od_rent; AU_YER gains it
  build_sector_layer.m   au_od_rent = dw_c/s_crent_val READ from the bridge (IG0's generated-parameter pattern); AU_C_RDEV history = 0
"""
import pathlib, sys

R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
SENT = 'ROW IGDW (register 1.-552)'


def edit(rel, pairs):
    p = R / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_IGDW: {rel} already carries the sentinel -- refusing to run twice')
    for old, new, what in pairs:
        n = t.count(old)
        if n != 1:
            sys.exit(f'apply_IGDW: {rel}: anchor for {what} found {n} times')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_IGDW: edited {rel}')


edit('blocks/supply.mod', [
    ('AU_NLEAF_M AU_NLEAF_NMK AU_NLEAF_AG AU_N_LEVEL_AGG\n;\n',
     'AU_NLEAF_M AU_NLEAF_NMK AU_NLEAF_AG AU_N_LEVEL_AGG\n'
     f'AU_DWS   // {SENT}: the dwelling gap\'s SHOCK component, delivered as rent consumption in simulation/identities (AU_C_RDEV)\n;\n', 'var list end'),
    ('\nres_AU_YHAT_DW_GAP\n', '\nres_AU_YHAT_DW_GAP\nres_AU_DWS\n', 'varexo res_AU_YHAT_DW_GAP'),
    ('                 + au_beta_dw_c*AU_YHAT_NM_DEM(-1) + res_AU_YHAT_DW_GAP;\n',
     '                 + au_beta_dw_c*AU_YHAT_NM_DEM(-1) + res_AU_YHAT_DW_GAP;\n\n'
     f'  // {SENT}: THE SHOCK COMPONENT of the gap above -- its own AR on its residual, the residual recovered from the law\'s terms\n'
     '  // (calibrateresiduals allows one residual per equation). Its HISTORY is 0 (supply.m), so res_AU_DWS carries history and AU_DWS is\n'
     '  // 0 on every projection in every regime; it moves only when res_AU_YHAT_DW_GAP is shocked. Ownership-of-dwellings output IS rent\n'
     '  // consumption in the national accounts, so simulation/identities delivers this component to GDP(E) as rent (AU_C_RDEV).\n'
     '  [name=\'AU_DWS\']\n'
     '  AU_DWS = au_rho_dw*AU_DWS(-1) + (AU_YHAT_DW_GAP - au_rho_dw*AU_YHAT_DW_GAP(-1) - au_beta_dw_c*AU_YHAT_NM_DEM(-1)) + res_AU_DWS;\n',
     'the dwelling gap law'),
])

edit('blocks/supply.m', [
    ("     'AU_NLEAF_M', 'AU_NLEAF_NMK', 'AU_NLEAF_AG', 'AU_N_LEVEL_AGG'}, false);\n",
     f"     'AU_NLEAF_M', 'AU_NLEAF_NMK', 'AU_NLEAF_AG', 'AU_N_LEVEL_AGG', ...\n     'AU_DWS'}}, false);   % {SENT}: RULE 15, the name in the list in the same edit\n",
     'the cherrypick list end'),
    ("cherrypick('supply', fullfile('..', 'simulation', 'estimation', 'supply'), ...\n",
     f"% {SENT}: AU_DWS's HISTORY is 0 by construction (res_AU_DWS carries it), so the shock component is 0 on every projection.\n"
     "dbase.AU_DWS = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_DWS');\n"
     "cherrypick('supply', fullfile('..', 'simulation', 'estimation', 'supply'), ...\n", 'the cherrypick call'),
])

edit('simulation/identities/model.inc', [
    ('AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_YER;',
     'AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_YER + AU_C_RDEV;', 'AU_YER'),
    ("[name='AU_TLS', type='longrun']\n",
     f"[name='AU_C_RDEV', type='longrun']\nAU_C_RDEV = AU_Q_DW*(1 - exp(-AU_DWS))/au_od_rent;   // {SENT}: RENT consumption of the ownership-of-dwellings output the gap SHOCK adds (AU_DWS, 0 on every no-shock path); au_od_rent = OD VA per $ of rent, READ. Not in TLS or imports (their 0.04 per $ lands in the market residual, disclosed)\n\n"
     "[name='AU_TLS', type='longrun']\n", 'AU_TLS tag'),
])

edit('simulation/identities/endogenous.inc', [('\tAU_GDPI_N;', '\tAU_GDPI_N\n\tAU_C_RDEV;', 'endogenous list end')])

edit('data/build_sector_layer.m', [
    ("TP = [TP; {'au_x_qm_leff', 1 - pprod('kappa_qk_m')}];\n",
     "TP = [TP; {'au_x_qm_leff', 1 - pprod('kappa_qk_m')}];\n"
     f"% {SENT}: OD VA per $ of rent = dw_c / s_crent_val, READ from the bridge (dw_cnr must be 0: all dwellings VA in consumption is rent).\n"
     "bw = @(nm) str2double(regexp(fileread(fullfile(root, '..', 'data', 'io_bridge_coefficients.csv')), ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));\n"
     "assert(bw('dw_cnr') == 0 && bw('s_crent_val') > 0, 'build_sector_layer IGDW: dw_cnr ~= 0 -- dw_c/s_crent_val is no longer the rent content');\n"
     "TP = [TP; {'au_od_rent', bw('dw_c')/bw('s_crent_val')}];\n"
     "dbase.AU_C_RDEV = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_C_RDEV');   % 0 on history: AU_DWS is 0 there\n",
     'the au_x_qm_leff TP line'),
])
print('apply_IGDW: done')
