% ig7e_tilt_estimation -- ROW IG7e Tier 0, DIAGNOSIS ONLY: can the consumption target's income-composition tilts be estimated on the new
% ABS-based income flows (IG7a labour, IG7c property)? CWD dd_twin/model, the model of record.
% The target carries  sum_i beta_i*(x_i(-1) - YH(-1)),  i = labour, transfers net of fiscal, property, wealth, with YH the w_sav-weighted
% mean of the three INCOME gaps -- so the three income regressors are EXACTLY collinear (sum_i w_i*(x_i - YH) = 0) and only TWO income
% net tilts plus the wealth tilt are identified. The host reads TARGET(-1), so a change d_beta_i moves consumption growth at t by
% b0*d_beta_i*(x_i(t-2) - YH(t-2)). The history host residual r (the baseline's own calibrateresiduals inversion, current betas) is
% regressed on z_i = b0*(x_i(t-2) - YH(t-2)) for i = labour, property, wealth (transfers dropped: the collinear one), OLS + Newey-West(4).
% A significant estimate is a candidate re-estimate (doctrine: never impose against a significant estimate); an insignificant one keeps the
% imposed family value (production's own treatment of beta_cp).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')));
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig7e_tilt_estimation.txt');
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
b0 = ip('au_ecm_pac_consumption');
r = res{'res_AU_HH_COR'}.data; d0 = res.dates(1); n = numel(r);
g = @(nm) dbase{nm}(d0-2:d0+n-3).data;   % the (t-2) value for each residual date t
yh = g('AU_YH_INC_AGG');
Z = b0*[g('AU_WT_H_REAL_GAP') - yh, g('AU_PROP_H_REAL_GAP') - yh, g('AU_WEALTH_GAP') - yh];
ok = all(isfinite([r Z]), 2); y = r(ok); X = [ones(sum(ok), 1) Z(ok, :)];
bh = X\y; e = y - X*bh; T = numel(y); k = size(X, 2);
% Newey-West, 4 lags
S = (X.*e)'*(X.*e);
for L = 1:4, w = 1 - L/5; G = (X(L+1:end,:).*e(L+1:end))'*(X(1:end-L,:).*e(1:end-L)); S = S + w*(G + G'); end
V = (X'*X)\S/(X'*X); se = sqrt(diag(V)); tt = bh./se;
fprintf(fid, 'ig7e_tilt_estimation | %s | host residual res_AU_HH_COR on b0*(x_i(t-2) - YH(t-2)), %s..%s, T = %d, b0 = %.4f\n', ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), char(res.dates(find(ok, 1))), char(res.dates(find(ok, 1, 'last'))), T, b0);
fprintf(fid, 'current betas: beta_cl %.4f beta_ct %.4f beta_cp %.4f au_c_w %.4f (sum %.4f)\n', ip('beta_cl'), ip('beta_ct'), ip('beta_cp'), ip('au_c_w'), ip('beta_cl') + ip('beta_ct') + ip('beta_cp') + ip('au_c_w'));
lab = {'constant', 'd_beta labour (net of transfers)', 'd_beta property (net of transfers)', 'd_beta wealth'};
for j = 1:k, fprintf(fid, '  %-36s %+9.4f  se %8.4f  t %+7.2f\n', lab{j}, bh(j), se(j), tt(j)); end
fprintf(fid, 'R2 %.4f; residual sd %.5f; regressor sd (before b0): labour %.4f property %.4f wealth %.4f\n', 1 - var(e)/var(y), std(e), std(Z(ok,1))/b0, std(Z(ok,2))/b0, std(Z(ok,3))/b0);
fprintf(fid, 'READ: |t| >= 2 is significant (a candidate re-estimate, adding-up kept by moving the transfers tilt); otherwise the imposed value stands.\n');
fprintf(fid, 'DONE\n');
