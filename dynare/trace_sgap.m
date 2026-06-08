% trace_sgap.m -- decompose the s_gap IRF into its 4 forcing terms (2026-06-09, sgap-respec).
% Method (workplan §2): find WHICH channel carries the breach. s_gap law:
%   s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap-pi_us_gap) - beta_s_tot*pcom_gap + eps_s
% We print each term's path under eps_pcom (10%) and eps_i (monetary 0.25), at a chosen (a_uip,a_pi).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
i_uip=find(strcmp(M_.param_names,'alpha_s_uip'),1); i_pi=find(strcmp(M_.param_names,'alpha_s_pi'),1);
rho_s=M_.params(find(strcmp(M_.param_names,'rho_s'),1));
bstot=M_.params(find(strcmp(M_.param_names,'beta_s_tot'),1));

A_UIP=0.15; A_PI=0.00;   % the combo under investigation
M_.params(i_uip)=A_UIP; M_.params(i_pi)=A_PI;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1);

function trace_one(shock,tgt, T,R,n, A_UIP,A_PI,rho_s,bstot, row, M_, ne)
  j=find(strcmp(M_.exo_names,shock),1); H=60; Y=zeros(n,H); Y(:,1)=R(:,j)*tgt; for t=2:H,Y(:,t)=T*Y(:,t-1);end
  g=@(v) Y(row(v),:);
  sg=g('s_gap'); pv=g('pv_i_uip'); pad=g('pi_au_gap'); pus=g('pi_us_gap'); pc=g('pcom_gap');
  t_uip=-A_UIP*pv; t_pi=A_PI*(pad-pus); t_pcom=-bstot*pc;
  t_ar=[0, rho_s*sg(1:end-1)];
  [~,pk]=max(abs(sg));
  fprintf('\n=== %s (x%.2f) at a_uip=%.2f a_pi=%.2f ===  s_gap peak %+8.4f%% @Q%d\n',shock,tgt,A_UIP,A_PI,sg(pk)*100,pk);
  fprintf('  %-4s %10s %10s %10s %10s %10s  | %10s %10s %10s\n','Q','s_gap','AR(rho_s)','UIP','infl(pi)','pcom','pv_i_uip','pi_au_gap','pcom_gap');
  for q=[1 2 3 4 5 8 13 20 30]
    if q>H, continue; end
    fprintf('  Q%-3d %+9.4f %+10.4f %+10.4f %+10.4f %+10.4f  | %+9.4f %+9.4f %+9.4f\n', ...
      q, sg(q)*100, t_ar(q)*100, t_uip(q)*100, t_pi(q)*100, t_pcom(q)*100, pv(q)*100, pad(q)*100, pc(q)*100);
  end
  % peak-quarter contribution share (excl AR carryover): which forcing term dominates?
  fprintf('  PEAK Q%d forcing split (excl AR): UIP %+7.4f | infl %+7.4f | pcom %+7.4f  (%%pts of s_gap)\n', ...
    pk, t_uip(pk)*100, t_pi(pk)*100, t_pcom(pk)*100);
end

trace_one('eps_pcom',10.0, T,R,n, A_UIP,A_PI,rho_s,bstot, row, M_, ne);
trace_one('eps_i',0.25,    T,R,n, A_UIP,A_PI,rho_s,bstot, row, M_, ne);
