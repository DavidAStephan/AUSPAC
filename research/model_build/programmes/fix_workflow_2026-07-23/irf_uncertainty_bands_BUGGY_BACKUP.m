% irf_uncertainty_bands.m  --  C18: Parameter-uncertainty fan for the 100bp monetary IRF
%
% PURPOSE: Draw N independent-normal parameter vectors from the 8-15 most transmission-
%   relevant estimated parameters, run the REGIME=0 (VAR, purely backward) IRF for each
%   draw, and report 16/50/84 percentile bands for yhat_au, pi_au, and u_gap.
%
% APPROACH:
%   1. Run Dynare once (REGIME=0) to compile the model and get M_ / oo_.
%   2. For each draw, perturb M_.params in-place, recompute the sparse dynamic
%      Jacobian g1 via au_pac.dynamic_g1(...), and solve T = -(J0\Jm1), R = -(J0\Jexo).
%   3. Simulate the IRF from Y(:,1) = R(:,ji) * 0.25/std_eps_i  (100bp shock).
%   4. Collect yhat_au, pi_au, u_gap at each horizon; compute percentile bands.
%
% GN REMINT: when b0_ih changes, kappa_pac_ih is analytically recomputed per the FR-BDF
%   formula: kappa_pac_ih = b0_ih*(1-rho_ih_aux)/(1-(1-b0_ih)*beta_pac*rho_ih_aux).
%   kappa_c_gn is NOT reminted per draw (its aux_consumption_dd.mod route requires a full
%   Dynare compile); it is kept at the baseline value — a documented shortcut.
%   This means consumption-GN uncertainty is excluded from the fan; see report caveat.
%
% SHORTCUT DOCUMENTED: parameters are drawn as independent normals per block (not from a
%   joint posterior). This understates cross-parameter covariance uncertainty (e.g.
%   b0_c / alpha_c_r are jointly estimated) but is acceptable for a first-pass uncertainty
%   audit. The bootstrap-block SE from results_bootstrap_ses.txt is used for b0_c where
%   available (the HAC SE is used as the fallback for other parameters).
%
% RUN:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_uncertainty_bands"
%   (or run from the main AUSPAC dynare dir)
%   Output: irf_uncertainty_bands_results.mat + irf_uncertainty_bands_report.txt
%
% UNITS DOCTRINE: the model uses a two-class scheme.
%   percent-class: yhat_au, pi_au, i_au, i_gap  (already in %)
%   fraction-class: u_gap (0.01 = 1pp unemployment gap), b0_c, b0_ih etc.
%   Standard errors must be consistent with the estimation units.
%
% Written: 2026-07-23 for C18-irf-uncertainty-bands.

rng(20260723);   % reproducible draws

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

%% --- Step 1: compile model under REGIME=0 -----------------------------------
dynare au_pac.mod -DREGIME=0 nograph nolog

%% --- Step 2: baseline IRF (identical to check_bk_var) ----------------------
n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;
yy0 = repmat(ys, 3, 1); x0 = zeros(1, ne);
g1base = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
    M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1base(:,        1 :   n);
J0   = g1base(:,    n + 1 : 2*n);
Jexo = g1base(:,  3*n + 1 : 3*n + ne);
T0   = -(J0 \ Jm1);
R0   = -(J0 \ Jexo);

H = 40;   % IRF horizon (40 quarters = 10 years; adequate for monetary peak)
ji = find(strcmp(M_.exo_names, 'eps_i'), 1);
stdv_eps_i = sqrt(M_.Sigma_e(ji, ji));
sc = 0.25 / stdv_eps_i;   % 100bp shock normalisation

% Extract baseline variable rows
row_yhat = find(strcmp(M_.endo_names, 'yhat_au'), 1);
row_pi   = find(strcmp(M_.endo_names, 'pi_au'),   1);
row_ugap = find(strcmp(M_.endo_names, 'u_gap'),   1);

% Compute baseline IRF
% NORMALISATION: 100bp = 0.25pp/q (convention: eps_i ~N(0, stdv^2), shock = 0.25/stdv * stdv = 0.25)
% Y(:,1) = R(:,ji)*stdv_eps_i*sc  where  sc = 0.25/stdv_eps_i  => Y(:,1) = R(:,ji)*0.25
impulse_100bp = stdv_eps_i * sc;   % = 0.25 (pp/q)
Y0 = zeros(n, H);
Y0(:, 1) = R0(:, ji) * impulse_100bp;
for t = 2:H, Y0(:, t) = T0 * Y0(:, t-1); end
% yhat_au is fraction-class (0.01 = 1pp output gap) -> *100 to get percent
% pi_au  is percent-class (already %/quarter)         -> no rescale
% u_gap  is fraction-class (0.01 = 1pp unemployment)  -> *100 to get pp
yhat_base = Y0(row_yhat, :) * 100;
pi_base   = Y0(row_pi,   :);
ugap_base = Y0(row_ugap, :) * 100;

