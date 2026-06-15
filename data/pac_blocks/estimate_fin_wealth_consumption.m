function res = estimate_fin_wealth_consumption(outfile)
%ESTIMATE_FIN_WEALTH_CONSUMPTION  Household FINANCIAL-wealth -> consumption MPC (the new leg the SFC data enables).
%   The model's wealth_gap (au_pac.mod :3680) carries HOUSING (kappa_ph*ph_gap, live) + NFA (kappa_nfa*nfa_gdp,
%   OFF) but NO financial-wealth term. Household financial wealth (deposits/shares/super) is a distinct,
%   well-documented consumption driver (RBA: MPC out of financial wealth ~0.03-0.06, > housing). This estimates
%   the financial-wealth MPC on AU data, mirroring estimate_wealth_consumption_level.m (LEVEL/stock spec -- a wealth
%   effect is a level effect), CONTROLLING for the housing-wealth gap so the financial leg is identified separately:
%       dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + alpha_c_w*hous_gap(-1) + alpha_c_fw*fin_gap(-1)
%   fin_gap = HP(1600) gap of REAL household financial assets (ABS 5232 T35 'Financial assets', $bn, deflated by CPI).
%   Data: ABS 5232 Table 35 (Household Balance Sheet) financial assets; 5206 C & GDP; house_price_spliced; au_pi.
%   NOT the NFA leg (kappa_nfa) -- financial wealth is domestic and mean-reverting as a ratio, so it avoids the
%   nfa_gdp gap-reversion BK problem. Positive+significant => ESTIMATE a new kappa_fw leg; else calibrate to the RBA
%   financial-wealth-MPC anchor (disclose).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_fin_wealth_consumption.matport.txt');
end
root = auspac_root();
rho_w = 0.90;   % match au_pac.mod wealth_gap smoothing

% consumption, GDP (SA) from the 5206 CSV (same cols as estimate_wealth_consumption_level.m)
f = fullfile(root, 'data', 'abs_rba', 'abs_5206_vol.csv');
[yqC, Cv] = load_abs_csv_col(f, 87);    % Households FCE, SA
[yqG, Gv] = load_abs_csv_col(f, 124);   % GDP, SA
kC = ~isnan(Cv); kG = ~isnan(Gv);

% house price (housing-wealth control) + CPI
[yq_ph, phv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
[yq_pi, piv] = load_macro_csv(fullfile(root, 'dataset.csv'), 'au_pi');

% household FINANCIAL ASSETS, ABS 5232 Table 35 ($ Billions, Original, the c18 total — exclude sub-components/liabs)
fw_file = fullfile(root, 'data', 'abs_rba', 'abs_5232_household_balance_sheet.xlsx');
mustNot = {'Percentage','Trend','Contributions','Index Points','Revision', ...
           'Currency','Securities','Loans','Shares','Insurance','Superannuation','receivable', ...
           'Liabilities','Non-financial','NET WORTH','assets -'};
[yq_fw, FWv] = load_abs_series(fw_file, 'Data1', {'Financial assets'}, mustNot, {'$ Billions'});

[keys, Cc, Gc, phc, pic, FWc] = align_quarters(yqC(kC), Cv(kC), yqG(kG), Gv(kG), yq_ph, phv, yq_pi, piv, yq_fw, FWv);

cpi = cumprod(1 + pic/100);
lnC = log(Cc); lnG = log(Gc);
[~, gph] = hp_filter(log(phc ./ cpi), 1600);   ph_gap = 100 * gph;      % real house-price gap (%)
[~, gfw] = hp_filter(log(FWc ./ cpi), 1600);   fw_gap = 100 * gfw;      % real financial-wealth gap (%)

% smoothed wealth-gap LEVELs (the au_pac.mod wealth_gap form), housing + financial
hwg = zeros(size(ph_gap)); fwg = zeros(size(fw_gap));
for t = 2:numel(ph_gap)
    hwg(t) = rho_w*hwg(t-1) + (1-rho_w)*ph_gap(t);
    fwg(t) = rho_w*fwg(t-1) + (1-rho_w)*fw_gap(t);
end

dln_c   = 100*diff(lnC);
dln_gdp = 100*diff(lnG);
T = numel(dln_c);
% dln_c_t = c + rho*dln_c_{t-1} + b_y*dln_gdp_t + alpha_c_w*hwg_{t-1} + alpha_c_fw*fwg_{t-1}   (t = 2..T)
y  = dln_c(2:end);
X  = [ones(T-1,1), dln_c(1:end-1), dln_gdp(2:end), hwg(2:T), fwg(2:T)];   % hwg/fwg indexed at t-1 (level lag)
R  = ols_full(X, y);
alpha_c_w  = R.b(4);   alpha_c_fw = R.b(5);

% also the financial-wealth-only spec (drop housing) for robustness
Ro = ols_full([ones(T-1,1), dln_c(1:end-1), dln_gdp(2:end), fwg(2:T)], y);

res = struct('alpha_c_fw', alpha_c_fw, 't_fw', R.tstat(5), 'alpha_c_w', alpha_c_w, 't_w', R.tstat(4), ...
             'alpha_c_fw_only', Ro.b(4), 't_fw_only', Ro.tstat(4), 'R2', R.R2, 'n', R.n, ...
             'fw2gdp_start', 100*FWc(1)/(4*Gc(1)), 'fw2gdp_end', 100*FWc(end)/(4*Gc(end)));

L = {};
L{end+1} = 'Household FINANCIAL-wealth -> consumption MPC (new SFC-data leg; ABS 5232 Table 35)';
L{end+1} = 'LEVEL/stock spec (mirror estimate_wealth_consumption_level.m), controlling for the housing-wealth gap';
L{end+1} = 'dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + alpha_c_w*hous_gap(-1) + alpha_c_fw*fin_gap(-1)';
L{end+1} = '';
L{end+1} = sprintf('   alpha_c_fw = %+.4f   (financial-wealth MPC, joint w/ housing; t=%.1f)', alpha_c_fw, R.tstat(5));
L{end+1} = sprintf('   alpha_c_w  = %+.4f   (housing-wealth MPC, joint; t=%.1f) [model live value 0.03]', alpha_c_w, R.tstat(4));
L{end+1} = sprintf('   alpha_c_fw (financial-only, no housing control) = %+.4f (t=%.1f)', Ro.b(4), Ro.tstat(4));
L{end+1} = sprintf('   R2=%.3f  n=%d', R.R2, R.n);
L{end+1} = sprintf('   household financial-assets/GDP: %.0f%% (start) -> %.0f%% (end)', res.fw2gdp_start, res.fw2gdp_end);
L{end+1} = '';
L{end+1} = 'Wiring: add kappa_fw*fin_wealth_gap to wealth_gap (au_pac.mod :3680), a NEW leg alongside kappa_ph (housing,';
L{end+1} = 'live) and kappa_nfa (external, OFF). Financial wealth is domestic/mean-reverting => no nfa_gdp BK problem.';
L{end+1} = 'If alpha_c_fw insignificant, calibrate to the RBA financial-wealth-MPC anchor (~0.03-0.06) + disclose.';

write_results(outfile, L);
end
