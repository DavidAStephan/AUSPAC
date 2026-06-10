function res = estimate_housing_wealth_consumption(outfile)
%ESTIMATE_HOUSING_WEALTH_CONSUMPTION  MATLAB port of
%   estimate_housing_wealth_consumption.py (ECB-MC transfer B3 — REJECTED
%   channel, 0 live coeffs). Reproduces results_housing_wealth_consumption.txt:
%   b_hw=-0.0313 (t=-0.74) weak/insig, N=112, frozen sample n=115.
%
%   dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + b_hw*Dph_gap(-1), pp, on the
%   abs_5206_vol.csv SA columns (Python 86/123 -> MATLAB 87/124 — the 0-vs-1
%   off-by-one would otherwise grab Govt-FCE / statistical discrepancy) joined
%   with house_price_spliced.csv + dataset.csv au_pi (cumprod CPI; HP on the
%   full joined window, no interpolation).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_housing_wealth_consumption.matport.txt');
end
root = auspac_root();

f = fullfile(root, 'data', 'abs_rba', 'abs_5206_vol.csv');
[yqC, Cv] = load_abs_csv_col(f, 87);    % Python 86 : Households FCE, SA
[yqG, Gv] = load_abs_csv_col(f, 124);   % Python 123: GDP, SA
kC = ~isnan(Cv); kG = ~isnan(Gv);

[yq_ph, phv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
[yq_pi, piv] = load_macro_csv(fullfile(root, 'dataset.csv'), 'au_pi');

[keys, Cc, Gc, phc, pic] = align_quarters(yqC(kC), Cv(kC), yqG(kG), Gv(kG), yq_ph, phv, yq_pi, piv);

% CPI index over the (contiguous) joined window
cpi = cumprod(1 + pic/100);
lnC = log(Cc); lnG = log(Gc);
[~, g] = hp_filter(log(phc ./ cpi), 1600);
ph_gap = 100 * g;

dlnC = 100 * diff(lnC);
dlnG = 100 * diff(lnG);
dphg = diff(ph_gap);                       % Dph_gap

% dln_c_t = c + rho*dln_c(-1) + b_y*dln_gdp_t + b_hw*Dph_gap(-1)
T = numel(dlnC);
y = dlnC(3:end);
X = [ones(T-2,1), dlnC(2:end-1), dlnG(3:end), dphg(2:end-1)];
R = ols_full(X, y);
b_hw = R.b(4);
sig = abs(R.tstat(4)) > 1.6 && b_hw > 0;

res = struct('b_hw', b_hw, 't_hw', R.tstat(4), 'N', R.n, 'sig', sig);

names = {'const', 'rho(dln_c-1)', 'b_y(dln_gdp)', 'b_hw(Dph_gap-1)'};

L = {};
L{end+1} = 'Housing-wealth -> consumption MPC (ECB-MC B3, pp)';
L{end+1} = 'dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + b_hw*Dph_gap(-1)';
L{end+1} = '';
L{end+1} = sprintf('sample n=%d (%s..%s)', numel(keys), key2str(keys(1)), key2str(keys(end)));
for j = 1:numel(names)
    L{end+1} = sprintf('   %-18s = %+.4f (t=%+.2f)', names{j}, R.b(j), R.tstat(j)); %#ok<AGROW>
end
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d', R.R2, R.dw, R.n);
if sig
    L{end+1} = sprintf('=> b_hw = %.4f (t=%+.2f); SIG', b_hw, R.tstat(4));
else
    L{end+1} = sprintf('=> b_hw = %.4f (t=%+.2f); weak/insig (verbatim; ship OFF if BK moves)', b_hw, R.tstat(4));
end
L{end+1} = 'Wired host-only: + b_hw*(ph_gap(-1)-ph_gap(-2)) in ln_c_level (no c_hat belief change -> no h_pac regen).';

write_results(outfile, L);
end

function s = key2str(yq)
s = sprintf('(%d, %d)', floor((yq-1)/4), mod(yq-1, 4) + 1);
end
