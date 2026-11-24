% defl_gaps_probe -- the deflator audit (2026-11-21): every price grows 2.493 % a year at Q300-Q400 of the R0 no-shock path, not the 2.500 target.
% Where is the standing disequilibrium? Every gap-type endogenous object at Q200, Q300 and Q400 and its mean over Q300-Q400. A read. ENV: DG_OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'defl_gaps_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 400; [initB, innov0B, ~, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
sim = auspac_simul_bw(initB, T, innov0B);
en = M_.endo_names(1:M_.orig_endo_nbr); vn = en(~cellfun(@isempty, regexp(en, '(_GAP|_HAT|_DEV|_CYC|GAP_|YHAT)', 'once')));
fid = fopen(getenv('DG_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'DEFLATOR GAPS PROBE | R0 no-shock path | T=%d | stamp %s\n%-26s %12s %12s %12s %14s %14s\n', T, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), 'object', 'Q200', 'Q300', 'Q400', 'mean Q3-400', 'd/q Q3-400');
for k = 1:numel(vn), x = sim{vn{k}}(rs).data; fprintf(fid, '%-26s %+12.5f %+12.5f %+12.5f %+14.6f %+14.7f\n', vn{k}, x(200), x(300), x(400), mean(x(301:400)), (x(400) - x(300))/100); end
gy = 100*(log(sim{'AU_YER'}(rs(400)).data) - log(sim{'AU_YER'}(rs(300)).data))/100;
fprintf(fid, 'GDP volume growth Q300-Q400, per cent a quarter: %.5f | au_g_y %.5f\n', gy, M_.params(strcmp(M_.param_names, 'au_g_y')));
fprintf(fid, 'DEFLATOR GAPS PROBE: DONE\n'); disp('DEFLATOR GAPS PROBE: DONE');
