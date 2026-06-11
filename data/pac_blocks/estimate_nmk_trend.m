function res = estimate_nmk_trend(outfile)
%ESTIMATE_NMK_TREND  T1.7 (roadmap 2026-06-11, G6): the NDIS/care-economy
%   trend leg. The dominant 2020s AU employment story (O+P+Q share 25%->31%)
%   is unrepresentable: non-market potential rides g_y + the G-routing term,
%   and the Leontief employment leg n_q_nmk=0.2538 is CYCLICAL-only (the OLS
%   constant ate the trend). New exogenous leaf
%       nmk_trend = rho_nt*nmk_trend(-1) + eps_nt     [fraction/q deviation]
%   added to dln_y_star_nmk AND topped up into ln_N_nmk at (1 - n_q_nmk) so
%   the TOTAL trend->employment loading is ~1 (Leontief), while the cyclical
%   loading stays the estimated n_q_nmk.
%   This file executes the roadmap's "calibrate to the Labour Account O+P+Q
%   trend differential" reproducibly: rho_nt = 0.95 CALIBRATED (the AR(1) of
%   an HP-trend is unidentified ~0.99 — any 0.9-0.99 fits; 0.95 = the
%   roadmap/dln_pop_bar leaf convention); sigma_nt matched to the observed
%   stationary std of the trend differential: sigma = std*sqrt(1-rho^2).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_nmk_trend.matport.txt');
end
root = auspac_root();
RHO_NT = 0.95;   % calibrated (see header)

% O+P+Q persons (M19), ABS Labour Account SDMX long CSV
T = readtable(fullfile(root, 'data', 'abs_rba', 'abs_labour_acct_q_nonmarket_OPQ_sa.csv'), ...
              'VariableNamingRule', 'preserve');
meas = string(T.('MEASURE'));
isP = (meas == "M19");
tp = string(T.('TIME_PERIOD')); tp = tp(isP);
vv = double(T.('OBS_VALUE'));   vv = vv(isP);
yq = str2double(extractBefore(tp, 5))*4 + str2double(extractAfter(tp, '-Q'));
[yq, ord] = sort(yq); vv = vv(ord);
% sum duplicate quarters (if industries are stacked)
[uq, ~, ic] = unique(yq);
nOPQ = accumarray(ic, vv);

% total employed persons (ABS 6202 via extended_dataset.csv)
[yq_t, ntot] = load_macro_csv(fullfile(root, 'data', 'extended_dataset.csv'), 'au_employment');
[keys, nO, nT] = align_quarters(uq, nOPQ, yq_t, ntot);

d = 100 * (diff(log(nO)) - diff(log(nT)));        % quarterly growth differential, pp/q
[tau, ~] = hp_filter(d, 1600);                    % the TREND differential
dev = tau - mean(tau);
sd_dev = std(dev, 1);
sigma_nt = sd_dev * sqrt(1 - RHO_NT^2);           % pp/q -> /100 to fraction in writeback
rho_diag = ols_full(dev(1:end-1), dev(2:end));    % diagnostic only (unidentified, ~1)

% NDIS-era window (2018+) for scenario context
yk = keys(2:end);
ndis = yk >= (2018*4+1);
m_all  = 4 * mean(tau);                           % annualized mean differential, %/yr
m_ndis = 4 * mean(tau(ndis));

res = struct('rho_nt', RHO_NT, 'sigma_nt_pp', sigma_nt, 'sd_dev_pp', sd_dev, ...
             'mean_diff_yr', m_all, 'ndis_diff_yr', m_ndis, 'rho_diag', rho_diag.b(1), ...
             'N', numel(d));

L = {};
L{end+1} = 'NDIS/care-economy trend leg (T1.7 / G6, roadmap 2026-06-11)';
L{end+1} = 'nmk_trend = rho_nt*lag + eps_nt; data = HP-trend of (dln N_OPQ - dln N_total), pp/q';
L{end+1} = 'O+P+Q persons: Labour Account M19; total: ABS 6202 au_employment (extended_dataset)';
L{end+1} = '';
L{end+1} = sprintf('   mean trend differential  = %+.2f %%/yr (full sample, N=%d)', m_all, numel(d));
L{end+1} = sprintf('   NDIS-era (2018+) mean    = %+.2f %%/yr  [roadmap prior ~+1.2]', m_ndis);
L{end+1} = sprintf('   std(trend dev)           = %.4f pp/q   AR(1) diag rho=%.3f (unidentified, smooth)', ...
                   sd_dev, rho_diag.b(1));
L{end+1} = '';
L{end+1} = sprintf('=> rho_nt = %.2f CALIBRATED (leaf convention; AR of an HP-trend cannot identify it)', RHO_NT);
L{end+1} = sprintf('   sigma_nt = std*sqrt(1-rho^2) = %.4f pp/q -> %.6f fraction (/100) in shocks block', ...
                   sigma_nt, sigma_nt/100);
L{end+1} = 'Wiring: dln_y_star_nmk += nmk_trend; ln_N_nmk += (1-n_q_nmk)*nmk_trend (top-up so the';
L{end+1} = 'TOTAL trend->employment loading = 1 Leontief: n_q_nmk arrives via dln_Q_nmk already).';

write_results(outfile, L);
end
