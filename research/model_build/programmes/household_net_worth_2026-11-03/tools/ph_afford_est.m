function ph_afford_est(out)
% ph_afford_est -- item 4 Tier 0 (§1.-1124): does the house-price equilibrium read income per unit of housing stock, as ECB-MC's does
% (log OS_RPPD = c + beta*(log real income - log housing stock) + beta_u*log user cost)? Frame: the record's AU_DLN_PH law on the dwelling block's
% history (dbase_updated), the ported coefficients held, and the whole law free (OLS). C0: sd(AU_DLN_PH) equals the block report's printed 0.02026.
% X = AU_YH_DIS_REP - (log AU_KH - AU_YSTAR_L): income relative to potential less the housing stock relative to potential = log(income/stock) + const,
% linearly de-trended as AU_PH_GAP's history is. Entering PH_EQ with loading beta, the law gains +lambda*beta*X(-1).
% BAR (fixed before the run): BUILD iff beta > 0 with |t| >= 2 in the held frame AND X's coefficient > 0 with |t| >= 2 in the free law. Token 'PH AFFORD EST: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
txt = fileread(fullfile(R, 'model', 'consumption_joint.mod'));
pv = @(n) str2double(regexp(txt, ['(?m)^' n ' = ([^;]+);'], 'tokens', 'once'));
rho = pv('au_rho_ph'); ay = pv('au_alpha_ph_y'); ar = pv('au_alpha_ph_r'); lam = pv('au_lambda_ph'); ahd = pv('au_alpha_ph_hd'); dw = pv('au_dwei_on');
db = dseries(fullfile(R, 'data', 'dbase_updated.mat')); g = @(n) db.(n).data; L = @(x) [NaN; x(1:end-1)];
dl = g('AU_DLN_PH'); ph = g('AU_PH_GAP'); eq = g('AU_PH_EQ'); hd = g('AU_HD_GAP'); yg = g('AU_Y_GAP');
rr = (L(g('AU_I_GAP')) - (dw*(L(g('AU_BS_PI_GAP')) + g('X_AU_PIWEDGE_L')) + (1-dw)*L(g('AU_PI_GAP'))))/100;
law = rho*L(dl) + ay*L(yg) + ar*rr - lam*(L(ph) - L(eq)) + ahd*L(hd);
res = dl - law;
X = g('AU_YH_DIS_REP') - (log(g('AU_KH')) - g('AU_YSTAR_L'));
k = find(isfinite(res) & isfinite(L(X)));
t = (1:numel(X))'; bb = [ones(numel(k),1) t(k)]; Xd = nan(size(X)); Xd(k) = X(k) - bb*(bb\X(k)); LX = L(Xd);
k = k(isfinite(LX(k)));
p('PH AFFORD EST | %s | rho %.4f alpha_y %.3f alpha_r %.4f lambda %.4f alpha_hd %.4f | window %s..%s N %d\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), ...
  rho, ay, ar, lam, ahd, char(db.dates(k(1))), char(db.dates(k(end))), numel(k));
ka = isfinite(dl); p('C0 (the dbase holds no res_AU_DLN_PH): sd(AU_DLN_PH) over its history %.5f against the dwelling block report''s 0.02026 -> %s\n', std(dl(ka)), string(abs(std(dl(ka)) - 0.02026) < 5e-6));
p('sd X (de-trended log income/stock) %.4f; sd PH_GAP %.4f; corr(X, PH_GAP) %.3f\n', std(Xd(k)), std(ph(k)), corr(Xd(k), ph(k)));
[b, se] = ols1(res(k), LX(k)); p('\nHELD frame: res = c*X(-1); c %+.5f (s.e. %.5f, t %+.2f) -> beta = c/lambda %+.4f (t %+.2f)\n', b, se, b/se, b/lam, b/se);
[b, se] = ols1(res(k), [LX(k) ones(numel(k),1)]); p('HELD frame + const: c %+.5f (t %+.2f), beta %+.4f\n', b(1), b(1)/se(1), b(1)/lam);
Z = [L(dl) rr L(ph) L(eq) L(hd) LX ones(size(dl))]; nm = {'DLN_PH(-1)','real rate','PH_GAP(-1)','PH_EQ(-1)','HD_GAP(-1)','X(-1)','const'};
[b, se, e] = ols1(dl(k), Z(k,:)); p('\nFREE law (OLS): residual s.e. %.5f\n', sqrt(e'*e/(numel(k)-size(Z,2))));
for i = 1:numel(b), p('    %-12s %+9.4f (s.e. %.4f, t %+6.2f)\n', nm{i}, b(i), se(i), b(i)/se(i)); end
p('  implied lambda %.4f (record %.4f), implied beta = X coef / lambda %+.4f\n', -b(3), lam, -b(6)/b(3));
Z2 = Z(:, [1 2 3 4 5 7]); [b2, se2, e2] = ols1(dl(k), Z2(k,:)); p('FREE law without X: residual s.e. %.5f; PH_GAP(-1) %+.4f (t %+.2f)\n', sqrt(e2'*e2/(numel(k)-size(Z2,2))), b2(3), b2(3)/se2(3));
p('PH AFFORD EST: DONE\n');
end
function [b, se, e] = ols1(y, X), b = X\y; e = y - X*b; s2 = e'*e/(numel(y)-size(X,2)); se = sqrt(diag(s2*inv(X'*X))); end
