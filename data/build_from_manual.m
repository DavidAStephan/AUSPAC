% build_from_manual.m -- MANUAL DATA MODE: build archive/estimation_data.mat straight from the hand-maintained
% data/manual_data_quarterly.csv, with NO downloads/fetches. A drop-in alternative to the
% build_dataset.m -> refresh_vintage.m -> prepare_estimation_data.m chain.
%
% Reads the RAW source series from manual_data_quarterly.csv and applies the SAME transforms as the fetch
% pipeline (HP(1600) output gap, q/q growth, AENA per employee, /4 rate scalings, demean, common-sample),
% [header corrected 2026-07-27: this line used to read "/4 & /16 rate scalings" -- there is no /16 anywhere in
%  this file any more; see the dated FIX note on the i_au line below and the units guard before the save.]
% then writes archive/estimation_data.mat + archive/estimation_meta.mat exactly like prepare_estimation_data.m.
% Self-contained: the output gap + trend growth are computed by HP(1600) on the manual GDP column (so it also
% ADVANCES with the CSV). Update the CSV by hand each quarter and re-run -- no ABS/RBA/FRED calls.
clear; clc;
here = fileparts(mfilename('fullpath')); projectdir = fullfile(here,'..');
f = fullfile(here,'manual_data_quarterly.csv');
assert(exist(f,'file')==2, 'build_from_manual: missing %s (run make_manual_data.m to create the template)', f);
M = readtable(f);
dt = datetime(M.date,'InputFormat','yyyy-MM-dd'); nB = numel(dt);
fprintf('=== build_from_manual: %s (%d quarters %s..%s) ===\n', f, nB, datestr(dt(1)), datestr(dt(end)));

d1 = @(x) [NaN; diff(x)];
loggdp = log(M.au_gdp_cvm);  trend = hp1600(loggdp);

% --- 10 observables (same transforms as the fetch pipeline) ---
yhat_au_raw    = 100*(loggdp - trend);                 % HP(1600) output gap (%)
pi_au_raw      = 100*d1(log(M.au_cpi));                 % CPI q/q (%)
i_au_raw       = M.au_cash_rate/4;                      % cash/4 -- quarterly (model scale). 2026-07-30 FIX: this line
                                                         % read /16 (a re-introduced double-/4) from 2026-07-01 (commit
                                                         % 588463d) through 2026-07-25; /16 was retired from
                                                         % prepare_estimation_data.m:61 on 2026-07-03 (commit 0c89118,
                                                         % "remove i_au cash/16 double-scaling ... Gotcha A") but this
                                                         % file, a parallel hand-copied builder, was never updated, so
                                                         % it silently wrote a 4x-compressed i_au into the on-disk
                                                         % estimation_data.mat used by the forecast/OOS/OPS family.
                                                         % See research/audits_reviews/provenance_2026-07-30/B_i_au_data_forensics.md.
yhat_us_raw    = M.us_ygap;                             % US gap (direct)
pi_us_raw      = M.us_pi;                               % US CPI q/q (direct)
pi_w_raw       = 100*d1(log(M.au_coe ./ M.au_employment));  % AENA per employee q/q (%)
dln_c_raw      = 100*d1(log(M.au_consumption_cvm));     % consumption q/q (%)
dln_ib_raw     = 100*d1(log(M.au_nm_investment_cvm));   % non-mining investment q/q (%)
i_10y_raw      = M.au_10y/4;                            % 10y annualised -> quarterly
dy_bar_raw     = 100*d1(trend);                         % HP trend GDP growth (%)

base_dates = dt;
all_data = [yhat_au_raw, pi_au_raw, i_au_raw, yhat_us_raw, pi_us_raw, ...
            pi_w_raw, dln_c_raw, dln_ib_raw, i_10y_raw, dy_bar_raw];
valid = all(~isnan(all_data),2);
first_valid = find(valid,1,'first'); last_valid = find(valid,1,'last');
sample = first_valid:last_valid; nObs = numel(sample);
fprintf('Common sample: %s to %s = %d quarters\n', datestr(dt(first_valid)), datestr(dt(last_valid)), nObs);

S = all_data(sample,:); mu = mean(S,1);                 % demean by sample mean (prepare convention)
S = S - mu;
varnames = {'yhat_au','pi_au','i_au','yhat_us','pi_us','pi_w','dln_c','dln_ib','i_10y','dy_bar_gap'};
for j=1:10, eval(sprintf('%s = S(:,%d);', varnames{j}, j)); end

% --- units guard (2026-07-30, lifted from forecast_currentvintage.m:122-126, finding F5): i_au's
% UNDEMEANED column mean must sit near i_ss (cash/4), not near i_ss/4 (cash/16). Catches exactly the
% /16 regression fixed above should it recur. i_ss = 1.0491 hardcoded from archive/au_pac.mod:1187
% (this builder does not run Dynare); update the constant if that parameter is ever re-estimated. ---
i_ss = 1.0491;
i_au_mean_undemeaned = mu(3);   % mu(3) = pre-demean mean of column 3 (i_au), computed above at line 41
assert(abs(i_au_mean_undemeaned - i_ss) < 0.6, ...
       'build_from_manual: i_au column mean %.4f is far from i_ss %.4f -- scale-class error (cash/4 vs cash/16)', ...
       i_au_mean_undemeaned, i_ss);

% --- DATE VECTOR (added 2026-08-10, register §1.-33 / R2 adjudication) --------------------
% estimation_data.mat shipped for its whole life as bare 132-element arrays with NO date
% vector, which forced every consumer to align it by LENGTH. That is not a stylistic gap, it
% is a defect with a measured cost: estimate_cpi_phillips.m length-trims this file (132 obs,
% 1993Q2..2026Q1) against l2_data_layer_v2.mat (140 obs, 1990Q1..2024Q4). The two end FIVE
% QUARTERS apart, so every L2-sourced price leg in that regression was misdated by five
% quarters -- and the assert(numel(piQ)==T_est) sitting under it checks the length the trim
% just forced to match, so it could never fail. The same missing vector then defeated the
% diagnostic written to audit it. Shipping the dates alongside the data is the root fix; a
% consumer can now key on them instead of guessing.
dates = dt(first_valid:last_valid);   %#ok<NASGU>  saved below
assert(numel(dates) == nObs, 'build_from_manual: date vector length %d != nObs %d', numel(dates), nObs);
save(fullfile(projectdir,'archive','estimation_data.mat'), varnames{:}, 'dates');
meta = struct('sample_start',dt(first_valid),'sample_end',dt(last_valid),'nObs',nObs,'varnames',{varnames});
dm = num2cell(mu); meta.demean_values = cell2struct(dm(:), strcat(varnames(:),'_mean'), 1);
save(fullfile(projectdir,'archive','estimation_meta.mat'),'meta');
fprintf('Saved %d obs x 10 vars to archive/estimation_data.mat (MANUAL mode)\n', nObs);
fprintf('  units guard: i_au mean=%.4f vs i_ss=%.4f (|diff|=%.4f < 0.6) PASS\n', i_au_mean_undemeaned, i_ss, abs(i_au_mean_undemeaned-i_ss));

function tr = hp1600(x)                                 % two-sided HP filter, lambda=1600 (NaN-safe)
    g=~isnan(x); xg=x(g); n=numel(xg); I=speye(n);
    D=spdiags(ones(n-2,1)*[1 -2 1],0:2,n-2,n);
    tg=(I+1600*(D'*D))\xg; tr=nan(size(x)); tr(g)=tg;
end
