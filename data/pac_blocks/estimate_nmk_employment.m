function res = estimate_nmk_employment(outfile)
%ESTIMATE_NMK_EMPLOYMENT  MATLAB port of estimate_nmk_employment.py (the
%   n_q_nmk producer, non-market employment leg). Reproduces
%   results_nmk_employment.txt: n_q_nmk=+0.2538 (t=+2.93), R2=0.065, N=125.
%
%   Model leaf: ln_N_nmk = ln_N_nmk(-1) + n_q_nmk*dln_Q_nmk
%   => dln_N_nmk = c + n_q_nmk*dln_Q_nmk : O+P+Q persons employment growth on
%   O+P+Q CVM-SA GVA growth. Headline = with-constant slope (the constant
%   absorbs the trend, carried by ln_N_star in the model).
%
%   Data: abs_5206_industry_gva.xlsx via load_abs_series (the robust header-
%   text matcher — selects 'Seasonally Adjusted' columns by NAME, immune to
%   the Trend-vs-SA index bug) + abs_labour_acct_q_nonmarket_OPQ_sa.csv
%   (SDMX long CSV; TIME_PERIOD 'YYYY-Qn' strings; O+P+Q rows summed per
%   quarter per MEASURE, M19=persons / else=hours). The GVA file ends 2025Q4,
%   capping the dln sample at N=125 (not the labour account's 127).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_nmk_employment.matport.txt');
end
ABS = fullfile(auspac_root(), 'data', 'abs_rba');
addpath(fullfile(here, '..'));                 % get_series (single source of truth)

% ---- Non-market VALUE-ADDED (CVM SA $M): O+P+Q, summed ----
% Sourced from data/model_data_quarterly.csv via get_series (single source of truth).
% abs_5206_industry_gva.xlsx Seasonally-Adjusted CVM $M series (validated byte-identical
% to the load_abs_series header-text match): A2716192A = Public administration & safety (O),
% A2716193C = Education & training (P), A2716194F = Health care & social assistance (Q).
[yq_p, vp] = gs_yq('A2716192A');
[yq_e, ve] = gs_yq('A2716193C');
[yq_h, vh] = gs_yq('A2716194F');
[yq_q, vpc, vec, vhc] = align_quarters(yq_p, vp, yq_e, ve, yq_h, vh);
Qnmk = vpc + vec + vhc;

% ---- Non-market EMPLOYMENT (persons) + hours: O+P+Q, summed per quarter ----
% NOT migrated to get_series: the consolidated manifest series abs_labo_M19 / abs_labo_M28
% store only ONE industry's value per quarter (the sdmx_measure reader does not aggregate
% across the three LABOURACCT_IND=O/P/Q rows), whereas this leg SUMS O+P+Q per quarter via
% accumarray below. get_series would silently halve the level, so the raw read is kept.
T = readtable(fullfile(ABS, 'abs_labour_acct_q_nonmarket_OPQ_sa.csv'), 'VariableNamingRule', 'preserve');
meas = string(T.('MEASURE'));
yqL  = to_yq(T.('TIME_PERIOD'));
val  = double(T.('OBS_VALUE'));
isP = (meas == "M19");                       % persons; everything else = hours (M28)
[yq_pers, ~, ic] = unique(yqL(isP));
pers = accumarray(ic, val(isP));
[yq_hrs, ~, ic] = unique(yqL(~isP));
hrs = accumarray(ic, val(~isP));

% ---- align on the common quarterly grid ----
[~, Qg, Ng, Hg] = align_quarters(yq_q, Qnmk, yq_pers, pers, yq_hrs, hrs);
lnQ = log(Qg);
lnN = log(Ng);
lnH = log(Hg ./ Ng);                         % hours per worker
dlnQ = diff(lnQ); dlnN = diff(lnN); dlnL = diff(lnN + lnH);

% --- headline: model form dln_N_nmk = c + n_q_nmk*dln_Q_nmk ---
R = ols_full([ones(numel(dlnQ),1), dlnQ], dlnN);
n_q_nmk = R.b(2);

% --- robustness: no constant (folds trend into slope) ---
R2r = ols_full(dlnQ, dlnN);

% --- robustness: labour input (persons*hours) ---
RL = ols_full([ones(numel(dlnQ),1), dlnQ], dlnL);

res = struct('n_q_nmk', n_q_nmk, 'N', R.n, 'R2', R.R2, 'dw', R.dw, ...
             'n_q_nmk_noconst', R2r.b(1), 'elas_hours', RL.b(2));

L = {};
L{end+1} = 'Non-market (public services O+P+Q) employment elasticity to non-market VA  n_q_nmk';
L{end+1} = 'intended au_pac.mod leaf: ln_N_nmk = ln_N_nmk(-1) + n_q_nmk*dln_Q_nmk  (PEER-A HUC Leontief, nehuceq)';
L{end+1} = 'model form: dln_N_nmk = c + n_q_nmk*dln_Q_nmk, O+P+Q persons employment on O+P+Q CVM-SA GVA growth';
L{end+1} = 'data: abs_labour_acct_q_nonmarket_OPQ_sa.csv (M19 persons, SA) + abs_5206_industry_gva.xlsx (CVM SA)';
L{end+1} = '';
L{end+1} = sprintf(['[persons, with const]  n_q_nmk = %+.4f (t=%+.2f)  const = %+.4f (t=%+.2f)' ...
                    '  R2=%.3f DW=%.2f N=%d'], ...
                   R.b(2), R.tstat(2), R.b(1), R.tstat(1), R.R2, R.dw, R.n);
L{end+1} = sprintf('[persons, no const]    n_q_nmk = %+.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d', ...
                   R2r.b(1), R2r.tstat(1), R2r.R2, R2r.dw, R2r.n);
L{end+1} = sprintf('[hours-incl, w const]  elas    = %+.4f (t=%+.2f)  R2=%.3f N=%d', ...
                   RL.b(2), RL.tstat(2), RL.R2, RL.n);
L{end+1} = '';
L{end+1} = sprintf('=> n_q_nmk = %.4f  (headline = with-constant slope; the constant absorbs the non-market', n_q_nmk);
L{end+1} = '   employment TREND, which the model carries via ln_N_star, so ln_N_nmk holds the cyclical elasticity';
L{end+1} = '   only. Written back VERBATIM per the no-calibration rule. The PEER-A Leontief prior (n_q_nmk~1, unit-';
L{end+1} = '   elastic) is TESTED here, not asserted.';
L{end+1} = '   SHARE NOTE: non-market PERSONS share of total employment ~25% mean / ~31% latest (>> VA share 0.185,';
L{end+1} = '   labour-intensive services) => the eventual ln_n_level carve-out weight share_n_nmk must be the';
L{end+1} = '   persons share (~0.30), not the scoping doc''s 0.19 (which was sized to the VA share).';

write_results(outfile, L);
end

function [yq, v] = gs_yq(name)
%GS_YQ  get_series(name) adapted to the (yq = year*4+quarter, value) contract that
%   load_abs_series returned, with the same drop of non-finite rows so the quarterly
%   intersect join (align_quarters) and log() see an identical grid.
[d, v] = get_series(name);
yq = year(d)*4 + quarter(d);
keep = isfinite(v);
yq = yq(keep); v = v(keep);
end
