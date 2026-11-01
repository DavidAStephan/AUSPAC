% u_track_t0 -- Tier 0 (R0, no model change): does unemployment track the output gap on the residual arms, and what parts them?
% cf0 each arm as it stands; cfW strips the real-wage leg of the live hat law, au_nlive*au_n_mkt_w*au_n_rw*AU_RW_L(-1), through res_b_lhat, fixed-point iterated on its own path, around the same no-shock path.
% Control C0: the strip with no shock changes nothing. CWD = auspac/model, called by name. Writes u_track_t0.csv beside this file.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'u_track_t0: CWD must be auspac/model');
here = '/Users/davidstephan/Documents/AUSPAC/research/blocks/labour/unemployment_tracking_2026-11-01';
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
par = @(n) M_.params(strcmp(M_.param_names, n));
cW = par('au_nlive')*par('au_n_mkt_w')*par('au_n_rw');
fprintf('UTRACK PARAMS leg %.6f rho %.4f long run %.4f\n', cW, par('au_l_hat_rho'), cW/(1-par('au_l_hat_rho')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = auspac_simul_bw(initB, T, innov0B);
g = @(s,n) s{n}(rs).data;
jL = find(strcmp(exonB,'res_b_lhat'),1); assert(~isempty(jL));
A = {'eps_c',{'res_AU_HH_COR'},0.018926841; 'eps_g',{'res_AU_G'},0.043789283; 'eps_i',{'res_AU_I_GAP','res_bs_i_gap'},0.25; 'eps_s',{'res_AU_S_GAP','res_bs_s_gap'},-9.9057861; ...
     'eps_tot',{'res_AU_PCOM_BAR'},0.1; 'eps_pibar',{'res_AU_PIBAR'},0.25; 'eps_pQ',{'res_AU_PQ_NM'},0.01; 'base',{},0};
V = {'AU_YER','AU_Y_GAP','AU_U_GAP','AU_RW_L','AU_W','AU_PQ_NM','AU_PROD_LAB','AU_L_HAT','AU_L_TARGET','AU_L_MKT','AU_N','AU_N_MKT','AU_N_M','AU_N_NMK','AU_N_AG','AU_H_GAP','AU_LFP_GAP','AU_UBAR_EFF','AU_NSTAR_L','AU_PIBAR','AU_PI_AU','AU_HH_COR','AU_IB_NM','AU_Q_NM','AU_I_GAP'};
fid = fopen(fullfile(here,'u_track_t0.csv'),'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'arm,case,q,%s\n', strjoin(V,','));
for a = 1:size(A,1)
    X0 = innov0B.data;
    for e = A{a,2}, j = find(strcmp(exonB,e{1}),1); assert(~isempty(j),'u_track_t0: %s is not exogenous',e{1}); X0(1,j) = X0(1,j) + A{a,3}; end
    s0 = auspac_simul_bw(initB, T, dseries(X0, lastB+1, exonB));
    XW = X0; add = zeros(T,1);
    for it = 1:8
        s = auspac_simul_bw(initB, T, dseries(XW, lastB+1, exonB));
        d = g(s,'AU_RW_L') - g(sim0,'AU_RW_L'); new = -cW*[0; d(1:T-1)];
        chg = max(abs(new-add)); add = new; XW = X0; XW(1:T,jL) = XW(1:T,jL) + add;
        if chg < 1e-9, break; end
    end
    fprintf('UTRACK %s strip passes %d change %.3e\n', A{a,1}, it, chg);
    sW = auspac_simul_bw(initB, T, dseries(XW, lastB+1, exonB));
    if strcmp(A{a,1},'base'), fprintf('UTRACK C0 no-shock strip max|dU| %.3e\n', max(abs(g(sW,'AU_U_GAP')-g(sim0,'AU_U_GAP')))); end
    C = {'cf0',s0; 'cfW',sW};
    for k = 1:2
        D = zeros(T, numel(V));
        for i = 1:numel(V), D(:,i) = g(C{k,2}, V{i}); end
        for t = 1:T, fprintf(fid,'%s,%s,%d,%s\n', A{a,1}, C{k,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
    end
end
fprintf(fid,'# UTRACK: DONE\n');
