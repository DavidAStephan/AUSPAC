% AUSPAC export block — PRODUCTION'S GROWTH-FORM ECM, term for term (rule P64 under
% RE-ORDER RULE R3; register §1.-146/-153). Runs with CWD = auspac/blocks/, after mining
% (the target reads AU_QNM_CYC). Cherrypicks to ../simulation/estimation/exports/ and
% re-saves dbase_updated. The block is no longer a PAC host (exports.mod's header says
% why); nothing is fitted by NLS. The ONLY estimated object is the target's OLS constant.
% Every other coefficient is READ from the compiled model or DERIVED from READ values.
%
% ⚠⚠ PROVENANCE: the report tags the ported coefficients PORTED, the derived products
% DERIVED, the constant ESTIMATED, gamma_x_w IMPOSED (Check V).

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_X_NR_tmp = log(dbase.AU_X_NR);   % ROW IG3 (register 1.-545): the NON-RESOURCE O-target, written in logs
% ⭐ ROW XT (programme A3): the share trend's history, quarters since 1995Q1 over 100 (a fixed origin, so the constant does not move with the dbase's first date)
xt_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); xt_k = xt_q1(1)*4 + xt_q1(2) - 1 + (0:dbase.nobs-1)';
dbase.AU_XNR_TR = dseries((xt_k - 1995*4)/100, dbase.dates(1), 'AU_XNR_TR');

ok       = find(isfinite(dbase.AU_X_NR.data) & isfinite(dbase.AU_WDR_L.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_YHAT_US.data) ...
              & isfinite(dbase.AU_QNM_CYC.data) & isfinite(dbase.AU_QM_TREND.data) & isfinite(dbase.AU_ELS_L.data) ...   % ROW N1.2
              & isfinite(dbase.AU_RER_PQ_GAP.data));   % ROW 3.5: the competitiveness level's history (prices.m, pilot 7c)
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+exports', pwd())), rmdir('+exports', 's'); end
if isfolder(sprintf('%s/exports', pwd())), rmdir('exports', 's'); end

dynare('exports', 'nopreprocessoroutput', 'notime')

