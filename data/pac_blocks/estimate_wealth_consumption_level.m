function res = estimate_wealth_consumption_level()
%ESTIMATE_WEALTH_CONSUMPTION_LEVEL  Phase B1 (2026-06-14, WEALTH_CONSUMPTION_SCOPING.md).
%   The honest LEVEL-spec test of the wealth->consumption channel actually wired into
%   au_pac.mod (wealth_gap = rho_w-smoothed ph_gap level). The PRIOR rejected estimator
%   (estimate_housing_wealth_consumption.m: b_hw=-0.0313 t=-0.74) used the FIRST DIFFERENCE
%   Dph_gap(-1) -- a flow/growth term. A wealth effect is a LEVEL (stock) effect, so this
%   re-tests with the smoothed wealth-gap LEVEL (the model object), apples-to-apples vs the
%   prior spec, controlling for the same dln_c(-1) + dln_gdp:
%
%       dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + alpha_c_w*wealth_gap(-1)
%
%   wealth_gap_t = rho_w*wealth_gap_{t-1} + (1-rho_w)*ph_gap_t   (kappa_ph=1, kappa_nfa=0).
%   Percent-space throughout, so alpha_c_w maps 1:1 to the model fraction-space loading
%   (both sides x100 cancel; units doctrine). Positive + significant => ESTIMATE; else
%   calibrate to the RBA MPC-out-of-housing-wealth ~0.03 anchor (disclose).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
root = auspac_root();
rho_w = 0.90;   % must match au_pac.mod param

f = fullfile(root, 'data', 'abs_rba', 'abs_5206_vol.csv');
[yqC, Cv] = load_abs_csv_col(f, 87);    % Households FCE, SA  (Python 86)
[yqG, Gv] = load_abs_csv_col(f, 124);   % GDP, SA             (Python 123)
kC = ~isnan(Cv); kG = ~isnan(Gv);

[yq_ph, phv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
[yq_pi, piv] = load_macro_csv(fullfile(root, 'dataset.csv'), 'au_pi');

[keys, Cc, Gc, phc, pic] = align_quarters(yqC(kC), Cv(kC), yqG(kG), Gv(kG), yq_ph, phv, yq_pi, piv);

cpi = cumprod(1 + pic/100);
lnC = log(Cc); lnG = log(Gc);
[~, g] = hp_filter(log(phc ./ cpi), 1600);
ph_gap = 100 * g;                          % percent-class HP house-price gap (as in the prior estimator)

% smoothed wealth-gap LEVEL (the au_pac.mod wealth_gap object)
wg = zeros(size(ph_gap));
for t = 2:numel(ph_gap)
    wg(t) = rho_w*wg(t-1) + (1-rho_w)*ph_gap(t);
end

dlnC = 100 * diff(lnC);
dlnG = 100 * diff(lnG);

% dln_c_t = c + rho*dln_c(-1) + b_y*dln_gdp_t + alpha_c_w*wealth_gap(-1)
T = numel(dlnC);
y = dlnC(2:end);
X = [ones(T-1,1), dlnC(1:end-1), dlnG(2:end), wg(2:end-1)];   % wg lagged one (level at t-1)
R = ols_full(X, y);
acw = R.b(4);
sig = (abs(R.tstat(4)) > 1.6) && (acw > 0);

% also report the DIFF spec for direct comparison with the prior rejection
dphg = diff(ph_gap);
Xd = [ones(T-1,1), dlnC(1:end-1), dlnG(2:end), dphg(1:end-1)];
Rd = ols_full(Xd, y);

res = struct('alpha_c_w', acw, 't', R.tstat(4), 'N', R.n, 'sig', sig, ...
             'R2', R.R2, 'b_diff', Rd.b(4), 't_diff', Rd.tstat(4));

fprintf('\n=== Wealth(LEVEL)->consumption, Phase B1 (rho_w=%.2f smoother) ===\n', rho_w);
fprintf('dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + alpha_c_w*wealth_gap(-1)\n');
fprintf('sample n=%d (%s..%s)\n', numel(keys), key2str(keys(1)), key2str(keys(end)));
nm = {'const','rho(dln_c-1)','b_y(dln_gdp)','alpha_c_w(wealth_gap-1)'};
for j=1:4, fprintf('   %-24s = %+.4f (t=%+.2f)\n', nm{j}, R.b(j), R.tstat(j)); end
fprintf('   R2=%.3f DW=%.2f N=%d\n', R.R2, R.dw, R.n);
fprintf('=> alpha_c_w(LEVEL) = %+.4f (t=%+.2f); %s\n', acw, R.tstat(4), ternary(sig,'SIG','weak/insig'));
fprintf('   [prior DIFF spec, this sample]  Dph_gap(-1) = %+.4f (t=%+.2f)\n', Rd.b(4), Rd.tstat(4));
end

function s = key2str(yq); s = sprintf('(%d, %d)', floor((yq-1)/4), mod(yq-1,4)+1); end
function s = ternary(c,a,b); if c, s=a; else, s=b; end; end
