% diag_bfull_irf.m -- demonstrate the b-full public-capital -> non-market-capacity channel.
% Runs REGIME=0, computes the eps_g IRF, reports the public-capital deepening + the persistent
% non-market potential/output hump (the b-full effect) vs the (unchanged) output gap.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
row=@(v) find(strcmp(M_.endo_names,v),1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo); stdv=sqrt(diag(M_.Sigma_e));
j=find(strcmp(M_.exo_names,'eps_g'),1);
H=200; Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv=@(v) Y(row(v),:)*100;
dlng=gv('dln_g'); dlnkg=gv('dln_k_g'); lnKg=gv('ln_K_g');
qnnmk=gv('ln_QN_nmk'); qnmk=gv('ln_Q_nmk'); yau=gv('yhat_au');
fprintf('\n=== eps_g (1-std) IRF: b-full public-capital channel (x100 %%) ===\n');
fprintf(' %4s %10s %10s %10s %10s %10s %10s\n','Q','dln_g','dln_k_g','ln_K_g','ln_QN_nmk','ln_Q_nmk','yhat_au');
for q=[1 2 4 8 12 20 40 80 120]
  fprintf(' %4d %10.4f %10.5f %10.5f %10.5f %10.5f %10.5f\n', q, ...
     dlng(q), dlnkg(q), lnKg(q), qnnmk(q), qnmk(q), yau(q));
end
kg=lnKg;
[~,pk]=max(abs(kg)); [~,pq]=max(abs(qnmk));
fprintf('\n public-capital ln_K_g peak %+.4f%% @Q%d ; non-mkt potential ln_QN_nmk peak %+.4f%% @Q%d\n', kg(pk),pk, qnmk(pq),pq);
fprintf(' (capacity contribution from public capital = kappa_qk_g*cum(dln_k_g); slow persistent hump)\n');
% the SAME eps_g with kappa_qk_g forced 0 would be the no-b-full counterfactual (potential rides theta only).
fprintf('================================================================\n');
