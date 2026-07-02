% build_model_data.m -- generate the CONSOLIDATED model-data CSVs (single source of truth) from the raw
% ABS/RBA/FRED sources, driven by data/model_data_manifest.csv. Writes model_data_quarterly.csv +
% model_data_annual.csv, one column per raw series (canonical name), so the whole model (estimation +
% calibration + intermediate builders) can read via get_series() with NO ABS/RBA/FRED reads. Then the two
% CSVs are maintainable BY HAND. EXTEND = add a manifest row. (Monthly/semi-annual series are averaged to Q.)
clear; clc;
global AUSPAC_MODELDATA_RAW; AUSPAC_MODELDATA_RAW = true;   % this script BUILDS the CSVs -> readers must read raw
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'pac_blocks','matlab_io'));
qk = @(y,q) y*4+q;
MAN = readtable(fullfile(here,'model_data_manifest.csv'), 'TextType','string','Delimiter',',');
for c=string(MAN.Properties.VariableNames), v=MAN.(c); if isstring(v), v(ismissing(v))=""; MAN.(c)=v; end; end  % empty keys OK

Q = struct('k',{{}},'n',{{}},'v',{{}}); A = Q; nok=0; nskip=0;
for r = 1:height(MAN)
    nm=char(MAN.name(r)); fq=char(MAN.freq(r)); rd=char(MAN.reader(r));
    fl=fullfile(here, char(MAN.file(r))); ky=char(MAN.key(r));
    try
        [kk,vv,freq2] = read_series(rd, fl, ky, qk);
        if ~isempty(freq2), fq=freq2; end
        if isempty(kk)||all(isnan(vv)), error('empty/all-NaN'); end
    catch ME
        fprintf('  SKIP %-16s %-11s %s\n', nm, rd, ME.message); nskip=nskip+1; continue;
    end
    if upper(fq(1))=='A', A.k{end+1}=kk; A.n{end+1}=nm; A.v{end+1}=vv;
    else                  Q.k{end+1}=kk; Q.n{end+1}=nm; Q.v{end+1}=vv; end
    nok=nok+1;
end
write_csv(fullfile(here,'model_data_quarterly.csv'), Q, 'Q', qk);
write_csv(fullfile(here,'model_data_annual.csv'),    A, 'A', qk);
fprintf('build_model_data: %d/%d series ok (%d skipped) -> quarterly %d, annual %d\n', nok, height(MAN), nskip, numel(Q.n), numel(A.n));

