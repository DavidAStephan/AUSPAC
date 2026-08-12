function scratch_q2_dcb()
p=pars();
fprintf('%12s %14s %14s %12s\n','sigma_q','beliefDCgain','beliefTrough','LR_pct');
for s=[0.0042 0.0050 0.0059 0.0065 0.0070 0.00799017 0.00827053 0.0090]
  Phi=comp(p,s); x0=zeros(9,1); x0(5)=0.25; z=(eye(9)-Phi)\x0;
  dc=100*z(1)/z(5);
  H=200; x=x0; pa=zeros(H,1); pa(1)=x(1);
  for t=2:H, x=Phi*x; pa(t)=x(1); end
  fprintf('%12.6f %14.6f %14.6f %12.5f\n', s, dc, min(100*pa), 25*s/(1-p.lambda_q));
end
end
function p=pars()
p=struct('lambda_q',0.6769,'delta',0.0033,'phi_g',0.0284,'rho_g',0.8823,'rho_qm',0.6301, ...
 'psi_wd',0.0467,'rho_nmk',0.2134,'bx',0.08,'bc',0.12,'rho_dw',0.945,'a1_i',0.85, ...
 'alpha_i',0.0441,'beta_u',0.099,'lam_pi',0.2531,'kap_pi',5.1182,'rho_u',0.9123, ...
 'okun',-0.1143,'lq_us',0.8954);
p.wq=[0.5830+0.0213 0.1180 0.1849 0.0928]; p.wo=[0.885216 0.006637 0.108147 0];
end
function Phi=comp(p,s)
n=9;A0=eye(n);A1=zeros(n);
A1(1,1)=p.lambda_q;A1(1,5)=-s;A1(1,6)=s;A1(1,8)=p.delta;A1(1,9)=p.phi_g;A1(9,9)=p.rho_g;
A1(2,2)=p.rho_qm;A1(2,8)=p.psi_wd;A1(3,3)=p.rho_nmk;A1(3,8)=p.bx;A1(3,1)=p.bc;A1(4,4)=p.rho_dw;
A1(6,6)=p.lam_pi;A1(6,[1 2 3 4])=p.kap_pi*p.wq;
A0(7,[1 2 3 4])=-p.okun*p.wo;A1(7,7)=p.rho_u;
A0(5,7)=p.beta_u*100;A1(5,5)=p.a1_i;A1(5,6)=p.alpha_i;A1(8,8)=p.lq_us;
Phi=A0\A1;
end
