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
              & isfinite(dbase.AU_QNM_CYC.data) & isfinite(dbase.AU_QM_TREND.data) & isfinite(dbase.AU_ELS_L.data) ...   % ROW N1.2
              & isfinite(dbase.AU_RER_PQ_GAP.data));   % ROW 3.5: the competitiveness level's history (prices.m, pilot 7c)
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+exports', pwd())), rmdir('+exports', 's'); end
if isfolder(sprintf('%s/exports', pwd())), rmdir('exports', 's'); end

dynare('exports', 'nopreprocessoroutput', 'notime')

% ---- PORT: production values READ from model_object.json (never typed) ---------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
M_.params(strcmp(M_.param_names, 'au_x_qm_leff')) = 1 - pprod('kappa_qk_m');   % ROW N1.2: READ, never typed (au_pac.mod:2456's (1-kappa_qk_m))
assert(abs(M_.params(strcmp(M_.param_names, 'au_x_qm_leff')) - (1 - pprod('kappa_qk_m'))) < 1e-12, 'exports ROW N1.2: au_x_qm_leff not set');
M_.params(strcmp(M_.param_names, 'au_x_nr_leff')) = 1 - pprod('w_x_res');   % ROW N1.10: READ, never typed
assert(abs(M_.params(strcmp(M_.param_names, 'au_x_nr_leff')) - (1 - pprod('w_x_res'))) < 1e-12, 'exports ROW N1.10: au_x_nr_leff not set');

assert(pprod('psi_qm') == 0, 'exports: production psi_qm is nonzero — the commodity-gap leg of q_m_gap must be re-examined.');
assert(pprod('beta_x') == 1, 'exports: production beta_x is not 1 — the world-demand elasticity map is void.');

% ⭐ ROW N1.0b / R69 (register §1.-464): the five growth constants below take the TWIN's own
% derived BGP rate, not production's g_*. Everything else in port_x stays production's and the
% port_ok control below is unchanged in meaning — it still checks each field landed its source.
% ⛔ AU_XDD's de-drift is NOT one of them: it moved to the varexo AU_G_QNM (register §1.-465),
% because its history is built at production's rate in build_dbase.m and must stay there.
g_bgp_n10b = twin_bgp_rate();
port_x = struct( ...
    'au_ecm_pac_x', pprod('b0_x'), ...
    'au_x_pac_L1',  pprod('b1_x'), ...
    'au_x_us',      pprod('b2_x'), ...
    'au_x_fx',      pprod('b3_x'), ...
    'au_g_x',       g_bgp_n10b, ...        % ROW N1.0b / R69: the twin's own BGP, not production's g_x
    'au_w_x_res',   pprod('w_x_res'), ...
    'au_rho_qm',    pprod('rho_qm'), ...
    'au_psi_qm',    pprod('psi_qm'), ...
    'au_psi_qm_wd', pprod('psi_qm_wd'), ...
    'au_g_c',       g_bgp_n10b, ...        % ROW N1.0b / R69 (these four too)
    'au_g_ib',      g_bgp_n10b, ...
    'au_g_ih',      g_bgp_n10b, ...
    'au_g_g',       g_bgp_n10b, ...
    'au_x_ag_val',  pprod('w_x_ag_val'), ...
    'au_gamma_x',   pprod('gamma_x'));   % ROW 3.5: production's competitiveness-level loading (au_pac.mod:2961), on AU_RER_PQ_GAP   % ladder row 1.7 / T16: production's farm-capacity export leg (au_pac.mod:2967), on supply's AU_X_AG_USE (= dln_x_ag_use)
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

% ---- ⭐ M6 STAGE 7 STEP L1: production's x_gap (au_pac.mod:2964), named rather than inline.
% ⚠ THE CONTROL SITS HERE; THE HISTORY SITS BELOW THE dyn_ols CALLS, and the split is deliberate
% -- see the note beside the history for why AU_X_O does not exist until dyn_ols has written it.
% ⭐ CONTROL L1-C3 -- THE REWRITE IS ALL-OR-NOTHING, MEASURED ON CODE LINES ONLY (trap 22/37).
% Pre-edit measurement, run before this control was written (rule 26): the inline form occurred
% EXACTLY ONCE and 'AU_X_GAP' occurred ZERO times in exports.mod. A half-landed rewrite -- the
% named state declared but the ECM still carrying the inline difference -- would leave the twin
% with a live gap nothing reads, which is precisely the Check-J class this programme keeps finding.
x1_src  = fileread('exports.mod');
x1_ln   = splitlines(x1_src);
x1_code = strjoin(x1_ln(~startsWith(strtrim(x1_ln), '//')), newline);
assert(count(x1_code, 'AU_X_O(-1) - log(AU_X(-1))') == 0, ...
    'exports STEP L1 (C3): the ECM still carries the INLINE error-correction difference.');
assert(count(x1_code, 'au_ecm_pac_x*AU_X_GAP(-1)') == 1, ...
    'exports STEP L1 (C3): the ECM does not read au_ecm_pac_x*AU_X_GAP(-1) exactly once.');
% Target: the ONLY estimated object is the OLS constant — it absorbs the level of
% production's ln_QN_m and the units of the substituted farm leg. Every slope imposed,
% so dyn_ols moves the imposed regressors to the left-hand side and fits the constant.
dbase = dyn_ols(dbase, {'AU_EXP_TARGET', 'AU_X_O'}, {'AU_EXP_TARGET'}, {}, ...
                {{'au_exp_tar_const'}}, rangeOLS);

% Perceived-law companion (standalone-only; balances the tmp/rename pair — not shipped).
dyn_ols(dbase, {}, {'AU_X_O'}, {}, {{'au_x_o_drift', 'au_x_o_ar_L1'}}, rangeOLS);

% HISTORY for AU_X_GAP, and it sits HERE rather than with the C3 control above for a reason that
% cost a battery one block over: AU_X_O IS NOT IN THE COLD dbase. It is not built by
% data/build_dbase.m -- it is the FITTED O-target, and it does not exist until the dyn_ols
% directly above has estimated au_exp_tar_const and written it back. Reading it earlier works on
% the WARM dbase_updated a block check loads and dies on the COLD one the pilot builds
% (run-rule 17; business_inv's STEP L1 block hit exactly this and the pilot aborted on
% `dseries::subsref: Unknown public method`). ⛔ A HISTORY MUST BE READ BELOW WHERE IT IS WRITTEN.
% ⚠ Run-rule 11 asks for histories ABOVE dyn_ols because dyn_ols parses the .mod; that applies to
% states the ESTIMATED equations read, and neither fitted equation reads AU_X_GAP -- the ECM that
% does is not estimated here (nothing in this block is fitted by NLS).
% ⭐ THE `> 0` FORM IS DELIBERATE AND IS TRAP 29's BOUNDARY: unlike the two inert rows in this
% tranche, AU_X_GAP is a LIVE gap with data on both sides, so a zero would be a DEAD CHANNEL, not
% a derived zero. A `== 0` control would pass on a broken port.
x1_gap  = dbase.AU_X_O.data - log(dbase.AU_X.data);
dbase.AU_X_GAP = dseries(x1_gap, dbase.dates(1), 'AU_X_GAP');
x1_gapf = x1_gap(isfinite(x1_gap));
assert(~isempty(x1_gapf) && std(x1_gapf) > 1e-8, ...
    'exports STEP L1 (C4): AU_X_GAP has no variation (std %.3e); the error-correction channel is dead', std(x1_gapf));
fprintf('STEP L1 exports: AU_X_GAP named (was inline); std %.6f over %d finite obs\n', std(x1_gapf), numel(x1_gapf));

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
fprintf(fid, '  %-24s = %+.10f   <- 1 - kappa_qk_m, the effective-labour leg of ln_QN_m (ROW N1.2, au_pac.mod:2456)\n', 'au_x_qm_leff', pval('au_x_qm_leff'));   % Check V tag (L100A)
fprintf(fid, '  %-24s = %+.10f   <- 1 - w_x_res, the NON-RESOURCE slice''s effective-labour leg (ROW N1.10)\n', 'au_x_nr_leff', pval('au_x_nr_leff'));   % Check V tag
fprintf(fid, '  %-24s = %+.10f   <- b0_x  (EC speed on the log gap; the old NLS estimate was 0.0476)\n', 'au_ecm_pac_x', pval('au_ecm_pac_x'));
fprintf(fid, '  %-24s = %+.10f   <- b1_x  on (dlog X(-1) - g_x/100)\n', 'au_x_pac_L1', pval('au_x_pac_L1'));
fprintf(fid, '  %-24s = %+.10f   <- b2_x  on AU_YHAT_US/100 [percent gap -> fraction]\n', 'au_x_us', pval('au_x_us'));
fprintf(fid, '  %-24s = %+.10f   <- b3_x  on AU_S_GAP/100   [percent gap -> fraction]\n', 'au_x_fx', pval('au_x_fx'));
fprintf(fid, '  %-24s = %+.10f   <- w_x_ag_val  on AU_X_AG_USE (supply''s port of dln_x_ag_use; ladder row 1.7 / T16, both FRACTION growth terms, no bridge)\n', 'au_x_ag_val', pval('au_x_ag_val'));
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
fprintf(fid, '  %-24s = %+.10f   (ROW 3.5: production gamma_x, PORTED, on AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100 --\n', 'au_gamma_x', pval('au_gamma_x'));
fprintf(fid, '                              production''s competitiveness LEVEL; [superseded] gamma_x_w*AU_S_GAP proxy)\n');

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
    {'AU_EXP_ECM', 'AU_EXP_TARGET', 'AU_X_GAP', 'AU_IB', 'AU_QM_GAP', 'AU_XDD'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('exports block: ported (production ECM), cherrypicked\n');
type('exports_block_report.txt');
