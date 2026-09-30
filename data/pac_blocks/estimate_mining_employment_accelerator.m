function res = estimate_mining_employment_accelerator(outfile)
%ESTIMATE_MINING_EMPLOYMENT_ACCELERATOR  MATLAB port of
%   estimate_mining_employment_accelerator.py (the n_q_m + a3_nem producer of
%   record). Reproduces results_mining_employment_accelerator.txt:
%   n_q_m=+0.2414 (t=+2.07), a3_nem=+0.1762 (t=+6.02), R2=0.246, N=125.
%
%   Model form: dln_N_m = c + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m),
%   i.e. mining employment growth on mining VA growth and the PEER-A NEMIN
%   short-run investment-rate accelerator Delta log(I/K).
%
%   Data: archive/supply_data_sector.mat (*_lvl fields are ALREADY logs; grid
%   1990Q1+) and data/mining_investment_quarterly_cvm.csv. Growth rates stay
%   raw log-diffs (no x100), unlike the PAC-block scripts.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_employment_accelerator.matport.txt');
end

S = load_supply_sector();
lnQ = S.q_m_lvl(:);                % log mining VA (chain volume)
lnN = S.n_m_lvl(:);                % log mining employment (persons)
lnK = S.k_m_lvl(:);                % log mining capital (PIM)

% mining investment (chain volume), aligned to the 1990Q1+ supply-data grid
f = fullfile(auspac_root(), 'data', 'mining_investment_quarterly_cvm.csv');
[yq_mi, Ivals] = load_macro_csv(f, 'mining_gfcf_cvm_q');
Iarr = nan(numel(S.yq), 1);
[tf, loc] = ismember(S.yq, yq_mi);
Iarr(tf) = Ivals(loc(tf));
lnI = log(Iarr);

dlnQ = diff(lnQ); dlnN = diff(lnN); dlnI = diff(lnI); dlnK = diff(lnK);
accel = dlnI - dlnK;               % the model's (dln_ib_m - dln_k_m): Delta log(I/K)

m = ~isnan(dlnN) & ~isnan(dlnQ) & ~isnan(accel);

% --- headline: model form dln_N_m = c + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m) ---
R = ols_full([ones(sum(m),1), dlnQ(m), accel(m)], dlnN(m));
n_q_m = R.b(2); a3_nem = R.b(3);

% --- baseline for comparison: output-only (reproduces estimate_mining_employment.py) ---
B = ols_full([ones(sum(m),1), dlnQ(m)], dlnN(m));

res = struct('n_q_m', n_q_m, 'a3_nem', a3_nem, 'N', R.n, 'R2', R.R2, 'dw', R.dw, ...
             'baseline_n_q_m', B.b(2));

L = {};
L{end+1} = 'Mining employment leaf with PEER-A NEMIN short-run investment-rate accelerator';
L{end+1} = 'au_pac.mod: ln_N_m = ln_N_m(-1) + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m)';
L{end+1} = 'model form: dln_N_m = c + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m)';
L{end+1} = 'accelerator regressor (dln_ib_m - dln_k_m) = Dlog(mining GFCF CVM) - Dlog(mining capital)';
L{end+1} = '';
L{end+1} = sprintf(['[accelerator, w const] n_q_m = %+.4f (t=%+.2f)  a3_nem = %+.4f (t=%+.2f)' ...
                    '  const = %+.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d'], ...
                   R.b(2), R.tstat(2), R.b(3), R.tstat(3), R.b(1), R.tstat(1), R.R2, R.dw, R.n);
L{end+1} = sprintf(['[output-only baseline] n_q_m = %+.4f (t=%+.2f)  ' ...
                    'R2=%.3f DW=%.2f N=%d  (= estimate_mining_employment.py, pre-accelerator)'], ...
                   B.b(2), B.tstat(2), B.R2, B.dw, B.n);
L{end+1} = '';
L{end+1} = sprintf('=> n_q_m = %.4f , a3_nem = %.4f  (joint OLS, written back verbatim per the', n_q_m, a3_nem);
L{end+1} = '   no-calibration rule). The accelerator is the ONLY PEER-A NEMIN piece AU supports: the long-run';
L{end+1} = '   MPL=w/p FOC (csmin/clmin/effmin) stays BLOCKED (wrong-signed/spurious on the single AU mining';
L{end+1} = '   boom). a3_nem is right-signed and strongly significant (t=+6.02); adding it lifts R2 0.023->0.246';
L{end+1} = '   and moves DW 1.55->1.90 (kills the residual autocorrelation of the output-only fit). The leaf is';
L{end+1} = '   fully backward (reads predetermined dln_ib_m, dln_k_m); no forward jumper, n_exp stays 5.';

write_results(outfile, L);
end
