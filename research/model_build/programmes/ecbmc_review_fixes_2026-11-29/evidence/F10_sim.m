% F10_sim -- review 2026-11-29 F10: R0, on the joint in THIS tree (CWD = auspac/model of the Tier D workspace). Tier D differences the no-shock
% path out, so the LEVEL items are read here: (2) the resting value of AU_DLN_KM and the drift of AU_QNM_CYC, (3) the resting value of AU_YHAT_NM,
% on the NO-SHOCK path at T = 400; (6) the loading of non-property income on a PAYG tax-gap shock; (5) AU_ABS against AU_YER - AU_X + AU_M on a
% dwelling-gap shock. Diagnostic, not scoreable. Token 'F10 SIM: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'F10_sim: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 400; tag = getenv('F10_TAG');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T);
pv = @(n) M_.params(strcmp(M_.param_names, n));
s0 = auspac_simul_bw(init, T, innov0, [2 9 0]);
x = @(s, n) s.(n)([rs(1)-1, rs]).data;           % index 1 = the launch quarter, k+1 = Qk
Q = [1 20 40 100 200 300 400];
hq = compose('Q%d', Q);
fprintf('F10 SIM | joint %s | T=%d | au_g_km %.10f au_g_y %.10f | NO-SHOCK path\n', tag, T, pv('au_g_km'), pv('au_g_y'));
fprintf('F10 SIM %-6s %-34s', tag, 'no-shock'); fprintf(' %12s', hq{:}); fprintf('\n');
row = @(nm, v) fprintf(['F10 SIM %-6s %-34s' repmat(' %+12.3e', 1, numel(Q)) '\n'], tag, nm, v(Q+1));
dl = @(v) [NaN; diff(v)];
row('dlog(AU_IB_M) - au_g_y/100',   dl(log(x(s0, 'AU_IB_M'))) - pv('au_g_y')/100);
row('d(AU_ELS_L) - au_g_y/100',     dl(x(s0, 'AU_ELS_L')) - pv('au_g_y')/100);
row('AU_G_QNM/100 - au_g_y/100',    x(s0, 'AU_G_QNM')/100 - pv('au_g_y')/100);
row('AU_DLN_KM (item 2)',           x(s0, 'AU_DLN_KM'));
row('d(AU_QNM_CYC) a quarter',      dl(x(s0, 'AU_QNM_CYC')));
qc = x(s0, 'AU_QNM_CYC'); row('AU_QNM_CYC less its launch value', qc - qc(1));
row('AU_KM_TGAP',                   x(s0, 'AU_KM_TGAP'));
row('AU_YHAT_DOM',                  x(s0, 'AU_YHAT_DOM'));
row('AU_YHAT_NM (item 3)',          x(s0, 'AU_YHAT_NM'));
fprintf('F10 SIM %s | item 2: AU_QNM_CYC change Q200 to Q400 %+.6f (log points; x100 = %% of mining capacity) | item 3: AU_YHAT_NM at Q400 %+.3e against -au_ldsh_ibm*g/(1-rho) = %+.3e\n', ...
    tag, qc(401) - qc(201), s0.AU_YHAT_NM(rs(400)).data, -pv('au_ldsh_ibm')*pv('au_g_y')/100/(1 - pv('au_rho_ynm')));
% ---- item 6: a PAYG tax-gap shock (res_c_taupayg +0.01 at Q1)
d = @(s1, n) s1.(n)(rs).data - s0.(n)(rs).data;
X1 = innov0.data; X1(1, strcmp(exon, 'res_c_taupayg')) = X1(1, strcmp(exon, 'res_c_taupayg')) + 0.01;
s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);
dt = d(s1, 'AU_TAU_PAYG_GAP'); dy = d(s1, 'AU_HH_YNP'); dwt = d(s1, 'AU_WT_H_REAL_GAP'); dtr = d(s1, 'AU_TR_H_REAL_GAP'); dwb = d(s1, 'AU_WB_L');
shl = pv('au_w_sav_l')/(pv('au_w_sav_l') + pv('au_w_sav_t'));
fprintf('F10 SIM %s | item 6 | tax gap Q1 %+.5f Q2 %+.5f | AU_HH_YNP Q1 %+.6f Q2 %+.6f | direct loading dYNP(Q1)/dTAU(Q1) %+.6f (wage-bill move at Q1 %+.2e) | labour share %.6f x au_alpha_wth_payg %+.3f = %+.6f | TOTAL %+.6f\n', ...
    tag, dt(1), dt(2), dy(1), dy(2), dy(1)/dt(1), dwb(1), shl, pv('au_alpha_wth_payg'), shl*pv('au_alpha_wth_payg'), dy(1)/dt(1) + shl*pv('au_alpha_wth_payg'));
dc = 100*(log(s1.AU_HH_COR(rs).data) - log(s0.AU_HH_COR(rs).data));
fprintf('F10 SIM %s | item 6 | consumption %% on the tax shock: Q2 %+.5f Q4 %+.5f Q8 %+.5f Q20 %+.5f Q40 %+.5f | AU_WT_H_REAL_GAP Q2 %+.6f AU_TR_H_REAL_GAP Q2 %+.6f\n', tag, dc([2 4 8 20 40]), dwt(2), dtr(2));
% ---- item 5: a dwelling-gap shock (res_AU_DWS +0.01 at Q1)
X2 = innov0.data; X2(1, strcmp(exon, 'res_AU_DWS')) = X2(1, strcmp(exon, 'res_AU_DWS')) + 0.01;
s2 = auspac_simul_bw(init, T, dseries(X2, last+1, exon), [2 9 0]);
gap = (d(s2, 'AU_ABS') - (d(s2, 'AU_YER') - d(s2, 'AU_X') + d(s2, 'AU_M'))) ./ s0.AU_YER(rs).data; rd = d(s2, 'AU_C_RDEV') ./ s0.AU_YER(rs).data;
[~, k] = max(abs(gap(1:40)));
fprintf('F10 SIM %s | item 5 | dwelling shock: AU_C_RDEV / GDP Q1 %+.3e Q4 %+.3e | AU_ABS - (AU_YER - AU_X + AU_M), deviation / GDP: Q1 %+.3e Q4 %+.3e, largest in Q1..Q40 %+.3e @Q%d\n', ...
    tag, rd(1), rd(4), gap(1), gap(4), gap(k), k);
fprintf('F10 SIM: DONE\n');
