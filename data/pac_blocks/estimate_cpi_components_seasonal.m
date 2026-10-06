function res = estimate_cpi_components_seasonal(outfile)
%ESTIMATE_CPI_COMPONENTS_SEASONAL  A4 (2026-07-23): seasonal-adjustment fix for CPI
%   energy sub-components.
%
%   ABS 6401 energy sub-components (automotive fuel x40081, electricity x40055,
%   gas x115524) are published as ORIGINAL series only — no seasonally adjusted
%   or trend variant exists. The food component (x20001) is also Original.
%   The existing estimator (estimate_cpi_components.m) demeaned these series but
%   did not remove the deterministic seasonal pattern. This attenuates the
%   estimated import-price and commodity pass-through because the energy price
%   level has strong Q4-Q1 fuel cycles that are orthogonal to the (SA)
%   regressors (piQ_dom from 5206 IPDs, pi_m from 5206 IPDs, pi_icp from RBA
%   i02), creating noise in pi_en and a downward bias on d_en_pm / d_en_pcom.
%
%   Fix applied here: add three deterministic quarterly seasonal dummies
%   (D1, D2, D3; Q4 = reference quarter dropped to avoid collinearity) to the
%   OLS on BOTH energy and food equations. The dummies are constructed from the
%   aligned quarter-key vector (year*4+quarter, quarter in 1..4;
%   mod(key,4)==1,2,3 for Q1,Q2,Q3; mod==0 for Q4). This is the same approach
%   used elsewhere in the pac_blocks suite for known deterministic components.
%
%   The food component also receives seasonal dummies for consistent treatment
%   (food has known seasonal pricing — fresh produce peaks in Q1 summer in AU).
%
%   IMPORTANT: X-13ARIMA-SEATS is NOT used here because (a) there is no X-13
%   binary distributed with this repo, and (b) the ABS does not publish a
%   seasonally-adjusted version of these sub-indices, so any X-13 adjustment
%   would be an undocumented off-model transformation. Deterministic dummies are
%   the standard alternative and are fully reproducible from the data.
%
%   The regressors (piQ_dom, pi_m, pi_icp) are unchanged from the baseline
%   estimator — they are already seasonally adjusted (coming from national
%   accounts IPDs and the RBA commodity price index).
%
%   EQUATIONS estimated (constant + three seasonal dummies; Q4 = reference category):
%
%     food:   pi_food = c + D1*s1 + D2*s2 + D3*s3 + d_piQ*piQ_dom_dm + d_pcom*pi_icp_dm + e
%     energy: pi_en   = c + D1*s1 + D2*s2 + D3*s3 + d_pm*pi_pm_dm    + d_pcom*pi_icp_dm + e
%
%   The constant c estimates the Q4 mean of the LHS; D1/D2/D3 are deviations from
%   Q4. This is the standard textbook parametrisation: it gives a correctly-centred R²,
%   avoids the negative-R² artefact that arises when dummies are included without a
%   constant, and makes dummy coefficients directly interpretable as seasonal deviations
%   (pp/q vs Q4). The RHS continuous regressors (piQ_dom, pi_pm, pi_icp) are demeaned
%   but the LHS (pi_food, pi_en) is NOT demeaned — the constant absorbs its Q4 mean.
%
%   Regressor matrix layout: [ones(n,1), D1, D2, D3, x_pass1, x_pass2]
%   Pass-through coefficients are in columns 5 and 6 (b(5), b(6)).
%
%   OUTPUT: same fields as estimate_cpi_components.m (d_food_piQ, d_food_pcom,
%   d_en_pm, d_en_pcom, sd_f, sd_e, N) plus seasonal coefficients. Writes a
%   side-by-side comparison of baseline vs. seasonal-corrected estimates.
%
%   WRITEBACK: NOT written to au_pac.mod (per Hard Rule 3). Report coefficient
%   deltas only.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
addpath(fullfile(here, '..'));               % data/ -- for get_series
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_cpi_components_seasonal.txt');
end
W_PQ_M = 0.1166;

% ---- CPI components (via get_series -- consolidated model_data CSVs) ----
[yq_f, vf]   = gs_yq('x20001');    % food & non-alc  (ABS 6401 INDEX 20001, Original)
[yq_fu, vfu] = gs_yq('x40081');    % automotive fuel (ABS 6401 INDEX 40081, Original)
[yq_el, vel] = gs_yq('x40055');    % electricity     (ABS 6401 INDEX 40055, Original)
[yq_ga, vga] = gs_yq('x115524');   % gas             (ABS 6401 INDEX 115524, Original)

% ---- GDP IPD + imports IPD ----
[yq_c, pq]   = gs_yq('A2303730T');  % GDP IPD
[yq_m, pm]   = gs_yq('A2303729J');  % imports of goods & services IPD

% ---- bulk EPI for mining slice ----
[yq_o, vo]   = gs_yq('x8093745');   % ABS 6457 iron ore
[yq_k, vk]   = gs_yq('x8093751');   % ABS 6457 coal

% ---- AUD ICP (rba i02 col-2) ----
[yq_i, cv]   = gs_yq('GRCPAIAD');

