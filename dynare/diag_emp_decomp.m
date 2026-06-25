% diag_emp_decomp.m -- decompose the +0.09 aggregate employment residual under +1% TFP
% into its four sector contributions (REGIME=0). Confirms which sector employments fail to
% return to the population trend (only nm-market was rebuilt to net productivity).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
row=@(v) find(strcmp(M_.endo_names,v),1);
par=@(p) M_.params(find(strcmp(M_.param_names,p),1));
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
j=find(strcmp(M_.exo_names,'eps_lambdaN_LR'),1);
H=800; Y=zeros(n,H); Y(:,1)=R(:,j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
LR=@(v) Y(row(v),H);

snm=par('share_n_nm'); snmk=par('share_n_nmk'); sm=par('share_n_m'); sag=par('share_n_ag');
e_nm=LR('ln_n_level_nm'); e_nmk=LR('ln_N_nmk'); e_m=LR('ln_N_m'); e_ag=LR('ln_N_ag');
q_nmk=LR('ln_Q_nmk'); q_m=LR('ln_Q_m'); q_ag=LR('ln_Q_ag');

fprintf('\n=== Aggregate employment LR (+1%% TFP) decomposition ===\n');
fprintf('  ln_n_level = (snm - snmk - sag)*N_nm + snmk*N_nmk + sm*N_m + sag*N_ag\n');
fprintf('  shares: nm=%.3f nmk=%.3f m=%.3f ag=%.3f\n', snm,snmk,sm,sag);
fprintf('  %-22s %10s %10s %12s\n','sector','emp LR','weight','contrib');
w_nm=snm-snmk-sag;
fprintf('  %-22s %+10.5f %10.4f %+12.5f\n','nm-market (rebuilt)', e_nm, w_nm, w_nm*e_nm);
fprintf('  %-22s %+10.5f %10.4f %+12.5f   (ln_Q_nmk=%+.4f, n_q_nmk=%.4f)\n','non-market', e_nmk, snmk, snmk*e_nmk, q_nmk, par('n_q_nmk'));
fprintf('  %-22s %+10.5f %10.4f %+12.5f   (ln_Q_m  =%+.4f, n_q_m  =%.4f)\n','mining', e_m, sm, sm*e_m, q_m, par('n_q_m'));
fprintf('  %-22s %+10.5f %10.4f %+12.5f   (ln_Q_ag =%+.4f, n_q_ag =%.4f)\n','agriculture', e_ag, sag, sag*e_ag, q_ag, par('n_q_ag'));
fprintf('  %-22s %10s %10s %+12.5f\n','SUM', '','', w_nm*e_nm + snmk*e_nmk + sm*e_m + sag*e_ag);
fprintf('  %-22s %10s %10s %+12.5f\n','actual ln_n_level (IRF)', '','', LR('ln_n_level'));
fprintf('========================================================\n');
