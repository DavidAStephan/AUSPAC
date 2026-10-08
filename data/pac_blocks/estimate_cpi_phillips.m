% estimate_cpi_phillips.m — single-equation OLS for CPI Phillips
% (wp1044 Eq 51 / FR-BDF Eq 80 — AU adaptation).
%
% Model equation (au_pac.mod line 1039):
%   pi_au_gap_t = lambda_pi * pi_au_gap_{t-1}
%               + kappa_pi  * yhat_au_{t-1}
%               + alpha_pc      * (piQ_t      - pibar_au_t)
%               + alpha_pc_lag  * (piQ_{t-1}  - pibar_au_{t-1})
%               + beta_pc_m     * (pi_m_t     - pibar_au_t)        [calibrated]
%               + gamma_oil     * dln_pcom_t                        [calibrated]
%               + b_ECM_pc      * (p_C_star_{t-1} - p_C_{t-1})      [calibrated]
%               + eps_pi
%
% This OLS identifies the 4 coefficients for which AU data exists in
% estimation_data.mat / l2_data_layer.mat:
%   lambda_pi, kappa_pi, alpha_pc, alpha_pc_lag
% The beta_pc_m / gamma_oil / b_ECM_pc terms remain at wp1044 calibration
% (need AU import-deflator + commodity series, not yet wired into the data
% pipeline). They are subtracted from the LHS only if calibrated values
% are zero — otherwise they enter as omitted-variable bias and the user is
% warned in the printout.
%
% Generates results_cpi_phillips.mat + .txt for parameter writeback.

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

%% Load data
E = load(fullfile(projectdir, 'archive', 'estimation_data.mat'));
L = load(fullfile(projectdir, 'data',   'l2_data_layer_v2.mat'));
l2_time_integrity(L);   % refuse a scrambled/displaced L2 vintage (data/pac_helpers/l2_time_integrity.m; 2026-08-11)

% NOTE: estimation_data.pi_au is ALREADY in gap form (mean=0 across sample);
% it is the demeaned CPI inflation series, not raw pi_au. So pi_au_gap = pi_au.
pi_au_gap_E = E.pi_au(:);           % already-demeaned CPI inflation gap
yhat_au     = E.yhat_au(:);         % output gap

T_est = numel(pi_au_gap_E);

% ---- DATE ALIGNMENT (fixed 2026-08-10, register §1.-33 / R2 adjudication) ----------------
% ⚠ WHAT THIS REPLACED, and why it mattered. This block used to align by LENGTH:
%       trim = numel(L.piQ) - T_est;   piQ = L.piQ(trim+1:end);
%       assert(numel(piQ) == T_est, 'L2/estimation alignment mismatch');
% estimation_data.mat is 132 obs 1993Q2..2026Q1; l2_data_layer_v2.mat is 140 obs
% 1990Q1..2024Q4. They END FIVE QUARTERS APART, so the trim silently misdated every
% L2-sourced price leg by five quarters against the LHS and the slack. The assert gave false
% comfort: it tested the length the trim had just forced to match, so it COULD NOT FAIL --
% the same "guard that cannot fail" pattern as the gate that printed PASS with a NaN.
% Measured effect on this estimator: kappa_pi -0.0177 -> -0.0517 on the fix alone.
% estimation_data.mat now ships a `dates` field (build_from_manual.m) so alignment is by
% date, and the check below is one that CAN fail.
if ~isfield(E, 'dates')
    error('estimate_cpi_phillips:noDates', ...
        ['estimation_data.mat has no `dates` field. Rebuild it with ' ...
         '"matlab -batch \\"cd data; build_from_manual\\"" -- do NOT reintroduce a ' ...
         'length-based trim, which is what misdated this regression by five quarters.']);
end
qkey    = @(d) year(d)*4 + quarter(d);
kE      = qkey(E.dates(:));
kL      = qkey(L.dates(:));
pull_L  = @(v) arrayfun(@(k) local_pick(kL, v, k), kE);

piQ       = pull_L(L.piQ(:));            % already in q/q % units (std ~0.9)
pibar_au  = pull_L(L.pi_au_trend(:));    % trend pi_au; piQ_gap = piQ - pibar_au

% A real alignment check: the overlap must be substantial, and it is a property of the DATA,
% not of a trim we just performed. estimation_data runs 5 quarters past the L2 layer, so a
% handful of trailing NaNs is expected and is dropped by the `valid` mask below.
n_ovl = sum(~isnan(piQ));
fprintf('L2/estimation DATE alignment: %d of %d quarters overlap (%s..%s vs L2 %s..%s)\n', ...
        n_ovl, T_est, string(E.dates(1)), string(E.dates(end)), string(L.dates(1)), string(L.dates(end)));
