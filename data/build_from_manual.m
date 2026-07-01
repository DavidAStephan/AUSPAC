% build_from_manual.m -- MANUAL DATA MODE: build dynare/estimation_data.mat straight from the hand-maintained
% data/manual_data_quarterly.csv, with NO downloads/fetches. A drop-in alternative to the
% build_dataset.m -> refresh_vintage.m -> prepare_estimation_data.m chain.
%
% Reads the RAW source series from manual_data_quarterly.csv and applies the SAME transforms as the fetch
% pipeline (HP(1600) output gap, q/q growth, AENA per employee, /4 & /16 rate scalings, demean, common-sample),
% then writes dynare/estimation_data.mat + dynare/estimation_meta.mat exactly like prepare_estimation_data.m.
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
i_au_raw       = M.au_cash_rate/16;                     % cash /16 (build_dataset /4 then prepare /4 -- model scale)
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

save(fullfile(projectdir,'dynare','estimation_data.mat'), varnames{:});
meta = struct('sample_start',dt(first_valid),'sample_end',dt(last_valid),'nObs',nObs,'varnames',{varnames});
dm = num2cell(mu); meta.demean_values = cell2struct(dm(:), strcat(varnames(:),'_mean'), 1);
save(fullfile(projectdir,'dynare','estimation_meta.mat'),'meta');
fprintf('Saved %d obs x 10 vars to dynare/estimation_data.mat (MANUAL mode)\n', nObs);

function tr = hp1600(x)                                 % two-sided HP filter, lambda=1600 (NaN-safe)
    g=~isnan(x); xg=x(g); n=numel(xg); I=speye(n);
    D=spdiags(ones(n-2,1)*[1 -2 1],0:2,n-2,n);
    tg=(I+1600*(D'*D))\xg; tr=nan(size(x)); tr(g)=tg;
end
