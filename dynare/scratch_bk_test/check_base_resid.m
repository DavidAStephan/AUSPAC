addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_base.mod
ss = oo_.steady_state;
resid = au_pac_base.static_resid(ss, [oo_.exo_steady_state; oo_.exo_det_steady_state], M_.params);
fprintf('BASELINE max|static resid| = %.6e\n', max(abs(resid)));
[mx,ix]=sort(abs(resid),'descend');
fprintf('top 8 baseline residuals (eq#:val):\n');
for k=1:8
  fprintf('  eq#%d : %.6e\n', ix(k), resid(ix(k)));
end
fprintf('num residuals > 0.1 = %d\n', sum(abs(resid)>0.1));
