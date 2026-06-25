%% estimate_leverage_d2y.m -- estimate the LEVERAGE (debt-to-income) dynamics d2y_gap = rho_d2y*lag +
% kappa_d2y_ph*ph_gap that Option-A/C1 build on, from RBA E2 housing-debt-to-income + AU house prices.
% (The TURNOVER loadings a_to_* cannot be estimated here -- no AU housing-transactions series in the repo;
%  they need ABS property transfers / CoreLogic volumes + the Treasury stamp-duty lock-in elasticity.)
clear; clc;
root = fullfile(fileparts(mfilename('fullpath')),'..','..');
addpath(fullfile(root,'data','pac_helpers'));
HP = @(y,l) hp_local(y,l);
% --- housing debt-to-income (RBA E2, col 'Housing debt to income') ---
raw = readcell(fullfile(root,'data','abs_rba','rba_e2_data.csv'));
col=[]; for rr=1:min(12,size(raw,1)); tt=string(raw(rr,:)); c=find(contains(tt,'Housing debt to income') & ~contains(lower(tt),'owner'),1); if ~isempty(c), col=c; break; end; end
assert(~isempty(col),'Housing debt to income column not found');
fprintf('RBA E2: "Housing debt to income" = column %d\n', col);
n=size(raw,1); d2y=nan(n,1); dt=NaT(n,1);
for r=2:n
  v=raw{r,col};
  if isnumeric(v) && ~isnan(v)
    d2y(r)=v;
    ds=raw{r,1}; try, dt(r)=datetime(ds); catch, try, dt(r)=datetime(ds,'InputFormat','MMM-yyyy'); catch, end; end
  end
end
ok=~isnan(d2y)&~isnat(dt); d2y=d2y(ok); dt=dt(ok);
fprintf('debt-to-income: %d obs, %s .. %s\n', numel(d2y), string(dt(1)), string(dt(end)));
% --- house prices (ph_long) ---
PH = readtable(fullfile(root,'data','house_price_history_long.csv'));
phd = datetime(PH{:,1}); ph = PH.ph_long;
% align ph to the d2y quarters
qkey=@(x) year(x)*4+ceil(month(x)/3);
phk=qkey(phd); dk=qkey(dt); ph_al=nan(numel(dt),1);
for i=1:numel(dt), j=find(phk==dk(i),1); if ~isempty(j), ph_al(i)=ph(j); end; end
% --- gaps (HP-detrended logs) ---
ld2y=log(d2y); lph=log(ph_al); lag=@(x)[NaN;x(1:end-1)];
fprintf('\n=== d2y_gap = rho_d2y*lag + kappa_d2y_ph*ph_gap(-1) (RBA E2 housing debt/income), by detrend ===\n');
ham=@(y,h,p) hamilton(y,h,p);
dets={'HP-1600',ld2y-HP(ld2y,1600),lph-HP(lph,1600); 'HP-129600(gentle)',ld2y-HP(ld2y,129600),lph-HP(lph,129600); 'Hamilton(8,4)',ham(ld2y,8,4),ham(lph,8,4)};
for d=1:size(dets,1)
  dg=dets{d,2}*100; pg=dets{d,3}*100;
  X=[ones(numel(dg),1), lag(dg), lag(pg)]; v=~any(isnan([X dg]),2);
  [b,se,t,R2,~,N]=ols_with_se(X(v,:),dg(v));
  fprintf('  %-18s rho_d2y=%+.3f(t%5.1f)  kappa_d2y_ph=%+.4f(t%5.2f)  LR=%.2f  R2=%.2f N=%d\n', dets{d,1}, b(2),t(2), b(3),t(3), b(3)/(1-b(2)), R2,N);
end
fprintf('  (model: rho_d2y=0.68 est, kappa_d2y_ph=0.09 est. LR=kappa/(1-rho); 1.0=1:1 leverage<->price cointegration)\n');

%% --- TURNOVER / NEW-LENDING loadings from ABS 5601 (Lending Indicators), if present ---
fprintf('\n=== C1/C2 TURNOVER + new-lending loadings (ABS 5601 new housing loan commitments) ===\n');
cand = dir(fullfile(root,'data','abs_rba','abs_5601*'));
if isempty(cand)
  fprintf('  ABS 5601 NOT FOUND. To estimate rho_to / a_to_ph / a_d2y_to: drop ABS "Lending Indicators"\n');
  fprintf('  (NEW LOAN COMMITMENTS, HOUSING) into data/abs_rba/ as abs_5601_lending.xlsx (or .csv) and re-run.\n');
  fprintf('  Search ABS for "new loan commitments housing" -- cat 5601.0 (formerly 5609.0 Housing Finance).\n');
  fprintf('  Still calibrated: a_to_stamp (stamp-duty LOCK-IN -- needs state stamp-duty collections / Treasury elasticity)\n');
  fprintf('  and a_to_r (needs a cash/mortgage-rate series).\n');
