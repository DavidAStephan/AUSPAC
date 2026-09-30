function res = estimate_dsr_endogenous(outfile)
%ESTIMATE_DSR_ENDOGENOUS  T1.2 (roadmap 2026-06-11, G3 step 2): endogenize the
%   household debt-service ratio. The live block is an EXOGENOUS AR —
%       DSR_gap = rho_DSR*DSR_gap(-1) + eps_DSR
%   so the cash rate never moves debt service (the most AU-specific monetary
%   channel, structurally dead). New law (ECB-sanctioned cash-flow shape, not
%   an Euler term):
%       DSR_gap = rho_DSR*DSR_gap(-1) + (1-rho_DSR)*d2y_ss*(i_lh - ss) + eps_DSR
%   Estimated natively:  DSR_gap(pp) = c + rho*lag + gamma*i_lh_gap(%/q) + e,
%   d2y_ss = gamma/(1-rho). UNITS: DSR_gap is pp of income on the ANNUAL-rate
%   basis (RBA E2 D/Y x F5 annual mortgage rate), i_lh is %/q, so d2y_ss
%   absorbs the x4 annualization: implied annual debt-to-income = d2y_ss/4,
%   cross-checked against RBA E2 BHFDDIT (~1.4-1.9 over the sample).
%   Also re-runs the alpha_DSR regression (Delta(DSR_gap) -> dln_c, percent
%   class) — UNITS TRAP closed in the writeback: dln_c_star_bar is
%   FRACTION-class, so the equation now carries the explicit /100 seam
%   (the old writeback put the percent-estimated -0.10 in raw, 100x strong).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_dsr_endogenous.matport.txt');
end
root = auspac_root();

% --- DSR gap (prebuilt, pp; RBA E2 BHFDDIT x F5 FILRHLBVS, HP-gap) ---
D = readtable(fullfile(root, 'data', 'au_household_dsr_q.csv'));
ds = string(D.date);
yr = str2double(extractBefore(ds, 5));
qq = str2double(extractAfter(ds, 'Q'));
yq_d = yr*4 + qq;
g = D.DSR_gap_pp;

% --- mortgage rate, %/q, HP-gap (same source as the T0.3 anchor) ---
[yq_m, mort] = load_macro_csv(fullfile(root, 'data', 'au_mortgage_rate_q.csv'), 'mortgage_rate_ann_pct');
mq = mort / 4;                                   % %/q (model class for i_lh)
vm = ~isnan(mq);
mgap = nan(size(mq));
[~, hg] = hp_filter(mq(vm), 1600);
mgap(vm) = hg;

% align by quarter key
[tf, loc] = ismember(yq_d, yq_m);
ig = nan(size(g)); ig(tf) = mgap(loc(tf));

% implied annual D/Y from the raw series (cross-check): DSR_frac = (D/Y)*r_ann
rann = mort / 100;                               % annual rate, fraction
dy_imp = nan(size(g)); dy_imp(tf) = D.DSR_frac(tf) ./ rann(loc(tf));

% --- (1) DSR law of motion: DSR_gap = c + rho*lag + gamma*i_lh_gap ---
y  = g(2:end);
X  = [ones(numel(y),1), g(1:end-1), ig(2:end)];
R1 = ols_full(X, y);
rho_DSR = R1.b(2); gamma = R1.b(3);
d2y_ss  = gamma / (1 - rho_DSR);
eps_sd  = R1.sd;

% --- (2) alpha_DSR re-run (identical native regression to estimate_credit_dsr.m;
%     dln_c PERCENT class, DSR pp => coefficient is percent-per-pp) ---
E = load(fullfile(root, 'archive', 'estimation_data.mat')); dln_c = E.dln_c(:);
i0 = find(ds == "1994Q3", 1); i1 = find(ds == "2024Q4", 1);
dg = [NaN; diff(g)];
dgwin = dg(i0:i1);
assert(numel(dgwin) == numel(dln_c), 'DSR/dln_c alignment mismatch');
v  = ~isnan(dgwin);
R2r = ols_full([ones(sum(v),1), dgwin(v)], dln_c(v));
alpha_DSR = R2r.b(2);

mdy = mean(dy_imp, 'omitnan');
res = struct('rho_DSR', rho_DSR, 'gamma', gamma, 'd2y_ss', d2y_ss, ...
             'dy_annual', d2y_ss/4, 'dy_data_mean', mdy, ...
             'eps_sd', eps_sd, 'alpha_DSR', alpha_DSR, 'N', R1.n);

L = {};
L{end+1} = 'Endogenous household DSR (T1.2 / G3 step 2, roadmap 2026-06-11)';
L{end+1} = 'DSR_gap = rho_DSR*lag + (1-rho_DSR)*d2y_ss*(i_lh - ss) + eps_DSR   [pp; i_lh %/q]';
L{end+1} = 'data: au_household_dsr_q.csv (RBA E2 x F5, HP-gap pp) + au_mortgage_rate_q.csv /4 HP-gap';
L{end+1} = '';
L{end+1} = sprintf('   const           = %+.4f (t=%+.2f)', R1.b(1), R1.tstat(1));
L{end+1} = sprintf('   DSR_gap(-1) rho = %+.4f (t=%+.2f)', R1.b(2), R1.tstat(2));
L{end+1} = sprintf('   i_lh_gap  gamma = %+.4f (t=%+.2f)', R1.b(3), R1.tstat(3));
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d   std(eps)=%.4f pp', R1.R2, R1.dw, R1.n, R1.sd);
L{end+1} = '';
L{end+1} = sprintf('=> d2y_ss = gamma/(1-rho) = %+.3f pp per %%/q  => implied ANNUAL debt-to-income = %.2f', d2y_ss, d2y_ss/4);
L{end+1} = sprintf('   cross-check: mean D/Y backed out of the raw series = %.2f (RBA E2 range ~1.4-1.9 late-sample)', mdy);
L{end+1} = '';
L{end+1} = sprintf('   alpha_DSR re-run: %+.4f (t=%+.2f) N=%d  [dln_c PERCENT per pp Delta(DSR_gap)]', ...
                   alpha_DSR, R2r.tstat(2), R2r.n);
L{end+1} = '   WRITEBACK: dln_c_star_bar is FRACTION-class -> the equation now carries the';
L{end+1} = '   explicit /100 seam; alpha_DSR stays in estimated (percent) space. The old';
L{end+1} = '   writeback was raw (100x strong) but inert: DSR_gap was an exogenous AR.';

write_results(outfile, L);
end
