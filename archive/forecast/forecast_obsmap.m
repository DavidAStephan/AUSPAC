function map = forecast_obsmap(mode)
%FORECAST_OBSMAP  Canonical residual-replay observable/shock map (S2 design 2026-07-25,
% register item 4.7). map columns: {model var, controlling shock, scale flag (1 = data is
% %x100 -> /100 before use)}.
%
% 'production' (default) = 11 observables including measured unemployment
%   (u_meas_rep <- ABS 6202 A84423050A minus HP(lambda=1e5) NAIRU trend, pp, controlled by
%   eps_u_meas as of 2026-07-28 -- was eps_n_nm; see the in-body note). This is the S2
%   machinery deliverable; it IS wired into all four production
%   scripts (run_forecast.m / forecast_currentvintage.m / forecast_backtest_mh.m /
%   D26_oos_harness.m) as of the 2026-07-26 session. Proven end-to-end on one origin in
%   research/model_build/ll_production/stages012_2026-07-25/ (see S2 implementer completion note).
% 'legacy10' = pre-2026-07-25 mode (unchanged), kept for same-session A/B comparison. NOTE:
%   the design's original acceptance A2 ("legacy10 reproduces the committed
%   results_forecast_eval_mh.txt bit-identically") is WITHDRAWN per
%   S2_design_verification.md required correction 1 -- the committed file was built on a
%   127-obs/2024Q4 panel and the on-disk estimation_data.mat is now 132-obs/2026Q1 and not
%   reproducible from raw inputs (dataset.csv gone). 'legacy10' here is for a same-session
%   A/B on the CURRENT panel only, not for bit-identity against the stale committed file.
%
% See research/model_build/ll_production/stages012_2026-07-25/S2_design_u_gap_oos.md and S2_design_verification.md.
if nargin < 1, mode = 'production'; end
map = {'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1; ...
       'pi_us','eps_pi_us',0;'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1; ...
       'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
if strcmp(mode,'production')
    % 2026-07-28 MEASUREMENT-SHOCK FIX: the controlling shock is now the dedicated measurement
    % residual eps_u_meas (au_pac.mod, u_meas_rep equation), not eps_n_nm. Before the fix the only
    % instrument for measured unemployment was the non-mining EMPLOYMENT ECM residual, which the
    % replay drove to 19x (level s.d.) / 39x (worst quarter) its declared 0.004852 and which
    % injected spurious employment shocks into every state. eps_u_meas loads 1:1 on u_meas_rep
    % (a leaf) and on nothing else. See research/sessions_archive/session_2026-07-28/A_measurement_shock.md.
    map(end+1,:) = {'u_meas_rep','eps_u_meas',0};
elseif ~strcmp(mode,'legacy10')
    error('forecast_obsmap:bad_mode', 'mode must be ''production'' or ''legacy10'' (got ''%s'').', mode);
end
end
