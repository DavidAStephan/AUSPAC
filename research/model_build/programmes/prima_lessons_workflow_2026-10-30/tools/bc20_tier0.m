function bc20_tier0(out)
% bc20_tier0 -- Programme BC row BC2.0, DATA TIER 0 in the prices block's frame (dbase_updated.mat after the pilot), no model change.
% Do Australian rents respond to persons per dwelling? y = ABS CPI rent inflation gap, AU_PI_AU_RENT - AU_PIBAR (%/q; the dbase's
% AU_PI_AU_RENT IS the ABS series on history, row SP.DN6). Live law: y = AU_PI_Q_DW (res = the data gap, mean/sd reported).
%   M1  y = a + rho*y(-1) + g*PI_Q_DW
%   M2  M1 + k*AU_HD_GAP(-1)                       (the model's own persons-per-dwelling GROWTH-gap state, consumption_joint.mod:3045)
%   M3  M1 + k*d(POP_L - log KH)(-1)*100           (raw persons-per-dwelling growth, %/q)
%   M4  M1 + k*ppd_dev(-1)                          (persons-per-dwelling LEVEL, 100*(POP_L - log KH), less a linear trend: an EC form)
% Gate (pre-registered, PREREG_BC2.md): IDENTIFIED iff some persons-per-dwelling term has t >= +1.96 (positive: more people per
% dwelling raise rents) on the full sample AND keeps its sign ex-2020-21. Also g tested against the live law's 1.
% Token 'BC20 TIER0: DONE'.
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
cd(fullfile(R, 'blocks'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
db = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
need = {'AU_PI_AU_RENT', 'AU_PIBAR', 'AU_PI_Q_DW', 'AU_HD_GAP', 'AU_POP_L', 'AU_KH', 'res_AU_PI_AU_RENT'};
for i = 1:numel(need), assert(ismember(need{i}, db.name), 'bc20: %s not in dbase_updated', need{i}); end
y = db.AU_PI_AU_RENT - db.AU_PIBAR; qdw = db.AU_PI_Q_DW; hd = db.AU_HD_GAP;
ppd = (db.AU_POP_L - db.AU_KH.log) * 100; dppd = ppd - ppd.lag(1);
ok = find(isfinite(y.data) & isfinite(qdw.data) & isfinite(hd.data) & isfinite(ppd.data));
rng = max(db.dates(ok(1)) + 2, dates('1995Q1')):db.dates(ok(end));
rngp = (rng(1)-1):rng(end); pvp = ppd(rngp).data; tp = (1:numel(pvp))'; bt = [ones(size(tp)) tp] \ pvp; ppdd = dseries(pvp - [ones(size(tp)) tp]*bt, rngp(1), 'ppd_dev');
pv = ppd(rng).data; NR = numel(pv);
rr = db.res_AU_PI_AU_RENT(rng).data;
p('BC20 TIER0 (prices block frame, data) | %s | %s..%s, n %d\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), char(rng(1)), char(rng(end)), NR);
p('LIVE LAW y = AU_PI_Q_DW: data gap res_AU_PI_AU_RENT mean %+.4f sd %.4f %%/q (SSR %.3f)\n', mean(rr, 'omitnan'), std(rr, 'omitnan'), sum(rr.^2, 'omitnan'));
p('rent gap y: mean %+.4f sd %.4f; persons per dwelling (100 log): %.3f -> %.3f, trend %+.4f /q\n\n', mean(y(rng).data,'omitnan'), std(y(rng).data,'omitnan'), pv(1), pv(end), bt(2));
L = @(x, r) x(r).data;
yr = str2double(extractBefore(string(rng.strings), 'Q')); yr = yr(:);
for cs = {{'full sample', true(NR, 1)}, {'ex-2020-21', ~(yr == 2020 | yr == 2021)}}
    m = cs{1}{2}; p('== %s ==\n', cs{1}{1});
    S = {{'M1 lag + PI_Q_DW', {}}, {'M2 + HD_GAP(-1)', {hd}}, {'M3 + d ppd(-1)', {dppd}}, {'M4 + ppd level dev(-1)', {ppdd}}};
    for k = 1:numel(S)
        Y = L(y, rng); X = [ones(NR,1), L(y, rng-1), L(qdw, rng)];
        for e = S{k}{2}, X = [X, L(e{1}, rng-1)]; end %#ok<AGROW>
        kk = isfinite(Y) & all(isfinite(X), 2) & m; Yk = Y(kk); Xk = X(kk, :);
        b = Xk \ Yk; r = Yk - Xk*b; n = numel(Yk); kp = size(Xk, 2); s2 = (r'*r)/(n - kp); V = s2*inv(Xk'*Xk); se = sqrt(diag(V)); t = b./se;
        bic = n*log(r'*r/n) + kp*log(n);
        txt = sprintf('a %+.4f (t %5.2f)  rho %+.3f (t %5.2f)  g %+.3f (t %5.2f; vs 1 %+.2f)', b(1), t(1), b(2), t(2), b(3), t(3), (b(3)-1)/se(3));
        if kp == 4, txt = sprintf('%s  k %+.4f (t %5.2f)', txt, b(4), t(4)); end
        p('  %-26s n %3d  %s  SSR %.3f  BIC %8.3f\n', S{k}{1}, n, txt, r'*r, bic);
    end
    p('\n');
end
p('BC20 TIER0: DONE\n');
end
