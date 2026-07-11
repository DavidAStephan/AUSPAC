function betas = pac_boot_iterate_employment(D, Phi, ZL_full)
%PAC_BOOT_ITERATE_EMPLOYMENT Replicates estimate_pac_employment.m's
%iterative-OLS outer loop EXACTLY -- same formulas, same initial values,
%same tolerance/max_iter -- but with Phi/ZL_full supplied as arguments
%instead of taken from build_block_var.m's own call, so
%report_bootstrap_ses.m (audit C3) can re-run the second-stage estimation on
%a bootstrap-redrawn first-stage VAR (boot_resample_var.m) while holding
%every OBSERVED (non-generated) regressor and the dependent variable fixed
%at D's values (captured by estimate_pac_employment.m's AUSPAC_BOOT_DUMP
%hook). See estimate_pac_employment.m (the "Iterative OLS" section) for the
%reference implementation this mirrors; keep the two in lock-step if that
%section ever changes.
%
% Inputs:
%   D        - struct loaded from boot_dump_employment.mat
%   Phi      - k x k VAR(1) transition matrix (production Phi, or a
%              boot_resample_var.m redraw)
%   ZL_full  - nObs x k lagged-state matrix matching Phi (production
%              ZL_full, or a boot_resample_var.m redraw)
%
% Output: betas struct with beta_0, beta_lags, beta_4, omega, chi, iters,
%         converged -- beta_0 is b0_n. (No damping in this block's loop, so
%         beta_0 IS the raw final-iteration OLS coefficient already;
%         beta_0_raw is included as an alias for interface-parity with
%         pac_boot_iterate_consumption.m, where damping makes the two
%         differ.)

omega = D.omega; depth = D.depth; max_iter = D.max_iter; tol = D.tol;
beta_0 = D.beta_0_init; beta_lags = D.beta_lags_init; beta_4 = D.beta_4_init;

for iter = 1:max_iter
    chi = solve_pac_chi_exact(beta_lags, omega, depth);

    PV_gap   = compute_pv_term(Phi, chi, D.idx_n_hat, ZL_full, 1);
    PV_trend = omega * lag1(D.Delta_n_bar);
    sum_b    = sum(beta_lags);
    derived_coef = 1 - sum_b - omega;

    LHS = D.Delta_n_S - PV_gap - PV_trend - derived_coef * lag1(D.Delta_n_bar);

    X = [ones(D.nQ, 1), lag1(D.n_S_target_gap), ...
         lag1(D.Delta_n_S), lagn(D.Delta_n_S, 2), lagn(D.Delta_n_S, 3), ...
         D.Delta_q_hat, D.d_20Q2, D.d_20Q3];

    b = ols_with_se(X, LHS);
    beta_0_new    = b(2);
    beta_lags_new = b(3:5);
    beta_4_new    = b(6);

    delta = norm([beta_0_new - beta_0; beta_lags_new - beta_lags; beta_4_new - beta_4]);
    beta_0 = beta_0_new; beta_lags = beta_lags_new; beta_4 = beta_4_new;
    if delta < tol, break; end
end

betas = struct('beta_0', beta_0, 'beta_lags', beta_lags, 'beta_4', beta_4, ...
    'beta_0_raw', beta_0, 'omega', omega, 'chi', chi, 'iters', iter, 'converged', delta < tol);
end
