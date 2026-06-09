function res = estimate_inventories_ecm(outfile)
%ESTIMATE_INVENTORIES_ECM  MATLAB port of estimate_inventories_ecm.py (the Phase-1
%   template / Phase-0 validation vehicle). Reproduces results_inventories_ecm.txt:
%   rho_iv=+0.3278, psi_iv=+0.0228, std(eps_iv)=0.4830, N=205, sample n=206.
%
%   res = estimate_inventories_ecm()         % writes results_inventories_ecm.matport.txt
%   res = estimate_inventories_ecm(outfile)  % writes to a chosen path
%
%   iv_gap = HP-gap(changes-in-inventories / GDP), SA (ABS 5206 cols 118/123, i.e.
%   1-based MATLAB 119/124). All coefficients written back verbatim (no-calibration
%   rule). Exercises the full Phase-0 stack: load_abs_csv_col (Series-Type guard) +
%   hp_filter + ols_full (DW + ddof-k sd) + write_results.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_inventories_ecm.matport.txt');
end

f = fullfile(auspac_root(), 'data', 'abs_rba', 'abs_5206_vol.csv');
[~, CII] = load_abs_csv_col(f, 119);   % Python 118 -> 119 : 'Changes in inventories' SA
[~, GDP] = load_abs_csv_col(f, 124);   % Python 123 -> 124 : 'GROSS DOMESTIC PRODUCT' SA

m = ~isnan(CII) & ~isnan(GDP);
CII = CII(m); GDP = GDP(m);
nobs = numel(CII);                                  % committed "sample n" = 206

iv_y   = CII ./ GDP;                                % fraction of GDP
[~, g] = hp_filter(iv_y, 1600);      iv_gap = 100 * g;     % pp of GDP
[~, g] = hp_filter(log(GDP), 1600);  ygap   = 100 * g;     % output-gap proxy (pp)

% --- headline: iv_gap_t = c + rho_iv*iv_gap(-1) + psi_iv*ygap(-1) ---
y = iv_gap(2:end);
X = [ones(numel(y),1), iv_gap(1:end-1), ygap(1:end-1)];
R = ols_full(X, y);
c = R.b(1); rho_iv = R.b(2); psi_iv = R.b(3);

% --- AR(1)-only robustness ---
A = ols_full([ones(numel(y),1), iv_gap(1:end-1)], y);

res = struct('nobs', nobs, 'iv_y_mean', mean(iv_y), 'iv_gap_std', std(iv_gap, 1), ...
             'c', c, 'c_t', R.tstat(1), 'rho_iv', rho_iv, 'rho_iv_t', R.tstat(2), ...
             'psi_iv', psi_iv, 'psi_iv_t', R.tstat(3), 'R2', R.R2, 'dw', R.dw, ...
             'N', R.n, 'eps_iv', R.sd, 'ar1_rho', A.b(2), 'ar1_t', A.tstat(2), 'ar1_R2', A.R2);

L = {};
L{end+1} = 'Inventories / stockbuilding ECM (ECB-MC transfer B1, model form, fraction-of-GDP units)';
L{end+1} = 'iv_gap = HP-gap(changes-in-inventories / GDP), SA (ABS 5206 cols 118/123)';
L{end+1} = '';
L{end+1} = sprintf('sample n=%d  iv_y mean=%.4f  iv_gap std=%.5f', nobs, mean(iv_y), std(iv_gap, 1));
L{end+1} = '';
L{end+1} = '[iv_gap = c + rho_iv*iv_gap(-1) + psi_iv*ygap(-1)]';
L{end+1} = sprintf('   c=%+.6f (t=%+.2f)', c, R.tstat(1));
L{end+1} = sprintf('   rho_iv=%+.4f (t=%+.2f)', rho_iv, R.tstat(2));
L{end+1} = sprintf('   psi_iv=%+.4f (t=%+.2f)  [procyclical accelerator — weak/insignificant]', psi_iv, R.tstat(3));
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d  std(eps_iv)=%.4f (pp of GDP)', R.R2, R.dw, R.n, R.sd);
L{end+1} = '';
L{end+1} = sprintf('[AR(1) only]  rho_iv=%+.4f (t=%+.2f) R2=%.3f', A.b(2), A.tstat(2), A.R2);
L{end+1} = '';
L{end+1} = 'Write-back (verbatim): rho_iv, psi_iv, std(eps_iv). Wired REPORT-ONLY into yhat_E/sd_gap';
L{end+1} = '(au_pac.mod) => live IRFs bit-identical, n_exp=5. Promotion into yhat_dom (live) is gated.';

write_results(outfile, L);
end
