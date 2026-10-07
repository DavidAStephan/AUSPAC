% e1_inst_fits -- PHASE P6 E1-inst: the estimation instrument for the unfitted backward hosts (imports, non-resource exports, wages),
% measured on the pilot's own history (auspac/data/dbase_updated.mat) with the LIVE parameter values (aux/auspac_model_object.json).
% Each host is fitted CONDITIONAL on its imposed legs, exactly in the compiled equation's form (no constant the equation lacks); classical
% OLS s.e. (dyn_ols's own convention); range from 1995Q1, the blocks' own start. Adoption is by rule (|t| >= 1.96) in each host's own row;
% this script adopts nothing. The wage EC speed is lambda_rw_lvl, a CLOSED item (register §5) -- not estimated; the wage lag is estimated
% under the equation's dynamic-homogeneity restriction (au_w_anchor = au_w_prod_sr = 1 - au_w_pac_L1, asserted on the live values).
% Run from the repo root: matlab -batch "addpath('research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools'); e1_inst_fits"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config();
J = jsondecode(fileread('auspac/aux/auspac_model_object.json')); P = @(n) J.param(strcmp({J.param.name}, n)).value;
db = load('auspac/data/dbase_updated.mat'); if isfield(db, 'dbase'), db = db.dbase; end
if ~isa(db, 'dseries'), db = dseries('auspac/data/dbase_updated.mat'); end
out = 'research/model_build/programmes/dd_form_production_workflow_2026-09-25/evidence/e1_inst_fits.txt'; fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
fprintf(fid, 'e1_inst_fits | %s | auspac model_object stamp: %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), jsonencode(J.stamp));
v = @(n) db.(n).data; L = @(x) [NaN; x(1:end-1)]; D = @(x) [NaN; diff(x)];
t0 = find(db.dates == dates('1995Q1'));
% ---- imports: dlog M = g_m/100 + ecm*(M_O(-1) - log M(-1)) + L1*(dlog M(-1) - g_m/100) + dIAD - G_IAD
lm = log(v('AU_M')); gm = P('au_g_m')/100;
y = D(lm) - gm - (D(v('AU_IAD_L')) - v('AU_G_IAD')); X = [L(v('AU_M_O')) - L(lm), L(D(lm)) - gm];
report(fid, 'IMPORTS (unit demand elasticity imposed in the target; the demand leg dIAD - G_IAD imposed 1:1)', {'au_ecm_pac_m', 'au_m_pac_L1'}, [P('au_ecm_pac_m'), P('au_m_pac_L1')], y, X, t0);
% ---- non-resource exports: dlog X_NR = g_x/100 + ecm*X_NR_GAP(-1) + L1*(dlog X_NR(-1) - g_x/100) + (x_us*YHAT_US/100 + x_fx*S_GAP/100 + x_ag*X_AG_USE)/(1-w_x_res)
lx = log(v('AU_X_NR')); gx = P('au_g_x')/100;
fx = (P('au_x_us')*v('AU_YHAT_US')/100 + P('au_x_fx')*v('AU_S_GAP')/100 + P('au_x_ag_val')*v('AU_X_AG_USE'))/(1 - P('au_w_x_res'));
y = D(lx) - gx - fx; X = [L(v('AU_X_NR_O') - lx), L(D(lx)) - gx];
report(fid, 'NON-RESOURCE EXPORTS (foreign demand, FX and farm legs imposed at their live values)', {'au_ecm_pac_x', 'au_x_pac_L1'}, [P('au_ecm_pac_x'), P('au_x_pac_L1')], y, X, t0);
% ---- wages: dlog W = L1*dlog W(-1) + (1-L1)*(PIBAR/100 + dPROD) - kappa*PV_U/100 - rw*dRW(-1) - ecm*RW(-1) + mspill*(dlog IB_M - g_km/100 - DLN_KM)
L1w = P('au_w_pac_L1'); assert(abs(P('au_w_anchor') - (1 - L1w)) < 1e-12 && abs(P('au_w_prod_sr') - (1 - L1w)) < 1e-12, 'e1_inst: wage homogeneity not in the live values');
lw = log(v('AU_W')); nom = v('AU_PIBAR')/100 + D(v('AU_PROD_LAB'));
imp = -P('au_w_kappa')*v('AU_PV_U')/100 - P('au_w_rw_gap')*L(D(v('AU_RW_L'))) - P('au_ecm_pac_w')*L(v('AU_RW_L')) + P('au_wage_mspill')*(D(log(v('AU_IB_M'))) - P('au_g_km')/100 - v('AU_DLN_KM'));
y = D(lw) - nom - imp; X = L(D(lw)) - nom;
report(fid, 'WAGES (lag under dynamic homogeneity; EC speed lambda_rw_lvl CLOSED, held; slope, rw-gap and spill legs held)', {'au_w_pac_L1'}, L1w, y, X, t0);
fprintf(fid, '\nE1-INST FITS: DONE\n'); fprintf('e1_inst -> %s\n', out);

function report(fid, tag, names, live, y, X, t0)
    k = isfinite(y) & all(isfinite(X), 2); k(1:t0-1) = false; yy = y(k); XX = X(k, :);
    b = XX \ yy; e = yy - XX*b; s2 = (e'*e)/(numel(yy) - size(XX, 2)); se = sqrt(diag(s2*inv(XX'*XX))); t = b./se;
    fprintf(fid, '\n==== %s  (T %d)\n', tag, numel(yy));
    for i = 1:numel(names)
        ad = 'KEEP (|t| < 1.96)'; if abs(t(i)) >= 1.96, ad = 'SIGNIFICANT -> adopt by R89'; end
        fprintf(fid, '  %-16s live %+.6f   conditional %+.6f  (s.e. %.6f, t %+.2f)   %s\n', names{i}, live(i), b(i), se(i), t(i), ad);
    end
    e0 = yy - XX*live(:); fprintf(fid, '  SSR live %.6e   SSR fitted %.6e   (ratio %.4f)\n', e0'*e0, e'*e, (e'*e)/(e0'*e0));
end
