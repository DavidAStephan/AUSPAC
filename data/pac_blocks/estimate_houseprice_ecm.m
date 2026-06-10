function res = estimate_houseprice_ecm(outfile)
%ESTIMATE_HOUSEPRICE_ECM  MATLAB port of estimate_houseprice_ecm.py (ECB-MC
%   transfer C1: house-price error-correction). Reproduces
%   results_houseprice_ecm.txt: rho_ph=0.5351, alpha_ph_y=-0.1792,
%   alpha_ph_r=-0.7537, lambda_ph=0.1865, N=113, std(eps_ph)=1.6499.
%
%   One-step model-form ECM in pp on the 1993Q2+ overlap of
%   house_price_spliced.csv (RPPI; quarter-END months) with dataset.csv
%   (quarter-START months) — the join is on the QUARTER key, not the date.
%   Real house price = RPPI / CPI(cumprod of au_pi); ph_gap = 100*HP-gap of its
%   log; rrgap = (au_irate - au_pi) - (au_irate_bar - pi_bar_au).
%   NOT reporting-only in effect: b_ph_ih lives elsewhere but lambda_ph etc.
%   are the committed write-backs — treat as LIVE provenance.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_houseprice_ecm.matport.txt');
end
root = auspac_root();

[yq_ph, phv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
dsf = fullfile(root, 'dataset.csv');
[yq_yg, ygv] = load_macro_csv(dsf, 'au_ygap');
[yq_pi, piv] = load_macro_csv(dsf, 'au_pi');
[yq_ir, irv] = load_macro_csv(dsf, 'au_irate');
[yq_ib, ibv] = load_macro_csv(dsf, 'au_irate_bar');
[yq_pb, pbv] = load_macro_csv(dsf, 'pi_bar_au');

[keys, phn, ygap, pi, irate, ibar, pibar] = align_quarters( ...
    yq_ph, phv, yq_yg, ygv, yq_pi, piv, yq_ir, irv, yq_ib, ibv, yq_pb, pbv);

cpi = cumprod(1 + pi/100);                    % CPI index from quarterly inflation
ph_real = phn ./ cpi;                         % real house price
[~, g] = hp_filter(log(ph_real), 1600);
ph_gap = 100 * g;                             % real house-price gap (pp)
rrgap = (irate - pi) - (ibar - pibar);        % real policy-rate gap (pp)

% dln_ph_t = c + rho_ph*dln_ph(-1) + alpha_ph_y*ygap(-1) + alpha_ph_r*rrgap(-1) - lambda_ph*ph_gap(-1)
dph = diff(ph_gap);                           % dln_ph = Dph_gap
T = numel(dph);
y = dph(2:end);
X = [ones(T-1,1), dph(1:end-1), ygap(2:T), rrgap(2:T), ph_gap(2:T)];
R = ols_full(X, y);
rho_ph = R.b(2); alpha_ph_y = R.b(3); alpha_ph_r = R.b(4); lambda_ph = -R.b(5);

res = struct('rho_ph', rho_ph, 'alpha_ph_y', alpha_ph_y, 'alpha_ph_r', alpha_ph_r, ...
             'lambda_ph', lambda_ph, 'N', R.n, 'eps_ph', R.sd);

names = {'const', 'rho_ph(dln_ph-1)', 'alpha_ph_y(ygap-1)', 'alpha_ph_r(rrgap-1)', '-lambda_ph(ph_gap-1)'};

L = {};
L{end+1} = 'House-price error-correction (ECB-MC transfer C1, model-form ECM, pp)';
L{end+1} = 'ph_gap = HP-gap(log real house price); real = RPPI / CPI(cumprod au_pi); rrgap = i_gap - pi_au_gap';
L{end+1} = '';
L{end+1} = sprintf('overlap sample n=%d (%s..%s)', numel(keys), key2str(keys(1)), key2str(keys(end)));
L{end+1} = '';
for j = 1:numel(names)
    L{end+1} = sprintf('   %-22s = %+.4f (t=%+.2f)', names{j}, R.b(j), R.tstat(j)); %#ok<AGROW>
end
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d  std(eps_ph)=%.4f', R.R2, R.dw, R.n, R.sd);
L{end+1} = '';
L{end+1} = sprintf('=> rho_ph=%.4f alpha_ph_y=%.4f alpha_ph_r=%.4f lambda_ph=%.4f', ...
                   rho_ph, alpha_ph_y, alpha_ph_r, lambda_ph);
L{end+1} = sprintf('   effective ph_gap AR root = 1-lambda_ph = %.4f (replaces the 0.98 near-unit-root)', ...
                   1 - lambda_ph);
L{end+1} = 'Note: Engle-Granger long-run income/rate loadings were insignificant (income wrong-signed) on the';
L{end+1} = '115q sample; the EC SPEED lambda_ph is significant (t~-4.4) so prices DO mean-revert to the';
L{end+1} = 'fundamental trend; cyclical income+real-rate enter short-run. All coeffs verbatim (no-calibration).';
L{end+1} = 'Wired REPORT-ONLY (ph_gap feeds only MAPI_hat) -> live IRFs bit-identical, BK-safe.';

write_results(outfile, L);
end

function s = key2str(yq)
% Python tuple repr of a quarter key: (year, quarter)
s = sprintf('(%d, %d)', floor((yq-1)/4), mod(yq-1, 4) + 1);
end
