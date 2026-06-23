% diag_moments_regime.m -- regime-agnostic unconditional std of key rates/FX via dynare_resolve
% (works for backward AND forward-solved models). Compares i_10y/i_au std ratio (term-structure realism)
% Run: DYN_FLAGS=-DREGIME=N /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch diag_moments_regime
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=0'; end
eval(['dynare au_pac.mod ' flags ' nograph nolog']);
[A,B] = dynare_resolve(M_,options_,oo_);   % y_t-ys = A*(y_{t-1}-ys) + B*e_t  (solved reduced form)
n=M_.endo_nbr; ne=M_.exo_nbr;
% stochastic simulation (robust to unit roots: take stds of stationary vars only)
randn('seed',777);
Tsim=60000; Y=zeros(n,Tsim); S=chol(M_.Sigma_e+1e-14*eye(ne))';
for t=2:Tsim, Y(:,t)=A*Y(:,t-1)+B*(S*randn(ne,1)); end
burn=5000;
sd=@(nm) std(Y(find(strcmp(M_.endo_names,nm),1),burn:end));
vars={'i_au','i_10y','s_gap','pi_au','pi_w','yhat_au','u_gap','dln_c'};
fprintf('\n===== MOMENTS flags=%s =====\n', flags);
for v=1:numel(vars)
    nm=vars{v}; ii=find(strcmp(M_.endo_names,nm),1);
    if isempty(ii), fprintf('  %-9s absent\n',nm); continue; end
    fprintf('  std(%-9s) = %.4f\n', nm, sd(nm));
end
fprintf('  i_10y/i_au std ratio = %.3f  (DATA ~0.8-1.0; broken term structure -> low)\n', sd('i_10y')/sd('i_au'));
fprintf('  s_gap/i_au std ratio = %.3f\n', sd('s_gap')/sd('i_au'));
