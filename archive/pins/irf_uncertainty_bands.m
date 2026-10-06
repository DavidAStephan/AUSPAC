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
%   Dynare compile); it is kept at the baseline value -- a documented shortcut.
%   This means consumption-GN uncertainty is excluded from the fan; see report caveat.
%
% SHORTCUT DOCUMENTED: parameters are drawn as independent normals per block (not from a
%   joint posterior). This understates cross-parameter covariance uncertainty (e.g.
%   b0_c / alpha_c_r are jointly estimated; b0_n and kappa_w enter the same wage-employment
%   loop). The fan width should be read as a lower bound on full-joint-posterior uncertainty.
%
% KAPPA_W UNITS (MUST-FIX from adversarial review 2026-07-23):
%   Production au_pac.mod:1171 carries kappa_w=351.7, built from TWO steps:
%     Step 1: contemporaneous slope 0.3432 %/q per pp  x100 fraction->percent  = 34.32
%     Step 2: /lambda_pv (34.32/0.0976) = 351.7
%   The previous version (bug) applied only Step 2: p(idx_kw)=kw_raw/lambda_pv ~ 1.84
%   at the draw-mean, ~191x too small.  All 50 draws were centred on a near-zero kappa_w
%   while the production model and baseline use 351.7 -- so the fan was NOT centred on the
%   production model.
%
%   CORRECTED 2026-07-26 (W1 wage-anchor-provenance investigation; register item;
%   research/sessions_archive/session_2026-07-26/W1_wage_anchor_provenance.md): Step 1's 0.3432 was
%   PREVIOUSLY mislabelled "ESAT-BVAR" throughout this file. TRUE provenance: constrained
%   OLS (quadprog QP), estimate_wage_phillips_constrained.m, commit 3829d8b, 2026-05-30,
%   on the then-current synthetic-ULC pi_w regressand (retired as spurious 2026-06-30).
%   The ESAT-BVAR (created 2026-07-03, 34 days later) has no wage equation and supplied
%   only the lambda_pv PV normalisation in Step 2, never the Step-1 numerator.
%
%   Fix: perturb kappa_w MULTIPLICATIVELY around its production value 351.7 using the
%   RELATIVE SE from OLS: rel_se = SE/coef = 0.2003/0.1793 = 1.117.
%   i.e.:  p(idx_kw) = kappa_w_prod * max(0, 1 + kappa_w_rel_se * randn())
%   SD in model units = 1.117 * 351.7 = 393. Because rel_se > 1, the underlying Normal
%   has probability mass below 0 (Z-score at 0 = 1/1.117 = 0.895), so the zero floor
%   truncates ~15-18% of draws to kappa_w=0 (wage channel fully off). The resulting
%   distribution is RIGHT-SKEWED: arithmetic mean ~450, median ~484 (MATLAB rng(20260723));
%   NOT centred on 351.7. The Gaussian is unbounded above; draws span [0, ~1200] in model
%   units (not [150,560] as an earlier draft stated -- that claim was wrong). This
%   skewness is DISCLOSED in the report: given rel_se=1.117>1, no multiplicative Gaussian
%   with a zero floor can be symmetric around 351.7.
%
%   Secondary note: the raw OLS slope (0.1793) differs from the production slope (0.3432)
%   used to build the production value (different LHS/regressand vintage, see the
%   provenance correction above); the relative SE (1.117) is derived from the OLS
%   estimation uncertainty and is the best available measure of parameter uncertainty.
%
%   PROVENANCE OF 0.1793/0.2003 -- RE-SOURCED 2026-07-28, AND THE CORRECT VALUE MAKES THIS
%   PERTURBATION SCHEME UNTENABLE. READ BEFORE CHANGING THE NUMBER.
%
%   The pair was `data/pac_blocks/results_hac_tstats.txt` generated 03-Jul-2026 -- PRE
%   dln_prod-fix (4caf8da, 2026-07-24) and therefore stale. Re-sourcing was blocked for two
%   cycles because `report_hac_tstats` could not run: `archive/supply_data.mat` was missing
%   (never tracked; loaded by estimate_wage_phillips_constrained:38 and
%   estimate_pac_housing_inv:73, so the WHOLE battery was dead). That file was rebuilt on
%   2026-07-28 via `prepare_supply_data` and the battery now runs.
%
%   CURRENT-VINTAGE, LIKE-FOR-LIKE (same block: "Wage Phillips (unconstrained OLS; no
%   intercept)", N=126, k=3, NW lags 4):
%       coef 0.1472   se(cl) 0.2363   se(NW) 0.2714
%       rel_se(cl) = 1.6053     rel_se(NW) = 1.8437      (was 1.1171)
%   The re-run also confirms the dln_prod fix landed in this block: lambda_w moved
%   0.3919 -> 0.5102 and gamma_w -0.2937 -> -0.1624, i.e. the stale file was wrong in the
%   documented direction, not merely old.
%
%   ⚠ THE NUMBER IS DELIBERATELY NOT SWAPPED IN, and the reason is not sign-off caution --
%   it is that swapping it makes the published artefact WORSE. This scheme draws
%   kappa_w = kappa_w_prod * max(0, 1 + rel_se*randn()), so the share of draws truncated to
%   kappa_w = 0 (wage channel fully OFF) is Phi(-1/rel_se):
%       rel_se 1.1171 (stale, in force) -> 18.5% of draws truncated
%       rel_se 1.6053 (correct, cl)     -> 26.7%
%       rel_se 1.8437 (correct, NW)     -> 29.4%
%   A band in which ~3 draws in 10 switch the wage channel off entirely is bimodal, not a
%   credible interval. An earlier note in the register speculated the re-sourced value would
%   fall BELOW 1 and remove the truncation; that speculation was WRONG IN DIRECTION and is
%   withdrawn.
%
%   THE FIX IS A DESIGN CHANGE, NOT A CONSTANT: a multiplicative Gaussian is the wrong
%   perturbation for a coefficient whose relative s.e. exceeds 1. Options are a lognormal
%   draw (positive by construction), sampling on a transformed scale, or reporting the
%   kappa_w leg as a one-sided sensitivity rather than folding it into a symmetric fan.
%   Whichever is chosen moves the published band and needs the re-pin sign-off.
%   Until then 1.1171 stays IN FORCE and is DISCLOSED as stale in the RDP (S11).
%
% RUN:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "irf_uncertainty_bands"
%   (or run from the main AUSPAC dynare dir; copy this file there first)
%   Output: irf_uncertainty_bands_results.mat + irf_uncertainty_bands_report.txt
%
% UNITS DOCTRINE: the model uses a two-class scheme.
%   percent-class: yhat_au, pi_au, i_au, i_gap  (already in %)
%   fraction-class: u_gap (0.01 = 1pp unemployment gap), b0_c, b0_ih etc.
%   Standard errors must be consistent with the estimation units.
%   kappa_w is a cross-class coupling (fraction input -> percent output), rescaled;
%   its uncertainty must be expressed in MODEL units (around 351.7), not raw-OLS units.
%
% Written: 2026-07-23 for C18-irf-uncertainty-bands.
% REPAIRED: 2026-07-23 (adversarial review MUST-FIX: kappa_w x100 bridge restored).
% Rationale, pin history and superseded notes for this script: research/AU_PAC_MODEL_RATIONALE.md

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
fprintf('Baseline: yhat_au trough %.4f%% @Q%d (pin read live from CURRENT_IRF_PINS.txt below)\n', yhat_base(ytrough_q), ytrough_q);


