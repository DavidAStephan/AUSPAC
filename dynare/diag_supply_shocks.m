% diag_supply_shocks.m -- convergence/coherence test of two PERMANENT supply-side shocks (REGIME=0):
%   (1) population +1% forever      (eps_pop_bar; the level = cumulative dln_pop_bar is permanent)
%   (2) NAIRU -1pp forever          (eps_ustar with rho_ustar OVERRIDDEN to 1, since production
%                                    rho_ustar=0.97 is stationary -> a NAIRU shock normally reverts)
% Checks: does potential output rise by the right proportion, and is the solution stable at t=200
% (gaps reverted, levels settled, no explosion).  Backward T/R companion (REGIME=0 is purely backward).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
row=@(v) find(strcmp(M_.endo_names,v),1);
pidx=@(p) find(strcmp(M_.param_names,p),1);
g1fun=@(p) full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),p,ss,...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
H=800; qs=[40 120 200 400 800];

% ===================== SHOCK 1: population +1% forever =====================
[T,R]=tr_from_g1(g1fun(M_.params), n, ne);
fprintf('\nmax|eig(T)| [production] = %.6f\n', max(abs(eig(T))));
jp=find(strcmp(M_.exo_names,'eps_pop_bar'),1);
Yp=run_irf(T,R,jp,1,H,n);
popLR=Yp(row('ln_N_eff'),H);            % population LEVEL = cumulative dln_pop_bar (de-drifted ln_N_eff)
sc=1/popLR;                             % normalise so population -> +1.00
fprintf('\n================ (1) POPULATION +1%% FOREVER (eps_pop_bar) ================\n');
fprintf('  normaliser ln_N_eff(LR)=%.3e -> rows are elasticities per +1%% population\n', popLR);
fprintf('  %-28s%s\n','horizon ->', sprintf('     Q%-5d',qs));
prow('population (ln_N_eff)', Yp,row('ln_N_eff'), sc, qs);
prow('GDP (ln_Q)', Yp,row('ln_Q'), sc, qs);
prow('potential (ln_QN)', Yp,row('ln_QN'), sc, qs);
prow('  pot nm (ln_QN_nm)', Yp,row('ln_QN_nm'), sc, qs);
prow('  pot mining (ln_QN_m)', Yp,row('ln_QN_m'), sc, qs);
prow('  pot nonmkt (ln_QN_nmk)', Yp,row('ln_QN_nmk'), sc, qs);
prow('  pot ag (ln_QN_ag)', Yp,row('ln_QN_ag'), sc, qs);
prow('  pot dwell (ln_QN_dw)', Yp,row('ln_QN_dw'), sc, qs);
prow('employment (ln_N)', Yp,row('ln_N'), sc, qs);
fprintf('  -- employment composition: ln_N = ln_N_star(trend) + ln_n_level(cyclical) --\n');
prow('  ln_N_star (LF trend)', Yp,row('ln_N_star'), sc, qs);
prow('  ln_n_level (cyclical)', Yp,row('ln_n_level'), sc, qs);
prow('  ln_n_level_nm', Yp,row('ln_n_level_nm'), sc, qs);
prow('  n_hat (labour-demand tgt)', Yp,row('n_hat'), sc, qs);
prow('  ln_N_nmk', Yp,row('ln_N_nmk'), sc, qs);
prow('capital nm (ln_K_nm)', Yp,row('ln_K_nm'), sc, qs);
prow('capital dwell (ln_K_dw)', Yp,row('ln_K_dw'), sc, qs);
fprintf('  -- per-capita & gaps (should -> 0) --\n');
prow2('GDP per capita (lnQ-lnNeff)', Yp,row('ln_Q'),row('ln_N_eff'), sc, qs);
prow('output gap yhat_au', Yp,row('yhat_au'), sc, qs);
prow('u_gap', Yp,row('u_gap'), sc, qs);
prow('i_gap', Yp,row('i_gap'), sc, qs);
prow('pi_au_gap', Yp,row('pi_au_gap'), sc, qs);

