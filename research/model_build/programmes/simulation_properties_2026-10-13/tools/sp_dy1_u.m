function sp_dy1_u(out)
% sp_dy1_u -- ROW SP.DY1 Tier 0 (PREREG_SP_DY1.md; R333): where the monetary unemployment response is lost. R0, the class table's eps_i arm
% (res_AU_I_GAP and res_bs_i_gap +0.25 at Q1), T = 60; deviations from the no-shock path; the exact labour accounting split at the u peak.
% Token 'SP_DY1 U: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_DY1 U (Tier 0, R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 60; [initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B);
X = innov0B.data; for e = {'res_AU_I_GAP', 'res_bs_i_gap'}, j = find(strcmp(exonB, e{1}), 1); X(1, j) = X(1, j) + 0.25; end
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
rs = (lastB+1):(lastB+T); g0 = @(v) s0{v}(rs).data; g1 = @(v) s1{v}(rs).data;
dl = @(v) 100*(log(g1(v)) - log(g0(v))); dv = @(v) g1(v) - g0(v);
du = dv('AU_U_GAP'); [~, qu] = max(du(1:40)); dy = 100*dv('AU_Y_GAP'); [~, qy] = min(dy(1:40));
p('u-gap peak %+.4f pp @Q%d (C0: class table R0 +0.0458, auspac-q12); output-gap trough %+.4f pp @Q%d; GDP trough %+.4f %%\n', du(qu), qu, dy(qy), qy, min(dl('AU_YER')));
% accounting check: AU_N = sum of the four sectors
nsum = g1('AU_N_MKT') + g1('AU_N_NMK') + g1('AU_N_M') + g1('AU_N_AG'); p('C-N: max |AU_N - sum of sectors| / AU_N = %.2e\n', max(abs(nsum - g1('AU_N'))./g1('AU_N')));
% the split at the u peak (linearised): du = -(1-ubar)*100*(dN_LEVEL - 0.5 dLFP), dN_LEVEL = dlogN - dNSTAR
ub = g0('AU_UBAR_EFF')/100; N0 = g0('AU_N'); q = qu;
sM = g0('AU_N_MKT')./N0; sK = g0('AU_N_NMK')./N0; sMi = g0('AU_N_M')./N0; sA = g0('AU_N_AG')./N0;
xL = dl('AU_L_MKT'); xH = dv('AU_H_GAP'); xT = dv('AU_HRS_TR_L'); xR = dv('AU_HMKT_REL_L'); xK = dl('AU_N_NMK'); xMi = dl('AU_N_M'); xA = dl('AU_N_AG');
xS = dv('AU_NSTAR_L'); xP = dv('AU_LFP_GAP');
k = -(1 - ub(q))*100;
cont.mkt_hours     = k * sM(q) * xL(q)/100;
cont.hours_per_w   = k * sM(q) * (-xH(q));
cont.mkt_other     = k * sM(q) * (-(xT(q) + xR(q)));
cont.non_market    = k * sK(q) * xK(q)/100;
cont.mining        = k * sMi(q) * xMi(q)/100;
cont.farm          = k * sA(q) * xA(q)/100;
cont.trend_heads   = k * (-xS(q));
cont.participation = k * (-0.5*xP(q));
f = fieldnames(cont); tot = 0; p('\nsplit of du at the u peak Q%d (pp):', qu);
for i = 1:numel(f), p(' %s %+.4f |', f{i}, cont.(f{i})); tot = tot + cont.(f{i}); end
p(' sum %+.4f vs du %+.4f (C1 residual %.1f %%)\n', tot, du(qu), 100*abs(tot - du(qu))/abs(du(qu)));
p('Okun: du/dY_GAP at the u peak %.3f; du(peak)/dY_GAP(trough) %.3f\n', du(qu)/dy(qu), du(qu)/dy(qy));
p('\npaths (Q1..Q16): deviations\n');
V = {'AU_YER','%'; 'AU_Y_GAP','pp'; 'AU_YHAT_NM_DEM','pp'; 'AU_L_MKT','%'; 'AU_H_GAP','pp'; 'AU_N_MKT','%'; 'AU_N_NMK','%'; 'AU_N_M','%'; 'AU_N','%'; 'AU_LFP_GAP','pp'; 'AU_U_GAP','pp'; 'AU_L_TARGET','pp'};
for i = 1:size(V, 1)
    v = V{i, 1}; if strcmp(V{i,2}, '%'), x = dl(v); elseif strcmp(v, 'AU_U_GAP'), x = dv(v); else, x = 100*dv(v); end
    p('%-15s', v); p(' %+7.3f', x([1 2 3 4 6 8 10 12 14 16])); p('\n');
end
p('(columns: Q1 Q2 Q3 Q4 Q6 Q8 Q10 Q12 Q14 Q16)\n');
% the market-hours host's terms, cumulated to the hours trough
P = @(n) M_.params(strcmp(M_.param_names, n));
lL = log(g1('AU_L_MKT')) - log(g0('AU_L_MKT')); [~, qh] = min(lL(1:40));
tg = dv('AU_L_TARGET'); dYg = dv('AU_Y_GAP'); yh = dv('AU_YHAT_NM_DEM');
lag = @(x) [0; x(1:end-1)];
t.EC   = P('au_ecm_pac_l') * (lag(tg) - lag(lL));
t.MOM  = P('au_l_pac_L1') * (lag(lL) - lag(lag(lL)));
t.YSR  = P('au_l_ygap_sr') * yh;
t.DY   = P('au_l_dy') * (dYg - lag(dYg));
dl2 = dv('AU_DLN_L2'); lo = dv('AU_L_O');
t.L23  = P('au_l_pac_L2') * dl2 + P('au_l_pac_L3') * lag(dl2);
t.PE_O = dv('pe_l_o');
t.PE_HAT = P('au_l_hat_w') * dv('pe_l_hat');
t.GN   = P('pac_l_component1_pac_growth_neutrality_correction') * (lag(lo) - lag(lag(lo)));
t.REST = (lL - lag(lL)) - (t.EC + t.MOM + t.YSR + t.DY + t.L23 + t.PE_O + t.PE_HAT + t.GN);   % should be ~0 (residual zero in simulation)
p('\nmarket-hours host terms cumulated to the hours trough Q%d (pp of 100 log L):', qh);
ft = fieldnames(t); for i = 1:numel(ft), x = cumsum(t.(ft{i})); p(' %s %+.4f |', ft{i}, 100*x(qh)); end
p(' total %+.4f\n', 100*lL(qh));
p('params: au_ecm_pac_l %.4f, L1 %.4f, ygap_sr %.4f, dy %.4f, alpha_h_y %.4f, rho_h %.4f, alpha_lfp_u %.4f, rho_lfp %.4f\n', P('au_ecm_pac_l'), P('au_l_pac_L1'), ...
  P('au_l_ygap_sr'), P('au_l_dy'), P('au_alpha_h_y'), P('au_rho_h'), P('au_alpha_lfp_u'), P('au_rho_lfp'));
p('SP_DY1 U: DONE\n');
end
