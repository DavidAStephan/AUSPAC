% decompose_gap_vs_gdp.m -- WHY are the output-gap fall (-0.081%) and the real-GDP
% fall (-0.379%) so different? Decompose ln_Q = ln_QN (potential) + yhat_au (gap) over
% time for the 100bp monetary shock, and trace the potential channel
% investment -> capital -> potential-growth -> potential-level (a double integral).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; H=140;
ji=find(strcmp(M_.exo_names,'eps_i'),1); stdv=sqrt(diag(M_.Sigma_e)); sc=0.25/stdv(ji); ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
Y=zeros(n,H);Y(:,1)=R(:,ji)*stdv(ji);for t=2:H,Y(:,t)=T*Y(:,t-1);end
vi=@(v)find(strcmp(M_.endo_names,v),1);
row=@(v) Y(vi(v),:)*sc;            % model-unit IRF scaled to 100bp

lnQ=row('ln_Q')*100; gap=row('yhat_au')*100; pot=row('ln_QN')*100; potnm=row('ln_QN_nm')*100;
dib=row('dln_ib')*100; dknm=row('dln_k_nm')*100; dystar=row('dln_y_star_nm')*100; uck=row('uc_k'); iau=row('i_au');

fid=fopen('decompose_gap_vs_gdp_report.txt','w'); P=@(varargin) fprintf(fid,varargin{:});
P('============ WHY ln_Q FALL (-0.38%%) != yhat_au FALL (-0.08%%) : ln_Q = ln_QN + yhat_au ============\n');
P('alpha_nm=%.2f  delta_k=%.4f  g_y=%.2f  rho_ynm=%.2f  | capital AR root 1-delta_k-g_y/100 = %.4f\n', ...
  M_.params(find(strcmp(M_.param_names,'alpha_nm'))), M_.params(find(strcmp(M_.param_names,'delta_k'))), ...
  M_.params(find(strcmp(M_.param_names,'g_y'))), M_.params(find(strcmp(M_.param_names,'rho_ynm'))), ...
  1 - M_.params(find(strcmp(M_.param_names,'delta_k'))) - M_.params(find(strcmp(M_.param_names,'g_y')))/100);

P('\n--- the identity over time (ln_Q = potential ln_QN + gap yhat_au), %% ---\n');
P('  %3s %10s %10s %10s %8s   %s\n','Q','ln_Q','ln_QN(pot)','yhat(gap)','id-chk','share of ln_Q');
for q=[1 2 4 8 12 20 30 40 57 80 100 140]
  if q>H, continue; end
  idchk = lnQ(q)-(pot(q)+gap(q));
  if abs(lnQ(q))>1e-9, sp=100*pot(q)/lnQ(q); sg=100*gap(q)/lnQ(q); else, sp=nan; sg=nan; end
  P('  %3d %+10.4f %+10.4f %+10.4f %+8.0e   pot %3.0f%% / gap %3.0f%%\n', q, lnQ(q), pot(q), gap(q), idchk, sp, sg);
end
[gT,gq]=min(gap); [pT,pq]=min(pot); [qT,qq]=min(lnQ);
P('\n  GAP trough      %+8.4f%% @Q%-3d  (fast: rho_ynm=%.2f -> reverts by ~Q%d)\n', gT, gq, M_.params(find(strcmp(M_.param_names,'rho_ynm'))), 10);
P('  POTENTIAL trough%+8.4f%% @Q%-3d  (slow: capital double-integral)\n', pT, pq);
P('  ln_Q trough     %+8.4f%% @Q%-3d\n', qT, qq);
P('  => at the GDP trough, potential explains %.0f%% and the gap %.0f%% of the fall.\n', 100*pot(qq)/lnQ(qq), 100*gap(qq)/lnQ(qq));

P('\n--- the POTENTIAL channel: investment -> capital growth -> potential growth -> potential level ---\n');
P('  %3s %12s %12s %12s %12s\n','Q','dln_ib','dln_k_nm','dln_y*_nm','ln_QN(level)');
for q=[1 2 4 8 12 20 30 40 57 80]
  if q>H, continue; end
  P('  %3d %+11.4f%% %+11.4f%% %+11.4f%% %+11.4f%%\n', q, dib(q), dknm(q), dystar(q), pot(q));
end
% verify the integrator: ln_QN(t) ~= cumsum(dln_y_star_nm deviation)
cumdy = cumsum(dystar);
P('\n  integrator check: ln_QN(Q57)=%+.4f vs cumsum(dln_y*_nm)(Q57)=%+.4f (potential = running sum of potential-growth dips)\n', pot(57), cumdy(57));
P('  capital-growth dln_k_nm stays negative for the first %d quarters (AR root 0.9791, half-life ~33q),\n  so potential growth dln_y*_nm = alpha_nm*dln_k_nm stays negative and ln_QN keeps falling until ~Q%d.\n', ...
  sum(dknm(1:80)<0), pq);

P('\n--- the GAP channel for contrast (demand, fast-reverting) ---\n');
P('  yhat_au:  Q1 %+.4f  Q4 %+.4f  Q8 %+.4f  Q12 %+.4f  Q20 %+.4f  (reverts; rho_ynm=%.2f)\n', ...
  gap(1),gap(4),gap(8),gap(12),gap(20), M_.params(find(strcmp(M_.param_names,'rho_ynm'))));
fclose(fid); type('decompose_gap_vs_gdp_report.txt');
