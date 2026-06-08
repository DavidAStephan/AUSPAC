% probe_45.m -- §4.4 (rho_pcomgap persistence) + §4.5 (commodity -> mining-capacity -> resource-export channel).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
ri=@(v) find(strcmp(M_.endo_names,v),1);
jp=find(strcmp(M_.exo_names,'eps_pcom'),1);
H=60; Y=zeros(n,H); Y(:,1)=R(:,jp)*10.0; for t=2:H,Y(:,t)=T*Y(:,t-1);end
g=@(v) Y(ri(v),:);

fprintf('\n== §4.4 commodity-gap persistence (rho_pcom=%.2f on dln_pcom, rho_pcomgap=%.2f on pcom_gap) ==\n', ...
  M_.params(strcmp(M_.param_names,'rho_pcom')), M_.params(strcmp(M_.param_names,'rho_pcomgap')));
pc=g('pcom_gap'); dp=g('dln_pcom');
fprintf('  %-10s %8s %8s %8s %8s %8s %8s %8s\n','var','Q1','Q2','Q4','Q8','Q12','Q20','Q40');
for v={'dln_pcom','pcom_gap'}
  s=g(v{1}); fprintf('  %-10s %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f\n', v{1}, s(1),s(2),s(4),s(8),s(12),s(20),s(40));
end
hl = find(abs(pc) < 0.5*max(abs(pc)),1);  % crude half-life of pcom_gap
fprintf('  pcom_gap peak %.3f @Q%d ; crude half-life ~Q%d\n', pc(find(abs(pc)==max(abs(pc)),1)), find(abs(pc)==max(abs(pc)),1), hl);

fprintf('\n== §4.5 commodity -> mining investment -> capacity -> resource exports ==\n');
fprintf('  %-12s %8s %8s %8s %8s %8s %8s %8s\n','var','Q1','Q2','Q4','Q8','Q13','Q21','Q40');
for v={'pcom_gap','ib_m_hat','dln_ib_m','ln_QN_m','q_m_gap','dln_x_res','ln_x_eq','ln_x_level'}
  r=ri(v{1}); if isempty(r), fprintf('  %-12s (absent)\n',v{1}); continue; end
  s=Y(r,:); fprintf('  %-12s %8.4f %8.4f %8.4f %8.4f %8.4f %8.4f %8.4f\n', v{1}, s(1),s(2),s(4),s(8),s(13),s(21),s(40));
end
fprintf('  (w_x_res=%.3f routes resource exports to mining capacity ln_QN_m; beta_x=%.2f on world demand)\n', ...
  M_.params(strcmp(M_.param_names,'w_x_res')), M_.params(strcmp(M_.param_names,'beta_x')));
