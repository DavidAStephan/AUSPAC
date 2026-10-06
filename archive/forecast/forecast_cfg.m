function C = forecast_cfg()
%FORECAST_CFG  Canonical AU-PAC forecast-DEVICE configuration. SINGLE SOURCE OF TRUTH.
% Every production forecast/backtest/OOS script reads rho_af from here. Before 2026-07-27 the
% value was duplicated as a literal in TWELVE tracked scripts (run_forecast.m:23,
% forecast_backtest_mh.m:73, D26_oos_harness.m:120, forecast_backtest_divisions.m:64,
% forecast_backtest_industry.m:102, forecast_optcontrol.m:62, forecast_density.m:26,
% forecast_conditional.m:28, forecast_baseline.m:39, forecast_backtest.m:22,
% forecast_currentvintage.m:180, forecast_ragged.m:62), so the forecast and the OOS yardstick it
% calibrates against could silently disagree. See research/sessions_archive/session_2026-07-27/D_forecast_device_fix.md.
%
% rho_af = per-quarter decay of the terminal residual add-factor, AND (from 2026-07-27) the AR(1)
%   coefficient of the persistent add-factor process whose innovation s.d. is estimated AT this
%   same rho (forecast_shock_scale.m mode 'replay_af'). One number governs mean decay and scale.
%   SELECTED BY OOS SKILL over the pre-registered grid {0,0.25,0.5,0.75,0.9,0.95,1.0}; see
%   archive/results_forecast_rho_sweep.txt for the criterion and the winning value's evidence.
%   Measured replay-residual AR(1) of the five flagged shocks: 0.925-1.002 (c_shock_diag4.txt A).
% NOTE: the rho_af = 0 SENSITIVITY arms (forecast_backtest_mh.m:83, D26_oos_harness.m:222) are
%   deliberate literals and must NOT read this field.
%
% STEP 5 DECISION (2026-07-27, d_rho_af_oos_sweep.m -> results_forecast_rho_sweep.txt): grid
%   {0,0.25,0.5,0.75,0.9,0.95,1.0}, criterion L(rho)=mean log(RMSE_model/RMSE_RW) over 20
%   (var,h) cells. rho_star_full=0.95 (L=0.3001), rho_star_exC=1.00 (L=0.3335). Branch D5 FIRED:
%   rho*=0.95 in {0.75,0.90,0.95} and L(0.90)=0.3042 <= L(rho*)+0.010=0.3101, so the value ADOPTED
%   is the pre-registered 0.90, not the raw argmin 0.95. dL_full(0.90 vs 0.50) = -0.2119 (skill
%   IMPROVES); nbeat_full(0.90) = 8/20 (>= 7, the pre-fix status quo); RW-invariance check passed
%   at 0.000e+00 (D2/D3/D4 all cleared -- full/exCOVID argmins 1 grid step apart, not diverging).
C.rho_af   = 0.90;
C.H        = 12;
C.N        = 3000;
C.Hset_oos = [1 2 4 8];
C.rho_grid = [0 0.25 0.5 0.75 0.9 0.95 1.0];
end
