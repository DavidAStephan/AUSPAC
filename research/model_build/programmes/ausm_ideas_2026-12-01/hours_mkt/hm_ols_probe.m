% hm_ols_probe -- ROW HM pre-build probe (register 1.-1250 option (a)): the hours-per-worker law estimated exactly as supply.m's
% ROW SP.C1 block (H = c + b*H(-1) + a*X, ex-2020Q1-2021Q4 with one dummy per quarter), with X = AU_Y_GAP (the record) and
% X = AU_YHAT_NM_DEM/0.583 (the market sector's own gap, as the hiring target reads it). CWD = auspac/blocks. Read-only.
here = fileparts(mfilename('fullpath'));
dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
H = dbase.AU_H_GAP.data; q = dbase.dates.strings; q = q(:);
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
Xs = {'AU_Y_GAP', dbase.AU_Y_GAP.data; 'AU_YHAT_NM_DEM/0.583', dbase.AU_YHAT_NM_DEM.data/0.583};
fid = fopen(fullfile(here, 'hm_ols_probe.txt'), 'w');
fprintf(fid, 'ROW HM probe: hours per worker, SP.C1 construction (ex-2020Q1-2021Q4, quarter dummies)\n');
for j = 1:size(Xs, 1)
    X = Xs{j, 2};
    t = (2:numel(H))'; Z = [ones(numel(t),1), H(t-1), X(t)];
    ii = find(cov(t)); D = zeros(numel(t), numel(ii)); for k = 1:numel(ii), D(ii(k), k) = 1; end
    Z = [Z D]; y = H(t); ok = all(isfinite([y Z]), 2); Z = Z(ok, :); y = y(ok);
    b = Z \ y; e = y - Z*b; s2 = (e'*e)/(numel(y) - size(Z,2)); se = sqrt(diag(s2*inv(Z'*Z))); %#ok<MINV>
    r2 = 1 - (e'*e)/sum((y - mean(y)).^2);
    fprintf(fid, '  X = %-22s a %+.5f (t %.2f; vs 0.50 %+.2f) | H(-1) %+.5f (t %.2f) -> au_rho_h %.4f | long-run a/(1-b) %.4f | R2 %.4f | T %d | s %.3e\n', ...
            Xs{j,1}, b(3), b(3)/se(3), (b(3)-0.5)/se(3), b(2), b(2)/se(2), b(2)+0.10, b(3)/(1-b(2)), r2, numel(y), sqrt(s2));
    fprintf(fid, '    sample X: mean %+.4e s.d. %.4e, corr with AU_Y_GAP %.3f\n', mean(X(isfinite(X))), std(X(isfinite(X))), ...
            corr(X(isfinite(X) & isfinite(dbase.AU_Y_GAP.data)), dbase.AU_Y_GAP.data(isfinite(X) & isfinite(dbase.AU_Y_GAP.data))));
end
fclose(fid);
fprintf('HM PROBE DONE\n');
