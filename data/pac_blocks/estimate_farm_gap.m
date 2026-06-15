function res = estimate_farm_gap(outfile)
%ESTIMATE_FARM_GAP  Agriculture (farm) sector params, PEER-A approach (GAG = GAGU + GRAIN).
%   PEER-A decomposes farm output into UNDERLYING supply (GAGU, a smooth ECM-to-potential trend) plus
%   the RAINFALL component (GRAIN = a distributed lag of rainfall x output, the weather volatility).
%   AUSPAC mirror: ln_Q_ag = ln_QN_ag (underlying potential, GAGU) + yhat_ag_gap (the GRAIN/weather gap).
%   No rainfall series in the repo, so the weather gap is the PEER-A GRAIN in REDUCED FORM: an AR(1)
%   driven by the weather innovation eps_ag, calibrated to the observed farm-VA gap (BOM rainfall = drop-in later).
%   Computes: w_qn_ag (ag VA share), rho_ag (gap persistence), sigma_ag (weather-innovation std), and the
%   farm-vs-total volatility ratio (the acyclicality the RBA strips out for non-farm measures).
%   Data: ABS 5206 industry GVA CVM SA, "Agriculture, forestry and fishing (A)" vs total GVA, 1990Q1+.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_farm_gap.matport.txt');
end
gva = fullfile(auspac_root(), 'data', 'abs_rba', 'abs_5206_industry_gva.xlsx');
[ya, va] = load_abs_series(gva, 'Data1', {'Agriculture, forestry and fishing (A)', 'Seasonally Adjusted'}, ...
    {'Agriculture ;', 'Forestry', 'Percentage', 'Current prices'});
[yt, vt] = load_abs_series(gva, 'Data1', {'Gross value added at basic prices', 'Seasonally Adjusted'}, ...
    {'Percentage', 'Current prices'});
[g, a, t] = align_quarters(ya, va, yt, vt);
keep = g >= 1990*4 + 1;
ag = a(keep); tot = t(keep);

w_qn_ag = mean(ag(end-39:end) ./ tot(end-39:end));     % 10-yr avg VA share (chain-volume)
[~, gg] = hp_filter(log(ag), 1600);  g_ag = 100 * gg;   % farm-VA gap (the GRAIN/weather component), %
R = ols_full(g_ag(1:end-1), g_ag(2:end));               % AR(1): g_ag = rho_ag*lag + eps
rho_ag = R.b(1);
sigma_ag = std(R.e, 1) / 100;                           % weather-innovation std -> FRACTION (shocks block)
vol_ratio = std(diff(log(ag)), 1) / std(diff(log(tot)), 1);   % farm vs total QoQ-growth volatility

res = struct('w_qn_ag', w_qn_ag, 'rho_ag', rho_ag, 'sigma_ag', sigma_ag, ...
             'sigma_ag_pp', std(R.e,1), 'vol_ratio', vol_ratio, 'R2', R.R2, 'N', R.n);

L = {};
L{end+1} = 'Agriculture (farm) sector params -- PEER-A approach (GAG = GAGU underlying + GRAIN rainfall)';
L{end+1} = 'AUSPAC: ln_Q_ag = ln_QN_ag (potential, GAGU) + yhat_ag_gap (GRAIN/weather, AR driven by eps_ag)';
L{end+1} = 'data: ABS 5206 CVM SA Agriculture+forestry+fishing vs total GVA, HP(1600) gap, 1990Q1+';
L{end+1} = '';
L{end+1} = sprintf('   w_qn_ag   = %.4f   (10yr-avg chain-volume VA share; carve from w_qn_nm in Phase 2)', w_qn_ag);
L{end+1} = sprintf('   rho_ag    = %.4f   (farm-gap AR(1) persistence, t=%.1f) [the GRAIN distributed-lag effect]', rho_ag, R.tstat(1));
L{end+1} = sprintf('   sigma_ag  = %.5f  (= %.3f pp /100; weather-innovation std for the shocks block)', sigma_ag, std(R.e,1));
L{end+1} = sprintf('   farm-VA volatility = %.1fx total GVA  (the acyclical weather signal the RBA carves to non-farm)', vol_ratio);
L{end+1} = sprintf('   R2=%.3f  n=%d', R.R2, R.n);
L{end+1} = '';
L{end+1} = 'Wiring (Phase 1 report-only): yhat_ag_gap=rho_ag*lag+eps_ag (acyclical, weather; NO monetary/demand --';
L{end+1} = 'farm is supply/weather-driven, the PEER-A GRAIN). ln_N_ag = Leontief leaf. Non-farm measures in Phase 3.';

write_results(outfile, L);
end
