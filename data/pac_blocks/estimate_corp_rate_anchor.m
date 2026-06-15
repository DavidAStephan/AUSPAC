function res = estimate_corp_rate_anchor(outfile)
%ESTIMATE_CORP_RATE_ANCHOR  W2: give the corporate WACC legs a CASH-rate (short) weight,
%   mirroring the i_lh mortgage blend. Model form (contemporaneous identities):
%     i_LB_firms = omega_lb*i_au + (1-omega_lb)*i_10y + s_LB_firms     (and i_COE / i_BBB)
%   Estimate omega_lb on the RBA F5 "Large business; Variable; Weighted-average" rate
%   (FILRLBWAV, monthly 1978-2019 -> quarterly), via the same blended-anchor OLS as the
%   mortgage anchor (estimate_mortgage_anchor.m):
%     i_LB = a0 + a1*i_LB(-1) + a2*cash + a3*i10 ;  omega_lb = a2/(a2+a3).
%   omega_coe / omega_bbb are CALIBRATED (no clean AU cost-of-equity / BBB level series):
%   equity and long bonds are duration-long -> small cash weights.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_corp_rate_anchor.txt');
end
root = auspac_root();

[yq_b, blr] = load_macro_csv(fullfile(root,'data','au_business_lending_rate_q.csv'), 'blr_ann_pct');
[yq_c, cash] = load_macro_csv(fullfile(root,'dataset.csv'), 'au_irate');
[yq_t, i10]  = load_macro_csv(fullfile(root,'data','extended_dataset.csv'), 'au_i10');

[~, lb, csh, ten] = align_quarters(yq_b, blr/4, yq_c, cash, yq_t, i10/4);   % all %/q
n = numel(lb);
y = lb(2:end);
X = [ones(n-1,1), lb(1:end-1), csh(2:end), ten(2:end)];
R = ols_full(X, y);
rho_lb   = R.b(2);
omega_lb = R.b(3) / (R.b(3) + R.b(4));
sum_con  = R.b(2) + R.b(3) + R.b(4);

% calibrated legs (duration-long; small cash share)
omega_coe = 0.15; omega_bbb = 0.10;

res = struct('rho_lb',rho_lb,'omega_lb',omega_lb,'omega_coe',omega_coe,'omega_bbb',omega_bbb, ...
             'N',R.n,'R2',R.R2,'sum_constraint',sum_con);
L = {};
L{end+1} = 'Corporate-rate anchor (W2) -- CASH-rate share of the WACC legs';
L{end+1} = 'i_LB_firms = omega_lb*i_au + (1-omega_lb)*i_10y + s_LB_firms (and i_COE/i_BBB)';
L{end+1} = 'data: RBA F5 FILRLBWAV (Large business; Variable; Weighted-average), monthly 1978-2019 -> q, /4 %/q';
L{end+1} = '';
L{end+1} = sprintf('   const          = %+.4f (t=%+.2f)', R.b(1), R.tstat(1));
L{end+1} = sprintf('   i_LB(-1) rho_lb = %+.4f (t=%+.2f)', R.b(2), R.tstat(2));
L{end+1} = sprintf('   cash     a2     = %+.4f (t=%+.2f)', R.b(3), R.tstat(3));
L{end+1} = sprintf('   i_10y    a3     = %+.4f (t=%+.2f)', R.b(4), R.tstat(4));
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d  a1+a2+a3=%.3f (model constraint=1)', R.R2, R.dw, R.n, sum_con);
L{end+1} = '';
L{end+1} = sprintf('=> omega_lb = a2/(a2+a3) = %.4f   (CASH-rate share of the business-loan anchor)', omega_lb);
L{end+1} = sprintf('   omega_coe = %.2f , omega_bbb = %.2f  (CALIBRATED; equity/long bonds duration-long)', omega_coe, omega_bbb);
L{end+1} = '   WRITEBACK: i_COE/i_LB_firms/i_BBB blended anchors + 6 SS touch-points (au_pac.mod W2).';
write_results(outfile, L);
fprintf('estimate_corp_rate_anchor: rho_lb=%.3f omega_lb=%.4f (a1+a2+a3=%.3f, N=%d, R2=%.3f)\n', rho_lb, omega_lb, sum_con, R.n, R.R2);
end
