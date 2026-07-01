function res = estimate_mining_wage(outfile)
%ESTIMATE_MINING_WAGE  Roadmap T0.4 (G8, 2026-06-11): mining wage-premium satellite.
%   pi_w_m = rho_wm*pi_w_m(-1) + (1-rho_wm)*pi_w + theta_wm*(dln_ib_m - dln_k_m) + eps_wm
%   Mining WPI follows the aggregate wage with a premium loading on the NEMIN build-phase
%   pressure term (dln_ib_m - dln_k_m) — the same regressor as the employment accelerator
%   (the boom-era premium tracked CONSTRUCTION, not output). REPORTING satellite (PEER-A
%   treats industry wages as scalers on the economy-wide wage; no public/industry wage
%   Phillips exists in any reference model).
%
%   Estimated in YEAR-ENDED form (the WPI file is ORIGINAL, not SA; 4-quarter growth is
%   seasonality-robust): pi4_m = c + a1*pi4_m(-1) + a2*pi4_tot + a3*press4(-1), with
%   press4 = Dlog4(mining GFCF) - Dlog4(K_m PIM). Mapping to the quarterly satellite:
%   rho_wm = a1, follower loading = a2 (diagnostic: a1+a2 ~ 1), theta_wm = a3/4 (a
%   year-ended loading spread over 4 quarters; documented approximation — reporting leaf).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_wage.matport.txt');
end
root = auspac_root();

% WPI (original, index): INDUSTRY B = mining, TOT = all industries
% Migrated to get_series (single source of truth) -- wpi_mining_B (INDUSTRY=B),
% wpi_total_TOT (INDUSTRY=TOT) from abs_6345_wpi_by_industry_mining_total_original.csv.
% get_series returns (datetime, values) on the full consolidated grid; drop the NaN
% padding rows (the raw file has none) and re-key on year*4+quarter -> byte-identical.
addpath(fullfile(root, 'data'));                              % get_series
[db, vb] = get_series('wpi_mining_B');   kb = ~isnan(vb);
yq_b = to_yq(db(kb)); ib_ = double(vb(kb)); [yq_b, si] = sort(yq_b); ib_ = ib_(si);
[dt_, vt] = get_series('wpi_total_TOT'); kt = ~isnan(vt);
yq_t = to_yq(dt_(kt)); it_ = double(vt(kt)); [yq_t, si] = sort(yq_t); it_ = it_(si);

% mining capex pressure: Dlog4(GFCF) - Dlog4(K_m) from the PIM (delta_k_m = 0.0154)
[yq_i, miv] = load_macro_csv(fullfile(root, 'data', 'mining_investment_quarterly_cvm.csv'), 'mining_gfcf_cvm_q');
delta_m = 0.0154;
K = zeros(numel(miv),1); K(1) = miv(1)/delta_m;          % SS-seed; transient dies quickly
for t_ = 2:numel(miv), K(t_) = (1-delta_m)*K(t_-1) + miv(t_); end

d4 = @(x) 100*(log(x(5:end)) - log(x(1:end-4)));
[yq_bt, wB, wT] = align_quarters(yq_b, ib_, yq_t, it_);
p4m = d4(wB); p4t = d4(wT); yq4 = yq_bt(5:end);
[yq_ip, mi4, k4] = align_quarters(yq_i(5:end), d4(miv), yq_i(5:end), d4(K));
press4 = mi4 - k4;
[yqf, ym, yt, pr] = align_quarters(yq4, p4m, yq4, p4t, yq_ip, press4);

y = ym(2:end);
X = [ones(numel(y),1), ym(1:end-1), yt(2:end), pr(1:end-1)];
R = ols_full(X, y);
rho_wm = R.b(2); a2 = R.b(3); theta_wm = R.b(4)/4;

res = struct('rho_wm', rho_wm, 'follower', a2, 'theta_wm', theta_wm, 'N', R.n, 'R2', R.R2);

L = {};
L{end+1} = 'Mining wage-premium satellite (roadmap T0.4 / G8, 2026-06-11)';
L{end+1} = 'pi4_m = c + rho_wm*pi4_m(-1) + a2*pi4_tot + a3*press4(-1)   [year-ended, WPI original]';
L{end+1} = 'press4 = Dlog4(mining GFCF CVM) - Dlog4(K_m PIM, delta=0.0154) — the NEMIN pressure term';
L{end+1} = '';
L{end+1} = sprintf('   const            = %+.4f (t=%+.2f)', R.b(1), R.tstat(1));
L{end+1} = sprintf('   pi4_m(-1) rho_wm = %+.4f (t=%+.2f)', R.b(2), R.tstat(2));
L{end+1} = sprintf('   pi4_tot   a2     = %+.4f (t=%+.2f)', R.b(3), R.tstat(3));
L{end+1} = sprintf('   press4(-1) a3    = %+.4f (t=%+.2f)', R.b(4), R.tstat(4));
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d   rho+a2=%.3f (follower convexity diagnostic)', R.R2, R.dw, R.n, R.b(2)+R.b(3));
L{end+1} = sprintf('   std(eps) = %.4f', R.sd);
L{end+1} = '';
L{end+1} = sprintf('=> rho_wm=%.4f  theta_wm=a3/4=%.4f  (quarterly satellite mapping; reporting leaf)', rho_wm, theta_wm);
L{end+1} = '   Written back verbatim (incl. insignificant values, per policy). The satellite makes the';
L{end+1} = '   two-speed wage premium VISIBLE; the aggregate pi_w Phillips is untouched (no recomposition';
L{end+1} = '   — that would double-count; PEER-A precedent: industry wages are scalers on the aggregate).';

write_results(outfile, L);
end
