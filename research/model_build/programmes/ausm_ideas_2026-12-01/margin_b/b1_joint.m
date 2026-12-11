% ROW MB Tier 0, step 2: imports and commodity legs in ONE regression on the saved inverted history (b0_probe's mb_history_residuals.mat).
here = fileparts(mfilename('fullpath')); addpath(auspac_paths('dynare')); dynare_config;
L = load(fullfile(here,'mb_history_residuals.mat')); db = L.db;
g = @(n) db.(n).data; d = db.dates;
relm = (g('AU_PCM_AUD_L') - g('AU_PQ_NM_CYC'))/100;
relc = g('AU_PCOM_L') + (g('AU_S_GAP') + g('AU_S_BAR'))/100 - g('AU_PQ_NM_CYC')/100;
lagd = @(x) [NaN; NaN; diff(x(1:end-1))];
y = g('res_AU_PQ_NM'); xm = lagd(relm); xc = lagd(relc);
for cut = {'full','xcovid'}
    ok = isfinite(y) & isfinite(xm) & isfinite(xc) & reshape(d >= dates('1995Q1'), [], 1);
    if strcmp(cut{1},'xcovid'), ok = ok & ~reshape((d >= dates('2020Q1')) & (d <= dates('2021Q4')), [], 1); end
    yy = y(ok); xx = [ones(nnz(ok),1) xm(ok) xc(ok)]; b = xx\yy; e = yy - xx*b; n = numel(yy);
    Q = xx'*xx; S = (xx.*e)'*(xx.*e);
    for l = 1:4, w = 1 - l/5; G = (xx(l+1:end,:).*e(l+1:end))'*(xx(1:end-l,:).*e(1:end-l)); S = S + w*(G + G'); end
    V = Q\S/Q; t = b./sqrt(diag(V)); R = [0 1 0; 0 0 1]; W = (R*b)'/(R*V*R')*(R*b);
    fprintf('MB1 %-7s n %3d  imports %+.5f (t %+.2f)  commodity %+.5f (t %+.2f)  joint Wald chi2(2) %.2f (5%% crit 5.99)  corr(xm,xc) %+.2f\n', ...
        cut{1}, n, b(2), t(2), b(3), t(3), W, corr(xm(ok), xc(ok)));
end
fprintf('MB1 DONE\n');
