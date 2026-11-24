% rest_exp_probe -- the no-shock path's rest point (2026-11-21, item 2): on the R0 no-shock path the market price law carries a STANDING level term,
% au_pq_rer*AU_RER_PQ_EQ(-1) = -0.000117 a quarter at Q400 (AU_RER_PQ_EQ rests at -0.090 with AU_S_GAP at 0.035). Is that term the source of the
% standing unemployment gap (+0.024) and of every price growing 0.007 point a year under the target? EXPERIMENT, no model change: the exogenous
% reference AU_S_BAR_REF (read by AU_RER_PQ_EQ only) is raised by RX_SHIFT (default: 100 x minus the live path's AU_RER_PQ_EQ less AU_S_GAP/100 at
% Q400) in every projection quarter, so the term rests at au_pq_rer*AU_S_GAP/100. Arms: live; shifted. A read. CWD = auspac/model. ENV: RX_OUT, RX_SHIFT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'rest_exp_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 400; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
assert(any(strcmp(exonB, 'AU_S_BAR_REF')), 'rest_exp_probe: AU_S_BAR_REF is not exogenous');
fid = fopen(getenv('RX_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'REST EXPERIMENT PROBE | R0 no-shock path | T=%d | launch %s | stamp %s\n', T, char(lastB), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
vars = {'AU_RER_PQ_EQ','AU_S_GAP','AU_RW_L','AU_PI_GAP_TAR','AU_PIW_GAP','AU_U_GAP','AU_I_GAP','AU_YHAT_NM','AU_YHAT_NM_DEM','AU_Y_GAP','AU_L_HAT','AU_PQ_NM_CYC','AU_W_H_GAP','AU_NFA_GDP','AU_TAU_G_GAP','AU_W_G_GAP'};
grid = [1 20 40 100 200 300 400]; shift = 0; XL = [];
for a = 1:2
    innov = innov0B; if a == 2, innov{'AU_S_BAR_REF'} = innov{'AU_S_BAR_REF'} + shift; end
    sim = auspac_simul_bw(initB, T, innov);
    X = zeros(T, numel(vars)); for k = 1:numel(vars), X(:, k) = sim{vars{k}}(rs).data; end
    if a == 1
        shift = -100*(X(T,1) - X(T,2)/100); if ~isempty(getenv('RX_SHIFT')), shift = str2double(getenv('RX_SHIFT')); end
        XL = X; fprintf(fid, '\n== ARM 1 | live\n');
    else
        fprintf(fid, '\n== ARM 2 | AU_S_BAR_REF raised by %.4f in every projection quarter (the price law''s exchange-rate term rests at au_pq_rer x AU_S_GAP/100)\n', shift);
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
fprintf(fid, 'REST EXPERIMENT PROBE: DONE\n'); disp('REST EXPERIMENT PROBE: DONE');
