% diag_ocor_signature.m -- Layer C (OCOR) wealth-channel IRF signature (REGIME=0).
% Confirms: a positive house-price shock (eps_ph) raises wealth_gap -> c_hat (the LR target,
% via a_c_w) -> consumption -> output, and ALL revert. Mirrors the check_bk_var T/R build.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
H=120; stdv=sqrt(diag(M_.Sigma_e));
gv=@(v,Y) Y(find(strcmp(M_.endo_names,v),1),:);
for shock = {'eps_ph','eps_fw','eps_wtH','eps_tr','eps_i'}
  js=find(strcmp(M_.exo_names,shock{1}),1);
  sc = strcmp(shock{1},'eps_i') * (0.25/stdv(js)) + ~strcmp(shock{1},'eps_i');  % eps_i -> 100bp
  Y=zeros(n,H); Y(:,1)=R(:,js)*stdv(js)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
  fprintf('\n=== %s%s ===\n', shock{1}, strcmp(shock{1},'eps_i')*' (100bp)');
  for v={'wealth_gap','fwstock_gap','s_H_gap','c_hat','ln_C','yhat_au'}
    x=gv(v{1},Y)*100; [~,q]=max(abs(x));
    fprintf('  %-12s peak %+8.4f%% @Q%-3d  Q1 %+8.4f  end(Q120) %+8.4f\n', v{1}, x(q), q, x(1), x(end));
  end
end
