function betas = pac_boot_iterate_consumption(D, Phi, ZL_full)
%PAC_BOOT_ITERATE_CONSUMPTION Replicates estimate_pac_consumption.m's
%iterative-OLS outer loop EXACTLY -- same formulas, same initial values,
%same damping/clamps/tolerance/max_iter -- but with Phi/ZL_full supplied as
%arguments instead of taken from build_block_var.m's own call, so
%report_bootstrap_ses.m (audit C3) can re-run the second-stage estimation on
%a bootstrap-redrawn first-stage VAR (boot_resample_var.m) while holding
%every OBSERVED (non-generated) regressor and the dependent variable fixed
%at D's values (captured by estimate_pac_consumption.m's AUSPAC_BOOT_DUMP
%hook). See estimate_pac_consumption.m (the "Iterative OLS" section) for the
%reference implementation this mirrors; keep the two in lock-step if that
%section ever changes.
%
% Inputs:
%   D        - struct loaded from boot_dump_consumption.mat
%   Phi      - k x k VAR(1) transition matrix (production Phi, or a
%              boot_resample_var.m redraw)
%   ZL_full  - nObs x k lagged-state matrix matching Phi (production
%              ZL_full, or a boot_resample_var.m redraw)
%
% Output: betas struct with beta_0, beta_1, alpha_1, beta_PAC, beta_2,
%         beta_3, chi, iters, converged. NOTE: beta_0/beta_1/... are the
%         DAMPED post-update values used internally to drive the next
%         iteration's chi -- estimate_pac_consumption.m's own "Final"
%         printout, report_hac_tstats.m, and report_pv_restriction_tests.m
%         all instead report the RAW (undamped) coefficient from the FINAL
%         OLS call, which is also returned here as beta_0_raw etc. (the
%         "headline b0_c" this driver bootstraps is beta_0_raw, matching
%         those other reports exactly).

omega_c = D.omega_c; depth = D.depth; damping = D.damping; chi_max = D.chi_max;
max_iter = D.max_iter; tol = D.tol;

beta_0 = D.beta_0_init; beta_1 = D.beta_1_init; alpha_1 = D.alpha_1_init;
beta_PAC = D.beta_PAC_init; beta_2 = D.beta_2_init; beta_3 = D.beta_3_init;

for iter = 1:max_iter
    chi = solve_pac_chi_exact([beta_1], omega_c, depth);
    chi = min(chi, chi_max);
    chi = max(chi, 0);

    PV2_yH = compute_pv_term(Phi, chi, D.idx_yH, ZL_full, 2);
    PV_i   = compute_pv_term(Phi, chi, D.idx_i,  ZL_full, 1);
    PV_pi  = compute_pv_term(Phi, chi, D.idx_pi, ZL_full, 1);
    PV_rLH_gap = PV_i - PV_pi;

    LHS = D.dln_c - PV2_yH;

    X = [ones(D.nQ, 1), D.ecm_lag, lag1(D.dln_c), PV_rLH_gap, ...
         D.Delta_y_bar_lag, D.HtM_term, D.impact_rate_gap, ...
         D.d20q1, D.d20q2, D.d20q3, D.d20q4];

    b = ols_with_se(X, LHS);
    beta_0_raw = b(2); beta_1_raw = b(3); alpha_1_raw = b(4);
    beta_PAC_raw = b(5); beta_2_raw = b(6); beta_3_raw = b(7);
    b1_proposed  = damping * b(3) + (1 - damping) * beta_1;
    beta_1_new   = max(0.01, min(0.50, b1_proposed));
    beta_0_new   = max(0.01, min(0.80, damping * b(2) + (1 - damping) * beta_0));
    alpha_1_new  = damping * b(4) + (1 - damping) * alpha_1;
    beta_PAC_new = damping * b(5) + (1 - damping) * beta_PAC;
    beta_2_new   = damping * b(6) + (1 - damping) * beta_2;
    beta_3_new   = damping * b(7) + (1 - damping) * beta_3;

    delta = norm([beta_0_new-beta_0, beta_1_new-beta_1, alpha_1_new-alpha_1, ...
                  beta_PAC_new-beta_PAC, beta_2_new-beta_2, beta_3_new-beta_3]);
    beta_0 = beta_0_new; beta_1 = beta_1_new; alpha_1 = alpha_1_new;
    beta_PAC = beta_PAC_new; beta_2 = beta_2_new; beta_3 = beta_3_new;
    if delta < tol, break; end
end

betas = struct('beta_0', beta_0, 'beta_1', beta_1, 'alpha_1', alpha_1, ...
    'beta_PAC', beta_PAC, 'beta_2', beta_2, 'beta_3', beta_3, ...
    'beta_0_raw', beta_0_raw, 'beta_1_raw', beta_1_raw, 'alpha_1_raw', alpha_1_raw, ...
    'beta_PAC_raw', beta_PAC_raw, 'beta_2_raw', beta_2_raw, 'beta_3_raw', beta_3_raw, ...
    'chi', chi, 'iters', iter, 'converged', delta < tol);
end