else
  f5601 = fullfile(cand(1).folder, cand(1).name); [~,~,ext]=fileparts(f5601);
  fprintf('  using %s\n', cand(1).name);
  try, if strcmpi(ext,'.xlsx'), m5=readcell(f5601,'Sheet','Data1'); else, m5=readcell(f5601); end
  catch, m5=readcell(f5601); end
  % find a "housing" + "commitments" column (prefer Total / Owner occupier, excl refinancing)
  lendcol=[]; hdrrow=[];
  for rr=1:min(15,size(m5,1))
    tt=string(m5(rr,:));
    c=find(contains(lower(tt),'housing') & contains(lower(tt),'commitment') & ~contains(lower(tt),'refinanc') & (contains(lower(tt),'total')|contains(lower(tt),'owner occupier')),1);
    if ~isempty(c), lendcol=c; hdrrow=rr; break; end
  end
  if isempty(lendcol)
    for rr=1:min(15,size(m5,1)); tt=string(m5(rr,:)); c=find(contains(lower(tt),'housing') & contains(lower(tt),'commitment'),1); if ~isempty(c), lendcol=c; hdrrow=rr; break; end; end
  end
  assert(~isempty(lendcol),'5601: no housing-commitments column found -- check the file/series names');
  fprintf('  picked col %d: %s\n', lendcol, strtrim(string(m5(hdrrow,lendcol))));
  nL=size(m5,1); lend=nan(nL,1); ldt=NaT(nL,1);
  for r=hdrrow+1:nL
    v=m5{r,lendcol};
    if isnumeric(v)&&~isnan(v), lend(r)=v; try,ldt(r)=datetime(m5{r,1});catch,end; end
  end
  ok=~isnan(lend)&~isnat(ldt); lend=lend(ok); ldt=ldt(ok);
  % align lending to the d2y/price quarterly grid (dt, dk from above)
  lk=qkey(ldt); to_al=nan(numel(dt),1);
  for i=1:numel(dt), j=find(lk==dk(i),1); if ~isempty(j), to_al(i)=lend(j); end; end
  to_gap=(log(to_al)-HP(log(to_al),1600))*100;     % lending gap = turnover proxy
  dln_ph=[NaN;diff(lph)]*100;                       % house-price momentum (lph aligned to dt)
  d2yg=(ld2y-HP(ld2y,1600))*100;
  % (1) TURNOVER eq: to_gap = rho_to*lag + a_to_ph*dln_ph(-1)
  Xt=[ones(numel(to_gap),1), lag(to_gap), lag(dln_ph)]; vt=~any(isnan([Xt to_gap]),2);
  [bt,~,t2,R2t,~,Nt]=ols_with_se(Xt(vt,:),to_gap(vt));
  fprintf('  TURNOVER eq    : rho_to=%+.3f(t%.1f)  a_to_ph=%+.4f(t%.2f)  R2=%.2f N=%d   (model C2: rho_to=0.75, a_to_ph=0.50)\n', bt(2),t2(2),bt(3),t2(3),R2t,Nt);
  % (2) LEVERAGE <- turnover: d2y_gap = rho_d2y*lag + a_d2y_to*to_gap(-1)
  Xd=[ones(numel(d2yg),1), lag(d2yg), lag(to_gap)]; vd=~any(isnan([Xd d2yg]),2);
  [bd,~,td,R2d,~,Nd]=ols_with_se(Xd(vd,:),d2yg(vd));
  fprintf('  LEVERAGE<-turn : rho_d2y=%+.3f(t%.1f)  a_d2y_to=%+.4f(t%.2f)  R2=%.2f N=%d   (model C2: a_d2y_to=0.10)\n', bd(2),td(2),bd(3),td(3),R2d,Nd);
  fprintf('  (Still calibrated: a_to_stamp = stamp-duty LOCK-IN -- a micro/Treasury elasticity, not a time-series.)\n');
end

function c=hamilton(y,h,p)
  n=numel(y);X=ones(n,1);for j=0:p-1,X=[X [nan(h+j,1);y(1:end-h-j)]];end
  v=~any(isnan([X y]),2);b=X(v,:)\y(v);c=nan(n,1);c(v)=y(v)-X(v,:)*b;
end
function tr=hp_local(y,l)
  y=y(:);n=numel(y);tr=nan(n,1);v=find(~isnan(y));if numel(v)<4,return;end
  lo=v(1);hi=v(end);sp=lo:hi;ys=y(sp);bad=isnan(ys);
  if any(bad),gi=find(~bad);ys=interp1(gi,ys(gi),1:numel(ys),'linear','extrap')';end
  m=numel(ys);e=ones(m,1);D=spdiags([e -2*e e],0:2,m-2,m);tr(sp)=(speye(m)+l*(D'*D))\ys;
end
