addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_d3.mod
nm = M_.endo_names;
ss = oo_.steady_state;
T = NaN(M_.endo_nbr,1);
% Dynare 7.0 sparse static residual:
resid = au_pac_d3.sparse.static_resid(ss, [oo_.exo_steady_state; oo_.exo_det_steady_state], M_.params);
fprintf('max|static resid| = %.6e\n', max(abs(resid)));
[mx,ix]=sort(abs(resid),'descend');
for k=1:6
  fprintf('  resid rank %d : eq#%d val=%.6e\n', k, ix(k), resid(ix(k)));
end
fprintf('Reported SS dln_x = %.8f, g_x=%.4f, g_x*(1-b1_x)=%.6f\n', ss(strcmp(nm,'dln_x')), ...
   M_.params(strcmp(M_.param_names,'g_x')), M_.params(strcmp(M_.param_names,'g_x'))*(1-M_.params(strcmp(M_.param_names,'b1_x'))));