% ===================== SHOCK 2: NAIRU -1pp forever =====================
p2=M_.params; p2(pidx('rho_ustar'))=1.0;     % make u_star_gap a random walk (permanent)
[T2,R2]=tr_from_g1(g1fun(p2), n, ne);
fprintf('\nmax|eig(T)| [rho_ustar=1] = %.6f\n', max(abs(eig(T2))));
ju=find(strcmp(M_.exo_names,'eps_ustar'),1);
Yu=run_irf(T2,R2,ju,-1,H,n);                  % -1 unit -> u_star_gap -> -1 (NAIRU DOWN 1pp)
fprintf('\n================ (2) NAIRU -1pp FOREVER (eps_ustar, rho_ustar:=1) ================\n');
fprintf('  (production rho_ustar=0.97 stationary; overridden to 1 for a permanent NAIRU level shift)\n');
fprintf('  kappa_unm=%.2f (NAIRU->potential pass-through = labour share); additive pot += -kappa_unm*u_star/100\n', M_.params(pidx('kappa_unm')));
fprintf('  %-28s%s\n','horizon ->', sprintf('     Q%-5d',qs));
prow('NAIRU dev (u_star_gap,pp)', Yu,row('u_star_gap'), 1, qs);
prow('emprate (dln_emprate cum)', Yu,row('ln_N_eff'), 1, qs);   % rough: ln_N_eff dev for a NAIRU-only shock = cumulative dln_emprate (pop=0)
prow('GDP (ln_Q) %', Yu,row('ln_Q'), 1, qs);
prow('potential (ln_QN) %', Yu,row('ln_QN'), 1, qs);
prow('  pot nm (ln_QN_nm) %', Yu,row('ln_QN_nm'), 1, qs);
prow('  pot mining (ln_QN_m) %', Yu,row('ln_QN_m'), 1, qs);
prow('  pot nonmkt (ln_QN_nmk) %', Yu,row('ln_QN_nmk'), 1, qs);
prow('  pot ag (ln_QN_ag) %', Yu,row('ln_QN_ag'), 1, qs);
prow('  pot dwell (ln_QN_dw) %', Yu,row('ln_QN_dw'), 1, qs);
prow('employment (ln_N) %', Yu,row('ln_N'), 1, qs);
prow('  ln_n_level (cyclical)', Yu,row('ln_n_level'), 1, qs);
prow('capital nm (ln_K_nm) %', Yu,row('ln_K_nm'), 1, qs);
fprintf('  -- gaps (should -> 0) --\n');
prow('output gap yhat_au', Yu,row('yhat_au'), 1, qs);
prow('u_gap', Yu,row('u_gap'), 1, qs);
prow('i_gap', Yu,row('i_gap'), 1, qs);
prow('pi_au_gap', Yu,row('pi_au_gap'), 1, qs);

% ===================== SHOCK 3: hours +1% forever (INTENSIVE) =====================
p3=M_.params; p3(pidx('rho_hstar'))=1.0;     % permanent trend-hours shift
[T3,R3]=tr_from_g1(g1fun(p3), n, ne);
jh=find(strcmp(M_.exo_names,'eps_hstar'),1);
Yh=run_irf(T3,R3,jh,1,H,n);
sch=1/Yh(row('h_star_gap'),H);                % normalise trend hours -> +1.00
fprintf('\n================ (3) HOURS +1%% FOREVER (eps_hstar, rho_hstar:=1) -- INTENSIVE margin ================\n');
fprintf('  hours/worker up -> labour INPUT & potential up; employment (PERSONS ln_N) should be FLAT\n');
fprintf('  %-28s%s\n','horizon ->', sprintf('     Q%-5d',qs));
prow('trend hours (h_star_gap)', Yh,row('h_star_gap'), sch, qs);
prow('GDP (ln_Q) %', Yh,row('ln_Q'), sch, qs);
prow('potential (ln_QN) %', Yh,row('ln_QN'), sch, qs);
prow('  pot mining (ln_QN_m) %', Yh,row('ln_QN_m'), sch, qs);
prow('employment ln_N % (FLAT?)', Yh,row('ln_N'), sch, qs);
prow('  ln_N_star (headcount)', Yh,row('ln_N_star'), sch, qs);
prow('capital nm (ln_K_nm) %', Yh,row('ln_K_nm'), sch, qs);
prow('output gap yhat_au', Yh,row('yhat_au'), sch, qs);
prow('u_gap', Yh,row('u_gap'), sch, qs);

