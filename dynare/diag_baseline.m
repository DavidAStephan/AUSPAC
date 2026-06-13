% diag_baseline.m -- settle the yhat_au baseline: T/R propagation vs Dynare's own
% oo_.irfs, on the CURRENT au_pac.mod (REGIME=0). Prints troughs + early paths so we
% can tell whether yhat_au -0.081% is the model's true current response or an artifact.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
eval('dynare au_pac.mod -DREGIME=0 nograph');
n=M_.endo_nbr; ne=M_.exo_nbr; H=80;
j=find(strcmp(M_.exo_names,'eps_i'),1); stdv=sqrt(diag(M_.Sigma_e)); sc=0.25/stdv(j);
ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
vi=@(v)find(strcmp(M_.endo_names,v),1);

fprintf('\n==== diag_baseline: n=%d  std_eps_i=%.5f  sc(100bp)=%.4f  max|eig(T)|=%.5f ====\n', ...
        n, stdv(j), sc, max(abs(eig(T))));
has_irfs = isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs));
fprintf('oo_.irfs present after REGIME=0 stoch_simul: %d\n\n', has_irfs);
for v={'yhat_au','ln_Q','s_gap','dln_c','dln_ib','i_au','pi_au'}
  vn=v{1}; s=Y(vi(vn),:)*sc*100; [m,q]=min(s);
  fprintf('%-9s  T/R: min %+.4f @Q%-2d  Q1-8: %s', vn, m, q, sprintf('%+.4f ',s(1:8)));
  if has_irfs
    fn=[vn '_eps_i'];
    if isfield(oo_.irfs,fn)
      s2=oo_.irfs.(fn)(:).'*sc*100; [m2,q2]=min(s2);
      fprintf('  || oo_.irfs: min %+.4f @Q%d', m2, q2);
    end
  end
  fprintf('\n');
end
fprintf('\nkey params: rho_ynm=%.4f lambda_q=%.4f sigma_q=%.4f beta_s_tot=%.5f alpha_s_uip=%.3f\n', ...
  M_.params(find(strcmp(M_.param_names,'rho_ynm'))), M_.params(find(strcmp(M_.param_names,'lambda_q'))), ...
  M_.params(find(strcmp(M_.param_names,'sigma_q'))), M_.params(find(strcmp(M_.param_names,'beta_s_tot'))), ...
  M_.params(find(strcmp(M_.param_names,'alpha_s_uip'))));