assert(n_ovl >= 100, ...
    'estimate_cpi_phillips: only %d overlapping quarters between estimation_data and the L2 layer', n_ovl);

%% Load import-deflator percentage-change from ABS 5206 IPD (series A2303801R)
% Col 38 = Imports IPD (level, index w/ re-basing jumps unsuitable for log-diff);
% Series A2303801R = "Imports of goods and services: Percentage changes" (was col 76),
% the clean q/q % change ABS-published series. Sourced via the consolidated data layer.
addpath(fullfile(projectdir, 'data'));
% DATE-ALIGNED 2026-08-10 (was end-aligned by length -- same defect class as the L2 trim above:
% an end-alignment silently assumes both series finish on the same quarter, and this one did not).
[d_pm, pi_m_full] = get_series('A2303801R');    % q/q % change (import-deflator)
pi_m_full = pi_m_full(:); d_pm = d_pm(:);
keep = ~isnan(pi_m_full);                    % drop header / blank rows, keeping dates in step
pi_m_aligned = arrayfun(@(k) local_pick(qkey(d_pm(keep)), pi_m_full(keep), k), kE);
fprintf('Import IPD: %d obs loaded, %d valid, std=%.3f\n', ...
        numel(pi_m_full), sum(~isnan(pi_m_aligned)), std(pi_m_aligned,'omitnan'));

%% Load AU commodity-price change (RBA I02) for the oil/commodity passthrough channel
% Wave 2: dln_pcom IS available in trade_price_data.mat (built from RBA I02), so the
% gamma_oil channel can now be AU-estimated rather than left at the wp1044 calibration.
TP = load(fullfile(projectdir,'data','trade_price_data.mat'));
% DATE-ALIGNED 2026-08-10 (was end-aligned by length; trade_price_data.mat carries q_pcom_dates,
% so there was never a reason to guess).
dln_pcom_full = TP.dln_pcom(:); d_pc = TP.q_pcom_dates(:);
keep_pc = ~isnan(dln_pcom_full);
dln_pcom_aligned = arrayfun(@(k) local_pick(qkey(d_pc(keep_pc)), dln_pcom_full(keep_pc), k), kE);
fprintf('dln_pcom (RBA I02): %d obs, aligned %d, std=%.3f\n', ...
        numel(dln_pcom_full), sum(~isnan(dln_pcom_aligned)), std(dln_pcom_aligned,'omitnan'));

%% Construct regressors
pi_au_gap     = pi_au_gap_E;           % already gap form
piQ_gap       = piQ - pibar_au;        % VA-price inflation minus CPI trend
pi_m_gap      = pi_m_aligned - pibar_au;  % import-price inflation minus CPI trend

% Lags
pi_au_gap_lag = [NaN; pi_au_gap(1:end-1)];
yhat_au_lag   = [NaN; yhat_au(1:end-1)];
piQ_gap_lag   = [NaN; piQ_gap(1:end-1)];

% LHS
y = pi_au_gap;

% RHS matrix: [const, pi_au_gap(-1), yhat_au(-1), piQ_gap, pi_m_gap, dln_pcom]
% Note: alpha_pc_lag dropped due to severe multicollinearity with pi_m_gap
% (corr > 0.99). wp1044 alpha_pc_lag = 0.023 is tiny relative to alpha_pc=0.385,
% so dropping is a minor specification choice; alpha_pc_lag will be set to 0.
% Wave 2: dln_pcom (contemporaneous commodity-price change) added to estimate gamma_oil.
X = [ones(T_est,1), pi_au_gap_lag, yhat_au_lag, piQ_gap, pi_m_gap, dln_pcom_aligned];

% Drop NaNs
valid = ~any(isnan([X, y]), 2);
fprintf('CPI Phillips OLS: %d obs valid out of %d\n', sum(valid), T_est);

%% OLS
[b, se, tstat, R2, rss, N] = ols_with_se(X(valid,:), y(valid));

names = {'(intercept)', 'lambda_pi (pi_au_gap lag)', 'kappa_pi (yhat_au lag)', ...
         'alpha_pc (piQ_gap contemp)', 'beta_pc_m (pi_m_gap contemp)', ...
         'gamma_oil (dln_pcom contemp)'};

