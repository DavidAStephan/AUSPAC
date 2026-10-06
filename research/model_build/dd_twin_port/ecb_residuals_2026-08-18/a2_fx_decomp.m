% a2_fx_decomp.m -- register 1.-58 item A2 (FX channel split) + item A4 (fiscal-exogenous CF).
%
% All REGIME=0 (one compile). Three deliverables:
%   [A2-1] exact term decomposition of the s_gap equation under 100bp eps_i -- which leg
%          delivers the -1.33% appreciation, flows and rho_s-accumulated contributions.
%   [A2-2] the belief-literal pv_i_uip vs the MODEL-CONSISTENT console on the live rate path
%          (the exact analogue of P1's EH console): pv_console(t) = (1-b)*sum b^k (rdiff-anchor),
%          plus the pure-UIP console (undiscounted sum of the future rate differential).
%          Answers: is the R0 FX big because the belief over-prices the rate path, or because
%          rho_s accumulates a correctly-priced flow?
%   [A4]   re-solve with phi_g = 0 and alpha_tauG_y = 0 (fiscal exogenous, ECB-BASE 4.2's
%          convention) and report the monetary IRF difference. In-memory param change only.
%
% au_pac.mod is NOT modified. Build left in REGIME=0.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
outdir = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_residuals_2026-08-18';
fid = fopen(fullfile(outdir,'a2_fx_decomp.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

H = 60; K = 460;   % report horizon / console truncation horizon
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'a2_fx_decomp(R0)');

n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
row = @(v) find(strcmp(M_.endo_names,v),1);
col = @(s) find(strcmp(M_.exo_names,s),1);
gTR = @(prm) buildTR(M_, ss, ne, n, prm);
[T,R] = gTR(M_.params);

tgt = 0.25;  % 100bp annualised
cs  = col('eps_i');
% long paths (deviation space), K quarters
X = zeros(n,K); X(:,1) = R(:,cs)*tgt;
for h = 2:K, X(:,h) = T*X(:,h-1); end
P = @(v) X(row(v),:);   % path getter (deviation units)

prm = @(nm) M_.params(strcmp(M_.param_names,nm));
rho_s = prm('rho_s'); a_uip = prm('alpha_s_uip'); a_pi = prm('alpha_s_pi');
b_tot = prm('beta_s_tot'); a_rl = prm('alpha_s_rlong'); a_nfa = prm('alpha_s_nfa');
buip = prm('beta_uip'); rpa = prm('rho_pv_anchor');

pp('A2 -- REGIME=0 s_gap decomposition under 100bp eps_i   (all deviation space; s_gap x100 = %%)');
pp('rho_s=%.4g alpha_s_uip=%.4g alpha_s_pi=%.4g beta_s_tot=%.4g alpha_s_rlong=%.4g alpha_s_nfa=%.6g', ...
   rho_s, a_uip, a_pi, b_tot, a_rl, a_nfa);
pp('');

sg   = P('s_gap');
pvu  = P('pv_i_uip');
lagp = @(y) [0 y(1:end-1)];
% flow terms (foreign vars do not move under eps_i; verified below via the identity)
F2 = -a_uip * pvu;
F3 =  a_pi * (P('pi_au_gap') - P('pi_us_gap'));
F4 = -b_tot * P('pcom_gap');
F5 = -a_rl * ( (lagp(P('i_10y_eh')) - lagp(P('cp_gap')) - lagp(P('pi_c'))) ...
             - (lagp(P('ibar_us')) + lagp(P('ustp_gap')) - lagp(P('pi_us'))) );
F6 = -(1-rho_s) * a_nfa * (lagp(P('nfa_gdp')) - lagp(P('nfa_bar')));
resid = sg - (rho_s*lagp(sg) + F2 + F3 + F4 + F5 + F6);
pp('identity max|resid| over %dq = %.3e   (must be ~0)', H, max(abs(resid(1:H))));

% rho_s-accumulated contributions: Acc_K(t) = sum_j rho_s^(t-j) F_K(j)
acc = @(F) filter(1, [1 -rho_s], F);
A2c=acc(F2); A3c=acc(F3); A4c=acc(F4); A5c=acc(F5); A6c=acc(F6);
pp('');
pp('  q   s_gap%%   | UIP-PV    PPP(pi)   commod    rlong     NFA      (accumulated contributions, %%)');
for q = [1 2 4 6 8 12 16 20 24 32 40]
    pp(' %3d  %+8.4f | %+8.4f  %+8.4f  %+8.4f  %+8.4f  %+8.4f', q, 100*sg(q), ...
       100*A2c(q), 100*A3c(q), 100*A4c(q), 100*A5c(q), 100*A6c(q));
end

% ---- belief pv_i_uip literal, term-by-term ----
pp('');
pp('A2 -- belief pv_i_uip literal decomposition (top terms, deviation x coef; units of pv_i_uip)');
TERMS = { -0.080000000000,'i_us',0;  0.242630427848,'b_g_gap',1;  0.008809078677,'b_s_gap',1; ...
          -0.031602569754,'b_s_gap_lag',1;  1.946598899368,'b_yhat_nm',1;  0.047558012153,'b_q_m_gap',1; ...
           0.060737570989,'b_yhat_nmk_gap',1;  0.093714476654,'b_yhat_dw_gap',1;  0.435894568787,'b_i_gap',1; ...
           0.028008948506,'b_pi_au_gap',1;  -7.649814723735,'b_u_gap',1;  -0.051960968116,'b_yhat_us',1; ...
          -0.060167279357,'pi_us_gap',1;  -0.000023640580,'piQ',1;  0.000625694341,'pi_m',1;  0.000191226379,'dln_pcom',1 };
pp('  q  pv_i_uip  | b_i_gap   b_u_gap   b_yhat_nm  b_g_gap   others');
chk = zeros(1,K);
tb_i = zeros(1,K); tb_u = zeros(1,K); tb_y = zeros(1,K); tb_g = zeros(1,K);
for it = 1:size(TERMS,1)
    c = TERMS{it,1}; vn = TERMS{it,2}; lg = TERMS{it,3};
    y = P(vn); if lg, y = lagp(y); end
    t = c*y; chk = chk + t;
    switch vn
        case 'b_i_gap',    tb_i = t;
        case 'b_u_gap',    tb_u = t;
        case 'b_yhat_nm',  tb_y = t;
        case 'b_g_gap',    tb_g = t;
    end
end
oth = chk - tb_i - tb_u - tb_y - tb_g;
pp('  literal identity max|pv - sum| = %.3e', max(abs(pvu(1:H)-chk(1:H))));
for q = [1 2 4 6 8 12 16 20 32]
    pp(' %3d  %+8.4f | %+8.4f  %+8.4f  %+8.4f  %+8.4f  %+8.4f', q, pvu(q), tb_i(q), tb_u(q), tb_y(q), tb_g(q), oth(q));
end

% ---- consoles on the live path ----
rdiff = P('i_au') - P('ibar');          % i_us leg is zero under eps_i
anch = filter(1-rpa, [1 -rpa], rdiff);  % pv_anchor_uip law on the live path
gap = rdiff - anch;
pvcon = zeros(1,H); uipcon = zeros(1,H);
for t = 1:H
    ks = 0:(K-t); w = buip.^ks;
    pvcon(t)  = (1-buip) * sum(w .* gap(t:K));
    uipcon(t) = sum(rdiff(t:K));        % undiscounted future rate differential, %/q units
end
pp('');
pp('A2 -- pv_i_uip: BELIEF literal vs MODEL-CONSISTENT console on the live R0 rate path');
pp('      (uip_console = undiscounted sum of future rdiff = pure-UIP appreciation in %%)');
pp('  q  belief_pv  console_pv  ratio    pure_UIP_%%   actual_s_gap%%');
for q = [1 2 4 6 8 12 16 20]
    rt = NaN; if abs(pvcon(q))>1e-9, rt = pvu(q)/pvcon(q); end
    pp(' %3d  %+8.4f  %+8.4f  %+7.2f   %+8.3f     %+8.4f', q, pvu(q), pvcon(q), rt, -uipcon(q), 100*sg(q));
end
% counterfactual: belief literal replaced by the console object, same rho_s accumulation
F2cf = -a_uip*pvcon; A2cf = filter(1,[1 -rho_s],F2cf);
sgcf = A2c*0; sgcf(1:H) = 100*(A2cf(1:H) + A3c(1:H) + A4c(1:H) + A5c(1:H) + A6c(1:H));
pp('');
pp('  partial-equilibrium CF: UIP leg priced by the console instead of the belief:');
pp('  s_gap_cf peak %+8.4f%% (actual peak %+8.4f%%)  [PE only -- no feedback]', ...
    min(sgcf(1:H)), 100*min(sg(1:H)));

% ---- A4: fiscal-exogenous counterfactual ----
pp('');
pp('====================================================================');
pp('A4 -- monetary 100bp with phi_g = 0 and alpha_tauG_y = 0 (ECB-BASE "exogenous fiscal")');
prm2 = M_.params;
prm2(strcmp(M_.param_names,'phi_g')) = 0;
prm2(strcmp(M_.param_names,'alpha_tauG_y')) = 0;
[T2,R2] = gTR(prm2);
X2 = zeros(n,H); X2(:,1) = R2(:,cs)*tgt;
for h = 2:H, X2(:,h) = T2*X2(:,h-1); end
LV = {'ln_Q','yhat_au','ln_C','ln_IB','ln_IH','ln_N','ln_G','s_gap'};
RT = {'piQ','pi_c','pi_au','pi_w','i_au','i_10y'};
pp('   %-10s %19s | %19s', 'variable', 'BASELINE  peak @Q', 'FISC-EXOG peak @Q');
for v = [LV RT]
    vn = v{1}; r = row(vn); if isempty(r), continue; end
    isrt = any(strcmp(vn,RT)); f = 100; if isrt, f = 4; end
    yb = X(r,1:H)*f; yc = X2(r,1:H)*f;
    [~,qb] = max(abs(yb)); [~,qc] = max(abs(yc));
    pp('   %-10s %+12.4f %6d | %+12.4f %6d', vn, yb(qb), qb, yc(qc), qc);
end
% y/y CPI both
for lab = {'BASELINE','FISCEXOG'}
    if strcmp(lab{1},'BASELINE'), yc = X(row('pi_c'),1:H)*1; else, yc = X2(row('pi_c'),1:H)*1; end
    ye = yc(4:end)+yc(3:end-1)+yc(2:end-2)+yc(1:end-3); [~,qq] = max(abs(ye));
    pp('   pi_c[y/y] %s  peak %+8.4f @Q%d', lab{1}, ye(qq), qq+3);
end
pp('');
pp('done.');
fclose(fid);
fprintf('\nwrote a2_fx_decomp.txt\n');

function [T,R] = buildTR(M_, ss, ne, n, prm)
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), prm, ss, ...
              M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
    T = -(J0\Jm1); R = -(J0\Jexo);
end
