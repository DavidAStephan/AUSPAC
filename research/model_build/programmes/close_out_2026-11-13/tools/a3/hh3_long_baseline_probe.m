% hh3_long_baseline_probe -- full battery HHF1 (2026-11-21): the hybrid monetary exhibit aborted inside auspac_baseline(800), in ROW HH3's
% second pass (the no-shock path with the row's two switches off and every other reference filled). This probe asks, in R0 only:
%   (1) at which horizons auspac_baseline returns (LB_TS, default 400,500,600,700,800), and what the wrapper printed;
%   (2) on the longest horizon that returns, whether the on-model no-shock path is settling or drifting (stationary objects at a quarter grid).
% A read. CWD = auspac/model. ENV: LB_OUT (output file), LB_TS.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'hh3_long_baseline_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
Ts = [400 500 600 700 800]; if ~isempty(getenv('LB_TS')), Ts = str2double(strsplit(getenv('LB_TS'), ',')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
fid = fopen(getenv('LB_OUT'), 'w'); best = [];
for T = Ts
    t0 = tic;
    try
        [initB, innov0B, ~, lastB] = auspac_baseline(T);
        fprintf(fid, 'BASELINE T=%d: RETURNS (%.0f s)\n', T, toc(t0)); best = struct('T', T, 'init', initB, 'innov', innov0B, 'last', lastB);
    catch err
        m = regexprep(err.message, '\s+', ' ');
        fprintf(fid, 'BASELINE T=%d: THROWS (%.0f s) -- %s\n', T, toc(t0), m(1:min(end, 900)));
    end
end
if ~isempty(best)
    T = best.T; s0 = auspac_simul_bw(best.init, T, best.innov); rs = (best.last+1):(best.last+T);
    Q = [1 40 100 200 300 400 500 600 700 800]; Q = Q(Q <= T);
    fprintf(fid, '\nON-MODEL NO-SHOCK PATH, T=%d, at Q%s\n', T, sprintf(' %d', Q));
    vs = {'AU_Y_GAP','AU_U_GAP','AU_I_GAP','AU_S_GAP','AU_PI_AU','AU_NFA_GDP','AU_WEALTH_GAP','AU_YH_RATIO','AU_HH_NLA','AU_HH_IFA','AU_HH_HA','AU_HH_RL','AU_HH_RD'};
    for k = 1:numel(vs)
        if ~any(strcmp(s0.name, vs{k})), fprintf(fid, '%-14s ABSENT\n', vs{k}); continue, end
        a = s0{vs{k}}(rs).data; fprintf(fid, '%-14s%s\n', vs{k}, sprintf(' %+.6g', a(Q)));
    end
    lv = {'AU_KB_NM','AU_KH','AU_YER','AU_HH_COR'};   % levels: the quarterly log growth at the same grid (a balanced path has one number)
    for k = 1:numel(lv)
        a = s0{lv{k}}(rs).data; g = [NaN; diff(log(a))]; fprintf(fid, 'dlog %-9s%s\n', lv{k}, sprintf(' %+.6g', g(max(Q, 2))));
    end
end
fclose(fid); fprintf('HH3 LONG BASELINE PROBE: DONE\n');
