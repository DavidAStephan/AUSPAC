addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_d3.mod
ev = oo_.dr.eigval; m = abs(ev);
fprintf('\n===== D3 (drift-activation, stationary target kept) =====\n');
fprintf('solved=%d edim=%d n_exp(>1+1e-9)=%d n_unit(~1)=%d max|eig|=%.10f\n', ...
  (isfield(oo_,'dr')&&isfield(oo_.dr,'ghx')&&~isempty(oo_.dr.ghx)), oo_.dr.edim, ...
  sum(m>1+1e-9), sum(abs(m-1)<1e-6), max(m));
maxss = max(abs(oo_.steady_state));
fprintf('max|SS|=%.4e (expect NONZERO since dln_x SS=g_x)\n', maxss);
fprintf('=========================================================\n');
