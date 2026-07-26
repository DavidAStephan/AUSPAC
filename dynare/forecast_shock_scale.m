function [sd, prov] = forecast_shock_scale(mode, UV, ci, M_)
%FORECAST_SHOCK_SCALE  Per-shock innovation scale for the residual-replay density fan.
% mode 'replay'    (legacy A/B only): controlled shocks take their REPLAY-IMPLIED LEVEL sample
%                  s.d.; uncontrolled shocks keep the .mod shocks-block stderr.
% mode 'declared'  (legacy/A-B only): every shock takes the .mod shocks-block stderr.
% mode 'replay_af' (production, D fix 2026-07-27): controlled shocks take the innovation s.d. of
%                  the PERSISTENT add-factor process actually simulated, u_s = rho*u_{s-1}+sigma*Z,
%                  estimated AT the imposed rho (forecast_cfg().rho_af); uncontrolled shocks keep
%                  the .mod stderr. See forecast_fan_var.m for the analytic variance this feeds.
% Rationale: for a control shock the replay-implied innovation IS the forecast-relevant
% surprise; the shocks-block stderr is an equation-residual s.d. and is 19x too small for
% eps_n_nm (S2_results.md S1). NO .mod edit -- this is a forecast-device choice, not a
% model parameter change (P1 publisher-fix plan, Item C, 2026-07-26).
%
% Inputs:
%   mode  'replay' | 'declared' | 'replay_af'
%   UV    (ne x Tn) matrix of per-quarter shock draws implied by the full-sample replay
%         (forecast_backtest_mh.m's replay_loop / run_forecast.m's replay loop UV output)
%   ci    column indices (into M_.exo_names) of the CONTROLLED shocks (the observable map)
%   M_    Dynare M_ struct (for M_.Sigma_e, M_.exo_names)
%
% Outputs:
%   sd    (ne x 1) per-shock draw s.d., model units
%   prov  provenance struct array over ci: name, declared, replay (legacy level, back-compat),
%         ratio (legacy level/declared, back-compat), level (replay-implied LEVEL s.d.), innov
%         (the mode-'replay_af' innovation s.d. actually returned), ar1 (per-shock replay-residual
%         AR(1) coefficient), ratio_innov (innov/declared -- the FLAG statistic as of the D fix;
%         see run_forecast.m Step 8f -- level-s.d./declared is NOT a scale statistic for a
%         near-random-walk residual, it grows with every added vintage quarter).
    sd_dec = sqrt(diag(M_.Sigma_e));
    assert(size(UV,2) >= 40, 'replay too short (%d obs) to estimate innovation scales', size(UV,2));
    switch mode
        case 'declared'
            sd = sd_dec;
        case 'replay'
            sd = sd_dec;
            sd(ci) = std(UV(ci,:), 0, 2);
        case 'replay_af'
            % D fix 2026-07-27: innovation s.d. of the PERSISTENT add-factor process actually
            % simulated, u_s = rho*u_{s-1} + sigma*Z, estimated AT the imposed rho. The rho=1 case
            % is sd(diff(u)); the level s.d. std(UV) is NOT an innovation scale for a residual that
            % cannot reject a unit root (c_shock_diag4.txt A: AR(1) 0.99-1.00 on eps_10y/eps_n_nm/eps_q).
            rho = forecast_cfg().rho_af;
            sd = sd_dec;
            sd(ci) = std(UV(ci,2:end) - rho*UV(ci,1:end-1), 0, 2);
        otherwise
            error('forecast_shock_scale:bad_mode', 'mode must be replay|declared|replay_af');
    end
    assert(all(sd(ci) > 0), 'a controlled shock has zero innovation scale under mode %s', mode);
    ar1_fun = @(u) u(1:end-1).'\u(2:end).';   % OLS AR(1) coefficient, no intercept (demeaned by construction of u)
    ar1_vals = arrayfun(@(k) ar1_fun(UV(k,:)), ci);
    level_vals = std(UV(ci,:),0,2);
    innov_vals = std(UV(ci,2:end) - forecast_cfg().rho_af*UV(ci,1:end-1), 0, 2);
    prov = struct('name', {M_.exo_names(ci)}, 'declared', sd_dec(ci), 'replay', level_vals, ...
                  'ratio', level_vals./sd_dec(ci), 'level', level_vals, 'innov', innov_vals, ...
                  'ar1', ar1_vals(:), 'ratio_innov', innov_vals./sd_dec(ci));
end
