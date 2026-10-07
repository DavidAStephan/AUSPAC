function ir2_e5_residuals()
% ir2_e5_residuals -- IR2.E5 (F9): the model's own inverted history residuals (auspac_baseline's desc.residuals, calibrateresiduals on
% the record dbase), mean / sd / naive t / same-sign share over 1997Q1-2018Q4 and the mean over 2019Q1-2026Q2, per residual.
% Writes evidence/ir2/E5/residual_means_model.csv only (auspac_baseline writes nothing). CWD: auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_e5_residuals: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity'));
here = fileparts(mfilename('fullpath')); od = fullfile(here, '..', 'evidence', 'ir2', 'E5');
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[~, ~, ~, ~, desc] = auspac_baseline(4);
R = desc.residuals; nm = R.name; X = R.data;
dd = R.dates; nq = size(X, 1); w1 = false(nq, 1); w2 = w1;   % NOT numel(dd): numel of a dates range is 1 (workflow §9 trap)   % select rows with the dates class's own comparisons (range indexing failed here)
for k = 1:nq, w1(k) = dd(k) >= dates('1997Q1') && dd(k) <= dates('2018Q4'); w2(k) = dd(k) >= dates('2019Q1'); end
fprintf('residual history %d quarters (%s to %s), %d series\n', nq, char(dd(1)), char(dd(nq)), numel(nm));
fd = fopen(fullfile(od, 'residual_means_model.csv'), 'w');
fprintf(fd, 'residual,n,mean,sd,naive_t,same_sign,mean_2019_2026\n');
for i = 1:numel(nm)
    x = X(w1, i); x = x(isfinite(x)); y = X(w2, i); y = y(isfinite(y));
    if numel(x) < 20 || all(x == 0), continue, end
    mu = mean(x); sd = std(x); t = mu / (sd / sqrt(numel(x)));
    fprintf(fd, '%s,%d,%.6g,%.6g,%.3f,%.3f,%.6g\n', nm{i}, numel(x), mu, sd, t, mean(sign(x) == sign(mu)), mean(y));
end
fclose(fd); fprintf('IR2.E5 residuals: DONE (%d series)\n', numel(nm));
end