% ---- PORT: production values READ from model_object.json (never typed) ---------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
% ROW IG3 (register 1.-545): au_x_qm_leff (now the identities block's, build_sector_layer.m) and au_x_nr_leff (now the DERIVED au_xnr_leff below) left this block

assert(pprod('psi_qm') == 0, 'exports: production psi_qm is nonzero — the commodity-gap leg of q_m_gap must be re-examined.');
assert(pprod('beta_x') == 1, 'exports: production beta_x is not 1 — the world-demand elasticity map is void.');

% ⭐ ROW N1.0b / R69 (register §1.-464): the five growth constants below take the AUSPAC's own
% derived BGP rate, not production's g_*. Everything else in port_x stays production's and the
% port_ok control below is unchanged in meaning — it still checks each field landed its source.
% ⛔ AU_XDD's de-drift is NOT one of them: it moved to the varexo AU_G_QNM (register §1.-465),
% because its history is built at production's rate in build_dbase.m and must stay there.
g_bgp_n10b = auspac_bgp_rate();
port_x = struct( ...
    'au_ecm_pac_x', pprod('b0_x'), ...
    'au_x_pac_L1',  pprod('b1_x'), ...
    'au_x_us',      pprod('b2_x'), ...
    'au_x_fx',      0, ...                 % REVIEW ROW 1.7a (R434, register §1.-1168): the exchange-rate LEVEL in the growth law is off -- the target already carries the real rate (au_xnr_gamma), and the two together gave 1.36 on the gap against 0.81 on the equilibrium rate. [superseded] pprod('b3_x') = 0.10
    'au_g_x',       g_bgp_n10b, ...        % ROW N1.0b / R69: AUSPAC's own BGP, not production's g_x
    'au_w_x_res',   pprod('w_x_res'), ...
    'au_rho_qm',    pprod('rho_qm'), ...
    'au_psi_qm',    pprod('psi_qm'), ...
    'au_psi_qm_wd', pprod('psi_qm_wd'), ...
    'au_g_c',       g_bgp_n10b, ...        % ROW N1.0b / R69 (these four too)
    'au_g_ib',      g_bgp_n10b, ...
    'au_g_ih',      g_bgp_n10b, ...
    'au_g_g',       g_bgp_n10b, ...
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
% named state declared but the ECM still carrying the inline difference -- would leave AUSPAC
% with a live gap nothing reads, which is precisely the Check-J class this programme keeps finding.
x1_src  = fileread('exports.mod');
x1_ln   = splitlines(x1_src);
x1_code = strjoin(x1_ln(~startsWith(strtrim(x1_ln), '//')), newline);
assert(count(x1_code, 'AU_X_NR_O(-1) - log(AU_X_NR(-1))') == 0, ...
    'exports STEP L1 (C3): the ECM still carries the INLINE error-correction difference.');
assert(count(x1_code, 'au_ecm_pac_x*AU_X_NR_GAP(-1)') == 1, ...   % ROW IG3: the host is the NON-RESOURCE one
    'exports STEP L1 (C3): the ECM does not read au_ecm_pac_x*AU_X_NR_GAP(-1) exactly once.');
% ⭐ ROW IG3 (register 1.-545): the IO contents are READ from io_content_weights() (the ONE definition build_dbase.m also uses; pilot WALL 14),
% and resource exports' mining content is production's mn_xres_c -- the SAME number supply.mod carries, asserted equal to the bridge.
iw3 = io_content_weights();
% the NON-RESOURCE target's three loadings, DERIVED: the aggregate loading re-expressed on the non-resource level (au_x_wdr_eff = au_x_nr_leff = 1 - w_x_res
% by construction, so the first two are 1 -- asserted, a check that the re-expression is the right one)
set_param_value('au_xnr_wdr', pval('au_x_wdr_eff')/(1 - pval('au_w_x_res')));   % ROW XC (R428, register §1.-1161): the R72 leg au_xnr_leff left the target
% ⭐ ROW XT (programme A3, audit 3 finding 4): the target's price elasticity and share trend ESTIMATED, with the constant, by explicit OLS on the block
% range: log X_NR - au_xnr_wdr*AU_WDR_L = c + gamma*AU_RER_PQ_GAP + tau*AU_XNR_TR + one dummy per quarter 2020Q1-2021Q4. Newey-West(8) t.
% ⛔ gamma > 0 and the trend, each |t| >= 1.96, or the block STOPS (tools/a3/tr_exports_t0.m, rule R-T12). [superseded 2026-11-17, row XT] the
% reference's total-export elasticity re-expressed, au_gamma_x/(1 - au_w_x_res).
xt_ds = arrayfun(@(i) strtrim(char(dbase.dates(i))), (1:dbase.nobs)', 'UniformOutput', false);
xt_i1 = find(strcmp(xt_ds, strtrim(char(rangeOLS(1))))); xt_i2 = find(strcmp(xt_ds, strtrim(char(rangeOLS(end))))); assert(isscalar(xt_i1) && isscalar(xt_i2), 'exports ROW XT: the OLS range is not inside dbase');
xt_y = log(dbase.AU_X_NR.data(:)) - pval('au_xnr_wdr')*dbase.AU_WDR_L.data(:); xt_rer = dbase.AU_RER_PQ_GAP.data(:); xt_tr = dbase.AU_XNR_TR.data(:);
xt_r = (xt_i1:xt_i2)'; assert(all(isfinite(xt_y(xt_r))) && all(isfinite(xt_rer(xt_r))), 'exports ROW XT: a non-finite input inside the range');
xt_D = double(xt_k(xt_r) == (2020*4:2021*4+3)); xt_D = xt_D(:, any(xt_D, 1));   % a quarter outside the range gets no dummy
xt_X = [ones(numel(xt_r), 1), xt_rer(xt_r), xt_tr(xt_r), xt_D]; xt_b = xt_X \ xt_y(xt_r); xt_e = xt_y(xt_r) - xt_X*xt_b;
xt_Q = inv(xt_X'*xt_X); xt_S = (xt_X.*xt_e)'*(xt_X.*xt_e);
for xt_L = 1:8, xt_G = (xt_X(xt_L+1:end, :).*xt_e(xt_L+1:end))'*(xt_X(1:end-xt_L, :).*xt_e(1:end-xt_L)); xt_S = xt_S + (1 - xt_L/9)*(xt_G + xt_G'); end
xt_se = sqrt(diag(xt_Q*xt_S*xt_Q)); xt_t = xt_b ./ xt_se;
fprintf('ROW XT non-resource target: c %+.4f, gamma %+.4f (NW t %.2f), trend %+.4f per 100 q (NW t %.2f; %.2f %% a year), %d obs, sd %.4f; the re-expressed reference elasticity was %.4f\n', ...
    xt_b(1), xt_b(2), xt_t(2), xt_b(3), xt_t(3), 4*xt_b(3), numel(xt_r), std(xt_e), pval('au_gamma_x')/(1 - pval('au_w_x_res')));
assert(xt_b(2) > 0 && abs(xt_t(2)) >= 1.96 && abs(xt_t(3)) >= 1.96, 'exports ROW XT: the target is not identified (gamma %.4f t %.2f, trend %.4f t %.2f) -- STOP, the principal decides', xt_b(2), xt_t(2), xt_b(3), xt_t(3));
set_param_value('au_xnr_gamma', xt_b(2)); set_param_value('au_xnr_tau', xt_b(3));
assert(abs((1 - pprod('w_x_res'))/(1 - pval('au_w_x_res')) - 1) < 1e-12, 'exports ROW IG3: (1 - w_x_res)/(1 - au_w_x_res) = %.6f is not 1', (1 - pprod('w_x_res'))/(1 - pval('au_w_x_res')));
for f3 = {'c','ibx','ih','gc','gi'}, set_param_value(['au_mnio_' f3{1}], iw3.mn.(f3{1})); end
set_param_value('au_mnio_xnr', iw3.mn.xoth); set_param_value('au_mnio_xag', iw3.mn.xag);   % ROW FS3 (R414, register §1.-1136): AU_X_NR is the non-farm slice (bridge xoth); farm exports at xag
set_param_value('au_mn_xres_c', pprod('mn_xres_c'));
assert(abs(pval('au_mn_xres_c') - iw3.mn.xres) < 1e-6, 'exports ROW IG3: production mn_xres_c %.6f differs from the bridge mn_xres %.6f', pval('au_mn_xres_c'), iw3.mn.xres);
% Target: the ONLY estimated object is the OLS constant — it absorbs the level of
% production's ln_QN_m and the units of the substituted farm leg. Every slope imposed,
% so dyn_ols moves the imposed regressors to the left-hand side and fits the constant.
dbase = dyn_ols(dbase, {'AU_EXP_TARGET', 'AU_X_NR_O'}, {'AU_EXP_TARGET'}, {}, ...
                {{'au_exp_tar_const'}}, rangeOLS);
% ROW XT: dyn_ols fitted the constant with the slopes imposed and no dummies; the target's constant is the dummied fit's (the same regression as
% gamma and tau), so the level moves by the difference, in the parameter and in the series dyn_ols wrote.
xt_dc = xt_b(1) - pval('au_exp_tar_const'); dbase.AU_X_NR_O = dseries(dbase.AU_X_NR_O.data + xt_dc, dbase.dates(1), 'AU_X_NR_O'); set_param_value('au_exp_tar_const', xt_b(1));
fprintf('ROW XT: the target constant %+.6f (the fit without the 2020-21 dummies gave %+.6f)\n', xt_b(1), xt_b(1) - xt_dc);

% Perceived-law companion (standalone-only; balances the tmp/rename pair — not shipped).
dyn_ols(dbase, {}, {'AU_X_NR_O'}, {}, {{'au_x_o_drift', 'au_x_o_ar_L1'}}, rangeOLS);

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
% ROW IG3: the NON-RESOURCE gap (the host's own), the RESOURCE gap, and the composite target and gap their readers keep.
x1_gap  = dbase.AU_X_NR_O.data - log(dbase.AU_X_NR.data);
dbase.AU_X_NR_GAP = dseries(x1_gap, dbase.dates(1), 'AU_X_NR_GAP');
dbase.AU_X_RES_GAP = dseries(dbase.AU_X_RES_O.data - log(dbase.AU_X_RES.data), dbase.dates(1), 'AU_X_RES_GAP');
dbase.AU_X_O   = dseries(log(exp(dbase.AU_X_RES_O.data) + exp(dbase.AU_X_NR_O.data)), dbase.dates(1), 'AU_X_O');
dbase.AU_X_GAP = dseries(dbase.AU_X_O.data - log(dbase.AU_X.data), dbase.dates(1), 'AU_X_GAP');
% ---- ⭐ ROW IG3: THE RESOURCE HOST's TWO SPEEDS, ESTIMATED (the coefficient policy: estimate speeds). Explicit OLS, NO constant: the target's
% growth enters with weights summing to one (growth neutrality), so the regression is  dlog X_RES - dO(-1) = a*(dO - dO(-1)) + ecm*GAP(-1) + e.
% ⛔ SPEC P2: a in (0, 1] and ecm > 0, each |t| > 2, or the row STOPS -- calibrating either is the principal's call.
% ⭐ ON THE ESTIMATION TARGET AU_X_RES_O_EST (the smoothed ratio, build_dbase.m): the model's own target equals the data on history by construction.
r3o = dbase.AU_X_RES_O_EST.data; r3x = log(dbase.AU_X_RES.data); r3g = r3o - r3x;
r3do = [NaN; diff(r3o)]; r3dx = [NaN; diff(r3x)];
r3y = r3dx - [NaN; r3do(1:end-1)]; r3X = [r3do - [NaN; r3do(1:end-1)], [NaN; r3g(1:end-1)]];
r3ds = arrayfun(@(i) strtrim(char(dbase.dates(i))), (1:dbase.nobs)', 'UniformOutput', false);   % char() takes ONE dates element
r3i1 = find(strcmp(r3ds, strtrim(char(rangeOLS(1))))); r3i2 = find(strcmp(r3ds, strtrim(char(rangeOLS(end)))));
fprintf('ROW IG3 OLS range %s..%s -> rows %s / %s (dbase %s..%s)\n', strtrim(char(rangeOLS(1))), strtrim(char(rangeOLS(end))), mat2str(r3i1), mat2str(r3i2), r3ds{1}, r3ds{end});
assert(isscalar(r3i1) && isscalar(r3i2), 'exports ROW IG3: the OLS range is not inside dbase');
r3in = false(dbase.nobs, 1); r3in(r3i1:r3i2) = true;
r3k = r3in & isfinite(r3y) & all(isfinite(r3X), 2);
r3b = r3X(r3k,:) \ r3y(r3k); r3e = r3y(r3k) - r3X(r3k,:)*r3b; r3s2 = (r3e'*r3e)/(sum(r3k) - 2); r3t = r3b ./ sqrt(diag(r3s2*inv(r3X(r3k,:)'*r3X(r3k,:))));
fprintf('ROW IG3 resource host: a = %.4f (t %.2f), ecm = %.4f (t %.2f), %d obs, R2 %.3f\n', r3b(1), r3t(1), r3b(2), r3t(2), sum(r3k), 1 - var(r3e)/var(r3y(r3k)));
assert(r3b(1) > 0 && r3b(1) <= 1 && abs(r3t(1)) > 2 && r3b(2) > 0 && abs(r3t(2)) > 2, ...
    'exports ROW IG3 (SPEC P2): the resource host is not identified (a %.4f t %.2f, ecm %.4f t %.2f) -- STOP, the principal decides', r3b(1), r3t(1), r3b(2), r3t(2));
set_param_value('au_xres_a', r3b(1)); set_param_value('au_ecm_xres', r3b(2));
dbase.res_AU_X_RES = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_RES');
%% ---- ⭐⭐⭐ ROW FS3 (R414, register §1.-1136): THE FARM EXPORT HOST's TWO SPEEDS, ESTIMATED, the resource host's regression on the same range (no constant: growth
%% neutrality). The target is log farm VA plus the range-mean export share (θ = 1 IMPOSED, R414). AU_Q_AG_EST is farm VA from build_dbase.m (the column
%% build_sector_layer.m writes AU_Q_AG from, which runs after this block). ⛔ The SPEC P2 stop rule as the resource host's: a in (0, 1], ecm > 0, each |t| > 2.
f3q = log(dbase.AU_Q_AG_EST.data); f3x = log(dbase.AU_X_AG.data); f3in = r3in & isfinite(f3q) & isfinite(f3x);
f3c = mean(f3x(f3in) - f3q(f3in)); set_param_value('au_xag_const', f3c);
f3o = f3q + f3c; f3g = f3o - f3x; f3do = [NaN; diff(f3o)]; f3dx = [NaN; diff(f3x)];
f3y = f3dx - [NaN; f3do(1:end-1)]; f3X = [f3do - [NaN; f3do(1:end-1)], [NaN; f3g(1:end-1)]];
f3k = f3in & isfinite(f3y) & all(isfinite(f3X), 2);
f3b = f3X(f3k,:) \ f3y(f3k); f3e = f3y(f3k) - f3X(f3k,:)*f3b; f3s2 = (f3e'*f3e)/(sum(f3k) - 2); f3t = f3b ./ sqrt(diag(f3s2*inv(f3X(f3k,:)'*f3X(f3k,:))));
fprintf('ROW FS3 farm export host: a = %.4f (t %.2f), ecm = %.4f (t %.2f), const %.4f, %d obs, R2 %.3f\n', f3b(1), f3t(1), f3b(2), f3t(2), f3c, sum(f3k), 1 - var(f3e)/var(f3y(f3k)));
assert(f3b(1) > 0 && f3b(1) <= 1 && abs(f3t(1)) > 2 && f3b(2) > 0 && abs(f3t(2)) > 2, ...
    'exports ROW FS3 (SPEC P2): the farm export host is not identified (a %.4f t %.2f, ecm %.4f t %.2f) -- STOP, the principal decides', f3b(1), f3t(1), f3b(2), f3t(2));