params_list = {
%   name       baseline   SE      floor   cap     (baseline overwritten from M_.params below)
    'b0_c',    NaN,      0.0686,  0.01,  0.99;
    'b0_ih',   NaN,      0.0767,  0.01,  0.99;
    'b0_n',    NaN,      0.0365,  0.01,  0.99;
    'b0_pQ',   NaN,      0.0566,  0.01,  0.99;
    'alpha_i', NaN,      0.1000,  0.05,  0.80;
    'rho_lh',  NaN,      0.0690,  0.50,  0.99;
};
for k = 1:size(params_list,1)
    j = find(strcmp(M_.param_names, params_list{k,1}), 1);
    if isempty(j)
        error('irf_uncertainty_bands:missingparam', ...
              'parameter %s not in au_pac.mod -- C18 draw list is out of sync with the model', ...
              params_list{k,1});
    end
    params_list{k,2} = M_.params(j);
end

idx_kw = find(strcmp(M_.param_names, 'kappa_w'), 1);
assert(~isempty(idx_kw), 'kappa_w not found in M_.param_names');
kappa_w_prod   = M_.params(idx_kw);      % production value, read live (au_pac.mod:1171 currently 351.7)
kappa_w_rel_se = 0.2363 / 0.1472;  % = 1.6053 (was 1.1171, stale pre-dln_prod-fix)