% ===================== SHOCK 4: participation +1% forever (EXTENSIVE) =====================
p4=M_.params; p4(pidx('rho_lfpstar'))=1.0;    % permanent trend-participation shift
[T4,R4]=tr_from_g1(g1fun(p4), n, ne);
jl=find(strcmp(M_.exo_names,'eps_lfpstar'),1);
Yl=run_irf(T4,R4,jl,1,H,n);
scl=1/Yl(row('lfp_star_gap'),H);              % normalise trend participation -> +1.00
fprintf('\n================ (4) PARTICIPATION +1%% FOREVER (eps_lfpstar, rho_lfpstar:=1) -- EXTENSIVE margin ================\n');
fprintf('  labour force up -> labour input, potential AND headcount up\n');
fprintf('  %-28s%s\n','horizon ->', sprintf('     Q%-5d',qs));
prow('trend partic (lfp_star_gap)', Yl,row('lfp_star_gap'), scl, qs);
prow('GDP (ln_Q) %', Yl,row('ln_Q'), scl, qs);
prow('potential (ln_QN) %', Yl,row('ln_QN'), scl, qs);
prow('  pot mining (ln_QN_m) %', Yl,row('ln_QN_m'), scl, qs);
prow('employment ln_N % (+1?)', Yl,row('ln_N'), scl, qs);
prow('  ln_N_star (headcount)', Yl,row('ln_N_star'), scl, qs);
prow('  ln_n_level (cyclical)', Yl,row('ln_n_level'), scl, qs);
prow('capital nm (ln_K_nm) %', Yl,row('ln_K_nm'), scl, qs);
prow('output gap yhat_au', Yl,row('yhat_au'), scl, qs);
prow('u_gap', Yl,row('u_gap'), scl, qs);

% ===================== stability verdict at t=200 =====================
fprintf('\n================ STABILITY @ t=200 ================\n');
fprintf('  population    : finite=%d  yhat=%+.5f u_gap=%+.5f i_gap=%+.5f pi_gap=%+.5f\n', all(isfinite(Yp(:))), ...
  sc*Yp(row('yhat_au'),200),sc*Yp(row('u_gap'),200),sc*Yp(row('i_gap'),200),sc*Yp(row('pi_au_gap'),200));
fprintf('  NAIRU         : finite=%d  yhat=%+.5f u_gap=%+.5f i_gap=%+.5f pi_gap=%+.5f\n', all(isfinite(Yu(:))), ...
  Yu(row('yhat_au'),200),Yu(row('u_gap'),200),Yu(row('i_gap'),200),Yu(row('pi_au_gap'),200));
fprintf('  hours         : finite=%d  yhat=%+.5f u_gap=%+.5f i_gap=%+.5f\n', all(isfinite(Yh(:))), ...
  sch*Yh(row('yhat_au'),200),sch*Yh(row('u_gap'),200),sch*Yh(row('i_gap'),200));
fprintf('  participation : finite=%d  yhat=%+.5f u_gap=%+.5f i_gap=%+.5f\n', all(isfinite(Yl(:))), ...
  scl*Yl(row('yhat_au'),200),scl*Yl(row('u_gap'),200),scl*Yl(row('i_gap'),200));
fprintf('  max|eig| hours=%.5f  partic=%.5f\n', max(abs(eig(T3))), max(abs(eig(T4))));
fprintf('==================================================\n');

% ----------------- local functions -----------------
function [T,R]=tr_from_g1(g1, n, ne)
  Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
  T=-(J0\Jm1); R=-(J0\Jexo);
end
function Y=run_irf(T,R,j,sz,H,n)
  Y=zeros(n,H); Y(:,1)=R(:,j)*sz; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
function prow(name,Y,r,sc,qs)
  if isempty(r), fprintf('  %-28s(absent)\n',name); return; end
  fprintf('  %-28s%s\n', name, sprintf('  %+9.4f', arrayfun(@(q) sc*Y(r,q), qs)));
end
function prow2(name,Y,r1,r2,sc,qs)
  fprintf('  %-28s%s\n', name, sprintf('  %+9.4f', arrayfun(@(q) sc*(Y(r1,q)-Y(r2,q)), qs)));
end
