% rest_exp2_probe -- the no-shock path's rest point (2026-11-21, item 2), second experiment. The market output-gap state's law,
%   AU_YHAT_NM = au_rho_ynm*AU_YHAT_NM(-1) + AU_EPS_Q + AU_YHAT_DOM - au_ldsh_ibm*diff(log(AU_IB_M)),
% nets mining investment out of the demand measure by its RAW growth, while every term of AU_YHAT_DOM is growth LESS trend (AU_G_QNM/100). On the
% balanced path that leaves -au_ldsh_ibm*g = -0.000156 a quarter standing in the state every expectation reads (it rests at -0.00022, not 0).
% EXPERIMENT, no model change: the exogenous res_AU_EPS_Q (read by this law only) is raised by au_ldsh_ibm*AU_G_QNM/100 in every projection
% quarter, which is the law with the trend netted. Arms: live; shifted. A read. CWD = auspac/model. ENV: RX_OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'rest_exp2_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 400; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
assert(any(strcmp(exonB, 'res_AU_EPS_Q')), 'rest_exp2_probe: res_AU_EPS_Q is not exogenous');
fid = fopen(getenv('RX_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'REST EXPERIMENT 2 PROBE | R0 no-shock path | T=%d | launch %s | stamp %s\n', T, char(lastB), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
vars = {'AU_RER_PQ_EQ','AU_S_GAP','AU_RW_L','AU_PI_GAP_TAR','AU_PIW_GAP','AU_U_GAP','AU_I_GAP','AU_YHAT_NM','AU_YHAT_NM_DEM','AU_Y_GAP','AU_L_HAT','AU_PQ_NM_CYC','AU_W_H_GAP','AU_NFA_GDP','AU_TAU_G_GAP','AU_W_G_GAP'};
grid = [1 20 40 100 200 300 400]; shift = 0; XL = [];
for a = 1:2
    innov = innov0B; if a == 2, innov{'res_AU_EPS_Q'} = innov{'res_AU_EPS_Q'} + shift; end
    sim = auspac_simul_bw(initB, T, innov);
    X = zeros(T, numel(vars)); for k = 1:numel(vars), X(:, k) = sim{vars{k}}(rs).data; end
    if a == 1
        shift = M_.params(strcmp(M_.param_names, 'au_ldsh_ibm'))*innov0B{'AU_G_QNM'}.data(T)/100;
        XL = X; fprintf(fid, '\n== ARM 1 | live\n');
    else
        fprintf(fid, '\n== ARM 2 | res_AU_EPS_Q raised by %.8f in every projection quarter (the mining-investment term of AU_YHAT_NM net of trend growth)\n', shift);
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
fprintf(fid, 'REST EXPERIMENT 2 PROBE: DONE\n'); disp('REST EXPERIMENT 2 PROBE: DONE');
