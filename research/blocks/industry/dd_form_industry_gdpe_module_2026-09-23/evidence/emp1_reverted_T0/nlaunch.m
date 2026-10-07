root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[iB, i0, exon, lB] = auspac_baseline(200); s = simul_backward_model(iB, 200, i0);
ip = @(n) M_.params(strcmp(M_.param_names,n));
fprintf('q     TGT-logNMKT   O-logNMKT   N_HAT     u-gap   N_LEVEL   ECMterm   dlogNMKT   Ygap\n');
for q = [-8 -4 -2 -1 0 1 2 3 4 6 8 12 20]
  d = lB + q; g = @(v) s{v}(d).data;
  fprintf('Q%-4d %+10.5f %+10.5f %+9.5f %+8.4f %+8.5f %+8.5f %+9.5f %+8.4f\n', q, g('AU_N_TARGET')-log(g('AU_N_MKT')), g('AU_N_O')-log(g('AU_N_MKT')), g('AU_N_HAT'), g('AU_U_GAP'), g('AU_N_LEVEL'), ip('au_ecm_pac_n')*(g('AU_N_TARGET')-log(g('AU_N_MKT'))), 100*(log(g('AU_N_MKT'))-log(s{'AU_N_MKT'}(d-1).data)), 100*g('AU_Y_GAP'));
end
nb = lB - iB.dates(1) + 1; dh = iB{'AU_N_TARGET'}.data(1:nb) - log(iB{'AU_N_MKT'}.data(1:nb)); k = find(isfinite(dh), 12, 'last');
fprintf('history TGT - logNMKT: launch-window mean %+.5f, launch %+.5f, full mean %+.5f\n', mean(dh(k)), dh(k(end)), mean(dh(isfinite(dh))));
