% m7_feer_diag.m -- M7 diagnostician: verify the NFA/FEER attribution of the medium-horizon
% commodity appreciation, decompose the nfa_gdp forcing, quantify the FEER loop gain, and run
% counterfactual sweeps of alpha_s_nfa / theta_nfa / nfa_reval in REGIME=0 (exact T/R algebra).
% Does NOT edit au_pac.mod. Writes m7_feer_diag_out.txt (gitignored).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog

n=M_.endo_nbr; ne=M_.exo_nbr;
gi=@(v) find(strcmp(M_.endo_names,v),1); ei=@(v) find(strcmp(M_.exo_names,v),1);
pix=@(v) find(strcmp(M_.param_names,v),1);
H=200; L={};

[T,R]=m7TR(M_,oo_,n,ne);
Yb=m7sim(T,R,ei('eps_pcom'),10.0,H,ne);
G=@(Y,nm) Y(gi(nm),:);
pv=@(v) M_.params(pix(v));
rho_s=pv('rho_s'); a_uip=pv('alpha_s_uip'); a_pi=pv('alpha_s_pi'); b_st=pv('beta_s_tot');
a_rl=pv('alpha_s_rlong'); a_nfa=pv('alpha_s_nfa'); th_nfa=pv('theta_nfa'); rvl=pv('nfa_reval');
w_x=pv('w_x'); w_xr=pv('w_x_res'); w_m=pv('w_m'); w_m_ne=pv('w_m_ne'); w_m_e=pv('w_m_e');
phifo=pv('phi_fo'); w_qnm=pv('w_qn_m'); lam_p=pv('lambda_pcom'); rho_p=pv('rho_pcom');
th_rer=pv('theta_rer_com');

L{end+1}='===== M7 FEER DIAGNOSTIC (REGIME=0, exact T/R, eps_pcom=10pp) =====';
L{end+1}=sprintf('params: rho_s=%.4f alpha_s_uip=%.4f alpha_s_pi=%.4f beta_s_tot=%.6f alpha_s_rlong=%.4f alpha_s_nfa=%.6f',rho_s,a_uip,a_pi,b_st,a_rl,a_nfa);
L{end+1}=sprintf('        theta_nfa=%.4f nfa_reval=%.4f w_x=%.4f w_x_res=%.4f phi_fo=%.4f w_qn_m=%.4f lambda_pcom=%.4f rho_pcom=%.4f theta_rer_com=%.4f',th_nfa,rvl,w_x,w_xr,phifo,w_qnm,lam_p,rho_p,th_rer);

%% 1. baseline profile
sg=G(Yb,'s_gap'); pg=G(Yb,'pcom_gap'); dlnp=G(Yb,'dln_pcom'); nfa=G(Yb,'nfa_gdp'); nfab=G(Yb,'nfa_bar');
tb=G(Yb,'tb_gap'); io=G(Yb,'inc_out_gap'); appr=-100*sg;
L{end+1}=''; L{end+1}='--- 1. BASELINE PROFILE (appreciation-positive pp) ---';
L{end+1}=sprintf('%4s %10s %10s %10s %10s %10s %10s %10s','q','pcom_gap','dln_pcom','apprec','elast','nfa_gdp','tb_gap','inc_out');
for t=[1 2 3 4 6 8 10 12 13 14 16 20 26 40]
  L{end+1}=sprintf('%4d %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f',t,pg(t),dlnp(t),appr(t),appr(t)/pg(t),nfa(t),tb(t),io(t));
end
[pk,ipk]=max(appr);
L{end+1}=sprintf('peak apprec = %.4f pp @Q%d (model-sign s_gap = %.4f%%)',pk,ipk,-pk);

%% 2. five-leg rho_s-accumulated attribution
F=zeros(5,H);
i10=G(Yb,'i_10y'); pic=G(Yb,'pi_c'); ibu=G(Yb,'ibar_us'); ust=G(Yb,'ustp_gap'); pius=G(Yb,'pi_us');
for t=1:H
  F(1,t)=-a_uip*Yb(gi('pv_i_uip'),t);
  F(2,t)= a_pi*(Yb(gi('pi_au_gap'),t)-Yb(gi('pi_us_gap'),t));
  F(3,t)=-b_st*pg(t);
  if t>1
    F(4,t)=-a_rl*(((i10(t-1))-(pic(t-1)))-((ibu(t-1)+ust(t-1))-(pius(t-1))));
    F(5,t)=-a_nfa*(nfa(t-1)-nfab(t-1));
  end
