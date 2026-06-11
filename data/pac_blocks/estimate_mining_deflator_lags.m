function res = estimate_mining_deflator_lags(outfile)
%ESTIMATE_MINING_DEFLATOR_LAGS  T2.3 (roadmap 2026-06-11, G9): the mining VA
%   deflator's pass-through timing. The live law is INSTANT spot pass-through
%   (alpha_pQm=1, rho_pQm=0 CALIBRATED):
%       pi_Q_m = dln_pcom + de    exactly.
%   Real-world bulk pricing runs through contract/benchmark lags (DSGE-AUS
%   Eq 15 carries a 1/2-1/2 split as the prior). Estimated here:
%       pi_Q_m = rho_pQm*lag + a0*x + a1*x(-1),   x = AUD ICP growth
%   on the BULK EXPORT PRICE index (ABS 6457 EPI, SITC 28 metalliferous
%   ores + 32 coal, simple average; data/abs_6457_epi_ores_coal.csv, ABS
%   Data API ITPI_EXP/1.8093745+8093751.Q, downloaded 2026-06-11) vs the
%   RBA i02 A$ index (= the model's dln_pcom + de object). The EPI is
%   surveyed at the export-contract level — exactly where benchmark/
%   contract timing lives; mining VA ~ exports (near-full export share).
%   NOTE supply_data_sector's p_q_m_lvl was tried FIRST and is NOT a
%   mining IPD (std 0.9%/q, zero ICP pass-through — it is the smooth
%   sector labour-cost deflator; see the result file's [labour-defl] line).
%   SS-exact: every term is deviation-form (no pibar leakage — the model SS
%   pins pi_Q_m = 0, so the writeback drops the old (1-rho-alpha)*pibar term).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_deflator_lags.matport.txt');
end
root = auspac_root();

T = readtable(fullfile(root, 'data', 'abs_6457_epi_ores_coal.csv'), 'VariableNamingRule', 'preserve');
idxc = string(T.('INDEX'));
tp = string(T.('TIME_PERIOD'));
yqv = str2double(extractBefore(tp, 5))*4 + str2double(extractAfter(tp, '-Q'));
val = double(T.('OBS_VALUE'));
kO = idxc == "8093745"; kC = idxc == "8093751";
[yq_o, so] = sort(yqv(kO)); vo = val(kO); vo = vo(so);
[yq_k, sk] = sort(yqv(kC)); vk = val(kC); vk = vk(sk);
[yq_s, vo2, vk2] = align_quarters(yq_o, vo, yq_k, vk);
pq = (log(vo2) + log(vk2)) / 2;               % bulk EPI, simple ores/coal average (log)

[yq_c, cv] = load_commodity_quarterly(fullfile(root, 'data', 'abs_rba', 'rba_i02_commodity.xlsx'));
xall = 100 * diff(log(cv));
yq_x = yq_c(2:end);

piq = [NaN; 100 * diff(pq)];                  % %/q
[keys, pv, xv] = align_quarters(yq_s, piq, yq_x, xall);
pv = pv - mean(pv, 'omitnan');                % demeaned (model form is deviation-space)
xv = xv - mean(xv, 'omitnan');

y = pv(3:end);
X = [pv(2:end-1), xv(3:end), xv(2:end-1)];
R = ols_full(X, y);
lr = (R.b(2) + R.b(3)) / (1 - R.b(1));        % long-run pass-through

res = struct('rho_pQm', R.b(1), 'a0', R.b(2), 'a1', R.b(3), 'LR', lr, ...
             'sd', R.sd, 'N', R.n);

L = {};
L{end+1} = 'Mining VA-deflator pass-through timing (T2.3 / G9, roadmap 2026-06-11)';
L{end+1} = 'pi_Q_m = rho_pQm*lag + a0*x + a1*x(-1),  x = A$ ICP growth (= dln_pcom + de in-model)';
L{end+1} = 'data: ABS 6457 bulk EPI (SITC 28 ores + 32 coal avg, contract-level survey) vs rba_i02 A$; demeaned %/q';
L{end+1} = '[labour-defl] supply_data_sector p_q_m_lvl REJECTED as the LHS: std 0.9%/q, zero ICP';
L{end+1} = 'pass-through — it is the smooth sector labour-cost deflator, not the mining IPD.';
L{end+1} = '';
L{end+1} = sprintf('   rho_pQm = %+.4f (t=%+.2f)', R.b(1), R.tstat(1));
L{end+1} = sprintf('   a0 x(t) = %+.4f (t=%+.2f)    a1 x(t-1) = %+.4f (t=%+.2f)', ...
                   R.b(2), R.tstat(2), R.b(3), R.tstat(3));
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d  std(resid)=%.4f %%/q', R.R2, R.dw, R.n, R.sd);
L{end+1} = sprintf('   long-run pass-through (a0+a1)/(1-rho) = %.3f  [calibrated vintage = 1.0 instant]', lr);
L{end+1} = sprintf('   timing split a0:a1 = %.2f:%.2f  [DSGE-AUS prior 1/2:1/2]', ...
                   R.b(2)/(R.b(2)+R.b(3)), R.b(3)/(R.b(2)+R.b(3)));
L{end+1} = '';
L{end+1} = 'WRITEBACK: rho_pQm, alpha_pQm=a0, alpha_pQm1=a1 (new lag param); the pibar term is';
L{end+1} = 'DROPPED (deviation-form SS-exact; it had zero weight under the old 1/0 calibration';
L{end+1} = 'anyway). No new shock: the law stays deterministic like the calibrated vintage';
L{end+1} = '(residual std disclosed above; piQ already carries eps_piQ-class noise upstream).';

write_results(outfile, L);
end
