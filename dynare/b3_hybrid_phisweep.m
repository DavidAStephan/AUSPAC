% b3_hybrid_phisweep.m -- B: is the HYBRID gate (0.000444 headroom) safe across the phi_pc grid?
% One Dynare build (au_pac_b2erpt.mod, -DREGIME=2 -DERPTLAG=1), then re-solve per phi_pc.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
setenv('DYN_FLAGS','');
RG = str2double(getenv('B3_REGIME'));
eval(sprintf('dynare au_pac_b2erpt.mod -DREGIME=%d -DCOMFX=1 -DERPTLAG=1 nograph nolog noclearall', RG));
BANDS = [1.000001, 2.221267, 1.088043]; COMM = [1.000000, 2.216785, 1.087599];
fid = fopen('b3_hybrid_phisweep.txt','a');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
pp('=== REGIME=%d  band %.6f  committed %.6f   %s ===', RG, BANDS(RG+1), COMM(RG+1), datestr(now,31));
for ph = [0.00 0.25 0.50 0.65 0.75 0.85 0.90 0.95]
  set_param_value('phi_pc', ph);
  [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
  if info(1) ~= 0
      pp('  phi_pc %.2f : resol INFO=%d (%d) -- NO SOLUTION', ph, info(1), info(2));
      continue
  end
  mx = max(abs(dr.eigval)); nexp = sum(abs(dr.eigval) > 1+1e-9);
  st = 'PASS'; if mx > BANDS(RG+1)+1e-12, st='*** BREACH ***'; end
  pp('  phi_pc %.2f : max|eig| %.6f  (headroom %+.6f)  n_exp=%d nfwd=%d  %s', ...
     ph, mx, BANDS(RG+1)-mx, nexp, M_.nfwrd, st);
end
pp('');
fclose(fid);