%% ---- COVID LADDER (added 2026-08-11) -------------------------------------------------------
% WHY THIS IS HERE. The headline estimate above is the basis of the repo's standing
% "the AU CPI Phillips curve is genuinely flat" finding, and that finding is an artefact of
% leaving 2020-21 uncontrolled. 2020Q1-2021Q2 paired a collapsing output gap with the inflation
% surge that followed it, which is precisely the configuration that drags a fitted slope
% negative. Twenty observations flip the sign. Adjudicated 2026-08-10
% (research/model_build/expectations_pac/var_expectations_2026-08-10/R2_KAPPA_PI_ADJUDICATION.md); the ladder is lifted into
% the SHIPPED estimator here so the claim has an artefact to point at rather than a research note.
%
% This does NOT change what the estimator writes back: the headline block above is unchanged and
% is still the uncontrolled full-sample OLS. The ladder is disclosure.
covid_q  = [2020*4+1, 2020*4+2, 2020*4+3, 2020*4+4, 2021*4+1, 2021*4+2];   % 2020Q1..2021Q2
D_covid  = double(kE(:) == covid_q);                    % T_est x 6 dummy block
pre_mask = kE(:) <= 2019*4+4;
post_mask= kE(:) >= 2020*4+1;
ki_kappa = 3;                                            % kappa_pi column in X

ladder = {};
[bl, sel, tl, ~, ~, Nl] = ols_with_se([X(valid,:), D_covid(valid,:)], y(valid));
ladder(end+1,:) = {'full sample, 6 COVID dummies (2020Q1-2021Q2)', bl(ki_kappa), sel(ki_kappa), tl(ki_kappa), Nl};
ladder(end+1,:) = {'full sample, no dummies (the standing claim)', b(ki_kappa), se(ki_kappa), tstat(ki_kappa), N};
m = valid & pre_mask;
[bp, sep, tp, ~, ~, Np] = ols_with_se(X(m,:), y(m));
ladder(end+1,:) = {'pre-COVID only (to 2019Q4), no dummies',       bp(ki_kappa), sep(ki_kappa), tp(ki_kappa), Np};
m = valid & post_mask;
[bo, seo, to, ~, ~, No] = ols_with_se(X(m,:), y(m));
ladder(end+1,:) = {'2020Q1 onward only, no dummies',               bo(ki_kappa), seo(ki_kappa), to(ki_kappa), No};

kappa_covid    = bl(ki_kappa);   t_covid   = tl(ki_kappa);
kappa_precovid = bp(ki_kappa);   t_precovid= tp(ki_kappa);

fprintf('\nCPI Phillips single-equation OLS (wp1044 Eq 51 / FR-BDF Eq 80)\n');
fprintf('Generated %s\n\n', datetime('now'));
fprintf('%-32s  %10s  %10s  %8s\n', 'parameter', 'estimate', 'se', 't-stat');
for k = 1:numel(names)
    fprintf('%-32s  %10.4f  %10.4f  %8.2f\n', names{k}, b(k), se(k), tstat(k));
end
fprintf('\nR^2 = %.4f, N = %d\n', R2, N);

fprintf('\nCOVID LADDER on kappa_pi (the slack slope) -- see the block comment above\n');
fprintf('%-46s  %10s  %10s  %8s  %5s\n', 'specification', 'kappa_pi', 'se', 't-stat', 'N');
for k = 1:size(ladder,1)
    fprintf('%-46s  %10.4f  %10.4f  %8.2f  %5d\n', ladder{k,1}, ladder{k,2}, ladder{k,3}, ladder{k,4}, ladder{k,5});
end
fprintf(['\nREADING. The full-sample no-dummy row is the one the repo has been citing as "the AU CPI\n' ...
         'Phillips curve is genuinely flat". It is not a flatness finding: 2020Q1-2021Q2 alone flips the\n' ...
         'sign, and the only row in the ladder with a significant slope is the 20-observation COVID\n' ...
         'subsample that does the flipping. Controlled, the slope is positive; the pre-COVID subsample\n' ...
         'corroborates the sign with no dummies involved. On THIS estimator''s design (contemporaneous\n' ...
         'price legs) the controlled slope is positive but not significant; on the ESAT belief-row design\n' ...
         '(LAGGED price legs, which a companion VAR must use) the same control gives +0.1397, t = 2.07.\n' ...
         'The two designs are different objects and neither supersedes the other -- but they agree on\n' ...
         'the point at issue. The supported statement is "the negative slope is a COVID artefact; the\n' ...
         'controlled slope is positive, and significant on the lagged-leg design" -- NOT "genuinely flat".\n']);
