function R = pv_restriction_test(X, LHS_restricted, PV_term, pv_name, block_name)
%PV_RESTRICTION_TEST  Free-coefficient nested test of the structural +1 PV
%coefficient restriction used throughout the PAC blocks.
%
% AUDIT CONTEXT (impl-estimation-identification, C1, 2026-07-11): every PAC
% block imposes its theoretical present-value forcing-term coefficient at
% exactly +1 BY SUBTRACTION -- the estimator forms
%   LHS_restricted = (dependent variable) - PV_term - (other imposed terms)
% and then runs OLS of LHS_restricted on the remaining free regressors X.
% That subtraction is algebraically equivalent to constraining the
% coefficient on PV_term to 1 in the "full" regression of the ORIGINAL
% dependent variable on [X, PV_term]. No estimator anywhere tested whether
% AU data actually supports that restriction; the paper's Table 3.3
% "4 of 5 pass" claim had nothing backing it in-repo. This function is the
% missing test: it undoes ONLY the PV_term subtraction (every other imposed
% structural term -- growth-neutrality derived coefficients, trend PV legs,
% user-cost PV legs -- stays imposed exactly as in the restricted spec), adds
% PV_term back as a free regressor, and reports:
%   - the free coefficient estimate + classical and HAC (Newey-West,
%     Bartlett kernel, default truncation floor(4*(n/100)^(2/9))) SEs
%   - a Wald test of H0: coefficient = 1 (classical and HAC)
%   - a nested F-test of the same single linear restriction, using the
%     RESTRICTED model's own residual sum of squares (recomputed internally
%     from X/LHS_restricted so it is always numerically consistent with the
%     unrestricted RSS used here, independent of what any calling script's
%     damped iteration loop happened to report last)
%
% This is a PURE POST-HOC DIAGNOSTIC: it reads already-formed X/LHS_restricted/
% PV_term objects and does not write back into, or otherwise influence, the
% calling script's point estimates, pins, or convergence loop. Calling it is
% always safe to add unconditionally after a block's iterative OLS has
% converged; existing coefficients/SEs are computed exactly as before.
%
% Inputs:
%   X               - (T x k) design matrix of the RESTRICTED regression's
%                      FREE regressors (identical to what the caller passed
%                      to ols_with_se/ols_full for its final iteration)
%   LHS_restricted  - (T x 1) the restricted regression's dependent variable,
%                      i.e. original dep. var minus PV_term minus any other
%                      imposed terms (the "LHS" object the caller already
%                      built)
%   PV_term         - (T x 1) the present-value forcing term whose
%                      coefficient is fixed at +1 in the restricted spec
%   pv_name         - display name of the freed regressor, e.g. 'PV^2(yH-ybar)'
%   block_name      - display name of the block, e.g. 'Consumption (pac_c)'
%
% Output: struct R with fields
%   block, pv_name, coef, se_cl, t_cl_vs1, p_cl, se_nw, nw_lags, t_nw_vs1,
%   p_nw, wald_chi2_cl, p_wald_cl, F_stat, p_F, rss_r, rss_u, n, k_u,
%   reject_5pct_cl, reject_5pct_nw, verdict (string)

LHS_free = LHS_restricted + PV_term;
X_free   = [X, PV_term];

% --- restricted RSS, recomputed self-consistently on the SAME NaN mask the
%     unrestricted fit below will use (ols_with_se drops NaNs internally per
%     call; X/LHS_restricted and X_free/LHS_free share the same valid rows
%     because PV_term participates in both, so this is apples-to-apples). ---
[~, ~, ~, ~, rss_r, n_r] = ols_with_se(X, LHS_restricted);

% --- unrestricted (free-coefficient) fit ---
[b, se, ~, ~, rss_u, n_u] = ols_with_se(X_free, LHS_free);
assert(n_r == n_u, 'pv_restriction_test: restricted/unrestricted sample sizes differ (%d vs %d) -- NaN pattern mismatch between X and PV_term.', n_r, n_u);

k_u  = size(X_free, 2);
coef = b(end);
se_cl = se(end);
df    = n_u - k_u;

t_cl = (coef - 1) / se_cl;
p_cl = 2 * (1 - tcdf(abs(t_cl), df));
wald_chi2_cl = t_cl^2;                       % single linear restriction: Wald chi2(1) == t_cl^2
p_wald_cl    = 1 - chi2cdf(wald_chi2_cl, 1);

