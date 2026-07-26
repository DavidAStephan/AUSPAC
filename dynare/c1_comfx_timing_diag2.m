% c1_comfx_timing_diag2.m -- C1 extension: cumulative (rho_s-accumulated) channel attribution,
% naive-vs-quasi-differenced wedge comparison, eps_tot_perm orthogonality, activation paths.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog

n=M_.endo_nbr; ne=M_.exo_nbr; ys=oo_.dr.ys; yy0=repmat(ys,3,1); x0=zeros(1,ne);
g1=full(au_pac.dynamic_g1(yy0,x0,M_.params,ys,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
gi=@(v) find(strcmp(M_.endo_names,v),1); ei=@(v) find(strcmp(M_.exo_names,v),1);
pv=@(v) M_.params(find(strcmp(M_.param_names,v),1));
H=200;
sim=@(si,sz) simloc(T,R,si,sz,H,ne);
Yb=sim(ei('eps_pcom'),10.0);
G=@(nm) Yb(gi(nm),:);

rho_s=pv('rho_s'); a_uip=pv('alpha_s_uip'); a_pi=pv('alpha_s_pi'); b_st=pv('beta_s_tot');
a_rl=pv('alpha_s_rlong'); a_nfa=pv('alpha_s_nfa');
sg=G('s_gap'); pg=G('pcom_gap'); dlnp=G('dln_pcom');
F=zeros(5,H);   % flow terms: UIP, PPP, BST, RLONG, NFA (in s_gap units, fraction)
i10=G('i_10y'); pic=G('pi_c'); ibu=G('ibar_us'); ust=G('ustp_gap'); pius=G('pi_us');
nfa=G('nfa_gdp'); nfab=G('nfa_bar');
for t=1:H
  F(1,t) = -a_uip*Yb(gi('pv_i_uip'),t);
  F(2,t) =  a_pi*(Yb(gi('pi_au_gap'),t)-Yb(gi('pi_us_gap'),t));
  F(3,t) = -b_st*pg(t);
  if t>1
    F(4,t) = -a_rl*(((i10(t-1))-(pic(t-1)))-((ibu(t-1)+ust(t-1))-(pius(t-1))));
    F(5,t) = -a_nfa*(nfa(t-1)-nfab(t-1));
  end
end
% rho_s-accumulated cumulative attribution: s_gap_T = sum_j rho_s^(T-j) * sum_k F(k,j)
C=zeros(5,H);
for k=1:5
  acc=0; for t=1:H, acc=rho_s*acc+F(k,t); C(k,t)=acc; end
end
lab={'UIP-PV','PPP','beta_s_tot','r_long','NFA'};
fprintf('\n===== CUMULATIVE (rho_s-accumulated) ATTRIBUTION of s_gap APPRECIATION (pp) =====\n');
fprintf('%4s %10s %10s %10s %10s %10s %10s %10s\n','q',lab{:},'SUM','actual');
for t=[1 2 4 6 8 13 20 40]
  fprintf('%4d %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f\n', t, -100*C(1,t),-100*C(2,t),-100*C(3,t),-100*C(4,t),-100*C(5,t), -100*sum(C(:,t)), -100*sg(t));
end
fprintf('shares at Q13 (%%): ');
tot=-100*sg(13); for k=1:5, fprintf('%s=%.1f  ',lab{k},100*(-100*C(k,13))/tot); end; fprintf('\n');

%% ---- eps_tot_perm orthogonality: is dln_pcom moved by the permanent shock? ----
Yp=sim(ei('eps_tot_perm'),10.0);
fprintf('\n===== eps_tot_perm(10pp): dln_pcom path (wedge driver) =====\n');
fprintf('  max|dln_pcom| over 200q = %.3e   (0 => COMFX wedge inert for the permanent shock)\n', max(abs(Yp(gi('dln_pcom'),:))));
fprintf('  s_bar Q1 = %.4f pp ; s_gap Q1 = %.4f pp appreciation\n', Yp(gi('s_bar'),1), -100*Yp(gi('s_gap'),1));

%% ---- wedge variants ----
es=ei('eps_s'); Ws=zeros(n,H); Ws(:,1)=R(:,es); for t=2:H, Ws(:,t)=T*Ws(:,t-1); end
apply=@(f) addforce(Yb,Ws,f,H);
variants = { ...
  'QD  b=0.0396 rho=0.35', mkQD(dlnp,0.0396,0.35,rho_s,H); ...
  'QD  b=0.0396 rho=0.50', mkQD(dlnp,0.0396,0.50,rho_s,H); ...
  'NAIVE -b*dln/100 b=0.0396', mkNAIVE(dlnp,0.0396,H); ...
  'NAIVE -b*dln/100 b=0.1656', mkNAIVE(dlnp,0.1656,H); ...
  'QD  b=0.1656 rho=0.35', mkQD(dlnp,0.1656,0.35,rho_s,H) };
fprintf('\n===== VARIANT COMPARISON =====\n');
fprintf('%-28s %8s %8s %8s %8s %8s %10s %10s %10s\n','variant','elQ1','elQ2','elQ4','elQ8','elQ13','peak_pp@q','piau_Q1','yhat_pk%');
fprintf('%-28s %8.4f %8.4f %8.4f %8.4f %8.4f %7.4f@%-3d %10.4f %10.4f\n','BASE', ...
  -100*sg(1)/pg(1),-100*sg(2)/pg(2),-100*sg(4)/pg(4),-100*sg(8)/pg(8),-100*sg(13)/pg(13), ...
  max(-100*sg), find(-100*sg==max(-100*sg),1), Yb(gi('pi_au'),1), 100*max(Yb(gi('yhat_au'),:)));
for v=1:size(variants,1)
  Yw=apply(variants{v,2}); s2=Yw(gi('s_gap'),:); ap=-100*s2; [pk,ip]=max(ap);
  fprintf('%-28s %8.4f %8.4f %8.4f %8.4f %8.4f %7.4f@%-3d %10.4f %10.4f\n', variants{v,1}, ...
    ap(1)/pg(1),ap(2)/pg(2),ap(4)/pg(4),ap(8)/pg(8),ap(13)/pg(13), pk,ip, Yw(gi('pi_au'),1), 100*max(Yw(gi('yhat_au'),:)));
end

%% ---- full activation paths for the recommended setting ----
f=mkQD(dlnp,0.0396,0.35,rho_s,H); Yw=apply(f);
fprintf('\n===== RECOMMENDED (b=0.0396, rho_rp=0.35): BASE vs ACTIVE =====\n');
fprintf('%4s %10s %10s %10s %10s %10s %10s %10s %10s\n','q','apprB','apprA','pi_auB','pi_auA','pi_mB','pi_mA','yhatB','yhatA');
for t=[1 2 3 4 6 8 13 20 39]
  fprintf('%4d %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f\n',t, ...
   -100*sg(t), -100*Yw(gi('s_gap'),t), Yb(gi('pi_au'),t), Yw(gi('pi_au'),t), ...
   Yb(gi('pi_m'),t), Yw(gi('pi_m'),t), 100*Yb(gi('yhat_au'),t), 100*Yw(gi('yhat_au'),t));
end
fprintf('\npeaks: s_gap BASE %.4f@q%d ACTIVE %.4f@q%d | pi_au BASE %.4f@q%d ACTIVE %.4f@q%d | yhat BASE %.4f@q%d ACTIVE %.4f@q%d\n', ...
  max(-100*sg),find(-100*sg==max(-100*sg),1), max(-100*Yw(gi('s_gap'),:)),find(-100*Yw(gi('s_gap'),:)==max(-100*Yw(gi('s_gap'),:)),1), ...
  max(Yb(gi('pi_au'),:)),find(Yb(gi('pi_au'),:)==max(Yb(gi('pi_au'),:)),1), max(Yw(gi('pi_au'),:)),find(Yw(gi('pi_au'),:)==max(Yw(gi('pi_au'),:)),1), ...
  100*max(Yb(gi('yhat_au'),:)),find(Yb(gi('yhat_au'),:)==max(Yb(gi('yhat_au'),:)),1), 100*max(Yw(gi('yhat_au'),:)),find(Yw(gi('yhat_au'),:)==max(Yw(gi('yhat_au'),:)),1));

function Y=simloc(T,R,si,sz,H,ne)
  s=zeros(ne,1); s(si)=sz; nn=size(T,1); Y=zeros(nn,H); Y(:,1)=R*s; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
function Yw=addforce(Yb,Ws,f,H)
  Yw=Yb; for j=1:H, if abs(f(j))>1e-15, Yw(:,j:H)=Yw(:,j:H)+f(j)*Ws(:,1:H-j+1); end, end
end
function f=mkQD(dlnp,bn,rr,rho_s,H)
  rp=zeros(1,H); f=zeros(1,H);
  for t=1:H, rpl=(t>1)*rp(max(t-1,1)); rp(t)=rr*rpl+bn*dlnp(t)/100; f(t)=-(rp(t)-rho_s*rpl); end
end
function f=mkNAIVE(dlnp,bn,H)
  f=-bn*dlnp(1:H)/100;
end