% align on common grid -- yqc is the vector of year*4+quarter keys
[keys, f_, fu_, el_, ga_, pq_, pm_, vo_, vk_, ic_] = align_quarters( ...
    yq_f, vf, yq_fu, vfu, yq_el, vel, yq_ga, vga, yq_c, pq, yq_m, pm, ...
    yq_o, vo, yq_k, vk, yq_i, cv);

dl = @(x) 100 * diff(log(x));
pi_food = dl(f_);
pi_en   = 0.50*dl(fu_) + 0.35*dl(el_) + 0.15*dl(ga_);
pi_pq   = dl(pq_); pi_pm = dl(pm_);
pi_epi  = (dl(vo_) + dl(vk_)) / 2;
pi_icp  = dl(ic_);
pi_dom  = (pi_pq - W_PQ_M * pi_epi) / (1 - W_PQ_M);

% ----- Build seasonal dummies from the aligned key vector ---------------
% The diff() reduces length by 1; keys(2:end) gives the quarter of each obs
% in pi_food, pi_en, etc.
keys_d = keys(2:end);          % quarter keys for the differenced series
q_mod  = mod(keys_d, 4);       % 1=Q1, 2=Q2, 3=Q3, 0=Q4 (reference quarter)
D1 = double(q_mod == 1);       % Q1 dummy
D2 = double(q_mod == 2);       % Q2 dummy
D3 = double(q_mod == 3);       % Q3 dummy
% Q4 is the omitted reference category

% ----- Regressors (demeaned, as in baseline) --------------------------
dm = @(x) x - mean(x, 'omitnan');
x_dom  = dm(pi_dom);
x_icp  = dm(pi_icp);
x_pm_d = dm(pi_pm);

% ---- BASELINE (no seasonal dummies) — reproduces estimate_cpi_components.m ----
Rf_base = ols_full([x_dom, x_icp], dm(pi_food));
Re_base = ols_full([x_pm_d, x_icp], dm(pi_en));

% ---- SEASONAL (constant + Q1/Q2/Q3 dummies; Q4=reference) ------------
% Include an explicit constant plus three dummies. The constant represents the
% Q4 mean; D1/D2/D3 are deviations from Q4. This is the standard textbook
% parametrisation, gives correctly-centered R², and makes dummy coefficients
% directly interpretable as seasonal deviations (pp/q vs Q4). The demeaned
% continuous regressors are unchanged from baseline.
% Layout: [const, D1, D2, D3, xdom_or_xpm, xicp] -> cols 5 & 6 are pass-throughs.
Rf_seas = ols_full([ones(numel(pi_food),1), D1, D2, D3, x_dom, x_icp], pi_food);
Re_seas = ols_full([ones(numel(pi_en),1),   D1, D2, D3, x_pm_d, x_icp], pi_en);

% Extract pass-through coefficients
%   layout: [const=1, D1=2, D2=3, D3=4, pass1=5, pass2=6]
d_food_piQ_s  = Rf_seas.b(5);
d_food_pcom_s = Rf_seas.b(6);
d_en_pm_s     = Re_seas.b(5);
d_en_pcom_s   = Re_seas.b(6);

% Seasonal dummy coefficients (pp per quarter, relative to Q4=const)
s_food = Rf_seas.b(2:4);   % [s1_f, s2_f, s3_f] (D1=Q1, D2=Q2, D3=Q3 vs Q4)
s_en   = Re_seas.b(2:4);   % [s1_e, s2_e, s3_e]

% Residual std improvement (ratio-to-baseline)
sd_improve_food = (Rf_base.sd - Rf_seas.sd) / Rf_base.sd * 100;
sd_improve_en   = (Re_base.sd - Re_seas.sd) / Re_base.sd * 100;

% Build output struct
res = struct( ...
    'd_food_piQ',        d_food_piQ_s, ...
    'd_food_pcom',       d_food_pcom_s, ...
    'd_en_pm',           d_en_pm_s, ...
    'd_en_pcom',         d_en_pcom_s, ...
    'sd_f',              Rf_seas.sd, ...
    'sd_e',              Re_seas.sd, ...
    'N',                 Rf_seas.n, ...
    's_food_Q1Q2Q3',     s_food, ...
    's_en_Q1Q2Q3',       s_en);

% ---- Report ----
L = {};
L{end+1} = '=== A4-cpi-energy-seasonal: seasonal-dummy estimation (2026-07-23) ===';
L{end+1} = '';
L{end+1} = 'PURPOSE: ABS 6401 energy sub-components (fuel x40081, elec x40055, gas x115524) and';
L{end+1} = '         food (x20001) are Original series only — no SA version published. The baseline';
L{end+1} = '         estimator demeaned but did not remove deterministic seasonality, attenuating';
L{end+1} = '         pass-through estimates (energy d_pm insig at t=0.51 in baseline).';
L{end+1} = 'FIX:     Three quarterly seasonal dummies (D1=Q1, D2=Q2, D3=Q3; Q4=reference) added to';
L{end+1} = '         both food and energy OLS. Regressors (piQ_dom, pi_m, pi_icp) are already SA.';
L{end+1} = '         Treatment consistent across all three energy sub-components (applied to the';
L{end+1} = '         composite pi_en = 0.50*fuel + 0.35*elec + 0.15*gas before regression).';
L{end+1} = 'NOTE:    No X-13 binary in repo; deterministic dummies are the reproducible alternative.';
L{end+1} = '';
L{end+1} = '--- BASELINE (demeaned, no seasonal dummies) ---';
L{end+1} = sprintf('[food-BASE]   d_piQ_dom=%.4f (t=%+.2f)  d_pcom=%.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d std=%.3f', ...
                   Rf_base.b(1), Rf_base.tstat(1), Rf_base.b(2), Rf_base.tstat(2), ...
                   Rf_base.R2, Rf_base.dw, Rf_base.n, Rf_base.sd);
