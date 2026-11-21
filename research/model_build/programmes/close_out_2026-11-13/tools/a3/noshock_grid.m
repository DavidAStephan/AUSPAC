% noshock_grid -- the R0 on-model no-shock path of the joint in the CWD's tree at a chosen quarter grid (2026-11-21, full battery HHF1's read).
% A read. CWD = auspac/model. ENV: NG_OUT, NG_T, NG_VARS "V1,V2,...", NG_Q "q1,q2,...".
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'noshock_grid: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = str2double(getenv('NG_T')); Q = str2double(strsplit(getenv('NG_Q'), ',')); vs = strsplit(getenv('NG_VARS'), ',');
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B); rs = (lastB+1):(lastB+T);
fid = fopen(getenv('NG_OUT'), 'w'); fprintf(fid, '%-22s%s\n', 'Q', sprintf(' %12d', Q));
for k = 1:numel(vs)
    n = strtrim(vs{k});
    if any(strcmp(s0.name, n)), a = s0{n}(rs).data; elseif any(strcmp(exonB, n)), a = innov0B{n}.data; a = a(1:T); n = [n ' (exo)']; else, fprintf(fid, '%-22s ABSENT\n', n); continue, end
    fprintf(fid, '%-22s%s\n', n, sprintf(' %+12.6g', a(Q)));
end
fclose(fid); fprintf('NOSHOCK GRID: DONE\n');
