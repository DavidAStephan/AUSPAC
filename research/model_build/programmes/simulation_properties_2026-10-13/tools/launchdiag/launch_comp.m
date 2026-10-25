root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 12; [initB, innov0B, exonB, lastB] = auspac_baseline(T); s = auspac_simul_bw(initB, T, innov0B);
V = {'AU_YER','AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_IG','AU_IV_L','AU_REST_DEM','AU_C_RDEV'};
rs = (lastB-1):(lastB+5); fprintf('LAUNCH %s\n', char(lastB));
for k = 1:numel(V)
  if ~ismember(V{k}, s.name), continue, end
  x = s{V{k}}(rs).data; fprintf('LC %-12s', V{k}); fprintf(' %10.3f', x); fprintf(' | dlog%%:'); fprintf(' %+7.2f', 100*diff(log(abs(x)))); fprintf('\n');
end
