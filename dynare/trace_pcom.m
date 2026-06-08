addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
j=find(strcmp(M_.exo_names,'eps_pcom')); H=40; Y=zeros(n,H); Y(:,1)=R(:,j)*10.0; for t=2:H,Y(:,t)=T*Y(:,t-1);end
gv=@(v) Y(find(strcmp(M_.endo_names,v),1),:);
[~,yq]=max(abs(gv('yhat_au')));
fprintf('\n=== eps_pcom (10%%) trace @ yhat_au peak Q%d ===\n',yq);
for v={'yhat_au','yhat_nm','q_m_gap','pcom_gap','s_gap','dln_c','dln_ib','dln_ib_m','dln_ih','dln_x','dln_x_res','dln_m','dln_g','ln_QN_m','ib_m_hat','x_gap','ln_x_eq'}
  s=gv(v{1}); fprintf('  %-10s peak %+8.4f @Q%-2d ; @yhatpk %+8.4f\n', v{1}, s(find(abs(s)==max(abs(s)),1)), find(abs(s)==max(abs(s)),1), s(yq));
end
