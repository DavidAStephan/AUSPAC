#!/usr/bin/env python3
"""apply_port.py — re-apply the §1.-90 attempt-2 consumption state port (PV-anchored)
to the dd_twin working tree, verbatim, for D1 probes. Idempotent-ish: refuses if the
port is already applied. Revert with `git checkout -- <files>` + restoring
pe_eval_names.m / pilot_gate.m to their §1.-91 state (see FINDINGS.md)."""
import sys, os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..'))
def rep(p, pairs):
    s = open(p).read()
    for a, b in pairs:
        assert a in s, f"{p}: anchor not found:\n{a[:80]}"
        s = s.replace(a, b, 1)
    open(p, 'w').write(s)
mod = 'dd_twin/blocks/consumption.mod'
if 'a_c_pv_yh' in open(mod).read():
    sys.exit("port already applied")
rep(mod, [
("""AU_HH_TARGET
AU_I_GAP
;

varexo
AU_HH_DIR
res_AU_HH_OCOR
res_AU_HH_COR
res_AU_I_GAP
;

parameters
au_hh_ocor_drift
au_hh_ocor_ar_L1
au_i_gap_ar_L1
au_consumption_tar_const
@#for el in pac_params
@{el}
@#endfor

au_hh_dir
a_c_i
;""","""AU_HH_TARGET
AU_I_GAP
AU_PI_GAP
AU_YH_RATIO
AU_Y_GAP
AU_U_GAP
;

varexo
AU_HH_DIR
res_AU_HH_OCOR
res_AU_HH_COR
res_AU_I_GAP
res_c_pigap
res_AU_YH_RATIO
res_c_ygap
res_c_ugap
;

parameters
au_hh_ocor_drift
au_hh_ocor_ar_L1
au_i_gap_ar_L1
au_c_pigap_ar_L1
au_c_ygap_ar_L1
au_c_ugap_ar_L1
au_consumption_tar_const
@#for el in pac_params
@{el}
@#endfor

au_hh_dir
a_c_i
a_c_pi
a_c_yh
rho_yh_aux
a_yh_y
a_yh_u
w_qn_c_sum
a_c_pv_yh
a_c_pv_ygap
a_c_pv_ugap
;"""),
("""au_i_gap_ar_L1   = 0.90;
au_consumption_tar_const = 0.0;""","""au_i_gap_ar_L1   = 0.90;
au_c_pigap_ar_L1 = 0.50;
au_c_ygap_ar_L1  = 0.80;
au_c_ugap_ar_L1  = 0.80;
au_consumption_tar_const = 0.0;"""),
("""a_c_i = -0.011455847255369929;

// The companion.""","""a_c_i = -0.011455847255369929;

// §1.-90 STATE PORT (re-applied by research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/apply_port.py
// for the D1 probes). PLACEHOLDERS OVERWRITTEN AT ESTIMATION TIME by consumption.m,
// READ from dynare/aux/model_object.json: a_c_pi = live/100 (companion-space bridge,
// as a_c_i); a_c_yh = live 1.0; rho_yh_aux/a_yh_y/a_yh_u = production's belief income
// law (§1.-51); w_qn_c_sum = the four industry weights the aggregate AU_Y_GAP replaces.
a_c_pi     =  0.011455847255369929;
a_c_yh     =  1.0;
rho_yh_aux =  0.7837;
a_yh_y     =  0.12;
a_yh_u     = -0.07;
w_qn_c_sum =  0.9787;
// THE PV-ANCHOR WEIGHTS (§1.-90 attempt-1 restatement): the live model loads the yh
// channel as a_c_yh*pv_yh (a_c_pv = 1, au_pac.mod:2140/:2755), not the raw state; the
// twin's weights come from its OWN companion, w' = (1-beta) e_yh' inv(I - beta F) over
// {AU_YH_RATIO, AU_Y_GAP, AU_U_GAP}. Placeholders, overwritten after sur.
a_c_pv_yh   = 0.086;
a_c_pv_ygap = 0.028;
a_c_pv_ugap = -0.0005;

// The companion."""),
("var_model(model_name = esat_consumption, eqtags = ['AU_HH_OCOR_L', 'AU_I_GAP']);",
 "var_model(model_name = esat_consumption, eqtags = ['AU_HH_OCOR_L', 'AU_I_GAP', 'AU_PI_GAP', 'AU_YH_RATIO', 'AU_Y_GAP', 'AU_U_GAP']);"),
("""  component AU_I_GAP;
    auxname pe_i_gap;
    kind ll;

end;""","""  component AU_I_GAP;
    auxname pe_i_gap;
    kind ll;

  component AU_PI_GAP;
    auxname pe_pi_gap;
    kind ll;

  component AU_YH_RATIO;
    auxname pe_yh;
    kind ll;

  component AU_Y_GAP;
    auxname pe_c_ygap;
    kind ll;

  component AU_U_GAP;
    auxname pe_c_ugap;
    kind ll;

end;"""),
("""  AU_I_GAP = au_i_gap_ar_L1*AU_I_GAP(-1) + res_AU_I_GAP;

  // The COMPOSITE target: trend level + gap. This is the object the host
  // error-corrects onto and forms expectations of. Components ONLY (see the
  // measured API constraint at the top of this file).
  [name='AU_HH_TARGET']
  AU_HH_TARGET = AU_HH_OCOR_L + a_c_i*AU_I_GAP;""","""  AU_I_GAP = au_i_gap_ar_L1*AU_I_GAP(-1) + res_AU_I_GAP;

  // State port: perceived AR laws, estimation-unit ONLY (never cherrypicked).
  [name='AU_PI_GAP']
  AU_PI_GAP = au_c_pigap_ar_L1*AU_PI_GAP(-1) + res_c_pigap;
  [name='AU_Y_GAP']
  AU_Y_GAP = au_c_ygap_ar_L1*AU_Y_GAP(-1) + res_c_ygap;
  [name='AU_U_GAP']
  AU_U_GAP = au_c_ugap_ar_L1*AU_U_GAP(-1) + res_c_ugap;
  // The belief income-ratio state (cherrypicked — its only law). UNITS: AU_Y_GAP
  // fraction (no bridge); AU_U_GAP pp vs production's fraction u_gap -> VISIBLE /100.
  [name='AU_YH_RATIO']
  AU_YH_RATIO = rho_yh_aux*AU_YH_RATIO(-1) + a_yh_y*w_qn_c_sum*AU_Y_GAP(-1)
              + a_yh_u*(AU_U_GAP(-1)/100) + res_AU_YH_RATIO;

  // The COMPOSITE target: trend level + gaps, yh through the PV-anchor weights.
  [name='AU_HH_TARGET']
  AU_HH_TARGET = AU_HH_OCOR_L + a_c_i*AU_I_GAP + a_c_pi*AU_PI_GAP
               + a_c_pv_yh*AU_YH_RATIO + a_c_pv_ygap*AU_Y_GAP + a_c_pv_ugap*AU_U_GAP;"""),
])
rep('dd_twin/blocks/consumption.m', [
("""dbase.AU_HH_COR_tmp = log(dbase.AU_HH_COR);

% Estimation ranges: full panel minus the trend-observable burn-in.
rangeOLS    = dates('1995Q1'):dates('2026Q1');
rangeExtVar = dates('1995Q1'):dates('2026Q1');
rangePAC    = dates('1996Q2'):dates('2026Q1');""","""dbase.AU_HH_COR_tmp = log(dbase.AU_HH_COR);

% State port: production constants READ from model_object.json (never typed).
PJ = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
port = struct();
port.a_c_pi     = pprod('a_c_pi') / 100;
port.a_c_yh     = pprod('a_c_yh');
port.rho_yh_aux = pprod('rho_yh_aux');
port.a_yh_y     = pprod('a_yh_y');
port.a_yh_u     = pprod('a_yh_u');
port.w_qn_c_sum = pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_nmk') + pprod('w_qn_dw');
ygap = dbase.AU_Y_GAP.data; ugap = dbase.AU_U_GAP.data;
yh   = nan(size(ygap)); okg = find(isfinite(ygap) & isfinite(ugap)); yh(okg(1)) = 0;
for t = okg(1)+1:okg(end)
    yh(t) = port.rho_yh_aux*yh(t-1) + port.a_yh_y*port.w_qn_c_sum*ygap(t-1) + port.a_yh_u*(ugap(t-1)/100);
end
dbase.AU_YH_RATIO     = dseries(yh, dbase.dates(1), 'AU_YH_RATIO');
dbase.res_AU_YH_RATIO = dseries(zeros(size(yh)), dbase.dates(1), 'res_AU_YH_RATIO');
rangeOLS    = dates('1995Q1'):dates('2026Q1');
rangeExtVar = dates('1995Q1'):dates('2026Q1');
lastgap     = dbase.dates(okg(end));
rangeVarNew = dates('1995Q1'):lastgap;
rangePAC    = dates('1996Q2'):lastgap;"""),
("""dynare('consumption', 'nopreprocessoroutput', 'notime')
""","""dynare('consumption', 'nopreprocessoroutput', 'notime')
for fn = fieldnames(port)', set_param_value(fn{1}, port.(fn{1})); end
"""),
("""    {'AU_HH_OCOR_L', 'AU_I_GAP'}, 'AU_HH_OCOR_L', true, rangeExtVar);""","""    {'AU_HH_OCOR_L', 'AU_I_GAP'}, 'AU_HH_OCOR_L', true, rangeExtVar);
sur(dbase, {'au_c_pigap_ar_L1', 'au_c_ygap_ar_L1', 'au_c_ugap_ar_L1'}, ...
    {'AU_PI_GAP', 'AU_Y_GAP', 'AU_U_GAP'}, 'AU_PI_GAP', true, rangeVarNew);
betaC = pval('au_beta_discount_consumption');
Fpv = [port.rho_yh_aux, port.a_yh_y*port.w_qn_c_sum, port.a_yh_u/100; 0, pval('au_c_ygap_ar_L1'), 0; 0, 0, pval('au_c_ugap_ar_L1')];
wpv = (1 - betaC) * ([1 0 0] / (eye(3) - betaC*Fpv));
set_param_value('a_c_pv_yh', port.a_c_yh*wpv(1)); set_param_value('a_c_pv_ygap', port.a_c_yh*wpv(2)); set_param_value('a_c_pv_ugap', port.a_c_yh*wpv(3));"""),
("""fprintf(fid, 'companion: esat_consumption (var_model, 2 members: AU_HH_OCOR level, AU_I_GAP gap)\\n\\n');""",
 """fprintf(fid, 'companion: esat_consumption (var_model, 6 members — §1.-90 state port re-applied by apply_port.py)\\n\\n');"""),
("""fprintf(fid, '\\ncomparators (production values; WARNINGS, never walls):\\n');""",
 """fprintf(fid, '\\nported (READ) + PV-anchor weights (derived):\\n');
for nm = {'a_c_pi','a_c_yh','rho_yh_aux','a_yh_y','a_yh_u','w_qn_c_sum','a_c_pv_yh','a_c_pv_ygap','a_c_pv_ugap'}
    fprintf(fid, '  %-28s = %+.16f\\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\\ncomparators (production values; WARNINGS, never walls):\\n');"""),
("""    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_TARGET'}, false);""",
 """    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_TARGET', 'AU_YH_RATIO'}, false);"""),
])
rep('dd_twin/pe_eval_names.m', [("names = {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'AU_I_GAP_LAG', ...",
    "names = {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh', 'pe_c_ygap', 'pe_c_ugap', 'AU_I_GAP_LAG', ...")])
rep('dd_twin/gates/pilot_gate.m', [("""  'consumption', 'h_pac_consumption', 'AU_HH_OCOR_L', {{'component2','AU_I_GAP','a_c_i'}}; ...""",
"""  'consumption', 'h_pac_consumption', 'AU_HH_OCOR_L', {{'component2','AU_I_GAP','a_c_i'}, ...
                                                       {'component3','AU_PI_GAP','a_c_pi'}, ...
                                                       {'component4','AU_YH_RATIO','a_c_pv_yh'}, ...
                                                       {'component5','AU_Y_GAP','a_c_pv_ygap'}, ...
                                                       {'component6','AU_U_GAP','a_c_pv_ugap'}}; ...""")])
print("port applied")
