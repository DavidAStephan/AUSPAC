root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[iB, i0, exon, lB] = auspac_baseline(200); s = simul_backward_model(iB, 200, i0);
fprintf('q     TGT-logPQ  PQ_NM_CYC  PQ_HAT  infl_ann  PIW_GAP  RW_L  ECMterm\n');
ip = @(n) M_.params(strcmp(M_.param_names,n));
for q = [-4 -2 -1 0 1 2 3 4 6 8 12 20]
  d = lB + q; g = @(v) s{v}(d).data;
  fprintf('Q%-4d %+9.4f %+9.4f %+8.4f %+8.3f %+8.4f %+8.4f %+8.4f\n', q, g('AU_PQ_TARGET')-log(g('AU_PQ_NM')), g('AU_PQ_NM_CYC'), g('AU_PQ_HAT'), 4*g('AU_PI_AU'), g('AU_PIW_GAP'), 100*g('AU_RW_L'), ip('au_ecm_pac_pq')*(g('AU_PQ_TARGET')-log(g('AU_PQ_NM'))));
end
jr = find(strcmp(exon,'res_AU_PQ_O')); jh = find(strcmp(exon,'res_AU_PQ_NM'));
fprintf('projection res_AU_PQ_O Q1 %+.5f ; res_AU_PQ_NM Q1 %+.5f\n', i0.data(1,jr), i0.data(1,jh));
