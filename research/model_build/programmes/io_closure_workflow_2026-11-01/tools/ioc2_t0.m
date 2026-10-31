function ioc2_t0(R, out)
% ioc2_t0 -- row IOC2 TIER 0 in a clone (R397): nominal market VA as the residual with the discrepancy SHARE exogenous. Pass 1 (switch off) gives the no-shock share path; pass 2
% (switch on, that path) must reproduce the no-shock path; then every arm off against on. No live model change. Token 'IOC2 T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(R,'model')); addpath(R); addpath(fullfile(R,'parity')); addpath(fullfile(R,'probes'));
fid = fopen(out,'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid,varargin{:});
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
ion = find(strcmp(cellstr(M_.param_names),'au_ioc2_on'),1); js = find(strcmp(exonB,'AU_SDN_S'),1); assert(~isempty(js) && ~isempty(ion));
M_.params(ion) = 0; s0 = auspac_simul_bw(initB, T, innov0B);
sh = s0{'AU_SD_N'}(rs).data ./ s0{'AU_YEN'}(rs).data; X1 = innov0B.data; X1(1:T,js) = sh;
M_.params(ion) = 1; s1 = auspac_simul_bw(initB, T, dseries(X1, lastB+1, exonB));
mx = 0; wv = ''; for i = 1:numel(s0.name), v = s0.name{i}; try d = max(abs(s0{v}(rs).data - s1{v}(rs).data)./max(1e-6,abs(s0{v}(rs).data))); if d > mx, mx = d; wv = v; end, catch, end, end
p('no-shock: share path Q1 Q20 Q40 Q80 Q200: %s\n', sprintf(' %.4f', sh([1 20 40 80 200]))); p('no-shock on vs off: worst relative gap %.3e on %s\n', mx, wv);
A = {'eps_i',{'res_AU_I_GAP','res_bs_i_gap'},0.25,1; 'eps_c',{'res_AU_HH_COR'},0.018927839,1; 'eps_g',{'res_AU_G'},0.043789289,1; 'eps_s',{'res_AU_S_GAP','res_bs_s_gap'},-9.9057861,1; 'eps_pibar',{'res_AU_PIBAR'},0.25,1; 'eps_wdr',{'AU_WDR_L'},0.01,0; 'eps_tot',{'res_AU_PCOM_BAR'},0.1,1};
q = [1 4 8 12 20 40 100 200]; V = {'AU_YER','AU_HH_COR','AU_N'};
for a = 1:size(A,1)
    Xa = innov0B.data; Xb = X1;
    for e = A{a,2}, j = find(strcmp(exonB,e{1}),1); if A{a,4}, Xa(1,j) = Xa(1,j) + A{a,3}; Xb(1,j) = Xb(1,j) + A{a,3}; else, Xa(:,j) = Xa(:,j) + A{a,3}; Xb(:,j) = Xb(:,j) + A{a,3}; end, end
    M_.params(ion) = 0; a0 = auspac_simul_bw(initB, T, dseries(Xa, lastB+1, exonB));
    M_.params(ion) = 1; a1 = auspac_simul_bw(initB, T, dseries(Xb, lastB+1, exonB));
    p('\n== %s, deviation from its own no-shock, Q %s\n', A{a,1}, sprintf('%d ', q));
    for v = V, d0 = 100*(log(a0{v{1}}(rs).data) - log(s0{v{1}}(rs).data)); d1 = 100*(log(a1{v{1}}(rs).data) - log(s1{v{1}}(rs).data)); p('%-12s off %s\n%-12s on  %s\n', v{1}, sprintf(' %+8.4f', d0(q)), '', sprintf(' %+8.4f', d1(q))); end
    for v = {'AU_U_GAP','AU_PI_AU','AU_I_GAP'}, d0 = a0{v{1}}(rs).data - s0{v{1}}(rs).data; d1 = a1{v{1}}(rs).data - s1{v{1}}(rs).data; p('%-12s off %s\n%-12s on  %s\n', v{1}, sprintf(' %+8.4f', d0(q)), '', sprintf(' %+8.4f', d1(q))); end
    sd = 100*((a1{'AU_SD_N'}(rs).data./a1{'AU_YEN'}(rs).data) - sh); p('SD share on, pp: max %.2e\n', max(abs(sd)));
    mrg = 100*(a1{'AU_VN_NM'}(rs).data./(a1{'AU_Q_NM'}(rs).data.*exp((a1{'AU_P_QNM_L'}(rs).data)/100)) - s1{'AU_VN_NM'}(rs).data./(s1{'AU_Q_NM'}(rs).data.*exp((s1{'AU_P_QNM_L'}(rs).data)/100))); p('margin on market VA, %%: %s\n', sprintf(' %+8.4f', mrg(q)));
    g0 = a0{'AU_GOS_DIST'}(rs).data; g1 = a1{'AU_GOS_DIST'}(rs).data; gb0 = s0{'AU_GOS_DIST'}(rs).data; p('GOS_DIST dev %%: off %s\n              on  %s\n', sprintf(' %+8.3f', 100*(g0(q)./gb0(q)-1)), sprintf(' %+8.3f', 100*(g1(q)./s1{'AU_GOS_DIST'}(rs).data(q)-1)));
end
p('\nIOC2 T0: DONE\n');
end
