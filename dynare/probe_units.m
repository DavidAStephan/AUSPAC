addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
fn=fieldnames(oo_.irfs);
gp=@(v) (max(abs(oo_.irfs.(v))));
sd=@(e) sqrt(M_.Sigma_e(strcmp(M_.exo_names,e),strcmp(M_.exo_names,e)));
fprintf('\n=== Dynare NATIVE 1-std IRFs (model units), peak |yhat_au| ===\n');
for e={'eps_i','eps_g','eps_pcom','eps_q','eps_q_us','eps_wdr'}
  v=['yhat_au_' e{1}];
  if isfield(oo_.irfs,v)
    fprintf('  %-9s (std=%.4f): peak|yhat_au|=%.5f  (1pp-shock equiv: %.5f)\n', e{1}, sd(e{1}), gp(v), gp(v)/sd(e{1})*1.0);
  end
end
fprintf('\n  g_y=%.4f  (SS quarterly growth, %%/q)\n', M_.params(strcmp(M_.param_names,'g_y')));
fprintf('  dln_g SS should = g_y. yhat_au is a %% gap (us_ygap data). So native IRF is already in %%-points.\n');
