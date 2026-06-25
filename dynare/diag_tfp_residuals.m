% diag_lambdaN_residuals.m -- trace the residual permanent rate (+0.04), employment (+0.09),
% and dwellings (0.95) under a permanent +1% labour-aug TFP shock (REGIME=0, production).
% Scaling: divide IRF by stderr(eps_lambdaN_LR) so ln_lambdaN -> +1.0 in the LR; all readings are
% then elasticities (response per +1% TFP). Decomposes the employment LR identity and the
% Taylor LR identity to localise each residual.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
row=@(v) find(strcmp(M_.endo_names,v),1);
par=@(p) M_.params(find(strcmp(M_.param_names,p),1));
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
fprintf('\nmax|eig(T)| = %.6f  (must be <1 for a valid backward companion)\n', max(abs(eig(T))));

j=find(strcmp(M_.exo_names,'eps_lambdaN_LR'),1);
sd=sqrt(M_.Sigma_e(j,j));
H=800; Y=zeros(n,H); Y(:,1)=R(:,j); for t=2:H, Y(:,t)=T*Y(:,t-1); end   % per-UNIT shock (no sd) => ln_lambdaN->1
get=@(v,q) (isempty(row(v))*NaN) + (~isempty(row(v)))*Y(max(row(v),1),q);

qs=[40 120 400 800];
vars={'ln_lambdaN','ln_Q','ln_QN','yhat_au', ...
      'ln_QN_nm','ln_QN_m','ln_QN_nmk','ln_QN_dw','ln_QN_ag', ...
      'ln_K_nm','ln_K_dw','ln_pot_trend','ln_Leff_cyc', ...
      'ln_n_level','ln_n_level_nm','n_hat','pac_expectation_pac_n_nm', ...
      'yhat_nm','u_gap','i_gap','i_au','pi_au_gap','lfp_gap', ...
      'ib_hat','ih_hat','pac_expectation_pac_ib_nm','pac_expectation_pac_ih'};
fprintf('\n=== LR elasticities to +1%% TFP (per-unit eps_lambdaN_LR; ln_lambdaN->1.0) ===\n');
fprintf('  %-28s', 'variable'); for q=qs, fprintf('  Q%-7d',q); end; fprintf('\n');
for i=1:numel(vars)
  v=vars{i}; if isempty(row(v)), fprintf('  %-28s  (absent)\n',v); continue; end
  fprintf('  %-28s', v); for q=qs, fprintf('  %+8.4f', Y(row(v),q)); end; fprintf('\n');
end

% ---- LR (Q800) values for the identity decompositions ----
LR=@(v) Y(row(v),H);
b0_n=par('b0_n'); b5_n=par('b5_n'); rho_n_aux=par('rho_n_aux'); a_n_y=par('a_n_y');
lambda_i=par('lambda_i'); alpha_i_live=par('alpha_i_live'); beta_u=par('beta_u'); phi_lfp=par('phi_lfp');
nh=LR('n_hat'); pac=LR('pac_expectation_pac_n_nm'); yhnm=LR('yhat_nm'); emp=LR('ln_n_level_nm');
ug=LR('u_gap'); ig=LR('i_gap'); pig=LR('pi_au_gap'); lfp=LR('lfp_gap'); empAgg=LR('ln_n_level');

fprintf('\n=== EMPLOYMENT LR identity: ln_n_level_nm = n_hat + (pac + b5_n*yhat_nm)/b0_n ===\n');
fprintf('  b0_n=%.4f  b5_n=%.4f  rho_n_aux=%.3f  a_n_y=%.3f\n', b0_n,b5_n,rho_n_aux,a_n_y);
fprintf('  n_hat (target)                         = %+8.5f   (should ->0: TFP-invariant)\n', nh);
fprintf('  pac_expectation_pac_n_nm (frozen lit)  = %+8.5f\n', pac);
fprintf('  b5_n*yhat_nm                           = %+8.5f   (yhat_nm=%+.5f)\n', b5_n*yhnm, yhnm);
fprintf('  => (pac + b5_n*yhat_nm)/b0_n            = %+8.5f\n', (pac+b5_n*yhnm)/b0_n);
fprintf('  predicted ln_n_level_nm                = %+8.5f\n', nh+(pac+b5_n*yhnm)/b0_n);
fprintf('  actual   ln_n_level_nm (IRF)           = %+8.5f\n', emp);
fprintf('  --- counterfactual if PAC were growth-neutral (pac=0): %+8.5f\n', nh+(b5_n*yhnm)/b0_n);

