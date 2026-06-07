addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_d3.mod
% Evaluate static residuals at oo_.steady_state
nm = M_.endo_names;
ss = oo_.steady_state;
% locate dln_x equation residual by computing static model
[resid, ~] = feval([M_.fname '.static'], ss, [oo_.exo_steady_state; oo_.exo_det_steady_state], M_.params);
fprintf('max|static resid| = %.6e\n', max(abs(resid)));
[mx,ix]=sort(abs(resid),'descend');
fprintf('top 8 residual eqs (index:value):\n');
for k=1:8
  fprintf('  eq %d : resid=%.6e\n', ix(k), resid(ix(k)));
end
% find which equation index is dln_x: search the host. Use M_.equations_tags
fprintf('\nReported SS dln_x = %.6f, g_x=%.4f\n', ss(strcmp(nm,'dln_x')), M_.params(strcmp(M_.param_names,'g_x')));
