function cons_htm_tier0(out)
% cons_htm_tier0 -- DIAGNOSTIC / Tier 0 (principal 2026-10-30: "try those 4 in order in the lean style"; option 1 = a CURRENT real-income leg in
% the consumption host). Frame of sp_d_pacnls.m (SP.D2): the joint model's data-launched history (auspac_baseline), the expectation sum E
% rebuilt by equation.evaluate at the RECORD h, and y = dlog C - E - ec*(T(-1) - c(-1)) - L1*dlog C(-1) regressed by OLS on the live host's
% five short-run legs plus a candidate CURRENT-income change:
%   (a) dWT(t)  = AU_WT_H_REAL_GAP - AU_WT_H_REAL_GAP(-1)  (after-tax real labour income at consumption prices; live)
%   (b) dYD(t)  = AU_YH_DIS_REP - AU_YH_DIS_REP(-1)          (after-tax real disposable income incl. transfers and property; reporting var)
% full sample and ex-2020Q1-2021Q4 (one dummy per quarter); OLS and IV (instruments: the candidate's own two lags, dlog C(-2), dY_GAP(-1)).
% CONTROL C0: with no candidate, the OLS on the live five legs at the record point reproduces sp_d_pacnls's design (printed, the live legs'
% values beside). Token 'CONS HTM TIER0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('CONS HTM TIER0 | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
pv = @(n) M_.params(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)];
g = @(nm) init.(nm).data;
ec = pv('au_ecm_pac_consumption'); l1 = pv('au_hh_cor_pac_L1');
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; gap = L(g('AU_HH_TARGET'), 1) - L(lc, 1); lag = L(dlc, 1);
wt = g('AU_WT_H_REAL_GAP'); yd = g('AU_YH_DIS_REP'); yg = g('AU_Y_GAP');
X5 = [yg, L(wt,1) - L(wt,2), g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1), g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1), L(g('AU_TR_H_REAL_GAP'),1) - L(g('AU_TR_H_REAL_GAP'),2)];
n5 = {'Y_GAP (b3_c)', 'dWT(-1) (alpha_c_wb)', 'dDSR (au_c_dsr)', 'dDEP (au_c_dep)', 'dTR(-1) (au_c_trwb)'};
a5 = cellfun(pv, {'b3_c', 'alpha_c_wb', 'au_c_dsr', 'au_c_dep', 'au_c_trwb'});
d = equation.evaluate(init, {'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh', 'pe_c_tau'});
GN = pv('pac_consumption_component1_pac_growth_neutrality_correction'); oc = g('AU_HH_OCOR_L');
E = d.pe_ocor.data + GN*(L(oc,1) - L(oc,2)) + pv('au_c_tw_i')*d.pe_i_gap.data + pv('au_c_tw_pi')*d.pe_pi_gap.data + pv('au_c_tw_yh')*d.pe_yh.data + pv('au_c_tw_tau')*d.pe_c_tau.data;
y = dlc - E - ec*gap - l1*lag;
C = {'(a) dWT(t) after-tax real labour income', wt - L(wt,1); '(b) dYD(t) after-tax real disposable income', yd - L(yd,1)};
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
ok0 = all(isfinite([y X5]), 2);
p('record point EC %.4f L1 %.4f | host sample %s..%s (%d q) | sd y %.5f\n', ec, l1, q{find(ok0,1)}, q{find(ok0,1,'last')}, sum(ok0), std(y(ok0)));
p('memo: sd dlog C %.5f, sd dWT %.5f, sd dYD %.5f, corr(dlog C, dWT) %.3f, corr(dlog C, dYD) %.3f\n', std(dlc(ok0)), std(C{1,2}(ok0 & isfinite(C{1,2}))), ...
  std(C{2,2}(ok0 & isfinite(C{2,2}))), corr(dlc(ok0 & isfinite(C{1,2})), C{1,2}(ok0 & isfinite(C{1,2}))), corr(dlc(ok0 & isfinite(C{2,2})), C{2,2}(ok0 & isfinite(C{2,2}))));
for xc = [false true]
    lab = 'FULL SAMPLE'; if xc, lab = 'EX-2020Q1-2021Q4 (dummies)'; end
    D = zeros(n, 0); if xc, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, end
    p('\n=== %s ===\n', lab);
    [b, se, ssr0, T] = ols(y(ok0), [X5(ok0,:) D(ok0,:)]);
    p('C0 five live legs only (T %d, SSR %.4e):\n', T, ssr0);
    for j = 1:5, p('    %-26s %+9.5f (se %.5f, t %+5.2f) | live %+9.5f\n', n5{j}, b(j), se(j), b(j)/se(j), a5(j)); end
    for k = 1:size(C, 1)
        x = C{k, 2}; ok = ok0 & isfinite(x) & isfinite(L(x,2)) & isfinite(L(dlc,2));
        [b, se, ssr, T] = ols(y(ok), [x(ok) X5(ok,:) D(ok,:)]);
        p('%s  OLS: %+8.4f (se %.4f, t %+5.2f) | dWT(-1) leg %+8.4f (t %+5.2f), Y_GAP %+8.4f | T %d, SSR %.4e\n', C{k,1}, b(1), se(1), b(1)/se(1), b(3), b(3)/se(3), b(2), T, ssr);
        Z = [L(x,1) L(x,2) L(dlc,2) L(yg,1) - L(yg,2) X5 D]; Xr = [x X5 D];
        [bi, sei] = iv(y(ok), Xr(ok,:), Z(ok,:));
        p('%s  IV : %+8.4f (se %.4f, t %+5.2f) | first-stage R2 %.3f\n', blanks(numel(C{k,1})), bi(1), sei(1), bi(1)/sei(1), r2(x(ok), Z(ok,:)));
    end
