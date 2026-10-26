function sp_dy2b_est(out)
% sp_dy2b_est -- ROW SP.DY2b Part A (PREREG_SP_DY2b.md): the financial-wealth valuation coefficient on the cost of equity vs the short rate, on the
% fiscal block's own history (dbase_updated). Token 'SP_DY2B EST: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
txt = fileread(fullfile(R, 'model', 'consumption_joint.mod'));
pv = @(n) str2double(regexp(txt, ['(?m)^' n ' = ([^;]+);'], 'tokens', 'once'));
th = pv('au_theta_fw'); sf = pv('au_s_fw'); ay0 = pv('au_alpha_fw_y'); ai0 = pv('au_alpha_fw_i');
db = dseries(fullfile(R, 'data', 'dbase_updated.mat'));
fw = db.AU_FWSTOCK_GAP.data; sh = db.AU_S_H_GAP.data; yg = db.AU_Y_GAP.data; ig = db.AU_I_GAP.data; ic = db.AU_I_COE_GAP.data; rf = db.res_AU_FW.data;
L = @(x) [NaN; x(1:end-1)];
y = fw - (1 - th)*L(fw) - sf*L(sh);
k = find(isfinite(y) & isfinite(L(yg)) & isfinite(L(ig)) & isfinite(L(ic)) & abs(rf) > 0);   % the block's window: where it stored a residual
p('SP_DY2B EST | %s | theta_fw %.4f s_fw %.4f | record alpha_y %.3f alpha_i %.3f | window %s..%s N %d\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), th, sf, ay0, ai0, ...
  char(db.dates(k(1))), char(db.dates(k(end))), numel(k));
Lyg = L(yg); Lig = L(ig); Lic = L(ic);
r0 = y(k) - ay0*Lyg(k) - ai0*Lig(k)/100; c0 = max(abs(r0 - rf(k)));
p('C0: max |residual(here, record coefficients) - res_AU_FW(block)| = %.2e -> %s\n', c0, string(c0 < 1e-10));
X = {[Lyg(k), Lig(k)/100], [Lyg(k), Lic(k)/100], [Lyg(k), Lig(k)/100, Lic(k)/100]};
N = {{'alpha_y', 'alpha_i (I_GAP)'}, {'alpha_y', 'alpha_c (I_COE_GAP)'}, {'alpha_y', 'alpha_i (I_GAP)', 'alpha_c (I_COE_GAP)'}};
A = {[ay0, ai0], [ay0, NaN], [ay0, ai0, NaN]};
for j = 1:3
    Xj = X{j}; b = Xj \ y(k); e = y(k) - Xj*b; s2 = (e'*e)/(numel(k) - size(Xj, 2)); se = sqrt(diag(s2*inv(Xj'*Xj))); %#ok<MINV>
    r2 = 1 - (e'*e)/sum((y(k) - mean(y(k))).^2);
    p('\n(%d) R2 %.3f | residual s.e. %.5f\n', j, r2, sqrt(s2));
    for i = 1:numel(b)
        an = A{j}(i); ta = NaN; if isfinite(an), ta = (b(i) - an)/se(i); end
        p('    %-22s %+9.4f (s.e. %.4f, t vs 0 %+6.2f, t vs record %+6.2f)\n', N{j}{i}, b(i), se(i), b(i)/se(i), ta);
    end
end
p('correlation of the two rate legs on the window: %.3f\n', corr(Lig(k), Lic(k)));
p('SP_DY2B EST: DONE\n');
end
