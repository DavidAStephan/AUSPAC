%% estimate_capital_accelerator_v2.m -- REFINED capital-stock accelerator test.
% Algebra: with TFP-consistent desired capital (K* = effective labour x labour-aug TFP), the
% model's capital gap (ln_N_eff+ln_tfp - ln_K_nm) reduces to (1/(1-alpha))*(log Y - log K), i.e.
% the OUTPUT-CAPITAL ratio gap (labour terms cancel). So that is the model-consistent regressor.
% Refinements over v1: (a) consistent MARKET-sector Y & K (q_market, k_market); (b) the near-stationary
% log(Y/K) is detrended FOUR ways (HP-1600, HP-129600 gentle, Hamilton(8,4), linear) since HP-1600
% over-detrends; (c) direct ECM/PIM spec: does capital GROWTH error-correct (Y-K)?
clear; clc;
projectdir = fullfile(fileparts(mfilename('fullpath')),'..','..');
addpath(fullfile(projectdir,'data','pac_helpers'));
S = load(fullfile(projectdir,'archive','supply_data.mat'));
dates=S.dates(:);
logK   = log(S.k_nonmining_market_lvl(:));   % non-mining-market capital (matches the inv LHS)
logKmk = log(S.k_market_lvl(:));             % market capital (consistent w/ q_market)
logY   = log(S.q_market_lvl(:));             % market output
NM = readtable(fullfile(projectdir,'data','nonmining_investment_quarterly_cvm.csv'));
nmd=datetime(NM.date); ib=nan(numel(dates),1);
for i=1:numel(dates), m=find(year(nmd)==year(dates(i))&quarter(nmd)==quarter(dates(i)),1); if ~isempty(m),ib(i)=NM.nm_gfcf_cvm_q(m);end; end
log_ib=log(ib); dln_ib=[NaN;diff(log_ib)]*100; dlnK=[NaN;diff(logK)]*100;
lag=@(x)[NaN;x(1:end-1)]; lag2=@(x)[NaN;NaN;x(1:end-2)];
HP=@(y,l)hp_local(y,l);
% the model-consistent gap: output-capital ratio (Y/K), match non-mining K with market Y (caveat: mining in Y)
yk = (logY - logK)*100;           % log(Y/K) x100 (near-stationary, drifts slowly)
ib_ecm = -(log_ib-HP(log_ib,1600))*100;
n=numel(dates); c=ones(n,1);
% four detrendings of the Y/K gap
gaps = {'HP-1600',yk-HP(yk,1600); 'HP-129600(gentle)',yk-HP(yk,129600); ...
        'Hamilton(8,4)',hamilton(yk,8,4); 'linear-detrend',yk-lintrend(yk)};
fprintf('=== REFINED capital-stock accelerator: dln_ib ~ lagged (Y-K) gap (=model gap, labour cancels) ===\n');
fprintf('lambda_kacc = coef on the lagged output-capital gap. (+) and significant => data supports accelerator.\n\n');
for d=1:size(gaps,1)
  g=gaps{d,2};
  % spec 1: accelerator-only controls (lags + gap)
  X1=[c, lag(dln_ib), lag2(dln_ib), lag(g)]; v1=~any(isnan([X1 dln_ib]),2);
  [b1,se1,t1,R1,~,N1]=ols_with_se(X1(v1,:),dln_ib(v1));
  % spec 2: + investment ECM (the collinear control)
  X2=[c, ib_ecm, lag(dln_ib), lag2(dln_ib), lag(g)]; v2=~any(isnan([X2 dln_ib]),2);
  [b2,se2,t2,R2,~,N2]=ols_with_se(X2(v2,:),dln_ib(v2));
  fprintf('  %-18s : no-ECM  lam=%+7.3f (t %5.2f, R2 %.3f) | +ECM  lam=%+7.3f (t %5.2f, R2 %.3f)\n',...
    gaps{d,1}, b1(4),t1(4),R1, b2(5),t2(5),R2);
end
% direct PIM/ECM spec: does capital GROWTH error-correct the (Y-K) gap? (the accelerator in stock form)
fprintf('\nDIRECT stock-adjustment: dlnK ~ lagged (Y-K) gap [does capital itself error-correct toward desired?]\n');
for d=1:size(gaps,1)
  g=gaps{d,2}; X=[c, lag(dlnK), lag(g)]; v=~any(isnan([X dlnK]),2);
  [b,se,t,R2,~,N]=ols_with_se(X(v,:),dlnK(v));
  fprintf('  %-18s : EC coef=%+7.4f (t %5.2f, R2 %.3f, N %d)\n', gaps{d,1}, b(3),t(3),R2,N);
end
fprintf('\n(If the (Y-K) gap is robustly +significant for dln_ib AND dlnK error-corrects, the accelerator is data-backed.)\n');

function tr=hp_local(y,l)
  y=y(:);n=numel(y);tr=nan(n,1);v=find(~isnan(y));if numel(v)<4,return;end
  lo=v(1);hi=v(end);sp=lo:hi;ys=y(sp);bad=isnan(ys);
  if any(bad),gi=find(~bad);ys=interp1(gi,ys(gi),1:numel(ys),'linear','extrap')';end
  m=numel(ys);e=ones(m,1);D=spdiags([e -2*e e],0:2,m-2,m);tr(sp)=(speye(m)+l*(D'*D))\ys;
end
function c=hamilton(y,h,p)
  n=numel(y);X=ones(n,1);for j=0:p-1,X=[X [nan(h+j,1);y(1:end-h-j)]];end
  v=~any(isnan([X y]),2);b=X(v,:)\y(v);c=nan(n,1);c(v)=y(v)-X(v,:)*b;
end
function tr=lintrend(y)
  n=numel(y);t=(1:n)';v=~isnan(y);b=[ones(sum(v),1) t(v)]\y(v);tr=nan(n,1);tr=b(1)+b(2)*t;tr(~v)=NaN;
end
