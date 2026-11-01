% ioa_pibar_t0 -- Tier 0 on the trend-inflation arm (R0, no model change): does the direct AU_PIBAR leg of import-price inflation carry the import fall and the GDP gain?
% cf0 the arm as it stands; cfA strips (1-rho-alpha)*dPIBAR from AU_PI_M_NE through res_AU_PI_M_NE; cfB strips the relative-price leg from AU_M_O through res_AU_M_O.
% Both strips are fixed-point iterated on their own path. CWD = auspac/model, called by name. Writes ioa_pibar_t0.csv beside this file.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ioa_pibar_t0: CWD must be auspac/model');
here = '/Users/davidstephan/Documents/AUSPAC/research/blocks/industry/io_closure_scope_2026-11-01';
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
par = @(n) M_.params(strcmp(M_.param_names, n));
rho = par('au_pmne_rho'); alpha = par('au_pmne_alpha'); gn = par('au_gamma_m_ne_w'); wedge = 1 - rho - alpha;
fprintf('IOA T0 PARAMS rho %.5f alpha %.5f wedge %.5f ecm %.5f sr %.5f gamma %.5f lambda_pibar %.5f omega_pibar %.5f\n', rho, alpha, wedge, par('au_pmne_ecm'), par('au_pmne_sr'), gn, par('au_lambda_pibar'), par('au_omega_pibar'));
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = auspac_simul_bw(initB, T, innov0B);
jP = find(strcmp(exonB,'res_AU_PIBAR'),1); jA = find(strcmp(exonB,'res_AU_PI_M_NE'),1); jB = find(strcmp(exonB,'res_AU_M_O'),1);
g = @(s,n) s{n}(rs).data;
X0 = innov0B.data; X0(1,jP) = X0(1,jP) + 0.25;
s0 = auspac_simul_bw(initB, T, dseries(X0, lastB+1, exonB));
XA = X0; add = zeros(T,1);
for it = 1:4
    s = auspac_simul_bw(initB, T, dseries(XA, lastB+1, exonB)); new = -wedge*(g(s,'AU_PIBAR') - g(sim0,'AU_PIBAR'));
    fprintf('IOA T0 cfA pass %d change %.3e\n', it, max(abs(new-add))); add = new; XA = X0; XA(1:T,jA) = XA(1:T,jA) + add;
end
sA = auspac_simul_bw(initB, T, dseries(XA, lastB+1, exonB));
XB = X0; add = zeros(T,1);
for it = 1:4
    s = auspac_simul_bw(initB, T, dseries(XB, lastB+1, exonB)); new = -gn*(g(s,'AU_RPM_NE_GAP') - g(sim0,'AU_RPM_NE_GAP'));
    fprintf('IOA T0 cfB pass %d change %.3e\n', it, max(abs(new-add))); add = new; XB = X0; XB(1:T,jB) = XB(1:T,jB) + add;
end
sB = auspac_simul_bw(initB, T, dseries(XB, lastB+1, exonB));
V = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_M','AU_X_NR','AU_Q_NM','AU_RPM_NE_GAP','AU_P_M_NE_L','AU_P_STAR_L','AU_P_QNM_L','AU_P_C_L','AU_P_IB_L','AU_P_X_L','AU_E_L','AU_PI_AU','AU_I_GAP','AU_U_GAP','AU_PIBAR'};
C = {'base',sim0; 'cf0',s0; 'cfA',sA; 'cfB',sB};
fid = fopen(fullfile(here,'ioa_pibar_t0.csv'),'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'case,q,%s\n', strjoin(V,','));
for a = 1:size(C,1)
    D = zeros(T, numel(V));
    for i = 1:numel(V), D(:,i) = g(C{a,2}, V{i}); end
    for t = 1:T, fprintf(fid,'%s,%d,%s\n', C{a,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
end
fprintf(fid,'# IOA PIBAR T0: DONE\n');
