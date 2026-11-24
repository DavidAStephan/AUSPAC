% defl_ih_tier0 -- TIER 0 (no model change; 2026-11-21, register 1.-1200's open thread, the principal: "do 3"): the dwelling-investment deflator's
% long-run target loses the level steadily on history (the law's residual trends, t 9.8) and its error-correction speed is unidentified (row DF:
% -0.0052, t -0.71; calibrated 0.07). FR-BDF (2026 update eq. 53-54) and ECB-MC (DE_HH_OIHD) both carry a DETERMINISTIC TIME TREND in that
% target; AUSPAC's has none. One-step error-correction fits on the data base the baseline launches from, the same for the business-investment
% deflator (FR-BDF eq. 55 also carries trends):
%   pi_t - T_t = rho (pi_{t-1} - T_t) + alpha (piQ_t - T_t) + beta (piM_t - T_t) + b [ w pQ + (1-w) pM - p ]_{t-1} + c + g1 t + g2 k_t + e_t
% with T the inflation target, t a linear trend, k a trend that stops at a kink date (FR-BDF: 2008Q3). Specs: no trend / linear / linear + kink,
% each with the ported weight w and with w free (unrestricted levels). Newey-West (4 lags) t. A read. ENV: DI_DB, DI_OUT.
db = dseries(getenv('DI_DB')); fid = fopen(getenv('DI_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
need = {'AU_PI_IH','AU_PI_IB','AU_PI_M','AU_PQ_NM'}; for k = 1:numel(need), assert(any(strcmp(db.name, need{k})), 'defl_ih_tier0: %s is not in the data base', need{k}); end
d0 = dates('1994Q1'); d1 = db.dates(end); S = db(d0:d1); n = S.nobs; tt = (1:n)';
piQ = [NaN; 100*diff(log(S{'AU_PQ_NM'}.data))]; piM = S{'AU_PI_M'}.data;
Tq = 0.625*ones(n,1); if any(strcmp(db.name, 'AU_PITAR_DEV')), x = S{'AU_PITAR_DEV'}.data; x(~isfinite(x)) = 0; Tq = Tq + x; end
pQ = cumsum(da0(piQ)); pM = cumsum(da0(piM));
kq = find(S.dates == dates('2008Q3')); kink = min(tt, kq);
fprintf(fid, 'DEFLATOR TIER 0, the investment deflators with a trend in the target | %s to %s (n up to %d) | stamp %s\n', char(d0), char(d1), n, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'pi - T = rho (pi(-1) - T) + alpha (piQ - T) + beta (piM - T) + b [w pQ + (1-w) pM - p](-1) + c + g1 t + g2 kink + e;  per cent a quarter; NW(4) t in brackets\n');
defl = {'DWELLING INVESTMENT (AU_PI_IH)', 'AU_PI_IH', 0.9626; 'BUSINESS INVESTMENT (AU_PI_IB)', 'AU_PI_IB', 0.678};
for j = 1:size(defl, 1)
    pi_ = S{defl{j,2}}.data; p = cumsum(da0(pi_)); w = defl{j,3};
    y = pi_ - Tq; X0 = [lagv(pi_) - Tq, piQ - Tq, piM - Tq]; gap = lagv(w*pQ + (1-w)*pM - p);
    fprintf(fid, '\n== %s | ported weight on the market VA price %.4f\n', defl{j,1}, w);
    fprintf(fid, 'data: mean inflation %.4f; market VA %.4f; imports %.4f; the level gap [target - price] moves %.2f log points a year over the sample\n', mean(pi_(2:end)), mean(piQ(2:end)), mean(piM(2:end)), 4*(gap(end) - gap(3))/(n-3));
    specs = {'A  no trend, ported weight',            [X0, gap, ones(n,1)],                         {'rho','alpha','beta','b','c'}; ...
             'B  linear trend, ported weight',        [X0, gap, ones(n,1), lagv(tt)],               {'rho','alpha','beta','b','c','g1'}; ...
             'C  linear + kink 2008Q3, ported weight',[X0, gap, ones(n,1), lagv(tt), lagv(kink)],   {'rho','alpha','beta','b','c','g1','g2'}; ...
             'D  linear trend, weight free',          [X0, lagv(pQ), lagv(pM), lagv(p), ones(n,1), lagv(tt)], {'rho','alpha','beta','bQ','bM','bP','c','g1'}; ...
             'E  linear trend, ported weight, beta 0',[X0(:,1:2), gap, ones(n,1), lagv(tt)],        {'rho','alpha','b','c','g1'}};
    for s = 1:size(specs, 1)
        X = specs{s,2}; ok = all(isfinite([y X]), 2); yy = y(ok); XX = X(ok,:); m = numel(yy);
        [b, t, e, r2] = nwols(yy, XX); nmv = specs{s,3};
        fprintf(fid, '%s | n %d | R2 %.3f | se %.3f\n   ', specs{s,1}, m, r2, sqrt(e'*e/(m - size(XX,2))));
        for q = 1:numel(nmv), fprintf(fid, '%s %+.4f [%+.2f]  ', nmv{q}, b(q), t(q)); end
        ib = find(strcmp(nmv, 'b'));
        if ~isempty(ib) && any(strcmp(nmv, 'g1'))
            g1 = b(strcmp(nmv, 'g1')); fprintf(fid, '\n   => speed b %.3f (half-life %.1f quarters); the target''s trend g1/b = %+.3f per cent a quarter (%+.2f a year)', b(ib), log(0.5)/log(max(1 - b(ib), eps)), g1/b(ib), 4*g1/b(ib));
            if any(strcmp(nmv, 'g2')), g2 = b(strcmp(nmv, 'g2')); fprintf(fid, '; before 2008Q3 %+.2f a year, after %+.2f', 4*(g1 + g2)/b(ib), 4*g1/b(ib)); end
        elseif any(strcmp(nmv, 'bP'))
            bP = b(strcmp(nmv,'bP')); bQ = b(strcmp(nmv,'bQ')); bM = b(strcmp(nmv,'bM')); g1 = b(strcmp(nmv,'g1'));
            fprintf(fid, '\n   => speed -bP %.3f; implied weight on the market VA price %.3f, on imports %.3f (sum %.3f; 1 = homogeneous); trend %+.2f a year', -bP, bQ/(-bP), bM/(-bP), (bQ + bM)/(-bP), 4*g1/(-bP));
        end
        % the residual's own trend, the symptom being tested
        mm = numel(e); Z = [ones(mm,1), (1:mm)' - (mm+1)/2]; [bz, tz] = nwols(e, Z);
        fprintf(fid, '\n   residual trend %+.5f a quarter [%+.2f]; first-order autocorrelation %.2f\n', bz(2), tz(2), (e(2:end)'*e(1:end-1))/(e'*e));
    end
end
fprintf(fid, 'DEFLATOR TIER 0: DONE\n'); disp('DEFLATOR TIER 0: DONE');

function x = da0(x), x(~isfinite(x)) = 0; end
function y = lagv(x), y = [NaN; x(1:end-1)]; end
function [b, t, e, r2] = nwols(y, X)
n = numel(y); b = X\y; e = y - X*b; Q = X'*X; G = X.*e; V = G'*G;
for L = 1:4, W = G(1+L:end,:)'*G(1:end-L,:); V = V + (1 - L/5)*(W + W'); end
C = Q\V/Q; t = b./sqrt(diag(C)); r2 = 1 - (e'*e)/sum((y - mean(y)).^2); %#ok<NASGU>
if nargout < 4, r2 = []; end
end
