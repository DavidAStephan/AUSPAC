function res = estimate_inventories_stock_ec(outfile)
%ESTIMATE_INVENTORIES_STOCK_EC  Estimate the inventory STOCK-EC (ECB DE_SIVR form) the
%   live model uses (au_pac.mod 'iv_stock'): the STOCK-gap reversion speed lambda_iv, the
%   output-gap accelerator psi_iv, and the innovation std eps_iv. Replaces the calibrated
%   placeholder lambda_iv=0.20 (au_pac.mod:1419) flagged for ABS-5206 estimation.
%
%   Model law:  iv_stock_t = (1-lambda_iv)*iv_stock(-1) + psi_iv*yhat_au(-1) + eps_iv
%               iv_gap_t   = iv_stock_t - iv_stock(-1)            (the flow into ln_Q)
%
%   The inventory STOCK is the cumulative sum of real changes-in-inventories (ABS 5206
%   chain-volume SA) — this is EXACTLY the model identity iv_gap = iv_stock - iv_stock(-1),
%   so the proxy is the model's own integral of the flow it already uses. HP-detrending
%   (lambda=1600) removes the arbitrary initial stock, the chain-linking level drift and
%   the secular inventory/GDP decline, leaving the cyclical STOCK/GDP gap (pp). Estimated:
%       iv_stock_gap_t = c + phi*iv_stock_gap(-1) + psi_iv*ygap(-1) + eps   ;  lambda_iv = 1-phi
%
%   All three coefficients written back verbatim (no-calibration rule). units: pp for the
%   regression; the model is fraction-class so eps_iv -> std/100 (lambda_iv, psi_iv are
%   scale-free). Mirrors estimate_inventories_ecm.m (the legacy FLOW-AR, now superseded).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_inventories_stock_ec.txt');
end

f = fullfile(auspac_root(), 'data', 'abs_rba', 'abs_5206_vol.csv');
[~, CII] = load_abs_csv_col(f, 119);   % 'Changes in inventories' SA (chain volume) — same col as legacy
[~, GDP] = load_abs_csv_col(f, 124);   % 'GROSS DOMESTIC PRODUCT' SA

m = ~isnan(CII) & ~isnan(GDP);
CII = CII(m); GDP = GDP(m);
nobs = numel(CII);

% --- STOCK proxy = cumulative real changes (model identity iv_stock = sum of flows iv_gap) ---
SIVR  = cumsum(CII);                                       % real inventory stock level proxy
iv_y  = SIVR ./ GDP;                                       % stock / GDP ratio
[~, g]  = hp_filter(iv_y, 1600);      iv_stock = 100 * g;  % cyclical STOCK/GDP gap (pp)
[~, g2] = hp_filter(log(GDP), 1600);  ygap     = 100 * g2; % output-gap proxy (pp), as legacy

% --- stock-EC:  iv_stock_t = c + phi*iv_stock(-1) + psi_iv*ygap(-1) ;  lambda_iv = 1 - phi ---
y = iv_stock(2:end);
X = [ones(numel(y),1), iv_stock(1:end-1), ygap(1:end-1)];
R = ols_full(X, y);
c = R.b(1); phi = R.b(2); psi_iv = R.b(3);
lambda_iv = 1 - phi;
halflife  = log(0.5) / log(phi);

% --- AR(1)-only robustness (lambda_iv without the accelerator) ---
A = ols_full([ones(numel(y),1), iv_stock(1:end-1)], y);
lambda_iv_ar = 1 - A.b(2);

res = struct('nobs', nobs, 'iv_stock_std', std(iv_stock,1), ...
             'c', c, 'c_t', R.tstat(1), 'phi', phi, 'phi_t', R.tstat(2), ...
             'lambda_iv', lambda_iv, 'halflife', halflife, ...
             'psi_iv', psi_iv, 'psi_iv_t', R.tstat(3), 'R2', R.R2, 'dw', R.dw, ...
             'N', R.n, 'eps_iv_pp', R.sd, 'eps_iv_frac', R.sd/100, ...
             'lambda_iv_ar', lambda_iv_ar, 'ar1_phi_t', A.tstat(2), 'ar1_R2', A.R2);

L = {};
L{end+1} = 'Inventory STOCK-EC (ECB DE_SIVR form, the LIVE au_pac.mod iv_stock law) — fraction-of-GDP units';
L{end+1} = 'STOCK proxy = cumsum(changes-in-inventories) [= the model identity iv_gap=iv_stock-iv_stock(-1)],';
L{end+1} = 'HP-gap(1600) of stock/GDP. ABS 5206 cols 118/123 (changes-in-inv SA / GDP SA).';
L{end+1} = '';
L{end+1} = sprintf('sample n=%d   iv_stock(gap) std=%.5f pp', nobs, std(iv_stock,1));
L{end+1} = '';
L{end+1} = '[iv_stock_t = c + phi*iv_stock(-1) + psi_iv*ygap(-1)]   (lambda_iv = 1 - phi)';
L{end+1} = sprintf('   c        = %+.6f (t=%+.2f)', c, R.tstat(1));
L{end+1} = sprintf('   phi      = %+.4f (t=%+.2f)   -> lambda_iv = %.4f  (half-life %.1f q)', phi, R.tstat(2), lambda_iv, halflife);
L{end+1} = sprintf('   psi_iv   = %+.4f (t=%+.2f)   [output-gap accelerator into the stock]', psi_iv, R.tstat(3));
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d   std(eps_iv)=%.4f pp  (= %.5f fraction)', R.R2, R.dw, R.n, R.sd, R.sd/100);
L{end+1} = '';
L{end+1} = sprintf('[AR(1) only]  phi=%+.4f (t=%+.2f) -> lambda_iv=%.4f   R2=%.3f', A.b(2), A.tstat(2), lambda_iv_ar, A.R2);
L{end+1} = '';
L{end+1} = 'Write-back (verbatim, no-calibration rule): lambda_iv, psi_iv, std(eps_iv)=std/100 (fraction class).';
L{end+1} = 'Replaces the calibrated placeholder lambda_iv=0.20 (au_pac.mod:1419). iv_stock is NOT a belief-VAR';
L{end+1} = 'state -> no h_pac/pv regen; iv_gap feeds ln_Q so re-run check_bk_var.m + check_bk.m after write-back.';

write_results(outfile, L);
fprintf('\nlambda_iv = %.4f (phi=%.4f, t=%.2f, half-life %.1f q) ; psi_iv = %.4f (t=%.2f) ; std(eps_iv) = %.4f pp = %.5f frac\n', ...
        lambda_iv, phi, R.tstat(2), halflife, psi_iv, R.tstat(3), R.sd, R.sd/100);
end
