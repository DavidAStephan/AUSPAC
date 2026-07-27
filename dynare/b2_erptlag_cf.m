% b2_erptlag_cf.m -- B: MEASURED counterfactual for the proposed CPI-timing fix.
%
% ONE (ERPTLAG, REGIME) cell per MATLAB process -- read from the environment, so every Dynare
% invocation is fully SERIALISED in its own process (per the session's hard rule).
%   B2_LAG    = 0 | 1
%   B2_REGIME = 0 | 1 | 2
% Appends to dynare/b2_erptlag_cf.txt.
%
% Runs the gated measurement variant dynare/au_pac_b2erpt.mod -- au_pac.mod is NOT edited.
% ERPTLAG=0 must reproduce the committed au_pac.mod pins EXACTLY (that is the harness check).
% ERPTLAG=1 puts a Koyck pipeline (weights sum to 1, SS-exact, LONG-RUN ERPT unchanged) between
% pi_m_ne and the import-cost leg of pi_c.
%
% SIGN: s_gap UP = DEPRECIATION; a commodity boom must drive s_gap NEGATIVE.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
setenv('DYN_FLAGS','');

LAG = str2double(getenv('B2_LAG'));
RG  = str2double(getenv('B2_REGIME'));
assert(ismember(LAG,[0 1]) && ismember(RG,[0 1 2]), 'set B2_LAG and B2_REGIME');

eval(sprintf('dynare au_pac_b2erpt.mod -DREGIME=%d -DCOMFX=1 -DERPTLAG=%d nograph nolog noclearall', RG, LAG));

BANDS = [1.000001, 2.221267, 1.088043];   % R0, R1, R2
COMM  = [1.000000, 2.216785, 1.087599];
RNAME = {'VAR(R0)','full-MCE(R1)','HYBRID(R2)'};

fid = fopen('b2_erptlag_cf.txt','a');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

ev = oo_.dr.eigval; mx = max(abs(ev)); nexp = sum(abs(ev) > 1+1e-9);
n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
E  = @(nm) find(strcmp(M_.endo_names,nm),1);
Pn = @(nm) find(strcmp(M_.param_names,nm),1);
ib = Pn('beta_s_news'); iphi = Pn('phi_pc');
ic = find(strcmp(M_.exo_names,'eps_pcom'),1);
iep = find(strcmp(M_.exo_names,'eps_e_perm'),1);

pp('=== ERPTLAG=%d  REGIME=%d %s  %s ===', LAG, RG, RNAME{RG+1}, datestr(now,31));
pp('    max|eig| = %.6f   band %.6f   committed %.6f   n_exp=%d  nfwd=%d', ...
    mx, BANDS(RG+1), COMM(RG+1), nexp, M_.nfwrd);
if mx > BANDS(RG+1) + 1e-12, pp('    *** GATE BREACH ***'); else, pp('    GATE PASS'); end
if ~isempty(iphi), pp('    phi_pc (compiled) = %.4f', M_.params(iphi)); end

if RG == 0
  % ---- exact backward state space: sweep phi_pc x beta_s_news at machine precision ----
  if isempty(iphi), phis = NaN; else, phis = [0.50 0.65 0.75 0.85]; end
  pp('    %-8s %-12s | %-11s %-11s %-11s %-11s | %-12s %-12s', ...
     'phi_pc','beta_s_news','pi_au Q1','pi_au Q2','pi_au Q4','piQ Q1','s_gap Q1 el','CPI-ERPT h0');
  for ph = phis
    if ~isnan(ph), M_.params(iphi) = ph; end
    for bn = [0.0000 0.0395 0.1829]
      M_.params(ib) = bn;
      g1 = full(au_pac_b2erpt.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
             M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
      T = -(g1(:,n+1:2*n)\g1(:,1:n)); R = -(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
      x = zeros(n,9); x(:,2) = R(:,ic)*10.0; for h=3:9, x(:,h)=T*x(:,h-1); end
      xe = zeros(n,3); xe(:,2) = R(:,iep)*1.0;
      erpt0 = xe(E('pi_au'),2) / xe(E('e_level'),2);
      pp('    %-8.4f %-12.4f | %+11.5f %+11.5f %+11.5f %+11.5f | %+12.6f %+12.6f', ...
         ph, bn, x(E('pi_au'),2), x(E('pi_au'),3), x(E('pi_au'),5), x(E('piQ'),2), ...
         100*x(E('s_gap'),2)/10.0, erpt0);
    end
  end
  % ---- full ERPT profile + the other pins at the proposed phi_pc ----
  if ~isnan(phis(1)), M_.params(iphi) = 0.75; end
  M_.params(ib) = 0.0;   % COMFX inert -> comparable to the committed COMFX=0 pins
  g1 = full(au_pac_b2erpt.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
         M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
  T = -(g1(:,n+1:2*n)\g1(:,1:n)); R = -(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
  HH=205; xe=zeros(n,HH+1); xe(:,2)=R(:,iep)*1.0; for h=3:HH+1, xe(:,h)=T*xe(:,h-1); end
  cpi = cumsum(xe(E('pi_au'),2:end)); fxLR = xe(E('e_level'),201);
  pp('    CPI ERPT (cum pi_au / permanent FX): Q1 %.4f Q2 %.4f Q3 %.4f Q5 %.4f Q9 %.4f Q200 %.4f  [phi_pc=0.75]', ...
     cpi(1)/fxLR, cpi(2)/fxLR, cpi(3)/fxLR, cpi(5)/fxLR, cpi(9)/fxLR, cpi(200)/fxLR);
  pp('    share of LR delivered: Q1 %.3f  Q2 %.3f  Q4 %.3f', cpi(1)/cpi(200), cpi(2)/cpi(200), cpi(4)/cpi(200));
  % blast radius: monetary and commodity pins, COMFX inert
  xm = zeros(n,205); im = find(strcmp(M_.exo_names,'eps_i'),1);
  xm(:,2) = R(:,im)*1.0; for h=3:205, xm(:,h)=T*xm(:,h-1); end
  [~,km] = min(xm(E('yhat_au'),:)); [~,kp] = min(xm(E('pi_au'),:));
  pp('    MONETARY (1sd eps_i): yhat_au trough %+0.5f @Q%d | pi_au trough %+0.5f @Q%d | i_au Q1 %+0.5f', ...
     min(xm(E('yhat_au'),:)), km-1, min(xm(E('pi_au'),:)), kp-1, xm(E('i_au'),2));
  xc = zeros(n,205); xc(:,2)=R(:,ic)*10.0; for h=3:205, xc(:,h)=T*xc(:,h-1); end
  [~,ks] = min(xc(E('s_gap'),:));
  pp('    COMMODITY (10%% eps_pcom): s_gap peak %+0.4f%% @Q%d | yhat_au peak %+0.4f | pi_au Q1 %+0.5f', ...
     100*min(xc(E('s_gap'),:)), ks-1, max(xc(E('yhat_au'),:)), xc(E('pi_au'),2));
else
  ise = find(strcmp(M_.exo_names,'eps_pcom'),1);
  sc = 10.0 / sqrt(M_.Sigma_e(ise,ise));
  f = @(nm) oo_.irfs.([nm '_eps_pcom'])*sc;
  sg = f('s_gap'); pa = f('pi_au'); pq = f('piQ'); yh = f('yhat_au');
  pp('    (Dynare IRF rescaled to a 10%% eps_pcom; beta_s_news compiled = %.4f)', M_.params(ib));
  pp('    pi_au Q1 %+0.5f  Q2 %+0.5f  Q4 %+0.5f | piQ Q1 %+0.5f | yhat_au Q1 %+0.5f', ...
     pa(1), pa(2), pa(4), pq(1), yh(1));
  pp('    s_gap Q1 elast %+0.6f pp/pp | s_gap Q13 %+0.4f pp', 100*sg(1)/10.0, 100*sg(13));
  if sg(1) > 0, pp('    *** SIGN GUARD FAIL ***'); else, pp('    SIGN OK'); end
  im = find(strcmp(M_.exo_names,'eps_i'),1);
  fm = @(nm) oo_.irfs.([nm '_eps_i']);
  ym = fm('yhat_au'); pm2 = fm('pi_au');
  [vy,ky] = min(ym); [vp,kp] = min(pm2);
  pp('    MONETARY (1sd eps_i): yhat_au trough %+0.5f @Q%d | pi_au trough %+0.5f @Q%d', vy, ky, vp, kp);
end
pp('');
fclose(fid);