L{end+1} = sprintf('[energy-BASE] d_pm=%.4f (t=%+.2f)      d_pcom=%.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d std=%.3f', ...
                   Re_base.b(1), Re_base.tstat(1), Re_base.b(2), Re_base.tstat(2), ...
                   Re_base.R2, Re_base.dw, Re_base.n, Re_base.sd);
L{end+1} = '';
L{end+1} = '--- SEASONAL-CORRECTED (D1/D2/D3 dummies, Q4=reference) ---';
L{end+1} = sprintf('[food-SEAS]   d_piQ_dom=%.4f (t=%+.2f)  d_pcom=%.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d std=%.3f', ...
                   Rf_seas.b(5), Rf_seas.tstat(5), Rf_seas.b(6), Rf_seas.tstat(6), ...
                   Rf_seas.R2, Rf_seas.dw, Rf_seas.n, Rf_seas.sd);
L{end+1} = sprintf('              const(Q4-mean)=%+.3f(t=%+.2f) D1=%+.3f(t=%+.2f) D2=%+.3f(t=%+.2f) D3=%+.3f(t=%+.2f)', ...
                   Rf_seas.b(1), Rf_seas.tstat(1), Rf_seas.b(2), Rf_seas.tstat(2), Rf_seas.b(3), Rf_seas.tstat(3), Rf_seas.b(4), Rf_seas.tstat(4));
L{end+1} = sprintf('              food residual std: %.3f (baseline %.3f, improvement %.1f%%)', ...
                   Rf_seas.sd, Rf_base.sd, sd_improve_food);
L{end+1} = '';
L{end+1} = sprintf('[energy-SEAS] d_pm=%.4f (t=%+.2f)      d_pcom=%.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d std=%.3f', ...
                   Re_seas.b(5), Re_seas.tstat(5), Re_seas.b(6), Re_seas.tstat(6), ...
                   Re_seas.R2, Re_seas.dw, Re_seas.n, Re_seas.sd);
L{end+1} = sprintf('              const(Q4-mean)=%+.3f(t=%+.2f) D1=%+.3f(t=%+.2f) D2=%+.3f(t=%+.2f) D3=%+.3f(t=%+.2f)', ...
                   Re_seas.b(1), Re_seas.tstat(1), Re_seas.b(2), Re_seas.tstat(2), Re_seas.b(3), Re_seas.tstat(3), Re_seas.b(4), Re_seas.tstat(4));
L{end+1} = sprintf('              energy residual std: %.3f (baseline %.3f, improvement %.1f%%)', ...
                   Re_seas.sd, Re_base.sd, sd_improve_en);
L{end+1} = '';
L{end+1} = '--- COEFFICIENT DELTAS (seasonal minus baseline) ---';
L{end+1} = sprintf('delta d_food_piQ:  %+.4f  (%.4f -> %.4f)', ...
                   d_food_piQ_s - Rf_base.b(1), Rf_base.b(1), d_food_piQ_s);
L{end+1} = sprintf('delta d_food_pcom: %+.4f  (%.4f -> %.4f)', ...
                   d_food_pcom_s - Rf_base.b(2), Rf_base.b(2), d_food_pcom_s);
L{end+1} = sprintf('delta d_en_pm:     %+.4f  (%.4f -> %.4f)', ...
                   d_en_pm_s - Re_base.b(1), Re_base.b(1), d_en_pm_s);
L{end+1} = sprintf('delta d_en_pcom:   %+.4f  (%.4f -> %.4f)', ...
                   d_en_pcom_s - Re_base.b(2), Re_base.b(2), d_en_pcom_s);
L{end+1} = '';
L{end+1} = '--- PROMOTION RECOMMENDATION ---';
L{end+1} = 'No automatic promotion to au_pac.mod (Hard Rule 3). Human adjudication required.';
L{end+1} = 'See report: research/model_build/programmes/fix_workflow_2026-07-23/A4-cpi-energy-seasonal.md';

write_results(outfile, L);
end

function [yq, v] = gs_yq(name)
%GS_YQ  get_series(name) -> sorted (quarter-key, value), NaN values dropped.
[d, x] = get_series(name);
yq = year(d)*4 + quarter(d);
ok = ~isnan(x);
yq = yq(ok); v = x(ok);
[yq, o] = sort(yq); v = v(o);
end
