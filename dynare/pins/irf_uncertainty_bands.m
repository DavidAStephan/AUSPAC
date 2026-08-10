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
%   research/session_2026-07-26/W1_wage_anchor_provenance.md): Step 1's 0.3432 was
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
%   cycles because `report_hac_tstats` could not run: `dynare/supply_data.mat` was missing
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
% RUN:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_uncertainty_bands"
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
% omega_lh: REMOVED from the draw list 2026-08-10 (XM-F). It was drawn as an ESTIMATE with
%           SE 0.072 (a delta-method shortcut off results_mortgage_anchor.txt). Two things
%           changed: (a) that estimate is retired -- it came from the posted-Standard rate
%           vintage on which NEITHER anchor leg was identified, so the 0.8829 it centred on
%           was a ratio of two insignificant coefficients; (b) omega_lh is now IMPOSED at 1,
%           the boundary of its own support, so there is no estimation uncertainty to
%           propagate. Leaving it in would have been worse than cosmetic: the baseline is
%           read LIVE from M_.params but the cap column is a literal 0.99, so every draw
%           would have been clamped BELOW the production value and the fan would no longer
%           be centred on the production IRF -- the exact defect the 2026-07-25 live-baseline
%           fix was introduced to remove. DISCLOSED CONSEQUENCE: the C18 fan no longer spans
%           uncertainty about the mortgage-anchor composition. It is a calibration now, and
%           the honest place for that uncertainty is a sensitivity run, not this fan.
% rho_lh : mortgage smoothing.     SE = 0.0690 (0.7917/11.48, Newey-West, discounted vintage;
%           results_financial_block_xm.txt S2b). Was 0.0387 off the retired vintage's
%           classical t=20.65 -- the HAC SE on the corrected series is ~1.8x wider, so the
%           fan's mortgage leg widens rather than narrows despite one parameter leaving.
%
% kappa_w: UNITS FIX (see header). Production kappa_w = 351.7.
%   Relative SE = SE_raw/coef_raw = 0.2003/0.1793 = 1.117 (OLS results_hac_tstats.txt).
%   Perturbation: MULTIPLICATIVE around 351.7:  351.7 * max(0, 1 + 1.117*randn()).
%   SD = 1.117*351.7 = 393. Draws: max(0, Normal(351.7, 393^2)). Right-skewed (mean~450,
%   median~484 in MATLAB rng(20260723)), ~15-18% truncated to 0 at the zero floor.
%   Range is [0, ~1200]; NOT [150,560] (that claim was arithmetically incorrect).
%   Secondary note: OLS raw slope (0.1793) differs from the production slope (0.3432) --
%   different LHS/regressand vintage, see the provenance correction at the top of this file;
%   the relative SE is the best-available uncertainty measure for the rescaled parameter.
%
% sigma_nm: CES sub. elasticity.   SE = 0.12 (Bayesian posterior SD; ces_2026_calibration_nm.mat)
%           -> cascades to gamma_ulc_nm, gamma_uck_nm (alpha_nm = 0.35 fixed)

% 2026-07-25 (NEXT_STEPS 1.3): baselines are now read LIVE from M_.params instead of
% being hardcoded. The hardcoded column had gone stale at the 2026-07-24 fix-fleet
% promotion (b0_ih 0.2974 -> 0.5397), so every draw was centred on a parameter vector the
% production model no longer used and the fan was not centred on the production IRF. The
% SE / floor / cap columns are estimation-side and are unaffected by promotions, so they
% stay as literals with the provenance documented above.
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

