% m6_comfx.m -- M6 (2026-07-26) SCRATCH/UNTRACKED. COMFX x M6 interaction.
% Re-measures the gate triple under COMFX=1 with and without the M6 fix, and the
% Q1 commodity elasticity, so the COMFX header's calibration/measurement claims can be
% adjudicated on measurement rather than arithmetic.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m6_comfx"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
OUT = '/Users/davidstephan/Documents/AUSPAC/research/m6_2026-07-26';
Q = struct();
for which = {'m6diag','m6fix'}
  wn = which{1};
  for r = [0 1 2]
    clear oo_ M_ options_ ys0_ ex0_;
    fprintf('\n########## %s COMFX=1 REGIME=%d ##########\n', wn, r);
    eval(sprintf('dynare au_pac_%s.mod -DREGIME=%d -DCOMFX=1 nograph nolog noclearall', wn, r));
    sp = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_pcom'),strcmp(M_.exo_names,'eps_pcom')));
    scp = 10.0/sp;
    k = sprintf('%s_r%d', wn, r);
    Q.(k).s    = oo_.irfs.s_gap_eps_pcom(:)*scp;
    Q.(k).pcom = oo_.irfs.pcom_gap_eps_pcom(:)*scp;
    ev = oo_.dr.eigval; ev = ev(isfinite(ev));
    Q.(k).maxeig = max(abs(ev)); Q.(k).n_exp = sum(abs(ev)>1+1e-6); Q.(k).nfwd = M_.nsfwrd;
  end
end

fprintf('\n\n================= M6 x COMFX=1 =================\n');
fprintf('%-8s %-8s %-14s %-8s %-8s\n','mod','REGIME','max|eig|','n_exp','nfwd');
for which = {'m6diag','m6fix'}
  for r=[0 1 2]
    k=sprintf('%s_r%d',which{1},r);
    fprintf('%-8s %-8d %-14.9f %-8d %-8d\n', which{1}, r, Q.(k).maxeig, Q.(k).n_exp, Q.(k).nfwd);
  end
end
fprintf('\n  committed COMFX=1 header triple: VAR 1.000000 | HYBRID 1.087599 (<=1.088043) | full-MCE 2.216785 (<=2.221267)\n');

fprintf('\n--- Q1/Q4/Q8/Q13 APPRECIATION elasticity (pp/pp), COMFX=1 ---\n');
fprintf('%-8s %-8s %10s %10s %10s %10s\n','mod','REGIME','Q1','Q4','Q8','Q13');
for which = {'m6diag','m6fix'}
  for r=[0 1 2]
    k=sprintf('%s_r%d',which{1},r); e=@(t) -100*Q.(k).s(t)/Q.(k).pcom(t);
    fprintf('%-8s %-8d %10.6f %10.6f %10.6f %10.6f\n', which{1}, r, e(1),e(4),e(8),e(13));
  end
end
save(fullfile(OUT,'m6_comfx.mat'),'Q');
fprintf('\n[m6_comfx] done\n');