end
C=zeros(5,H);
for k=1:5, acc=0; for t=1:H, acc=rho_s*acc+F(k,t); C(k,t)=acc; end, end
lab={'UIP-PV','PPP','beta_s_tot','r_long','NFA/FEER'};
L{end+1}=''; L{end+1}='--- 2. rho_s-ACCUMULATED ATTRIBUTION (pp apprec) ---';
L{end+1}=sprintf('%4s %10s %10s %10s %10s %10s %10s %10s %8s','q',lab{:},'SUM','actual','NFA_pct');
for t=[1 2 4 6 8 13 16 20 40]
  L{end+1}=sprintf('%4d %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %8.2f',t,-100*C(1,t),-100*C(2,t),-100*C(3,t),-100*C(4,t),-100*C(5,t),-100*sum(C(:,t)),appr(t),100*(-100*C(5,t))/appr(t));
end
L{end+1}=sprintf('SHARES @Q13 (pct): UIP-PV %.2f | PPP %.2f | beta_s_tot %.2f | r_long %.2f | NFA/FEER %.2f | resid %.3e', ...
  100*(-100*C(1,13))/appr(13),100*(-100*C(2,13))/appr(13),100*(-100*C(3,13))/appr(13),100*(-100*C(4,13))/appr(13),100*(-100*C(5,13))/appr(13),-100*sum(C(:,13))-appr(13));

%% 3. decompose nfa_gdp
xg=G(Yb,'x_gap'); mne=G(Yb,'m_ne_gap'); me=G(Yb,'m_e_gap');
Fn=zeros(4,H);
for t=1:H
  Fn(1,t)=100*(-w_x*xg(t)+w_m*(w_m_ne*mne(t)+w_m_e*me(t)));
  Fn(2,t)=w_xr*w_x*pg(t);
  Fn(3,t)=-io(t);
  if t==1, Fn(4,t)=rvl*100*sg(t); else, Fn(4,t)=rvl*100*(sg(t)-sg(t-1)); end
end
Cn=zeros(4,H);
for k=1:4, acc=0; for t=1:H, acc=(1-th_nfa)*acc+Fn(k,t); Cn(k,t)=acc; end, end
labn={'tb_VOLUME','tb_ToT_pcom','minus_inc_out','FX_reval'};
L{end+1}=''; L{end+1}='--- 3. nfa_gdp DECOMPOSITION (pp of GDP, (1-theta_nfa)-accumulated) ---';
L{end+1}=sprintf('%4s %14s %14s %14s %14s %12s %12s','q',labn{:},'SUM','actual');
for t=[1 2 4 8 13 20 40]
  L{end+1}=sprintf('%4d %14.4f %14.4f %14.4f %14.4f %12.4f %12.4f',t,Cn(1,t),Cn(2,t),Cn(3,t),Cn(4,t),sum(Cn(:,t)),nfa(t));
end

%% 4. analytic FEER sub-block
A=[rho_s,-a_nfa; rvl*100*(rho_s-1),(1-th_nfa)-rvl*100*a_nfa];
A0=[rho_s,0; rvl*100*(rho_s-1),(1-th_nfa)];
L{end+1}=''; L{end+1}='--- 4. ANALYTIC FEER SUB-BLOCK (s_gap,nfa_gdp) with all other legs exogenous ---';
L{end+1}=sprintf('A  = [%.6f %.6f ; %.6f %.6f]',A(1,1),A(1,2),A(2,1),A(2,2));
e1=sort(real(eig(A)),'descend'); e0=sort(real(eig(A0)),'descend');
L{end+1}=sprintf('eig(A)  (alpha_s_nfa=%.4f) = %.6f , %.6f',a_nfa,e1(1),e1(2));
L{end+1}=sprintf('eig(A0) (alpha_s_nfa=0)      = %.6f , %.6f   [uncoupled roots rho_s=%.4f, 1-theta_nfa=%.4f]',e0(1),e0(2),rho_s,1-th_nfa);
L{end+1}=sprintf('=> coupling moves the dominant root %.6f -> %.6f (half-life %.1fq -> %.1fq)',e0(1),e1(1),log(0.5)/log(e0(1)),log(0.5)/log(e1(1)));

