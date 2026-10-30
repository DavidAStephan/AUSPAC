function bc2r_tier0(out)
% bc2r_tier0 -- Programme BC, row BC2.R design question (principal 2026-10-31: does rent demand/supply set house prices?). DATA TIER 0
% in the dwelling/prices blocks' frame (auspac/data/dbase_updated.mat), no model change. Pre-registered in PREREG_BC2R.md.
% Part A: house prices (AU_DLN_PH) on the live law's regressors + the real rent level (H1) / price-to-rent EC (H2).
% Part B: rents on persons-per-dwelling levels (B1 EC) and a 4q average of its growth (B2). OLS with Newey-West(4) t.
% Token 'BC2R TIER0: DONE'.
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
cd(fullfile(R, 'blocks'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
db = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
need = {'AU_DLN_PH','AU_PH_GAP','AU_PH_EQ','AU_Y_GAP','AU_I_GAP','AU_PI_GAP','AU_HD_GAP','AU_PI_AU_RENT','AU_PIBAR','AU_PI_Q_DW','AU_PQ','AU_POP_L','AU_KH'};
for i = 1:numel(need), assert(ismember(need{i}, db.name), 'bc2r: %s not in dbase_updated', need{i}); end
d1 = db.dates(1); N = numel(db.AU_PQ.data);
rent = db.AU_PI_AU_RENT.data; f = find(isfinite(rent), 1);            % cumulate ABS CPI rent inflation (%/q) to a log level
lr = nan(N, 1); lr(f) = 0; for t = f+1:N, lr(t) = lr(t-1) + rent(t)/100; end
rre = lr - log(db.AU_PQ.data);                                          % log REAL rent
ppd = (db.AU_POP_L.data - log(db.AU_KH.data))*100;                      % persons per dwelling, 100 log
phg = db.AU_PH_GAP.data; ok = isfinite(phg) & isfinite(rre) & isfinite(ppd); ix = (1:N)';
dt = @(x) x - [ones(N,1) ix]*([ones(sum(ok),1) ix(ok)] \ x(ok));       % de-trend on the house-price window (dwelling.m's idiom)
rg = dt(rre); pg = dt(ppd); pr = phg - rg;
mk = @(v, n) dseries(v, d1, n);
S.RENT_GAP = mk(rg, 'RENT_GAP'); S.PPD_DEV = mk(pg, 'PPD_DEV'); S.PR = mk(pr, 'PR');
S.RR = (db.AU_I_GAP - db.AU_PI_GAP)/100; dpp = mk([NaN; diff(ppd)], 'dppd');
S.DPP4 = (dpp + dpp.lag(1) + dpp.lag(2) + dpp.lag(3))/4;
okr = find(isfinite(db.AU_DLN_PH.data) & ok & isfinite(db.AU_PI_Q_DW.data));
rng = max(db.dates(okr(1)) + 4, dates('1995Q1')):db.dates(okr(end)); NR = numel(db.AU_PQ(rng).data);   % numel(dates range) is 1
yr = str2double(extractBefore(string(rng.strings), 'Q')); yr = yr(:);
p('BC2R TIER0 (data, dbase_updated) | %s | %s..%s, n %d\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), char(rng(1)), char(rng(end)), NR);
p('real rent drift %+.4f %%/q, real house price window as dwelling.m; sd RENT_GAP %.4f, PH_GAP %.4f, PR %.4f, PPD_DEV %.3f\n\n', ...
  100*[0 1]*([ones(sum(ok),1) ix(ok)] \ rre(ok)), std(rg(ok)), std(phg(ok)), std(pr(ok)), std(pg(ok)));
L = @(x, k) x(rng - k).data;
yA = L(db.AU_DLN_PH, 0);
XA0 = {'const', ones(NR,1); 'DLN_PH(-1)', L(db.AU_DLN_PH,1); 'Y_GAP(-1)', L(db.AU_Y_GAP,1); 'rr(-1)', L(S.RR,1); ...
       'PH_GAP(-1)', L(db.AU_PH_GAP,1); 'PH_EQ(-1)', L(db.AU_PH_EQ,1); 'HD_GAP(-1)', L(db.AU_HD_GAP,1)};
XA1 = [XA0; {'RENT_GAP(-1)', L(S.RENT_GAP,1)}];
XA2 = XA0; XA2(5, :) = {'PR(-1)', L(S.PR,1)};
yB = L(db.AU_PI_AU_RENT,0) - L(db.AU_PIBAR,0);
XB0 = {'const', ones(NR,1); 'y(-1)', L(db.AU_PI_AU_RENT,1) - L(db.AU_PIBAR,1); 'PI_Q_DW', L(db.AU_PI_Q_DW,0)};
XB1 = [XB0; {'RENT_GAP(-1)', L(S.RENT_GAP,1); 'PPD_DEV(-1)', L(S.PPD_DEV,1)}];
XB2 = [XB0; {'DPP4(-1)', L(S.DPP4,1)}];
MOD = {'A', 'H0 live regressors', yA, XA0; 'A', 'H1 + RENT_GAP', yA, XA1; 'A', 'H2 PR replaces PH_GAP', yA, XA2; ...
       'B', 'B0 = BC2 M1', yB, XB0; 'B', 'B1 + RENT_GAP + PPD_DEV', yB, XB1; 'B', 'B2 + 4q avg d ppd', yB, XB2};
for cs = {{'full sample', true(NR,1)}, {'ex-2020-21', ~(yr == 2020 | yr == 2021)}}
    m = cs{1}{2}; p('================ %s ================\n', cs{1}{1});
    for k = 1:size(MOD, 1)
        if k == 1, p('-- PART A: house prices, y = AU_DLN_PH --\n'); elseif k == 4, p('-- PART B: rents, y = CPI rent inflation - PIBAR --\n'); end
        Y = MOD{k,3}; X = cell2mat(MOD{k,4}(:,2)'); nm = MOD{k,4}(:,1);
        kk = isfinite(Y) & all(isfinite(X), 2) & m; Yk = Y(kk); Xk = X(kk,:); n = numel(Yk); kp = size(Xk,2);
        b = Xk \ Yk; r = Yk - Xk*b; Q = inv(Xk'*Xk);
        S0 = (Xk.*r)'*(Xk.*r); for l = 1:4, w = 1 - l/5; G = (Xk(l+1:end,:).*r(l+1:end))'*(Xk(1:end-l,:).*r(1:end-l)); S0 = S0 + w*(G + G'); end
        tnw = b./sqrt(diag(Q*S0*Q)*n/(n-kp)); tols = b./sqrt(diag(Q)*(r'*r)/(n-kp));
        p('  %-26s n %3d  SSR %.5f  BIC %9.3f\n', MOD{k,2}, n, r'*r, n*log(r'*r/n) + kp*log(n));
        for j = 2:kp, p('      %-14s %+10.5f  t_NW %6.2f  (t_OLS %6.2f)\n', nm{j}, b(j), tnw(j), tols(j)); end
    end
    p('\n');
end
p('BC2R TIER0: DONE\n');
end
