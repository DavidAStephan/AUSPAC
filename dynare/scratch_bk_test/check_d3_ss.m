addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_d3.mod
% find dln_x, dln_x_nonres, ln_x_level in endo_names
nm = M_.endo_names;
ss = oo_.steady_state;
for tgt = {'dln_x','dln_x_nonres','dln_x_res','ln_x_level','x_gap','ln_x_eq','yhat_dom','iad'}
    idx = find(strcmp(nm, tgt{1}));
    if ~isempty(idx)
        fprintf('SS %-14s = %.6f\n', tgt{1}, ss(idx));
    else
        fprintf('SS %-14s : NOT FOUND\n', tgt{1});
    end
end
fprintf('g_y param = %.4f\n', M_.params(strcmp(M_.param_names,'g_y')));
fprintf('g_x param = %.4f\n', M_.params(strcmp(M_.param_names,'g_x')));
fprintf('max|SS| over ALL = %.6e\n', max(abs(ss)));
[mx,ix]=max(abs(ss)); fprintf('argmax SS var = %s = %.6f\n', nm{ix}, ss(ix));
