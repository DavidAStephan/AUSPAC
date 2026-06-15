% probe_w1_sweep.m -- calibrate a_rKB_uc to the HYBRID eps_i->yhat_au trough.
% Compile once (REGIME=2), then re-solve stoch_simul over a grid of a_rKB_uc.
% Target: restore HYBRID baseline trough -0.3032% while max|eig| stays < 1.088167.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=2 nograph
idx = find(strcmp(M_.param_names,'a_rKB_uc'),1);
stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'),strcmp(M_.exo_names,'eps_i'))); sc=0.25/stdv;
options_.noprint=1; options_.nograph=1; options_.irf=200;
grid = [40 51.6 65 80 95 110 130];
fprintf('\n==== a_rKB_uc sweep (HYBRID; baseline trough -0.3032%%, band max|eig|<=1.088167) ====\n');
for val = grid
  M_.params(idx)=val;
  try
    [info,oo_,options_,M_]=stoch_simul(M_,options_,oo_,{'yhat_au','dln_ib'});
  catch ME
    fprintf('a_rKB_uc=%6.1f : stoch_simul threw: %s\n', val, ME.message); continue
  end
  if info(1)~=0, fprintf('a_rKB_uc=%6.1f : BK/solve fail info=%d\n', val, info(1)); continue; end
  v=oo_.irfs.yhat_au_eps_i*sc*100;[~,q]=max(abs(v));
  vi=oo_.irfs.dln_ib_eps_i*sc*100;[~,qi]=max(abs(vi));
  ev=oo_.dr.eigval; me=max(abs(ev(isfinite(ev))));
  fprintf('a_rKB_uc=%6.1f : yhat_au %+.4f%%@Q%d  dln_ib %+.4f%%@Q%d  max|eig|=%.6f\n', val, v(q), q, vi(qi), qi, me);
end
fprintf('================================================================\n');
