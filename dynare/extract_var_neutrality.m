% extract_var_neutrality.m -- long-horizon reversion of the VAR-dl (REGIME=0) model
% under a 100bp eps_i monetary shock. Distinguishes GAP reversion (cyclical neutrality)
% from LEVEL reversion (long-run money neutrality in levels).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo); stdv=sqrt(diag(M_.Sigma_e)); ji=find(strcmp(M_.exo_names,'eps_i'),1);
sc=0.25/stdv(ji); H=4000; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv=@(v) Y(find(strcmp(M_.endo_names,v),1),:)*100;
VARS={'ln_Q','yhat_au','ln_N','ln_ib_level','ln_ih_level','pi_au','s_gap','ln_QN'};
cols=[200 500 1000 2000 4000];
fprintf('\n===== VAR-dl long-horizon reversion (100bp eps_i) =====\n');
fprintf('%-14s','var'); for c=cols, fprintf('%12s',sprintf('Q%d',c)); end; fprintf('\n');
for k=1:numel(VARS)
  v=VARS{k}; idx=find(strcmp(M_.endo_names,v),1);
  if isempty(idx), fprintf('%-14s (n/a)\n',v); continue; end
  s=gv(v); fprintf('%-14s',v); for c=cols, fprintf('%+12.5f',s(c)); end; fprintf('\n');
end
fprintf('=======================================================\n');
