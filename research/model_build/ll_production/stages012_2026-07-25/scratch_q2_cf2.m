% Q2 sigma_q counterfactual, refined: repin_irf-exact metrics + fixed-point trough match
% + s_gap/i_10y profile (the abs-max pin convention flips sign as sigma_q rises).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
ix=find(strcmp(M_.param_names,'sigma_q'),1);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
H=200;

% ---- belief companion (MODEL units), replicated from the .mod belief block ----
bp.lambda_q=M_.params(find(strcmp(M_.param_names,'lambda_q'),1));
gp=@(s) M_.params(find(strcmp(M_.param_names,s),1));
bp.delta=gp('delta'); bp.phi_g=gp('phi_g_belief'); bp.rho_g=gp('rho_g_belief');
bp.rho_qm=gp('rho_qm_belief'); bp.psi_wd=gp('psi_qm_wd_belief');
bp.rho_nmk=gp('rho_nmk'); bp.bx=gp('beta_nmk_xed'); bp.bc=gp('beta_nmk_c'); bp.rho_dw=gp('rho_dw');
bp.a1_i=gp('a1_i'); bp.alpha_i=gp('alpha_i_belief'); bp.beta_u=gp('beta_u_belief');
bp.lam_pi=gp('lambda_pi_belief'); bp.kap_pi=gp('kappa_pi_belief');
bp.rho_u=gp('rho_u_gap'); bp.okun=gp('okun_coeff'); bp.lq_us=gp('lambda_q_us_belief');
bp.wq=[gp('w_qn_nm')+gp('w_qn_ag'), gp('w_qn_m'), gp('w_qn_nmk'), gp('w_qn_dw')];
bp.wo=[gp('w_okun_nm'), gp('w_okun_m'), gp('w_okun_nmk'), 0];

btr=@(s) belief_trough(bp,s);
LRf=@(s) 25*s/(1-bp.lambda_q);

live=@(s) live_trough(M_,oo_,ss,ix,s,row('yhat_au'),col('eps_i'),n,ne,H);

fprintf('\n### fixed point: companion trough == live trough(sigma_q) ###\n');
lo=0.0042; hi=0.02;
for it=1:120
  mid=(lo+hi)/2;
  if btr(mid) - live(mid) > 0, lo=mid; else, hi=mid; end
end
sfp=(lo+hi)/2;
fprintf('FIXED-POINT sigma_q = %.8f | companion %.6f%% | live %.6f%% | LR %.5f%%\n', ...
   sfp, btr(sfp), live(sfp), LRf(sfp));
fprintf('naive (live pin FROZEN at -0.3694) trough-match sigma_q = 0.00827053\n');
fprintf('  live trough AT that value = %.6f%%\n', live(0.00827053));

fprintf('\n### per-candidate live pins (repin_irf metric: abs-max over 200q) ###\n');
cands=[0.0042 0.0050 0.0059 0.0065 0.0070 0.00827053 sfp 0.0090];
fprintf('%10s %9s %9s %9s %9s %9s %9s %9s %9s %9s %9s %9s\n', ...
 'sigma_q','yhat_au','@Q','ln_Q','@Q','sgapQ6','sgapMAX','@Q','i10yQ2','i10yMAX','@Q','u_gap');
for s=cands
  M_.params(ix)=s;
  g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
    M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne);
  T=-(J0\Jm1);R=-(J0\Jexo);
  P=@(v,sh,tgt) irfp(T,R,row(v),col(sh),tgt,H);
  y=100*P('yhat_au','eps_i',0.25); [~,qy]=max(abs(y));
  q=100*P('ln_Q','eps_i',0.25); [~,qq]=max(abs(q));
  sg=100*P('s_gap','eps_i',0.25); [~,qs]=max(abs(sg));
  i10=P('i_10y','eps_i',0.25); [~,qi]=max(abs(i10));
  ug=100*P('u_gap','eps_i',0.25); [~,qu]=max(abs(ug));
  fprintf('%10.6f %9.4f %9d %9.4f %9d %9.4f %9.4f %9d %9.4f %9.4f %9d %9.4f\n', ...
    s,y(qy),qy,q(qq),qq,sg(6),sg(qs),qs,i10(2),i10(qi),qi,ug(qu));
