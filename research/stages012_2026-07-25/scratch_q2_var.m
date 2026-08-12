function scratch_q2_var()
base=struct('lambda_q',0.6769,'delta',0.0033,'phi_g_belief',0.0284,'rho_g_belief',0.8823, ...
 'rho_qm_belief',0.6301,'psi_qm_wd_belief',0.0467,'rho_nmk',0.2134,'beta_nmk_xed',0.08, ...
 'beta_nmk_c',0.12,'rho_dw',0.945,'a1_i',0.85,'alpha_i_belief',0.0441,'beta_u_belief',0.099, ...
 'lambda_pi_belief',0.2531,'kappa_pi_belief',5.1182,'rho_u_gap',0.9123,'okun_coeff',-0.1143, ...
 'lambda_q_us_belief',0.8954);
wqA=[0.5830+0.0213, 0.1180, 0.1849, 0.0928];  % ag folded (mod)
wqB=[0.5830, 0.1180, 0.1849, 0.0928];         % ag not folded
wo =[0.885216, 0.006637, 0.108147, 0];
for v=1:2
  if v==1, wq=wqA; else, wq=wqB; end
  [tr,h,cr]=f(base,0.0042,wq,wo);
  fprintf('variant %d: trough %.6f @h=%d cumratio %.6f\n',v,tr,h,cr);
end
end
function [tr,h,cr]=f(p,s,wq,wo)
n=9;A0=eye(n);A1=zeros(n);
A1(1,1)=p.lambda_q;A1(1,5)=-s;A1(1,6)=s;A1(1,8)=p.delta;A1(1,9)=p.phi_g_belief;A1(9,9)=p.rho_g_belief;
A1(2,2)=p.rho_qm_belief;A1(2,8)=p.psi_qm_wd_belief;
A1(3,3)=p.rho_nmk;A1(3,8)=p.beta_nmk_xed;A1(3,1)=p.beta_nmk_c;A1(4,4)=p.rho_dw;
A1(6,6)=p.lambda_pi_belief;A1(6,[1 2 3 4])=p.kappa_pi_belief*wq;
A0(7,[1 2 3 4])=-p.okun_coeff*wo;A1(7,7)=p.rho_u_gap;
A0(5,7)=p.beta_u_belief*100;A1(5,5)=p.a1_i;A1(5,6)=p.alpha_i_belief;A1(8,8)=p.lambda_q_us_belief;
Phi=A0\A1;H=100;x=zeros(n,1);x(5)=0.25;pa=zeros(H,1);ip=zeros(H,1);pa(1)=x(1);ip(1)=x(5);
for t=2:H,x=Phi*x;pa(t)=x(1);ip(t)=x(5);end
y=100*pa;[tr,h]=min(y);cr=sum(y(1:25))/sum(ip(1:25));
end
