% build_model_data.m -- generate the CONSOLIDATED model-data CSVs (the single source of truth) from the raw
% ABS/RBA/FRED sources. Writes data/model_data_quarterly.csv + data/model_data_annual.csv, one column per raw
% series keyed by its canonical ID, so the whole model (estimation + calibration) can be built via get_series()
% with NO ABS/RBA/FRED reads. Thereafter the two CSVs are maintainable BY HAND.
%
% ARCHITECTURE: a MANIFEST (below) lists each series -> {name, freq, reader, file, key}. The generator loops it,
% extracts (dates,vals) with the right reader, aligns to the Q/A grid and writes the CSV. EXTEND = add a row.
% This foundation seeds the core forecast series + the annual capital stock; the remaining ~100 DATA_DICTIONARY
% series are added by appending manifest rows (see build_model_data_manifest below / DATA_DICTIONARY.md).
clear; clc;
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'pac_blocks','matlab_io'));   % load_abs_csv_col
qk = @(y,q) y*4+q;

% ===================== MANIFEST =====================
% {name(canonical/ID), freq 'Q'|'A', reader, file(relative to data/), key}
% readers: 'abscol' key=col index ; 'absid' key=Series-ID (xlsx) ; 'cpi6401' All-groups ; 'nmcvm' ;
%          'coe5206' A2302915V ; 'cap5204' key='chain'|'cp' ; 'colfrom' key=column-name in an existing csv ;
MAN = {
  % --- QUARTERLY: national accounts / prices (raw ABS) ---
  'A2304402X'   'Q' 'abscol'  'abs_rba/abs_5206_vol.csv'  124   % real GDP, $m CVM (SA)
  'A2304081W'   'Q' 'abscol'  'abs_rba/abs_5206_vol.csv'  87    % HH final consumption, $m CVM (SA)
  'CPI_ALLGRP'  'Q' 'cpi6401' 'abs_6401_cpi_components.csv' 10001 % All-groups CPI index (weighted 8 capitals)
  'NM_GFCF_CVM' 'Q' 'nmcvm'   'nonmining_investment_quarterly_cvm.csv' 0   % non-mining GFCF, $m CVM
  'A2302915V'   'Q' 'coe5206' 'abs_rba/abs_5206_household_income.xlsx' 0   % compensation of employees, $m (SA)
  % --- QUARTERLY: labour (raw ABS 6202) ---
  'A84423043C'  'Q' 'absid'   'abs_rba/abs_6202_labour_force.xlsx' 'A84423043C'  % Employed total, Persons, SA ('000)
  % --- QUARTERLY: rate/gap series carried from the current build (RBA/FRED-derived) ---
  'FIRMMCRT'    'Q' 'colfrom' '../dataset.csv'          'au_irate_x4'  % RBA cash-rate target %/yr (= au_irate*4)
  'FCMYGBAG10D' 'Q' 'colfrom' 'extended_dataset.csv'    'au_i10'       % RBA F2 10-yr govt bond, %/yr
  'US_YGAP'     'Q' 'colfrom' '../dataset.csv'          'us_ygap'      % US output gap, % (FRED CBO)
  'US_PI'       'Q' 'colfrom' '../dataset.csv'          'us_pi'        % US CPI inflation, q/q %
  % --- ANNUAL: net capital stock (raw ABS 5204 Tab 63) ---
  'K_TOTAL_CHAIN' 'A' 'cap5204' 'abs_rba/abs_5204_net_capital_stock.xlsx' 'chain'  % ALL-INDUSTRIES net K, chain vol
  'K_TOTAL_CP'    'A' 'cap5204' 'abs_rba/abs_5204_net_capital_stock.xlsx' 'cp'     % ALL-INDUSTRIES net K, current prices
};

% ===================== EXTRACT =====================
Q = struct('k',{{}}, 'n',{{}}, 'v',{{}});  A = Q;   % accumulators (quarter-key/year, name, values)
for r = 1:size(MAN,1)
    nm=MAN{r,1}; fq=MAN{r,2}; rd=MAN{r,3}; fl=fullfile(here,MAN{r,4}); ky=MAN{r,5};
    try
        [kk,vv] = read_one(rd, fl, ky, here, qk);
    catch ME
        fprintf('  SKIP %-14s (%s): %s\n', nm, rd, ME.message); continue;
    end
    if fq=='Q', Q.k{end+1}=kk; Q.n{end+1}=nm; Q.v{end+1}=vv;
    else        A.k{end+1}=kk; A.n{end+1}=nm; A.v{end+1}=vv; end
    fprintf('  ok  %-14s %s  (%d obs)\n', nm, fq, numel(vv));
end
write_csv(fullfile(here,'model_data_quarterly.csv'), Q, 'Q', qk);
write_csv(fullfile(here,'model_data_annual.csv'),    A, 'A', qk);
fprintf('build_model_data: wrote model_data_quarterly.csv (%d series) + model_data_annual.csv (%d series)\n', ...
    numel(Q.n), numel(A.n));

% ===================== readers =====================
function [k,v] = read_one(rd, fl, ky, here, qk)
  switch rd
    case 'abscol'
      [yq,val] = load_abs_csv_col(fl, ky); k=yq; v=val;               % yq already year*4+quarter
    case 'cpi6401'
      C=readtable(fl); m=C.INDEX==ky & C.REGION==50 & C.MEASURE==1;
      tp=string(C.TIME_PERIOD(m)); k=arrayfun(@(s) qk(str2double(extractBefore(s,'-Q')),str2double(extractAfter(s,'-Q'))),tp);
      v=C.OBS_VALUE(m);
    case 'nmcvm'
      T=readtable(fl); d=T.date; if ~isdatetime(d), d=datetime(string(d),'InputFormat','yyyy-MM-dd'); end
      k=qk(year(d),quarter(d)); v=T.nm_gfcf_cvm_q;
    case 'coe5206'
      [~,~,h]=xlsread(fl,'Data1'); ids=string(h(10,2:end)); dat=cell2mat(h(11:end,2:end)); dr=h(11:end,1);
      dn=nan(numel(dr),1); for i=1:numel(dr), d=dr{i}; if ischar(d)||isstring(d), dn(i)=datenum(d); elseif isnumeric(d)&&~isempty(d), dn(i)=d+datenum('1900-01-01')-2; end; end
      dt=datetime(dn,'ConvertFrom','datenum'); k=qk(year(dt),quarter(dt)); v=dat(:,ids=="A2302915V");
    case 'absid'
      [~,~,h]=xlsread(fl,'Data1'); ids=string(h(10,2:end)); dr=h(11:end,1);
      dn=nan(numel(dr),1); for i=1:numel(dr), d=dr{i}; if isnumeric(d)&&~isempty(d)&&~isnan(d), dn(i)=datenum(datetime(d,'ConvertFrom','excel')); elseif ischar(d)||isstring(d), dn(i)=datenum(d); end; end
      dt=datetime(dn,'ConvertFrom','datenum'); col=find(ids==string(ky),1)+1;
      vraw=h(11:end,col); vv=nan(numel(vraw),1); for i=1:numel(vraw), x=vraw{i}; if isnumeric(x)&&~isempty(x), vv(i)=x; end; end
      kk=qk(year(dt),quarter(dt)); ok=~isnan(kk)&~isnan(vv); kk=kk(ok); vv=vv(ok);
      u=unique(kk); k=u; v=arrayfun(@(q) mean(vv(kk==q),'omitnan'),u);   % monthly -> quarterly avg
    case 'cap5204'
      k=cap5204_read(fl, ky);  v=k.v; k=k.k;
    case 'colfrom'
      T=readtable(fl);
      if strcmp(ky,'au_irate_x4'), col=T.au_irate*4; else, col=T.(ky); end
      d=datetime(T.date,'InputFormat','yyyy-MM-dd'); k=qk(year(d),quarter(d)); v=col;
    otherwise, error('unknown reader %s', rd);
  end
  k=k(:); v=v(:);
end

function out = cap5204_read(fl, which)   % ABS 5204 net capital stock (Data1: chain block cols ~2-113, CP block ~114-226)
  [~,~,h]=xlsread(fl,'Data1');
  jj=113; if strcmp(which,'cp'), jj=226; end     % ALL-INDUSTRIES total: 113 chain / 226 current-prices (per prepare_supply_data.m)
  assert(contains(string(h{1,jj}),'ALL INDUSTRIES'), 'cap5204: col %d is "%s", expected ALL INDUSTRIES', jj, string(h{1,jj}));
  dr=h(11:end,1); vr=h(11:end,jj); n=numel(dr); yr=nan(n,1); vv=nan(n,1);
  for i=1:n
    d=dr{i}; if isnumeric(d)&&~isempty(d)&&~isnan(d), yr(i)=year(datetime(d,'ConvertFrom','excel')); elseif ischar(d)||isstring(d), yr(i)=year(datetime(d)); end
    x=vr{i}; if isnumeric(x)&&~isempty(x), vv(i)=x; end
  end
  ok=~isnan(yr)&~isnan(vv); out.k=yr(ok); out.v=vv(ok);
end

function write_csv(path, S, fq, qk)   %#ok<INUSD>
  if isempty(S.n), return; end
  allk = unique(vertcat(S.k{:}));
  if fq=='Q', dt = datetime(1900,1,1)+calmonths(3*((allk-qk(1900,1))));   % quarter key -> date
  else,       dt = datetime(allk,1,1); end
  T = table(); T.date = cellstr(datestr(dt,'yyyy-mm-dd'));
  for i=1:numel(S.n)
      col = nan(numel(allk),1); [tf,loc]=ismember(allk, S.k{i}); col(tf)=S.v{i}(loc(tf));
      T.(S.n{i}) = col;
  end
  writetable(T, path);
end
