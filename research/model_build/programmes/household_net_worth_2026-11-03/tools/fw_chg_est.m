function fw_chg_est(out)
% fw_chg_est -- item 1 Tier 0 (§1.-1124): household financial wealth revalued on the CHANGE in the cost of equity (the ECB-MC form,
% FWN = FWN(-1)*sum s_j*Y_j(-1)/Y_j + net lending) against the record's LEVEL leg on the short-rate gap (and SP.DY2b's level cost-of-equity leg).
% The sp_dy2b_est.m frame: the fiscal block's own history (dbase_updated), y = FW - (1-theta)FW(-1) - s_fw*S_H(-1), theta and s_fw held.
% BARS (fixed before the run): PASS iff the change coefficient is negative with |t| >= 2 in the law's timing (dCOE(-1), the law's lag convention);
% with the level leg alongside, if the level leg's |t| < 2 the change form REPLACES it, otherwise it is ADDED. Token 'FW CHG EST: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
txt = fileread(fullfile(R, 'model', 'consumption_joint.mod'));
pv = @(n) str2double(regexp(txt, ['(?m)^' n ' = ([^;]+);'], 'tokens', 'once'));
th = pv('au_theta_fw'); sf = pv('au_s_fw'); ay0 = pv('au_alpha_fw_y'); ai0 = pv('au_alpha_fw_i');
db = dseries(fullfile(R, 'data', 'dbase_updated.mat'));
fw = db.AU_FWSTOCK_GAP.data; sh = db.AU_S_H_GAP.data; yg = db.AU_Y_GAP.data; ig = db.AU_I_GAP.data; ic = db.AU_I_COE_GAP.data; rf = db.res_AU_FW.data;
i10 = db.AU_I10Y_GAP.data;
L = @(x) [NaN; x(1:end-1)]; D = @(x) x - L(x);
y = fw - (1 - th)*L(fw) - sf*L(sh);
k = find(isfinite(y) & isfinite(L(yg)) & isfinite(L(ig)) & isfinite(L(D(ic))) & abs(rf) > 0);
p('FW CHG EST | %s | theta_fw %.4f s_fw %.4f | record alpha_y %.3f alpha_i %.3f | window %s..%s N %d | rate gaps in %%/q, /100 visible\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), th, sf, ay0, ai0, char(db.dates(k(1))), char(db.dates(k(end))), numel(k));
Lyg = L(yg); Lig = L(ig)/100; Lic = L(ic)/100; dc0 = D(ic)/100; dc1 = L(D(ic))/100; d10 = L(D(i10))/100;
c0 = max(abs(y(k) - ay0*Lyg(k) - ai0*Lig(k) - rf(k))); p('C0 (the record law reproduces res_AU_FW): %.2e -> %s\n', c0, string(c0 < 1e-10));
specs = { 'record: Y, I_GAP level',                {Lyg, Lig},          {'alpha_y','I_GAP level'};
          'SP.DY2b: Y, COE level',                 {Lyg, Lic},          {'alpha_y','COE level'};
          'CHANGE (law timing): Y, dCOE(-1)',      {Lyg, dc1},          {'alpha_y','dCOE(-1)'};
          'CHANGE (same quarter): Y, dCOE',        {Lyg, dc0},          {'alpha_y','dCOE(0)'};
          'CHANGE + record level: Y, dCOE(-1), I',  {Lyg, dc1, Lig},     {'alpha_y','dCOE(-1)','I_GAP level'};
          'CHANGE + COE level: Y, dCOE(-1), COE',   {Lyg, dc1, Lic},     {'alpha_y','dCOE(-1)','COE level'};
          '10y change: Y, dI10Y(-1)',              {Lyg, d10},          {'alpha_y','dI10Y(-1)'} };
for j = 1:size(specs, 1)
    Xj = cell2mat(cellfun(@(v) v(k), specs{j,2}, 'UniformOutput', false)); b = Xj \ y(k); e = y(k) - Xj*b; s2 = (e'*e)/(numel(k) - size(Xj, 2));
    se = sqrt(diag(s2*inv(Xj'*Xj))); r2 = 1 - (e'*e)/sum((y(k) - mean(y(k))).^2); %#ok<MINV>
    p('\n(%d) %-40s R2 %.3f | residual s.e. %.5f\n', j, specs{j,1}, r2, sqrt(s2));
    for i = 1:numel(b), p('    %-14s %+9.4f (s.e. %.4f, t %+6.2f)\n', specs{j,3}{i}, b(i), se(i), b(i)/se(i)); end
end
p('\nsd of the regressors on the window: dCOE(-1) %.5f, COE level %.5f, I_GAP level %.5f (fraction of %%/q /100)\n', std(dc1(k)), std(Lic(k)), std(Lig(k)));
p('FW CHG EST: DONE\n');
end
