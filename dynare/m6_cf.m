% m6_cf.m -- M6 (2026-07-26) SCRATCH/UNTRACKED.
%   (a) au_pac_m6diag.mod = tracked mod + extra vars in the stoch_simul list ONLY
%       -> inertness check + exact term decomposition of the PVMODE_iuip==1 s_gap branch.
%   (b) au_pac_m6fix.mod  = m6diag + "- beta_s_tot * pcom_gap" in the PVMODE_iuip==1 branch.
% Reports eps_pcom AND eps_i IRFs, max|eig|, and the REGIME=0 bit-identity check.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m6_cf"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
OUT = '/Users/davidstephan/Documents/AUSPAC/research/m6_2026-07-26';
B = load(fullfile(OUT,'m6_baseline.mat')); B = B.res;

VARS = {'s_gap','pcom_gap','pv_i_uip','pi_au_gap','pi_us_gap','pi_us','i_10y','pi_c', ...
        'ibar_us','ustp_gap','nfa_gdp','nfa_bar','yhat_au','ln_Q','u_gap','u_meas_rep','dln_pcom'};
R = struct();

for which = {'m6diag','m6fix'}
  wn = which{1};
  for r = [0 1 2]
    clear oo_ M_ options_ ys0_ ex0_ estim_params_ bayestopt_;
    fprintf('\n########## %s REGIME=%d ##########\n', wn, r);
    eval(sprintf('dynare au_pac_%s.mod -DREGIME=%d nograph nolog noclearall', wn, r));
    sp = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_pcom'),strcmp(M_.exo_names,'eps_pcom')));
    si = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'),  strcmp(M_.exo_names,'eps_i')));
    scp = 10.0/sp; sci = 0.25/si;
    k = sprintf('%s_r%d', wn, r);
    for v = VARS
      f1 = [v{1} '_eps_pcom']; f2 = [v{1} '_eps_i'];
      if isfield(oo_.irfs,f1), R.(k).pcom.(v{1}) = oo_.irfs.(f1)(:)*scp; end
      if isfield(oo_.irfs,f2), R.(k).mon.(v{1})  = oo_.irfs.(f2)(:)*sci; end
    end
    ev = oo_.dr.eigval; ev = ev(isfinite(ev));
    R.(k).maxeig = max(abs(ev)); R.(k).n_exp = sum(abs(ev)>1+1e-6); R.(k).nfwd = M_.nsfwrd;
    for pn = {'alpha_s_uip','alpha_s_pi','alpha_s_rlong','alpha_s_nfa','beta_s_tot','rho_s'}
      R.(k).p.(pn{1}) = M_.params(strcmp(M_.param_names,pn{1}));
    end
  end
end

fmt = @(x) sprintf('%+.6f', x);
fprintf('\n\n================= M6 RESULTS =================\n');

%% 1. inertness of the var-list-only edit
fprintf('\n--- (1) au_pac_m6diag vs tracked au_pac : max|dS| on 10%% eps_pcom s_gap IRF ---\n');
for r=[0 1 2]
  d = max(abs(R.(sprintf('m6diag_r%d',r)).pcom.s_gap - B.(sprintf('r%d',r)).s_gap));
  fprintf('  REGIME=%d  max|delta| = %.3e   maxeig diag=%.6f base=%.6f\n', r, d, ...
      R.(sprintf('m6diag_r%d',r)).maxeig, B.(sprintf('r%d',r)).maxeig);
end

%% 2. REGIME=0 bit-identity of the FIX
fprintf('\n--- (2) REGIME=0 BIT-IDENTITY (fix present, other branch compiled) ---\n');
for f={'pcom','mon'}
  for v = VARS
    a = R.m6diag_r0.(f{1}); b = R.m6fix_r0.(f{1});
    if isfield(a,v{1}) && isfield(b,v{1})
      d = max(abs(a.(v{1})-b.(v{1})));
      if d>0, fprintf('  !! %s/%s max|delta|=%.3e\n', f{1}, v{1}, d); end
    end
  end
end
d0p = max(abs(R.m6fix_r0.pcom.s_gap - B.r0.s_gap));
d0m = max(abs(R.m6fix_r0.mon.s_gap  - R.m6diag_r0.mon.s_gap));
fprintf('  s_gap eps_pcom vs TRACKED baseline: max|delta| = %.3e\n', d0p);
fprintf('  s_gap eps_i    vs diag             : max|delta| = %.3e\n', d0m);
fprintf('  maxeig  diag_r0=%.9f  fix_r0=%.9f\n', R.m6diag_r0.maxeig, R.m6fix_r0.maxeig);

