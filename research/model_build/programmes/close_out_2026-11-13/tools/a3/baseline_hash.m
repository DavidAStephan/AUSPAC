% baseline_hash -- an MD5 of what auspac_baseline(T) returns (the exogenous matrix and the launch data), for each T in BH_TS, so that an edit
% to the baseline can be shown to leave a horizon bit-identical (2026-11-21). A read. CWD = auspac/model. ENV: BH_OUT, BH_TS "400,600".
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'baseline_hash: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
Ts = str2double(strsplit(getenv('BH_TS'), ','));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
fid = fopen(getenv('BH_OUT'), 'w');
for T = Ts
    try
        [initB, innov0B, exonB, lastB] = auspac_baseline(T);
        X = innov0B.data; I = initB.data; I(~isfinite(I)) = -99999;
        fprintf(fid, 'T=%d | exogenous %dx%d md5 %s | launch data %dx%d md5 %s | non-finite exogenous %d | last %s\n', T, size(X, 1), size(X, 2), md5of(X), size(I, 1), size(I, 2), md5of(I), nnz(~isfinite(X)), char(lastB));
        jr = find(startsWith(exonB, 'X_AU_HH')); for j = jr(:)', fprintf(fid, '   %-14s Q1 %+.10g  Q%d %+.10g\n', exonB{j}, X(1, j), T, X(T, j)); end
    catch err
        m = regexprep(err.message, '\s+', ' '); fprintf(fid, 'T=%d | THROWS -- %s\n', T, m(1:min(end, 200)));
    end
end
fclose(fid); fprintf('BASELINE HASH: DONE\n');
function h = md5of(A)
md = java.security.MessageDigest.getInstance('MD5'); md.update(typecast(A(:), 'uint8')); h = sprintf('%02x', typecast(md.digest(), 'uint8'));
end
