% b1_cpi_decomp.m -- B: channel-by-channel decomposition of the pi_au impact response to
% a 10% eps_pcom shock, at COMFX=0 (beta_s_news=0) and COMFX=1 (beta_s_news=0.1829/0.2163),
% plus the model's implied FX pass-through (ERPT) profile.
%
% Device: identical to dynare/v_final_verify_k6.m -- build ONCE with -DREGIME=0 -DCOMFX=1,
% then rebuild the exact backward state space (T,R) from au_pac.dynamic_g1 for each parameter
% setting. REGIME=0 is purely backward so x(h) = T*x(h-1), x(1) = R(:,ic)*shock.
%
% The decomposition is EXACT and self-asserting: the reconstructed pi_au must equal the
% state-space pi_au to <1e-10 at every horizon, else the script errors.
%
% SIGN: s_gap UP = DEPRECIATION. e_level UP = DEPRECIATION (percent class).
% pi_au, pi_m*, piQ, dln_pcom, e_level are PERCENT class; s_gap is FRACTION class (x100 bridge).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
setenv('DYN_FLAGS','');
dynare au_pac.mod -DREGIME=0 -DCOMFX=1 nograph nolog noclearall

fid = fopen('b1_cpi_decomp.txt','w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
E = @(nm) find(strcmp(M_.endo_names,nm),1);
P = @(nm) M_.params(find(strcmp(M_.param_names,nm),1));
Pi = @(nm) find(strcmp(M_.param_names,nm),1);
X = @(nm) find(strcmp(M_.exo_names,nm),1);

req = {'pi_au','pi_au_food','pi_au_energy','pi_au_core','pi_c','pi_m','pi_m_ne','pi_m_e', ...
       'piQ','piQ_dom','pi_Q_dw','pi_g','pQ_level_nm','p_C_level','p_C_star_level', ...
       'p_M_ne_level','p_M_ne_star_level','p_M_e_level','p_M_e_star_level', ...
       'pcm_f_level','pcm_aud_level','p_fuel_usd_level','p_fuel_aud_level', ...
       'e_level','s_gap','pibar_au','tau_GST_gap','dln_pcom','pcom_gap','yhat_au','i_au'};
for k=1:numel(req), assert(~isempty(E(req{k})), 'missing endo %s', req{k}); end

% ---- parameters (pulled by name, never hardcoded) ----
w_f=P('w_cpi_food'); w_e=P('w_cpi_energy'); w_r=P('w_cpi_rent');
w_core = 1 - w_f - w_e - w_r;
rho_food=P('rho_food'); d_fpiQ=P('delta_food_piQ'); d_fpcom=P('delta_food_pcom');
d_epm=P('delta_energy_pm'); d_epcom=P('delta_energy_pcom');
omega_pc=P('omega_pc'); wcnm=P('w_c_nm_core'); wcnmk=P('w_c_nmk_core');
bECMpc=P('b_ECM_pc'); aGST=P('alpha_GST');
rho_ne=P('rho_pm_ne'); a_ne=P('alpha_pm_ne'); bsr=P('b_sr_pm'); bECMne=P('b_ECM_pm_ne');
rho_pe=P('rho_pm_e');  a_pe=P('alpha_pm_e');  bsre=P('b_sr_pm_e'); bECMe=P('b_ECM_pm_e');
wmne=P('w_m_ne'); wme=P('w_m_e'); beta_fp=P('beta_fp');
ib = Pi('beta_s_news'); irc = Pi('rho_rp_com');

pp('=================================================================================');
pp('B -- commodity->CPI impact decomposition, REGIME=0 (VAR), COMFX compiled in');
pp('run %s   HEAD-state build', datestr(now,31));
pp('=================================================================================');
pp('CPI weights: food %.4f  energy %.4f  rent %.4f  core %.4f', w_f, w_e, w_r, w_core);
pp('rho_food %.4f  d_food_piQ %.4f  d_food_pcom %.4f', rho_food, d_fpiQ, d_fpcom);
pp('d_energy_pm %.4f  d_energy_pcom %.4f', d_epm, d_epcom);
pp('omega_pc %.4f  b_sr_pm %.4f  b_sr_pm_e %.4f  beta_fp %.4f', omega_pc, bsr, bsre, beta_fp);
pp('alpha_pm_ne %.4f  rho_pm_ne %.4f  b_ECM_pm_ne %.4f  b_ECM_pc %.4f', a_ne, rho_ne, bECMne, bECMpc);
pp('rho_pm_e %.4f alpha_pm_e %.4f b_ECM_pm_e %.4f  w_m_ne %.4f w_m_e %.4f', rho_pe, a_pe, bECMe, wmne, wme);
pp('committed beta_s_news = %.4f   rho_rp_com = %.4f', M_.params(ib), M_.params(irc));
pp('');

H = 12;
ic = X('eps_pcom'); SH = 10.0;

% ATOM LABELS
atoms = {'FX','COM','DOM','ANCH','EC','GST'};
NA = numel(atoms);
iFX=1; iCOM=2; iDOM=3; iANCH=4; iEC=5; iGST=6;

BETAS = [0.0000 0.0395 0.1829 0.2163];
STORE = struct();

for bi = 1:numel(BETAS)
  M_.params(ib) = BETAS(bi);
  [T,R] = build_TR(M_, ss, n, ne);
  x = zeros(n,H+1);                 % col 1 = h=0 (pre-shock, all zero)
  x(:,2) = R(:,ic)*SH;
  for h=3:H+1, x(:,h) = T*x(:,h-1); end
  g = @(nm,h) x(E(nm), h+1);        % g(name,h) with h=0 meaning pre-shock

  % ---- atom-level recursive decomposition ----
  Ffood = zeros(NA,H+1);  % pi_au_food contributions by atom, col index = h+1
  Mne   = zeros(NA,H+1);  % pi_m_ne
  Me    = zeros(NA,H+1);  % pi_m_e
  PIAU  = zeros(NA,H+1);
  PIC   = zeros(NA,H+1);
  PIM   = zeros(NA,H+1);
  Eleg  = zeros(NA,H+1);

  for h = 1:H
     de   = g('e_level',h) - g('e_level',h-1);            % FX impulse, pp (dep +)
     dpc  = g('dln_pcom',h);                              % commodity USD impulse, %/q
     dpcmf= g('pcm_f_level',h) - g('pcm_f_level',h-1);    % must be 0 under eps_pcom
     assert(abs(dpcmf) < 1e-12, 'pcm_f_level moved under eps_pcom -- FX attribution invalid');
     dpfu = g('p_fuel_usd_level',h) - g('p_fuel_usd_level',h-1);   % = beta_fp*dln_pcom
     dpQnm= g('pQ_level_nm',h) - g('pQ_level_nm',h-1);
     ECne = g('p_M_ne_star_level',h-1) - g('p_M_ne_level',h-1);
     ECe  = g('p_M_e_star_level',h-1)  - g('p_M_e_level',h-1);
     ECpc = g('p_C_star_level',h-1)    - g('p_C_level',h-1);
     pib  = g('pibar_au',h);

     % --- pi_m_ne ---
     Mne(:,h+1) = rho_ne*Mne(:,h);
     Mne(iDOM ,h+1) = Mne(iDOM ,h+1) + a_ne*g('piQ',h);
     Mne(iANCH,h+1) = Mne(iANCH,h+1) + (1-rho_ne-a_ne)*pib;
     Mne(iFX  ,h+1) = Mne(iFX  ,h+1) + bsr*de;
     Mne(iEC  ,h+1) = Mne(iEC  ,h+1) + bECMne*ECne;
     assert(abs(sum(Mne(:,h+1)) - g('pi_m_ne',h)) < 1e-9, 'pi_m_ne recon fail h=%d', h);

     % --- pi_m_e ---
     Me(:,h+1) = rho_pe*Me(:,h);
     Me(iDOM ,h+1) = Me(iDOM ,h+1) + a_pe*g('piQ',h);
     Me(iANCH,h+1) = Me(iANCH,h+1) + (1-rho_pe-a_pe)*pib;
     Me(iFX  ,h+1) = Me(iFX  ,h+1) + bsre*de;
     Me(iCOM ,h+1) = Me(iCOM ,h+1) + bsre*dpfu;
     Me(iEC  ,h+1) = Me(iEC  ,h+1) + bECMe*ECe;
     assert(abs(sum(Me(:,h+1)) - g('pi_m_e',h)) < 1e-9, 'pi_m_e recon fail h=%d', h);

     PIM(:,h+1) = wmne*Mne(:,h+1) + wme*Me(:,h+1);

     % --- pi_au_food ---
     Ffood(:,h+1) = rho_food*Ffood(:,h);
     Ffood(iDOM ,h+1) = Ffood(iDOM ,h+1) + (1-rho_food)*d_fpiQ*g('piQ_dom',h);
     Ffood(iANCH,h+1) = Ffood(iANCH,h+1) + (1-rho_food)*(1-d_fpiQ)*pib;
     Ffood(iCOM ,h+1) = Ffood(iCOM ,h+1) + (1-rho_food)*d_fpcom*dpc;
     Ffood(iFX  ,h+1) = Ffood(iFX  ,h+1) + (1-rho_food)*d_fpcom*de;
     assert(abs(sum(Ffood(:,h+1)) - g('pi_au_food',h)) < 1e-9, 'pi_au_food recon fail h=%d', h);

     % --- pi_au_energy ---
     Eleg(:,h+1) = d_epm*PIM(:,h+1);
     Eleg(iANCH,h+1) = Eleg(iANCH,h+1) + (1-d_epm)*pib;
     Eleg(iCOM ,h+1) = Eleg(iCOM ,h+1) + d_epcom*dpc;
     Eleg(iFX  ,h+1) = Eleg(iFX  ,h+1) + d_epcom*de;
     assert(abs(sum(Eleg(:,h+1)) - g('pi_au_energy',h)) < 1e-9, 'pi_au_energy recon fail h=%d', h);

     % --- pi_c (= pi_au_core, up to eps_pi which is zero here) ---
     PIC(:,h+1) = omega_pc*Mne(:,h+1);
     PIC(iDOM,h+1) = PIC(iDOM,h+1) + (1-omega_pc)*(wcnm*dpQnm + wcnmk*g('pi_g',h));
     PIC(iEC ,h+1) = PIC(iEC ,h+1) + bECMpc*ECpc;
     PIC(iGST,h+1) = PIC(iGST,h+1) + aGST*g('tau_GST_gap',h);
     assert(abs(sum(PIC(:,h+1)) - g('pi_c',h)) < 1e-9, 'pi_c recon fail h=%d', h);

     % --- pi_au ---
     PIAU(:,h+1) = w_f*Ffood(:,h+1) + w_e*Eleg(:,h+1) + w_core*PIC(:,h+1);
     PIAU(iANCH,h+1) = PIAU(iANCH,h+1) + w_r*pib;
     PIAU(iDOM ,h+1) = PIAU(iDOM ,h+1) + w_r*g('pi_Q_dw',h);
     assert(abs(sum(PIAU(:,h+1)) - g('pi_au',h)) < 1e-10, ...
            'pi_au recon fail h=%d  recon %.12f vs model %.12f', h, sum(PIAU(:,h+1)), g('pi_au',h));
  end

  STORE(bi).beta = BETAS(bi);
  STORE(bi).x = x; STORE(bi).PIAU = PIAU; STORE(bi).PIC = PIC;
  STORE(bi).PIM = PIM; STORE(bi).Mne = Mne; STORE(bi).Eleg = Eleg; STORE(bi).Ffood = Ffood;
end

% ---------- REPORT: headline table ----------
pp('--- headline: 10%% eps_pcom, REGIME=0 ---');
pp('%-12s | %-11s | %-11s | %-10s | %-10s | %-10s | %-10s', ...
   'beta_s_news','s_gap Q1 el','de_level Q1','pi_au Q1','pi_au Q2','pi_au Q3','pi_au Q4');
for bi=1:numel(BETAS)
  x = STORE(bi).x; gg = @(nm,h) x(E(nm),h+1);
  el = 100*gg('s_gap',1)/SH;
  pp('%-12.4f | %+11.6f | %+11.4f | %+10.4f | %+10.4f | %+10.4f | %+10.4f', BETAS(bi), el, ...
     gg('e_level',1)-gg('e_level',0), gg('pi_au',1), gg('pi_au',2), gg('pi_au',3), gg('pi_au',4));
end
pp('');

% ---------- REPORT: atom decomposition ----------
for bi=1:numel(BETAS)
  pp('--- ATOM DECOMPOSITION of pi_au (%%/q), beta_s_news = %.4f ---', BETAS(bi));
  pp('%-4s | %-10s %-10s %-10s %-10s %-10s %-10s | %-11s', 'h', atoms{:}, 'TOTAL');
  for h=1:8
    r = STORE(bi).PIAU(:,h+1);
    pp('Q%-3d | %+10.5f %+10.5f %+10.5f %+10.5f %+10.5f %+10.5f | %+11.5f', h, r(:), sum(r));
  end
  pp('');
end

% ---------- REPORT: where the FX atom lives (Q1 sub-route) ----------
pp('--- Q1 FX-atom sub-route attribution (%%/q per 10%% eps_pcom) ---');
pp('%-12s | %-13s %-13s %-13s %-13s | %-12s', 'beta_s_news', ...
   'core(pi_c)', 'energy(pi_m)', 'energy(direct)', 'food(direct)', 'FX total');
for bi=1:numel(BETAS)
  h=1;
  fx_core = w_core*omega_pc*STORE(bi).Mne(iFX,h+1);
  fx_epm  = w_e*d_epm*STORE(bi).PIM(iFX,h+1);
  fx_ed   = w_e*(STORE(bi).Eleg(iFX,h+1) - d_epm*STORE(bi).PIM(iFX,h+1));
  fx_fd   = w_f*STORE(bi).Ffood(iFX,h+1);
  pp('%-12.4f | %+13.6f %+13.6f %+13.6f %+13.6f | %+12.6f', BETAS(bi), ...
     fx_core, fx_epm, fx_ed, fx_fd, STORE(bi).PIAU(iFX,h+1));
end
pp('');

% semi-elasticity of pi_au Q1 wrt e_level Q1 (should be constant across rows -> linear)
pp('--- implied dpi_au(Q1)/de_level(Q1), by row (a constant confirms the FX route is the flip) ---');
for bi=1:numel(BETAS)
  x=STORE(bi).x; de = x(E('e_level'),2);
  if abs(de)>1e-9
    pp('  beta_s_news %.4f : FX atom %+0.6f / de %+0.6f = %+0.6f pp CPI per pp FX', ...
       BETAS(bi), STORE(bi).PIAU(iFX,2), de, STORE(bi).PIAU(iFX,2)/de);
  end
end
pp('');

% ---------- ERPT PROFILE from a permanent FX shock (eps_e_perm) ----------
M_.params(ib) = 0.1829;   % irrelevant for eps_e_perm but restore committed
[T,R] = build_TR(M_, ss, n, ne);
iep = X('eps_e_perm');
HH = 205;
xe = zeros(n,HH+1); xe(:,2) = R(:,iep)*1.0;
for h=3:HH+1, xe(:,h) = T*xe(:,h-1); end
ge = @(nm,h) xe(E(nm),h+1);

pp('--- ERPT profile: permanent FX shock eps_e_perm (+1 unit = DEPRECIATION) ---');
pp('e_level: Q1 %+.6f  Q4 %+.6f  Q8 %+.6f  Q40 %+.6f  Q200 %+.6f', ...
   ge('e_level',1), ge('e_level',4), ge('e_level',8), ge('e_level',40), ge('e_level',200));
fxLR = ge('e_level',200);
% cumulative price-LEVEL response / permanent FX move
cum = @(nm,h) ge(nm,h);
pp('');
pp('%-24s | %-9s %-9s %-9s %-9s %-9s %-9s | %-9s', 'price level / FX_LR', ...
   'Q1','Q2','Q3','Q5','Q9','Q17','Q200');
for nm = {'p_M_ne_level','p_M_e_level','p_C_level','p_X_level','pQ_level_nm'}
  s = nm{1};
  pp('%-24s | %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f | %+9.4f', s, ...
     cum(s,1)/fxLR, cum(s,2)/fxLR, cum(s,3)/fxLR, cum(s,5)/fxLR, cum(s,9)/fxLR, cum(s,17)/fxLR, cum(s,200)/fxLR);
end
% CPI level: cumulate pi_au (deviation) -- p_C_level is the consumption deflator; build CPI level too
cpi = cumsum(xe(E('pi_au'),2:end));
pp('%-24s | %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f | %+9.4f', 'CPI (cum pi_au)', ...
   cpi(1)/fxLR, cpi(2)/fxLR, cpi(3)/fxLR, cpi(5)/fxLR, cpi(9)/fxLR, cpi(17)/fxLR, cpi(200)/fxLR);
pp('');
pp('SHARE OF LONG-RUN ERPT DELIVERED BY HORIZON h (fraction of Q200 value):');
for nm = {'p_M_ne_level','p_C_level'}
  s=nm{1}; LR = cum(s,200);
  pp('  %-16s LR=%.4f : Q1 %.3f  Q2 %.3f  Q3 %.3f  Q5 %.3f  Q9 %.3f  Q17 %.3f', s, LR/fxLR, ...
     cum(s,1)/LR, cum(s,2)/LR, cum(s,3)/LR, cum(s,5)/LR, cum(s,9)/LR, cum(s,17)/LR);
end
LRc = cpi(200);
pp('  %-16s LR=%.4f : Q1 %.3f  Q2 %.3f  Q3 %.3f  Q5 %.3f  Q9 %.3f  Q17 %.3f', 'CPI', LRc/fxLR, ...
   cpi(1)/LRc, cpi(2)/LRc, cpi(3)/LRc, cpi(5)/LRc, cpi(9)/LRc, cpi(17)/LRc);
pp('');

% ---------- GE counterfactual: kill the fast import ERPT leg ----------
pp('--- GE counterfactual: b_sr_pm -> 0 (kills contemporaneous FX->import-price ERPT) ---');
pp('    (SS-invariant: b_sr_pm multiplies a first difference, zero at SS -- resid check below)');
ibsr = Pi('b_sr_pm');
for bs = [0 0.5494]
  for bn = [0.0000 0.1829 0.2163]
    M_.params(ibsr) = bs; M_.params(ib) = bn;
    r0 = au_pac.dynamic_resid(repmat(ss,3,1), zeros(1,ne), M_.params, ss);
    [T,R] = build_TR(M_, ss, n, ne);
    xc = zeros(n,9); xc(:,2) = R(:,ic)*SH;
    for h=3:9, xc(:,h)=T*xc(:,h-1); end
    pp('  b_sr_pm %.4f  beta_s_news %.4f : max|SSresid| %.2e | pi_au Q1 %+0.4f Q2 %+0.4f Q4 %+0.4f | s_gap Q1 el %+0.6f', ...
       bs, bn, max(abs(r0)), xc(E('pi_au'),2), xc(E('pi_au'),3), xc(E('pi_au'),5), 100*xc(E('s_gap'),2)/SH);
  end
end
M_.params(ibsr) = 0.5494; M_.params(ib) = 0.1829;
pp('');

% ---------- GE counterfactual: kill the direct commodity CPI legs ----------
pp('--- GE counterfactual: delta_food_pcom = delta_energy_pcom = 0 ---');
idf = Pi('delta_food_pcom'); ide = Pi('delta_energy_pcom');
base_df = M_.params(idf); base_de = M_.params(ide);
for kill = [0 1]
  M_.params(idf) = base_df*(1-kill); M_.params(ide) = base_de*(1-kill);
  for bn = [0.0000 0.1829]
    M_.params(ib) = bn;
    [T,R] = build_TR(M_, ss, n, ne);
    xc = zeros(n,9); xc(:,2)=R(:,ic)*SH; for h=3:9, xc(:,h)=T*xc(:,h-1); end
    pp('  kill_direct %d  beta_s_news %.4f : pi_au Q1 %+0.4f Q2 %+0.4f Q4 %+0.4f', ...
       kill, bn, xc(E('pi_au'),2), xc(E('pi_au'),3), xc(E('pi_au'),5));
  end
end
M_.params(idf)=base_df; M_.params(ide)=base_de; M_.params(ib)=0.1829;
pp('');

% ---------- what does a DELAYED import ERPT do? distributed-lag thought experiment ----------
pp('--- sizing: pi_au Q1 sensitivity to the core import-cost weight omega_pc ---');
iom = Pi('omega_pc');
base_om = M_.params(iom);
for om = [base_om base_om/2 0]
  M_.params(iom) = om; M_.params(ib) = 0.1829;
  r0 = au_pac.dynamic_resid(repmat(ss,3,1), zeros(1,ne), M_.params, ss);
  [T,R] = build_TR(M_, ss, n, ne);
  xc = zeros(n,9); xc(:,2)=R(:,ic)*SH; for h=3:9, xc(:,h)=T*xc(:,h-1); end
  pp('  omega_pc %.4f : max|SSresid| %.2e | pi_au Q1 %+0.4f Q2 %+0.4f Q4 %+0.4f', ...
     om, max(abs(r0)), xc(E('pi_au'),2), xc(E('pi_au'),3), xc(E('pi_au'),5));
end
M_.params(iom) = base_om;

pp('');
pp('DONE %s', datestr(now,31));
fclose(fid);

% ---- helper: rebuild exact backward state space ----
function [T,R] = build_TR(M_, ss, n, ne)
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    T = -(g1(:,n+1:2*n)\g1(:,1:n));
    R = -(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
end
