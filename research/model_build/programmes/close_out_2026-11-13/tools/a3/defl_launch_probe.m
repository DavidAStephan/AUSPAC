% defl_launch_probe -- the deflator audit (2026-11-21), the launch leg: what the R0 no-shock path does with each price law's residual (carried,
% decayed or dropped) and each inflation rate over the first forty quarters beside its last eight quarters of history. A read. CWD = auspac/model. ENV: DL_OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'defl_launch_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 40; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T); hs = (lastB-7):lastB;
sim = auspac_simul_bw(initB, T, innov0B);
fid = fopen(getenv('DL_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'DEFLATOR LAUNCH PROBE | R0 no-shock path | launch %s | stamp %s\n', char(lastB), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
rn = exonB(~cellfun(@isempty, regexp(exonB, '^res_AU_PI_(AU_CORE|AU_EN|AU_FOOD|AU_RENT|C|G|IB|IH|M_E|M_NE|XAG|XNR|XRES|W_NMK|W_M|Q_DW|Q_M)$', 'once')));
fprintf(fid, '\n(1) the residual: its last eight quarters of history (mean) and the projection\n%-22s %12s | %10s %10s %10s %10s %10s\n', 'residual', 'hist last 8', 'Q1', 'Q2', 'Q8', 'Q20', 'Q40');
for k = 1:numel(rn)
    h = NaN; if any(strcmp(initB.name, rn{k})), h = mean(initB{rn{k}}(hs).data, 'omitnan'); end
    q = innov0B{rn{k}}.data; fprintf(fid, '%-22s %+12.5f | %+10.5f %+10.5f %+10.5f %+10.5f %+10.5f\n', rn{k}, h, q([1 2 8 20 40]));
end
vn = sim.name(~cellfun(@isempty, regexp(sim.name, '^AU_PI_(AU|AU_CORE|AU_EN|AU_FOOD|AU_RENT|C|G|IB|IH|M|M_E|M_NE|XAG|XNR|XRES|W_M|W_NMK|Q_DW|Q_M)$', 'once')));
fprintf(fid, '\n(2) the inflation rate, per cent a quarter: its last eight quarters of history (mean) and the projection\n%-22s %12s | %10s %10s %10s %10s %10s %10s\n', 'rate', 'hist last 8', 'Q1', 'Q2', 'Q4', 'Q8', 'Q20', 'Q40');
for k = 1:numel(vn)
    x = sim{vn{k}}; fprintf(fid, '%-22s %+12.5f | %+10.5f %+10.5f %+10.5f %+10.5f %+10.5f %+10.5f\n', vn{k}, mean(x(hs).data, 'omitnan'), x(rs([1 2 4 8 20 40])).data);
end
fprintf(fid, 'DEFLATOR LAUNCH PROBE: DONE\n'); disp('DEFLATOR LAUNCH PROBE: DONE');