% ===================== reader dispatch =====================
function [k,v,fq] = read_series(rd, fl, ky, qk)
  fq='';
  switch rd
    case 'abscol'
      try   [k,v] = load_abs_csv_col(fl, str2double(ky));      % ABS wide csv, 1-based col; k=year*4+quarter
      catch, [k,v] = load_abs_csv_col(fl, str2double(ky), false); end  % allow non-SA cols (e.g. 6416 rppi)
    case 'sdmx_index'
      T=readtable(fl,'TextType','string'); vn0=T.Properties.VariableNames;
      kk=string(ky); sec="";                                  % compound key 'INDEX;SECTOR=n' (WPI sector file)
      if contains(kk,"SECTOR="), sec=erase(extractAfter(kk,"SECTOR="),";"); kk=strtrim(extractBefore(kk+";",";")); end
      if ismember('INDEX',vn0), m = string(T.INDEX)==kk;
      else, m = true(height(T),1); end
      if sec~="" && ismember('SECTOR',vn0), m = m & string(T.SECTOR)==sec; end
      if ismember('REGION',T.Properties.VariableNames)
        reg = T.REGION;                                        % REGION may be numeric (6401: 50) or text (3101 ERP: "AUS")
        if isnumeric(reg), m = m & (reg==50 | isnan(reg));
        else, rs=string(reg); keep=(rs=="50")|(rs=="AUS"); if ~any(keep), keep=true(height(T),1); end; m = m & keep; end
      end
      [k,v]=tp_to_qk(T.TIME_PERIOD(m), T.OBS_VALUE(m), qk);
    case 'sdmx_measure'
      T=readtable(fl,'TextType','string'); kk=string(ky); ind="";           % optional compound 'MEASURE;IND=xxx'
      if contains(kk,"IND="), ind=erase(extractAfter(kk,"IND="),";"); kk=strtrim(extractBefore(kk+";",";")); end
      m = string(T.MEASURE)==kk;
      if ind~=""                                                            % filter LABOURACCT_IND (fallback INDUSTRY)
        if ismember('LABOURACCT_IND',T.Properties.VariableNames), m = m & string(T.LABOURACCT_IND)==ind;
        elseif ismember('INDUSTRY',T.Properties.VariableNames),    m = m & string(T.INDUSTRY)==ind; end
      end
      [k,v]=tp_to_qk(T.TIME_PERIOD(m), T.OBS_VALUE(m), qk);
    case 'sdmx_measure_sum'                                               % MEASURE==key, SUM OBS_VALUE across the stacked industry rows per quarter (nmk O+P+Q)
      T=readtable(fl,'TextType','string'); m = string(T.MEASURE)==string(ky);
      [k,v]=tp_to_qk(T.TIME_PERIOD(m), T.OBS_VALUE(m), qk);
      [u,~,ic]=unique(k); v=accumarray(ic, v, [], @(x) sum(x,'omitnan')); k=u;
    case 'sdmx_ind'
      T=readtable(fl,'TextType','string'); m = string(T.INDUSTRY)==string(ky);  % ABS SDMX keyed on INDUSTRY (6345 WPI: B / TOT)
      [k,v]=tp_to_qk(T.TIME_PERIOD(m), T.OBS_VALUE(m), qk);
    case 'cap5204'
      [k,v]=cap5204(fl, ky); fq='A';
    case 'fredcsv'
      T=readtable(fl); d=T{:,1}; if ~isdatetime(d), d=datetime(string(d)); end
      k=qk(year(d),quarter(d)); v=T{:,2}; [k,v]=qavg(k,v,qk);
    case 'rba_f2'
      n=str2double(ky); if isnan(n), [k,v]=rba_daily(fl, ky, qk); else, [k,v]=rba_daily(fl, n, qk); end  % key = col index OR Series-ID
    case 'rba_col'
      [k,v]=rba_daily(fl, ky, qk);                             % ky = header substring
    case 'rba_i02'
      [~,~,raw]=xlsread(fl,'Data');                            % key = Series-ID (row 11); empty -> col 2 (GRCPAIAD)
      if isempty(ky), jc=2; else, ids=string(raw(11,:)); jc=find(ids==string(ky),1); if isempty(jc), error('series "%s" not found', ky); end; end
      dd=raw(11:end,1); vv=raw(11:end,jc);
      dn=nan(numel(dd),1); x=nan(numel(vv),1);
      for i=1:numel(dd), a=dd{i}; if isnumeric(a)&&~isempty(a)&&~isnan(a), dn(i)=datenum(datetime(a,'ConvertFrom','excel')); elseif ischar(a)||isstring(a), try dn(i)=datenum(datetime(a)); catch, end; end; b=vv{i}; if isnumeric(b)&&~isempty(b), x(i)=b; end; end
      dt=datetime(dn,'ConvertFrom','datenum'); k=qk(year(dt),quarter(dt)); [k,v]=qavg(k,x,qk);
    case 'csvcol'
      T=readtable(fl,'TextType','string'); vn=T.Properties.VariableNames;
      dc=vn{find(contains(lower(vn),{'date','time','period'}),1)};
      d=T.(dc); if ~isdatetime(d), d=datetime(string(d)); end
      col=vn{find(strcmpi(vn,ky) | contains(lower(vn),lower(ky)),1)};
      k=qk(year(d),quarter(d)); v=T.(col);
    case 'absxlsx'
      [k,v,fq]=absxlsx(fl, ky, qk);
    case 'twi_splice'                                          % RBA F11 TWI: splice pre-2009 (col 15) + current (col 3), q-avg
      d0=fileparts(fl);                                        % both .xls live in the same dir as the manifest file
      Ta=readtable(fullfile(d0,'rba_f11_pre2009.xls'),'Sheet','Data','VariableNamingRule','preserve');
      Tb=readtable(fullfile(d0,'rba_f11_exchange.xls'),'Sheet','Data','VariableNamingRule','preserve');
      dts=f11_dates([Ta{:,1}; Tb{:,1}]); tm=f11_vals([Ta{:,15}; Tb{:,3}]);
      m=~isnat(dts)&~isnan(tm); dts=dts(m); tm=tm(m);
      k=qk(year(dts),quarter(dts)); [k,v]=qavg(k,tm,qk);       % monthly -> quarterly mean (== accum_q in prepare_trade_price_data)
    otherwise, error('reader %s not implemented', rd);
  end
  k=k(:); v=double(v(:));
end

function d=f11_dates(raw)                                      % RBA F11 date col: datetime, or cell of datetime/'MMM-yyyy'
  if isdatetime(raw), d=raw; return; end
  d=NaT(numel(raw),1);
  for i=1:numel(raw)
    v=raw{i};
    if isdatetime(v), d(i)=v;
    elseif ischar(v)||isstring(v)
      dd=datetime(v); if isnat(dd), dd=datetime(v,'InputFormat','MMM-yyyy'); end
      d(i)=dd;
    end
  end
end
function x=f11_vals(raw)                                       % RBA F11 value col: numeric, or cell of numeric/char
  if iscell(raw)
    x=NaN(numel(raw),1);
    for i=1:numel(raw), v=raw{i};
      if isnumeric(v), x(i)=v; elseif ischar(v)||isstring(v), x(i)=str2double(v); end
    end
  else, x=raw; end
end

