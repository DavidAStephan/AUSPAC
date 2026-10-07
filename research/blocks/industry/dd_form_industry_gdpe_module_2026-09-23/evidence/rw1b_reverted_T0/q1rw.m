% Q1: does re-basing the real-wage anchor on the launch window remove the no-shock dip? (model of record, R0, diagnosis only)
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
[initB, innov0B, ~, lastB] = auspac_baseline(200); nB = lastB - initB.dates(1) + 1;
rw = initB{'AU_RW_L'}.data(1:nB); k = find(isfinite(rw), 12, 'last'); rwl = mean(rw(k));
fprintf('launch-window mean AU_RW_L = %+.4f (last %+.4f); au_wage_tar_const = %+.6f\n', rwl, rw(k(end)), P0(ip('au_wage_tar_const')));
Q = [1 2 4 5 6 8 10 12 16 20 40 100 200];
for v = 1:2
  M_.params = P0; if v == 2, M_.params(ip('au_wage_tar_const')) = P0(ip('au_wage_tar_const')) + rwl; end
  [iB, i0, ~, lB] = auspac_baseline(200); s = simul_backward_model(iB, 200, i0); rs = (lB+1):(lB+200); g = @(x) s{x}(rs).data;
  fprintf('\n%s\n q        ', string(ifelse(v==1,'RECORD','RW ANCHOR RE-BASED on the launch window'))); fprintf(' %8s', "Q"+string(Q)); fprintf('\n');
  R = {'u-gap pp', g('AU_U_GAP'); 'Y gap %', 100*g('AU_Y_GAP'); 'RW_L %', 100*g('AU_RW_L'); 'infl ann', 4*g('AU_PI_AU'); 'rate ann', 4*g('AU_I_AU'); 'cons-pot', 100*(log(g('AU_HH_COR'))-g('AU_YSTAR_L')); 'IB-pot', 100*(log(g('AU_IB'))-g('AU_YSTAR_L')); 'M-pot', 100*(log(g('AU_M'))-g('AU_YSTAR_L'))};
  for r = 1:size(R,1), x = R{r,2}; if r >= 6, x = x - x(1); end, fprintf('%-10s', R{r,1}); fprintf(' %+8.3f', x(Q)); fprintf('\n'); end
end
function r = ifelse(c,a,b), if c, r = a; else, r = b; end, end
