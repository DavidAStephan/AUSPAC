% rest_dump_probe -- the no-shock path's rest point (2026-11-21; register 1.-1200's open thread, the principal: "do 3, then 2"): dump the R0
% no-shock path (every endogenous and exogenous object, the last RD_H history quarters and T projection quarters) and every parameter, for
% tools/a3/eq_terms.py, which evaluates an equation of the joint model term by term on that path. A read. CWD = auspac/model. ENV: RD_DIR, RD_T, RD_H.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'rest_dump_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; if ~isempty(getenv('RD_T')), T = str2double(getenv('RD_T')); end
H = 8; if ~isempty(getenv('RD_H')), H = str2double(getenv('RD_H')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB-H+1):(lastB+T);
sim = auspac_simul_bw(initB, T, innov0B);
en = M_.endo_names(1:M_.orig_endo_nbr); X = nan(H+T, numel(en) + numel(exonB));
for k = 1:numel(en), X(:, k) = sim{en{k}}(rs).data; end
for k = 1:numel(exonB)
    v = exonB{k}; x = nan(H+T, 1); x(H+1:end) = innov0B{v}.data(1:T);
    if any(strcmp(initB.name, v)), h = initB{v}((lastB-H+1):lastB).data; x(1:H) = h; end
    X(:, numel(en) + k) = x;
end
d = getenv('RD_DIR'); fid = fopen(fullfile(d, 'path.csv'), 'w');
nm = [en(:); exonB(:)]; fprintf(fid, 'q'); fprintf(fid, ',%s', nm{:}); fprintf(fid, '\n');
for r = 1:(H+T), fprintf(fid, '%d', r - H); fprintf(fid, ',%.15g', X(r, :)); fprintf(fid, '\n'); end
fclose(fid);
fid = fopen(fullfile(d, 'params.csv'), 'w'); for k = 1:M_.param_nbr, fprintf(fid, '%s,%.17g\n', M_.param_names{k}, M_.params(k)); end; fclose(fid);
fid = fopen(fullfile(d, 'stamp.txt'), 'w'); fprintf(fid, 'REST DUMP | R0 no-shock path | T=%d H=%d | launch %s | stamp %s\nREST DUMP: DONE\n', T, H, char(lastB), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss'))); fclose(fid);
disp('REST DUMP: DONE');
