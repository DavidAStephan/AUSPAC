% p06_epsg_decomp -- ROW P0.6, the fiscal-cluster instrument: an R0 decomposition of eps_g (government consumption +1 % of GDP at
% its peak, TRANSITORY -- the class table's own arm and normalisation, shock_defs 'g_gdp_pk'), T = 200, CWD auspac/model.
% Every decomposition is an EXACT identity of the compiled equations, evaluated on the two simulated paths and differenced, so
% each block prints its own closure residual (the pieces must sum to the object). Output: evidence/<P06_TAG>.txt
% (default eps_g_decomp_L135A.txt). ⛔ Measures only; predicts nothing (feedback: predict nothing from one equation).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'p06_epsg_decomp: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; tag = getenv('P06_TAG'); if isempty(tag), tag = 'eps_g_decomp_L135A'; end
out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', [tag '.txt']);
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
% the calibration of record, READ (not re-closed: a differenced experiment does not need it, Check RC reads it fresh)
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
fprintf(fid, 'p06_epsg_decomp | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
% ---- the arm, normalised exactly as class_table_probe.m does (two-pass on shock_base_of 'g_gdp_pk')
ARMS = shock_defs('class'); sh = ARMS(strcmp({ARMS.cert}, 'eps_g')); assert(numel(sh) == 1);
p1 = 1.0;   % class_table_probe.m's own pass-1: shrink by 100 until the backward Newton returns (a 1.0 res_AU_G is a 172 % jump in G)
while true
    try, [s1, ~] = shock_run_arm(sh, p1, innov0B, exonB, initB, T, lastB); if all(isfinite(s1.AU_YER(rs).data)), break, end, catch, end
    p1 = p1/100; assert(p1 > 1e-8, 'p06: pass-1 never solved');
end
b1 = shock_base_of(sh.base_kind, s1, s0, rs, lastB)/p1; scale = 1 / b1;
for pass = 1:4
    [s1, ~] = shock_run_arm(sh, scale, innov0B, exonB, initB, T, lastB); b2 = shock_base_of(sh.base_kind, s1, s0, rs, lastB);
    if abs(b2 - 1) < 0.01, break, end, scale = scale / b2;
end
fprintf(fid, 'eps_g: res_AU_G impulse %.6g, realised base (100*dlnG*w_g peak over Q1-40) %.5f (target 1)\n', scale, b2);
a = @(v) s1{v}(rs).data; b = @(v) s0{v}(rs).data;
dl = @(v) 100*(log(a(v)) - log(b(v))); dv = @(v) a(v) - b(v);
lag = @(x) [0; x(1:end-1)];
Q = [1 2 4 6 8 12 16 20 30 40];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); qh = sprintf(' %8s', qlab{:});
hdr = @(t) fprintf(fid, '\n%s\n%-44s%s\n', t, '', qh);
row = @(lbl, x) fprintf(fid, '  %-42s%s\n', lbl, sprintf(' %+8.4f', x(Q)));
ext = @(x, W) deal_ext(x, W);

% ======================================================= 1. THE CLASS LEGS, with the class band and sign beside each
yy4 = @(q) arrayfun(@(t) sum(q(max(1,t-3):t)), (1:numel(q))');
L.gdp = dl('AU_YER'); L.cons = dl('AU_HH_COR'); L.bi = 100*(log(a('AU_IB_M') + a('AU_IB_NM')) - log(b('AU_IB_M') + b('AU_IB_NM')));
L.imp = dl('AU_M'); L.exp = dl('AU_X'); L.u = dv('AU_U'); L.cpiyy = yy4(diff([0; dl('AU_PQ')])); L.rate = 4*dv('AU_I_GAP');
L.rer = dv('AU_S_GAP') + dv('AU_S_BAR'); L.dw = dl('AU_IH');
CL = {'gdp', 'gdp_pct', '+0.855..+1.24 AGREE+'; 'cons', 'consumption_pct', '-0.75..-0.24 SPLIT'; 'bi', 'business_investment_pct', '+0.58..+1.32 SPLIT (biphasic)';
      'imp', 'imports_pct', '+0.41..+1.13 AGREE+'; 'exp', 'exports_pct', '-0.83..-0.28 AGREE-'; 'cpiyy', 'cpi_inflation_yy_pp', '+0.147..+0.445 AGREE+';
      'rate', 'policy_rate_ann_pp', '+0.22..+0.28 AGREE+ (n=1)'; 'u', 'unemployment_rate_pp', '-0.44..-0.19 AGREE- (n=1)'; 'rer', 'real_exchange_rate_pct', '(no band)'; 'dw', 'dwelling_investment_pct', '(no band)'};
hdr('1. CLASS LEGS (class-table objects; extremum = argmax |x| over Q1-160, the class table''s window)');
for k = 1:size(CL, 1)
    x = L.(CL{k, 1}); [v, q] = ext(x, 160);
    fprintf(fid, '  %-26s %-28s ext %+8.4f @Q%-3d | %s\n', CL{k, 2}, CL{k, 3}, v, q, sprintf(' %+8.4f', x(Q)));
end

% ======================================================= 2. GDP BY EXPENDITURE (contribution, % of baseline GDP)
hdr('2. GDP = C + IB_M + IB_NM + IH + X - M + G + IG + IV_L + REST (+ res, C_RDEV): contributions, % of baseline GDP');
Y0 = b('AU_YER'); comp = {'AU_HH_COR', +1; 'AU_IB_M', +1; 'AU_IB_NM', +1; 'AU_IH', +1; 'AU_X', +1; 'AU_M', -1; 'AU_G', +1; 'AU_IG', +1; 'AU_IV_L', +1; 'AU_REST_DEM', +1; 'res_AU_YER', +1; 'AU_C_RDEV', +1};
tot = zeros(T, 1);
for k = 1:size(comp, 1)
    c = comp{k, 2}*100*dv(comp{k, 1})./Y0; tot = tot + c; row(sprintf('%s%s', ternary(comp{k, 2} < 0, '-', ''), comp{k, 1}), c);
end
row('SUM', tot); row('GDP % (dl AU_YER)', L.gdp); row('closure (SUM - 100*dY/Y0)', tot - 100*dv('AU_YER')./Y0);

% ======================================================= 2b. THE SHOCKED VARIABLE ITSELF: the G host law
% diff(log G) = g_g/100 + ecm_g*(G_O(-1) - log G(-1)) + L1_g*(diff(log G(-1)) - g_g/100) + res_AU_G
eg = P('au_ecm_pac_g'); lg = P('au_g_pac_L1'); lnG = dl('AU_G')/100; dlnG = diff([0; lnG]);
g1_ = 100*cumsum(eg*(lag(dv('AU_G_O')) - lag(lnG))); g2_ = 100*cumsum(lg*lag(dlnG)); g3_ = 100*cumsum(dv('res_AU_G'));
hdr(sprintf('2b. THE G HOST (ecm_g %.4g, L1_g %.4g): each term cumulated to a level contribution, %% of G', eg, lg));
row('ECM to the fiscal target G_O', g1_); row('own lag (momentum)', g2_); row('the shock res_AU_G', g3_); row('SUM', g1_+g2_+g3_); row('AU_G % (dl)', dl('AU_G'));
row('AU_G_O target (x100)', 100*dv('AU_G_O'));
cr = roots([1, -(1 + lg - eg), lg]);
fprintf(fid, '  the host''s own characteristic roots (target fixed): x_t = %.4f x_{t-1} - %.4f x_{t-2} -> roots %s; modulus %.4f; %s\n', ...
        1 + lg - eg, lg, mat2str(cr.', 4), abs(cr(1)), ternary(isreal(cr), 'REAL (no cycle)', sprintf('COMPLEX: period %.1f quarters', 2*pi/abs(angle(cr(1))))));
[gmin, qgmin] = min(dl('AU_G')); [gmax, qgmax] = max(dl('AU_G'));
fprintf(fid, '  G path: peak %+.4f %% @Q%d, trough %+.4f %% @Q%d (undershoot %.1f %% of the peak)\n', gmax, qgmax, gmin, qgmin, -100*gmin/gmax);

% ======================================================= 3. NON-MINING BUSINESS INVESTMENT: the host law, term by term
% diff(log IB_NM) = ecm*(TARGET(-1) - log IB_NM(-1)) + L1*dlnIB(-1) + L2*DLN_IB1(-1) + pe_ibnm_o + gn*diff(IB_NM_O(-1))
%                   + hat_w*pe_ibhat + ygap*diff(YHAT_NM_DEM(-1)) + kacc*Q_GAP(-1) + res;     TARGET = IB_NM_O + sigma*RKB_GAP(-1)
ecm = P('au_ecm_pac_binv'); sig = P('sigma_nm_w'); L1 = P('au_ib_nm_pac_L1'); L2 = P('au_ib_nm_pac_L2');
gn = P('pac_binv_component1_pac_growth_neutrality_correction'); hw = P('au_binv_hat_w'); yg = P('au_binv_ygap'); kq = P('au_binv_kacc');
dlnib = diff([0; dl('AU_IB_NM')])/100;                       % the deviation of diff(log IB_NM), fraction
lnib = dl('AU_IB_NM')/100; rkb = dv('AU_RKB_GAP'); ibo = dv('AU_IB_NM_O');
t_uc   = ecm*sig*lag(lag(rkb));                              % the user-cost leg of TARGET(-1)
t_lvl  = ecm*(lag(ibo) - lag(lnib));                         % the level gap (target's capacity part vs the stock of investment)
t_own  = L1*lag(dlnib) + L2*lag(lag(dlnib));                 % own lags
t_pe   = dv('pe_ibnm_o') + hw*dv('pe_ibhat');                % the PAC expectation terms (VAR-based, R0)
t_gn   = gn*lag(diff([0; ibo]));
t_acc  = yg*lag(diff([0; dv('AU_YHAT_NM_DEM')]));            % the ACCELERATOR (output-gap growth; Q1's change is x(1) - 0)
t_kq   = kq*lag(dv('AU_Q_GAP'));                             % the capital gap
t_res  = dv('res_AU_IB_NM');
terms = {'user cost  ecm*sigma*RKB_GAP(-2)', t_uc; 'level gap  ecm*(IB_NM_O - lnIB)(-1)', t_lvl; 'own lags', t_own; 'PAC expectations pe_ibnm_o + pe_ibhat', t_pe;
         'growth-neutrality term', t_gn; 'ACCELERATOR ygap*dYHAT_NM_DEM(-1)', t_acc; 'capital gap kacc*Q_GAP(-1)', t_kq; 'residual', t_res};
hdr('3. NON-MINING BUSINESS INVESTMENT (AU_IB_NM): the host law, each term CUMULATED to a level contribution, %');
S = zeros(T, 1);
for k = 1:size(terms, 1), c = 100*cumsum(terms{k, 2}); S = S + c; row(terms{k, 1}, c); end
row('SUM of terms', S); row('AU_IB_NM % (dl)', dl('AU_IB_NM')); row('closure', S - dl('AU_IB_NM'));
row('AU_IB_M % (mining; commodity-only cash flow)', dl('AU_IB_M'));
fprintf(fid, '  params: ecm %.4g sigma %.4g L1 %.4g L2 %.4g gn %.4g hat_w %.4g ygap %.4g kacc %.4g\n', ecm, sig, L1, L2, gn, hw, yg, kq);
% the user cost's own drivers: RKB_GAP = rkb_i10y*I10Y_GAP + ar*RKB_GAP(-1) - fisher*(PIBAR - pi_ss - PITAR_EFF) + rpk*RP_K/100 - cgk*CG_K + cit*TAU_CIT_GAP + res
ri = P('au_rkb_i10y'); ar = P('au_rkb_ar_L1'); fi = P('au_rkb_fisher'); rp = P('au_rkb_rpk'); cg = P('au_rkb_cgk'); ct = P('au_rkb_cit');
f = @(x) filter(1, [1 -ar], x);                              % the AR(1) carries each input forward
hdr('3b. THE USER COST AU_RKB_GAP (pp), each input carried through its AR(1)');
u1 = f(ri*dv('AU_I10Y_GAP')); u2 = f(-fi*(dv('AU_PIBAR') - dv('AU_PITAR_EFF'))); u3 = f(rp*dv('AU_RP_K')/100); u4 = f(-cg*dv('AU_CG_K')); u5 = f(ct*dv('AU_TAU_CIT_GAP')); u6 = f(dv('res_AU_RKB_GAP'));
row('10-y rate leg', u1); row('Fisher (anchor) leg', u2); row('risk premium on capital', u3); row('capital gains', u4); row('CIT', u5); row('residual', u6);
row('SUM', u1+u2+u3+u4+u5+u6); row('AU_RKB_GAP', rkb); row('AU_I10Y_GAP (%/q)', dv('AU_I10Y_GAP')); row('AU_YHAT_NM_DEM (x100)', 100*dv('AU_YHAT_NM_DEM'));

% ======================================================= 4. IMPORTS
% diff(log M) = g + ecm_m*(M_O(-1) - log M(-1)) + L1*(...) + diff(IAD_L) - G_IAD + res ;  IAD_L = sum_k w_iad_k * log(X_k)
hdr('4. IMPORTS: the absorption index IAD_L by component (w_iad_k * dln X_k, %), and the host');
W = {'w_iad_c', 'AU_HH_COR'; 'w_iad_ibnm', 'AU_IB_NM'; 'w_iad_ibm', 'AU_IB_M'; 'w_iad_ih', 'AU_IH'; 'w_iad_g', 'AU_G'; 'w_iad_x', 'AU_X'; 'w_iad_ig', 'AU_IG'};
Sa = zeros(T, 1);
for k = 1:size(W, 1), c = P(W{k, 1})*dl(W{k, 2}); Sa = Sa + c; row(sprintf('%s (%.4f) * dln %s', W{k, 1}, P(W{k, 1}), W{k, 2}), c); end
row('SUM = dIAD_L x100', Sa); row('closure vs 100*d AU_IAD_L', Sa - 100*dv('AU_IAD_L'));
ecm_m = P('au_ecm_pac_m'); L1m = P('au_m_pac_L1'); dlnm = diff([0; dl('AU_M')])/100; lnm = dl('AU_M')/100;
m1 = 100*cumsum(diff([0; dv('AU_IAD_L')])); m2 = 100*cumsum(ecm_m*(lag(dv('AU_M_O')) - lag(lnm))); m3 = 100*cumsum(L1m*lag(dlnm)); m4 = 100*cumsum(dv('res_AU_M')); m5 = -100*cumsum(dv('AU_G_IAD'));
row('host: contemporaneous absorption (cum dIAD_L)', m1); row('host: ECM to target M_O', m2); row('host: own lag', m3); row('host: -G_IAD', m5); row('host: residual', m4);
row('SUM', m1+m2+m3+m4+m5); row('AU_M % (dl)', dl('AU_M'));
mabs = P('au_m_abs'); gne = P('au_gamma_m_ne_w'); ge = P('au_gamma_m_e_w'); chi = P('chi_m_cyc_w');
row('target M_O: m_abs*IAD_L (x100)', 100*mabs*dv('AU_IAD_L')); row('target M_O: gamma_ne*RPM_NE_GAP (x100)', 100*gne*dv('AU_RPM_NE_GAP'));
row('target M_O: gamma_e*RPM_E_GAP (x100)', 100*ge*dv('AU_RPM_E_GAP')); row('target M_O: chi*YHAT_NM_DEM(-1) (x100)', 100*chi*lag(dv('AU_YHAT_NM_DEM')));
row('AU_M_O (x100)', 100*dv('AU_M_O'));

% ======================================================= 5. CPI: headline by component; the core by leg; the exchange rate
% AU_PI_AU = w_food*PI_FOOD + w_en*PI_EN + w_rent*(PIBAR + PI_Q_DW) + (1 - w_food - w_en - w_rent)*PI_AU_CORE; PI_AU_CORE = PI_C + res
wf = P('au_cpi_w_food'); we = P('au_cpi_w_en'); wr = P('au_cpi_w_rent'); wc = 1 - wf - we - wr;
hdr('5. HEADLINE CPI (AU_PI_AU, %/q) by component, each y/y-summed (yy4) so it reads in the class leg''s units');
h1 = yy4(wf*dv('AU_PI_AU_FOOD')); h2 = yy4(we*dv('AU_PI_AU_EN')); h3 = yy4(wr*(dv('AU_PIBAR') + dv('AU_PI_Q_DW'))); h4 = yy4(wc*dv('AU_PI_AU_CORE'));
row(sprintf('food (w %.3f)', wf), h1); row(sprintf('energy (w %.3f)', we), h2); row(sprintf('rent (w %.3f): PIBAR + PI_Q_DW', wr), h3); row(sprintf('core (w %.3f)', wc), h4);
row('SUM', h1+h2+h3+h4); row('yy4(AU_PI_AU)', yy4(dv('AU_PI_AU'))); row('class leg cpi_inflation_yy_pp', L.cpiyy);
% PI_C = rho*PI_C(-1) + (1-rho)*((1-om)*(dlnPQ_NM*100*w_nm + w_nmk*PI_G) + om*PI_M) + gst*TAU_GST_GAP + b_ecm*(level gap)(-1) + res
rho = P('au_pc_rho'); om = P('au_pc_omega'); wn = P('au_pc_w_nm'); wk = P('au_pc_w_nmk'); gs = P('au_pc_gst'); be = P('au_b_ecm_pc');
fr = @(x) filter(1, [1 -rho], x);
lvl = lag(dv('AU_P_QNM_L')*(1-om) + dv('AU_P_M_L')*om - dv('AU_P_C_L') - dv('AU_P_STAR_L')*(1-om));
c1_ = fr((1-rho)*(1-om)*wn*100*diff([0; log(a('AU_PQ_NM')) - log(b('AU_PQ_NM'))])); c2_ = fr((1-rho)*(1-om)*wk*dv('AU_PI_G'));
c3_ = fr((1-rho)*om*dv('AU_PI_M')); c4_ = fr(gs*dv('AU_TAU_GST_GAP')); c5_ = fr(be*lvl); c6_ = fr(dv('res_AU_PI_C'));
hdr('5b. CORE AU_PI_C (%/q, y/y-summed) by leg, each carried through the rho lag');
row('domestic VA (non-market PQ_NM)', yy4(c1_)); row('government VA price PI_G', yy4(c2_)); row('IMPORT PRICES PI_M', yy4(c3_)); row('GST', yy4(c4_));
row('level ECM', yy4(c5_)); row('residual', yy4(c6_)); row('SUM', yy4(c1_+c2_+c3_+c4_+c5_+c6_)); row('yy4(AU_PI_C)', yy4(dv('AU_PI_C')));
row('AU_PI_M (%/q)', dv('AU_PI_M')); row('AU_PI_M_NE (%/q)', dv('AU_PI_M_NE')); row('100*dln AU_PQ_NM (%/q)', diff([0; dl('AU_PQ_NM')]));
row('AU_S_GAP (%; NEGATIVE = appreciation)', dv('AU_S_GAP')); row('AU_PV_I_UIP (UIP expected-rate PV)', dv('AU_PV_I_UIP')); row('AU_PI_GAP (%/q)', dv('AU_PI_GAP'));

% ======================================================= 6. THE TAYLOR RULE: I_GAP = rho*I_GAP(-1) + pi_r*PI_GAP(-1) + u_r*U_GAP(-1) + res
tr = P('au_taylor_rho'); tp = P('au_taylor_pi_r'); tu = P('au_taylor_u_r'); ft = @(x) filter(1, [1 -tr], x);
hdr(sprintf('6. POLICY RATE (annualised pp): I_GAP = %.4f*I_GAP(-1) + %.5f*PI_GAP(-1) + %.5f*U_GAP(-1), each input through the smoothing', tr, tp, tu));
r1 = 4*ft(tp*lag(dv('AU_PI_GAP'))); r2 = 4*ft(tu*lag(dv('AU_U_GAP'))); r3 = 4*ft(dv('res_AU_I_GAP'));
row('inflation-gap input', r1); row('unemployment-gap input', r2); row('residual', r3); row('SUM', r1+r2+r3); row('4*AU_I_GAP', L.rate);
row('AU_U_GAP (pp)', dv('AU_U_GAP')); row('AU_Y_GAP (x100)', 100*dv('AU_Y_GAP')); row('AU_YHAT_NM_DEM (x100)', 100*dv('AU_YHAT_NM_DEM'));
row('employment AU_N %', dl('AU_N'));
fprintf(fid, '\nP06 DECOMPOSITION: DONE\n'); fprintf('p06 -> %s\n', out);

function [v, q] = deal_ext(x, W)
xx = x(1:min(W, numel(x))); [~, q] = max(abs(xx)); v = xx(q);
end
function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
