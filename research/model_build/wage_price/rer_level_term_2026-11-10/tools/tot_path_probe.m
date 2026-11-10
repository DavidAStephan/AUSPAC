% tot_path_probe -- R0 paths of the permanent commodity-trend arm (+log(1.10) on res_AU_PCOM_BAR, the class table's eps_tot_perm), shocked minus
% no-shock, written to $TOTP_OUT (csv). CWD = <root>/auspac/model, called by name. Diagnostic only (row RE, 2026-11-10).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'tot_path_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; if ~isempty(getenv('TOTP_T')), T = str2double(getenv('TOTP_T')); end; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
sim0 = auspac_simul_bw(initB, T, innov0B);
X = innov0B.data; j = find(strcmp(exonB,'res_AU_PCOM_BAR'),1); X(1,j) = X(1,j) + log(1.10);
sim1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
V = {'AU_PI_C','AU_PI_M','AU_PI_GAP_TAR','AU_PIW_GAP','AU_U_GAP','AU_I_GAP','AU_RW_L','AU_S_GAP','AU_S_BAR','AU_RER_PQ_GAP','AU_YHAT_NM_DEM','AU_Y_GAP'};
LV = {'AU_PQ_NM','AU_PQ','AU_YER','AU_HH_COR','AU_W'};
V = V(ismember(V, sim0.name)); LV = LV(ismember(LV, sim0.name));
H = (1:T)'; out = H; hdr = {'h'};
for k = 1:numel(V), out = [out, sim1{V{k}}(rs).data - sim0{V{k}}(rs).data]; hdr{end+1} = V{k}; end %#ok<AGROW>
for k = 1:numel(LV), out = [out, 100*(log(sim1{LV{k}}(rs).data) - log(sim0{LV{k}}(rs).data))]; hdr{end+1} = ['L_' LV{k}]; end %#ok<AGROW>
f = fopen(getenv('TOTP_OUT'),'w'); fprintf(f,'%s\n', strjoin(hdr, ',')); fclose(f);
writematrix(out, getenv('TOTP_OUT'), 'WriteMode','append');
fprintf('TOT PATH PROBE: DONE -> %s\n', getenv('TOTP_OUT'));
