addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
T = 400; [init, innov0, exon, last] = auspac_baseline(T); s = simul_backward_model(init, T, innov0);
v = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_IG','AU_IV_L','AU_REST_DEM'};
for q = [1 50 100 200 300 400]
  d = last + q; y = s.AU_YER(d).data; fprintf('Q%-3d YER %10.1f |', q, y);
  for i = 1:numel(v), fprintf(' %s %6.3f', strrep(v{i},'AU_',''), s{v{i}}(d).data / y); end
  fprintf(' | growth YER %.3f YSTAR %.3f X %.3f M %.3f C %.3f %%/q\n', 100*(log(s.AU_YER(d).data)-log(s.AU_YER(d-1).data)), 100*(s.AU_YSTAR_L(d).data-s.AU_YSTAR_L(d-1).data), 100*(log(s.AU_X(d).data)-log(s.AU_X(d-1).data)), 100*(log(s.AU_M(d).data)-log(s.AU_M(d-1).data)), 100*(log(s.AU_HH_COR(d).data)-log(s.AU_HH_COR(d-1).data)));
end
fprintf('Y_GAP Q1 %.4f Q400 %.4f\n', s.AU_Y_GAP(last+1).data, s.AU_Y_GAP(last+400).data);
