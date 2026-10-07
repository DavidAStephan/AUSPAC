% ig1_drift_diag -- ROW IG1 (= MI7a) DIAGNOSIS ONLY: why does the wedge / discrepancy share drift on the no-shock path?
% R0, the live joint model, the default baseline. Prints, for the last 40 q of T = 200 and for Q1..Q40, the growth of every object on the
% dwellings chain and of every expenditure component, so the drift is attributed by MEASUREMENT (feedback: predict nothing from one equation).
% Run: matlab -batch "addpath('<dynare>'); dynare_config; r=fullfile(pwd,'auspac'); addpath(r); addpath([r '/parity']); addpath([r '/probes']); cd([r '/model']); run('../../research/blocks/industry/dd_form_industry_gdpe_module_2026-09-23/ig1_drift_diag.m')"
global M_ options_ %#ok<NUSED>
T = 200;
out = fullfile(fileparts(fileparts(pwd)), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig1_drift_diag.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); s = simul_backward_model(initB, T, innov0B);
G = @(v) s{v}(rs).data;
gr = @(x, a, b) 100*(log(x(b)) - log(x(a)))/(b - a);
fprintf(fid, 'ig1_drift_diag | T=%d | growth %%/q over Q1-Q40, Q80-Q120, Q160-Q200 | share of GDP %% at Q1 / Q200\n', T);
V = {'AU_YER','AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG','AU_X','AU_M','AU_REST_DEM_proxy', ...
     'AU_Q_M','AU_Q_NM','AU_Q_NMK','AU_Q_DW','AU_Q_AG','AU_TLS','AU_Q_WEDGE'};
y = G('AU_YER');
for k = 1:numel(V)
    v = V{k};
    if strcmp(v, 'AU_REST_DEM_proxy')
        x = y - G('AU_HH_COR') - G('AU_IB') - G('AU_IH') - G('AU_G') - G('AU_IG') - G('AU_X') + G('AU_M') - G('AU_IV_L');
        v = 'REST_DEM(+res)';
    else
        x = G(v);
    end
    fprintf(fid, '%-16s %+8.4f %+8.4f %+8.4f | %8.3f %8.3f\n', v, gr(x,1,40), gr(x,80,120), gr(x,160,200), 100*x(1)/y(1), 100*x(T)/y(T));
end
fprintf(fid, '\nlevel-form drivers (%%/q or level):\n');
L = {'AU_KDW_L','AU_ELS_L','AU_YSTAR_L','AU_QN_NM_L','AU_Q_NMK_L'};
for k = 1:numel(L), x = G(L{k}); fprintf(fid, '%-16s d/q %+8.4f %+8.4f %+8.4f  (x100 log-points)\n', L{k}, 100*(x(40)-x(1))/39, 100*(x(120)-x(80))/40, 100*(x(200)-x(160))/40); end
S = {'AU_K_DW_G','AU_G_QNM','AU_YHAT_DW_GAP','AU_YHAT_NM_DEM','AU_IV_L'};
ex = @(v) any(strcmp(M_.exo_names, v));
for k = 1:numel(S)
    if ex(S{k}), x = innov0B.(S{k}).data; else, x = G(S{k}); end
    fprintf(fid, '%-16s at Q1 / Q40 / Q120 / Q200 %+10.5f %+10.5f %+10.5f %+10.5f\n', S{k}, x([1 40 120 200]));
end
fprintf(fid, 'au_g_y %.6f  au_g_ih %.6f  au_delta_h %.5f  au_kappa_qh %.3f\n', pv('au_g_y'), pv('au_g_ih'), pv('au_delta_h'), pv('au_kappa_qh'));
fprintf(fid, 'DONE\n'); fprintf('ig1_drift_diag -> %s\n', out);
function v = pv(n)
global M_
v = M_.params(strcmp(M_.param_names, n));
end