set_param_value('au_xag_a', f3b(1)); set_param_value('au_ecm_xag', f3b(2));
dbase.AU_X_AG_O = dseries(f3o, dbase.dates(1), 'AU_X_AG_O'); dbase.AU_X_AG_GAP = dseries(f3g, dbase.dates(1), 'AU_X_AG_GAP');
dbase.res_AU_X_AG_O = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_AG_O'); dbase.res_AU_X_AG = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_AG');
% the COMPOSITE target and gap (written above, before the farm target existed) re-written with the farm leg, as exports.mod's AU_X_O now reads it
dbase.AU_X_O   = dseries(log(exp(dbase.AU_X_RES_O.data) + exp(dbase.AU_X_NR_O.data) + exp(f3o)), dbase.dates(1), 'AU_X_O');
dbase.AU_X_GAP = dseries(dbase.AU_X_O.data - log(dbase.AU_X.data), dbase.dates(1), 'AU_X_GAP');
%% ---- REVIEW ROW 1.7b (register 1.-1170): THE NON-RESOURCE HOST ON AUSTRALIAN DATA. The ported error-correction speed (0.3749 a quarter) is rejected by
%% the host's own law on Australian data at t -14 to -18 in every sample; the data put the speed near 0.06 and show the target's CHANGE (world demand,
%% the real exchange rate) reaching exports in the same quarter at about a quarter of its weight. The law estimated, with the target as fitted above, the
%% BGP drift imposed and the ported world-gap term moved to the left:
%%   dlog X_NR - g - us_ported = ec*GAP(-1) + L1*(dlog X_NR(-1) - g) + do*(dO - g) + e,   no constant (growth neutrality: every term is zero on the BGP).
%% Three samples are printed: the full range, the range ex 2020Q1-2021Q4 as a dependent observation (the closed border; the convention of the employment
%% and consumption blocks), and the range to 2019Q4. AUSPAC_XK sets what ships: 'native' (default) = the ex-2020Q1-2021Q4 fit, an insignificant leg IMPOSED 0;
%% 'ported' = the reference's two speeds and no change term (the model before this row).
n7g = pval('au_g_x')/100; n7x = log(dbase.AU_X_NR.data); n7dx = [NaN; diff(n7x)] - n7g; n7gap = x1_gap(:); n7do = [NaN; diff(dbase.AU_X_NR_O.data(:))] - n7g;
n7us = (dbase.AU_YHAT_US.data(:)/100)/(1 - pval('au_w_x_res'));   % ROW XT: the US-gap leg's regressor (percent gap -> fraction, the visible /100), as the host reads it
n7y = n7dx; n7X = [[NaN; n7gap(1:end-1)], [NaN; n7dx(1:end-1)], n7do];
n7c1 = find(strcmp(r3ds, '2020Q1')); n7c2 = find(strcmp(r3ds, '2021Q4')); assert(isscalar(n7c1) && isscalar(n7c2), 'exports REVIEW ROW 1.7b: 2020Q1-2021Q4 is not inside dbase');
n7cov = false(dbase.nobs, 1); n7cov(n7c1:n7c2) = true; n7pre = false(dbase.nobs, 1); n7pre(1:n7c1-1) = true;
n7base = r3in & isfinite(n7y) & all(isfinite(n7X), 2);
% ⭐ ROW XT (audit 3 finding 12, trade part): the US-gap leg under this row's own rule, on the shipping sample (ex 2020Q1-2021Q4), beside the three speeds.
% |t| >= 2 ships the estimate; else IMPOSED 0. The three speeds are then fitted with the leg at its shipped value on the left. [superseded 2026-11-17,
% row XT] the reference's ported b2_x on the left.
n7k4 = n7base & isfinite(n7us) & ~n7cov; n7X4 = [n7X(n7k4, :), n7us(n7k4)]; n7b4 = n7X4 \ n7y(n7k4); n7e4 = n7y(n7k4) - n7X4*n7b4;
n7t4 = n7b4 ./ sqrt(diag(((n7e4'*n7e4)/(sum(n7k4) - 4))*inv(n7X4'*n7X4)));
if strcmp(getenv('AUSPAC_XK'), 'ported'), n7us_ship = pprod('b2_x'); n7ustag = 'PORTED (AUSPAC_XK=ported: production b2_x)';
elseif abs(n7t4(4)) >= 2, n7us_ship = n7b4(4); n7ustag = sprintf('ESTIMATED (ROW XT, ex 2020Q1-2021Q4, %d obs: %.4f, t %.2f; ported b2_x %.4f)', sum(n7k4), n7b4(4), n7t4(4), pprod('b2_x'));
else, n7us_ship = 0; n7ustag = sprintf('IMPOSED 0 (ROW XT: estimated %+.4f, t %.2f, |t| < 2, ex 2020Q1-2021Q4, %d obs; ported b2_x %.4f)', n7b4(4), n7t4(4), sum(n7k4), pprod('b2_x')); end
set_param_value('au_x_us', n7us_ship); n7y = n7dx - n7us_ship*n7us; n7base = n7base & isfinite(n7y);
fprintf('ROW XT US-gap leg: %+.4f (t %.2f) beside ec %+.4f, L1 %+.4f, do %+.4f -> ships %+.4f\n', n7b4(4), n7t4(4), n7b4(1), n7b4(2), n7b4(3), n7us_ship);
n7S = {'full range', n7base; 'ex 2020Q1-2021Q4', n7base & ~n7cov; 'to 2019Q4', n7base & n7pre}; n7R = struct('b', {}, 't', {}, 'se', {}, 'n', {}, 'r2', {});
for n7i = 1:3
    n7k = n7S{n7i, 2}; n7b = n7X(n7k,:) \ n7y(n7k); n7e = n7y(n7k) - n7X(n7k,:)*n7b; n7V = ((n7e'*n7e)/(sum(n7k) - 3))*inv(n7X(n7k,:)'*n7X(n7k,:));
    n7R(n7i) = struct('b', n7b, 't', n7b ./ sqrt(diag(n7V)), 'se', sqrt(diag(n7V)), 'n', sum(n7k), 'r2', 1 - (n7e'*n7e)/sum((n7y(n7k) - mean(n7y(n7k))).^2));
    fprintf('REVIEW ROW 1.7b non-resource host, %-18s: ec %+.4f (s.e. %.4f, t %.2f; t against the ported %.4f: %.2f), L1 %+.4f (t %.2f), do %+.4f (t %.2f), %d obs, R2 %.3f\n', ...
        n7S{n7i, 1}, n7b(1), n7R(n7i).se(1), n7R(n7i).t(1), pprod('b0_x'), (n7b(1) - pprod('b0_x'))/n7R(n7i).se(1), n7b(2), n7R(n7i).t(2), n7b(3), n7R(n7i).t(3), sum(n7k), n7R(n7i).r2);
end
n7env = getenv('AUSPAC_XK'); if isempty(n7env), n7env = 'native'; end
if strcmp(n7env, 'native')
    assert(n7R(2).b(1) > 0 && n7R(2).b(1) < 1 && abs(n7R(2).t(1)) > 2, 'exports REVIEW ROW 1.7b: the native EC speed is not identified (%.4f, t %.2f) -- STOP, or set AUSPAC_XK=ported', n7R(2).b(1), n7R(2).t(1));
    n7ship = n7R(2).b; n7ship(abs(n7R(2).t) < 2) = 0;
    set_param_value('au_ecm_pac_x', n7ship(1)); set_param_value('au_x_pac_L1', n7ship(2)); set_param_value('au_x_do', n7ship(3));
    n7tag = sprintf('ESTIMATED, ex 2020Q1-2021Q4 (%d obs): ec %.4f (s.e. %.4f, t %.2f), L1 %.4f (t %.2f), do %.4f (t %.2f); a leg with |t| < 2 is IMPOSED 0; ported ec %.4f, L1 %.4f', ...
        n7R(2).n, n7R(2).b(1), n7R(2).se(1), n7R(2).t(1), n7R(2).b(2), n7R(2).t(2), n7R(2).b(3), n7R(2).t(3), pprod('b0_x'), pprod('b1_x'));
else
    assert(strcmp(n7env, 'ported'), 'exports REVIEW ROW 1.7b: AUSPAC_XK must be native or ported');
    set_param_value('au_x_do', 0); n7tag = 'PORTED (AUSPAC_XK=ported: the reference''s speeds and no change term, the model before REVIEW ROW 1.7b)';
end
fprintf('REVIEW ROW 1.7b ships: au_ecm_pac_x %.4f, au_x_pac_L1 %.4f, au_x_do %.4f -- %s\n', pval('au_ecm_pac_x'), pval('au_x_pac_L1'), pval('au_x_do'), n7tag);
x1_gapf = x1_gap(isfinite(x1_gap));
assert(~isempty(x1_gapf) && std(x1_gapf) > 1e-8, ...
    'exports STEP L1 (C4): AU_X_GAP has no variation (std %.3e); the error-correction channel is dead', std(x1_gapf));
fprintf('STEP L1 exports: AU_X_GAP named (was inline); std %.6f over %d finite obs\n', std(x1_gapf), numel(x1_gapf));

dbase.res_AU_X_NR = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_NR');

fid = fopen('exports_block_report.txt', 'w');
fprintf(fid, 'AUSPAC exports — PRODUCTION''S GROWTH-FORM ECM, term for term (rule P64, R3); NOT a PAC host\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target constant %s..%s (the only estimated object)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, 'WHY NOT A PAC HOST (exports.mod header): production''s export equation (au_pac.mod:2967)\n');
fprintf(fid, 'is a growth-form ECM with no forward expectation and no growth-neutrality term — the\n');
fprintf(fid, 'P58 wages class (R3 §5 amendment). The architecture kept here is production''s own.\n\n');

fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed) ====\n');
fprintf(fid, '  REVIEW ROW 1.7b (register 1.-1170), the non-resource host: %s\n', n7tag);
fprintf(fid, '  %-24s = %+.10f   <- the EC speed on the log gap (production b0_x = %+.4f)\n', 'au_ecm_pac_x', pval('au_ecm_pac_x'), pprod('b0_x'));
fprintf(fid, '  %-24s = %+.10f   <- on (dlog X(-1) - g_x/100) (production b1_x = %+.4f)\n', 'au_x_pac_L1', pval('au_x_pac_L1'), pprod('b1_x'));
fprintf(fid, '  %-24s = %+.10f   <- on (diff(AU_X_NR_O) - g_x/100): the target''s change in the same quarter (no production counterpart)\n', 'au_x_do', pval('au_x_do'));
for n7i = 1:3, fprintf(fid, '    %-18s: ec %+.4f (s.e. %.4f, t %.2f; t against the ported speed %.2f), L1 %+.4f (t %.2f), do %+.4f (t %.2f), %d obs, R2 %.3f\n', n7S{n7i, 1}, n7R(n7i).b(1), n7R(n7i).se(1), n7R(n7i).t(1), (n7R(n7i).b(1) - pprod('b0_x'))/n7R(n7i).se(1), n7R(n7i).b(2), n7R(n7i).t(2), n7R(n7i).b(3), n7R(n7i).t(3), n7R(n7i).n, n7R(n7i).r2); end
fprintf(fid, '  %-24s = %+.10f   <- %s; on AU_YHAT_US/100 [percent gap -> fraction]\n', 'au_x_us', pval('au_x_us'), n7ustag);
fprintf(fid, '  %-24s = %+.10f   <- b3_x  on AU_S_GAP/100   [percent gap -> fraction]\n', 'au_x_fx', pval('au_x_fx'));
fprintf(fid, '  %-24s = %+.10f   <- BGP rate, auspac_bgp_rate() (R69; production''s g_x 0.75 NOT used; %%/q, /100 in the fraction host) [label RV1.7]\n', 'au_g_x', pval('au_g_x'));
fprintf(fid, '  %-24s = %+.10f   <- w_x_res on (AU_ELS_L - AU_QM_TREND) (label corrected RV1.7; exports.mod:78); AU_QM_TREND is\n', 'au_w_x_res', pval('au_w_x_res'));
fprintf(fid, '                              EXOGENOUS — a TREND DRIVER in auspac_baseline''s TRENDS list, drift\n');
fprintf(fid, '                              DERIVED from its own history (rule P64 §4(2); the §1.-82/-84 class)\n');
fprintf(fid, '  %-24s = %+.10f   <- rho_qm    (q_m_gap AR, :2282)\n', 'au_rho_qm', pval('au_rho_qm'));
fprintf(fid, '  %-24s = %+.10f   <- psi_qm    (DEAD in production at 0; carried, not dropped)\n', 'au_psi_qm', pval('au_psi_qm'));
fprintf(fid, '  %-24s = %+.10f   <- psi_qm_wd on AU_YHAT_US(-1)/100\n', 'au_psi_qm_wd', pval('au_psi_qm_wd'));
fprintf(fid, '  %-24s = %+.10f   <- BGP rate, auspac_bgp_rate() (R69; production''s g_c NOT used)\n',  'au_g_c',  pval('au_g_c'));
fprintf(fid, '  %-24s = %+.10f   <- BGP rate, auspac_bgp_rate() (R69; production''s g_ib NOT used)\n', 'au_g_ib', pval('au_g_ib'));
fprintf(fid, '  %-24s = %+.10f   <- BGP rate, auspac_bgp_rate() (R69; production''s g_ih NOT used)\n', 'au_g_ih', pval('au_g_ih'));
fprintf(fid, '  %-24s = %+.10f   <- BGP rate, auspac_bgp_rate() (R69; production''s g_g NOT used)\n',  'au_g_g',  pval('au_g_g'));
fprintf(fid, '  PORT LANDED (live values equal their sources to 1e-12 -- production''s, or auspac_bgp_rate() for the g_* drifts) : %s\n\n', string(port_ok));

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
fprintf(fid, 'are absent (no series); production''s eps_q_m has no auspac counterpart, so AU_QM_GAP\n');
fprintf(fid, 'carries no residual — it is still DRIVEN (by AU_YHAT_US, and by the commodity gap at\n');
fprintf(fid, 'production''s compiled psi_qm = 0); it is not a deterministic path.\n');
fprintf(fid, '[superseded 2026-10-27, row SP.N1 (R352)] "AU_QM_GAP carries no residual": it now carries res_AU_QM_GAP (varexo, exports.mod) -- production''s eps_q_m on the MEASURED mining cycle\n');
fprintf(fid, '(data/build_dbase.m: the HP(1600) cycle of log mining VA less capacity); zero in projection. Switch AUSPAC_N1_GAPS=0 reverts the history.\n');
fprintf(fid, 'The P64-RETIRED objects: pac_x, the h_pac_x mint, the GN correction, the perceived\n');
fprintf(fid, 'AU_S_GAP law, the AU_X_TARGET composite — production has none of them on this equation.\n');
fprintf(fid, '\nROW IG3 (register 1.-545): THE SPLIT. resource host ESTIMATED: au_xres_a = %+.6f (t %.2f), au_ecm_xres = %+.6f (t %.2f), %d obs; READ: au_mn_xres_c %.6f, au_mnio_* from io_content_weights(); FARM buffer withdrawn\n', ...
        r3b(1), r3t(1), r3b(2), r3t(2), sum(r3k), pval('au_mn_xres_c'));
% ROW IG3: the new parameters, each under the Check V tag it carries
fprintf(fid, '\n=== ROW IG3: ESTIMATED -- the resource host''s speeds, OLS on AU_X_RES_O_EST, no constant (growth neutrality) ===\n');
fprintf(fid, '  %-24s = %+.10f   (t %.2f)\n', 'au_xres_a', pval('au_xres_a'), r3t(1)); fprintf(fid, '  %-24s = %+.10f   (t %.2f)\n', 'au_ecm_xres', pval('au_ecm_xres'), r3t(2));
fprintf(fid, '\n=== ROW IG3: DERIVED from the ABS 5209 IO bridge rows (data/io_bridge_coefficients.csv) through io_content_weights() -- mining VA content per $ of each leg; not a production port ===\n');
for f3 = {'c','ibx','ih','gc','gi','xnr','xag'}, fprintf(fid, '  %-24s = %+.10f\n', ['au_mnio_' f3{1}], pval(['au_mnio_' f3{1}])); end
fprintf(fid, '\n=== ROW IG3: DERIVED -- the non-resource target''s loadings, the aggregate loading / (1 - au_w_x_res) ===\n');
fprintf(fid, '  %-24s = %+.10f\n', 'au_xnr_wdr', pval('au_xnr_wdr'));
fprintf(fid, '\n=== ROW XT (programme A3): ESTIMATED -- the non-resource target, OLS on the block range with one dummy per quarter 2020Q1-2021Q4, Newey-West(8) ===\n');
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW XT: the competitiveness level, NW t %.2f, %d obs; the re-expressed reference value was %.4f)\n', 'au_xnr_gamma', pval('au_xnr_gamma'), xt_t(2), numel(xt_r), pval('au_gamma_x')/(1 - pval('au_w_x_res')));
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW XT: the share trend per 100 quarters on AU_XNR_TR, NW t %.2f; %.2f %% a year; frozen on the projection)\n', 'au_xnr_tau', pval('au_xnr_tau'), xt_t(3), 4*pval('au_xnr_tau'));
fprintf(fid, '  (au_exp_tar_const, under "estimated" above, is the same regression''s constant.)\n');
fprintf(fid, '  au_xnr_leff                REMOVED (ROW XC (R428, register §1.-1161)): R72''s supply leg left the non-resource target\n');
fprintf(fid, '\n=== ROW FS3 (R414, register §1.-1136): ESTIMATED -- the farm export host, OLS on the resource host''s range, no constant (growth neutrality) ===\n');
fprintf(fid, '  %-24s = %+.10f   (t %.2f)\n', 'au_xag_a', pval('au_xag_a'), f3t(1)); fprintf(fid, '  %-24s = %+.10f   (t %.2f)\n', 'au_ecm_xag', pval('au_ecm_xag'), f3t(2));
fprintf(fid, '  %-24s = %+.10f   (ESTIMATED: the range mean of log(X_AG/Q_AG), %d obs -- the imposed θ = 1 target''s level)\n', 'au_xag_const', pval('au_xag_const'), sum(f3in));
fprintf(fid, '\nEXPORTS BLOCK: PORTED\n');
fclose(fid);

cherrypick('exports', fullfile('..', 'simulation', 'estimation', 'exports'), ...
    {'AU_EXP_ECM', 'AU_EXP_TARGET', 'AU_X_NR_GAP', 'AU_X_AG_ECM', 'AU_X_AG_GAP', 'AU_X_AG_O', 'AU_X_RES_ECM', 'AU_X_RES_GAP', 'AU_X_RES_O', 'AU_MN_DOM', 'AU_X_SUM', 'AU_X_O', 'AU_X_GAP', ...   % ROW IG3 (register 1.-545): RULE 15, every name in the same edit
     'AU_BUF_M', 'AU_IB', 'AU_QM_GAP', 'AU_XDD'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('exports block: ported (production ECM), cherrypicked\n');
type('exports_block_report.txt');
