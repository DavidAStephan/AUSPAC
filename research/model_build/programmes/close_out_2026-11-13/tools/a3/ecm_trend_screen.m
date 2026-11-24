% ecm_trend_screen -- TIER 0 SCREEN (2026-11-21; the principal: "this kinked trend, could we use a similar type (with different kink) in other
% model equations?" ... "yes try it across all ECM first before landing the BI row"). For EVERY error-correction equation of the joint model:
% the gap its speed multiplies, built from the data base the baseline launches from exactly as the equation writes it; whether that gap trends on
% history; and the speed b in  y = c + rho y(-1) [+ sr terms] + b gap(-1) [+ g1 t + g2 kink] + e  with no trend, a linear trend, a linear trend
% plus a trend that stops at a kink (2008Q3; 2011Q3; the best-fitting date on a half-yearly grid 2000 to 2019). y is the equation's left-hand
% side in per cent a quarter; the deflator laws carry market value-added and import inflation as short-run terms, the hosts their own lag only.
% ⚠ A SCREEN: the hosts' own short-run and expectation terms are not in these fits, so b is not the block's estimate. It says WHERE a trend in
% the target changes the speed, not what the speed is. Newey-West (4 lags) t. No model change. ENV: ES_DB, ES_OBJ, ES_OUT.
db = dseries(getenv('ES_DB')); obj = jsondecode(fileread(getenv('ES_OBJ'))); fid = fopen(getenv('ES_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
pn = arrayfun(@(p) string(p.name), obj.param); pvv = arrayfun(@(p) p.value, obj.param); P = @(s) pvv(pn == s);
n = db.nobs; tr = (1:n)'; one = ones(n,1); L = @(x) [NaN; x(1:end-1)]; has = @(s) any(strcmp(db.name, s));
g = @(s) es_get(db, s); dl = @(s) [NaN; 100*diff(log(g(s)))];
T = P("au_piss_au") + es0(g('AU_PITAR_DEV')); piQ = dl('AU_PQ_NM'); piM = g('AU_PI_M'); ps = g('AU_P_STAR_L');
i94 = find(db.dates == dates('1994Q1'), 1); t0 = (max(i94, 3):n)';
% name | y | gap (target - level, per cent) | short-run columns | the model's speed parameter | class
E = {};
E(end+1,:) = {'consumption (AU_HH_COR)',        dl('AU_HH_COR'), 100*(g('AU_HH_TARGET') - log(g('AU_HH_COR'))), [], 'au_ecm_pac_consumption', 'CALIBRATED'};
E(end+1,:) = {'business inv, non-mining',       dl('AU_IB_NM'),  100*(g('AU_IB_NM_TARGET') - log(g('AU_IB_NM'))), [], 'au_ecm_pac_binv', 'ESTIMATED'};
E(end+1,:) = {'mining investment (AU_IB_M)',    dl('AU_IB_M'),   100*(g('AU_IB_M_O') - log(g('AU_IB_M'))), [], 'au_ecm_pac_mining', 'CALIBRATED'};
E(end+1,:) = {'dwelling investment (AU_IH)',    dl('AU_IH'),     100*(g('AU_IH_TARGET') - log(g('AU_IH'))), [], 'au_ecm_pac_ih', 'ESTIMATED'};
E(end+1,:) = {'hours (AU_L_MKT)',               dl('AU_L_MKT'),  100*(g('AU_L_TARGET') - log(g('AU_L_MKT'))), [], 'au_ecm_pac_l', 'CALIBRATED'};
E(end+1,:) = {'market VA price (AU_PQ_NM)',     piQ - T,         100*(g('AU_PQ_TARGET') - log(g('AU_PQ_NM'))), [], 'au_ecm_pac_pq', 'CALIBRATED'};
E(end+1,:) = {'wages (AU_W), on -AU_RW_L',      dl('AU_W') - T,  -100*g('AU_RW_L'), [], 'au_ecm_pac_w', 'CALIBRATED'};
E(end+1,:) = {'exports, non-resource',          dl('AU_X_NR'),   es_pct(g('AU_X_NR_GAP')), [], 'au_ecm_pac_x', 'ESTIMATED'};
E(end+1,:) = {'exports, farm',                  dl('AU_X_AG'),   es_pct(g('AU_X_AG_GAP')), [], 'au_ecm_xag', 'ESTIMATED'};
E(end+1,:) = {'exports, resource',              dl('AU_X_RES'),  es_pct(g('AU_X_RES_GAP')), [], 'au_ecm_xres', 'ESTIMATED'};
E(end+1,:) = {'imports (AU_M)',                 dl('AU_M'),      100*(g('AU_M_O') - log(g('AU_M'))), [], 'au_ecm_pac_m', 'ESTIMATED'};
E(end+1,:) = {'public consumption (AU_G)',      dl('AU_G'),      100*(g('AU_G_O') - log(g('AU_G'))), [], 'au_ecm_pac_g', 'PORTED'};
E(end+1,:) = {'public investment (AU_IG)',      dl('AU_IG'),     100*(g('AU_QN_G_TARGET') + P("au_ig_tar_const") - log(g('AU_IG'))), [], 'au_b_ig', 'ESTIMATED'};
E(end+1,:) = {'house prices (AU_DLN_PH)',       es_pct(g('AU_DLN_PH')), -es_pct(g('AU_PH_GAP') - g('AU_PH_EQ')), [], 'au_lambda_ph', 'ESTIMATED'};
sr = [piQ - T, piM - T];
E(end+1,:) = {'deflator: business investment',  g('AU_PI_IB') - T, g('AU_P_IB_STAR_L') - P("au_pib_wq")*ps - g('AU_P_IB_L'), sr, 'au_b_ecm_pib', 'ESTIMATED'};
E(end+1,:) = {'deflator: dwelling investment',  g('AU_PI_IH') - T, g('AU_P_IH_STAR_L') - P("au_pih_wq")*ps - g('AU_P_IH_L'), sr, 'au_b_ecm_pih', 'CALIBRATED'};
pcgap = g('AU_P_QNM_L')*(1 - P("au_pc_wn") - P("au_pc_wdw") - P("au_pc_wl")) + P("au_pc_wn")*(ps + g('AU_P_QG_L')) + P("au_pc_wdw")*(g('AU_P_QDW_LEVEL') + g('AU_PTREND_L')) ...
      + P("au_pc_wl")*(ps + g('AU_P_M_L')) - g('AU_P_C_L') - ps - P("au_pc_lvl0") + 100*P("au_gstpt_lr")*es0(g('AU_TAU_GST_GAP'));
E(end+1,:) = {'deflator: consumption',          g('AU_PI_C') - T,  pcgap, sr, 'au_b_ecm_pc', 'ESTIMATED'};
E(end+1,:) = {'deflator: non-energy imports',   g('AU_PI_M_NE') - T, g('AU_P_M_NE_STAR_L') - ps - g('AU_P_M_NE_L'), piQ - T, 'au_pmne_ecm', 'ESTIMATED'};
E(end+1,:) = {'deflator: resource exports',     g('AU_PI_XRES') - T, g('AU_P_XRES_STAR_L') - ps - g('AU_P_XRES_L'), [], 'au_pxr_ecm', 'ESTIMATED'};
E(end+1,:) = {'deflator: farm exports',         g('AU_PI_XAG') - T,  g('AU_P_XAG_STAR_L') - ps - g('AU_P_XAG_L'), [], 'au_pxa_ecm', 'ESTIMATED'};
E(end+1,:) = {'deflator: non-resource exports', g('AU_PI_XNR') - T,  g('AU_P_XNR_STAR_L') - ps - g('AU_P_XNR_L'), [], 'au_pxn_ecm', 'ESTIMATED'};
E(end+1,:) = {'CPI energy',                     g('AU_PI_AU_EN') - T, g('AU_P_EN_STAR_L') - (1 - P("au_en_omega"))*ps - g('AU_P_EN_L'), [], 'au_en_ecm', 'PORTED'};
E(end+1,:) = {'CPI food',                       g('AU_PI_AU_FOOD') - T, g('AU_P_FOOD_STAR_L') - ps - g('AU_P_FOOD_L'), [], 'au_food_ecm', 'PORTED'};
fprintf(fid, 'ECM TREND SCREEN | every error-correction equation | sample from 1994Q1 to %s | stamp %s\n', char(db.dates(end)), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'A SCREEN, not the blocks'' estimates: hosts carry their own lag only. b = the speed on gap(-1); NW(4) t in brackets; SSR cut = the fall in the residual sum of squares against the no-trend fit.\n');
kd = {}; for yq = 2000:2019, for q = [1 3], kd{end+1} = sprintf('%dQ%d', yq, q); end, end %#ok<AGROW>
k08 = min(tr, find(db.dates == dates('2008Q3'), 1)); k11 = min(tr, find(db.dates == dates('2011Q3'), 1));
for j = 1:size(E, 1)
    y = E{j,2}; gap = L(E{j,3}); X0 = [L(y), E{j,4}]; m = P(string(E{j,5}));
    ok = t0(isfinite(y(t0)) & all(isfinite([X0(t0,:), gap(t0)]), 2));
    fprintf(fid, '\n== %-32s model speed %s = %.4f (%s)\n', E{j,1}, E{j,5}, m, E{j,6});
    if numel(ok) < 60, fprintf(fid, '   NOT SCREENED: %d usable quarters\n', numel(ok)); continue, end
    gg = gap(ok); Z = [ones(numel(ok),1), tr(ok)]; [bz, tz] = es_nw(gg, Z);
    fprintf(fid, '   n %d (%s to %s) | the gap: sd %.2f log points, range %.1f; trend %+.2f a year [%+.1f]', numel(ok), char(db.dates(ok(1))), char(db.dates(ok(end))), std(gg), max(gg) - min(gg), 4*bz(2), tz(2));
    fprintf(fid, ' | Dickey-Fuller: raw %+.3f [%+.1f], less a linear trend %+.3f [%+.1f], less linear + kink 2008Q3 %+.3f [%+.1f]\n', es_df(gg, Z(:,1)), es_df(gg, Z), es_df(gg, [Z, k08(ok)]));
    ib = size(X0, 2) + 1;
    [b0, t0s, s0] = es_fit(y, [X0, gap, one], ok);
    [b1, t1s, s1] = es_fit(y, [X0, gap, L(tr), one], ok);
    [b8, t8s, s8] = es_fit(y, [X0, gap, L(tr), L(k08), one], ok);
    [b11, t11s, s11] = es_fit(y, [X0, gap, L(tr), L(k11), one], ok);
    best = inf; kb = ''; bb = NaN; tb = NaN;
    for q = 1:numel(kd)
        kq = find(db.dates == dates(kd{q}), 1); if isempty(kq) || kq < ok(1) + 12 || kq > ok(end) - 12, continue, end
        [bq, tq, sq] = es_fit(y, [X0, gap, L(tr), L(min(tr, kq)), one], ok);
        if sq < best, best = sq; kb = kd{q}; bb = bq(ib); tb = tq(ib); end
    end
    fprintf(fid, '   b: no trend %+.4f [%+.1f] | linear %+.4f [%+.1f] (trend t %+.1f; SSR cut %.1f %%) | kink 2008Q3 %+.4f [%+.1f] (%.1f %%) | kink 2011Q3 %+.4f [%+.1f] (%.1f %%) | best kink %s %+.4f [%+.1f] (%.1f %%)\n', ...
        b0(ib), t0s(ib), b1(ib), t1s(ib), t1s(ib+1), 100*(1 - s1/s0), b8(ib), t8s(ib), 100*(1 - s8/s0), b11(ib), t11s(ib), 100*(1 - s11/s0), kb, bb, tb, 100*(1 - best/s0));
end
fprintf(fid, '\nECM TREND SCREEN: DONE\n'); disp('ECM TREND SCREEN: DONE');

function x = es_get(db, s), assert(any(strcmp(db.name, s)), 'ecm_trend_screen: %s is not in the data base', s); x = db{s}.data; end
function x = es0(x), x(~isfinite(x)) = 0; end
function x = es_pct(x), if std(x(isfinite(x))) < 1.5, x = 100*x; end, end   % a gap carried as a log fraction -> per cent
function [b, t, ssr] = es_fit(y, X, ok), [b, t, e] = es_nw(y(ok), X(ok,:)); ssr = e'*e; end
function [b, t, e] = es_nw(y, X)
b = X\y; e = y - X*b; G = X.*e; V = G'*G; for Lg = 1:4, W = G(1+Lg:end,:)'*G(1:end-Lg,:); V = V + (1 - Lg/5)*(W + W'); end
Q = X'*X; C = Q\V/Q; t = b./sqrt(diag(C));
end
function s = es_df(g, Z)
u = g - Z*(Z\g); du = diff(u); ul = u(1:end-1); r = ul\du; e = du - ul*r; s = [r, r/sqrt((e'*e)/(numel(du)-1)/(ul'*ul))];
end
