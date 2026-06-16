% probe_commodity.m -- 10% commodity-price (eps_pcom) IRF, production VAR (REGIME=0).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph nolog;
idx = strcmp(M_.exo_names,'eps_pcom'); sc = 10.0/sqrt(M_.Sigma_e(idx,idx));
fprintf('\n===== commodity (10pct eps_pcom) IRF, VAR =====\n');
for nm = {'yhat_au','ln_Q','s_gap','pi_au','dln_ib_m','q_m_gap'}
  fn=[nm{1} '_eps_pcom'];
  if isfield(oo_.irfs,fn)
    v=oo_.irfs.(fn)*sc; if any(strcmp(nm{1},{'pi_au','s_gap'})), v=v*1; else, v=v*100; end
    [pk,q]=max(abs(v(1:40)));
    fprintf('  %-9s peak %+.4f%% @Q%-3d  end(Q200) %+.4f\n', nm{1}, v(q), q, oo_.irfs.(fn)(end)*sc*(1+99*~any(strcmp(nm{1},{'pi_au','s_gap'}))));
  end
end
fprintf('================================================\n');
