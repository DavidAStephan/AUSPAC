% Proxy for the SECOND-ORDER (regen) effect: recompute the PV h-loadings on the 9-state
% model-unit belief companion at each sigma_q. NOT the production generator (that reads
% aux_consumption.mod's esat_consumption var_model with extra states) -- a scoped proxy.
function scratch_q2_pv()
p=pars();
labs={'b_yhat_nm','b_q_m_gap','b_yhat_nmk','b_yhat_dw','b_i_gap','b_pi_au_gap','b_u_gap','b_yhat_us','b_g_gap'};
objs = {'pv_u_gap',0.98,7,[]; 'pv_i',0.97,5,[]; 'pv_i_uip',0.92,5,[]; 'pv_r_lh_gap',0.95,5,6};
modlit.pv_u_gap  =[-0.024122433927 -0.000358193655 -0.000531655193 -0.000903871462 +0.000871762548 -0.000143502613 +0.099389428056 -0.002318674866 -0.007273413914];
modlit.pv_i      =[+2.036258836898 +0.044336200048 +0.055387150793 +0.122269190539 +0.076351449924 +0.022120028299 -8.167744334583 +0.190051130913 +0.567536814908];
modlit.pv_i_uip  =[+3.539538145957 +0.076808531636 +0.103270009320 +0.145014712316 +0.215742662069 +0.043341325213 -15.653062251100 +0.061242045361 +0.753034208959];
modlit.pv_r_lh_gap=[+2.368074067486 -0.038704148073 +0.001907080613 -0.169835353667 +0.141467028320 +0.014145596040 -12.492227275610 +0.163687296856 +0.638000415196];
for o=1:size(objs,1)
  nm=objs{o,1}; be=objs{o,2}; f1=objs{o,3}; f2=objs{o,4};
  fprintf('\n=== %s (beta=%.2f) ===\n', nm, be);
  fprintf('%-14s %14s %14s %14s %14s %10s\n','state','MOD literal','proxy@0.0042','proxy@0.00799','proxy@0.00827','d%% @fp');
  H=cell(3,1); ss=[0.0042 0.00799017 0.00827053];
  for j=1:3
    Phi=comp(p,ss(j)); k=9; e=zeros(k,1); e(f1)=1; if ~isempty(f2), e(f2)=-1; end
    H{j} = (1-be)*(e'/(eye(k)-be*Phi))*Phi;
  end
  ml=modlit.(nm);
  for i=1:9
    d = 100*(H{2}(i)/H{1}(i)-1);
    fprintf('%-14s %14.6f %14.6f %14.6f %14.6f %10.2f\n', labs{i}, ml(i), H{1}(i), H{2}(i), H{3}(i), d);
  end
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
