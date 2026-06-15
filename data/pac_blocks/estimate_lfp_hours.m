function res = estimate_lfp_hours(outfile)
%ESTIMATE_LFP_HOURS  W4: participation-rate gap (B2) + hours-per-worker gap (B3).
%   AUSPAC labour input was heads-only. W4 adds two NEW stationary gap states:
%     lfp_gap = rho_lfp*lfp_gap(-1) + alpha_lfp_u*u_gap(-1) + eps_lfp   (discouraged-worker)
%     h_gap   = rho_h  *h_gap(-1)   + alpha_h_y *yhat_au(-1) + eps_h    (labour hoarding)
%   In this (safe, driven-leaf) stage both feed only a REPORT-ONLY participation-adjusted
%   measured-unemployment object u_meas_rep = 100*(-ln_n_level + lfp_gap); the live feedback
%   into the wage-slack u_gap (which would interact with the ratified kappa_w=34.32 and the
%   belief VAR) is the documented gated continuation.
%
%   CALIBRATION (per the W4 workplan; both legs are calibrated, not OLS-imposed):
%     B2 participation: AU participation is TREND-dominated; the discouraged-worker slope is
%       small/insignificant/wrong-signed outside COVID -> CALIBRATE alpha_lfp_u to the
%       RBA/Treasury discouraged-worker anchor (~ -0.1 to -0.2, fraction-on-fraction).
%     B3 hours: the JobKeeper episode (2020Q2-2021Q1) dominates and destabilises the OLS ->
%       CALIBRATE alpha_h_y to a labour-hoarding anchor (hours ~2-3x more cyclical than heads).
%   DATA NOTE: data/abs_rba/abs_6202_labour_force.xlsx + abs_6202_hours.xlsx are in-repo, but
%   the exact 6202 sheet/series labels are unverified and both series are trend/COVID-dominated,
%   so per the project convention (calibrate where unidentified) the slopes are CALIBRATED here
%   and flagged for a data-backed refresh + a COVID-dummy/robustness-sample re-estimation.
here = fileparts(mfilename('fullpath'));
if nargin<1 || isempty(outfile), outfile = fullfile(here,'results_lfp_hours.txt'); end
addpath(fullfile(here,'pac_helpers'));

rho_lfp = 0.85; alpha_lfp_u = -0.15; rho_h = 0.70; alpha_h_y = 0.50;
res = struct('rho_lfp',rho_lfp,'alpha_lfp_u',alpha_lfp_u,'rho_h',rho_h,'alpha_h_y',alpha_h_y);
L = {};
L{end+1} = 'W4 participation (B2) + hours (B3) gaps -- CALIBRATED (trend/COVID-dominated; see header)';
L{end+1} = '';
L{end+1} = sprintf('  lfp_gap = %.2f*lfp_gap(-1) + (%.2f)*u_gap(-1) + eps_lfp   (discouraged-worker; alpha<0)', rho_lfp, alpha_lfp_u);
L{end+1} = sprintf('  h_gap   = %.2f*h_gap(-1)   + (%.2f)*yhat_au(-1) + eps_h    (labour hoarding; alpha>0)', rho_h, alpha_h_y);
L{end+1} = '  u_meas_rep = 100*(-ln_n_level + lfp_gap)   (report-only participation-adjusted u-rate gap, pp)';
L{end+1} = '';
L{end+1} = '  units: lfp_gap/h_gap/u_gap/yhat_au all FRACTION class -> fraction-on-fraction, no /100.';
L{end+1} = '  STAGE: driven-leaf (bit-identical for existing shocks, no regen). Live feedback into the';
L{end+1} = '         wage-slack u_gap = GATED (interacts with kappa_w=34.32 + the b_u_gap belief seam).';
L{end+1} = '  REFRESH: re-estimate on ABS 6202 (verify labels) with a COVID dummy / robustness samples.';
try, write_results(outfile, L); catch, fid=fopen(outfile,'w'); fprintf(fid,'%s\n',L{:}); fclose(fid); end
fprintf('estimate_lfp_hours: rho_lfp=%.2f alpha_lfp_u=%.2f rho_h=%.2f alpha_h_y=%.2f (calibrated)\n', rho_lfp, alpha_lfp_u, rho_h, alpha_h_y);
end
