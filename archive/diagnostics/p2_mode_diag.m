% p2_mode_diag.m -- one-off P2 diagnostic: which variables load the explosive backward mode?
% Run: matlab -sd archive -batch "p2_mode_diag"  (REGIME=0). Temporary; delete after P2.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
T = -(J0 \ Jm1);
[V,D] = eig(T);
ev = diag(D);
[~,ix] = sort(abs(ev),'descend');
fprintf('top eigenvalues by modulus:\n');
for k=1:8
    fprintf('  %2d: %.6f  (%.6f %+.6fi)\n', k, abs(ev(ix(k))), real(ev(ix(k))), imag(ev(ix(k))));
end
shown = 0;
for k=1:numel(ix)
    lam = ev(ix(k));
    if abs(lam) > 1.0001
        v = abs(V(:,ix(k))); v = v/max(v);
        [vs,vi] = sort(v,'descend');
        fprintf('\nEXPLOSIVE mode |eig|=%.6f — top 25 variable loadings:\n', abs(lam));
        for j=1:25
            fprintf('  %-24s %.4f\n', M_.endo_names{vi(j)}, vs(j));
        end
        shown = shown + 1;
        if shown >= 2, break, end
    end
end
if shown==0, fprintf('no explosive mode above 1.0001\n'); end
