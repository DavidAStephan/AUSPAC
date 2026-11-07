function m9_t0(tree, out, mode)
% m9_t0 -- row M9(a) Tier 0 (PREREG_ISB Addendum J, the J2 miss): R0 paths on a tree (the record, or the Tier D workspace carrying m9_dev_patch.py),
% no-shock + four arms at T = 200, dumped to CSV. It measures what the J2 mechanism assumed: does AU_PCM_F_L carry a permanent commodity shift?
% A name the tree's model lacks is written NaN. CWD is set to <tree>/auspac/model.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); cd(fullfile(tree, 'auspac', 'model'));
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
if nargin > 2 && strcmp(mode, 'launch')   % m9_all2_dev_patch.py: the two constants at their launch values, so the converted levels do not jump
    set_param_value('au_m9_pcmf0', initB.AU_PCM_F_L.data(end)); set_param_value('au_m9_xusd0', innov0B.data(1, strcmp(exonB, 'AU_XUSD_W')));
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    fprintf('m9_t0 launch constants: pcmf0 %.6f xusd0 %.6f\n', get_param_by_name('au_m9_pcmf0'), get_param_by_name('au_m9_xusd0'));
end
V = {'AU_PCM_F_L','AU_DPCOM','AU_PCOM_L','AU_PCOM_BAR','AU_XUSD_W','AU_S_GAP','AU_S_BAR','AU_PQ_NM_CYC','AU_E_L','AU_PI_Q_M','AU_P_QM_L','AU_P_QNM_L', ...
     'AU_PTREND_L','AU_VN_M','AU_YER','AU_HH_COR','AU_PI_AU','AU_PIBAR_US'};
% eps_tot_perm and eps_s at the class table's impulses (class_table_report.txt ARM lines); a one-quarter +1 pp (annualised 0.25 %/q) US inflation impulse
A = {'base', {}, 0; 'eps_tot_perm', {'res_AU_PCOM_BAR'}, 0.1; 'eps_s', {'res_AU_S_GAP','res_bs_s_gap'}, -9.9051044; 'eps_pibar_us', {'res_AU_PIBAR_US'}, 0.25};
fid = fopen(out, 'w'); fprintf(fid, 'arm,q,%s\n', strjoin(V, ','));
for a = 1:size(A,1)
    X = innov0B.data;
    for e = A{a,2}, j = find(strcmp(exonB, e{1}), 1); assert(~isempty(j), 'm9_t0: %s is not exogenous', e{1}); X(1,j) = X(1,j) + A{a,3}; end
    s = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
    D = nan(T, numel(V));
    for i = 1:numel(V), if any(strcmp(M_.endo_names, V{i})), D(:,i) = s{V{i}}(rs).data; end, end
    for t = 1:T, fprintf(fid, '%s,%d,%s\n', A{a,1}, t, strjoin(arrayfun(@(v) sprintf('%.15g', v), D(t,:), 'UniformOutput', false), ',')); end
end
fclose(fid); fprintf('M9 T0 DUMP: DONE %s\n', out);
end