%% 5. counterfactual sweep
base_params=M_.params;
L{end+1}=''; L{end+1}='--- 5. COUNTERFACTUAL SWEEP (REGIME=0), appreciation-positive pp/pp ---';
L{end+1}=sprintf('%-28s %8s %8s %8s %8s %8s %10s %8s %8s | %9s %9s %9s','config','elQ1','elQ4','elQ8','elQ13','elQ20','peak@q','pi_auQ1','yhat_pk','mon_min','mon_max','mon_swing');
sweeps={ ...
 'BASE',                       {'alpha_s_nfa'},[0.002]; ...
 'alpha_s_nfa=0',              {'alpha_s_nfa'},[0.000]; ...
 'alpha_s_nfa=0.0005',         {'alpha_s_nfa'},[0.0005]; ...
 'alpha_s_nfa=0.001',          {'alpha_s_nfa'},[0.001]; ...
 'alpha_s_nfa=0.0015',         {'alpha_s_nfa'},[0.0015]; ...
 'alpha_s_nfa=0.003',          {'alpha_s_nfa'},[0.003]; ...
 'alpha_s_nfa=0.004',          {'alpha_s_nfa'},[0.004]; ...
 'theta_nfa=0.10',             {'theta_nfa'},[0.10]; ...
 'theta_nfa=0.20',             {'theta_nfa'},[0.20]; ...
 'nfa_reval=0',                {'nfa_reval'},[0.0]; ...
 'nfa_reval=0.225',            {'nfa_reval'},[0.225]; ...
 'w_x_res=0 (kill ToT leg)',   {'w_x_res'},[0.0]; ...
 'phi_fo=0 (no inc outflow)',  {'phi_fo'},[0.0]; ...
 'a_nfa=.001 + th_nfa=.10',    {'alpha_s_nfa','theta_nfa'},[0.001 0.10]; ...
 'a_nfa=.0005 + th_nfa=.10',   {'alpha_s_nfa','theta_nfa'},[0.0005 0.10] };
for k=1:size(sweeps,1)
  Mk=M_; Mk.params=base_params;
  r=m7cf(Mk,oo_,n,ne,H,gi,ei,sweeps{k,2},sweeps{k,3});
  L{end+1}=sprintf('%-28s %8.4f %8.4f %8.4f %8.4f %8.4f %7.3f@%-3d %8.4f %8.4f | %9.4f %9.4f %9.4f', ...
    sweeps{k,1},r.e1,r.e4,r.e8,r.e13,r.e20,r.pk,r.ipk,r.pi1,r.ypk,r.mon_min,r.mon_max,r.mon_swing);
end

%% 6. measured loop gain via eps_s
Mn=M_; Mn.params=base_params; c_on =m7eps(Mn,oo_,n,ne,H,gi,ei,0.002);
Mn=M_; Mn.params=base_params; c_off=m7eps(Mn,oo_,n,ne,H,gi,ei,0.000);
L{end+1}=''; L{end+1}='--- 6. MEASURED FEER LOOP GAIN (eps_s = 1pp depreciation impulse, REGIME=0) ---';
L{end+1}=sprintf('cumulative sum(s_gap) over 200q: alpha_s_nfa=0 : %.6f  |  =0.002 : %.6f',c_off.cum,c_on.cum);
L{end+1}=sprintf('closed/open ratio = %.4f  => zero-frequency loop gain L = 1 - open/closed = %+.4f',c_on.cum/c_off.cum,1-c_off.cum/c_on.cum);
L{end+1}=sprintf('s_gap path (pp, += depreciation): OFF min %.4f max %.4f | ON min %.4f max %.4f',c_off.mn,c_off.mx,c_on.mn,c_on.mx);
L{end+1}=sprintf('nfa_gdp @Q40: OFF %.4f  ON %.4f',c_off.nfa40,c_on.nfa40);

