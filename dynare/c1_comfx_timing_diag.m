% c1_comfx_timing_diag.m -- C1 (session 2026-07-26): commodity->FX impact-timing diagnosis
% + ex-ante quantification of the proposed COMFX news-wedge, WITHOUT editing au_pac.mod.
%
% Superposition trick: eps_s enters the s_gap equation additively with coefficient +1,
% so adding a forcing term f_t to s_gap is EXACTLY equivalent to feeding eps_s = f_t
% every period. Predicted activated IRF = Y_base + sum_j T^(t-j) * R * e_s * f_j.
% Exact for the linear REGIME=0 system, because the commodity block (dln_pcom) is
% fully exogenous to s_gap -> no feedback contamination.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "c1_comfx_timing_diag"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog

n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1 = full(au_pac.dynamic_g1(yy0,x0,M_.params,ys, ...
    M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);

gi=@(v) find(strcmp(M_.endo_names,v),1); ei=@(v) find(strcmp(M_.exo_names,v),1);
pv=@(v) M_.params(find(strcmp(M_.param_names,v),1));

V = {'s_gap','pcom_gap','dln_pcom','pv_i_uip','pi_au_gap','pi_us_gap','yhat_au','pi_au', ...
     'i_gap','e_level','nfa_gdp','nfa_bar','i_10y','pi_c','pi_us','ibar_us','ustp_gap','pi_Q_m','piQ','pi_m'};
IX = struct(); for k=1:numel(V), IX.(V{k}) = gi(V{k}); end

H=200; SH=10.0;
simf = @(shk_idx,sz) sim_irf_local(T,R,shk_idx,sz,H,ne);
Yb = simf(ei('eps_pcom'),SH);
g = @(nm,t) Yb(IX.(nm),t);

fprintf('\n===== BASELINE (10pp eps_pcom, REGIME=0) =====\n');
fprintf('  q   pcom_gap  dln_pcom    s_gap    APPREC   pv_i_uip  pi_au_gap  yhat_au    pi_au   elast\n');
for t=[1 2 3 4 6 8 10 13 16 20]
  fprintf('%3d %9.4f %9.4f %9.4f %9.4f %10.5f %10.5f %8.4f %8.4f %7.4f\n', t, ...
    g('pcom_gap',t), g('dln_pcom',t), 100*g('s_gap',t), -100*g('s_gap',t), ...
    g('pv_i_uip',t), g('pi_au_gap',t), g('yhat_au',t), g('pi_au',t), ...
    -100*g('s_gap',t)/g('pcom_gap',t));
end

%% ---- term-by-term decomposition of the s_gap equation (REGIME=0 branch) ----
rho_s=pv('rho_s'); a_uip=pv('alpha_s_uip'); a_pi=pv('alpha_s_pi'); b_st=pv('beta_s_tot');
a_rl=pv('alpha_s_rlong'); a_nfa=pv('alpha_s_nfa');
i_ss=pv('i_ss'); tp_ss=pv('tp_ss'); pi_ss_au=pv('pi_ss_au'); i_ss_us=pv('i_ss_us'); pi_ss_us=pv('pi_ss_us');
fprintf('\n===== s_gap EQUATION TERM DECOMPOSITION (pp of APPRECIATION = -100*term) =====\n');
fprintf('  q     AR(rho_s)     UIP-PV      PPP-leg   beta_s_tot    r_long       NFA        SUM       actual\n');
for t=[1 2 3 4 6 8 13]
  sl = (t>1)*g('s_gap',max(t-1,1));
  t_ar  = rho_s*sl;
  t_uip = -a_uip*g('pv_i_uip',t);
  t_ppp =  a_pi*(g('pi_au_gap',t)-g('pi_us_gap',t));
  t_bst = -b_st*g('pcom_gap',t);
  if t>1
    rl = ((g('i_10y',t-1))-(g('pi_c',t-1))) - ((g('ibar_us',t-1)+g('ustp_gap',t-1))-(g('pi_us',t-1)));
    tnf= g('nfa_gdp',t-1)-g('nfa_bar',t-1);
  else, rl=0; tnf=0; end
  t_rl  = -a_rl*rl; t_nf = -a_nfa*tnf;
  s = t_ar+t_uip+t_ppp+t_bst+t_rl+t_nf;
  fprintf('%3d %11.5f %11.5f %11.5f %11.5f %10.5f %10.5f %11.5f %11.5f\n', t, ...
    -100*t_ar,-100*t_uip,-100*t_ppp,-100*t_bst,-100*t_rl,-100*t_nf,-100*s,-100*g('s_gap',t));
end

%% ---- CF_B0 replication (beta_s_tot=0) ----
p0=M_.params; p0(find(strcmp(M_.param_names,'beta_s_tot'),1))=0;
[T0,R0]=recompute_local(M_,oo_,p0);
Y0 = sim_irf_local(T0,R0,ei('eps_pcom'),SH,H,ne);
fprintf('\n===== CF_B0 (beta_s_tot=0) appreciation pp / elasticity =====\n');
for t=[1 4 8 13]
  fprintf('  q%-3d  BASE %8.4f (%7.4f)   CF_B0 %8.4f (%7.4f)   delta %8.4f\n', t, ...
    -100*Yb(IX.s_gap,t), -100*Yb(IX.s_gap,t)/Yb(IX.pcom_gap,t), ...
    -100*Y0(IX.s_gap,t), -100*Y0(IX.s_gap,t)/Y0(IX.pcom_gap,t), ...
    -100*(Yb(IX.s_gap,t)-Y0(IX.s_gap,t)));
end

%% ---- PROPOSED COMFX wedge: exact superposition via eps_s ----
es = ei('eps_s');
Ws = zeros(n,H); Ws(:,1)=R(:,es); for t=2:H, Ws(:,t)=T*Ws(:,t-1); end   % unit-eps_s impulse response
dlnp = Yb(IX.dln_pcom,:);
fprintf('\n===== COMFX WEDGE MENU (rp_com = rho_rp*rp(-1) + beta_news*dln_pcom/100 ; s_gap -= (rp - rho_s*rp(-1))) =====\n');
fprintf('%8s %7s | %s\n','beta','rho_rp','elasticity Q1 / Q4 / Q8 / Q13 | peak apprec pp @q | d_yhat_pk | d_pi_au_pk');
for bn=[0.0396 0.0600 0.1000 0.1656]
 for rr=[0.35 0.50 0.65]
   rp=zeros(1,H); f=zeros(1,H);
   for t=1:H
     rpl = (t>1)*rp(max(t-1,1));
     rp(t) = rr*rpl + bn*dlnp(t)/100;
     f(t)  = -(rp(t) - rho_s*rpl);      % forcing added to s_gap == eps_s sequence
   end
   Yw = Yb;
   for j=1:H, if abs(f(j))>1e-14, Yw(:,j:H) = Yw(:,j:H) + f(j)*Ws(:,1:H-j+1); end, end
   ap = -100*Yw(IX.s_gap,:); [pk,ipk]=max(ap);
   dy = Yw(IX.yhat_au,:)-Yb(IX.yhat_au,:); [~,jy]=max(abs(dy));
   dp = Yw(IX.pi_au,:)-Yb(IX.pi_au,:);     [~,jp]=max(abs(dp));
   fprintf('%8.4f %7.2f | %7.4f %7.4f %7.4f %7.4f | %8.4f @q%-3d | %+8.4f @q%-3d | %+8.4f @q%-3d\n', ...
     bn,rr, ap(1)/Yb(IX.pcom_gap,1), ap(4)/Yb(IX.pcom_gap,4), ap(8)/Yb(IX.pcom_gap,8), ...
     ap(13)/Yb(IX.pcom_gap,13), pk, ipk, dy(jy), jy, dp(jp), jp);
 end
end

%% ---- baseline peak for reference ----
apb=-100*Yb(IX.s_gap,:); [pkb,ipkb]=max(apb);
[~,jyb]=max(abs(Yb(IX.yhat_au,:))); [~,jpb]=max(abs(Yb(IX.pi_au,:)));
fprintf('\nBASE peak apprec %.4f pp @q%d | yhat_au peak %+.4f @q%d | pi_au peak %+.4f @q%d\n', ...
  pkb,ipkb,Yb(IX.yhat_au,jyb),jyb,Yb(IX.pi_au,jpb),jpb);

function Y = sim_irf_local(T,R,si,sz,H,ne)
  shk=zeros(ne,1); shk(si)=sz; nn=size(T,1); Y=zeros(nn,H); Y(:,1)=R*shk;
  for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
function [Tc,Rc]=recompute_local(M_,oo_,pp)
  Mc=M_; Mc.params=pp; nn=Mc.endo_nbr; nee=Mc.exo_nbr; ys=oo_.dr.ys;
  yy0=repmat(ys,3,1); x0=zeros(1,nee);
  g1=full(au_pac.dynamic_g1(yy0,x0,Mc.params,ys, ...
     Mc.dynamic_g1_sparse_rowval,Mc.dynamic_g1_sparse_colval,Mc.dynamic_g1_sparse_colptr));
  Tc=-(g1(:,nn+1:2*nn)\g1(:,1:nn)); Rc=-(g1(:,nn+1:2*nn)\g1(:,3*nn+1:3*nn+nee));
end
