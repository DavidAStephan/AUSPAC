% pc1_t0_diag -- ROW PC1 Tier 0, DIAGNOSIS ONLY (never scoreable). R0, T = 200, CWD = auspac/model, the BUILT PC0-prime model, calibration READ
% from rebase_calibration.txt (hash-matched). Question: what drives the no-shock rise of the consumption deflator against the VA deflator
% (+0.86 % at Q200 on the built model), and so the IG7a flow's no-shock level (-1.30 %)? Measured on AU_PI_C's own law:
%   pi_C = rho*pi_C(-1) + (1-rho)*[(1-omega)*(w_nm*pi_Q + w_nmk*pi_G) + omega*pi_M] + gst*TAU_GST_GAP + b*G(-1) + res,  w_nm + w_nmk = 1
% so, cumulated, P_C - P_QNM moves with: omega*(P_M_actual - P_QNM) + (1-omega)*w_nmk*(P_G - P_QNM) + [GST + EC]/(1-rho) terms + dynamics.
% Each piece is reported as its CHANGE SINCE LAUNCH (percent), with the flow's other components (real product wage, employment gap).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pc1_t0_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'pc1_t0.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
ip = @(n) M_.params(strcmp(M_.param_names, n));
[initB, innov0B, ~, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
nL = lastB - s0.dates(1) + 1; W = nL:(nL+T);   % launch quarter and the projection
g = @(x) s0{x}.data(W); cs = @(v) [0; cumsum(v(2:end))];
om = ip('au_pc_omega'); rho = ip('au_pc_rho'); wnmk = ip('au_pc_w_nmk'); b = ip('au_b_ecm_pc'); gst = ip('au_pc_gst'); l0 = ip('au_pc_lvl0');
S = g('AU_P_STAR_L'); PQ = 100*log(g('AU_PQ_NM')); PC = g('AU_P_C_L') + S; PM = g('AU_P_M_L') + S; PG = cs(g('AU_PI_G')); PG = PG - PG(1);
gap = (1 - om)*g('AU_P_QNM_L') + om*g('AU_P_M_L') - g('AU_P_C_L') - (1 - om)*S - l0;   % the PI_C EC bracket, as the built model writes it
dPQ = PQ - PQ(1); rel = @(x) (x - x(1)) - dPQ;
Q = [1 4 8 20 40 100 200] + 1;   % +1: element 1 is the launch quarter
fprintf(fid, 'pc1_t0_diag | %s | R0 | T=%d | model %s | omega %.4f rho %.4f w_nmk %.4f b_ecm %.4f\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, ...
        strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), om, rho, wnmk, b);
fprintf(fid, 'no-shock, change since launch at Q%s\n', sprintf(' %7d', Q - 1));
row = @(lab, v) fprintf(fid, '  %-44s %s\n', lab, sprintf(' %+7.3f', v(Q)));
row('P_C - P_QNM (actual levels, %)', rel(PC));
row('  omega*(P_M - P_QNM)', om*rel(PM));
row('  (1-omega)*w_nmk*(P_G - P_QNM)', (1 - om)*wnmk*rel(PG));
row('  GST: cum gst*TAU_GST_GAP/(1-rho)', cs(gst*g('AU_TAU_GST_GAP'))/(1 - rho));
row('  EC: cum b*gap(-1)/(1-rho)', [0; cumsum(b*gap(1:end-1))]/(1 - rho));
row('  PI_C EC gap itself', gap);
row('P_M - P_QNM (actual, %)', rel(PM));
row('P_M_NE + S - P_QNM', rel(g('AU_P_M_NE_L') + S));
row('P_M_E + S - P_QNM', rel(g('AU_P_M_E_L') + S));
row('  M_NE EC gap (STAR - S - P_M_NE_L)', g('AU_P_M_NE_STAR_L') - S - g('AU_P_M_NE_L'));
row('  M_E EC gap', g('AU_P_M_E_STAR_L') - S - g('AU_P_M_E_L'));
row('  PCM_AUD - PQ_NM_CYC (commodity leg)', g('AU_PCM_AUD_L') - g('AU_PQ_NM_CYC'));
row('  FUEL_AUD - PQ_NM_CYC', g('AU_P_FUEL_AUD_L') - g('AU_PQ_NM_CYC'));
row('  S_GAP (FX, %)', g('AU_S_GAP'));
d0 = @(v) v - v(1);
row('IG7a flow (%)', d0(100*(log(g('AU_COE')) - PC/100 - g('AU_NSTAR_L') - g('AU_PROD_LAB'))));
row('  real product wage AU_RW_L (%)', d0(100*g('AU_RW_L')));
row('  employment: log N - NSTAR (%)', d0(100*(log(g('AU_N')) - g('AU_NSTAR_L'))));
row('  -(P_C - P_QNM) (%)', -rel(PC));
fprintf(fid, 'PC1 T0 DIAG: DONE\n'); fprintf('pc1_t0_diag -> %s\n', out);
