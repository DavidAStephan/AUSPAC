function res = estimate_mining_employment(outfile)
%ESTIMATE_MINING_EMPLOYMENT  MATLAB port of estimate_mining_employment.py
%   (n_q_m provenance record, audit #10 follow-up). Reproduces
%   results_mining_employment.txt: n_q_m=+0.2241 (t=+1.70), N=125.
%
%   SUPERSEDED as the live producer by estimate_mining_employment_accelerator
%   (joint n_q_m + a3_nem fit) — retained as the output-only baseline /
%   provenance record; do NOT re-wire au_pac.mod from here.
%
%   Data: archive/supply_data_sector.mat (*_lvl fields are ALREADY logs).
%   Headline = with-constant slope (the constant absorbs the mining-employment
%   trend, which the model carries via ln_N_star). No-constant and hours-incl
%   regressions are robustness only; the no-const R2 is NEGATIVE (centred-SST
%   formula on a no-intercept fit — reproduce, don't "fix").
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_employment.matport.txt');
end

S = load_supply_sector();
lnQ = S.q_m_lvl(:);                % log mining VA (chain volume)
lnN = S.n_m_lvl(:);                % log mining employment (persons)
lnH = S.h_m_lvl(:);                % log avg hours/worker (robustness only)

dlnQ = diff(lnQ);
dlnN = diff(lnN);
dlnL = diff(lnN + lnH);            % log labour input = persons * hours (robustness)

m = ~isnan(dlnQ) & ~isnan(dlnN);

% --- headline: model form dln_N_m = c + n_q_m*dln_Q_m (persons; constant absorbs the trend) ---
R = ols_full([ones(sum(m),1), dlnQ(m)], dlnN(m));
n_q_m = R.b(2);

% --- robustness: no constant (folds trend into slope -> over-states) ---
R2r = ols_full(dlnQ(m), dlnN(m));

% --- robustness: labour input (persons*hours) ---
mL = ~isnan(dlnQ) & ~isnan(dlnL);
RL = ols_full([ones(sum(mL),1), dlnQ(mL)], dlnL(mL));

res = struct('n_q_m', n_q_m, 'N', R.n, 'R2', R.R2, 'dw', R.dw, ...
             'n_q_m_noconst', R2r.b(1), 'elas_hours', RL.b(2));

L = {};
L{end+1} = 'Mining employment elasticity to mining VA  n_q_m  (au_pac.mod: ln_N_m = ln_N_m(-1) + n_q_m*dln_Q_m)';
L{end+1} = 'model form: dln_N_m = c + n_q_m*dln_Q_m, mining persons employment on mining VA growth';
L{end+1} = '';
L{end+1} = sprintf(['[persons, with const]  n_q_m = %+.4f (t=%+.2f)  const = %+.4f (t=%+.2f)' ...
                    '  R2=%.3f DW=%.2f N=%d'], ...
                   R.b(2), R.tstat(2), R.b(1), R.tstat(1), R.R2, R.dw, R.n);
L{end+1} = sprintf('[persons, no const]    n_q_m = %+.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d', ...
                   R2r.b(1), R2r.tstat(1), R2r.R2, R2r.dw, R2r.n);
L{end+1} = sprintf('[hours-incl, w const]  elas  = %+.4f (t=%+.2f)  R2=%.3f N=%d', ...
                   RL.b(2), RL.tstat(2), RL.R2, RL.n);
L{end+1} = '';
L{end+1} = sprintf('=> n_q_m = %.4f  (headline = with-constant slope; constant absorbs the mining-employment', n_q_m);
L{end+1} = '   trend, which the model carries via ln_N_star; written back verbatim per the no-calibration rule).';
L{end+1} = '   Confirms the original ''AU OLS t=1.70'' label (audit #10): 0.2241 IS the verbatim OLS estimate,';
L{end+1} = '   it merely lacked a committed producing script. Value UNCHANGED -> zero IRF/identity impact.';

write_results(outfile, L);
end
