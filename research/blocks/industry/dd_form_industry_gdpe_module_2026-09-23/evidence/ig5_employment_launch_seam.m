% the employment host's launch distance to its target, and a counterfactual rebase of it (model of record, R0; diagnosis only)
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
cal = fileread(fullfile(root,'parity','rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once')); nadd0 = rd('NADD');
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
for pass = 1:2
  if pass == 1, nadd = nadd0; else, nadd = nadd0 + D; end
  setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd));
  [initB, innov0B, exonB, lastB] = auspac_baseline(200); s0 = simul_backward_model(initB, 200, innov0B);
  dist = @(q) s0{'AU_N_TARGET'}(lastB+q).data - log(s0{'AU_N'}(lastB+q).data);
  if pass == 1, D = mean(arrayfun(dist, -11:0)); fprintf('LAUNCH-WINDOW (12 q) mean of AU_N_TARGET - log AU_N = %+.5f ; at Q0 %+.5f\n', D, dist(0)); D = -D; end
  fprintf('PASS %d NADD %+.6f\n q    TGT-logN   U_GAP     Y_GAP%%   N_LEVEL\n', pass, nadd);
  for q = [-3 -2 -1 0 1 2 3 4 5 6 8 10 12 16 20 40 100 200]
    fprintf('Q%-4d %+9.5f %+8.4f %+8.4f %+9.5f\n', q, dist(q), s0{'AU_U_GAP'}(lastB+q).data, 100*s0{'AU_Y_GAP'}(lastB+q).data, s0{'AU_N_LEVEL'}(lastB+q).data);
  end
end
