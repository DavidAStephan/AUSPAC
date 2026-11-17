function ih_target_t0()
% ih_target_t0 -- programme CO, row IHR (2026-11-16 night; the principal: "re-open the dwellings investment volume equation reponse"). DATA TIER 0,
% no model change. Does Australian data carry a long-run relation between dwelling investment and a real lending rate / user cost and a relative
% house price, in the FORM the reference models' targets take? FR-BDF 2026 eq. 36: ih - scale = g0 + g1(pIH - pC) + g2(pSH - pC) + g3*(real household
% lending rate, level). ECB-BASE eq. 15-18: ih - y = b0 + b1*log(user cost) + b2*(house price over the residential-investment deflator) + trend.
% Static OLS and DOLS(2 leads and lags) with Newey-West(8) standard errors, and the residual's ADF(4) t (Engle-Granger; read against about -3.7 to
% -4.5 for two to four regressors, not the Dickey-Fuller table). Samples: 1995Q1 on without 2020Q1-2021Q4 (the block's), full, to 2019Q4.
%   cd auspac/blocks; matlab -batch "addpath('<abs path to tools>'); ih_target_t0"      Last console line: IH TARGET T0: DONE
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', 'evidence', 'ih'); if ~isfolder(evdir), mkdir(evdir); end
fid = fopen(fullfile(evdir, 'ih_target_t0.txt'), 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});
assert(isfile(fullfile(pwd, 'h2a_pick.m')) && isfile(fullfile(pwd, 'dwelling.m')), 'ih_target_t0: run with CWD = auspac/blocks');
aus = fullfile(pwd, '..'); repo = fullfile(pwd, '..', '..'); addpath(aus);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db = dseries(tmp); n = db.nobs; g = @(nm) col(db, nm);
[st, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
P('ih_target_t0   run %s\nmodel_facts --stamp (status %d): %s\n', char(datetime('now')), st, strtrim(txt));
need = {'AU_IH','AU_YER','AU_ELS_L','AU_IH_O','AU_I_LH','AU_PIBAR','AU_PQ','AU_P_IH_L','AU_P_C_L','AU_KH','AU_POP_L','AU_HH_DIR','AU_I10Y_GAP','AU_I_GAP','AU_PI_GAP'};
for k = 1:numel(need), assert(ismember(need{k}, db.name), 'ih_target_t0: dbase_updated lacks %s', need{k}); end
d1 = sscanf(char(db.dates(1)), '%dQ%d'); kq = d1(1)*4 + d1(2) - 1 + (0:n-1)';
% the established house price (data/house_price_q.csv, joined on the date), real at the CPI
ph_T = auspac_cut(readtable(fullfile(repo, 'data', 'house_price_q.csv')), 'house_price_q.csv'); ph_d = datetime(ph_T.date);
ph_q = year(ph_d)*4 + floor((month(ph_d)-1)/3); ph_v = log(ph_T.ph_spliced(:)); ph_al = nan(n, 1);
for t = 1:n, j = find(ph_q == kq(t), 1); if ~isempty(j), ph_al(t) = ph_v(j); end, end
% the survey expectation of inflation, % p.a. (data/real_rate_q.csv), carried forward over the half-yearly gaps
rq = auspac_cut(readtable(fullfile(repo, 'data', 'real_rate_q.csv'), 'TextType', 'string'), 'real_rate_q.csv');
rq_k = str2double(extractBefore(rq.date, 'Q'))*4 + str2double(extractAfter(rq.date, 'Q')) - 1;
ex = arrayfun(@(k) h2a_pick(rq.exp2y, rq_k, k), kq); for t = 2:n, if ~isfinite(ex(t)) && isfinite(ex(t-1)), ex(t) = ex(t-1); end, end
lih = log(g('AU_IH')); ly = log(g('AU_YER')); lyh = log(g('AU_HH_DIR'));
pc = g('AU_P_C_L')/100; pih = g('AU_P_IH_L')/100;      % percent-class log levels -> fraction (the /100 bridge)
psh = ph_al - log(g('AU_PQ'));                           % log real established house price (CPI)
rpn = pih - pc;                                          % new-dwelling price relative to consumption (FR-BDF g1)
rph = psh - rpn;                                         % established house price over the dwelling-investment deflator (ECB-BASE rp_H), up to a constant
ilh = 4*g('AU_I_LH');                                    % housing lending rate, % p.a. (the dbase carries %/q)
rr  = (ilh - ex)/100;                                    % real housing lending rate, fraction p.a., survey-deflated
rrb = (ilh - 4*g('AU_PIBAR'))/100;                       % the same on the model's perceived trend inflation
uc  = 0.034 + 0.02 + rr;                                 % ECB-BASE's user cost without the expected relative price growth: 0.034 + depreciation (2 % p.a.) + real rate
dph = [nan(4,1); psh(5:end) - psh(1:end-4)]; edp = filt1(dph, 0.9);   % smoothed four-quarter real house price growth (the expected capital gain)
ucg = uc - 0.4*edp;                                      % ECB-BASE's ownership form: less 0.4 x expected relative price growth
P('Units: rates are fractions p.a. (AU_I_LH is %%/q in the dbase: x4, then /100); prices are log levels (percent-class /100).\n');
P('Launch values: real lending rate %.4f, user cost %.4f, house price over the investment deflator (log, arbitrary constant) %.4f\n', rr(find(isfinite(rr),1,'last')), uc(find(isfinite(uc),1,'last')), rph(find(isfinite(rph),1,'last')));
tt = (1:n)'/100;
t_all = (find(kq == 1995*4):n)'; cv = kq(t_all) >= 2020*4 & kq(t_all) <= 2021*4 + 3;
SM = {'ex 2020-21', t_all(~cv); 'full', t_all; 'to 2019Q4', t_all(kq(t_all) <= 2019*4 + 3)};
% forms: {label, dependent, regressors, names}
FM = {'F1 FR-BDF 2026 form, scale = household disposable income', lih - lyh, [rpn psh rr], {'pIH-pC', 'pSH-pC', 'real lending rate'};
      'F2 FR-BDF 2026 form, scale = GDP',                          lih - ly,  [rpn psh rr], {'pIH-pC', 'pSH-pC', 'real lending rate'};
      'F3 FR-BDF form, scale = the model''s trend target AU_IH_O',  lih - g('AU_IH_O'), [rpn psh rr], {'pIH-pC', 'pSH-pC', 'real lending rate'};
      'E1 ECB-BASE form, scale = GDP, log user cost, trend',       lih - ly,  [log(max(uc, 1e-4)) rph tt], {'log user cost', 'house price / inv. deflator', 'trend (per 100 q)'};
      'E2 ECB-BASE form, user cost in level',                      lih - ly,  [uc rph tt], {'user cost (level)', 'house price / inv. deflator', 'trend (per 100 q)'};
      'E3 ECB-BASE form, user cost less 0.4 x expected capital gain', lih - ly, [ucg rph tt], {'user cost net of gain', 'house price / inv. deflator', 'trend (per 100 q)'};
      'M1 the model''s target gap on the two terms alone',          lih - g('AU_IH_O'), [rr rph], {'real lending rate', 'house price / inv. deflator'};
      'M2 the model''s target gap on the real rate alone',          lih - g('AU_IH_O'), rr, {'real lending rate'};
      'M3 as M1 on the trend-inflation real rate',                 lih - g('AU_IH_O'), [rrb rph], {'real lending rate (trend infl.)', 'house price / inv. deflator'}};
for f = 1:size(FM, 1)
    P('\n=== %s\n', FM{f, 1});
    for s = 1:size(SM, 1)
        y = FM{f, 2}; X = FM{f, 3}; rows = SM{s, 2}; ok = rows(all(isfinite([y(rows) X(rows, :)]), 2));
        [b, se, e] = nwols(y(ok), [ones(numel(ok), 1) X(ok, :)], 8); adf = adft(e, 4);
        % DOLS: two leads and lags of the first differences of the regressors (rows must be consecutive enough: use the frame, then the sample mask)
        dX = [nan(1, size(X, 2)); diff(X)]; Z = X;
        for k = -2:2, Z = [Z shiftk(dX, k)]; end %#ok<AGROW>
        okd = rows(all(isfinite([y(rows) Z(rows, :)]), 2)); [bd, sed] = nwols(y(okd), [ones(numel(okd), 1) Z(okd, :)], 8);
        P('  %-11s T %3d | residual ADF(4) t %+.2f | sd of residual %.3f\n', SM{s, 1}, numel(ok), adf, std(e));
        for r = 1:size(X, 2)
            P('      %-34s OLS %+9.4f (NW t %+6.2f) | DOLS %+9.4f (NW t %+6.2f)\n', FM{f, 4}{r}, b(r+1), b(r+1)/se(r+1), bd(r+1), bd(r+1)/sed(r+1));
        end
    end
end
% ---- Part 2: does the host correct FASTER to a target in the reference form? Single-equation ECM by OLS (indicative: the PAC expectation term is
% left out, so this is not the block's concentrated NLS; the comparison across targets on the same rows is the read).
%   dlog IH = c + lam*(target - log IH)(-1) + phi*dlog IH(-1) + a_c*DLN_PH(-1) + a_y*d(Y_GAP) + pop growth (coefficient 1 imposed, as the host) + e
P('\n=== PART 2: the error-correction speed on four targets (OLS ECM, Newey-West(4) t; rows 1996Q2 on)\n');
hat = g('AU_IH_HAT'); O = g('AU_IH_O'); dl = [nan; diff(lih)]; dpop = [nan; diff(g('AU_POP_L'))]; dyg = [nan; diff(g('AU_Y_GAP'))];
phg = psh; okp = isfinite(phg); bb = [ones(sum(okp),1) find(okp)]\phg(okp); phgap = phg - (bb(1) + bb(2)*(1:n)'); dph1 = [nan; diff(phgap)];
lag = @(x) [nan; x(1:end-1)];
fitT = @(X, rows) fitted(lih - ly, X, rows) + ly;       % a fitted target in the level of log IH
TG = {'T0 the model''s target (trend + cyclical state)', O + hat;
      'T1 E1 fitted on the sample (log user cost, house price / deflator, trend)', [];
      'T2 E2 fitted on the sample (user cost level)', [];
      'T3 trend only (AU_IH_O)', O};
XE = {[], [log(max(uc,1e-4)) rph tt], [uc rph tt], []};
for s = 1:size(SM, 1)
    rows = SM{s, 2}; P('  -- %s\n', SM{s, 1});
    for k = 1:size(TG, 1)
        tg = TG{k, 2}; if isempty(tg), tg = fitT(XE{k}, rows); end
        z = lag(tg - lih); y = dl - dpop; Z = [ones(n,1) z lag(dl) lag(dph1) dyg];
        ok = rows(all(isfinite([y(rows) Z(rows,:)]), 2)); [b, se, e] = nwols(y(ok), Z(ok,:), 4);
        P('     %-72s T %3d | EC %+.4f (t %+5.2f) | lag %+.3f (t %+5.2f) | house-price growth %+.3f (t %+5.2f) | d(Y gap) %+.3f (t %+5.2f) | s.e.e. %.4f\n', TG{k,1}, numel(ok), b(2), b(2)/se(2), b(3), b(3)/se(3), b(4), b(4)/se(4), b(5), b(5)/se(5), std(e));
    end
end
% ---- Part 3: the rate directly in the short run (FR-BDF's expectation rule loads the rate gap): add the lagged real lending rate gap to T0's ECM
P('\n=== PART 3: T0''s ECM plus the lagged real housing lending rate (fraction p.a., less its sample mean) and its change\n');
for s = 1:size(SM, 1)
    rows = SM{s, 2}; z = lag(O + hat - lih); y = dl - dpop; rrm = rr - mean(rr(rows), 'omitnan'); cg = (4*g('AU_I_GAP'))/100;
    for v = {'real lending rate(-1)', lag(rrm); 'change in lending rate(-1), pp/100', lag([nan; diff(ilh)])/100; 'cash-rate gap(-1), p.a.', lag(cg); 'real cash-rate gap(-1), p.a.', lag(4*(g('AU_I_GAP') - g('AU_PI_GAP'))/100)}'
        Z = [ones(n,1) z lag(dl) lag(dph1) dyg v{2}]; ok = rows(all(isfinite([y(rows) Z(rows,:)]), 2)); [b, se] = nwols(y(ok), Z(ok,:), 4);
        P('  %-11s %-36s T %3d | coef %+.4f (t %+5.2f) | EC %+.4f (t %+5.2f) | house-price growth %+.3f (t %+5.2f)\n', SM{s,1}, v{1}, numel(ok), b(6), b(6)/se(6), b(2), b(2)/se(2), b(4), b(4)/se(4));
    end
end
% ---- Part 4: the candidate row's own target. The companion's real-rate pair re-calibrated so that its long run carries E2's user-cost coefficient
% (a_i = (4/100)*b_uc*(1 - rho), a_pi = -a_i), and the house-price level leg at E2's coefficient; the speed on each, same ECM as Part 2.
P('\n=== PART 4: the candidate target (companion real-rate pair at the user-cost estimate; house price over the investment deflator at its estimate)\n');
rho_h = 0.699; ai0 = -0.004966; api0 = 0.003132; rowsB = SM{1, 2};
okb = rowsB(all(isfinite([lih(rowsB) - ly(rowsB), uc(rowsB), rph(rowsB)]), 2)); bE2 = [ones(numel(okb),1) uc(okb) rph(okb) tt(okb)]\(lih(okb) - ly(okb));
ai1 = (4/100)*bE2(2)*(1 - rho_h); api1 = -ai1; P('  E2 on the block sample: user cost %+.4f, house price / deflator %+.4f -> companion pair a_i %+.6f, a_pi %+.6f (ported %+.6f, %+.6f)\n', bE2(2), bE2(3), ai1, api1, ai0, api0);
ig = g('AU_I_GAP'); pg = g('AU_PI_GAP'); dH = zeros(n, 1);
for t = 2:n, x = 0; if isfinite(ig(t-1)), x = x + (ai1 - ai0)*ig(t-1); end, if isfinite(pg(t-1)), x = x + (api1 - api0)*pg(t-1); end, dH(t) = rho_h*dH(t-1) + x; end
hatn = hat + dH; rphc = rph - mean(rph(okb));
TG4 = {'T0 the model''s target (ported pair)', O + hat; 'T5 trend + companion with the re-calibrated pair', O + hatn; 'T6 = T5 + house-price level leg', O + hatn + bE2(3)*rphc; 'T7 = T0 + house-price level leg only', O + hat + bE2(3)*rphc};
for s = 1:size(SM, 1)
    rows = SM{s, 2}; P('  -- %s\n', SM{s, 1});
    for k = 1:size(TG4, 1)
        z = lag(TG4{k, 2} - lih); y = dl - dpop; Z = [ones(n,1) z lag(dl) lag(dph1) dyg];
        ok = rows(all(isfinite([y(rows) Z(rows,:)]), 2)); [b, se, e] = nwols(y(ok), Z(ok,:), 4);
        P('     %-52s T %3d | EC %+.4f (t %+5.2f) | lag %+.3f (t %+5.2f) | house-price growth %+.3f (t %+5.2f) | s.e.e. %.4f | sd of the gap %.3f\n', TG4{k,1}, numel(ok), b(2), b(2)/se(2), b(3), b(3)/se(3), b(4), b(4)/se(4), std(e), std(z(ok)));
    end
end
% ---- Part 5: is there a stock-rebuilding channel? The model's ECM plus the LEVEL of the real house price (de-trended, the model's AU_PH_GAP object),
% the de-trended house price over the investment deflator, and the dwelling stock per head (de-trended): a level term with a positive price
% coefficient or a negative stock coefficient means building runs above trend while houses are dear or scarce.
P('\n=== PART 5: level terms beside the model''s target gap (each de-trended on 1995Q1 on; coefficient is per quarter, divide by the EC speed for a target loading)\n');
dtr = @(x) x - [ones(n,1) (1:n)']*([ones(numel(t_all),1) t_all]\x(t_all));
okr = t_all(isfinite(rph(t_all))); rphd = nan(n,1); bb2 = [ones(numel(okr),1) okr]\rph(okr); rphd(:) = rph - (bb2(1) + bb2(2)*(1:n)');
khp = log(g('AU_KH')) - g('AU_POP_L'); okk = t_all(isfinite(khp(t_all))); bb3 = [ones(numel(okk),1) okk]\khp(okk); khpd = khp - (bb3(1) + bb3(2)*(1:n)');
for s = 1:size(SM, 1)
    rows = SM{s, 2}; z = lag(O + hat - lih); y = dl - dpop;
    for v = {'real house price gap(-1)', lag(phgap); 'house price / inv. deflator, de-trended (-1)', lag(rphd); 'dwelling stock per head, de-trended (-1)', lag(khpd); 'price gap and stock per head (-1), jointly', [lag(phgap) lag(khpd)]}'
        Z = [ones(n,1) z lag(dl) lag(dph1) dyg v{2}]; ok = rows(all(isfinite([y(rows) Z(rows,:)]), 2)); [b, se] = nwols(y(ok), Z(ok,:), 4); k = size(v{2}, 2);
        P('  %-11s %-46s T %3d | coef %s | EC %+.4f (t %+5.2f) | house-price growth %+.3f (t %+5.2f)\n', SM{s,1}, v{1}, numel(ok), sprintf('%+.4f (t %+5.2f) ', [b(6:5+k)'; (b(6:5+k)./se(6:5+k))']), b(2), b(2)/se(2), b(4), b(4)/se(4));
    end
end
% the size a coefficient implies: a sustained +1 pp (0.01) real lending rate
P('\nReading a semi-elasticity: the long-run effect on dwelling investment of a sustained +1 pp real lending rate is 0.01 x the level coefficient (x100 for %%);\n');
P('for the log user cost at the launch user cost u it is coefficient x 0.01/u. Reference values: FR-BDF 2019 -0.071 on log user cost; FR-BDF 2026 -11.6 on the level\n');
P('(units not stated in the paper); ECB-BASE -0.16 on log user cost, +1.06 on the house price over the investment deflator.\n');
P('IH TARGET T0: DONE\n');
end

function say(fid, varargin), fprintf(fid, varargin{:}); fprintf(varargin{:}); end
function f = fitted(y, X, rows), ok = rows(all(isfinite([y(rows) X(rows,:)]), 2)); b = [ones(numel(ok),1) X(ok,:)]\y(ok); f = [ones(size(X,1),1) X]*b; end
function v = col(db, nm), v = db.(nm).data; v = v(:); end
function y = filt1(x, rho), y = nan(size(x)); i0 = find(isfinite(x), 1); y(i0) = x(i0); for t = i0+1:numel(x), if isfinite(x(t)), y(t) = rho*y(t-1) + (1-rho)*x(t); else, y(t) = y(t-1); end, end, end
function Z = shiftk(X, k), n = size(X, 1); Z = nan(size(X)); if k >= 0, Z(k+1:end, :) = X(1:n-k, :); else, Z(1:n+k, :) = X(1-k:end, :); end, end
function [b, se, e] = nwols(y, X, L)
b = X\y; e = y - X*b; T = numel(y); Xe = X.*e; S = Xe'*Xe;
for l = 1:L, G = Xe(l+1:end, :)'*Xe(1:end-l, :); S = S + (1 - l/(L+1))*(G + G'); end
V = pinv(X'*X)*S*pinv(X'*X); se = sqrt(diag(V));
end
function t = adft(e, p)
de = diff(e); T = numel(de); Y = de(p+1:end); X = e(p+1:end-1);
for k = 1:p, X = [X de(p+1-k:T-k)]; end %#ok<AGROW>
b = X\Y; u = Y - X*b; s2 = (u'*u)/(numel(Y) - size(X, 2)); V = s2*pinv(X'*X); t = b(1)/sqrt(V(1, 1));
end
