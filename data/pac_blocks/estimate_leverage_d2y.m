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
fprintf('  (model: rho_d2y=0.97, kappa_d2y_ph=0.03 calibrated. LR=kappa/(1-rho); 1.0=1:1 leverage<->price cointegration)\n');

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
