%% estimate_prop_income_commodity.m — Option A (ToT income channel)
%% Estimate the loading of the household PROPERTY-income gap on the commodity
%% export-price gap, to calibrate alpha_prop_com in prop_H_real_gap.
%% Sources (ABS): 5206 Table 20 household income account (property income receivable),
%% 5206 IPD (consumption deflator), 6457 ITPI export price index (ores+coal).
clear; clc;
dataroot = fileparts(mfilename('fullpath'));
hi_xlsx  = fullfile(dataroot, 'abs_rba', 'abs_5206_household_income.xlsx');
ipd_xlsx = fullfile(dataroot, 'abs_rba', 'abs_5206_ipd.xlsx');

[~,~,raw] = xlsread(hi_xlsx, 'Data1');
ids   = string(raw(10, 2:end));
% find the description row (contains text labels, not the ID row)
desc = strings(1, numel(ids));
for r = 1:9
    rr = string(raw(r, 2:end));
    if sum(strlength(rr) > 4) > numel(rr)/2, desc = rr; break; end
end
fprintf('--- candidate income series (label | ID) ---\n');
for j = 1:numel(ids)
    lj = lower(desc(j));
    if contains(lj,'property') || contains(lj,'operating surplus') || contains(lj,'mixed income') || contains(lj,'dividend') || contains(lj,'disposable')
        fprintf('  col%-3d %-12s | %s\n', j, ids(j), desc(j));
    end
end

% dates
dates_raw = raw(11:end,1); n = numel(dates_raw);
dn = nan(n,1);
for i=1:n
    v=dates_raw{i};
    if ischar(v)||isstring(v), dn(i)=datenum(v); elseif isnumeric(v), dn(i)=v+datenum('1900-01-01')-2; end
end
data = cell2mat(raw(11:end,2:end));
pick = @(sid) data(:, find(ids==sid,1));

% Property income receivable by households (ABS 5206 T20). Try known IDs; fall back to label match.
cand = ["A85125535L","A2302889A","A2302916W"];
PROP = []; propid = "";
for c = cand
    v = pick(c); if ~isempty(v), PROP = v; propid = c; break; end
end
if isempty(PROP)
    j = find(contains(lower(desc),'property') & contains(lower(desc),'receiv'), 1);
    if isempty(j), j = find(contains(lower(desc),'property'),1); end
    PROP = data(:,j); propid = ids(j);
end
fprintf('\nUsing PROPERTY income series: %s\n', propid);

% consumption deflator A2303940R (per prepare_household_income.m)
[~,~,ri]=xlsread(ipd_xlsx,'Data1'); iid=string(ri(10,2:end)); idd=cell2mat(ri(11:end,2:end));
pC = idd(:, find(iid=='A2303940R',1));
m = min(numel(pC), numel(PROP)); PROP=PROP(1:m); pC=pC(1:m); dn=dn(1:m);

% real property income, log, HP gap (lambda=1600)
realprop = PROP ./ pC;
lp = log(realprop); good = isfinite(lp);
hpgap = @(x) x - hptrend(x, 1600);
gp = nan(size(lp)); gp(good) = hpgap(lp(good));

% commodity export price (ABS 6457 ITPI exports ores+coal)
T = readtable(fullfile(dataroot,'abs_6457_epi_ores_coal.csv'));
cp = T.OBS_VALUE; cdates = T.TIME_PERIOD;   % 'YYYY-Qn'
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
