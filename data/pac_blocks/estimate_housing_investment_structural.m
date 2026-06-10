function res = estimate_housing_investment_structural(outfile)
%ESTIMATE_HOUSING_INVESTMENT_STRUCTURAL  MATLAB port of
%   estimate_housing_investment_structural.py (Tobin-Q + user-cost channels).
%   Reproduces results_housing_investment_structural.txt: b_ph_ih=+0.1152
%   (t=+1.03), a_y=-0.8127, a_uc=+0.2109, sigma_h=+0.260, N=113.
%
%   dln_ih = c + rho*dln_ih(-1) + a_y*ygap(-1) + a_ph*ph_gap(-1) + a_uc*rmort_gap(-1)
%   on the 1993Q2+ overlap of dwelling_data_quarterly.csv (I_dw_cvm_sa, keyed
%   by year/quarter COLUMNS), house_price_spliced.csv, au_mortgage_rate_q.csv
%   ('YYYYQn' dates) and dataset.csv — four different date formats, all joined
%   on the quarter key. rmort_gap = HP-gap(mortgage rate - 4*pi), annual pp,
%   NOT x100; ph_gap as in C1 but with cumprod-CPI rebuilt on THIS sample.
%   Signs are perverse but LIVE via b_ph_ih and the sigma_h ratio.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_housing_investment_structural.matport.txt');
end
root = auspac_root();

% residential investment (real, SA) — keyed by year/quarter columns
T0 = readtable(fullfile(root, 'data', 'dwelling_data_quarterly.csv'), 'VariableNamingRule', 'preserve');
yq_I = double(T0.('year'))*4 + double(T0.('quarter'));
Iv = double(T0.('I_dw_cvm_sa'));
kI = ~isnan(Iv);

[yq_ph, phv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
[yq_m, mv]   = load_macro_csv(fullfile(root, 'data', 'au_mortgage_rate_q.csv'), 'mortgage_rate_ann_pct');
dsf = fullfile(root, 'dataset.csv');
[yq_yg, ygv] = load_macro_csv(dsf, 'au_ygap');
[yq_pi, piv] = load_macro_csv(dsf, 'au_pi');

[keys, Ic, phn, mrt, yg, pi] = align_quarters( ...
    yq_I(kI), Iv(kI), yq_ph, phv, yq_m, mv, yq_yg, ygv, yq_pi, piv);

lnI = log(Ic);
cpi = cumprod(1 + pi/100);
[~, g] = hp_filter(log(phn ./ cpi), 1600);
ph_gap = 100 * g;                                  % real house-price gap (pp), as in C1
[~, rmort_gap] = hp_filter(mrt - 4*pi, 1600);      % real mortgage-rate gap (annual pp), HP-detrended
dlnI = 100 * diff(lnI);                            % residential investment growth (pp)

T = numel(dlnI);
y = dlnI(2:end);
X = [ones(T-1,1), dlnI(1:end-1), yg(2:T), ph_gap(2:T), rmort_gap(2:T)];
R = ols_full(X, y);
a_y = R.b(3); b_ph_ih = R.b(4); a_uc = R.b(5);
if abs(a_y) > 1e-6, sigma_h = -a_uc / a_y; else, sigma_h = NaN; end

res = struct('b_ph_ih', b_ph_ih, 'a_y', a_y, 'a_uc', a_uc, 'sigma_h', sigma_h, 'N', R.n);

names = {'const', 'rho(dln_ih-1)', 'a_y(ygap-1)', 'a_ph(ph_gap-1)', 'a_uc(rmort_gap-1)'};

L = {};
L{end+1} = 'Proper housing investment: Tobin-Q + user-cost channels (pp)';
L{end+1} = 'dln_ih = c + rho*dln_ih(-1) + a_y*ygap(-1) + a_ph*ph_gap(-1) + a_uc*rmort_gap(-1)';
L{end+1} = '';
L{end+1} = sprintf('overlap sample n=%d (%s..%s)', numel(keys), key2str(keys(1)), key2str(keys(end)));
for j = 1:numel(names)
    L{end+1} = sprintf('   %-18s = %+.4f (t=%+.2f)', names{j}, R.b(j), R.tstat(j)); %#ok<AGROW>
end
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d', R.R2, R.dw, R.n);
L{end+1} = sprintf('=> b_ph_ih (Tobin-Q, host) = %+.4f (t=%+.2f)', b_ph_ih, R.tstat(4));
L{end+1} = sprintf('   a_y = %+.4f (t=%+.2f), a_uc = %+.4f (t=%+.2f), sigma_h = -a_uc/a_y = %+.3f', ...
                   a_y, R.tstat(3), a_uc, R.tstat(5), sigma_h);

write_results(outfile, L);
end

function s = key2str(yq)
% Python tuple repr of a quarter key: (year, quarter)
s = sprintf('(%d, %d)', floor((yq-1)/4), mod(yq-1, 4) + 1);
end