[~, ytrough_q] = min(yhat_base);
fprintf('Baseline: yhat_au trough %.4f%% @Q%d (pin = -0.339%% @Q7)\n', yhat_base(ytrough_q), ytrough_q);

%% --- Step 3: parameter inventory + SE table ---------------------------------
% Transmission-relevant estimated parameters (C18 spec):
%
% b0_c   : ECM speed consumption.  SE = 0.0686 (classical OLS; results_hac_tstats.txt)
%           Note: bootstrap block SE = 0.0138 is likely understated (chi-clamp); classical used.
% b0_ih  : ECM speed housing inv.  SE = 0.0767 (classical; results_hac_tstats.txt)
%           kappa_pac_ih reminted analytically per draw.
% b0_n   : ECM speed employment.   SE = 0.0365 (classical; results_hac_tstats.txt)
% b0_pQ  : ECM speed VA price.     SE = 0.0566 (classical; results_hac_tstats.txt)
% alpha_i: Taylor inflation coeff. SE = 0.10   (calibration uncertainty; sub-Taylor finding)
% omega_lh: mortgage cash-rate share. SE = 0.072 (delta-method from mortgage OLS)
% rho_lh : mortgage smoothing.     SE ≈ 0.0387 (0.7996/20.65 from results_mortgage_anchor.txt)
% kappa_w_raw: wage-Phillips raw slope. SE = 0.2003 (classical; results_hac_tstats.txt)
%           -> model kappa_w = kappa_w_raw / lambda_pv (lambda_pv = 0.0976, fixed)
% sigma_nm: CES sub. elasticity.   SE = 0.12 (Bayesian posterior SD; ces_2026_calibration_nm.mat)
%           -> cascades to gamma_ulc_nm, gamma_uck_nm (alpha_nm = 0.35 fixed)

params_list = {
%   name       baseline   SE      floor   cap
    'b0_c',    0.2006,   0.0686,  0.01,  0.99;
    'b0_ih',   0.2974,   0.0767,  0.01,  0.99;
    'b0_n',    0.5034,   0.0365,  0.01,  0.99;
    'b0_pQ',   0.2577,   0.0566,  0.01,  0.99;
    'alpha_i', 0.3001,   0.1000,  0.05,  0.80;
    'omega_lh',0.8829,   0.0720,  0.10,  0.99;
    'rho_lh',  0.7996,   0.0387,  0.50,  0.99;
};
kappa_w_raw_base = 0.1793;
kappa_w_raw_se   = 0.2003;
lambda_pv        = 0.0976;  % pv_u_gap rescale factor (from results_wage_phillips.txt comment)
sigma_nm_base    = 0.5366;
sigma_nm_se      = 0.1200;  % Bayesian posterior SD (ces_2026_calibration_nm.mat)
alpha_nm         = 0.35;    % calibrated, fixed

np = size(params_list, 1);

%% --- Step 4: find param indices in M_.params --------------------------------
pidx = zeros(np, 1);
for k = 1:np
    pidx(k) = find(strcmp(M_.param_names, params_list{k,1}), 1);
    if isnan(pidx(k)) || isempty(pidx(k))
        error('Parameter ''%s'' not found in M_.param_names', params_list{k,1});
    end
end
idx_kw   = find(strcmp(M_.param_names, 'kappa_w'), 1);
idx_snm  = find(strcmp(M_.param_names, 'sigma_nm'), 1);
idx_gulc = find(strcmp(M_.param_names, 'gamma_ulc_nm'), 1);
idx_guck = find(strcmp(M_.param_names, 'gamma_uck_nm'), 1);
idx_kpih = find(strcmp(M_.param_names, 'kappa_pac_ih'), 1);
rho_ih_aux_val  = 0.699;
beta_pac_val    = 0.98;

fprintf('Param indices: b0_c=%d b0_ih=%d b0_n=%d b0_pQ=%d alpha_i=%d omega_lh=%d rho_lh=%d kappa_w=%d sigma_nm=%d\n', ...
    pidx(1), pidx(2), pidx(3), pidx(4), pidx(5), pidx(6), pidx(7), idx_kw, idx_snm);

%% --- Step 5: Monte Carlo draws ----------------------------------------------
N = 50;
irf_yhat = NaN(N, H);
irf_pi   = NaN(N, H);
irf_ugap = NaN(N, H);

