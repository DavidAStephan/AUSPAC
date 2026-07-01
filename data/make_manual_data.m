% make_manual_data.m -- generate a PRE-FILLED manual data workbook from the current sources.
% Produces data/manual_data_quarterly.csv holding the RAW source series the forecast pipeline consumes,
% so it can be maintained BY HAND (paste each new quarter) instead of fetching ABS/RBA/FRED. Run once to
% create the template; thereafter edit the CSV directly and forecast in manual mode (AUSPAC_MANUAL_CSV=...).
%
% Columns (units = the level the pipeline transforms; see the data dictionary printed at the end):
%   au_gdp_cvm            ABS 5206 A2304402X  real GDP, $m CVM         -> au_ygap (HP gap) + dy_bar
%   au_cpi               ABS 6401 all-groups index (10001)             -> au_pi (q/q %)
%   au_cash_rate          RBA F1.1 FIRMMCRT cash target, %/yr          -> au_irate (/4)
%   us_ygap              US output gap, % (CBO: 100*(GDPC1/GDPPOT-1))  -> us_ygap (direct)
%   us_pi                US CPI inflation, q/q %                        -> us_pi (direct)
%   au_10y               RBA F2 FCMYGBAG10D 10-yr bond, %/yr           -> au_i10 (/4)
%   au_employment         ABS 6202 A84423043C Employed total SA, '000   -> au_employment (AENA denom)
%   au_consumption_cvm    ABS 5206 A2304081W HH FCE, $m CVM            -> dln_c (q/q %)
%   au_nm_investment_cvm  non-mining GFCF CVM, $m                       -> dln_ib (q/q %)
%   au_coe               ABS 5206 A2302915V compensation of employees, $m -> AENA numerator (pi_w)
clear; clc;
here = fileparts(mfilename('fullpath')); root = fileparts(here);
addpath(fullfile(here,'pac_blocks','matlab_io'));
qk = @(y,q) y*4+q;

% master quarterly grid from the current dataset.csv vintage
D = readtable(fullfile(root,'dataset.csv')); dt = datetime(D.date,'InputFormat','yyyy-MM-dd');
K = qk(year(dt),quarter(dt)); n = numel(dt);
pick = @(kk,vv) arrayfun(@(t) locpick(kk,vv,K(t)), (1:n)');

% -- raw AU levels from in-repo ABS --
[gk,gv] = load_abs_csv_col(fullfile(here,'abs_rba','abs_5206_vol.csv'),124);  au_gdp_cvm = pick(gk,gv);
[ck,cvv]= load_abs_csv_col(fullfile(here,'abs_rba','abs_5206_vol.csv'),87);   au_consumption_cvm = pick(ck,cvv);
C = readtable(fullfile(here,'abs_6401_cpi_components.csv')); iA = C.INDEX==10001 & C.REGION==50 & C.MEASURE==1;
ctp=string(C.TIME_PERIOD(iA)); cpk=arrayfun(@(s) qk(str2double(extractBefore(s,'-Q')),str2double(extractAfter(s,'-Q'))), ctp);
au_cpi = pick(cpk, C.OBS_VALUE(iA));
NM = readtable(fullfile(here,'nonmining_investment_quarterly_cvm.csv'));
nmd = NM.date; if ~isdatetime(nmd), nmd=datetime(string(nmd),'InputFormat','yyyy-MM-dd'); end
au_nm_investment_cvm = pick(qk(year(nmd),quarter(nmd)), NM.nm_gfcf_cvm_q);
[~,~,hi]=xlsread(fullfile(here,'abs_rba','abs_5206_household_income.xlsx'),'Data1');
ids=string(hi(10,2:end)); dat=cell2mat(hi(11:end,2:end)); dr=hi(11:end,1);
dn=nan(numel(dr),1); for i=1:numel(dr), d=dr{i}; if ischar(d)||isstring(d), dn(i)=datenum(d); elseif isnumeric(d)&&~isempty(d), dn(i)=d+datenum('1900-01-01')-2; end; end
hdt=datetime(dn,'ConvertFrom','datenum'); au_coe = pick(qk(year(hdt),quarter(hdt)), dat(:,ids=="A2302915V"));

% -- rate/gap series from the current dataset.csv + extended_dataset.csv build --
au_cash_rate = D.au_irate*4;  us_ygap = D.us_ygap;  us_pi = D.us_pi;
E = readtable(fullfile(here,'extended_dataset.csv')); edt=datetime(E.date,'InputFormat','yyyy-MM-dd'); ek=qk(year(edt),quarter(edt));
au_10y = pick(ek, E.au_i10);  au_employment = pick(ek, E.au_employment);

T = table(cellstr(datestr(dt,'yyyy-mm-dd')), au_gdp_cvm, au_cpi, au_cash_rate, us_ygap, us_pi, ...
          au_10y, au_employment, au_consumption_cvm, au_nm_investment_cvm, au_coe, ...
   'VariableNames',{'date','au_gdp_cvm','au_cpi','au_cash_rate','us_ygap','us_pi', ...
          'au_10y','au_employment','au_consumption_cvm','au_nm_investment_cvm','au_coe'});
writetable(T, fullfile(here,'manual_data_quarterly.csv'));
fprintf('make_manual_data: wrote manual_data_quarterly.csv (%d quarters, %s .. %s, %d series)\n', ...
    n, datestr(dt(1)), datestr(dt(end)), width(T)-1);
last = @(x) find(~isnan(x),1,'last');
fprintf('  latest non-NaN: gdp %s, cpi %s, cash %s, us_ygap %s, 10y %s, emp %s, cons %s, nm_inv %s, coe %s\n', ...
    datestr(dt(last(au_gdp_cvm))), datestr(dt(last(au_cpi))), datestr(dt(last(au_cash_rate))), datestr(dt(last(us_ygap))), ...
    datestr(dt(last(au_10y))), datestr(dt(last(au_employment))), datestr(dt(last(au_consumption_cvm))), ...
    datestr(dt(last(au_nm_investment_cvm))), datestr(dt(last(au_coe))));

function v = locpick(kk,vv,tgt), ix=find(kk==tgt,1); if isempty(ix), v=NaN; else, v=vv(ix); end; end