end

fprintf('\n### wider pin set at 3 candidates ###\n');
vars={'pi_au','piQ','pi_w','pi_c','d2y_gap','wealth_gap','ln_c_level','yhat_nm','dln_ib','ln_N'};
pct={'pi_au','piQ','pi_w','pi_c'};
for s=[0.0042 0.0059 sfp]
  M_.params(ix)=s;
  g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
    M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne);
  T=-(J0\Jm1);R=-(J0\Jexo);
  ev=eig(T);
  fprintf('-- sigma_q=%.8f  max|eig(T)|=%.12f  #>1+1e-6=%d  #>1+1e-9=%d\n', ...
     s, max(abs(ev)), sum(abs(ev)>1+1e-6), sum(abs(ev)>1+1e-9));
  for j=1:numel(vars)
    v=vars{j}; rv=row(v); if isempty(rv), fprintf('   %-12s ABSENT\n',v); continue; end
    sc=100; if any(strcmp(v,pct)), sc=1; end
    y=sc*irfp(T,R,rv,col('eps_i'),0.25,H); [~,qz]=max(abs(y));
    fprintf('   %-12s %+9.4f @Q%d\n', v, y(qz), qz);
  end
  % commodity + foreign
  for pr={{'eps_pcom',10,'yhat_au'},{'eps_pcom',10,'ln_Q'},{'eps_pcom',10,'s_gap'}, ...
          {'eps_q_us',0.01,'yhat_au'},{'eps_g',1.0,'yhat_au'}}
    p=pr{1}; y=100*irfp(T,R,row(p{3}),col(p{1}),p{2},H); [~,qz]=max(abs(y));
    fprintf('   %-9s %-10s %+11.6f @Q%d\n', p{1}, p{3}, y(qz), qz);
  end
end
M_.params(ix)=0.0042;

% --- trade-off table ---
fprintf('\n### trade-off table ###\n');
fprintf('%10s %9s %9s %10s %10s %10s\n','sigma_q','LR%%','LRerr%%','beliefTr','liveTr','trRatio');
for s=[0.0042 0.0050 0.0055 0.0059 0.0065 0.0070 0.0075 0.00827053 sfp 0.0090]
  bt=btr(s); lt=live(s);
  fprintf('%10.6f %9.4f %9.1f %10.4f %10.4f %10.4f\n', s, LRf(s), 100*(LRf(s)/0.3250-1), bt, lt, bt/lt);
end

function y=irfp(T,R,rv,cs,tgt,H)
 y=zeros(H,1); x=tgt*R(:,cs); y(1)=x(rv);
 for h=2:H, x=T*x; y(h)=x(rv); end
end
function tr=live_trough(M_,oo_,ss,ix,s,rv,cs,n,ne,H)
 M_.params(ix)=s;
 g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
 Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne);
 T=-(J0\Jm1);R=-(J0\Jexo);
 y=100*irfp(T,R,rv,cs,0.25,H); tr=min(y);
end
function tr=belief_trough(p,s)
 n=9;A0=eye(n);A1=zeros(n);
 A1(1,1)=p.lambda_q;A1(1,5)=-s;A1(1,6)=s;A1(1,8)=p.delta;A1(1,9)=p.phi_g;A1(9,9)=p.rho_g;
 A1(2,2)=p.rho_qm;A1(2,8)=p.psi_wd;
 A1(3,3)=p.rho_nmk;A1(3,8)=p.bx;A1(3,1)=p.bc;A1(4,4)=p.rho_dw;
 A1(6,6)=p.lam_pi;A1(6,[1 2 3 4])=p.kap_pi*p.wq;
 A0(7,[1 2 3 4])=-p.okun*p.wo;A1(7,7)=p.rho_u;
 A0(5,7)=p.beta_u*100;A1(5,5)=p.a1_i;A1(5,6)=p.alpha_i;A1(8,8)=p.lq_us;
 Phi=A0\A1;H=100;x=zeros(n,1);x(5)=0.25;pa=zeros(H,1);pa(1)=x(1);
 for t=2:H,x=Phi*x;pa(t)=x(1);end
 tr=min(100*pa);
end
