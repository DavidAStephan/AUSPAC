addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
try
    dynare au_pac_d1.mod
    ev     = oo_.dr.eigval;
    n_exp  = sum(abs(ev) > 1 + 1e-9);
    n_unit = sum(abs(abs(ev) - 1) < 1e-6);
    maxeig = max(abs(ev));
    solved = isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));
    edim   = NaN; if isfield(oo_.dr,'edim'), edim = oo_.dr.edim; end
    fprintf('\n===== D1 BK TEST RESULT =====\n');
    fprintf('solved=%d  edim=%d  n_exp(|.|>1)=%d  n_unit(|.|~1)=%d  max|eig|=%.6f\n', solved, edim, n_exp, n_unit, maxeig);
    % list the largest few eigenvalues
    [s,ix]=sort(abs(ev),'descend');
    fprintf('top eigenvalue moduli: ');
    fprintf('%.6f ', s(1:min(8,numel(s))));
    fprintf('\n=============================\n');
catch ME
    fprintf('\n===== D1 BK TEST: DYNARE THREW =====\n');
    fprintf('%s\n', ME.message);
    fprintf('====================================\n');
end
