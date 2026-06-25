% probe_kacc.m -- sweep the capital-stock accelerator lambda_kacc (VAR/backward T/R, recomputed
% per value). Measures how much it speeds capital convergence after a 100bp monetary shock and
% whether TFP->GDP stays 1:1. kc-accel keyed off EXOGENOUS desired capital (ln_N_eff+ln_lambdaN).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
ri=@(v) find(strcmp(M_.endo_names,v),1);
ji=find(strcmp(M_.exo_names,'eps_i'),1); jt=find(contains(M_.exo_names,'lambdaN'),1);
stdv=sqrt(diag(M_.Sigma_e)); sc=0.25/stdv(ji);
fprintf('\n %-8s | %-26s | %-22s | %-14s | TFP1:1\n','lam_kacc','capital ln_K_nm','potential ln_QN','gap yhat_au');
fprintf(' %-8s | %-26s | %-22s | %-14s |\n','','trough@Q ; half-life(yr)','trough ; Q200 ; Q500','trough@Q');
for lk=[0 0.05 0.10 0.20 0.40]
  set_param_value('lambda_kacc', lk);
  [T,R]=getTR(M_,ss,n,ne);
  H=2000; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H,Y(:,t)=T*Y(:,t-1);end
  K=Y(ri('ln_K_nm'),:)*100; QN=Y(ri('ln_QN'),:)*100; YH=Y(ri('yhat_au'),:)*100;
  [Kmin,tmin]=min(K); thalf=find(K(tmin:end)>=Kmin/2,1); if isempty(thalf),thalf=NaN;end
  [yt,yq]=min(YH);
  % TFP permanent 1:1
  Yt=zeros(n,H); Yt(:,1)=R(:,jt)*stdv(jt); for t=2:H,Yt(:,t)=T*Yt(:,t-1);end
  tfp=Yt(ri('ln_lambdaN'),:); q=Yt(ri('ln_Q'),:); r11=q(1000)/tfp(1000);
  fprintf(' %-8.2f | %+6.3f@Q%-3d ; %5.1f yr        | %+6.3f ; %+6.3f ; %+6.3f | %+6.3f@Q%-2d | %.4f\n',...
    lk, Kmin,tmin, thalf/4, Kmin, QN(200),QN(500), yt,yq, r11);
end
fprintf('\n(lam_kacc=0 = current flow-target; higher = faster capital rebuild. Want shorter half-life + ln_QN(Q200) closer to 0, TFP1:1=1.0000, gap not blown up.)\n');

function [T,R]=getTR(M_,ss,n,ne)
  g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
end
