% hyst_check.m -- verify LONG-RUN NEUTRALITY (no hysteresis): a temporary 100bp monetary shock must
% leave potential (ln_QN/ln_QN_nm) AND actual (ln_Q) output at ~baseline by Q200 (ECB-BASE/ECB-MC property).
% Hysteresis would show as a non-zero permanent level. Switches: lambda_hyst (au_pac.mod:1446) +
% the -(yhat_au-yhat_au(-1)) cancellation in dln_y_star_nm (au_pac.mod:2044).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
ri=@(v) find(strcmp(M_.endo_names,v),1);
fprintf('  lambda_hyst = %.3f\n', M_.params(strcmp(M_.param_names,'lambda_hyst')));

function run(name,j,tgt,T,R,n,ri,vars)
  H=2000; Y=zeros(n,H); Y(:,1)=R(:,j)*tgt; for t=2:H,Y(:,t)=T*Y(:,t-1);end
  fprintf('\n=== %s (tgt %.2f) : level/gap at horizons (x100) ===\n',name,tgt);
  fprintf('  %-12s %10s %10s %10s %10s %10s\n','var','Q40','Q200','Q500','Q1000','Q2000');
  for v=vars
    r=ri(v{1}); if isempty(r), fprintf('  %-12s (absent)\n',v{1}); continue; end
    s=Y(r,:)*100; fprintf('  %-12s %+10.5f %+10.5f %+10.5f %+10.5f %+10.5f\n', v{1}, s(40), s(200), s(500), s(1000), s(2000));
  end
end

ji=find(strcmp(M_.exo_names,'eps_i'),1);
jg=find(strcmp(M_.exo_names,'eps_g'),1);
vars={'yhat_au','ln_Q','ln_QN','ln_QN_nm','ln_N_star','ln_x_level'};
run('eps_i monetary', ji, 0.25, T,R,n,ri, vars);
run('eps_g govt',     jg, 1.0,  T,R,n,ri, vars);
fprintf('\n  NEUTRAL (no hysteresis) <=> ln_Q/ln_QN/ln_QN_nm -> ~0 by Q200 (gap yhat_au already reverts).\n');
