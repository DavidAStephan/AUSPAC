function emp_reads()
% emp_reads -- RDP review 2026-12-02, the empirical runner (step 4 of TRIAGE.md). DATA TIER 0, NO model change, nothing under auspac/ written.
% Frame: the blocks' own. CWD = auspac/blocks; the warm ../data/dbase_updated.mat (copied to a temp file first, never written), read as a
% dseries exactly as every block reads it; parameter values from auspac/aux/auspac_model_object.json (the compiled record, 547db798bba7).
% Six reads, each with a self-check that reproduces the shipped coefficient from the same frame before any variant is read:
%   E1 (comment 175)       the non-resource export target: Engle-Granger on the block's own levels regression (exports.m:102-108)
%   E2 (comments 206, 254) the import target gap's unit-root test, and the import ECM (imports.m:207-213) on other samples / with an intercept
%   E3 (comments 111, 85)  the historical exchange-rate gap: unit root, the premium AR(1) (au_sp_rho), the gap law in level form
%   E4 (comment 264)       the markup gap AU_RW_L: ADF with WP1's rule (constant, 4 lags, 1995Q1.. ex 2020-21) and the free vector
%   E5 (comment 70)        seasonality: quarter effects in the CPI inputs; the energy law and the consumption-deflator energy leg with quarter dummies
%   E6 (comment 221)       the commodity drift in the mining block's form (AU_PCOM_BAR = AU_PCOM_BAR(-1) + drift; = AU_PCOM_L on history)
% Critical values are SIMULATED here for each test as run (Monte Carlo under the null, 20000 draws), not quoted.
%   cd auspac/blocks; matlab -batch "addpath('<abs>/tools'); emp_reads"      Token (last line): EMP READS: DONE
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', 'evidence', 'emp'); if ~isfolder(evdir), mkdir(evdir); end
fid = fopen(fullfile(evdir, 'emp_reads.txt'), 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});
assert(isfile(fullfile(pwd, 'exports.m')) && isfile(fullfile(pwd, 'imports.m')) && isfile(fullfile(pwd, 'prices.m')), 'emp_reads: run with CWD = auspac/blocks');
aus = fullfile(pwd, '..'); addpath(aus);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db = dseries(tmp); n = db.nobs; g = @(nm) db.(nm).data(:);
J = jsondecode(fileread(fullfile(aus, 'aux', 'auspac_model_object.json'))); PJ = J.param; if iscell(PJ), PJ = [PJ{:}]; end
pv = @(nm) PJ(find(strcmp({PJ.name}, nm), 1)).value;
[st0, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
d = dir(src);
P('emp_reads   run %s\nmodel_facts --stamp (status %d): %s\ndbase_updated.mat mtime %s, %s..%s (%d quarters), %d series\n', char(datetime('now')), st0, strtrim(txt), d.date, ...
  strtrim(char(db.dates(1))), strtrim(char(db.dates(end))), n, numel(db.name));
yr = zeros(n, 1); qq = zeros(n, 1);
for t = 1:n, c = sscanf(char(db.dates(t)), '%dQ%d'); yr(t) = c(1); qq(t) = c(2); end
kk = yr*4 + qq - 1; L = @(v) [NaN; v(1:end-1)]; idx = @(s) find(kk == str2double(s(1:4))*4 + str2double(s(6)) - 1, 1);
cov = (yr == 2020 | yr == 2021); i95 = idx('1995Q1'); i19 = idx('2019Q4');
rng(20261202, 'twister');

% ===================================================================== critical values, simulated
P('\n=== CRITICAL VALUES (Monte Carlo, 20000 draws, the tests exactly as run here; 5 %% / 10 %%) ===\n');
CV = struct();
for spec = {{'c', 126, 4}, {'c', 118, 4}, {'c', 126, 1}, {'c', 100, 4}, {'c', 100, 1}, {'c', 134, 1}, {'eg_ct1', 126, 4}, {'eg_ct1', 118, 4}, {'eg_ct1', 100, 4}, {'eg_c1', 118, 4}, {'ct', 126, 1}, {'ct', 126, 4}}
    s = spec{1}; [c5, c10] = mc_cv(s{1}, s{2}, s{3}, 20000); CV.(sprintf('%s_%d_%d', s{1}, s{2}, s{3})) = [c5 c10];
    P('  %-7s T %3d ADF(%d): 5 %% %.2f   10 %% %.2f\n', s{1}, s{2}, s{3}, c5, c10);
end
P('  (c = ADF with a constant on a series with no estimated slope; eg_ct1 = Engle-Granger, one estimated stochastic slope, constant and trend in the\n');
P('   levels regression, ADF with a constant on its residual; eg_c1 = the same without the trend)\n');

% ===================================================================== E1 exports (175)
P('\n=== E1 (comment 175): THE NON-RESOURCE EXPORT TARGET, the block''s levels regression (exports.m:102-108) ===\n');
try
    ok = find(isfinite(g('AU_X_NR')) & isfinite(g('AU_WDR_L')) & isfinite(g('AU_S_GAP')) & isfinite(g('AU_YHAT_US')) & isfinite(g('AU_QNM_CYC')) ...
        & isfinite(g('AU_QM_TREND')) & isfinite(g('AU_ELS_L')) & isfinite(g('AU_RER_PQ_GAP')));
    r1 = max(ok(1), i95); r2 = ok(end); rr = (r1:r2)';
    tr = (kk - 1995*4)/100; y = log(g('AU_X_NR')) - pv('au_xnr_wdr')*g('AU_WDR_L'); rer = g('AU_RER_PQ_GAP');
    P('  block range %s..%s (%d q); au_xnr_wdr %.6f; shipped au_xnr_gamma %.6f, au_xnr_tau %.6f, au_exp_tar_const %.6f\n', strtrim(char(db.dates(r1))), strtrim(char(db.dates(r2))), ...
        numel(rr), pv('au_xnr_wdr'), pv('au_xnr_gamma'), pv('au_xnr_tau'), pv('au_exp_tar_const'));
    D = double(kk(rr) == (2020*4:2021*4+3)); D = D(:, any(D, 1));
    variants = {'block (8 dummies 2020-21)', rr, D; 'no dummies', rr, zeros(numel(rr), 0); 'to 2019Q4', (r1:i19)', zeros(numel(r1:i19), 0)};
    for v = 1:3
        rv = variants{v, 2}; X = [ones(numel(rv), 1), rer(rv), tr(rv), variants{v, 3}]; [b, se] = ols_nw(y(rv), X, 8);
        e = nan(n, 1); e(rv) = y(rv) - X(:, 1:3)*b(1:3);              % the residual WITHOUT the dummies' fitted values (the gap as the target has it)
        smpA = false(n, 1); smpA(rv) = true; smpB = smpA & ~cov;
        [ta4, na4] = adf(e, smpA, 4); [ta1, ~] = adf(e, smpA, 1); [tb4, nb4] = adf(e, smpB, 4); en_ = e; en_(cov) = NaN; [tc4, nc4] = adf(en_, smpA, 4); [tc1, nc1] = adf(en_, smpA, 1); [tcA, pA] = adf_aic(en_, smpA, 6);
        P('  %-26s gamma %+.4f (NW8 t %.2f) trend %+.4f (t %.2f) | resid sd %.4f AR1 %.3f\n    ADF all q: (4) %.2f (1) %.2f (n %d) | rows in 2020-21 dropped (WP1 mask): (4) %.2f (n %d) | 2020-21 LEVELS missing (no row reads them): (4) %.2f (n %d) (1) %.2f (n %d) (AIC p=%d) %.2f\n', ...
            variants{v, 1}, b(2), b(2)/se(2), b(3), b(3)/se(3), std(e(smpA)), ar1(e, smpA), ta4, ta1, na4, tb4, nb4, tc4, nc4, tc1, nc1, pA, tcA);
        if v == 1
            P('    SELF-CHECK: gamma %.10f vs shipped %.10f (diff %.1e); tau diff %.1e\n', b(2), pv('au_xnr_gamma'), b(2) - pv('au_xnr_gamma'), b(3) - pv('au_xnr_tau'));
        end
    end
    gm = g('AU_X_NR_GAP'); smpA = false(n, 1); smpA(rr) = true;
    [tg4, ng4] = adf(gm, smpA, 4); gmn = gm; gmn(cov) = NaN; [tg4b, ng4b] = adf(gmn, smpA, 4);
    P('  the dbase gap AU_X_NR_GAP (= AU_X_NR_O - log AU_X_NR): sd %.4f, ADF(4) all q %.2f (n %d), 2020-21 levels missing %.2f (n %d)\n', std(gm(smpA)), tg4, ng4, tg4b, ng4b);
    P('  5 %% critical (eg_ct1, ADF(4)): T 126 %.2f, T 118 %.2f, T 100 %.2f\n', CV.eg_ct1_126_4(1), CV.eg_ct1_118_4(1), CV.eg_ct1_100_4(1));
catch ME, P('  E1 FAILED: %s\n', ME.message); end

% ===================================================================== E2 imports (206, 254)
P('\n=== E2 (comments 206, 254): THE IMPORT TARGET GAP AND THE IMPORT ECM (imports.m:207-213) ===\n');
try
    ok = find(isfinite(g('AU_M')) & isfinite(g('AU_IAD_L')) & isfinite(g('AU_P_M_NE_L')) & isfinite(g('AU_P_M_E_L')) & isfinite(g('AU_P_QNM_L')) ...
        & isfinite(g('AU_Y_GAP')) & isfinite(g('AU_YHAT_NM_DEM')));
    r1 = max(ok(1), i95); r2 = ok(end); rr = (r1:r2)'; inr = false(n, 1); inr(rr) = true;
    lm = log(g('AU_M')); gm_ = pv('au_g_m')/100; iad = g('AU_IAD_L'); giad = g('AU_G_IAD'); mo = g('AU_M_O');
    yE = [NaN; diff(lm)] - gm_ - ([NaN; diff(iad)] - giad); XE = [L(mo - lm), L([NaN; diff(lm)]) - gm_];
    P('  block range %s..%s (%d q); au_g_m/100 %.6f; shipped au_ecm_pac_m %.6f, au_m_pac_L1 %.6f\n', strtrim(char(db.dates(r1))), strtrim(char(db.dates(r2))), numel(rr), gm_, pv('au_ecm_pac_m'), pv('au_m_pac_L1'));
    gap = mo - lm;
    gapn = gap; gapn(cov) = NaN;
    for s = {{'block range', inr, gap}, {'2020-21 rows dropped', inr & ~cov, gap}, {'2020-21 levels missing', inr, gapn}, {'to 2019Q4', inr & (1:n)' <= i19, gap}}
        k = s{1}{2}; x = s{1}{3}; [t1, n1] = adf(x, k, 1); [t4, n4] = adf(x, k, 4); [tA, pA] = adf_aic(x, k, 6);
        P('  gap AU_M_O - log AU_M, %-22s: sd %.4f AR1 %.3f mean %+.4f | ADF(1) %.2f (n %d) ADF(4) %.2f (n %d) ADF(AIC p=%d) %.2f\n', s{1}{1}, std(subsel(x, k)), ar1(x, k), mean(subsel(x, k)), t1, n1, t4, n4, pA, tA);
    end
    for s = {{'block range', inr, gap}, {'2020-21 levels missing', inr, gapn}, {'to 2019Q4', inr & (1:n)' <= i19, gap}}
        k = s{1}{2}; x = s{1}{3}; P('  gap with a TREND in the ADF (the target''s share trend left free), %-22s: ADF-ct(1) %.2f ADF-ct(4) %.2f\n', s{1}{1}, adf(x, k, 1, true), adf(x, k, 4, true));
    end
    P('  5 %% critical (ct, T 126): ADF(1) %.2f, ADF(4) %.2f\n', CV.ct_126_1(1), CV.ct_126_4(1));
    P('  gap at the last quarter %s: %+.4f; 5 %% critical (c, ADF(1)/ADF(4), T 126) %.2f / %.2f, T 100 %.2f / %.2f\n', strtrim(char(db.dates(r2))), gap(r2), CV.c_126_1(1), CV.c_126_4(1), CV.c_100_1(1), CV.c_100_4(1));
    one = ones(n, 1); D20 = double(kk == (2020*4:2021*4+3));
    fits = {'the block (no constant)', inr, XE; 'ex 2020Q1-2021Q4', inr & ~cov, XE; 'one dummy per quarter 2020-21', inr, [XE, D20]; ...
            'with an intercept', inr, [XE, one]; 'ex 2020-21 + intercept', inr & ~cov, [XE, one]; 'to 2019Q4', inr & (1:n)' <= i19, XE; ...
            'to 2019Q4 + intercept', inr & (1:n)' <= i19, [XE, one]; '2003Q1 on, ex 2020-21', inr & ~cov & (1:n)' >= idx('2003Q1'), XE};
    for f = 1:size(fits, 1)
        k = fits{f, 2} & isfinite(yE) & all(isfinite(fits{f, 3}), 2); X = fits{f, 3}(k, :); keep = any(X ~= 0, 1); X = X(:, keep); y = yE(k);
        b = X\y; e = y - X*b; se = sqrt(diag(((e'*e)/(numel(y) - size(X, 2)))*inv(X'*X))); [~, seN] = ols_nw(y, X, 4);
        extra = ''; if size(fits{f, 3}, 2) == 3 && all(fits{f, 3}(:, 3) == 1 | isnan(fits{f, 3}(:, 3))), extra = sprintf(' | intercept %+.5f (t %.2f)', b(3), b(3)/se(3)); end
        P('  ECM %-32s speed %.4f (t %.2f, NW4 t %.2f) lag %+.4f (t %.2f, NW4 t %.2f)%s | n %d, sd %.5f\n', fits{f, 1}, b(1), b(1)/se(1), b(1)/seN(1), b(2), b(2)/se(2), b(2)/seN(2), extra, numel(y), std(e));
        if f == 1, P('    SELF-CHECK: speed diff %.1e, lag diff %.1e against the shipped values\n', b(1) - pv('au_ecm_pac_m'), b(2) - pv('au_m_pac_L1')); end
    end
    P('  history means on the block range: dlog M %.5f against au_g_m/100 %.5f; dlog IAD %.5f against AU_G_IAD mean %.5f\n', mean([NaN; diff(lm)], 'omitnan'), gm_, ...
        mean(subsel([NaN; diff(iad)], inr)), mean(subsel(giad, inr)));
catch ME, P('  E2 FAILED: %s\n', ME.message); end

% ===================================================================== E3 exchange-rate gap (111, 85)
P('\n=== E3 (comments 111, 85): THE HISTORICAL EXCHANGE-RATE GAP AND ITS LAW (joint :2738, :2744; apply_review_rows.m:1200-1215) ===\n');
try
    S = g('AU_S_GAP'); PV = g('AU_PV_FRB'); REF = g('X_AU_FRBREF'); pc = g('AU_PCOM_L'); pb = g('AU_PCOM_BAR');
    rho = pv('au_fr_rho'); stot = pv('au_s_tot')*pv('au_stc_on');
    P('  au_fr_rho %.4f, au_s_tot*au_stc_on %.3f, au_frs_on %g; shipped au_sp_rho %.10f\n', rho, stot, pv('au_frs_on'), pv('au_sp_rho'));
    P('  on history: max|AU_PV_FRB - X_AU_FRBREF| %.2e (finite PV quarters %d); max|AU_PCOM_L - AU_PCOM_BAR| %.2e\n', max(abs(subsel(PV - REF, isfinite(PV)))), sum(isfinite(PV)), max(abs(subsel(pc - pb, isfinite(pc) & isfinite(pb)))));
    pr = S - rho*L(S) + stot*(pc - pb); pr(~isfinite(PV)) = NaN;
    tt = find(isfinite(pr(2:end)) & isfinite(pr(1:end-1))) + 1; xl = pr(tt - 1); yl = pr(tt); rh = (xl'*yl)/(xl'*xl); ee = yl - rh*xl; srh = sqrt((ee'*ee)/(numel(ee) - 1)/(xl'*xl));
    P('  SELF-CHECK premium AR(1) through the origin: %.10f (se %.4f, n %d) vs shipped au_sp_rho (diff %.1e)\n', rh, srh, numel(tt), rh - pv('au_sp_rho'));
    fs = isfinite(S); f1 = find(fs, 1); f2 = find(fs, 1, 'last');
    allS = fs; s95 = fs & (1:n)' >= i95;
    for s = {{sprintf('%s..%s', strtrim(char(db.dates(f1))), strtrim(char(db.dates(f2)))), allS}, {'1995Q1 on', s95}, {'to 2019Q4', fs & (1:n)' <= i19}}
        k = s{1}{2}; [t1, n1] = adf(S, k, 1); [t4, n4] = adf(S, k, 4); [tA, pA] = adf_aic(S, k, 6);
        P('  AU_S_GAP %-14s sd %.2f AR1 %.3f last %+.2f | ADF(1) %.2f (n %d) ADF(4) %.2f (n %d) ADF(AIC p=%d) %.2f\n', s{1}{1}, std(S(k)), ar1(S, k), S(find(k, 1, 'last')), t1, n1, t4, n4, pA, tA);
    end
    P('  5 %% critical (c): T 134 ADF(1) %.2f; T 126 ADF(1)/ADF(4) %.2f / %.2f\n', CV.c_134_1(1), CV.c_126_1(1), CV.c_126_4(1));
    % the gap built with other commodity loadings on the equilibrium (financial_anchors.m: S_BAR = -100*theta*(PCOM_BAR - norm)); ADF with a constant is unaffected by the norm
    th0 = pv('au_theta_rer_com'); pbn = mean(pb(isfinite(pb))); P('  the norm: mean of the finite AU_PCOM_BAR %.6f (financial_anchors.m:29; joint au_pcom_norm %.6f)\n', pbn, pv('au_pcom_norm'));
    for th = [th0, 0.30, 0.3996]
        Sx = S + 100*(th - th0)*(pb - pbn); k = isfinite(Sx); [t1, ~] = adf(Sx, k, 1); [t4, ~] = adf(Sx, k, 4);
        px = Sx - rho*L(Sx); px(~isfinite(PV)) = NaN; tt = find(isfinite(px(2:end)) & isfinite(px(1:end-1))) + 1; rx = (px(tt-1)'*px(tt))/(px(tt-1)'*px(tt-1));
        P('  history gap with commodity loading %.4f: sd %.2f AR1 %.3f | ADF(1) %.2f ADF(4) %.2f | gap at the last quarter %+.2f (relative to the record''s gap %+.2f) | premium AR(1) %.3f\n', ...
            th, std(Sx(k)), ar1(Sx, k), t1, t4, Sx(f2), S(f2), rx);
    end
    bS = [ones(sum(allS), 1), 100*pb(allS)]\S(allS); P('  AU_S_GAP on 100*AU_PCOM_BAR (OLS, all q): loading %+.4f (the gap still carries %.3f of commodity level)\n', bS(2), -bS(2));
    % the gap law in LEVEL form on history: S - rho*S(-1) = -beta*(1-rho)*(PV - mean PV) + u ; the law imposes beta = 1 (FR-BDF form, R478)
    k = isfinite(S) & isfinite(L(S)) & isfinite(PV); pvm = mean(PV(k)); xpv = -(1 - rho)*(PV - pvm);
    S1 = L(S); [b, se] = ols_nw(S(k) - rho*S1(k), xpv(k), 8);
    qd = S - rho*S1; Lqd = L(qd); k2 = k & isfinite(Lqd); [b3, se3] = ols_nw(qd(k2), [xpv(k2), Lqd(k2)], 8);
    [bf, sef] = ols_nw(S(k), [ones(sum(k), 1), S1(k), -(PV(k) - pvm)], 8);
    P('  LEVEL-FORM gap law, n %d (NW8): beta %+.3f (se %.3f; t vs 1 %.2f, vs 0 %.2f)\n', sum(k), b(1), se(1), (b(1) - 1)/se(1), b(1)/se(1));
    P('    + the lagged quasi-difference: beta %+.3f (se %.3f; t vs 1 %.2f); lag %+.3f\n', b3(1), se3(1), (b3(1) - 1)/se3(1), b3(2));
    P('    free: S = c + rho*S(-1) - load*(PV - mean): rho %.3f (se %.3f), load %+.4f (se %.4f) against the law''s %.3f (t %.2f)\n', bf(2), sef(2), bf(3), sef(3), 1 - rho, (bf(3) - (1 - rho))/sef(3));
catch ME, P('  E3 FAILED: %s\n', ME.message); end

% ===================================================================== E4 markup gap (264)
P('\n=== E4 (comment 264): THE MARKUP GAP AU_RW_L = AU_PQ_O - log AU_PQ_NM (joint :3164), WP1''s rule (constant, 4 lags, 1995Q1.. ex 2020-21) ===\n');
try
    rw = g('AU_RW_L'); lp = log(g('AU_PQ_NM')); po = g('AU_PQ_O');
    P('  SELF-CHECK: max|AU_RW_L - (AU_PQ_O - log AU_PQ_NM)| %.2e on %d quarters\n', max(abs(subsel(rw - (po - lp), isfinite(rw) & isfinite(po) & isfinite(lp)))), sum(isfinite(rw)));
    smp = (kk >= 1995*4) & ~cov & isfinite(rw); full = (kk >= 1995*4) & isfinite(rw);
    rwn = rw; rwn(cov) = NaN;
    for s = {{'WP1 sample (ex 2020-21)', smp, rw}, {'2020-21 levels missing', full, rwn}, {'1995Q1 on, all q', full, rw}, {'to 2019Q4', full & (1:n)' <= i19, rw}}
        k = s{1}{2}; x = s{1}{3} - mean(subsel(s{1}{3}, k));
        P('  %-24s sd %.4f AR1 %.3f | ADF(0..4): %s | ADF(AIC p=%d) %.2f | n(4) %d\n', s{1}{1}, std(subsel(x, k)), ar1(x, k), ...
            sprintf('%.2f ', arrayfun(@(p) adf(x, k, p), 0:4)), adf_aic_p(x, k, 6), adf_aic(x, k, 6), nadf(x, k, 4));
    end
    k = smp & isfinite(lp) & isfinite(po); X = [ones(n, 1), po]; bEG = X(k, :)\lp(k); eEG = nan(n, 1); eEG(k) = lp(k) - X(k, :)*bEG;
    P('  free vector (Engle-Granger, constant): log PQ_NM on AU_PQ_O: slope %.4f; ADF(4) on the residual %.2f (n %d)\n', bEG(2), adf(eEG, k, 4), nadf(eEG, k, 4));
    P('  5 %% critical: c T 118 ADF(4) %.2f; eg_c1 T 118 ADF(4) %.2f\n', CV.c_118_4(1), CV.eg_c1_118_4(1));
catch ME, P('  E4 FAILED: %s\n', ME.message); end

% ===================================================================== E5 seasonality (70)
P('\n=== E5 (comment 70): QUARTER EFFECTS IN THE CPI INPUTS; THE ENERGY LAW AND THE CONSUMPTION-DEFLATOR ENERGY LEG WITH QUARTER DUMMIES ===\n');
try
    T5 = auspac_cut(readtable(fullfile(aus, '..', 'data', 'abs_cpi_components_q.csv'), 'TextType', 'string'), 'abs_cpi_components_q.csv');
    k5 = str2double(extractBefore(T5.date, 'Q'))*4 + str2double(extractAfter(T5.date, 'Q')) - 1;
    pic = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(T5.(col), k5, k), kk)))];
    Q = double(qq == 1:4); Sd = Q(:, 1:3) - Q(:, 4);                  % centred seasonal contrasts: sum to zero over a year, no level effect
    s94 = (kk >= 1994*4); outl = ismember(kk, [2000*4+2, 2020*4+1, 2020*4+2]);   % 2000Q3 (GST), 2020Q2 (free child care), 2020Q3 (its reversal)
    en = 0.50*pic('fuel') + 0.35*pic('elec') + 0.15*pic('gas');
    P('  100*dlog of ABS 6401 ORIGINAL (abs_cpi_components_q.csv, read through h2a_pick as prices.m:394); F(3,.) for quarter dummies, 5 %% critical about 2.68\n');
    P('  %-22s %-38s %-38s\n', '', '1994Q1 on: F  p  share  Q1..Q4 effect', 'ex 2000Q3, 2020Q2-Q3: F  p  Q1..Q4');
    for c = {'cpi', 'food', 'elec', 'fuel', 'gas', 'energy (0.50/0.35/0.15)'}
        if c{1}(1) == 'e' && numel(c{1}) > 4, x = en; else, x = pic(c{1}); end
        [F1, p1, sh1, ef1] = qf(x, Sd, s94 & isfinite(x)); [F2, p2, ~, ef2] = qf(x, Sd, s94 & isfinite(x) & ~outl);
        P('  %-22s F %5.2f p %.3f %4.1f %%  %s | F %5.2f p %.3f  %s\n', c{1}, F1, p1, 100*sh1, sprintf('%+.2f ', ef1), F2, p2, sprintf('%+.2f ', ef2));
    end
    pien = g('AU_PI_AU_EN'); dfe = pien - en; kde = isfinite(dfe) & abs(dfe) > 1e-10;
    P('  SELF-CHECK: the energy history AU_PI_AU_EN vs the 0.50/0.35/0.15 blend: %d of %d q differ (%s), max|diff| %.2e\n', sum(kde), sum(isfinite(dfe)), strjoin(arrayfun(@(i) strtrim(char(db.dates(i))), find(kde)', 'UniformOutput', false), ' '), max(abs(subsel(dfe, isfinite(dfe)))));
    % --- the energy law (prices.m:1317-1319, the ported coefficients; residual res_AU_PI_AU_EN = data minus the law, :1349)
    Bq = g('AU_PIBAR'); piss = pv('au_piss_au'); om = pv('au_en_omega'); rh = pv('au_en_rho'); ec = pv('au_en_ecm');
    i0 = find(isfinite(Bq), 1); psl = nan(n, 1); psl(i0) = 0; for t = i0+1:n, if isfinite(Bq(t)), psl(t) = psl(t-1) + Bq(t) - piss; else, psl(t) = psl(t-1); end, end
    P('  energy law: ported au_en_rho %.4f, au_en_ecm %.4f, au_en_omega %.4f; psl vs AU_P_STAR_L max|diff| %.2e\n', rh, ec, om, max(abs(subsel(psl - g('AU_P_STAR_L'), isfinite(psl) & isfinite(g('AU_P_STAR_L'))))));
    es = g('AU_P_EN_STAR_L'); pl = g('AU_P_EN_L'); esg = es - (1 - om)*psl;
    z = [NaN; diff(es)] + om*[NaN; diff(psl)] - Bq; gp = L(esg - pl);
    law = Bq + rh*(L(pien) - Bq) + (1 - rh)*z + ec*gp; r0 = pien - law; rs = g('res_AU_PI_AU_EN');
    kk0 = isfinite(r0) & isfinite(rs) & rs ~= 0;
    P('  SELF-CHECK: the law''s residual vs res_AU_PI_AU_EN: max|diff| %.2e on %d q\n', max(abs(r0(kk0) - rs(kk0))), sum(kk0));
    [F0, p0, sh0, ef0] = qf(r0, Sd, s94 & isfinite(r0)); P('  the law''s residual at the PORTED coefficients on quarter dummies: F %.2f p %.3f share %.1f %% effects %s\n', F0, p0, 100*sh0, sprintf('%+.2f ', ef0));
    yv = (pien - Bq) - z; wv = (L(pien) - Bq) - z; one = ones(n, 1); kE = s94 & isfinite(yv) & isfinite(wv) & isfinite(gp);
    for f = {{'free, no constant (the law''s form)', [wv, gp]}, {'+ constant', [wv, gp, one]}, {'+ constant + quarter dummies', [wv, gp, one, Sd]}, {'no constant + quarter dummies', [wv, gp, Sd]}}
        X = f{1}{2}; [b, se, V] = ols_nw(yv(kE), X(kE, :), 4); wd = '';
        if size(X, 2) >= 5, jj = size(X, 2)-2:size(X, 2); W = b(jj)'/V(jj, jj)*b(jj)/3; wd = sprintf(' | Wald/3 on the dummies %.2f', W); end
        P('  energy law %-38s rho %.4f (NW4 t %.2f) ecm %.4f (t %.2f)%s | n %d\n', f{1}{1}, b(1), b(1)/se(1), b(2), b(2)/se(2), wd, sum(kE));
    end
    % --- the consumption-deflator fit (prices.m:2421-2454), reproduced, then with quarter dummies
    dT = piss + g('AU_PITAR_DEV'); dq = [NaN; 100*diff(log(g('AU_PQ_NM')))]; dpsl = g('AU_P_STAR_L'); dqnm = g('AU_P_QNM_L'); dpml = g('AU_P_M_L'); dpim = g('AU_PI_M'); dbq = Bq;
    dptr = g('AU_PTREND_L'); i94 = idx('1994Q1'); dt = (max(i94, 3):n)';
    ioc = fileread(fullfile(aus, '..', 'data', 'io_bridge_coefficients.csv')); io = @(nm) str2double(regexp(ioc, ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
    wn = io('n_c'); wdw = io('dw_c'); wl = io('leak_c'); wq = 1 - wn - wdw - wl;
    cg0 = wq*dqnm + wn*(g('AU_P_QG_L') + dpsl) + wdw*(g('AU_P_QDW_LEVEL') + dptr) + wl*(dpml + dpsl) - g('AU_P_C_L') - dpsl;
    kc = find(isfinite(cg0), 1, 'last'); lvl0 = cg0(kc); dgap = L(cg0 - lvl0);
    den = pien - dbq; dfd = g('AU_PI_AU_FOOD') - dbq; dgst = g('AU_TAU_GST_GAP'); dy = g('AU_PI_C');
    TX = auspac_cut(readtable(fullfile(aus, '..', 'data', 'tax_rates_q.csv'), 'TextType', 'string'), 'tax_rates_q.csv');
    kx = str2double(extractBefore(TX.date, 'Q'))*4 + str2double(extractAfter(TX.date, 'Q')) - 1;
    gG = 100*dgst; gdG = [NaN; diff(gG)]; gR = 100*arrayfun(@(k) h2a_pick(TX.gst_rate, kx, k), kk); gdR = [NaN; diff(gR)]; glr = 1; gsr = 0;
    for it = 1:50
        stc = nw_t(dy - dT - gsr*gdG, [L(dy) - dT - gsr*L(gdG), dq - dT, dpim - dT, den, dfd, dgap + glr*L(gG), one], dt);
        gc = nw_t(dy - dT, [L(dy) - dT, dq - dT, dpim - dT, den, dfd, dgap, L(gR), gdR - stc.b(1)*L(gdR), one], dt);
        if gc.t(8) >= 1.96, gnew = gc.b(8); else, gnew = glr; end
        if abs(gnew - gsr) < 1e-12, break; end
        gsr = gnew;
    end
    P('  consumption deflator: au_pc_lvl0 %.6f vs shipped %.6f; gst impact %.6f vs shipped au_gstpt_sr %.6f (%d passes)\n', lvl0, pv('au_pc_lvl0'), gsr, pv('au_gstpt_sr'), it);
    P('  SELF-CHECK au_pc_en %.10f (NW4 t %.2f, n %d) vs shipped %.10f (diff %.1e); au_pc_rho diff %.1e\n', stc.b(4), stc.t(4), stc.n, pv('au_pc_en'), stc.b(4) - pv('au_pc_en'), stc.b(1) - pv('au_pc_rho'));
    Xb = [L(dy) - dT - gsr*L(gdG), dq - dT, dpim - dT, den, dfd, dgap + glr*L(gG), one]; yb = dy - dT - gsr*gdG;
    s1 = nw_t(yb, [Xb, Sd], dt); jj = 8:10; W = s1.b(jj)'/s1.V(jj, jj)*s1.b(jj)/3;
    P('  + quarter dummies (gst impact held):         au_pc_en %.4f (t %.2f), rho %.4f, food %.4f, ecm %.4f | dummies %s Wald/3 %.2f\n', s1.b(4), s1.t(4), s1.b(1), s1.b(5), s1.b(6), sprintf('%+.3f ', s1.b(jj)), W);
    % the energy leg seasonally adjusted (its quarter means removed on the fit sample) in place of the raw leg
    kd = false(n, 1); kd(dt) = true; kd = kd & isfinite(den); bs = [one(kd), Sd(kd, :)]\den(kd); den_sa = den - Sd*bs(2:4);
    s2 = nw_t(yb, [Xb(:, 1:3), den_sa, Xb(:, 5:7)], dt);
    P('  energy leg seasonally adjusted (dummy means): au_pc_en %.4f (t %.2f), rho %.4f | the leg''s own quarter effects %s\n', s2.b(4), s2.t(4), s2.b(1), sprintf('%+.2f ', [bs(2:4); -sum(bs(2:4))]));
    [Fy, py] = qf(dy, Sd, kd & isfinite(dy)); rc = yb - Xb*stc.b; [Fr, pr_] = qf(rc, Sd, kd & isfinite(rc));
    P('  the HFCE deflator inflation AU_PI_C (ABS 5206, SA) on quarter dummies: F %.2f p %.3f; the fit''s residual: F %.2f p %.3f\n', Fy, py, Fr, pr_);
catch ME, P('  E5 FAILED: %s (%s line %d)\n', ME.message, ME.stack(1).name, ME.stack(1).line); end

% ===================================================================== E6 commodity drift (221)
P('\n=== E6 (comment 221): THE COMMODITY DRIFT IN THE MINING BLOCK''S FORM (AU_PCOM_BAR = AU_PCOM_BAR(-1) + drift; = AU_PCOM_L on history) ===\n');
try
    pc = g('AU_PCOM_L'); pb = g('AU_PCOM_BAR'); pa = g('AU_PCOM_AUD_L');
    P('  history: max|AU_PCOM_BAR - AU_PCOM_L| %.2e; sd of dlog AU_PCOM_L %.4f (FRACTION class); AU_PCOM_AUD_L sd of its change %.3f\n', max(abs(subsel(pb - pc, isfinite(pb) & isfinite(pc)))), ...
        std(subsel([NaN; diff(pc)], isfinite([NaN; diff(pc)]))), std(subsel([NaN; diff(pa)], isfinite([NaN; diff(pa)]))));
    for s = {{'1995Q1 on (the mining range rule)', i95}, {'1993Q2 on', 2}, {'2003Q1 on', idx('2003Q1')}}
        dx = [NaN; diff(pb)]; k = isfinite(dx) & (1:n)' >= s{1}{2}; [b, se] = ols_nw(dx(k), ones(sum(k), 1), 4); seo = std(dx(k))/sqrt(sum(k));
        dA = [NaN; diff(pa)]; kA = isfinite(dA) & (1:n)' >= s{1}{2}; [bA, seA] = ols_nw(dA(kA), ones(sum(kA), 1), 4);
        P('  %-34s real (AU_PCOM_BAR) drift %+.5f /q (t %.2f, NW4 t %.2f, n %d) | in A$ (AU_PCOM_AUD_L = PCOM_L + real TWI/100 + XUSD_W, joint :3674) %+.5f /q (NW4 t %.2f)\n', s{1}{1}, b, b/seo, b/se, sum(k), bA, bA/seA);
    end
catch ME, P('  E6 FAILED: %s\n', ME.message); end

P('\nEMP READS: DONE\n');
end

% ===================================================================== helpers
function say(fid, varargin), fprintf(1, varargin{:}); fprintf(fid, varargin{:}); end
function v = subsel(x, k), v = x(k & isfinite(x)); end
function r = ar1(x, k), k = k(:) & isfinite(x); i = find(k); i = i(i > 1); i = i(k(i - 1)); c = corrcoef(x(i), x(i - 1)); r = c(1, 2); end
function [t, nn] = adf(x, smp, p, trend)
if nargin < 4, trend = false; end
% WP1's local_adf (va_price_ulc_scope_2026-11-07/tools/wp1_t0.m:59): ADF with a constant, p lagged differences; a quarter enters if it is in smp and every term is finite
dx = [NaN; diff(x)]; Lg = @(v, k) [nan(k, 1); v(1:end-k)];
X = [ones(numel(x), 1), Lg(x, 1)]; for k = 1:p, X = [X, Lg(dx, k)]; end %#ok<AGROW>
if trend, X = [X, (1:numel(x))']; end
ok = smp(:) & all(isfinite([dx X]), 2); b = X(ok, :)\dx(ok); e = dx(ok) - X(ok, :)*b; nn = nnz(ok);
s2 = (e'*e)/(nn - size(X, 2)); V = s2*inv(X(ok, :)'*X(ok, :)); t = b(2)/sqrt(V(2, 2));
end
function nn = nadf(x, smp, p), [~, nn] = adf(x, smp, p); end
function [t, pbest] = adf_aic(x, smp, pmax)
% lag by AIC on a COMMON sample (the pmax sample), then the test re-run at that lag on its own sample
dx = [NaN; diff(x)]; Lg = @(v, k) [nan(k, 1); v(1:end-k)]; Xm = [ones(numel(x), 1), Lg(x, 1)]; for k = 1:pmax, Xm = [Xm, Lg(dx, k)]; end %#ok<AGROW>
ok = smp(:) & all(isfinite([dx Xm]), 2); aic = inf(pmax + 1, 1);
for p = 0:pmax, X = Xm(ok, 1:2+p); e = dx(ok) - X*(X\dx(ok)); aic(p+1) = log((e'*e)/nnz(ok)) + 2*size(X, 2)/nnz(ok); end
[~, i] = min(aic); pbest = i - 1; t = adf(x, smp, pbest);
end
function p = adf_aic_p(x, smp, pmax), [~, p] = adf_aic(x, smp, pmax); end
function [b, se, V] = ols_nw(y, X, Lmax)
k = isfinite(y) & all(isfinite(X), 2); y = y(k); X = X(k, :);
b = X\y; e = y - X*b; XtXi = inv(X'*X); S = (X.*e)'*(X.*e);
for l = 1:Lmax, G = (X(l+1:end, :).*e(l+1:end))'*(X(1:end-l, :).*e(1:end-l)); S = S + (1 - l/(Lmax + 1))*(G + G'); end
V = XtXi*S*XtXi; se = sqrt(diag(V));
end
function st = nw_t(y, X, t)
% df_ols (auspac/blocks/df_ols.m) verbatim in its arithmetic: the sample cut to finite quarters, OLS, Newey-West(4); plus the covariance
t = t(:); t = t(isfinite(y(t)) & all(isfinite(X(t, :)), 2)); [b, se, V] = ols_nw(y(t), X(t, :), 4);
st = struct('b', b, 'se', se, 't', b./se, 'V', V, 'n', numel(t));
end
function [F, p, share, eff] = qf(x, Sd, k)
% quarter effects: x on a constant and the three centred contrasts (classical F(3, n-4)); eff = the four quarters' deviations from the mean
k = k(:) & isfinite(x); y = x(k); X0 = ones(nnz(k), 1); X1 = [X0, Sd(k, :)];
e0 = y - mean(y); b1 = X1\y; e1 = y - X1*b1; n = numel(y);
F = ((e0'*e0 - e1'*e1)/3)/((e1'*e1)/(n - 4)); d2 = n - 4; p = betainc(d2/(d2 + 3*F), d2/2, 3/2); share = 1 - (e1'*e1)/(e0'*e0); eff = [b1(2:4); -sum(b1(2:4))]';
end
function [c5, c10] = mc_cv(kind, T, p, R)
tv = zeros(R, 1); tr = (1:T)'; smp = true(T, 1);
for r = 1:R
    y = cumsum(randn(T, 1));
    switch kind
        case 'c', x = y;
        case 'ct', tv(r) = adf(y, smp, p, true); continue
        case 'eg_ct1', z = cumsum(randn(T, 1)); X = [ones(T, 1), z, tr]; x = y - X*(X\y);
        case 'eg_c1',  z = cumsum(randn(T, 1)); X = [ones(T, 1), z]; x = y - X*(X\y);
    end
    tv(r) = adf(x, smp, p);
end
tv = sort(tv); c5 = tv(round(0.05*R)); c10 = tv(round(0.10*R));
end
