function res = estimate_mortgage_anchor(outfile)
%ESTIMATE_MORTGAGE_ANCHOR  Roadmap T0.3 (G3, 2026-06-11): re-anchor the mortgage-rate
%   law i_lh = rho_lh*i_lh(-1) + (1-rho_lh)*(omega_lh*i_au + (1-omega_lh)*i_10y + spread_lh).
%   The old law anchored i_lh to the 10-YEAR rate only (omega=0), but Australian mortgage
%   rates are predominantly VARIABLE and reprice off the CASH rate within ~1 quarter —
%   the first step of restoring the household cash-flow channel (PEER-B carries a direct
%   cash-vs-10y spread term in housing investment for exactly this reason).
%
%   Unconstrained OLS  i_lh = a0 + a1*i_lh(-1) + a2*cash + a3*i10, then map to the model
%   form: rho_lh = a1, omega_lh = a2/(a2+a3) (the model constrains a2+a3 = 1-a1; the
%   unconstrained sum is reported as a diagnostic), spread_lh = mean residual blend gap.
%   All rates in %/q (mortgage and i10 are annual% -> /4; au_irate is already %/q).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mortgage_anchor.matport.txt');
end
root = auspac_root();

[yq_m, mort] = load_macro_csv(fullfile(root, 'data', 'au_mortgage_rate_q.csv'), 'mortgage_rate_ann_pct');
[yq_c, cash] = load_macro_csv(fullfile(root, 'dataset.csv'), 'au_irate');
[yq_t, i10]  = load_macro_csv(fullfile(root, 'data', 'extended_dataset.csv'), 'au_i10');

[~, mlh, csh, ten] = align_quarters(yq_m, mort/4, yq_c, cash, yq_t, i10/4);   % all %/q
n = numel(mlh);

y = mlh(2:end);
X = [ones(n-1,1), mlh(1:end-1), csh(2:end), ten(2:end)];
R = ols_full(X, y);
rho_lh   = R.b(2);
omega_lh = R.b(3) / (R.b(3) + R.b(4));
sum_con  = R.b(3) + R.b(4) + R.b(2);          % should be ~1 if the ECM constraint holds
blend    = omega_lh*csh + (1-omega_lh)*ten;
spread_lh = mean(mlh - blend);

res = struct('rho_lh', rho_lh, 'omega_lh', omega_lh, 'spread_lh', spread_lh, ...
             'N', R.n, 'R2', R.R2, 'sum_constraint', sum_con);

L = {};
L{end+1} = 'Mortgage-rate anchor re-estimation (roadmap T0.3 / G3, 2026-06-11)';
L{end+1} = 'i_lh = rho_lh*i_lh(-1) + (1-rho_lh)*(omega_lh*i_au + (1-omega_lh)*i_10y + spread_lh)';
L{end+1} = 'data: au_mortgage_rate_q.csv /4, dataset.csv au_irate, extended_dataset au_i10 /4 (all %/q)';
L{end+1} = '';
L{end+1} = sprintf('   const            = %+.4f (t=%+.2f)', R.b(1), R.tstat(1));
L{end+1} = sprintf('   i_lh(-1)  rho_lh = %+.4f (t=%+.2f)', R.b(2), R.tstat(2));
L{end+1} = sprintf('   cash      a2     = %+.4f (t=%+.2f)', R.b(3), R.tstat(3));
L{end+1} = sprintf('   i_10y     a3     = %+.4f (t=%+.2f)', R.b(4), R.tstat(4));
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d   a1+a2+a3=%.3f (model constraint = 1)', R.R2, R.dw, R.n, sum_con);
L{end+1} = sprintf('   std(eps) = %.4f', R.sd);
L{end+1} = '';
L{end+1} = sprintf('=> rho_lh=%.4f  omega_lh=%.4f  spread_lh=%.4f %%/q', rho_lh, omega_lh, spread_lh);
L{end+1} = '   omega_lh = a2/(a2+a3): the CASH-rate share of the mortgage anchor. The old law had';
L{end+1} = '   omega=0 (10y-anchored, rho=0.913 calibrated vintage); variable-rate AU mortgages imply';
L{end+1} = '   omega >> 0. Written back: rho_lh, omega_lh, spread_lh (au_pac.mod i_lh + SS).';

write_results(outfile, L);
end
