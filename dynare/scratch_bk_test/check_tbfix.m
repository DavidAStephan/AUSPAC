addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_d1_tbfix.mod
ev = oo_.dr.eigval;
m  = abs(ev);
fprintf('\n===== D1 + tb_gap-fix (x_gap instead of ln_x_level) =====\n');
fprintf('solved=%d edim=%d  n_exp(|.|>1e-9)=%d  max|eig|=%.8f\n', ...
   (isfield(oo_,'dr')&&isfield(oo_.dr,'ghx')&&~isempty(oo_.dr.ghx)), oo_.dr.edim, sum(m>1+1e-9), max(m));
[s,~]=sort(m,'descend');
fprintf('top moduli: '); fprintf('%.8f ', s(1:7)); fprintf('\n');
fprintf('=========================================================\n');
