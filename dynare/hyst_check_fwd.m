% hyst_check_fwd.m -- long-run neutrality for the FORWARD regimes (MCE=1, HYBRID=2).
% hyst_check.m only does VAR (backward T/R). Here we read oo_.irfs (200q, the stable
% forward solution) for a 100bp monetary shock and report potential/trend/level at
% horizons. A stable forward RE solution reverts to SS unless a shock loads a unit-root
% integrator; ln_N_star is the only labour integrator and must stay ~0 (lambda_hyst=0).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=1'; end
eval(['dynare au_pac.mod ' flags ' nograph noclearall']);
stdv=sqrt(diag(M_.Sigma_e)); j=find(strcmp(M_.exo_names,'eps_i'),1);
sc=0.25/stdv(j);   % 1-std -> 100bp
g=@(v) (isfield(oo_.irfs,[v '_eps_i'])*1) ;
get=@(v) oo_.irfs.([v '_eps_i'])(:).'*100*sc;
fprintf('\n=== %s : 100bp monetary, oo_.irfs (x100, 100bp) ===\n', flags);
fprintf('  lambda_hyst=%.3f\n', M_.params(strcmp(M_.param_names,'lambda_hyst')));
fprintf('  %-12s %9s %9s %9s %9s %9s\n','var','Q8','Q40','Q100','Q150','Q200');
for v={'yhat_au','ln_Q','ln_QN','ln_QN_nm','ln_N_star','ln_K_dw'}
  if isfield(oo_.irfs,[v{1} '_eps_i'])
    s=get(v{1}); s(end+1:200)=s(end);
    fprintf('  %-12s %+9.5f %+9.5f %+9.5f %+9.5f %+9.5f\n', v{1}, s(8),s(40),s(100),s(150),s(200));
  else
    fprintf('  %-12s (absent from irf list)\n', v{1});
  end
end
% ln_K_nm may be named ln_K_nm; try it
if isfield(oo_.irfs,'ln_K_nm_eps_i')
  s=get('ln_K_nm'); s(end+1:200)=s(end);
  fprintf('  %-12s %+9.5f %+9.5f %+9.5f %+9.5f %+9.5f\n','ln_K_nm',s(8),s(40),s(100),s(150),s(200));
end
fprintf('  REVERTING <=> ln_QN shrinking toward 0 over Q40->Q200; ln_N_star ~0 => no labour hysteresis.\n');
