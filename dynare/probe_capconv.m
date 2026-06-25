% probe_capconv.m -- characterize the SLOW convergence of capital to its long-run level
% after a temporary 100bp monetary shock (VAR/backward T/R). Reports the reversion path +
% empirical half-life of ln_K_nm, and whether investment OVERSHOOTS to rebuild (accelerator)
% or merely returns to trend (depreciation-only).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
ri=@(v) find(strcmp(M_.endo_names,v),1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
ji=find(strcmp(M_.exo_names,'eps_i'),1); stdv=sqrt(diag(M_.Sigma_e)); sc=0.25/stdv(ji);
H=2000; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H,Y(:,t)=T*Y(:,t-1);end
gv=@(v) Y(ri(v),:)*100;
K=gv('ln_K_nm'); IB=gv('ln_ib_level_nm'); IBH=gv('ib_hat'); YH=gv('yhat_nm'); QN=gv('ln_QN_nm');
% theoretical pure-depreciation+growth reversion rate
dk=M_.params(strcmp(M_.param_names,'delta_k')); gy=M_.params(strcmp(M_.param_names,'g_y'));
rate=dk+gy/100; fprintf('\ndelta_k=%.4f  g_y=%.3f  -> pure (delta+g) reversion rate=%.4f/q, half-life=%.1fq (%.1f yr)\n',dk,gy,rate,log(2)/rate,log(2)/rate/4);
% empirical half-life of ln_K_nm from its trough
[Kmin,tmin]=min(K); halfval=Kmin/2; thalf=find(K(tmin:end)>=halfval,1)+tmin-1;
fprintf('ln_K_nm trough %.4f @Q%d ; recovers to half (%.4f) @Q%d -> half-life=%dq (%.1f yr from trough)\n',Kmin,tmin,halfval,thalf,thalf-tmin,(thalf-tmin)/4);
fprintf('\n  %-14s %9s %9s %9s %9s %9s %9s\n','var(x100)','Q8','Q40','Q100','Q200','Q500','Q1000');
for nm={'ln_K_nm','ln_ib_level_nm','ib_hat','yhat_nm','ln_QN_nm'}
  s=gv(nm{1});
  fprintf('  %-14s %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f\n',nm{1},s(8),s(40),s(100),s(200),s(500),s(1000));
end
% does investment OVERSHOOT (go positive) to rebuild? report max positive of ln_ib_level_nm after the trough
[ibmin,it]=min(IB); [ibmax_post,ip]=max(IB(it:end)); ip=ip+it-1;
fprintf('\n  investment ln_ib_level_nm: trough %.4f @Q%d ; max AFTER trough %.4f @Q%d  (>0 => overshoot/active rebuild; ~0 => depreciation-only)\n',ibmin,it,ibmax_post,ip);
fprintf('  yhat_nm overshoot (the only rebuild driver, via b3_ib): max %.4f @Q%d\n', max(YH), find(YH==max(YH),1));
