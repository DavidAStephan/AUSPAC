addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_d1_nonfa.mod
ev = oo_.dr.eigval; m = abs(ev);
fprintf('\n===== D1 + nfa/tb DECOUPLED from ln_x_level (nfa made stationary) =====\n');
fprintf('solved=%d edim=%d n_exp(>1+1e-9)=%d n_unit(~1)=%d max|eig|=%.10f\n', ...
  (isfield(oo_,'dr')&&isfield(oo_.dr,'ghx')&&~isempty(oo_.dr.ghx)), oo_.dr.edim, ...
  sum(m>1+1e-9), sum(abs(m-1)<1e-6), max(m));
[s,~]=sort(m,'descend'); fprintf('top moduli: '); fprintf('%.10f ', s(1:7)); fprintf('\n');
fprintf('=======================================================================\n');
