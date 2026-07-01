% refresh_vintage.m -- bring extended_dataset.csv + trend_series.mat up to dataset.csv's vintage.
% Run AFTER build_dataset.m. Extends the two coupled inputs so prepare_estimation_data.m advances the jump-off:
%   au_i10        <- RBA F2 FCMYGBAG10D (10-yr govt bond, quarterly avg)          [in-repo, ABS/RBA per policy]
%   au_employment <- ABS 6202 A84423043C (Employed total, Persons, SA) GROWTH-spliced onto the last level
%                    (growth-splice avoids the FRED->ABS level jump corrupting AENA pi_w)
%   dy_bar (trend_series.dlog_ybar) <- carried forward (trend growth is smooth; full re-run = compute_trend_objects.m)
% Other extended_dataset columns are carried for existing quarters, NaN for new ones (prepare only reads
% au_i10 + au_employment from this file now -- dln_c/dln_ib/pi_w were re-pointed to measured ABS / COE).
clear; clc;
here = fileparts(mfilename('fullpath')); root = fileparts(here);
qk = @(y,q) y*4+q;

D = readtable(fullfile(root,'dataset.csv'));
ddt = datetime(D.date,'InputFormat','yyyy-MM-dd'); K = qk(year(ddt),quarter(ddt)); n = numel(K);

%% ---- extend extended_dataset.csv ----
E = readtable(fullfile(here,'extended_dataset.csv'));
edt = datetime(E.date,'InputFormat','yyyy-MM-dd'); ek = qk(year(edt),quarter(edt));
vars = E.Properties.VariableNames;
New = table(); New.date = cellstr(datestr(ddt,'yyyy-mm-dd'));
for c=2:numel(vars)
    col = nan(n,1);
    for t=1:n, m=find(ek==K(t),1); if ~isempty(m), col(t)=E.(vars{c})(m); end; end
    New.(vars{c}) = col;
end
[f2k,f2v] = rba_f2_10y(here);            % au_i10 (new quarters) <- RBA F2 10-yr
for t=1:n, if isnan(New.au_i10(t)), m=find(f2k==K(t),1); if ~isempty(m), New.au_i10(t)=f2v(m); end; end; end
[e6k,e6v] = abs6202_emp(here);           % au_employment (new quarters) <- ABS 6202, GROWTH-spliced
lg = find(~isnan(New.au_employment),1,'last');
for t=lg+1:n
    m=find(e6k==K(t),1); mp=find(e6k==K(t-1),1);
    if ~isempty(m)&&~isempty(mp), New.au_employment(t)=New.au_employment(t-1)*(e6v(m)/e6v(mp)); end
end
writetable(New, fullfile(here,'extended_dataset.csv'));
fprintf('refresh_vintage: extended_dataset.csv -> %d rows; au_i10 to %s, au_employment to %s\n', n, ...
    datestr(ddt(find(~isnan(New.au_i10),1,'last'))), datestr(ddt(find(~isnan(New.au_employment),1,'last'))));

%% ---- extend trend_series.mat (carry dlog_ybar) ----
S = load(fullfile(here,'trend_series.mat'));
need = ddt(ddt > S.dates(end));
for k=1:numel(need), S.dates(end+1,1)=need(k); S.dlog_ybar(end+1,1)=S.dlog_ybar(end); if isfield(S,'nQ'), S.nQ=numel(S.dates); end; end
save(fullfile(here,'trend_series.mat'),'-struct','S');
fprintf('refresh_vintage: trend_series.dlog_ybar carried to %s (%d obs)\n', datestr(S.dates(end)), numel(S.dlog_ybar));

%% ===== local helpers =====
function [k,v] = rba_f2_10y(here) %#ok<INUSD>
    % au_i10 (new quarters) <- RBA F2 10-yr govt bond, quarterly avg.
    % Now read from the consolidated model-data CSV (single source of truth) via get_series;
    % the quarterly averaging was already done by build_model_data.m (rba_f2 reader), so we just
    % drop padded-NaN quarters and rebuild the year*4+quarter key. (Verified value+key identical
    % to the old inline daily-average read: max|diff|~5e-15, same 53 quarters.)
    [d,x] = get_series('FCMYGBAG10D','Q');
    ok = ~isnan(x); k = year(d(ok))*4 + quarter(d(ok)); v = x(ok);
end
function [k,v] = abs6202_emp(here) %#ok<INUSD>
    % au_employment (new quarters) <- ABS 6202 A84423043C Employed total ; Persons ; SA (thousands),
    % monthly averaged to quarterly. From the consolidated CSV via get_series (build_model_data.m
    % absxlsx reader already averaged monthly->Q); drop padded-NaN quarters, rebuild the quarter key.
    % (Verified value+key identical to the old inline xlsx col-3 read: max|diff|~3e-11, same 193 quarters.)
    [d,x] = get_series('A84423043C','Q');
    ok = ~isnan(x); k = year(d(ok))*4 + quarter(d(ok)); v = x(ok);
end