%% 7. permanent-vs-transitory internal consistency
Yp=m7sim(T,R,ei('eps_tot_perm'),10.0,H,ne);
sbar=G(Yp,'s_bar'); pbar=G(Yp,'pcom_bar'); sgp=G(Yp,'s_gap');
L{end+1}=''; L{end+1}='--- 7. PERMANENT-vs-TRANSITORY INTERNAL CONSISTENCY (eps_tot_perm=10pp) ---';
L{end+1}=sprintf('theta_rer_com = %.4f = ESTIMATED cointegrating ln_TWI~ln_pcom LEVELS elasticity',th_rer);
L{end+1}=sprintf('%4s %10s %10s %12s %12s','q','pcom_bar','s_bar_pp','apprec_tot','elast_tot');
for t=[1 4 8 13 20 40 80 200]
  tot_ap=-(sbar(t)+100*sgp(t));
  L{end+1}=sprintf('%4d %10.4f %10.4f %12.4f %12.4f',t,pbar(t),sbar(t),tot_ap,tot_ap/pbar(t));
end
L{end+1}=sprintf('TRANSITORY Q13 elasticity %.4f  vs  PERMANENT LR elasticity %.4f  => %.2fx',appr(13)/pg(13),th_rer,(appr(13)/pg(13))/th_rer);
L{end+1}=sprintf('TRANSITORY Q8 elasticity  %.4f  => %.2fx theta_rer_com',appr(8)/pg(8),(appr(8)/pg(8))/th_rer);

txt=strjoin(L,'\n'); fprintf('\n%s\n',txt);
fid=fopen('diagnostics/m7_feer_diag_out.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('\nm7_feer_diag DONE -> m7_feer_diag_out.txt\n');

% ================= local functions =================
function [T,R]=m7TR(M_,oo_,n,ne)
  ys=oo_.dr.ys; yy0=repmat(ys,3,1); x0=zeros(1,ne);
  g1=full(au_pac.dynamic_g1(yy0,x0,M_.params,ys,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
end
function Y=m7sim(T,R,si,sz,H,ne)
  s=zeros(ne,1); s(si)=sz; nn=size(T,1); Y=zeros(nn,H); Y(:,1)=R*s; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
function r=m7cf(M_,oo_,n,ne,H,gi,ei,names,vals)
  for k=1:numel(names), M_.params(find(strcmp(M_.param_names,names{k}),1))=vals(k); end
  [T,R]=m7TR(M_,oo_,n,ne);
  Y=m7sim(T,R,ei('eps_pcom'),10,H,ne);
  appr=-100*Y(gi('s_gap'),:); pg=Y(gi('pcom_gap'),:); [pk,ip]=max(appr);
  Y2=m7sim(T,R,ei('eps_i'),0.25,H,ne); sgm=100*Y2(gi('s_gap'),:);
  r=struct('e1',appr(1)/pg(1),'e4',appr(4)/pg(4),'e8',appr(8)/pg(8),'e13',appr(13)/pg(13), ...
    'e20',appr(20)/pg(20),'pk',pk,'ipk',ip,'pi1',Y(gi('pi_au'),1),'ypk',100*max(Y(gi('yhat_au'),:)), ...
    'mon_min',min(sgm),'mon_max',max(sgm),'mon_swing',max(sgm)-min(sgm));
end
function cs=m7eps(M_,oo_,n,ne,H,gi,ei,anfa)
  M_.params(find(strcmp(M_.param_names,'alpha_s_nfa'),1))=anfa;
  [T,R]=m7TR(M_,oo_,n,ne);
  Y=m7sim(T,R,ei('eps_s'),0.01,H,ne);
  cs=struct('cum',sum(Y(gi('s_gap'),:)),'mn',100*min(Y(gi('s_gap'),:)),'mx',100*max(Y(gi('s_gap'),:)),'nfa40',Y(gi('nfa_gdp'),40));
end
