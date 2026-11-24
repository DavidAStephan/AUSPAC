% rest_expg_probe -- the no-shock path's rest point (2026-11-21, item 2), the general experiment: one exogenous object (RX_VAR) is raised by RX_ADD
% in every projection quarter of the R0 no-shock path (RX_ADD = 'zero' sets it to zero), beside the live path. No model change. A read.
% CWD = auspac/model. ENV: RX_OUT, RX_VAR, RX_ADD.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'rest_expg_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 400; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
xv = getenv('RX_VAR'); assert(any(strcmp(exonB, xv)), 'rest_expg_probe: %s is not exogenous', xv); x0 = innov0B{xv}.data(1:T);
fid = fopen(getenv('RX_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'REST EXPERIMENT PROBE (general) | R0 no-shock path | T=%d | launch %s | stamp %s\n', T, char(lastB), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
vars = {'AU_RER_PQ_EQ','AU_S_GAP','AU_RW_L','AU_PI_GAP_TAR','AU_PIW_GAP','AU_U_GAP','AU_I_GAP','AU_YHAT_NM','AU_YHAT_NM_DEM','AU_Y_GAP','AU_L_HAT','AU_PQ_NM_CYC','AU_W_H_GAP','AU_NFA_GDP','AU_TAU_G_GAP','AU_W_G_GAP'};
grid = [1 20 40 100 200 300 400]; XL = [];
for a = 1:2
    innov = innov0B; if a == 2, if strcmp(getenv('RX_ADD'), 'zero'), innov{xv} = innov{xv}*0; else, innov{xv} = innov{xv} + str2double(getenv('RX_ADD')); end, end
    sim = auspac_simul_bw(initB, T, innov);
    X = zeros(T, numel(vars)); for k = 1:numel(vars), X(:, k) = sim{vars{k}}(rs).data; end
    if a == 1
        XL = X; fprintf(fid, '\n== ARM 1 | live\n');
    else
        fprintf(fid, '\n== ARM 2 | %s: %s (live values Q1 %+.8f, Q%d %+.8f)\n', xv, getenv('RX_ADD'), x0(1), T, x0(T));
    end
    fprintf(fid, '%-18s', 'object'); gl = compose('Q%d', grid); fprintf(fid, ' %11s', gl{:}); fprintf(fid, ' %13s\n', 'd/q Q3-400');
    for k = 1:numel(vars), fprintf(fid, '%-18s', vars{k}); fprintf(fid, ' %+11.5f', X(grid, k)); fprintf(fid, ' %+13.7f\n', (X(T,k) - X(300,k))/100); end
    pq = sim{'AU_PQ_NM'}(rs).data; w = sim{'AU_W'}(rs).data; yer = sim{'AU_YER'}(rs).data;
    fprintf(fid, 'growth, per cent a year, Q300 to Q400: market VA price %+.4f | wages %+.4f | GDP volume %+.4f\n', 4*(log(pq(400)) - log(pq(300))), 4*(log(w(400)) - log(w(300))), 4*(log(yer(400)) - log(yer(300))));
    if a == 2
        fprintf(fid, 'difference from the live arm at Q400:'); for k = 1:numel(vars), fprintf(fid, ' %s %+.5f;', vars{k}, X(T,k) - XL(T,k)); end; fprintf(fid, '\n');
        fprintf(fid, 'difference in levels at Q400, per cent: market VA price %+.3f | GDP volume %+.3f\n', 100*(log(pq(400)) - log(pqL(400))), 100*(log(yer(400)) - log(yerL(400))));
    else, pqL = pq; yerL = yer; %#ok<NASGU>
    end
end
fprintf(fid, 'REST EXPERIMENT PROBE (general): DONE\n'); disp('REST EXPERIMENT PROBE (general): DONE');
