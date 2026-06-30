% build_dataset.m -- REBUILD dataset.csv (the E-SAT core observables) from PUBLIC sources.
%
% Replaces the hand-uploaded dataset.csv (commit 8941e6e "Add files via upload"; gitignored) with a
% reproducible build, so the file can be refreshed to any quarter with one command.
%
% COLUMNS  (date, au_ygap, au_pi, au_irate, us_ygap, us_pi, au_irate_bar, au_pi_bar, us_pi_bar, i_bar, pi_bar_au, pi_bar_us)
%   au_ygap   = HP(1600) output gap on ABS real GDP   [A2304402X, abs_5206_vol.csv col 124, SA chain vol]
%   au_pi     = q/q % of ABS 6401 All-groups CPI             [INDEX 10001, REGION 50, abs_6401_cpi_components.csv]
%   au_irate  = quarterly-average RBA cash rate / 4          [RBA F1.1 FIRMMCRT; fetched, else carried+extended]
%   us_ygap   = 100*(US GDP / CBO potential - 1)             [FRED GDPC1 / GDPPOT; needs FRED_API_KEY, else carried]
%   us_pi     = q/q % of US CPI                              [FRED CPIAUCSL;       needs FRED_API_KEY, else carried]
%   *_bar     = anchors: au_pi_bar=pi_bar_au=0.625 (2.5%/yr), us_pi_bar=pi_bar_us=0.5 (2%/yr), i_bar=1.0490 (const),
%               au_irate_bar = HP-trend(au_irate, lambda=1600) neutral-rate path.
%
% USAGE:  matlab -batch "cd data; build_dataset"            (writes data/../dataset.csv)
%         set env FRED_API_KEY for current US data (free: fred.stlouisfed.org/docs/api/api_key.html);
%         without it the US columns are carried forward from the existing dataset.csv (so the common sample
%         stays bound by the last US quarter -- the AU columns still rebuild/extend from ABS).
%
% NB the HP au_ygap differs from the original hand-built gap (different method). For FORECASTING (the
% residual-replay jump-off) that is fine; for RE-ESTIMATION the gap-method change shifts coefficients.
% Original recoverable: git show 7995ce7^:dataset.csv > dataset.csv.

clear; clc;
here   = fileparts(mfilename('fullpath'));          % .../data
root   = fileparts(here);
addpath(fullfile(here,'pac_blocks','matlab_io'));   % load_abs_csv_col
qkey   = @(y,q) y*4 + q;                             % integer quarter key

%% ---- 0. existing dataset.csv (base scaffold + fallback for US / cash) ----
old = readtable(fullfile(root,'dataset.csv'));
old_dt = datetime(old.date,'InputFormat','yyyy-MM-dd');
old_k  = qkey(year(old_dt), quarter(old_dt));

%% ---- 1. au_ygap : HP(1600) output gap on ABS real GDP --------------------
[yq_g, gdp] = load_abs_csv_col(fullfile(here,'abs_rba','abs_5206_vol.csv'), 124);   % A2304402X, asserts SA
ok = ~isnan(gdp); yq_g = yq_g(ok); gdp = gdp(ok);
y   = 100*log(gdp);
gap = y - hp1600(y);     % HP(1600) output gap (%). NB two-sided HP is END-POINT-BIASED -> the jump-off
                         % quarter's gap is small/uncertain and revises as more GDP arrive (the trade-off
                         % vs Hamilton, which is end-point-robust but runs deep -> over-aggressive catch-up).

%% ---- 2. au_pi : q/q % of ABS 6401 All-groups CPI -------------------------
C = readtable(fullfile(here,'abs_6401_cpi_components.csv'));
isAll = C.INDEX==10001 & C.REGION==50 & C.MEASURE==1;        % All groups, weighted-avg 8 capitals, index
ctp = string(C.TIME_PERIOD(isAll)); cv = C.OBS_VALUE(isAll);
ck  = nan(numel(ctp),1);
for i=1:numel(ctp), s=char(ctp(i)); ck(i)=qkey(str2double(s(1:4)), str2double(s(7))); end
[ck,si]=sort(ck); cv=cv(si);
au_pi_k = ck(2:end);  au_pi_v = diff(log(cv))*100;          % q/q % on quarter-key au_pi_k

%% ---- 3. au_irate : RBA cash rate /4 (fetch F1.1, else carry+extend) ------
[ir_k, ir_v] = fetch_rba_cash(qkey);                        % quarter-key, quarterly cash rate %/yr (or [] on fail)
if isempty(ir_k)
    warning('build_dataset:rba','RBA cash-rate fetch failed -> carrying au_irate from existing dataset.csv.');
    ir_k = old_k; ir_v = old.au_irate*4;                    % old au_irate = cash/4 -> back to %/yr
end

%% ---- 4. us_ygap, us_pi : FRED (key) else carry from existing -------------
key = getenv('FRED_API_KEY');
[usg_k, usg_v, usp_k, usp_v] = deal([]);
if ~isempty(key)
    try
        [gdc_k,gdc] = fred_series('GDPC1',  key, qkey);     % US real GDP (quarterly)
        [pot_k,pot] = fred_series('GDPPOT', key, qkey);     % CBO potential (quarterly)
        [cpi_k,cpi] = fred_series('CPIAUCSL',key,qkey,true);% US CPI (monthly -> quarterly avg)
        [ck2,ia,ib] = intersect(gdc_k,pot_k);
        usg_k = ck2; usg_v = 100*(gdc(ia)./pot(ib) - 1);
        usp_k = cpi_k(2:end); usp_v = diff(log(cpi))*100;
    catch ME
        warning('build_dataset:fred','FRED fetch failed (%s) -> carrying US from existing.', ME.message);
    end
