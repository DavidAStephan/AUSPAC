function [sd, prov] = forecast_shock_scale(mode, UV, ci, M_)
%FORECAST_SHOCK_SCALE  Per-shock innovation scale for the residual-replay density fan.
% mode 'replay'   (production): controlled shocks take their REPLAY-IMPLIED sample s.d.;
%                 uncontrolled shocks keep the .mod shocks-block stderr.
% mode 'declared' (legacy/A-B only): every shock takes the .mod shocks-block stderr.
% Rationale: for a control shock the replay-implied innovation IS the forecast-relevant
% surprise; the shocks-block stderr is an equation-residual s.d. and is 19x too small for
% eps_n_nm (S2_results.md S1). NO .mod edit -- this is a forecast-device choice, not a
% model parameter change (P1 publisher-fix plan, Item C, 2026-07-26).
%
% Inputs:
%   mode  'replay' | 'declared'
%   UV    (ne x Tn) matrix of per-quarter shock draws implied by the full-sample replay
%         (forecast_backtest_mh.m's replay_loop / run_forecast.m's replay loop UV output)
%   ci    column indices (into M_.exo_names) of the CONTROLLED shocks (the observable map)
%   M_    Dynare M_ struct (for M_.Sigma_e, M_.exo_names)
%
% Outputs:
%   sd    (ne x 1) per-shock draw s.d., model units
%   prov  provenance struct array over ci: name, declared, replay, ratio
    sd_dec = sqrt(diag(M_.Sigma_e));
    assert(size(UV,2) >= 40, 'replay too short (%d obs) to estimate innovation scales', size(UV,2));
    switch mode
        case 'declared'
            sd = sd_dec;
        case 'replay'
            sd = sd_dec;
            sd(ci) = std(UV(ci,:), 0, 2);
        otherwise
            error('forecast_shock_scale:bad_mode', 'mode must be replay|declared');
    end
    assert(all(sd(ci) > 0), 'a controlled shock has zero replay-implied innovation scale');
    prov = struct('name', {M_.exo_names(ci)}, 'declared', sd_dec(ci), 'replay', std(UV(ci,:),0,2), ...
                  'ratio', std(UV(ci,:),0,2)./sd_dec(ci));
end