%% 3. term decomposition of the PVMODE_iuip==1 branch (baseline, no rho_s -> exact per period)
for r=[1 2]
  k = sprintf('m6diag_r%d', r); p = R.(k).p; G = R.(k).pcom;
  fprintf('\n--- (3) REGIME=%d s_gap TERM DECOMPOSITION, 10%% eps_pcom (pp of APPRECIATION = -100*term) ---\n', r);
  fprintf('  q     UIP-PV       PPP-leg      r_long        NFA/FEER       SUM        actual     apprec_elast\n');
  for t=[1 2 3 4 5 6 8 10 13 16 20]
    t_uip = -p.alpha_s_uip * G.pv_i_uip(t);
    t_ppp =  p.alpha_s_pi  * (G.pi_au_gap(t) - G.pi_us_gap(t));
    if t>1
      rl  = (G.i_10y(t-1)-G.pi_c(t-1)) - (G.ibar_us(t-1)+G.ustp_gap(t-1)-G.pi_us(t-1));
      tnf = G.nfa_gdp(t-1) - G.nfa_bar(t-1);
    else, rl=0; tnf=0; end
    t_rl = -p.alpha_s_rlong*rl; t_nf = -p.alpha_s_nfa*tnf;
    s = t_uip+t_ppp+t_rl+t_nf;
    fprintf('%3d %11.5f %11.5f %11.5f %13.5f %11.5f %11.5f %13.6f\n', t, ...
      -100*t_uip, -100*t_ppp, -100*t_rl, -100*t_nf, -100*s, -100*G.s_gap(t), ...
      -100*G.s_gap(t)/G.pcom_gap(t));
  end
end

%% 4. FIX effect on eps_pcom, REGIME=1/2
for r=[1 2]
  kb = sprintf('m6diag_r%d',r); kf = sprintf('m6fix_r%d',r);
  fprintf('\n--- (4) REGIME=%d  10%% eps_pcom : BASE vs FIX ---\n', r);
  fprintf('  maxeig  BASE=%.9f  FIX=%.9f   delta=%+.3e   n_exp %d->%d (nfwd %d)\n', ...
    R.(kb).maxeig, R.(kf).maxeig, R.(kf).maxeig-R.(kb).maxeig, R.(kb).n_exp, R.(kf).n_exp, R.(kf).nfwd);
  fprintf('   q   s_gap_BASE(%%)  s_gap_FIX(%%)   d(%%)      elast_BASE   elast_FIX   mech=100*b*pcom\n');
  for t=[1 2 3 4 5 6 8 10 13 16 20 30]
    sb=100*R.(kb).pcom.s_gap(t); sf=100*R.(kf).pcom.s_gap(t); pg=R.(kb).pcom.pcom_gap(t);
    fprintf('%4d %13.5f %13.5f %9.5f %12.6f %11.6f %14.5f\n', t, sb, sf, sf-sb, ...
      -sb/pg, -sf/pg, 100*R.(kf).p.beta_s_tot*pg);
  end
  [~,ib]=max(abs(R.(kb).pcom.s_gap)); [~,ifx]=max(abs(R.(kf).pcom.s_gap));
  fprintf('  s_gap PEAK  BASE %+.4f%% @Q%d  ->  FIX %+.4f%% @Q%d\n', ...
     100*R.(kb).pcom.s_gap(ib), ib, 100*R.(kf).pcom.s_gap(ifx), ifx);
  fprintf('  first apprec quarter  BASE Q%d  ->  FIX Q%d\n', ...
     find(R.(kb).pcom.s_gap<0,1), find(R.(kf).pcom.s_gap<0,1));
  % real-side spillover on the commodity shock
  for v={'yhat_au','ln_Q'}
    a=100*R.(kb).pcom.(v{1}); b=100*R.(kf).pcom.(v{1});
    [~,ia]=max(abs(a)); [~,ibx]=max(abs(b));
    fprintf('  %-8s eps_pcom peak BASE %+.4f%% @Q%d -> FIX %+.4f%% @Q%d ; max|d|=%.5f\n', ...
      v{1}, a(ia), ia, b(ibx), ibx, max(abs(b-a)));
  end
end

%% 5. MONETARY pins under the fix (these are the per-regime pinned lines)
fprintf('\n--- (5) 100bp eps_i under the FIX (per-regime pinned lines) ---\n');
for r=[1 2]
  kb=sprintf('m6diag_r%d',r); kf=sprintf('m6fix_r%d',r);
  fprintf('  REGIME=%d  max|delta| over eps_i IRFs:\n', r);
  for v={'s_gap','ln_Q','yhat_au','u_gap','u_meas_rep','pcom_gap'}
    a=R.(kb).mon.(v{1}); b=R.(kf).mon.(v{1});
    fprintf('     %-11s max|d|=%.3e   max|IRF_base|=%.3e\n', v{1}, max(abs(b-a)), max(abs(a)));
  end
  sb=100*R.(kb).mon.s_gap; sf=100*R.(kf).mon.s_gap;
  [~,i1]=max(abs(sb)); [~,i2]=max(abs(sf));
  fprintf('     s_gap peak BASE %+.3f%% @Q%d -> FIX %+.3f%% @Q%d\n', sb(i1),i1,sf(i2),i2);
end

save(fullfile(OUT,'m6_cf.mat'),'R');
fprintf('\n[m6_cf] done\n');
