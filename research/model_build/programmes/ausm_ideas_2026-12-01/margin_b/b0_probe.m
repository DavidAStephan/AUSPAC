% ROW MB (option B, the short-run margin term) -- Tier 0 estimation probe, read-only.
% Regress the market price host's history residual res_AU_PQ_NM (the record's, all other legs held) on the
% lagged change in the relative input price, imports and A$ commodity price, each relative to AU_PQ_NM_CYC.
here = pwd; assert(endsWith(here, fullfile('auspac','model')), 'CWD = auspac/model');
root = fileparts(here); addpath(root); addpath(auspac_paths('dynare')); dynare_config; addpath(fullfile(root,'parity')); addpath(fullfile(root,'blocks'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
[db, ~, ~, last] = mb_history_residuals(8); fprintf('MB0 inversion to %s\n', char(last));
need = {'res_AU_PQ_NM','AU_PCM_AUD_L','AU_PQ_NM_CYC','AU_PCOM_L','AU_S_GAP','AU_S_BAR','AU_PQ_NM'};
for k = 1:numel(need), assert(any(strcmp(db.name, need{k})), 'missing %s', need{k}); end
g = @(n) db.(n).data; d = db.dates;
relm = (g('AU_PCM_AUD_L') - g('AU_PQ_NM_CYC'))/100;                             % = AU_RER_PQ_GAP, fraction
relc = g('AU_PCOM_L') + (g('AU_S_GAP') + g('AU_S_BAR'))/100 - g('AU_PQ_NM_CYC')/100; % A$ commodity, fraction
wm = 0.0683/(0.0683+0.0397); wc = 1 - wm;                                         % IO Table 5 shares (emma_scope)
lagd = @(x) [NaN; NaN; diff(x(1:end-1))];                                         % diff(X(-1))
y = g('res_AU_PQ_NM'); dpq = [NaN; diff(log(g('AU_PQ_NM')))];
X = struct('composite', lagd(wm*relm + wc*relc), 'imports', lagd(relm), 'commodity', lagd(relc));
t0 = dates('1995Q1');
save(fullfile(fileparts(mfilename('fullpath')),'mb_history_residuals.mat'),'db');
fprintf('MB0 residual sample: first finite %s, last %s\n', char(d(find(isfinite(y),1))), char(d(find(isfinite(y),1,'last'))));
for cut = {'full','xcovid'}
  for f = fieldnames(X)'
    x = X.(f{1}); ok = isfinite(y) & isfinite(x) & reshape(d >= t0, [], 1);
    if strcmp(cut{1},'xcovid'), ok = ok & ~reshape((d >= dates('2020Q1')) & (d <= dates('2021Q4')), [], 1); end
    yy = y(ok); xx = [ones(nnz(ok),1) x(ok)]; b = xx\yy; e = yy - xx*b; n = numel(yy);
    % Newey-West HAC, 4 lags
    Q = xx'*xx; S = (xx.*e)'*(xx.*e);
    for l = 1:4, w = 1 - l/5; G = (xx(l+1:end,:).*e(l+1:end))'*(xx(1:end-l,:).*e(1:end-l)); S = S + w*(G + G'); end
    V = Q\S/Q; t = b./sqrt(diag(V));
    fprintf('MB0 %-7s %-10s n %3d  beta %+.5f  HAC t %+.2f   (const %+.2e)  sd(x) %.4f  sd(dlogPQ) %.4f\n', cut{1}, f{1}, n, b(2), t(2), b(1), std(x(ok)), std(dpq(ok)));
  end
end
fprintf('MB0 DONE\n');
