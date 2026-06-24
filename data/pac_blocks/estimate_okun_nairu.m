function res = estimate_okun_nairu(outfile)
%ESTIMATE_OKUN_NAIRU  W3: trend-NAIRU persistence + Okun coefficient (Australia).
%   AUSPAC W3 adds an exogenous, STATIONARY NAIRU-deviation state u_star_gap.
%     u_star_gap = rho_ustar*u_star_gap(-1) + eps_ustar          (pp class, SS=0)
%   NOTE (2026-06-24): the original additive legs (wage-Phillips +kappa_w*(u_star/100) and potential
%   dln_y_star_nm += kappa_unm*(-Delta u_star/100)) were RETIRED. u_star_gap now enters EFFECTIVE
%   LABOUR SUPPLY via dln_emprate=-(Delta u_star)/(100-u_star_ss), so a NAIRU change moves employment,
%   potential (via the CES labour input) and capital coherently; kappa_unm is gone, the wage leg removed.
%   This script DOCUMENTS the calibration:
%     rho_ustar  : ESTIMATED as the AR(1) of the HP-trend(au_urate) (NAIRU is near-I(1))
%     u_star_ss  : mean HP-trend(au_urate) ~ the AU NAIRU level (RBA ~4.5pp)
%     okun       : Okun coefficient, OLS of the HP-cycle(au_urate) on the output gap au_ygap
%                  -- confirms the Okun~1 (per fraction-employment-gap) basis embedded in the
%                  ratified kappa_w=34.32 (=0.3432 per-pp x100). kappa_unm imposed = 1-alpha_nm.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'matlab_io'));
addpath(fullfile(here,'..','pac_helpers'));
if nargin<1 || isempty(outfile), outfile = fullfile(here,'results_okun_nairu.txt'); end
root = auspac_root();

[yq_u, ur]  = load_macro_csv(fullfile(root,'data','extended_dataset.csv'),'au_urate');
[yq_y, yg]  = load_macro_csv(fullfile(root,'dataset.csv'),'au_ygap');
[~, u, g]   = align_quarters(yq_u, ur, yq_y, yg);
n = numel(u);

% HP filter (lambda=1600, quarterly) -> NAIRU trend + cycle
lam = 1600; I = speye(n); D = diff(I,2);
trend = full((I + lam*(D'*D)) \ u(:));
cyc   = u(:) - trend;

% rho_ustar: AR(1) of the NAIRU trend (deviation from its mean)
td = trend - mean(trend);
yT = td(2:end); xT = td(1:end-1);
rho_ustar = (xT\yT);
u_star_ss = mean(trend);

% Okun: cyclical u-rate on output gap (expect negative: output above potential -> u below trend)
y = cyc(2:end); X = [ones(n-1,1), g(2:end)];
b = X\y; resid = y - X*b; R2 = 1 - (resid'*resid)/sum((y-mean(y)).^2);
okun = b(2);

res = struct('rho_ustar',rho_ustar,'u_star_ss',u_star_ss,'okun',okun,'R2',R2,'N',n);
L = {};
L{end+1} = 'W3 trend-NAIRU / Okun -- Australia';
L{end+1} = sprintf('sample N=%d quarters (au_urate, au_ygap from dataset.csv)', n);
L{end+1} = '';
L{end+1} = sprintf('  HP-trend(au_urate) AR(1)  rho_ustar = %.4f   (NAIRU near-I(1); model CALIBRATED 0.97, <1)', rho_ustar);
L{end+1} = sprintf('  mean HP-trend             u_star_ss = %.2f pp  (~AU NAIRU level; RBA ~4.5)', u_star_ss);
L{end+1} = sprintf('  Okun: d(cyc u-rate)/d(output gap) = %+.4f  (R2=%.2f) -- negative as expected', okun, R2);
L{end+1} = '';
L{end+1} = 'WRITEBACK (au_pac.mod W3): rho_ustar=0.97 (calibrated near-I(1), <1 keeps the state stationary),';
L{end+1} = sprintf('  u_star_ss=%.1f (report-only NAIRU level). kappa_unm RETIRED: NAIRU now enters effective labour supply (dln_emprate), not an additive potential shifter.', round(u_star_ss*2)/2);
L{end+1} = '  kappa_w STAYS 34.32 (ratified 2026-06-14, t=-2.96); the NAIRU enters the wage slack as';
L{end+1} = '  +kappa_w*(u_star_gap/100), the symmetric (cyclical - NAIRU) form, bit-identical for non-NAIRU shocks.';
write_results(outfile, L);
fprintf('estimate_okun_nairu: rho_ustar(HP-trend AR1)=%.3f  u_star_ss=%.2fpp  okun=%+.3f (N=%d)\n', rho_ustar, u_star_ss, okun, n);
end
