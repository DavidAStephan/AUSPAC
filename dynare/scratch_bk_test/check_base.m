addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_base.mod
ev = oo_.dr.eigval; m = abs(ev);
fprintf('\n===== BASELINE (unedited) =====\n');
fprintf('solved=%d edim=%d n_exp(>1+1e-9)=%d n_unit(~1)=%d max|eig|=%.10f\n', ...
  (isfield(oo_,'dr')&&isfield(oo_.dr,'ghx')&&~isempty(oo_.dr.ghx)), oo_.dr.edim, ...
  sum(m>1+1e-9), sum(abs(m-1)<1e-6), max(m));
[s,~]=sort(m,'descend');
fprintf('roots in [0.9999,1.0001]: '); ss=s(s>=0.9999 & s<=1.0001); fprintf('%.10f ', ss(1:min(6,numel(ss)))); fprintf('...(%d total)\n', numel(ss));
fprintf('===============================\n');