fprintf('\n=== TAYLOR LR identity: i_gap = alpha_i_live*pi_au_gap - beta_u*u_gap ===\n');
fprintf('  alpha_i_live=%.3f  beta_u=%.3f  lambda_i=%.4f\n', alpha_i_live,beta_u,lambda_i);
fprintf('  alpha_i_live*pi_au_gap                 = %+8.5f   (pi_au_gap=%+.5f)\n', alpha_i_live*pig, pig);
fprintf('  -beta_u*u_gap                          = %+8.5f   (u_gap=%+.5f)\n', -beta_u*ug, ug);
fprintf('  predicted i_gap                        = %+8.5f\n', alpha_i_live*pig - beta_u*ug);
fprintf('  actual    i_gap (IRF)                  = %+8.5f\n', ig);

fprintf('\n=== u_gap LR identity: u_gap = -ln_n_level + phi_lfp*lfp_gap ===\n');
fprintf('  -ln_n_level (aggregate)                = %+8.5f\n', -empAgg);
fprintf('  phi_lfp*lfp_gap                        = %+8.5f   (phi_lfp=%.2f, lfp_gap=%+.5f)\n', phi_lfp*lfp, phi_lfp, lfp);
fprintf('  predicted u_gap                        = %+8.5f\n', -empAgg + phi_lfp*lfp);
fprintf('  actual    u_gap (IRF)                  = %+8.5f\n', ug);

% ---- decompose the frozen employment PAC into its gap loadings ----
fprintf('\n=== pac_expectation_pac_n_nm decomposition (loading * LR-gap) ===\n');
drivers={'yhat_nm','q_m_gap','yhat_nmk_gap','yhat_dw_gap','i_gap','i_gap', ...
         'pi_au_gap','u_gap','yhat_us','pi_us_gap','ibar','pibar_au','pibar_us', ...
         'piQ','pi_m','dln_pcom','dln_pop_bar','n_hat'};
loadnm={'h_pac_n_nm_var_yhat_nm_lag_1','h_pac_n_nm_var_q_m_gap_lag_1','h_pac_n_nm_var_yhat_nmk_gap_lag_1', ...
        'h_pac_n_nm_var_yhat_dw_gap_lag_1','h_pac_n_nm_var_i_gap_lag_1','h_pac_n_nm_var_i_gap_lag_lag_1', ...
        'h_pac_n_nm_var_pi_au_gap_lag_1','h_pac_n_nm_var_u_gap_lag_1','h_pac_n_nm_var_yhat_us_lag_1', ...
        'h_pac_n_nm_var_pi_us_gap_lag_1','h_pac_n_nm_var_ibar_lag_1','h_pac_n_nm_var_pibar_au_lag_1', ...
        'h_pac_n_nm_var_pibar_us_lag_1','h_pac_n_nm_var_piQ_lag_1','h_pac_n_nm_var_pi_m_lag_1', ...
        'h_pac_n_nm_var_dln_pcom_lag_1','h_pac_n_nm_var_dln_pop_bar_lag_1','h_pac_n_nm_var_n_hat_lag_1'};
csum=par('h_pac_n_nm_constant');
fprintf('  %-16s %10s %10s %12s\n','driver','loading','LR-value','contrib');
fprintf('  %-16s %10s %10.5f %12.6f\n','constant','',1.0,csum);
tot=csum;
for i=1:numel(drivers)
  d=drivers{i}; L=par(loadnm{i}); if isempty(row(d)), continue; end
  val=Y(row(d),H); c=L*val; tot=tot+c;
  fprintf('  %-16s %10.5f %+10.5f %+12.6f\n', d, L, val, c);
end
fprintf('  %-16s %10s %10s %+12.6f   (vs IRF pac=%+.6f)\n','TOTAL','','',tot,pac);
fprintf('==============================================================\n');
