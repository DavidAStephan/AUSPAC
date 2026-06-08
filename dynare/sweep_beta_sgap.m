% sweep_beta_sgap.m -- with UIP restored (a_uip=0.15), re-balance beta_s_tot so the TOTAL
% commodity->AUD appreciation (direct ToT + monetary-reaction UIP) lands at the ratified ~-5.5%.
% Diagnosis (trace_sgap.m): beta_s_tot=0.003 was tuned with UIP amputated (a_uip=0.05) and so
% absorbed the monetary-reaction appreciation; restoring a_uip=0.15 turns that channel back on
% -> beta_s_tot double-counts (-12.5%). Sweep beta_s_tot at fixed a_uip=0.15, two a_pi values.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
i_uip=find(strcmp(M_.param_names,'alpha_s_uip'),1); i_pi=find(strcmp(M_.param_names,'alpha_s_pi'),1);
i_b=find(strcmp(M_.param_names,'beta_s_tot'),1);
row_y=find(strcmp(M_.endo_names,'yhat_au'),1); row_s=find(strcmp(M_.endo_names,'s_gap'),1);

function [yp,sp]=pk(T,R,j,tgt,n,H,ry,rs)
  Y=zeros(n,H); Y(:,1)=R(:,j)*tgt; for t=2:H,Y(:,t)=T*Y(:,t-1);end
  y=Y(ry,:)*100; s=Y(rs,:)*100; [~,a]=max(abs(y)); yp=y(a); [~,b]=max(abs(s)); sp=s(b);
end

H=400; A_UIP=0.15;
beta_grid=[0.0008 0.0010 0.0012 0.0015 0.0020 0.0025 0.0030];
jget=@(s) find(strcmp(M_.exo_names,s),1);
fprintf('\n========= beta_s_tot re-balance @ a_uip=0.15 =========\n');
fprintf('Target: PCOM s_gap ~ -5%% (in band <6%%, NEGATIVE=appreciation), monetary s_gap ~ -0.39%%\n');
for A_PI=[0.00 0.05]
 fprintf('\n--- a_pi = %.2f ---\n', A_PI);
 fprintf('%-9s | %-16s | %-16s | %-10s | %-10s\n','beta_tot','MON(eps_i)','PCOM(10%)','QUS s','WDR s');
 for b=beta_grid
  M_.params(i_uip)=A_UIP; M_.params(i_pi)=A_PI; M_.params(i_b)=b;
  g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
  [my,ms]=pk(T,R,jget('eps_i'),0.25,n,H,row_y,row_s);
  [py,ps]=pk(T,R,jget('eps_pcom'),10.0,n,H,row_y,row_s);
  [~,qs]=pk(T,R,jget('eps_q_us'),0.01,n,H,row_y,row_s);
  [~,ws]=pk(T,R,jget('eps_wdr'),1.0,n,H,row_y,row_s);
  fprintf('%-9.4f | y%+6.3f s%+7.3f | y%+6.3f s%+7.3f | %+8.4f | %+8.4f\n', b, my,ms, py,ps, qs, ws);
 end
end
fprintf('\nLegend: y=yhat_au peak%%, s=s_gap peak%%. Pick beta giving PCOM s ~ -5%% (sensible commodity-currency).\n');
