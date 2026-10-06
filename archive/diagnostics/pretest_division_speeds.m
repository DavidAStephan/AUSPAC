% pretest_division_speeds.m -- Option B decision gate (research/blocks/industry/IO_LINKAGES_SCOPING_2026-07-23.md,
% recommended-path pre-test (ii)). PRE-REGISTERED RULE (from the scoping doc): a LIVE quantity-side
% split of the non-mining market changes aggregate IRFs only if division adjustment speeds are
% materially and robustly different from the aggregate; otherwise Option B stays "never by default"
% and the report-only satellite is the terminal deliverable.
%
% Test design (pre-test, not a production estimator -- reads the built division CSV directly):
%   data: data/division_gva_splits.csv (ABS 5206 Tab 6 SA CVM division GVA; build_division_gva_splits.m)
%   series: construction / goods (mfg+utilities) / market services / market-ex-ag aggregate
%   gaps: Hamilton (2018) projection h=8, p=4 on log levels (repo forecasting-harness convention)
%   speeds per series:
%     (a) gap persistence: AR(1) rho of the Hamilton gap
%     (b) ECM adjustment speed: dln q_t = a + b*dln q_{t-1} - lambda*gap_{t-1},  HAC(4) SEs
%   samples: EST = 1993Q2-2024Q4 (estimation window) and FULL = available post-Hamilton-burn-in
%   decision: division speed differs from aggregate if |lambda_d - lambda_agg| is significant at 5%
%     (HAC z-test) in BOTH samples AND economically material (ratio > 2 or |rho diff| > 0.15).
%
% Writes pretest_division_speeds_report.txt next to this file.

HERE = fileparts(mfilename('fullpath'));
CSV = fullfile(HERE, '..', 'data', 'division_gva_splits.csv');
T = readtable(CSV);
dates = datetime(T.date);
names = {'construction','goods','mktsvc','market_exag'};
X = [T.q_construction, T.q_goods, T.q_mktsvc, T.q_market_exag];

fid = fopen(fullfile(HERE, 'pretest_division_speeds_report.txt'), 'w');
out = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
out('PRETEST division speeds -- Option B gate (I-O linkages scoping 2026-07-23)\n');
out('data: %s (%d quarters %s..%s)\n\n', CSV, numel(dates), datestr(dates(1),'yyyyQQ'), datestr(dates(end),'yyyyQQ'));

samples = struct('name', {'EST 1993Q2-2024Q4', 'FULL'}, ...
                 'lo', {datetime(1993,4,1), dates(1)}, ...
                 'hi', {datetime(2024,12,31), dates(end)});

res = struct();
for s = 1:2
    lo = samples(s).lo; hi = samples(s).hi;
    out('== sample %s ==\n', samples(s).name);
    out('%-13s %8s %8s %10s %10s %8s\n', 'series', 'rho', 'se_rho', 'lambda', 'se_lam', 'nobs');
    for k = 1:4
        y = log(X(:,k));
        % Hamilton gap: regress y_t on const + y_{t-8},y_{t-9},y_{t-10},y_{t-11}
        p = 4; h = 8; n = numel(y);
        rows = (h+p):n;   % t index where regressors available
        Z = ones(numel(rows), 1+p);
        for j = 1:p; Z(:,1+j) = y(rows - h - (j-1)); end
        bh = Z \ y(rows);
        gap = nan(n,1); gap(rows) = y(rows) - Z*bh;
        dly = [nan; diff(y)];
        % sample mask (also drop NaN gap)
        msk = (dates >= lo) & (dates <= hi) & ~isnan(gap) & ~isnan(dly);
        % (a) gap AR(1)
        idx = find(msk); idx = idx(idx > 1); idx = idx(~isnan(gap(idx-1)));
        [rho, se_rho] = ols_hac(gap(idx), [ones(numel(idx),1), gap(idx-1)], 4);
        % (b) ECM: dln q_t = a + b dln q_{t-1} - lambda gap_{t-1}
        idx2 = idx(~isnan(dly(idx)) & ~isnan(dly(idx-1)));
        [bec, sec] = ols_hac(dly(idx2), [ones(numel(idx2),1), dly(idx2-1), gap(idx2-1)], 4);
        lam = -bec(3); se_lam = sec(3);
        out('%-13s %8.3f %8.3f %10.3f %10.3f %8d\n', names{k}, rho(2), se_rho(2), lam, se_lam, numel(idx2));
        res(s).rho(k) = rho(2); res(s).se_rho(k) = se_rho(2);
        res(s).lam(k) = lam; res(s).se_lam(k) = se_lam;
    end
    % z-tests vs aggregate (indep-sample approximation; conservative given division IS in aggregate)
    out('  vs aggregate (z, HAC): ');
    for k = 1:3
        z = (res(s).lam(k) - res(s).lam(4)) / sqrt(res(s).se_lam(k)^2 + res(s).se_lam(4)^2);
        res(s).z(k) = z;
        out('%s lam z=%+.2f  ', names{k}, z);
    end
    out('\n\n');
end

out('DECISION (pre-registered): division differs if |z|>1.96 in BOTH samples AND (lam ratio>2 or |rho diff|>0.15)\n');
verdict = 'REJECT';
for k = 1:3
    sig = abs(res(1).z(k)) > 1.96 && abs(res(2).z(k)) > 1.96;
    mat = (res(1).lam(k)/max(res(1).lam(4),1e-9) > 2 || res(1).lam(k)/max(res(1).lam(4),1e-9) < 0.5) ...
          || abs(res(1).rho(k) - res(1).rho(4)) > 0.15;
    out('%-13s significant-both=%d material=%d -> %s\n', names{k}, sig, mat, tern(sig && mat, 'DIFFERS', 'no'));
    if sig && mat; verdict = 'RECONSIDER-B'; end
end
out('\nOPTION B VERDICT: %s\n', verdict);
fclose(fid);

function [b, se] = ols_hac(y, Xr, L)
    b = Xr \ y;
    u = y - Xr*b; n = numel(y); k = size(Xr,2);
    XX = (Xr'*Xr);
    S = (Xr .* u)' * (Xr .* u);
    for l = 1:L
        w = 1 - l/(L+1);
        G = (Xr(1+l:end,:) .* u(1+l:end))' * (Xr(1:end-l,:) .* u(1:end-l));
        S = S + w * (G + G');
    end
    V = XX \ S / XX;
    se = sqrt(diag(V)) * sqrt(n/(n-k));
end
function s = tern(c, a, b); if c; s = a; else; s = b; end; end
