%% estimate_prop_income_commodity.m — Option A (ToT income channel)
%% Estimate the loading of the household PROPERTY-income gap on the commodity
%% export-price gap, to calibrate alpha_prop_com in prop_H_real_gap.
%% Sources (ABS): 5206 Table 20 household income account (property income receivable),
%% 5206 IPD (consumption deflator), 6457 ITPI export price index (ores+coal).
%%
%% Raw ABS reads are sourced via get_series() (the consolidated model_data CSVs, the
%% single source of truth); see data/model_data_manifest.csv. The original inline
%% xlsread(abs_5206_household_income) also drove a candidate-label DIAGNOSTIC print
%% (needs the sheet's full description rows, which get_series does not carry) and an
%% ID-fallback that never triggered because the property-income series A85125535L is
%% always present — both are dropped; the picked series id is unchanged (A85125535L).
clear; clc;
here = fileparts(mfilename('fullpath'));
if isempty(which('get_series')), addpath(here); end

% Property income receivable by households (ABS 5206 T20, A85125535L per prepare_household_income.m).
propid = "A85125535L";
[dP, PROPq] = get_series(char(propid));
qkP  = year(dP)*4 + quarter(dP);
fprintf('\nUsing PROPERTY income series: %s\n', propid);

% The source xlsx has one row per available quarter (1959Q3..); rebuild that quarter
% grid + its end-of-quarter (month 3/6/9/12, day 1) date stamp used downstream.
qgrid = qkP(isfinite(PROPq));
yv = floor((qgrid-1)/4); qv = qgrid - 4*yv;
dn = datenum(yv, qv*3, 1);
PROP = PROPq(isfinite(PROPq));

% consumption deflator A2303940R (ABS 5206 IPD), aligned onto the income quarter grid
[dC, pCq] = get_series('A2303940R');
qkC = year(dC)*4 + quarter(dC);
[tfC, locC] = ismember(qgrid, qkC); pC = nan(numel(qgrid),1); pC(tfC) = pCq(locC(tfC));
m = min(numel(pC), numel(PROP)); PROP=PROP(1:m); pC=pC(1:m); dn=dn(1:m);

% real property income, log, HP gap (lambda=1600)
realprop = PROP ./ pC;
lp = log(realprop); good = isfinite(lp);
hpgap = @(x) x - hptrend(x, 1600);
gp = nan(size(lp)); gp(good) = hpgap(lp(good));

% commodity export price (ABS 6457 ITPI exports ores+coal). The raw csv stacks the two
% ITPI_EXP indices (8093751 then 8093745); reconstruct that exact two-block OBS_VALUE /
% TIME_PERIOD ordering so the HP filter (run over the concatenation) is bit-identical.
[d51,v51] = get_series('x8093751'); ok51=isfinite(v51); [d51,s51]=sort(d51(ok51)); v51=v51(ok51); v51=v51(s51);
[d45,v45] = get_series('x8093745'); ok45=isfinite(v45); [d45,s45]=sort(d45(ok45)); v45=v45(ok45); v45=v45(s45);
cp     = [v51; v45];
cdates = [compose("%d-Q%d", year(d51), quarter(d51)); compose("%d-Q%d", year(d45), quarter(d45))];   % 'YYYY-Qn'
cdn = nan(numel(cdates),1);
for i=1:numel(cdates)
    s=string(cdates(i)); yq=split(s,'-Q'); y=str2double(yq(1)); q=str2double(yq(2));
    cdn(i)=datenum(y, (q-1)*3+2, 1);
end
lcp = log(cp); cgap_full = lcp - hptrend(lcp,1600);

% align commodity gap to the income dates (nearest quarter)
cgap = nan(size(dn));
for i=1:numel(dn)
    [d,k]=min(abs(cdn - dn(i))); if d < 50, cgap(i)=cgap_full(k); end
end

% regression: prop-income gap on commodity gap (+ lag), sample with both finite
y = gp; X = [cgap, [nan;cgap(1:end-1)]];
ok = isfinite(y) & all(isfinite(X),2);
fprintf('estimation sample n = %d (%s..%s)\n', sum(ok), datestr(min(dn(ok)),'yyyy-mm'), datestr(max(dn(ok)),'yyyy-mm'));
Xr = [ones(sum(ok),1), X(ok,:)]; yr = y(ok);
b = Xr\yr; e = yr-Xr*b; s2 = (e'*e)/(numel(yr)-size(Xr,2));
se = sqrt(diag(s2*inv(Xr'*Xr))); t = b./se;
fprintf('\n  prop_gap = %.4f + %.4f*cgap(t=%.2f) + %.4f*cgap(-1)(t=%.2f)   R2=%.3f\n', ...
    b(1), b(2), t(2), b(3), t(3), 1 - (e'*e)/sum((yr-mean(yr)).^2));
fprintf('  sum commodity loading = %.4f  (elasticity of real property income to commodity price)\n', b(2)+b(3));
fprintf('  std(prop gap)=%.3f  std(cgap)=%.3f\n', std(yr), std(X(ok,1)));

function tr = hptrend(x,lam)
  n=numel(x); I=speye(n); D=spdiags(ones(n-2,1)*[1 -2 1],0:2,n-2,n);
  tr=(I+lam*(D'*D))\x;
end
