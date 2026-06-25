% probe_netequity.m -- #1 NET housing equity: sweep kappa_debt (mortgage debt subtracted from gross
% housing wealth). Does it amplify or dampen the monetary wealth effect, and mute debt-financed booms?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
ri=@(v) find(strcmp(M_.endo_names,v),1);
stdv=sqrt(diag(M_.Sigma_e));
ji=find(strcmp(M_.exo_names,'eps_i'),1);
jph=find(strcmp(M_.exo_names,'eps_ph'),1);
function [T,R]=getTR(M_,ss,n,ne)
  g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
end
for kd=[0.0 0.3 0.5]
  set_param_value('kappa_debt', kd);
  [T,R]=getTR(M_,ss,n,ne);
  H=240;
  % monetary 100bp
  sci=0.25/stdv(ji); Yi=zeros(n,H); Yi(:,1)=R(:,ji)*stdv(ji)*sci; for t=2:H,Yi(:,t)=T*Yi(:,t-1);end
  yh=Yi(ri('yhat_au'),:)*100; wl=Yi(ri('wealth_gap'),:)*100; lc=Yi(ri('ln_C'),:)*100;
  [yt,yq]=min(yh);
  % house-price shock scaled to +5% peak
  Yp=zeros(n,H); Yp(:,1)=R(:,jph)*stdv(jph); for t=2:H,Yp(:,t)=T*Yp(:,t-1);end
  php=Yp(ri('ph_gap'),:)*100; sc=5/max(php); Yp=Yp*sc;
  wlp=Yp(ri('wealth_gap'),:)*100; lcp=Yp(ri('ln_C'),:)*100; d2p=Yp(ri('d2y_gap'),:)*100;
  fprintf('\n#### kappa_debt=%.2f ####\n', kd);
  fprintf('  MONETARY 100bp : yhat_au trough %+0.4f@Q%d | wealth@Q12 %+0.4f | lnC@Q12 %+0.4f\n', yt,yq, wl(12),lc(12));
  fprintf('  HOUSE-PRICE+5%% : d2y@Q12 %+0.3f | wealth@Q12 %+0.4f (gross-only=%+0.4f at kd=0) | lnC@Q12 %+0.4f\n', d2p(12),wlp(12),wlp(12),lcp(12));
end
fprintf('\n(kd=0 = gross housing. kd>0 subtracts debt. Monetary: amplify if trough deepens, dampen if shallower.\n');
fprintf(' House-price: wealth@Q12 should FALL vs kd=0 (debt-financed boom raises NET wealth less).)\n');