function [k,v]=tp_to_qk(tp, val, qk)                          % SDMX TIME_PERIOD 'YYYY-Qn' -> quarter key
  tp=string(tp); k=nan(numel(tp),1);
  for i=1:numel(tp), s=char(tp(i)); y=str2double(s(1:4)); q=str2double(regexprep(s,'.*Q',''));
     if isnan(q), q=ceil(str2double(s(6:7))/3); end; k(i)=qk(y,q); end
  v=val; ok=~isnan(k); k=k(ok); v=v(ok);
end
function [k2,v2]=qavg(k,v,qk)                                 % average to quarterly (monthly/daily -> Q)
  ok=~isnan(k)&~isnan(v); k=k(ok); v=v(ok); u=unique(k); k2=u; v2=arrayfun(@(q) mean(v(k==q),'omitnan'),u);
end
function [k,v]=cap5204(fl, which)
  [~,~,h]=xlsread(fl,'Data1'); jj=113; if strcmpi(which,'cp'), jj=226; end
  dr=h(11:end,1); vr=h(11:end,jj); n=numel(dr); yr=nan(n,1); vv=nan(n,1);
  for i=1:n, d=dr{i}; if isnumeric(d)&&~isempty(d)&&~isnan(d), yr(i)=year(datetime(d,'ConvertFrom','excel')); elseif ischar(d)||isstring(d), yr(i)=year(datetime(d)); end
     x=vr{i}; if isnumeric(x)&&~isempty(x), vv(i)=x; end; end
  ok=~isnan(yr)&~isnan(vv); k=yr(ok); v=vv(ok);
end
function [k,v]=rba_daily(fl, keycol, qk)                      % RBA csv (Series ID row ~ 9-11), daily dd/MM/yyyy or dd-MMM-yyyy
  L=strsplit(fileread(fl),char(10)); hdr=0;
  for i=1:min(15,numel(L)), if contains(L{i},'Series ID')||contains(lower(L{i}),'series id'), hdr=i; break; end; end
  if hdr==0, hdr=find(~cellfun(@isempty,regexp(L,'^\d')),1)-1; end
  cols=strtrim(split(L{hdr},','));
  if ischar(keycol)||isstring(keycol), c=find(contains(cols,string(keycol)),1); else, c=keycol; end   % numeric key = 1-based data col
  d=[]; x=[];
  for i=hdr+1:numel(L), f=split(L{i},','); if numel(f)<c, continue; end
     ds=strtrim(f{1}); xx=str2double(strtrim(f{c})); if isempty(ds)||isnan(xx), continue; end
     dd=NaT; try dd=datetime(ds,'InputFormat','dd/MM/yyyy'); catch, end
     if isnat(dd), try dd=datetime(ds,'InputFormat','dd-MMM-yyyy','Locale','en_US'); catch, end; end
     if isnat(dd), try dd=datetime(ds); catch, end; end
     if isnat(dd), continue; end; d(end+1,1)=qk(year(dd),quarter(dd)); x(end+1,1)=xx; end %#ok
  [k,v]=qavg(d,x,qk);
end
function [k,v,fq]=absxlsx(fl, ky, qk)                         % ABS xlsx Data1: key = Series-ID (row 10) OR header substring (row 1)
  [~,~,h]=xlsread(fl,'Data1'); ids=string(h(10,2:end)); ttl=string(h(1,2:end));
  j=find(ids==string(ky),1);
  if isempty(j), j=find(contains(lower(ttl),lower(string(ky))),1); end
  if isempty(j), error('series/header "%s" not found', ky); end
  col=j+1; dr=h(11:end,1); vr=h(11:end,col); n=numel(dr); dn=nan(n,1); vv=nan(n,1);
  for i=1:n, d=dr{i}; if isnumeric(d)&&~isempty(d)&&~isnan(d), dn(i)=datenum(datetime(d,'ConvertFrom','excel')); elseif ischar(d)||isstring(d), dn(i)=datenum(d); end
     x=vr{i}; if isnumeric(x)&&~isempty(x), vv(i)=x; end; end
  dt=datetime(dn,'ConvertFrom','datenum'); k=qk(year(dt),quarter(dt));
  mo=month(dt); if numel(unique(mo(~isnan(mo))))>4, fq='M'; [k,v]=qavg(k,vv,qk); else, fq='Q'; ok=~isnan(k)&~isnan(vv); k=k(ok); v=vv(ok); end
end

function write_csv(path, S, fq, qk)   %#ok<INUSD>
  if isempty(S.n), return; end
  allk = unique(vertcat(S.k{:}));
  if fq=='Q', dt = datetime(1900,1,1)+calmonths(3*(allk-qk(1900,1)));
  else,       dt = datetime(allk,1,1); end
  T = table(); T.date = cellstr(datestr(dt,'yyyy-mm-dd'));
  for i=1:numel(S.n)
      col=nan(numel(allk),1); [tf,loc]=ismember(allk,S.k{i}); col(tf)=S.v{i}(loc(tf));
      nm=matlab.lang.makeValidName(S.n{i}); T.(nm)=col;
  end
  writetable(T, path);
end
