% n22_kacc_fit -- ROW E1-c's measurement, made POST-PILOT because the in-block fit is not buildable (§1.-606: the host's cash-flow
% histories are built by fiscal.m, after consumption.m). CWD auspac/model, the model of record, dbase_updated.mat from a FULL pilot.
% IG7e's idiom: the history host residual r (calibrateresiduals inversion at the live speeds) regressed on the host's own speed
% regressors, so the coefficients are the DEVIATIONS from the live speeds:
%   r_t = d_ec*(AU_HH_TARGET(t-1) - log C(t-1)) + d_L1*dlog C(t-1) + e_t     (no constant: the host has none; a constant variant printed)
% OLS + Newey-West(4). ⚠ LIMIT, named: the PAC expectation term's h-vector is held at the live speeds, so this is the fit CONDITIONAL on
% the expectation term (the NLS would re-derive it). A significant deviation is a candidate for the post-pilot estimation stage.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'n22: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', 'n22_kacc_fit.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
for r = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_N_MKT','res_AU_PQ_NM','res_AU_PQ_C','res_AU_I10Y','res_AU_S_GAP','res_AU_W','res_AU_X_NR','res_AU_X_RES','res_AU_M','res_AU_G','res_AU_U_GAP','res_AU_KB','res_AU_KH','res_AU_HD_GAP'}
    dbase{r{1}} = [];
end
dbase = equation.evaluate(dbase, pe_eval_names()); dbase = dbase(dates('1994Q1'):dbase.dates(end));
mv = intersect(dbase.name, [M_.endo_names; M_.exo_names]); obs = all(isfinite(dbase{mv{:}}.data), 2);
last = dbase.dates(find(obs, 1, 'last')); firstinv = max(dates('1995Q1'), dbase.dates(find(obs, 1, 'first')));
[dbi, info] = checkdatabaseforinversion(dbase(firstinv:last), M_); [res, ~] = calibrateresiduals(dbi(firstinv+2:last), info, M_);
ip = @(n) M_.params(strcmp(M_.param_names, n));
r = res{'res_AU_IB_NM'}.data; d0 = res.dates(1); n = numel(r);
g = @(nm, k) dbase{nm}(d0-k:d0+n-1-k).data;
Z = g('AU_Q_GAP', 1);
ok = all(isfinite([r Z]), 2); y = r(ok);
fprintf(fid, 'n22_kacc_fit | %s | model %s | res_AU_IB_NM on AU_Q_GAP(-1), %s..%s, T = %d | live kacc %.4f\n', ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), ...
        char(res.dates(find(ok, 1))), char(res.dates(find(ok, 1, 'last'))), sum(ok), ip('au_binv_kacc'));
for v = 1:2
    if v == 1, X = Z(ok, :); lab = {'d_kacc'}; hd = 'NO CONSTANT (the host''s own form)';
    else, X = [ones(sum(ok), 1) Z(ok, :)]; lab = {'constant', 'd_kacc'}; hd = 'WITH A CONSTANT (variant)'; end
    bh = X\y; e = y - X*bh; S = (X.*e)'*(X.*e);
    for L = 1:4, w = 1 - L/5; G = (X(L+1:end,:).*e(L+1:end))'*(X(1:end-L,:).*e(1:end-L)); S = S + w*(G + G'); end
    V = (X'*X)\S/(X'*X); se = sqrt(diag(V)); tt = bh./se;
    fprintf(fid, '\n-- %s\n', hd);
    for j = 1:numel(bh), fprintf(fid, '  %-10s %+9.5f  se %8.5f  t %+6.2f\n', lab{j}, bh(j), se(j), tt(j)); end
    fprintf(fid, '  implied kacc %.4f; SSR ratio %.4f\n', ip('au_binv_kacc') + bh(end), (e'*e)/(y'*y));
end
% ---- detrending variants (production's estimator detrended the gap: it trends on history)
zt = Z(ok); tt0 = (1:numel(zt))'; bt = [ones(numel(zt),1) tt0] \ zt; zd = zt - [ones(numel(zt),1) tt0]*bt;
fprintf(fid, '\nAU_Q_GAP(-1) on history: first %+.4f last %+.4f, linear trend %+.5f per q, sd %.4f; detrended sd %.4f\n', zt(1), zt(end), bt(2), std(zt), std(zd));
for v = 3:4
    if v == 3, X = [ones(numel(y),1) tt0 zt]; lab = {'constant', 'trend', 'd_kacc'}; hd = 'WITH CONSTANT + LINEAR TREND';
    else, X = zd; lab = {'d_kacc on the linearly DETRENDED gap'}; hd = 'DETRENDED GAP, no constant'; end
    bh = X\y; e = y - X*bh; S = (X.*e)'*(X.*e);
    for L = 1:4, w = 1 - L/5; G = (X(L+1:end,:).*e(L+1:end))'*(X(1:end-L,:).*e(1:end-L)); S = S + w*(G + G'); end
    V = (X'*X)\S/(X'*X); se = sqrt(diag(V)); tq = bh./se;
    fprintf(fid, '\n-- %s\n', hd);
    for j = 1:numel(bh), fprintf(fid, '  %-38s %+9.5f  se %8.5f  t %+6.2f\n', lab{j}, bh(j), se(j), tq(j)); end
    fprintf(fid, '  implied kacc %.4f\n', ip('au_binv_kacc') + bh(end));
end
fprintf(fid, '\nREAD: |t| >= 1.96 on a deviation = the live speed is REJECTED on the auspac history (a candidate for the post-pilot stage); otherwise it stands.\nDONE\n');