end
if isempty(usg_k), usg_k = old_k; usg_v = old.us_ygap; end
if isempty(usp_k), usp_k = old_k; usp_v = old.us_pi;   end

%% ---- 5. master quarterly grid 1993Q1 -> latest, assemble ----------------
last_k = max([au_pi_k(end), yq_g(end)]);                    % extend AU as far as ABS allows
first_dt = datetime(1993,1,1);
ndt = (last_k - qkey(1993,1)) + 1;
dt  = first_dt + calquarters(0:ndt-1);
K   = qkey(year(dt), quarter(dt));
pick = @(kk,vv) arrayfun(@(t) localpick(kk,vv,K(t)), (1:ndt)');

au_ygap  = pick(yq_g,   gap);
au_pi    = pick(au_pi_k, au_pi_v);
au_irate = pick(ir_k,   ir_v) / 4;                          % %/yr -> quarterly
us_ygap  = pick(usg_k,  usg_v);
us_pi    = pick(usp_k,  usp_v);

% trend / anchor columns
au_pi_bar = repmat(0.625,ndt,1); pi_bar_au = au_pi_bar;
us_pi_bar = repmat(0.5,  ndt,1); pi_bar_us = us_pi_bar;
i_bar     = repmat(1.04905048673115,ndt,1);
au_irate_bar = hp1600(au_irate);                            % neutral-rate trend (HP lambda=1600)

%% ---- 6. write dataset.csv -----------------------------------------------
T = table(cellstr(datestr(dt,'yyyy-mm-dd')), au_ygap, au_pi, au_irate, us_ygap, us_pi, ...
          au_irate_bar, au_pi_bar, us_pi_bar, i_bar, pi_bar_au, pi_bar_us, ...
   'VariableNames', {'date','au_ygap','au_pi','au_irate','us_ygap','us_pi', ...
          'au_irate_bar','au_pi_bar','us_pi_bar','i_bar','pi_bar_au','pi_bar_us'});
outf = fullfile(root,'dataset.csv');
writetable(T, outf);
fprintf('build_dataset: wrote %s  (%d quarters, %s .. %s)\n', outf, ndt, datestr(dt(1)), datestr(dt(end)));

% diff vs original au_ygap (Hamilton vs hand-built), sanity
[~,ia,ib] = intersect(K, old_k);
d = au_ygap(ia) - old.au_ygap(ib);
fprintf('  au_ygap (HP) vs original: corr %.3f, mean|diff| %.3f pp, latest-common new %.2f vs old %.2f\n', ...
    corr(au_ygap(ia),old.au_ygap(ib),'rows','complete'), mean(abs(d),'omitnan'), au_ygap(ia(end)), old.au_ygap(ib(end)));
nUS = sum(~isnan(us_ygap)); fprintf('  US columns present to obs %d (%s)%s\n', nUS, datestr(dt(find(~isnan(us_ygap),1,'last'))), ...
    isempty(getenv('FRED_API_KEY'))*' [carried; set FRED_API_KEY for current US]');

%% ===================== local functions =====================
function L = lagm(x,k), L=[nan(k,1); x(1:end-k)]; end
function v = localpick(kk,vv,target), ix=find(kk==target,1); if isempty(ix), v=NaN; else, v=vv(ix); end; end

function tr = hp1600(x)                                     % two-sided HP filter, lambda=1600 (NaN-safe)
    g=~isnan(x); xg=x(g); n=numel(xg); I=speye(n);
    D=spdiags(ones(n-2,1)*[1 -2 1],0:2,n-2,n);
    tg=(I+1600*(D'*D))\xg; tr=nan(size(x)); tr(g)=tg;
end

function [k,v] = fetch_rba_cash(qkey)                       % RBA F1.1 cash-rate target -> quarterly %/yr
    k=[]; v=[];
    try
        url='https://www.rba.gov.au/statistics/tables/csv/f1.1-data.csv';
        raw=webread(url,weboptions('Timeout',30,'ContentType','text'));
        lines=strsplit(raw,'\n');
        hdr=find(contains(lines,'FIRMMCRT'),1);             % series-ID row
        col=find(strcmp(strtrim(split(lines{hdr},',')),'FIRMMCRT'),1);
        d=[]; x=[];
        for i=hdr+1:numel(lines)
            f=split(lines{i},','); if numel(f)<col, continue; end
            ds=strtrim(f{1}); xx=str2double(strtrim(f{col}));   % RBA F1.1 = MONTHLY, dd/MM/yyyy
            if isempty(ds)||isnan(xx), continue; end             % FIRMMCRT blank pre-1990
            try dd=datetime(ds,'InputFormat','dd/MM/yyyy'); catch, continue; end
            if isnat(dd), continue; end
            d(end+1,1)=qkey(year(dd),quarter(dd)); x(end+1,1)=xx; %#ok
        end
        uk=unique(d); k=uk; v=arrayfun(@(q) mean(x(d==q),'omitnan'), uk);  % quarterly average
    catch, k=[]; v=[]; end
end

function [k,v] = fred_series(id,key,qkey,monthly)           % FRED observations -> quarter-key, value
    if nargin<4, monthly=false; end
    url=sprintf('https://api.stlouisfed.org/fred/series/observations?series_id=%s&api_key=%s&file_type=json&observation_start=1989-01-01',id,key);
    s=webread(url,weboptions('Timeout',30));
    o=s.observations; d=datetime({o.date},'InputFormat','yyyy-MM-dd'); x=str2double({o.value});
    g=~isnan(x); d=d(g); x=x(g); kk=qkey(year(d),quarter(d));
    uk=unique(kk); k=uk(:); v=arrayfun(@(q) mean(x(kk==q),'omitnan'), uk)';  % quarterly avg (monthly->Q)
    v=v(:);
end
