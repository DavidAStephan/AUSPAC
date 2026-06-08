% extract_var_table72.m -- full Table-7.2 IRF set for the VAR-dl (REGIME=0) production model.
% 100bp eps_i monetary tightening: peak within Q1-40 + Q200 level (neutrality check).
% Backward model -> propagate the linearised transition T = -J0\Jm1 (as check_bk_var.m).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; ss = zeros(n,1);
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
stdv=sqrt(diag(M_.Sigma_e)); ji=find(strcmp(M_.exo_names,'eps_i'),1);
sc = 0.25/stdv(ji);                 % 100bp annualised = 0.25pp quarterly
H=200; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv=@(v) Y(find(strcmp(M_.endo_names,v),1),:)*100;     % in %/pp

VARS={'ln_Q','yhat_au','pi_au','piQ','pi_c','dln_c','dln_ib','dln_ih','dln_n', ...
      'ln_N','ln_ib_level','ln_ih_level','pi_w','s_gap','i_10y','i_au'};
fprintf('\n===== VAR-dl (REGIME=0) 100bp eps_i monetary IRF | sc=%.4f =====\n', sc);
fprintf('%-14s %14s %8s %14s\n','var','peak(Q1-40)','quarter','Q200 level');
for k=1:numel(VARS)
    v=VARS{k}; idx=find(strcmp(M_.endo_names,v),1);
    if isempty(idx), fprintf('%-14s  (not found)\n',v); continue; end
    s=gv(v); w=s(1:40); [~,q]=max(abs(w));
    fprintf('%-14s %+14.4f %8d %+14.5f\n', v, w(q), q, s(end));
end
fprintf('================================================================\n');
