%% estimate_capital_accelerator.m -- does AU non-mining business investment respond to the
% CAPITAL-STOCK gap (desired - actual capital)? Tests the lambda_kacc accelerator term that the
% model's flow-target investment block lacks. Nests the existing drivers + the capital gap.
%
% Model term: +lambda_kacc*((ln_N_eff+ln_tfp) - ln_K_nm)(-1)  [desired - actual capital].
% Data analogs: actual K = k_nonmining_market_lvl; desired K proxied two ways ->
%   (1) effective labour  Leff = employment*hours (model-consistent: desired K = effective labour, k*=1)
%   (2) output            Y    = q_market_lvl       (classic flexible accelerator)
% Capital gap = log(desiredK_proxy) - log(K), HP-detrended (stationary cyclical scarcity).
% Units: dln_ib and gaps in % (x100) so the estimated coef IS the model lambda_kacc.
clear; clc;
projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..');
addpath(fullfile(projectdir,'data','pac_helpers'));
S = load(fullfile(projectdir,'archive','supply_data.mat'));
dates = S.dates(:);
K   = S.k_nonmining_market_lvl(:);
EMP = S.n_total_lvl(:); HRS = S.h_lvl(:); Y = S.q_market_lvl(:);
logK = log(K); logLeff = log(EMP)+log(HRS); logY = log(Y);

% investment LHS: non-mining-market GFCF (same series as estimate_pac_business_inv_nm.m)
NM = readtable(fullfile(projectdir,'data','nonmining_investment_quarterly_cvm.csv'));
nmd = datetime(NM.date);
au_ib = nan(numel(dates),1);
for i=1:numel(dates), m=find(year(nmd)==year(dates(i)) & quarter(nmd)==quarter(dates(i)),1); if ~isempty(m), au_ib(i)=NM.nm_gfcf_cvm_q(m); end; end
log_ib = log(au_ib); dln_ib = [NaN;diff(log_ib)]*100;

HP=@(y,l) hp_local(y,l);
lag=@(x)[NaN;x(1:end-1)]; lag2=@(x)[NaN;NaN;x(1:end-2)];
% capital-stock gaps (desired - actual), HP-detrended cyclical, x100
capgap_L = ((logLeff - logK) - HP(logLeff - logK,1600))*100;   % labour-based (model-consistent)
capgap_Y = ((logY    - logK) - HP(logY    - logK,1600))*100;   % output-based (flexible accelerator)
% controls
ib_ecm = -(log_ib - HP(log_ib,1600))*100;     % investment vs trend (ECM pull, = ib_target-actual)
ygap   = (logY - HP(logY,1600))*100;          % output gap (demand accelerator)
n=numel(dates); c=ones(n,1);

runOLS=@(X,y) ols_with_se(X,y);
report=@(nm,b,se,t,R2,N,k) fprintf('  %-26s lambda_kacc=%+7.4f (se %.4f, t %5.2f)  [R2 %.3f N %d]\n',nm,b(k),se(k),t(k),R2,N);

fprintf('=== CAPITAL-STOCK ACCELERATOR test (AU non-mining business inv) ===\n');
fprintf('Q: does dln_ib respond to the lagged capital-stock gap (desired-actual K)? coef = lambda_kacc\n\n');

specs = {
 'A labour-gap only',      [c, lag(capgap_L)], 2;
 'B labour-gap + accel',   [c, lag(dln_ib), lag2(dln_ib), lag(ygap), lag(capgap_L)], 5;
 'C labour-gap + ECM+accel',[c, ib_ecm, lag(dln_ib), lag2(dln_ib), lag(ygap), lag(capgap_L)], 6;
 'D output-gap only',      [c, lag(capgap_Y)], 2;
 'E output-gap + ECM+accel',[c, ib_ecm, lag(dln_ib), lag2(dln_ib), lag(ygap), lag(capgap_Y)], 6;
};
for s=1:size(specs,1)
  X=specs{s,2}; k=specs{s,3}; v=~any(isnan([X dln_ib]),2);
  [b,se,t,R2,~,N]=runOLS(X(v,:),dln_ib(v));
  report(specs{s,1},b,se,t,R2,N,k);
end
fprintf('\nNOTE: lambda_kacc here is in the SAME units as the model param (dln_ib & gap both x100).\n');
fprintf('Implied capital half-life if adopted: see probe_kacc.m (lambda 0.05->5.2yr, 0.10->4.5yr, 0.20->3.5yr).\n');

function tr=hp_local(y,l)
  y=y(:); n=numel(y); tr=nan(n,1); v=find(~isnan(y)); if numel(v)<4,return; end
  lo=v(1);hi=v(end);sp=lo:hi;ys=y(sp);bad=isnan(ys);
  if any(bad),gi=find(~bad);ys=interp1(gi,ys(gi),1:numel(ys),'linear','extrap')';end
  m=numel(ys);e=ones(m,1);D=spdiags([e -2*e e],0:2,m-2,m);tr(sp)=(speye(m)+l*(D'*D))\ys;
end