end
% (c) the OUTPUT-GAP leg b3_c instrumented (Y_GAP contains C): instruments Y_GAP(-1), Y_GAP(-2), dlog C(-2), the four other legs
for xc = [false true]
    D = zeros(n, 0); if xc, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, end
    ok = ok0 & isfinite(L(yg,2)) & isfinite(L(dlc,2)); Z = [L(yg,1) L(yg,2) L(dlc,2) X5(:,2:5) D];
    [bi, sei] = iv(y(ok), [X5(ok,:) D(ok,:)], Z(ok,:));
    p('(c) b3_c IV %s: %+8.4f (se %.4f, t %+5.2f; t vs live 0.0265 %+5.2f) | first-stage R2 %.3f\n', string(xc), bi(1), sei(1), bi(1)/sei(1), (bi(1)-a5(1))/sei(1), r2(yg(ok), Z(ok,:)));
end
% (d)-(g) OPTION 2 (long rates): candidates in the host residual regression, full and ex-2020-21, OLS (rates lagged one quarter, so predetermined)
i10 = g('AU_I10Y_GAP'); ig = g('AU_I_GAP'); ilh = g('AU_I_LH'); pig = g('AU_PI_GAP');
CL = {'(d) 10y gap level (-1)', L(i10,1); '(e) 10y gap change (-1)', L(i10,1) - L(i10,2); '(f) 10y minus policy spread (-1)', L(i10,1) - L(ig,1); ...
      '(g) real 10y (10y - infl gap) (-1)', L(i10,1) - L(pig,1); '(h) housing lending rate change (-1)', L(ilh,1) - L(ilh,2)};
for xc = [false true]
    D = zeros(n, 0); if xc, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, end
    for k = 1:size(CL, 1)
        x = CL{k, 2}; ok = ok0 & isfinite(x); [b, se, ssr, T] = ols(y(ok), [x(ok) X5(ok,:) D(ok,:)]);
        p('%-40s ex-covid %d: %+9.5f (se %.5f, t %+5.2f) | T %d | memo sd(x) %.4f\n', CL{k,1}, xc, b(1), se(1), b(1)/se(1), T, std(x(ok)));
    end
end
% (d')-(g') the same with a CONSTANT, then a constant AND a linear trend (a level regressor in a growth equation can pick up a mean/trend)
tt = (1:n)'; one = ones(n,1);
for xc = [false true]
    D = zeros(n, 0); if xc, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, end
    for k = [1 3 4]
        x = CL{k, 2}; ok = ok0 & isfinite(x);
        [b1, se1] = ols(y(ok), [x(ok) one(ok) X5(ok,:) D(ok,:)]); [b2, se2] = ols(y(ok), [x(ok) one(ok) tt(ok) X5(ok,:) D(ok,:)]);
        p('%-40s ex-covid %d: +const %+9.5f (t %+5.2f; const t %+5.2f) | +const+trend %+9.5f (t %+5.2f; trend t %+5.2f)\n', CL{k,1}, xc, b1(1), b1(1)/se1(1), b1(2)/se1(2), b2(1), b2(1)/se2(1), b2(3)/se2(3));
    end
    ok = ok0; [b0, se0] = ols(y(ok), [one(ok) X5(ok,:) D(ok,:)]); p('    memo ex-covid %d: constant alone %+.5f (t %+5.2f)\n', xc, b0(1), b0(1)/se0(1));
end
% (i)-(j) OPTION 4 (target on ACTUAL household income): a target leg w*X_t reaches the host as ec*w*X_{t-1}; regress y on ec*X(-1) (+ const), so the
% coefficient IS w. X = AU_YH_DIS_REP (after-tax real disposable income gap) and AU_YH_INC_AGG (pre-tax aggregate income gap). BIC vs the record design.
CI = {'(i) target leg on YH_DIS_REP', ec*L(yd,1); '(j) target leg on YH_INC_AGG', ec*L(g('AU_YH_INC_AGG'),1)};
for xc = [false true]
    D = zeros(n, 0); if xc, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, end
    one = ones(n,1);
    for k = 1:size(CI, 1)
        x = CI{k, 2}; ok = ok0 & isfinite(x);
        [~, ~, s0, T] = ols(y(ok), [one(ok) X5(ok,:) D(ok,:)]); [b, se, s1] = ols(y(ok), [x(ok) one(ok) X5(ok,:) D(ok,:)]);
        p('%-34s ex-covid %d: w %+7.3f (se %.3f, t %+5.2f) | dBIC %+6.2f (negative favours the leg) | T %d\n', CI{k,1}, xc, b(1), se(1), b(1)/se(1), T*log(s1/s0) + log(T), T);
    end
end
p('memo: the target''s live real-rate leg is au_c_tw_i_live %.5f on AU_I_GAP and %.5f on AU_PI_GAP (x ec %.2f per quarter in the host)\n', pv('au_c_tw_i_live'), pv('au_c_tw_pi_live'), ec);
p('\nCONS HTM TIER0: DONE\n');
end
function [b, se, ssr, T] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); ssr = e'*e; se = sqrt(diag((ssr/(T-k))*inv(X'*X)));
end
function [b, se] = iv(y, X, Z)
Pz = Z*((Z'*Z)\Z'); Xh = Pz*X; b = (Xh'*X)\(Xh'*y); e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*inv(Xh'*Xh)));
end
function v = r2(x, Z)
b = Z\x; e = x - Z*b; v = 1 - (e'*e)/sum((x - mean(x)).^2);
end