params_baseline = M_.params;
fprintf('\nRunning %d parameter draws...\n', N);
t_start = tic;
bad_draws = 0;

for d = 1:N
    p = params_baseline;

    % draw named params
    for k = 1:np
        lo = params_list{k,4}; hi = params_list{k,5};
        drawn = params_list{k,2} + params_list{k,3} * randn();
        p(pidx(k)) = max(lo, min(hi, drawn));
    end

    % kappa_w via raw pre-rescale slope
    kw_raw = max(0, kappa_w_raw_base + kappa_w_raw_se * randn());
    p(idx_kw) = kw_raw / lambda_pv;

    % sigma_nm -> cascade to CES pass-throughs
    snm = max(0.1, min(1.5, sigma_nm_base + sigma_nm_se * randn()));
    p(idx_snm)  = snm;
    p(idx_gulc) = (1 - alpha_nm) * snm;
    p(idx_guck) = alpha_nm * snm;

    % kappa_pac_ih: analytical GN remint from drawn b0_ih
    b0_ih_d   = p(pidx(2));
    p(idx_kpih) = b0_ih_d * (1 - rho_ih_aux_val) / (1 - (1 - b0_ih_d) * beta_pac_val * rho_ih_aux_val);

    % recompute Jacobian with perturbed params
    M_.params = p;
    try
        g1d = full(au_pac.dynamic_g1(yy0, x0, p, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    catch ME
        bad_draws = bad_draws + 1;
        M_.params = params_baseline;
        continue
    end

    Jm1d  = g1d(:,        1 :   n);
    J0d   = g1d(:,    n + 1 : 2*n);
    Jexod = g1d(:,  3*n + 1 : 3*n + ne);

    if rcond(J0d) < 1e-14
        bad_draws = bad_draws + 1;
        M_.params = params_baseline;
        continue
    end

    Td = -(J0d \ Jm1d);
    Rd = -(J0d \ Jexod);

    maxeig_d = max(abs(eig(Td)));
    if maxeig_d > 1.05
        bad_draws = bad_draws + 1;
        M_.params = params_baseline;
        continue
    end

    Yd = zeros(n, H);
    Yd(:, 1) = Rd(:, ji) * impulse_100bp;
    for t = 2:H, Yd(:, t) = Td * Yd(:, t-1); end

    irf_yhat(d, :) = Yd(row_yhat, :) * 100;
    irf_pi(d, :)   = Yd(row_pi,   :);
    irf_ugap(d, :) = Yd(row_ugap, :) * 100;

    M_.params = params_baseline;

    if mod(d, 10) == 0
        fprintf('  Draw %d/%d (%.1fs elapsed, %d bad so far)\n', d, N, toc(t_start), bad_draws);
    end
end

M_.params = params_baseline;
fprintf('Done: %d total draws, %d bad, %d kept (%.1fs)\n', N, bad_draws, N-bad_draws, toc(t_start));

%% --- Step 6: percentile bands -----------------------------------------------
pct = [16, 50, 84];
band_yhat = prctile(irf_yhat, pct, 1);
band_pi   = prctile(irf_pi,   pct, 1);
band_ugap = prctile(irf_ugap, pct, 1);

%% --- Step 7: report ---------------------------------------------------------
lines = {};
lines{end+1} = '=== C18 IRF Uncertainty Bands — 100bp eps_i, REGIME=0 (VAR backward) ===';
lines{end+1} = sprintf('Generated: %s', datestr(now));
lines{end+1} = sprintf('N=%d total draws, %d bad (kept %d), horizon H=%d quarters', N, bad_draws, N-bad_draws, H);
lines{end+1} = '';
lines{end+1} = 'Parameters perturbed (9 total):';
for k = 1:np
    lines{end+1} = sprintf('  %-12s  baseline=%.4f  SE=%.4f  [%.2f, %.2f]', ...
        params_list{k,1}, params_list{k,2}, params_list{k,3}, params_list{k,4}, params_list{k,5});
end
lines{end+1} = sprintf('  %-12s  baseline=%.4f  SE=%.4f  [0, 1] (raw pre-rescale -> model kappa_w=raw/%.4f)', ...
    'kappa_w_raw', kappa_w_raw_base, kappa_w_raw_se, lambda_pv);
lines{end+1} = sprintf('  %-12s  baseline=%.4f  SE=%.4f  [0.1, 1.5] (Bayesian posterior SD; cascades to gamma_ulc/uck)', ...
    'sigma_nm', sigma_nm_base, sigma_nm_se);
lines{end+1} = '';
lines{end+1} = 'Shortcut: independent normals per parameter (no joint posterior covariance).';
lines{end+1} = 'kappa_c_gn NOT reminted per draw (requires aux_consumption_dd.mod compile; kept at baseline).';
lines{end+1} = 'kappa_pac_ih analytically reminted per draw: b0_ih*(1-rho_ih_aux)/(1-(1-b0_ih)*beta_pac*rho_ih_aux).';
lines{end+1} = '';
lines{end+1} = sprintf('%-6s  %8s  %8s  %8s  %8s  %8s  %8s  %8s  %8s  %8s', ...
    'Q', 'yhat_p16', 'yhat_p50', 'yhat_p84', 'pi_p16', 'pi_p50', 'pi_p84', 'u_p16', 'u_p50', 'u_p84');
lines{end+1} = sprintf('%-6s  %8s  %8s  %8s  %8s  %8s  %8s  %8s  %8s  %8s', ...
    '------', '--------', '--------', '--------', '--------', '--------', '--------', '--------', '--------', '--------');
for h = 1:H
    lines{end+1} = sprintf('Q%-5d  %8.4f  %8.4f  %8.4f  %8.4f  %8.4f  %8.4f  %8.4f  %8.4f  %8.4f', ...
        h, ...
        band_yhat(1,h), band_yhat(2,h), band_yhat(3,h), ...
        band_pi(1,h),   band_pi(2,h),   band_pi(3,h), ...
        band_ugap(1,h), band_ugap(2,h), band_ugap(3,h));
end

% PIN CHECK
pin_q   = 7;
pin_val = -0.339;
yhat_at_pin = band_yhat(:, pin_q);
pin_pctile  = 100 * mean(irf_yhat(~isnan(irf_yhat(:,pin_q)), pin_q) <= pin_val);
pin_inside  = (pin_val >= yhat_at_pin(1)) && (pin_val <= yhat_at_pin(3));
lines{end+1} = '';
lines{end+1} = sprintf('=== PIN CHECK: yhat_au @Q%d (pin = %.4f%%) ===', pin_q, pin_val);
lines{end+1} = sprintf('  p16=%.4f%%  p50=%.4f%%  p84=%.4f%%  baseline=%.4f%%', ...
    yhat_at_pin(1), yhat_at_pin(2), yhat_at_pin(3), yhat_base(pin_q));
lines{end+1} = sprintf('  Pin sits at p%.1f of the draw distribution', pin_pctile);
if pin_inside
    lines{end+1} = '  VERDICT: pin INSIDE the 16-84 credible band';
else
    lines{end+1} = '  VERDICT: pin OUTSIDE the 16-84 credible band — review needed';
end

% BAND WIDTH SUMMARY
lines{end+1} = '';
lines{end+1} = '=== BAND WIDTH SUMMARY (68% credible range = p84-p16) ===';
[~, ytrough_q2] = min(band_yhat(2,:));
lines{end+1} = sprintf('  yhat_au @ trough (Q%d): p50=%.4f%%  width=%.4f pp', ...
    ytrough_q2, band_yhat(2,ytrough_q2), band_yhat(3,ytrough_q2)-band_yhat(1,ytrough_q2));
[~, pi_peak_q] = max(abs(band_pi(2,:)));
lines{end+1} = sprintf('  pi_au @ peak (Q%d): p50=%.4f%%/q  width=%.4f pp/q', ...
    pi_peak_q, band_pi(2,pi_peak_q), band_pi(3,pi_peak_q)-band_pi(1,pi_peak_q));
[~, ugap_peak_q] = max(abs(band_ugap(2,:)));
lines{end+1} = sprintf('  u_gap @ peak (Q%d): p50=%.4f pp  width=%.4f pp', ...
    ugap_peak_q, band_ugap(2,ugap_peak_q), band_ugap(3,ugap_peak_q)-band_ugap(1,ugap_peak_q));

txt = strjoin(lines, '\n');
fprintf('\n%s\n', txt);

fid = fopen('irf_uncertainty_bands_report.txt', 'w');
fprintf(fid, '%s\n', txt);
fclose(fid);

save('irf_uncertainty_bands_results.mat', 'irf_yhat', 'irf_pi', 'irf_ugap', ...
    'band_yhat', 'band_pi', 'band_ugap', 'yhat_base', 'pi_base', 'ugap_base', ...
    'N', 'bad_draws', 'H', 'pct', 'params_list');

fprintf('\nirf_uncertainty_bands: COMPLETE. Results in irf_uncertainty_bands_report.txt\n');
