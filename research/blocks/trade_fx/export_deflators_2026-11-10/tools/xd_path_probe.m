% xd_path_probe -- programme XD (DESIGN.md §4): R0 paths of three permanent arms, shocked minus no-shock, written to $XDP_OUT (csv; one block of
% columns per arm): the commodity trend (+log(1.10) on res_AU_PCOM_BAR, the class table's eps_tot_perm), a +10 % world farm price (AU_P_FARM_USD_L
% +10 log points, a new exogenous held at launch) and a +10 % bulk-commodity wedge (AU_PBULK_W +log(1.10)). Prices and nominal flows in 100 log.
% CWD = <root>/auspac/model, called by name. Diagnostic only. XDP_T sets the horizon (default 200). The record (no XD) runs the first arm only.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'xd_path_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; if ~isempty(getenv('XDP_T')), T = str2double(getenv('XDP_T')); end; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
sim0 = auspac_simul_bw(initB, T, innov0B);
arms = {'tot', 'res_AU_PCOM_BAR', log(1.10), 1; 'farm', 'AU_P_FARM_USD_L', 10, 0; 'bulk', 'AU_PBULK_W', log(1.10), 0};
V  = {'AU_U_GAP','AU_I_GAP','AU_PI_C','AU_S_GAP','AU_S_BAR','AU_P_X_L','AU_P_XRES_L','AU_P_XAG_L','AU_P_XNR_L'};
LV = {'AU_EN_X','AU_EN_X_RES','AU_EN_X_AG','AU_EN_X_NR','AU_EN_M','AU_YEN','AU_PGDP','AU_VN_NM','AU_VN_M','AU_GVAN','AU_YER','AU_HH_COR','AU_X','AU_PQ_NM','AU_PQ'};
V = V(ismember(V, sim0.name)); LV = LV(ismember(LV, sim0.name));
out = (1:T)'; hdr = {'h'};
for a = 1:size(arms, 1)
    j = find(strcmp(exonB, arms{a, 2}), 1);
    if isempty(j), fprintf('xd_path_probe: arm %s skipped (%s is not exogenous here)\n', arms{a, 1}, arms{a, 2}); continue; end
    X = innov0B.data;
    if arms{a, 4} == 1, X(1, j) = X(1, j) + arms{a, 3}; else, X(:, j) = X(:, j) + arms{a, 3}; end   % a res_ impulse once; a held level for ever
    sim1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
    for k = 1:numel(V), out = [out, sim1{V{k}}(rs).data - sim0{V{k}}(rs).data]; hdr{end+1} = [arms{a, 1} ':' V{k}]; end %#ok<AGROW>
    for k = 1:numel(LV), out = [out, 100*(log(sim1{LV{k}}(rs).data) - log(sim0{LV{k}}(rs).data))]; hdr{end+1} = [arms{a, 1} ':L_' LV{k}]; end %#ok<AGROW>
end
f = fopen(getenv('XDP_OUT'),'w'); fprintf(f,'%s\n', strjoin(hdr, ',')); fclose(f);
writematrix(out, getenv('XDP_OUT'), 'WriteMode','append');
fprintf('XD PATH PROBE: DONE -> %s\n', getenv('XDP_OUT'));