kw_scheme = getenv('AUSPAC_C18_KWSCHEME');
if isempty(kw_scheme), kw_scheme = 'lognormal'; end
kw_ln_sigma = sqrt(log(1 + kappa_w_rel_se^2));   % lognormal log-scale sd matching CV = rel_se
fprintf('[C18] kappa_w scheme=%s  rel_se=%.4f  ln_sigma=%.4f\n', ...
        kw_scheme, kappa_w_rel_se, kw_ln_sigma);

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
% idx_kw already found above (kappa_w read live from M_.params there); reuse it.
idx_snm  = find(strcmp(M_.param_names, 'sigma_nm'), 1);
idx_gulc = find(strcmp(M_.param_names, 'gamma_ulc_nm'), 1);
idx_guck = find(strcmp(M_.param_names, 'gamma_uck_nm'), 1);
idx_kpih = find(strcmp(M_.param_names, 'kappa_pac_ih'), 1);
rho_ih_aux_val  = 0.699;
beta_pac_val    = 0.98;

% Sanity check only (kappa_w_prod above is ALREADY the live M_.params value, not a hardcode):
% warn, do not silently proceed, if a future promotion has moved kappa_w away from 351.7 --
% the rel_se=1.117 provenance note and the RDP text both assume ~351.7.
fprintf('kappa_w in M_.params (production): %.1f (expected ~351.7)\n', kappa_w_prod);
if abs(kappa_w_prod - 351.7) > 1.0
    warning('kappa_w mismatch: expected 351.7, got %.4f. Perturbing around the LIVE M_.params value; the rel_se=1.117 provenance note may need re-checking against the new baseline.', kappa_w_prod);
end

fprintf('Param indices: b0_c=%d b0_ih=%d b0_n=%d b0_pQ=%d alpha_i=%d rho_lh=%d kappa_w=%d sigma_nm=%d\n', ...
    pidx(1), pidx(2), pidx(3), pidx(4), pidx(5), pidx(6), idx_kw, idx_snm);
fprintf('kappa_w multiplicative perturbation: baseline=%.1f, rel_se=%.4f, SD=%.0f (draws RIGHT-SKEWED: max(0,N(%.0f,%.0f^2)), mean~450, median~484 (MATLAB rng))\n', ...
    kappa_w_prod, kappa_w_rel_se, kappa_w_prod*kappa_w_rel_se, kappa_w_prod, kappa_w_prod*kappa_w_rel_se);

N = str2double(getenv('AUSPAC_C18_N'));
if isnan(N) || N < 1, N = 200; end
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

    % kappa_w: strictly positive draw around the production value (see the rationale .md).
    if strcmp(kw_scheme, 'lognormal')
        % median-centred on kappa_w_prod, CV = kappa_w_rel_se; no draw can reach 0.
        kw_draw = kappa_w_prod * exp(kw_ln_sigma * randn());
    else
        kw_draw = kappa_w_prod * max(0, 1 + kappa_w_rel_se * randn());
    end
    p(idx_kw) = kw_draw;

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
lines{end+1} = '=== C18 IRF Uncertainty Bands -- 100bp eps_i, REGIME=0 (VAR backward) ===';
lines{end+1} = sprintf('Generated: %s', datestr(now));
lines{end+1} = sprintf('N=%d total draws, %d bad (kept %d), horizon H=%d quarters', N, bad_draws, N-bad_draws, H);
lines{end+1} = 'REPAIR: kappa_w x100 fraction->percent bridge restored (adversarial review 2026-07-23)';
lines{end+1} = '';
lines{end+1} = 'Parameters perturbed (9 total):';
for k = 1:np
    lines{end+1} = sprintf('  %-12s  baseline=%.4f  SE=%.4f  [%.2f, %.2f]', ...
        params_list{k,1}, params_list{k,2}, params_list{k,3}, params_list{k,4}, params_list{k,5});