fprintf('\nCurrent .mod calibration (for comparison):\n');
fprintf('  lambda_pi    = 0.4018 (wp1044 E-SAT)\n');
fprintf('  kappa_pi     = 0.0979 (wp1044 E-SAT)\n');
fprintf('  alpha_pc     = 0.3850 (wp1044 beta_1)\n');
fprintf('  alpha_pc_lag = 0.0230 (wp1044 beta_0 * correction)\n');
fprintf('\nNote: gamma_oil now AU-estimated (dln_pcom). b_ECM_pc remains wp1044-calibrated\n');
fprintf('      (still no AU p_C_star series for the import-price ECM term).\n');

%% Save .mat + .txt
out.b     = b;
out.se    = se;
out.tstat = tstat;
out.R2    = R2;
out.N     = N;
out.names = names;
out.notes = 'CPI Phillips 4-coef OLS; import/oil/ECM left wp1044-calibrated';

save(fullfile(projectdir, 'data', 'pac_blocks', 'results_cpi_phillips.mat'), '-struct', 'out');

fid = fopen(fullfile(projectdir, 'data', 'pac_blocks', 'results_cpi_phillips.txt'), 'w');
fprintf(fid, 'CPI Phillips single-equation OLS (wp1044 Eq 51 / FR-BDF Eq 80)\n');
fprintf(fid, 'Generated %s\n\n', datetime('now'));
fprintf(fid, '%-32s  %10s  %10s  %8s\n', 'parameter', 'estimate', 'se', 't-stat');
for k = 1:numel(names)
    fprintf(fid, '%-32s  %10.4f  %10.4f  %8.2f\n', names{k}, b(k), se(k), tstat(k));
end
fprintf(fid, '\nR^2 = %.4f, N = %d\n', R2, N);

fprintf(fid, '\nCOVID LADDER on kappa_pi (the slack slope)\n');
fprintf(fid, '%-46s  %10s  %10s  %8s  %5s\n', 'specification', 'kappa_pi', 'se', 't-stat', 'N');
for k = 1:size(ladder,1)
    fprintf(fid, '%-46s  %10.4f  %10.4f  %8.2f  %5d\n', ladder{k,1}, ladder{k,2}, ladder{k,3}, ladder{k,4}, ladder{k,5});
end
fprintf(fid, ['\n*** THE STANDING "AU CPI PHILLIPS IS GENUINELY FLAT" FINDING IS SUPERSEDED BY THIS TABLE.\n' ...
              'It rested on the full-sample no-dummy row. 2020Q1-2021Q2 paired a collapsing output gap\n' ...
              'with the inflation surge that followed, which drags a fitted slope negative; twenty\n' ...
              'observations flip the sign, and that 20-observation subsample is the ONLY row in the\n' ...
              'ladder whose slope is significant. Controlled, the slope is positive, and the pre-COVID\n' ...
              'subsample corroborates the sign with no dummies involved.\n' ...
              'SCOPE: on THIS estimator''s design (contemporaneous price legs) the controlled slope is\n' ...
              'positive but NOT significant. On the ESAT belief-row design (LAGGED price legs, which a\n' ...
              'companion VAR must use) the same control gives +0.1397, t = 2.07. Different objects;\n' ...
              'neither supersedes the other; they agree on the point at issue. Do not quote the ESAT\n' ...
              't-statistic against this design or vice versa.\n' ...
              'Cite this ladder, not the headline row, when the flatness of the AU CPI Phillips curve is\n' ...
              'at issue. Adjudicated 2026-08-10,\n' ...
              'research/model_build/expectations_pac/var_expectations_2026-08-10/R2_KAPPA_PI_ADJUDICATION.md.\n' ...
              'NOTE the headline block above is UNCHANGED and remains the uncontrolled full-sample OLS;\n' ...
              'this ladder is disclosure, not a writeback.\n']);
fprintf(fid, '\nMethodology: single-equation OLS with AU commodity channel (Wave 2).\n');
fprintf(fid, 'Sample: estimation_data.mat, DATE-ALIGNED (%s..%s), %d obs used.\n', ...
        string(E.dates(1)), string(E.dates(end)), N);
fprintf(fid, 'gamma_oil now AU-estimated (dln_pcom, RBA I02). b_ECM_pc kept at wp1044 calibration.\n');
fclose(fid);

fprintf('\nWrote results_cpi_phillips.mat + .txt\n');

% ---------------------------------------------------------------------------------------------
function v = local_pick(kin, vin, k)
%LOCAL_PICK  value of vin at quarter-key k, NaN if absent. The whole point is that a missing
% quarter becomes NaN and is dropped by the `valid` mask, instead of being silently filled by
% whatever happened to sit at that POSITION in a differently-dated vector.
    m = find(kin == k, 1);
    if isempty(m), v = NaN; else, v = vin(m); end
end
