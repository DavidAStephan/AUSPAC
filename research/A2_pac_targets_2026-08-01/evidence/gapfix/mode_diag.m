% mode_diag.m -- top NON-unit eigenmodes: modulus, half-life, cycle period, top loadings.
% Run with -sd <variant_dir> after run_variant (reuses saved build). Writes mode_diag.txt.
vdir = pwd;
S = load(fullfile(vdir,'au_pac','Output','au_pac_results.mat'),'M_','oo_');
M_ = S.M_; oo_ = S.oo_;
n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
g1 = full(au_pac.dynamic_g1(repmat(ys,3,1), zeros(1,ne), M_.params, ys, ...
      M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n);
T = -(J0\Jm1);
[V,D] = eig(T); ev = diag(D); aev = abs(ev);
nonunit = find(abs(aev-1) >= 1e-6);
[~,o] = sort(aev(nonunit),'descend'); nonunit = nonunit(o);
fid = fopen(fullfile(vdir,'mode_diag.txt'),'w');
fprintf(fid,'mode_diag | %s\n', vdir);
fprintf(fid,'unit roots: %d ; top-10 NON-unit modes:\n', sum(abs(aev-1)<1e-6));
for k = 1:10
  j = nonunit(k); m = aev(j); th = angle(ev(j));
  hl = log(0.5)/log(m);
  if abs(th) > 1e-8, per = 2*pi/abs(th); ps = sprintf('%8.1fq', per); else, ps = '    real'; end
  fprintf(fid,'  #%2d |ev|=%.6f  half-life %7.1fq  cycle period %s  (%+.6f %+.6fi)\n', k, m, hl, ps, real(ev(j)), imag(ev(j)));
end
% top loadings of the leading non-unit mode
j = nonunit(1); v1 = V(:,j); [~,ol] = sort(abs(v1),'descend');
fprintf(fid,'\nleading non-unit mode |ev|=%.6f -- top-15 |loading|:\n', aev(j));
for k = 1:15
  i = ol(k);
  fprintf(fid,'  %-24s |load|=%.4f\n', M_.endo_names{i}, abs(v1(i)));
end
% and the leading COMPLEX (oscillatory) mode if the leader is real
if abs(imag(ev(j))) < 1e-8
  jc = 0;
  for k = 2:numel(nonunit)
    if abs(imag(ev(nonunit(k)))) > 1e-8, jc = nonunit(k); break; end
  end
  if jc > 0
    v2 = V(:,jc); [~,ol2] = sort(abs(v2),'descend');
    fprintf(fid,'\nleading OSCILLATORY mode |ev|=%.6f period %.1fq -- top-15 |loading|:\n', aev(jc), 2*pi/abs(angle(ev(jc))));
    for k = 1:15
      i = ol2(k);
      fprintf(fid,'  %-24s |load|=%.4f\n', M_.endo_names{i}, abs(v2(i)));
    end
  end
end
fclose(fid);
type(fullfile(vdir,'mode_diag.txt'));
fprintf('[mode_diag] DONE\n');