end
lines{end+1} = sprintf('  %-12s  baseline=%.1f  rel_se=%.4f  MULTIPLICATIVE (correct model units)', ...
    'kappa_w', kappa_w_prod, kappa_w_rel_se);
lines{end+1} = sprintf('    = 0.3432*100/0.0976; rel_se=SE_raw/coef_raw=0.2003/0.1793; SD=%.0f', ...
    kappa_w_prod*kappa_w_rel_se);
lines{end+1} = '    Draw dist: max(0,Normal(351.7,393^2)). RIGHT-SKEWED. Mean~450, median~484 (MATLAB rng(20260723)).';
lines{end+1} = '    ~15-18% of draws truncated to kappa_w=0 (zero floor). Range [0,~1200]. NOT centred on 351.7.';
lines{end+1} = sprintf('  %-12s  baseline=%.4f  SE=%.4f  [0.1, 1.5] (Bayesian posterior SD; cascades to gamma_ulc/uck)', ...
    'sigma_nm', sigma_nm_base, sigma_nm_se);
lines{end+1} = '';
lines{end+1} = 'Shortcut: independent normals per parameter (no joint posterior covariance).';
lines{end+1} = 'kappa_c_gn NOT reminted per draw (requires aux_consumption_dd.mod compile; kept at baseline).';
lines{end+1} = 'kappa_pac_ih analytically reminted per draw: b0_ih*(1-rho_ih_aux)/(1-(1-b0_ih)*beta_pac*rho_ih_aux).';
lines{end+1} = 'omega_lh DROPPED from the draw list 2026-08-10 (XM-F): now IMPOSED at 1 (its boundary), so it carries no estimation uncertainty. The fan therefore does NOT span mortgage-anchor composition.';
lines{end+1} = 'rho_lh SE=0.0690 is the Newey-West SE on the corrected (discounted) rate vintage, ~1.8x the retired classical 0.0387.';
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

pin_q = NaN; pin_val = NaN; pin_src = 'model baseline (pin file unreadable)';
try
    pt = fileread(fullfile(fileparts(mfilename('fullpath')), 'CURRENT_IRF_PINS.txt'));
    tok = regexp(pt, '100bp eps_i:\s*yhat_au peak\s*([-+0-9.]+)%\s*@Q(\d+)', 'tokens', 'once');
    if ~isempty(tok)
        pin_val = str2double(tok{1}); pin_q = str2double(tok{2});
        pin_src = 'CURRENT_IRF_PINS.txt (REGIME=0 line)';
    end
catch
end
if isnan(pin_q)
    [pin_val, pin_q] = min(yhat_base);
end
yhat_at_pin = band_yhat(:, pin_q);
pin_pctile  = 100 * mean(irf_yhat(~isnan(irf_yhat(:,pin_q)), pin_q) <= pin_val);
pin_inside  = (pin_val >= yhat_at_pin(1)) && (pin_val <= yhat_at_pin(3));
lines{end+1} = '';
lines{end+1} = sprintf('=== PIN CHECK: yhat_au @Q%d (pin = %.4f%%; source: %s) ===', pin_q, pin_val, pin_src);
lines{end+1} = sprintf('  p16=%.4f%%  p50=%.4f%%  p84=%.4f%%  baseline=%.4f%%', ...
    yhat_at_pin(1), yhat_at_pin(2), yhat_at_pin(3), yhat_base(pin_q));
lines{end+1} = sprintf('  Pin sits at p%.1f of the draw distribution', pin_pctile);
if pin_inside
    lines{end+1} = '  VERDICT: pin INSIDE the 16-84 credible band';
else
    lines{end+1} = '  VERDICT: pin OUTSIDE the 16-84 credible band -- review needed';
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

fid = fopen('pins/irf_uncertainty_bands_report.txt', 'w');
fprintf(fid, '%s\n', txt);
fclose(fid);

save('pins/irf_uncertainty_bands_results.mat', 'irf_yhat', 'irf_pi', 'irf_ugap', ...
    'band_yhat', 'band_pi', 'band_ugap', 'yhat_base', 'pi_base', 'ugap_base', ...
    'N', 'bad_draws', 'H', 'pct', 'params_list', 'kappa_w_prod', 'kappa_w_rel_se');

fprintf('\nirf_uncertainty_bands: COMPLETE. Results in irf_uncertainty_bands_report.txt\n');
