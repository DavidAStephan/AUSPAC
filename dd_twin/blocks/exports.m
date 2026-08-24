% dd-twin export block — PRODUCTION'S GROWTH-FORM ECM, term for term (rule P64 under
% RE-ORDER RULE R3; register §1.-146/-153). Runs with CWD = dd_twin/blocks/, after mining
% (the target reads AU_QNM_CYC). Cherrypicks to ../simulation/estimation/exports/ and
% re-saves dbase_updated. The block is no longer a PAC host (exports.mod's header says
% why); nothing is fitted by NLS. The ONLY estimated object is the target's OLS constant.
% Every other coefficient is READ from the compiled model or DERIVED from READ values.
%
% ⚠⚠ PROVENANCE: the report tags the ported coefficients PORTED, the derived products
% DERIVED, the constant ESTIMATED, gamma_x_w IMPOSED (Check V).

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_X_tmp = log(dbase.AU_X);   % the O-target block is written in logs

ok       = find(isfinite(dbase.AU_X.data) & isfinite(dbase.AU_WDR_L.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_YHAT_US.data) ...
              & isfinite(dbase.AU_QNM_CYC.data) & isfinite(dbase.AU_QM_TREND.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+exports', pwd())), rmdir('+exports', 's'); end
if isfolder(sprintf('%s/exports', pwd())), rmdir('exports', 's'); end

dynare('exports', 'nopreprocessoroutput', 'notime')

% ---- PORT: production values READ from model_object.json (never typed) ---------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;

assert(pprod('psi_qm') == 0, 'exports: production psi_qm is nonzero — the commodity-gap leg of q_m_gap must be re-examined.');
assert(pprod('beta_x') == 1, 'exports: production beta_x is not 1 — the world-demand elasticity map is void.');

port_x = struct( ...
    'au_ecm_pac_x', pprod('b0_x'), ...
    'au_x_pac_L1',  pprod('b1_x'), ...
    'au_x_us',      pprod('b2_x'), ...
    'au_x_fx',      pprod('b3_x'), ...
    'au_g_x',       pprod('g_x'), ...
    'au_w_x_res',   pprod('w_x_res'), ...
    'au_rho_qm',    pprod('rho_qm'), ...
    'au_psi_qm',    pprod('psi_qm'), ...
    'au_psi_qm_wd', pprod('psi_qm_wd'), ...
    'au_g_c',       pprod('g_c'), ...
    'au_g_ib',      pprod('g_ib'), ...
    'au_g_ih',      pprod('g_ih'), ...
    'au_g_g',       pprod('g_g'));
der_x = struct( ...
    'au_x_wdr_eff', (1 - pprod('w_x_res') - pprod('w_x_ag'))*pprod('beta_x') + pprod('w_x_ag'), ...
    'au_x_qm_sr',   pprod('chi_xsup')*pprod('w_x_res')*pprod('eta_xm'), ...
    'au_x_xdd',     pprod('chi_xdd')/(pprod('mn_xres_c')*pprod('w_x')), ...
    'au_xdd_c',     pprod('w_c')*pprod('mn_iad_cnr'), ...
    'au_xdd_ib',    pprod('w_ib')*pprod('mn_iad_ib'), ...
    'au_xdd_ih',    pprod('w_ih')*pprod('mn_iad_ih'), ...
    'au_xdd_g',     pprod('w_gc')*pprod('mn_iad_g'), ...
    'au_xdd_x',     pprod('chi_xddx')*pprod('mn_iad_xoth')*pprod('w_x'));
for fn = fieldnames(port_x)', set_param_value(fn{1}, port_x.(fn{1})); end
for fn = fieldnames(der_x)',  set_param_value(fn{1}, der_x.(fn{1}));  end
port_ok = true;
for fn = fieldnames(port_x)'
    port_ok = port_ok && abs(pval(fn{1}) - port_x.(fn{1})) < 1e-12;
end

% Target: the ONLY estimated object is the OLS constant — it absorbs the level of
% production's ln_QN_m and the units of the substituted farm leg. Every slope imposed,
% so dyn_ols moves the imposed regressors to the left-hand side and fits the constant.
dbase = dyn_ols(dbase, {'AU_EXP_TARGET', 'AU_X_O'}, {'AU_EXP_TARGET'}, {}, ...
                {{'au_exp_tar_const'}}, rangeOLS);

% Perceived-law companion (standalone-only; balances the tmp/rename pair — not shipped).
dyn_ols(dbase, {}, {'AU_X_O'}, {}, {{'au_x_o_drift', 'au_x_o_ar_L1'}}, rangeOLS);

dbase.res_AU_X = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X');

fid = fopen('exports_block_report.txt', 'w');
fprintf(fid, 'dd-twin exports — PRODUCTION''S GROWTH-FORM ECM, term for term (rule P64, R3); NOT a PAC host\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target constant %s..%s (the only estimated object)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, 'WHY NOT A PAC HOST (exports.mod header): production''s export equation (au_pac.mod:2967)\n');
fprintf(fid, 'is a growth-form ECM with no forward expectation and no growth-neutrality term — the\n');
fprintf(fid, 'P58 wages class (R3 §5 amendment). The architecture kept here is production''s own.\n\n');

fprintf(fid, '=== PORTED (READ from dynare/aux/model_object.json — never typed) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- b0_x  (EC speed on the log gap; the old NLS estimate was 0.0476)\n', 'au_ecm_pac_x', pval('au_ecm_pac_x'));
fprintf(fid, '  %-24s = %+.10f   <- b1_x  on (dlog X(-1) - g_x/100)\n', 'au_x_pac_L1', pval('au_x_pac_L1'));
fprintf(fid, '  %-24s = %+.10f   <- b2_x  on AU_YHAT_US/100 [percent gap -> fraction]\n', 'au_x_us', pval('au_x_us'));
fprintf(fid, '  %-24s = %+.10f   <- b3_x  on AU_S_GAP/100   [percent gap -> fraction]\n', 'au_x_fx', pval('au_x_fx'));
fprintf(fid, '  %-24s = %+.10f   <- g_x   (%%/q; /100 in the fraction host)\n', 'au_g_x', pval('au_g_x'));
fprintf(fid, '  %-24s = %+.10f   <- w_x_res on (AU_QNM_CYC + AU_QM_TREND); AU_QM_TREND is\n', 'au_w_x_res', pval('au_w_x_res'));
fprintf(fid, '                              EXOGENOUS — a TREND DRIVER in twin_baseline''s TRENDS list, drift\n');
fprintf(fid, '                              DERIVED from its own history (rule P64 §4(2); the §1.-82/-84 class)\n');
fprintf(fid, '  %-24s = %+.10f   <- rho_qm    (q_m_gap AR, :2282)\n', 'au_rho_qm', pval('au_rho_qm'));
fprintf(fid, '  %-24s = %+.10f   <- psi_qm    (DEAD in production at 0; carried, not dropped)\n', 'au_psi_qm', pval('au_psi_qm'));
fprintf(fid, '  %-24s = %+.10f   <- psi_qm_wd on AU_YHAT_US(-1)/100\n', 'au_psi_qm_wd', pval('au_psi_qm_wd'));
fprintf(fid, '  %-24s = %+.10f   <- g_c\n',  'au_g_c',  pval('au_g_c'));
fprintf(fid, '  %-24s = %+.10f   <- g_ib\n', 'au_g_ib', pval('au_g_ib'));
fprintf(fid, '  %-24s = %+.10f   <- g_ih\n', 'au_g_ih', pval('au_g_ih'));
fprintf(fid, '  %-24s = %+.10f   <- g_g\n',  'au_g_g',  pval('au_g_g'));
fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\n\n', string(port_ok));

fprintf(fid, 'derived (production arithmetic on READ values — the derivation is the tag):\n');
fprintf(fid, '  %-24s = %+.10f   = (1-w_x_res-w_x_ag)*beta_x + w_x_ag  [farm leg SUBSTITUTED\n', 'au_x_wdr_eff', pval('au_x_wdr_eff'));
fprintf(fid, '                              to the world-demand trend at the same weight — PD-1 class]\n');
fprintf(fid, '  %-24s = %+.10f   = chi_xsup*w_x_res*eta_xm  on diff(AU_QM_GAP)\n', 'au_x_qm_sr', pval('au_x_qm_sr'));
fprintf(fid, '  %-24s = %+.10f   = chi_xdd/(mn_xres_c*w_x)  on AU_XDD\n', 'au_x_xdd', pval('au_x_xdd'));
fprintf(fid, '  %-24s = %+.10f   = w_c*mn_iad_cnr\n',  'au_xdd_c',  pval('au_xdd_c'));
fprintf(fid, '  %-24s = %+.10f   = w_ib*mn_iad_ib\n',  'au_xdd_ib', pval('au_xdd_ib'));
fprintf(fid, '  %-24s = %+.10f   = w_ih*mn_iad_ih\n',  'au_xdd_ih', pval('au_xdd_ih'));
fprintf(fid, '  %-24s = %+.10f   = w_gc*mn_iad_g\n',   'au_xdd_g',  pval('au_xdd_g'));
fprintf(fid, '  %-24s = %+.10f   = chi_xddx*mn_iad_xoth*w_x\n', 'au_xdd_x', pval('au_xdd_x'));
fprintf(fid, '\nestimated:\n');
fprintf(fid, '  %-24s = %+.10f\n', 'au_exp_tar_const', pval('au_exp_tar_const'));
fprintf(fid, '  %-24s = %+.10f   (perceived law, standalone-only — not shipped)\n', 'au_x_o_drift', pval('au_x_o_drift'));
fprintf(fid, '  %-24s = %+.10f   (perceived law, standalone-only — not shipped)\n', 'au_x_o_ar_L1', pval('au_x_o_ar_L1'));
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (= gamma_x/100; the S_GAP proxy for production''s price\n', 'gamma_x_w', pval('gamma_x_w'));
fprintf(fid, '                              competitiveness, one deflator short — unchanged convention)\n');

fprintf(fid, '\nSUBSTITUTED / ABSENT, disclosed: ln_Q_ag (farm capacity) rides the world-demand trend\n');
fprintf(fid, 'at w_x_ag (no farm block); the IG, k_dw_use, x_res_use and x_ag sub-terms of xdd_absm\n');
fprintf(fid, 'are absent (no series); production''s eps_q_m has no twin counterpart, so AU_QM_GAP\n');
fprintf(fid, 'carries no residual — it is still DRIVEN (by AU_YHAT_US, and by the commodity gap at\n');
fprintf(fid, 'production''s compiled psi_qm = 0); it is not a deterministic path.\n');
fprintf(fid, 'The P64-RETIRED objects: pac_x, the h_pac_x mint, the GN correction, the perceived\n');
fprintf(fid, 'AU_S_GAP law, the AU_X_TARGET composite — production has none of them on this equation.\n');
fprintf(fid, '\nEXPORTS BLOCK: PORTED\n');
fclose(fid);

cherrypick('exports', fullfile('..', 'simulation', 'estimation', 'exports'), ...
    {'AU_EXP_ECM', 'AU_EXP_TARGET', 'AU_IB', 'AU_QM_GAP', 'AU_XDD'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('exports block: ported (production ECM), cherrypicked\n');
type('exports_block_report.txt');