% --- HAC (Newey-West) version of the same Wald test ---
L  = floor(4 * (n_u / 100)^(2/9));
Rh = ols_full(X_free, LHS_free, L);
se_nw = Rh.se_nw(end);
t_nw  = (Rh.b(end) - 1) / se_nw;
p_nw  = 2 * (1 - tcdf(abs(t_nw), df));

% --- nested F-test (restricted vs unrestricted RSS), single restriction ---
F_stat = ((rss_r - rss_u) / 1) / (rss_u / df);
p_F    = 1 - fcdf(F_stat, 1, df);

reject_5pct_cl = p_cl < 0.05;
reject_5pct_nw = p_nw < 0.05;
if reject_5pct_cl || reject_5pct_nw
    verdict = 'REJECTS H0: coef=1 (fails +1 restriction)';
else
    verdict = 'FAILS TO REJECT H0: coef=1 (consistent with +1 restriction)';
end

% --- identification-strength diagnostic: how much of PV_term's variation is
%     collinear with the OTHER free regressors X? R^2 close to 1 means the
%     freed coefficient is only weakly pinned down by the data (a "fails to
%     reject" verdict there is a weak-power non-result, not real support for
%     +1) -- this matters because two of the five blocks below return huge
%     SEs on the freed coefficient. Flagged, not auto-resolved: a judgment
%     call on power belongs in the write-up, not silently in the test. ---
[~, ~, ~, r2_pv_on_X] = ols_with_se(X, PV_term);
% Second, independent failure mode: PV_term can be nearly ORTHOGONAL to X
% (low r2_pv_on_X) and STILL be uninformative if PV_term itself has almost no
% variance (e.g. a block whose converged discount chi sits at/near its lower
% clamp, so chi*Phi*z_{t-1} is tiny for every t). Report the coefficient's own
% 95% CI width (HAC) directly -- self-evidently uninformative if it dwarfs the
% coefficient scale, regardless of which failure mode caused it.
ci95_halfwidth_nw = 1.96 * se_nw;
weak_id = (r2_pv_on_X > 0.90) || (ci95_halfwidth_nw > 10);

R = struct('block', block_name, 'pv_name', pv_name, 'coef', coef, ...
    'se_cl', se_cl, 't_cl_vs1', t_cl, 'p_cl', p_cl, ...
    'se_nw', se_nw, 'nw_lags', L, 't_nw_vs1', t_nw, 'p_nw', p_nw, ...
    'wald_chi2_cl', wald_chi2_cl, 'p_wald_cl', p_wald_cl, ...
    'F_stat', F_stat, 'p_F', p_F, 'rss_r', rss_r, 'rss_u', rss_u, ...
    'n', n_u, 'k_u', k_u, 'reject_5pct_cl', reject_5pct_cl, ...
    'reject_5pct_nw', reject_5pct_nw, 'verdict', verdict, ...
    'r2_pv_on_X', r2_pv_on_X, 'ci95_halfwidth_nw', ci95_halfwidth_nw, 'weak_id', weak_id);

fprintf('\n[PV-RESTRICTION TEST] %s -- free coefficient on %s\n', block_name, pv_name);
fprintf('  coef=%.4f  se(cl)=%.4f  t(cl, vs 1)=%.2f  p(cl)=%.4f\n', coef, se_cl, t_cl, p_cl);
fprintf('  se(NW,L=%d)=%.4f  t(NW, vs 1)=%.2f  p(NW)=%.4f\n', L, se_nw, t_nw, p_nw);
fprintf('  Wald chi2(1, cl)=%.2f  p=%.4f  |  Nested F(1,%d)=%.2f  p=%.4f\n', ...
    wald_chi2_cl, p_wald_cl, df, F_stat, p_F);
if weak_id
    weak_id_msg = '  <- WEAK IDENTIFICATION, verdict is low-power';
else
    weak_id_msg = '';
end
fprintf('  R^2(PV_term ~ X) = %.4f, coef 95%% CI(NW) = [%.2f, %.2f]%s\n', ...
    r2_pv_on_X, coef - ci95_halfwidth_nw, coef + ci95_halfwidth_nw, weak_id_msg);
fprintf('  N=%d, k_unrestricted=%d  ->  %s\n', n_u, k_u, verdict);
end
