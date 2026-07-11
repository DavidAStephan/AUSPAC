% diag_ss_resid.m -- find which equation(s) carry the static-residual at dr.ys
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
ys = oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'diag_ss_resid', 'assert', false);   % C5: shared helper (non-fatal -- this script exists to DIAGNOSE a bad SS)
r = au_pac.static_resid(ys, zeros(M_.exo_nbr,1), M_.params);
[~, idx] = sort(abs(r), 'descend');
fprintf('\nTOP STATIC RESIDUALS:\n');
for k=1:12
  i = idx(k); nm = '(unnamed)';
  for t=1:size(M_.equations_tags,1)
    if M_.equations_tags{t,1}==i && strcmp(M_.equations_tags{t,2},'name')
      nm = M_.equations_tags{t,3}; break;
    end
  end
  fprintf('  eq %3d  resid % .4e   name=%s\n', i, r(i), nm);
end
