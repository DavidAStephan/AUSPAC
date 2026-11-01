% ioa_import_legs -- why market VA leaves its input-output content on the exchange-rate, trend-inflation and terms-of-trade arms (R0).
% Dumps the import target's legs and the price levels behind them, same arms and same baseline as auspac/probes/io_account_probe.m. No model change.
% CWD = auspac/model, called by name. Writes ioa_import_legs.csv beside this file.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ioa_import_legs: CWD must be auspac/model');
here = '/Users/davidstephan/Documents/AUSPAC/research/blocks/industry/io_closure_scope_2026-11-01';
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = auspac_simul_bw(initB, T, innov0B);
V = {'AU_M','AU_M_O','AU_IAD_L','AU_RPM_NE_GAP','AU_RPM_E_GAP','AU_YHAT_NM_DEM','AU_S_GAP','AU_E_L','AU_P_QNM_L','AU_P_M_NE_L','AU_P_M_E_L','AU_P_STAR_L','AU_PIBAR','AU_I_GAP','AU_PI_AU','AU_YER','AU_X_NR'};
A = {'base',{},0; 'eps_c',{'res_AU_HH_COR'},0.018927839; 'eps_s',{'res_AU_S_GAP','res_bs_s_gap'},-9.9057861; 'eps_pibar',{'res_AU_PIBAR'},0.25; 'eps_tot',{'res_AU_PCOM_BAR'},0.1};
fid = fopen(fullfile(here,'ioa_import_legs.csv'),'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'arm,q,%s\n', strjoin(V,','));
for a = 1:size(A,1)
    X = innov0B.data;
    for e = A{a,2}, j = find(strcmp(exonB,e{1}),1); assert(~isempty(j),'ioa_import_legs: %s is not exogenous',e{1}); X(1,j) = X(1,j) + A{a,3}; end
    if a == 1, s = sim0; else, s = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); end
    D = zeros(T, numel(V));
    for i = 1:numel(V), D(:,i) = s{V{i}}(rs).data; end
    for t = 1:T, fprintf(fid,'%s,%d,%s\n', A{a,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
end
fprintf(fid,'# IOA IMPORT LEGS: DONE\n');
