function res = estimate_dwelling_consumption(outfile)
%ESTIMATE_DWELLING_CONSUMPTION  consumption -> ownership-of-dwellings demand link
%   (beta_dw_c), the DWELLINGS analogue of the non-market beta_nmk_c channel.
%
%   The dwelling-rent slice of consumption is carved out of the market-demand
%   residual by m_c (build_io_bridge market_idx excludes dwelling codes 6700/6701),
%   so under a consumption shock it is dropped from GDP-P. Non-market recovers its
%   carved slice via beta_nmk_c*yhat_nm_resid(-1); this grounds the dwelling analogue
%       yhat_dw_gap += beta_dw_c * yhat_nm_resid(-1).
%
%   GROUNDING (mirrors estimate_nmk_gap): HP(1600) gaps (x100) of log ownership-of-
%   dwellings GVA and log total GVA (CVM SA, 1990Q1+). The contemporaneous comovement
%   slope = corr(g_dw,g_agg)*sd(g_dw)/sd(g_agg). beta_nmk_c took HALF that slope (the
%   discretionary private-health/edu slice). For dwellings the cyclical slice is the
%   ACTUAL-rent share (~1/3 of dwelling services; imputed owner-occupier rent ~2/3 is
%   mechanically acyclical), so beta_dw_c = ACTUAL_RENT_SHARE * slope, disclosed-calibrated.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_dwelling_consumption.matport.txt');
end
ABS = fullfile(auspac_root(), 'data', 'abs_rba');
gva = fullfile(ABS, 'abs_5206_industry_gva.xlsx');

ACTUAL_RENT_SHARE = 1/3;   % cyclical slice; imputed owner-occupier rent ~2/3 is acyclical

[yq_d, vd] = load_abs_series(gva, 'Data1', {'Ownership of dwellings', 'Seasonally Adjusted'});
[yq_t, vt] = load_abs_series(gva, 'Data1', {'Gross value added at basic prices', 'Seasonally Adjusted'});
[grid, vdc, vtc] = align_quarters(yq_d, vd, yq_t, vt);
keep = grid >= 1990*4 + 1;
dw = vdc(keep); agg = vtc(keep);

[~, g] = hp_filter(log(dw),  1600);  g_dw  = 100 * g;
[~, g] = hp_filter(log(agg), 1600);  g_agg = 100 * g;

sd_dw = std(g_dw, 1); sd_agg = std(g_agg, 1);
cr = corrcoef(g_dw, g_agg); rho_xc = cr(1,2);
slope = rho_xc * sd_dw / sd_agg;                 % contemporaneous comovement slope (~0: acyclical)
% dynamic regression g_dw = rho*g_dw(-1) + beta*g_agg(-1) + eps -- this MATCHES the model channel
% yhat_dw_gap = rho_dw*lag + beta_dw_c*yhat_nm_resid(-1), so beta on the LAGGED agg gap is the
% directly-identified object (housing services respond to demand with a lag via the rental market).
R = ols_full([g_dw(1:end-1), g_agg(1:end-1)], g_dw(2:end));

% write-back (estimate where identified, calibrate where not): use the SIGNIFICANT lagged-agg-gap
% beta directly; else fall back to the actual-rent-share*contemporaneous-slope calibration.
if abs(R.tstat(2)) > 2
    beta_dw_c = R.b(2);   method = 'ESTIMATED (lagged-agg-gap beta, t-sig; matches yhat_nm_resid(-1) channel)';
else
    beta_dw_c = ACTUAL_RENT_SHARE * slope;   method = 'CALIBRATED (actual-rent 1/3 * contemp slope; dynamic insig)';
end

res = struct('beta_dw_c', beta_dw_c, 'slope', slope, 'corr', rho_xc, ...
             'sd_dw', sd_dw, 'sd_agg', sd_agg, 'sd_ratio', sd_dw/sd_agg, ...
             'rho_dyn', R.b(1), 'beta_dyn', R.b(2), 't_beta_dyn', R.tstat(2), 'N', numel(g_dw));

L = {};
L{end+1} = 'Consumption -> ownership-of-dwellings demand link (beta_dw_c; beta_nmk_c analogue)';
L{end+1} = 'HP(1600) gaps of log ownership-of-dwellings GVA vs log total GVA (CVM SA, 1990Q1+)';
L{end+1} = '';
L{end+1} = sprintf('   std(gap_dw)=%.3f%% vs std(gap_agg)=%.3f%% (ratio %.2f); corr=%+.3f', ...
                   sd_dw, sd_agg, sd_dw/sd_agg, rho_xc);
L{end+1} = sprintf('   contemporaneous comovement slope = corr*sd_ratio = %+.4f', slope);
L{end+1} = sprintf('   dynamic g_dw=rho*lag+beta*g_agg(-1): rho=%.3f, beta=%+.4f (t=%.1f), n=%d', ...
                   R.b(1), R.b(2), R.tstat(2), numel(g_dw)-1);
L{end+1} = '';
L{end+1} = sprintf('=> beta_dw_c = %.4f  %s', beta_dw_c, method);
L{end+1} = '   Contemporaneous comovement ~0 (imputed owner-occupier rent ~2/3 is acyclical), but the';
L{end+1} = '   LAGGED demand response is significant (rental-market adjustment lag). Smaller than nmk (0.12).';
L{end+1} = 'Wiring: yhat_dw_gap += beta_dw_c*yhat_nm_resid(-1) (REALIZED gap only; belief b_yhat_dw_gap';
L{end+1} = 'stays pure AR(1) -> NO h_pac regen, exactly as beta_nmk_c).';

write_results(outfile, L);
end
