function scratch_q2_pv2()
p=pars();
objs={'pv_u_gap',0.98,7,[]; 'pv_i',0.97,5,[]; 'pv_i_uip',0.92,5,[]; 'pv_r_lh_gap',0.95,5,6};
ss=[0.0042 0.00799017];
h0=cell(4,1);
Phi0=comp(p,0.0042);
for o=1:4
  e=zeros(9,1); e(objs{o,3})=1; if ~isempty(objs{o,4}), e(objs{o,4})=-1; end
  h0{o}=(1-objs{o,2})*(e'/(eye(9)-objs{o,2}*Phi0))*Phi0;
end
fprintf('%-14s %14s %14s %14s %14s\n','object','peak@0.0042','peak FROZEN-h','peak REGEN-h','regen/frozen');
for o=1:4
  be=objs{o,2}; e=zeros(9,1); e(objs{o,3})=1; if ~isempty(objs{o,4}), e(objs{o,4})=-1; end
  vals=zeros(3,1);
  for j=1:2
    Phi=comp(p,ss(j)); hR=(1-be)*(e'/(eye(9)-be*Phi))*Phi;
    % state path lagged: pv_t = h*state_{t-1}
    H=200; x=zeros(9,1); x(5)=0.25; st=zeros(9,H); st(:,1)=x;
    for t=2:H, x=Phi*x; st(:,t)=x; end
    pf=zeros(H,1); pr=zeros(H,1);
    for t=2:H, pf(t)=h0{o}*st(:,t-1); pr(t)=hR*st(:,t-1); end
    if j==1, vals(1)=extr(pf); else, vals(2)=extr(pf); vals(3)=extr(pr); end
  end
  fprintf('%-14s %14.6f %14.6f %14.6f %14.4f\n', objs{o,1}, vals(1), vals(2), vals(3), vals(3)/vals(2));
end
fprintf('\nmax|eig(Phi)|: 0.0042 -> %.6f ; 0.00799 -> %.6f\n', max(abs(eig(comp(p,0.0042)))), max(abs(eig(comp(p,0.00799017)))));
end
function v=extr(y), [~,i]=max(abs(y)); v=y(i); end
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
