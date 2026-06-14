% diag_hysteresis.m -- WHY does a temporary 100bp eps_i permanently lower potential? (lambda_hyst=0,
% so NOT labour hysteresis -> trace the CAPITAL channel.) Long horizon (Q400) to test convergence.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
     M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
J0=g1(:,n+1:2*n); T=-(J0\g1(:,1:n)); R=-(J0\g1(:,3*n+1:3*n+ne));
stdv=sqrt(diag(M_.Sigma_e)); ji=find(strcmp(M_.exo_names,'eps_i'),1); sc=0.25/stdv(ji);
H=400; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
rr=@(v) Y(find(strcmp(M_.endo_names,v),1),:)*100;
P=@(nm) M_.params(strcmp(M_.param_names,nm));
fprintf('\nlambda_hyst = %.3f (0 = labour hysteresis OFF) ; alpha_nm=%.3f (CES capital share) ; delta_k=%.4f\n', ...
        P('lambda_hyst'), P('alpha_nm'), P('delta_k'));
v={'yhat_au','ln_QN','ln_QN_nm','ln_Q','ln_K','dln_k','ln_ib_level','ln_ib_level_nm','dln_ib','rw_gap'};
fprintf('\n===== 100bp eps_i LONG-HORIZON (%%) — does potential converge or drift? =====\n');
fprintf('%-14s',''); for q=[10 40 80 120 200 300 400], fprintf(' Q%-6d',q); end; fprintf('\n');
for k=1:numel(v)
  x=rr(v{k}); fprintf('%-14s', v{k});
  for q=[10 40 80 120 200 300 400], fprintf(' %+7.4f', x(q)); end; fprintf('\n');
end
% convergence test: is ln_QN settling (small period-on-period change at the tail)?
q=rr('ln_QN'); fprintf('\nln_QN tail drift |Q400-Q399|=%.2e , |Q400-Q380|=%.2e (small => converged to a PERMANENT level)\n', ...
        abs(q(400)-q(399)), abs(q(400)-q(380)));
k=rr('ln_K'); fprintf('ln_K (capital) Q400=%+.4f%% ; potential loss ln_QN Q400=%+.4f%% ; alpha_nm*dlnK contribution check\n', k(400), q(400));