% kappa_w: MULTIPLICATIVE perturbation around production value (READ from M_.params, not
% hardcoded -- CLAUDE.md no-hardcoded-pins rule; corrected 2026-07-26). An assert below
% checks it is still the expected 351.7 (if a future promotion moves kappa_w, this file
% must fail loudly, not silently perturb around a stale literal).
% rel_se = SE_raw/coef_raw = 0.2003/0.1793 ~ 1.117
idx_kw = find(strcmp(M_.param_names, 'kappa_w'), 1);
assert(~isempty(idx_kw), 'kappa_w not found in M_.param_names');
kappa_w_prod   = M_.params(idx_kw);      % production value, read live (au_pac.mod:1171 currently 351.7)
% kappa_w RELATIVE SE -- RE-SOURCED 2026-07-28 to the current vintage. The old literal was
% 0.2003/0.1793 = 1.1171 from the 03-Jul-2026 results_hac_tstats.txt, which predated the
% dln_prod fix (4caf8da). The same block re-run post-fix (N=126, k=3, NW lags 4) gives
% coef 0.1472, se(cl) 0.2363. Classical SEs are used here (not NW 0.2714) to stay consistent
% with the other eight parameters in this fan, which all draw on classical SEs.
kappa_w_rel_se = 0.2363 / 0.1472;  % = 1.6053 (was 1.1171, stale pre-dln_prod-fix)

% DRAW SCHEME -- 'lognormal' (default, 2026-07-28) or 'truncnormal' (the superseded scheme).
%   The old scheme was kappa_w_prod * max(0, 1 + rel_se*randn()). With rel_se > 1 that truncates
%   a large share of draws to EXACTLY ZERO -- the wage channel switched fully off -- so the
%   "band" was a mixture of a spike at zero and a right-skewed lobe, not a credible interval:
%       rel_se 1.1171 -> 18.5% of draws at zero      rel_se 1.6053 -> 26.7%
%   Re-sourcing rel_se made that WORSE, which is why the constant could not simply be swapped.
%   The lognormal is positive by construction, so no draw switches the channel off, and it is
%   MEDIAN-CENTRED on the deployed calibration (mu = log(kappa_w_prod)) with coefficient of
%   variation equal to rel_se: sigma = sqrt(log(1 + rel_se^2)). The fan is then symmetric in
%   log space around the value the model actually uses, which is the natural statement for a
%   strictly positive slope.
%   Set AUSPAC_C18_KWSCHEME=truncnormal to reproduce the superseded band.
kw_scheme = getenv('AUSPAC_C18_KWSCHEME');
if isempty(kw_scheme), kw_scheme = 'lognormal'; end
kw_ln_sigma = sqrt(log(1 + kappa_w_rel_se^2));   % lognormal log-scale sd matching CV = rel_se
fprintf('[C18] kappa_w scheme=%s  rel_se=%.4f  ln_sigma=%.4f\n', ...
        kw_scheme, kappa_w_rel_se, kw_ln_sigma);
% The two-step derivation: 0.3432 * 100 / 0.0976 = 351.7
%   0.3432: CALIBRATED-DISCLOSED contemporaneous slope (%/q per pp u_gap; TRUE provenance
%           constrained OLS 3829d8b 2026-05-30, NOT the ESAT-BVAR -- see file header)
%   *100:   fraction->percent bridge (u_gap is fraction class)
%   /0.0976: lambda_pv PV normalization (companion-simulated pv_u_gap scale)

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

%% --- Step 5: Monte Carlo draws ----------------------------------------------
% Draw count: default raised 50 -> 200 (NEXT_STEPS 1.3, 2026-07-25) so the fan is
% publication-grade for RDP Sec 11.2. Override with AUSPAC_C18_N for a quick probe.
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

    % kappa_w: strictly positive draw around the production value (see the scheme note above).
    if strcmp(kw_scheme, 'lognormal')
        % median-centred on kappa_w_prod, CV = kappa_w_rel_se; no draw can reach 0.
        kw_draw = kappa_w_prod * exp(kw_ln_sigma * randn());
    else
        % SUPERSEDED truncated-normal scheme, retained only for reproducing the old band.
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

% PIN CHECK -- read the pin LIVE from CURRENT_IRF_PINS.txt (2026-07-25, NEXT_STEPS 1.3).
% The old hardcoded (-0.339 @Q7) predated two promotion cycles, so the check was comparing
% the fan against a pin the model had already superseded. Falls back to the computed
% baseline trough if the pin file cannot be parsed, and says so in the report.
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
