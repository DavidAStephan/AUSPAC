% xe_rer_reg.m -- STEP 2 (2026-11-28): an RBA-style long-run relation for the real exchange rate on AUSPAC's own estimation panel. A READ; writes
% only evidence/XE1.txt. RBA RDP 2005-11 eq. (2): d(rer) = g1 + g2*(rer(-1) - g3*tot(-1) - g4*(r - rf)(-1)) + short-run terms.
% Here: rer = -AU_S_REAL_HIST/100 (log real TWI, RBA F15, + = APPRECIATION), pcom = AU_PCOM_L (log real US$ commodity price; the panel carries no
% terms-of-trade series), rd = the real short-rate differential, (AU_I_AU - year-ended-average AU_PI_AU) - (AU_I_US - same of AU_PI_US), %/q.
% The model's own long-run commodity loading: au_theta_rer_com 0.214 on the trend plus au_pcib_theta 0.185552 on the slower part = 0.40.
% Run from the repo root: matlab -batch "addpath('<this folder>'); xe_rer_reg"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
db = dseries('auspac/data/dbase_updated.mat'); dts = db.dates; n = db.nobs;
g = @(s) db.(s).data;
rer = -g('AU_S_REAL_HIST')/100; pcom = g('AU_PCOM_L');
ma4 = @(x) filter(ones(4,1)/4, 1, x);   % four-quarter average (NaN for the first three)
piau = g('AU_PI_AU'); pius = g('AU_PI_US'); a4 = ma4(piau); a4(1:4) = NaN; u4 = ma4(pius); u4(1:3) = NaN;
rd = (g('AU_I_AU') - a4) - (g('AU_I_US') - u4);          % %/q
rd = 4*rd/100;                                            % annual, decimal: the RBA's units (semi-elasticity per 1.00 = 100 pp)
out = fullfile('research', 'model_build', 'programmes', 'export_level_nfa_2026-11-27', 'evidence', 'XE1.txt'); fid = fopen(out, 'w');
pr = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
pr('XE1 -- RBA-style long-run relation for the real exchange rate, AUSPAC panel %s..%s | stamp %s\n', char(dts(1)), char(dts(n)), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
pr('rer = log real TWI (+ = appreciation), sd %.3f; pcom = log real US$ commodity price, sd %.3f; rd = real short-rate differential (annual, decimal), sd %.4f\n', std(rer, 'omitnan'), std(pcom, 'omitnan'), std(rd, 'omitnan'));
pr('The model: 0.214 on the commodity trend (ported) + 0.1856 on the slower part (calibrated, R479) = 0.40 in the long run.\n\n');
ols = @(y, X) deal(X\y, y - X*(X\y));
smp = {'full', 1, n; 'to 2019Q4', 1, find(dts == dates('2019Q4')); 'from 2000Q1', find(dts == dates('2000Q1')), n};
for s = 1:size(smp, 1)
    i0 = smp{s, 2}; i1 = smp{s, 3}; ix = (i0:i1)';
    pr('==== SAMPLE %s (%s..%s)\n', smp{s, 1}, char(dts(i0)), char(dts(i1)));
    % (A) static levels, with and without the differential; Newey-West (8 lags) s.e.
    for wd = 0:1
        ok = ix(isfinite(rer(ix)) & isfinite(pcom(ix)) & (wd == 0 | isfinite(rd(ix))));
        X = [ones(numel(ok), 1) pcom(ok)]; if wd, X = [X rd(ok)]; end %#ok<AGROW>
        y = rer(ok); [b, e] = ols(y, X); V = nw(X, e, 8); se = sqrt(diag(V));
        % residual AR(1) and an Engle-Granger style ADF(1) t (no critical values printed: a read)
        de = diff(e); Z = [e(1:end-1)]; Z2 = [Z(2:end) de(1:end-1)]; bb = Z2\de(2:end); ee = de(2:end) - Z2*bb; sb = sqrt(diag((ee'*ee)/(numel(ee)-2)*inv(Z2'*Z2))); %#ok<MINV>
        pr('  (A%d) levels OLS, n %3d: commodity %+.3f (NW s.e. %.3f; t vs 0.214 %+.2f, vs 0.40 %+.2f)', wd, numel(ok), b(2), se(2), (b(2)-0.214)/se(2), (b(2)-0.40)/se(2));
        if wd, pr(' | differential %+.2f (%.2f)', b(3), se(3)); end
        pr(' | R2 %.3f | residual AR(1) %.3f, ADF(1) t %+.2f\n', 1 - (e'*e)/sum((y-mean(y)).^2), Z\e(2:end), bb(1)/sb(1));
    end
    % (B) the RBA's unrestricted ECM: d rer = c + a*rer(-1) + b*pcom(-1) + g*rd(-1) + d*dpcom
    t = ix(ix >= 2); ok = t(isfinite(rer(t)) & isfinite(rer(t-1)) & isfinite(pcom(t)) & isfinite(pcom(t-1)) & isfinite(rd(t-1)));
    y = rer(ok) - rer(ok-1); X = [ones(numel(ok), 1) rer(ok-1) pcom(ok-1) rd(ok-1) pcom(ok) - pcom(ok-1)];
    [b, e] = ols(y, X); V = (e'*e)/(numel(ok) - size(X, 2))*inv(X'*X); se = sqrt(diag(V)); %#ok<MINV>
    lr = -b(3)/b(2); G = [0; b(3)/b(2)^2; -1/b(2); 0; 0]; lrse = sqrt(G'*V*G);
    lg = -b(4)/b(2); G2 = [0; b(4)/b(2)^2; 0; -1/b(2); 0]; lgse = sqrt(G2'*V*G2);
    pr('  (B) ECM, n %3d: correction %+.3f (t %+.2f) | LONG-RUN commodity %+.3f (s.e. %.3f; t vs 0.214 %+.2f, vs 0.40 %+.2f) | long-run differential %+.2f (%.2f) | short-run d(pcom) %+.3f (t %+.2f) | R2 %.3f, s.e.r. %.4f\n', ...
        numel(ok), b(2), b(2)/se(2), lr, lrse, (lr-0.214)/lrse, (lr-0.40)/lrse, lg, lgse, b(5), b(5)/se(5), 1 - (e'*e)/sum((y-mean(y)).^2), sqrt((e'*e)/(numel(ok)-5)));
    % (C) dynamic OLS: levels with two leads and lags of d(pcom), NW s.e.
    t = ix(ix >= 4 & ix <= n - 2); dp = [NaN; diff(pcom)];
    ok = t(isfinite(rer(t)) & isfinite(pcom(t)) & isfinite(dp(t-2)) & isfinite(dp(t+2)));
    X = [ones(numel(ok), 1) pcom(ok) dp(ok-2) dp(ok-1) dp(ok) dp(ok+1) dp(ok+2)]; y = rer(ok); [b, e] = ols(y, X); V = nw(X, e, 8); se = sqrt(diag(V));
    pr('  (C) dynamic OLS (2 leads and lags), n %3d: commodity %+.3f (NW s.e. %.3f; t vs 0.214 %+.2f, vs 0.40 %+.2f)\n\n', numel(ok), b(2), se(2), (b(2)-0.214)/se(2), (b(2)-0.40)/se(2));
end
pr('XE1: DONE\n'); fclose(fid);

function V = nw(X, e, L)
% Newey-West covariance of OLS coefficients
k = size(X, 2); T = size(X, 1); u = X.*e; S = (u'*u);
for l = 1:L, w = 1 - l/(L+1); Gm = u(l+1:end, :)'*u(1:end-l, :); S = S + w*(Gm + Gm'); end
Q = inv(X'*X); V = Q*S*Q*T/(T-k); %#ok<MINV>
end
