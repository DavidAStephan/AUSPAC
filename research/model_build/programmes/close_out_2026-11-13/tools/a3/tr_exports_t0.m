function tr_exports_t0()
% tr_exports_t0 -- programme A3 group TR (2026-11-17; spec specs/a3/TRADE.md, findings 4 (T1, T2) and 12 (T4)). DATA TIER 0, no model change.
% DRAFT, NOT RUN IN MATLAB BY ITS AUTHOR (a Python mirror of Parts A-D was run on the same dbase as a preview; its numbers are in the spec, marked
% as a preview). Frame: the exports block's own (auspac/blocks/exports.m): CWD auspac/blocks, the warm ../data/dbase_updated.mat (copied to a temp
% file first, never written), the block's OLS range rule (exports.m:16-20: every input finite, from 1995Q1), its row-1.7b ECM (exports.m:164-195:
% no constant, the BGP drift au_g_x imposed, the ported US-gap term on the left) and its resource-host regression (exports.m:127-144).
%   cd auspac/blocks; matlab -batch "addpath('<abs path to tools/a3>'); tr_exports_t0"      Token (last line): TR EXPORTS T0: DONE
% Report: evidence/a3/tr_exports_t0.txt.
%
% DECISION RULES, stated before the run (the T4 rule copies group CL's wording, specs/a3/CL.md F12, so as not to be tuned to the preview):
% R-T12 (the non-resource target; FR-BDF 2019 eq. 70 / 2026 eq. 104, ECB-BASE eq. 28 + Table D.7, ECB-MC eq. 19 + Table 5: unit world demand, a
%   price-competitiveness elasticity, a market-share term). Governing form A2 = log X_NR - WDR = c + gamma*RER_PQ_GAP + tau*t, block sample
%   (1995Q1 on; the eight quarters 2020Q1-2021Q4 dummied in the levels regression, dropped from the ECM as in row 1.7b). ADOPT iff
%   (a) gamma > 0, |t| >= 1.96 under Newey-West(8) in static OLS AND in DOLS(2,2); (b) tau |t| >= 1.96 (NW(8), OLS);
%   (c) cointegration: the residual's ADF(4) t <= -3.78 (Engle-Granger, MacKinnon 5 %, one stochastic regressor, constant + trend) OR the ECM t
%       of the speed in Part B >= 3.69 (Banerjee-Dolado-Mestre 5 %, one regressor, constant + trend; both critical values approximate);
%   (d) the speed re-estimated on A2's target (Part B, row-1.7b frame) is > 0 with |t| >= 1.96.
%   (a)(b)(c)(d) -> ADOPT A2: gamma, tau and the constant at their OLS estimates, the speed, own lag and target-change term at Part B's estimates on
%   that target (a leg with |t| < 2 imposed 0, row 1.7b's rule). (a)(b)(d) without (c) -> ADOPT-WITH-DISCLOSURE (non-cointegration stated; the
%   principal confirms). (b) fails -> the same tests on A1 (no trend). Neither -> KEEP the live target and speed and DISCLOSE (T2's re-expression
%   of the total-export elasticity on the 0.411 share then goes to the principal). A4 (broken trend) is a DIAGNOSTIC: no reference uses one.
% R-T4 (au_x_us, the ported 0.022 on AU_YHAT_US/100/(1-au_w_x_res)): in Part C, the Part B regression on the ADOPTED target (the live one if KEEP),
%   block sample, with that regressor FREE: keep au_x_us at its estimate iff it is > 0 with |t| >= 1.96 under BOTH OLS and NW(4); otherwise 0,
%   disclosed with all three samples' numbers.
% R-XRES (a price term in resource exports, finding 4 option (b)): Part D, the resource host's own regression (no constant, full block range, the
%   range the host is estimated on) plus the PRIMARY candidate, the same-quarter change of AU_RER_PQ_GAP. Build option (b) iff its coefficient is
%   > 0 (a real depreciation raises volumes) with |t| >= 1.96 under OLS AND NW(4), and it has the same sign on the other two samples. The secondary
%   candidates (one lag; the real exchange rate (AU_S_GAP + AU_S_BAR)/100; the A$ commodity price) are reported and cannot license a build alone.
%   Otherwise option (a): accept as design and disclose with the export decomposition (Part E).
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', '..', 'evidence', 'a3'); if ~isfolder(evdir), mkdir(evdir); end
fid = fopen(fullfile(evdir, 'tr_exports_t0.txt'), 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});
assert(isfile(fullfile(pwd, 'exports.m')) && isfile(fullfile(pwd, 'exports.mod')), 'tr_exports_t0: run with CWD = auspac/blocks');
aus = fullfile(pwd, '..'); addpath(aus);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db = dseries(tmp); n = db.nobs; g = @(nm) col(db, nm);
[st, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
P('tr_exports_t0   run %s\nmodel_facts --stamp (status %d): %s\n', char(datetime('now')), st, strtrim(txt));
JT = fileread(fullfile(aus, 'model', 'consumption_joint.mod'));
pv = @(nm) str2double(regexp(JT, ['(?m)^' nm '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once'));
gx = pv('au_g_x')/100; wres = pv('au_w_x_res'); gam0 = pv('au_xnr_gamma'); xus0 = pv('au_x_us');
ec0 = pv('au_ecm_pac_x'); xa0 = pv('au_xres_a'); xe0 = pv('au_ecm_xres');
assert(all(isfinite([gx wres gam0 xus0 ec0 xa0 xe0])), 'tr_exports_t0: a live parameter was not read from the joint');
P('live (joint): au_g_x %.6f %%/q, au_w_x_res %.6f, au_xnr_gamma %.6f, au_x_us %.4f, au_ecm_pac_x %.6f, au_xres_a %.6f, au_ecm_xres %.6f\n', 100*gx, wres, gam0, xus0, ec0, xa0, xe0);
need = {'AU_X_NR','AU_X_NR_O','AU_WDR_L','AU_RER_PQ_GAP','AU_YHAT_US','AU_S_GAP','AU_S_BAR','AU_QNM_CYC','AU_QM_TREND','AU_ELS_L', ...
        'AU_X_RES','AU_X_RES_O_EST','AU_X_AG','AU_X','AU_PCOM_AUD_L'};
for k = 1:numel(need), assert(ismember(need{k}, db.name), 'tr_exports_t0: dbase_updated lacks %s', need{k}); end
d1 = sscanf(char(db.dates(1)), '%dQ%d'); kq = d1(1)*4 + d1(2) - 1 + (0:n-1)'; qi = @(y, s) find(kq == y*4 + s - 1);
okb = isfinite(g('AU_X_NR')) & isfinite(g('AU_WDR_L')) & isfinite(g('AU_S_GAP')) & isfinite(g('AU_YHAT_US')) & isfinite(g('AU_QNM_CYC')) ...
    & isfinite(g('AU_QM_TREND')) & isfinite(g('AU_ELS_L')) & isfinite(g('AU_RER_PQ_GAP'));                    % exports.m:16-19
i0 = max(find(okb, 1), qi(1995, 1)); i1 = find(okb, 1, 'last'); rows = (i0:i1)';
cv = kq(rows) >= 2020*4 & kq(rows) <= 2021*4 + 3;
SM = {'block (ex 2020-21)', rows, true; 'full', rows, false; 'to 2019Q4', rows(kq(rows) <= 2019*4 + 3), false};
P('block range %s..%s (%d quarters); the ECM samples drop 2020Q1-2021Q4 on the block sample, the levels regressions dummy them\n', char(db.dates(i0)), char(db.dates(i1)), numel(rows));
lag = @(x) [nan; x(1:end-1)]; dif = @(x) [nan; diff(x)];
x = log(g('AU_X_NR')); w = g('AU_WDR_L'); rer = g('AU_RER_PQ_GAP'); yus = g('AU_YHAT_US'); tt = (1:n)'/100; y = x - w;
P('Units: AU_WDR_L and log volumes are FRACTION; AU_RER_PQ_GAP is FRACTION ((PCM_AUD - PQ_NM_CYC)/100, + = real depreciation); AU_YHAT_US is\n');
P('PERCENT (the block reads it /100). The trend regressor is quarters/100, so tau x 4 = the trend in %% a year.\n');
dum = @(r) double(kq(r) == (2020*4:2021*4+3));                                                                   % one dummy per COVID quarter

% ---------------------------------------------------------------- CONTROLS: the block's own two regressions, reproduced from the dbase
[ecC, ~] = ecm17b(x, g('AU_X_NR_O'), yus, xus0, gx, wres, rows(~cv), false, lag, dif);
P('\nCONTROL C1 (row 1.7b, ex 2020-21, live AU_X_NR_O): ec %.8f against the live au_ecm_pac_x %.8f\n', ecC(1), ec0);
assert(abs(ecC(1) - ec0) < 1e-6, 'tr_exports_t0 C1: the dbase does not reproduce row 1.7b -- it is not the record''s vintage (rerun the pilot) or the frame drifted');
[rb, ~] = reshost(g, rows, [], lag, dif);
P('CONTROL C2 (resource host, full block range): a %.8f, ecm %.8f against the live %.8f, %.8f\n', rb(1), rb(2), xa0, xe0);
assert(abs(rb(1) - xa0) < 1e-6 && abs(rb(2) - xe0) < 1e-6, 'tr_exports_t0 C2: the resource host is not reproduced');

% ---------------------------------------------------------------- PART A: the long-run target, unit world demand imposed
P('\n=== PART A: log X_NR - AU_WDR_L on the competitiveness level (and a trend); static OLS and DOLS(2,2), Newey-West(8) t; residual ADF(4)\n');
P('    approximate 5 %% critical values for the ADF(4) t of the residual: -3.34 (one regressor, constant), -3.78 (+ trend), -4.99 (Gregory-Hansen,\n    a break in the trend, A4); A0/A3 impose gamma and are read against -2.86/-3.41 (no stochastic regressor estimated)\n');
FM = {'A0 live: gamma imposed, no trend', 0, false, false; 'A1 gamma free, no trend', 1, false, false; 'A2 gamma free + linear trend (GOVERNING)', 1, true, false;
      'A3 gamma imposed + linear trend', 0, true, false; 'A4 gamma free + broken trend (DIAGNOSTIC)', 1, true, true};
FIT = struct('b', {}, 'O', {}, 'adf', {}, 'tb', {});
for f = 1:size(FM, 1)
    P('\n  %s\n', FM{f, 1});
    for s = 1:size(SM, 1)
        r = SM{s, 2}; [b, se, e, Xn, tb] = lrfit(y, rer, tt, gam0, FM{f, 2}, FM{f, 3}, FM{f, 4}, r, SM{s, 3}, dum); a4 = adft(e, 4);
        P('    %-19s T %3d | ADF(4) %+.2f | sd resid %.4f |', SM{s, 1}, numel(r), a4, std(e));
        for k = 1:numel(Xn), P(' %s %+.4f (NW t %+.2f)', Xn{k}, b(k), b(k)/se(k)); end
        if FM{f, 4}, P(' | break %s', char(db.dates(tb))); end
        if FM{f, 2} == 1   % DOLS(2,2) on the competitiveness level
            [bd, sed] = dols(y, rer, tt, FM{f, 3}, r, SM{s, 3}, dum); P(' | DOLS gamma %+.4f (NW t %+.2f)', bd, sed);
        end
        P('\n');
        if s == 1   % the block-sample fit is the candidate target (history: the trend runs; the projection would freeze it, spec section T2)
            if FM{f, 2} == 1, O = w + b(1) + b(2)*rer; else, O = w + b(1) + gam0*rer; end
            if FM{f, 3}, O = O + b(2 + (FM{f, 2} == 1))*tt; end
            if FM{f, 4}, O = O + b(3 + (FM{f, 2} == 1))*max(tt - tt(tb), 0); end
            FIT(f) = struct('b', b, 'O', O, 'adf', a4, 'tb', tb);
        end
    end
end
% total exports, for comparison with the reference's 0.3928 (data/pac_blocks/results_trade_relprice_xm.txt XT1) and the families' -0.54..-1.27
P('\n  A5 TOTAL exports (log AU_X - AU_WDR_L), gamma free, with and without the trend (diagnostic; resource exports follow mining capacity)\n');
yt = log(g('AU_X')) - w;
for tr = [false true]
    r = SM{1, 2}; [b, se, e, Xn] = lrfit(yt, rer, tt, gam0, 1, tr, false, r, true, dum);
    P('    block T %3d | ADF(4) %+.2f |', numel(r), adft(e, 4)); for k = 1:numel(Xn), P(' %s %+.4f (NW t %+.2f)', Xn{k}, b(k), b(k)/se(k)); end; P('\n');
end

% ---------------------------------------------------------------- PART B: the speed on each target, row 1.7b's frame; PART C: au_x_us free
P('\n=== PART B (au_x_us on the left at %.3f) and PART C (au_x_us FREE): dlog X_NR - g = ec*(O - x)(-1) + L1*(dlog X_NR(-1) - g) + do*(dO - g) [+ us*AU_YHAT_US/100/(1-w)]\n', xus0);
P('    no constant (row 1.7b); OLS t and NW(4) t; the "+c" line adds a constant (robustness: on history world demand does not grow at au_g_x)\n');
TG = {'B0 live AU_X_NR_O (the record)', g('AU_X_NR_O')};
for f = 1:numel(FIT), TG(end+1, :) = {sprintf('B-%s', FM{f, 1}(1:2)), FIT(f).O}; end %#ok<AGROW>
for k = 1:size(TG, 1)
    for md = {'lhs', 'free', 'lhs+c'}
        P('  %-34s %-6s', TG{k, 1}, md{1});
        for s = 1:size(SM, 1)
            r = SM{s, 2}; if SM{s, 3}, r = r(~cv); end
            [b, so, sn, nk] = ecm17b(x, TG{k, 2}, yus, xus0, gx, wres, r, strcmp(md{1}, 'free'), lag, dif, contains(md{1}, '+c'));
            P(' | %s: ec %+.4f (t %+.2f/NW %+.2f) L1 %+.3f (t %+.2f) do %+.3f (t %+.2f)', SM{s, 1}(1:min(9, end)), b(1), b(1)/so(1), b(1)/sn(1), b(2), b(2)/so(2), b(3), b(3)/so(3));
            if strcmp(md{1}, 'free'), P(' us %+.4f (t %+.2f/NW %+.2f)', b(4), b(4)/so(4), b(4)/sn(4)); end
            P(' n %d', nk);
        end
        P('\n');
    end
end

% ---------------------------------------------------------------- PART D: a price term in resource exports, the resource host's frame
P('\n=== PART D: dlog X_RES - dO(-1) = a*(dO - dO(-1)) + ecm*GAP(-1) + c*dP(-k), on AU_X_RES_O_EST (exports.m:127-144), no constant; OLS t / NW(4) t\n');
CD = {'PRIMARY dRER (AU_RER_PQ_GAP)', dif(rer), 0; 'dRER(-1)', dif(rer), 1; 'dRTWI ((S_GAP+S_BAR)/100)', dif((g('AU_S_GAP') + g('AU_S_BAR'))/100), 0; ...
      'dRTWI(-1)', dif((g('AU_S_GAP') + g('AU_S_BAR'))/100), 1; 'dPCOM_AUD', dif(g('AU_PCOM_AUD_L')), 0; 'dPCOM_AUD(-1)', dif(g('AU_PCOM_AUD_L')), 1};
SD = {'block range (the host''s)', rows; 'ex 2020-21', rows(~cv); 'to 2019Q4', SM{3, 2}};   % the host is estimated on the whole range (exports.m:138)
for s = 1:size(SD, 1)
    for c = 1:size(CD, 1)
        z = CD{c, 2}; for L = 1:CD{c, 3}, z = lag(z); end
        [b, so, sn, nk] = reshost(g, SD{s, 2}, z, lag, dif);
        P('  %-26s %-28s c %+.4f (t %+.2f/NW %+.2f) | a %.4f ecm %.4f | n %d\n', SD{s, 1}, CD{c, 1}, b(3), b(3)/so(3), b(3)/sn(3), b(1), b(2), nk);
    end
end

% ---------------------------------------------------------------- PART E: the decomposition the disclosure would carry
sh = [g('AU_X_NR') g('AU_X_RES') g('AU_X_AG')]; sh = sh(i1, :)/sum(sh(i1, :));
P('\n=== PART E: launch volume shares (%s, of the sum of the three): non-resource %.3f, resource %.3f, farm %.3f\n', char(db.dates(i1)), sh);
P('    long-run total-export elasticity to the competitiveness level = share_NR x gamma: live %.3f x %.4f = %.3f; A2 (block fit) %.3f x %.4f = %.3f\n', ...
  sh(1), gam0, sh(1)*gam0, sh(1), FIT(3).b(2), sh(1)*FIT(3).b(2));
P('TR EXPORTS T0: DONE\n');
end

% ================================================================= helpers
function [b, se, e, Xn, tb] = lrfit(y, rer, tt, gam0, gfree, trend, brk, r, dumq, dum)
% columns: c, [gamma], [trend], [trend break], then (not returned) one dummy per COVID quarter
X = ones(numel(r), 1); Xn = {'c'}; yy = y(r); tb = NaN;
if gfree, X = [X rer(r)]; Xn{end+1} = 'gamma'; else, yy = yy - gam0*rer(r); end
if trend, X = [X tt(r)]; Xn{end+1} = 'trend/100q'; end
if brk   % the break date minimising the SSR, trimmed 15 % at each end (Gregory-Hansen's grid)
    m = numel(r); best = inf; D = []; if dumq, D = dum(r); end
    for j = round(0.15*m):round(0.85*m)
        Xb = [X max(tt(r) - tt(r(j)), 0) D]; bb = Xb\yy; ss = sum((yy - Xb*bb).^2); if ss < best, best = ss; jb = j; end
    end
    tb = r(jb); X = [X max(tt(r) - tt(tb), 0)]; Xn{end+1} = 'trend break';
end
nr = size(X, 2); if dumq, X = [X dum(r)]; end
assert(all(isfinite(yy)) && all(isfinite(X(:))), 'lrfit: a non-finite input inside the sample');
[b, se, e] = nwols(yy, X, 8); b = b(1:nr); se = se(1:nr);
end
function [bd, td] = dols(y, rer, tt, trend, r, dumq, dum)
n = numel(y); dX = [nan; diff(rer)]; Z = [ones(n, 1) rer];
if trend, Z = [Z tt]; end
for k = -2:2, Z = [Z shiftk(dX, k)]; end %#ok<AGROW>
if dumq, Z = [Z nan(n, 8)]; Z(r, end-7:end) = dum(r); end
ok = r(all(isfinite([y(r) Z(r, :)]), 2)); [b, se] = nwols(y(ok), Z(ok, :), 8); bd = b(2); td = b(2)/se(2);
end
function [b, so, sn, nk] = ecm17b(x, O, yus, xus0, gx, wres, r, usfree, lag, dif, cons)
if nargin < 11, cons = false; end
dx = dif(x) - gx; gap = O - x; do = dif(O) - gx; usr = (yus/100)/(1 - wres);
yv = dx - (~usfree)*xus0*usr; X = [lag(gap) lag(dx) do];
if usfree, X = [X usr]; end
if cons, X = [X ones(size(x))]; end
k = r(all(isfinite([yv(r) X(r, :)]), 2)); nk = numel(k);
b = X(k, :)\yv(k); e = yv(k) - X(k, :)*b; so = sqrt(diag(((e'*e)/(nk - size(X, 2)))*inv(X(k, :)'*X(k, :)))); %#ok<MINV>
[~, sn] = nwols(yv(k), X(k, :), 4);
end
function [b, so, sn, nk] = reshost(g, r, z, lag, dif)
ro = g('AU_X_RES_O_EST'); xr = log(g('AU_X_RES')); dro = dif(ro); yv = dif(xr) - lag(dro); X = [dro - lag(dro), lag(ro - xr)];
if ~isempty(z), X = [X z]; end
k = r(all(isfinite([yv(r) X(r, :)]), 2)); nk = numel(k);
b = X(k, :)\yv(k); e = yv(k) - X(k, :)*b; so = sqrt(diag(((e'*e)/(nk - size(X, 2)))*inv(X(k, :)'*X(k, :)))); %#ok<MINV>
[~, sn] = nwols(yv(k), X(k, :), 4);
end
function say(fid, varargin), fprintf(fid, varargin{:}); fprintf(varargin{:}); end
function v = col(db, nm), v = db.(nm).data; v = v(:); end
function Z = shiftk(X, k), n = size(X, 1); Z = nan(size(X)); if k >= 0, Z(k+1:end, :) = X(1:n-k, :); else, Z(1:n+k, :) = X(1-k:end, :); end, end
function [b, se, e] = nwols(y, X, L)
b = X\y; e = y - X*b; Xe = X.*e; S = Xe'*Xe;
for l = 1:L, G = Xe(l+1:end, :)'*Xe(1:end-l, :); S = S + (1 - l/(L+1))*(G + G'); end
V = pinv(X'*X)*S*pinv(X'*X); se = sqrt(diag(V));
end
function t = adft(e, p)
de = diff(e); T = numel(de); Y = de(p+1:end); X = e(p+1:end-1);
for k = 1:p, X = [X de(p+1-k:T-k)]; end %#ok<AGROW>
b = X\Y; u = Y - X*b; s2 = (u'*u)/(numel(Y) - size(X, 2)); V = s2*pinv(X'*X); t = b(1)/sqrt(V(1, 1));
end
