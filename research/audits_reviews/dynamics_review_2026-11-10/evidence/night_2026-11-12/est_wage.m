% est_wage -- review row 3.5, offline: the wage Phillips slope in the SIMULATED form (AU_U_GAP(-1), percent points), under dynamic homogeneity.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
db = dseries('/Users/davidstephan/Documents/AUSPAC/auspac/data/dbase_updated.mat');
d0 = db.dates(1); n = db.nobs; q = d0:(d0+n-1);
w = 100*[NaN; diff(log(db.AU_W.data))]; p = 100*[NaN; diff(log(db.AU_PQ.data))]; pr = 100*[NaN; diff(db.AU_PROD_LAB.data)]; ug = db.AU_U_GAP.data;
tar = 0.625 * ones(n,1); if ismember('AU_PITAR_DEV', db.name), tar = tar + db.AU_PITAR_DEV.data; end
r0 = find(q == dates('1995Q1')); r1 = find(q == dates('2026Q1'));
cv = false(n,1); cv(find(q == dates('2020Q1')):find(q == dates('2021Q4'))) = true;
lag = @(x) [NaN; x(1:end-1)];
V = {'ex 2020-21: L1, index, slope free; prod 1-L1', 1, 'free'; 'ex 2020-21: L1 0.14, index 0.14 imposed; slope only', 1, 'imp'; 'full sample: free', 0, 'free'; 'full: imposed', 0, 'imp'; 'ex 2020-21, from 2000Q1: free', 2, 'free'; 'ex 2020-21, from 2000Q1: imposed', 2, 'imp'};
for k = 1:size(V,1)
    t = (r0:r1)'; if V{k,2} >= 1, t = t(~cv(t) & ~cv(t-1)); end, if V{k,2} == 2, t = t(q(t) >= dates('2000Q1')); end
    wl = lag(w); pl = lag(p); ul = lag(ug);
    if strcmp(V{k,3}, 'free')
        % w - tar - pr = L1*(wl - tar - pr) + ix*(pl - tar) - s*ul     (anchor = 1-L1-ix, prod_sr = 1-L1)
        y = w(t) - tar(t) - pr(t); X = [wl(t) - tar(t) - pr(t), pl(t) - tar(t), -ul(t)]; nm = {'L1', 'index', 'slope'};
    else
        y = w(t) - 0.14*wl(t) - 0.72*tar(t) - 0.14*pl(t) - 0.86*pr(t); X = -ul(t); nm = {'slope'};
    end
    kp = isfinite(y) & all(isfinite(X),2); y = y(kp); X = X(kp,:);
    b = X\y; e = y - X*b; s2 = e'*e/(numel(y)-numel(b)); se = sqrt(diag(s2*inv(X'*X)));
    fprintf('%-52s T %3d:', V{k,1}, numel(y)); for j = 1:numel(b), fprintf(' %s %+.4f (se %.4f, t %.2f)', nm{j}, b(j), se(j), b(j)/se(j)); end
    fprintf(' | slope t vs 0.058: %+.2f | DW %.2f\n', (b(end)-0.058)/se(end), sum(diff(e).^2)/sum(e.^2));
end
disp('EST WAGE: DONE');
