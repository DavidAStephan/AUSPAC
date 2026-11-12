% est_rule -- review row 5.1, offline: the policy rule in policy.m's frame, sample variants. CWD anywhere.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
db = dseries('/Users/davidstephan/Documents/AUSPAC/auspac/data/dbase_updated.mat');
d0 = db.dates(1); n = db.nobs; q = d0:(d0+n-1);
ig = db.AU_I_GAP.data; ug = db.AU_U_GAP.data;
pq = db.AU_PQ.data; tar = 100*[NaN; diff(log(pq))] - 0.625; if ismember('AU_PITAR_DEV', db.name), tar = tar - db.AU_PITAR_DEV.data; end
r0 = find(q == dates('1995Q1')); r1 = find(q == dates('2026Q1'));
fl = false(n,1); fl(find(q == dates('2020Q2')):find(q == dates('2022Q1'))) = true;
u_fix = -0.0273056;
V = {'full, free u', 0, 0, 0; 'full, u fixed', 0, 1, 0; 'ex floor, free u', 1, 0, 0; 'ex floor, u fixed', 1, 1, 0; 'ex floor, 2 lags, free u', 1, 0, 1; 'ex floor, 2 lags, u fixed', 1, 1, 1; 'to 2019Q4, free u', 2, 0, 0; 'to 2019Q4, u fixed', 2, 1, 0};
for k = 1:size(V,1)
    t = (r0:r1)'; if V{k,2} == 1, t = t(~fl(t) & ~fl(t-1)); elseif V{k,2} == 2, t = t(q(t) <= dates('2019Q4')); end
    y = ig(t); X = [ig(t-1), tar(t-1)]; nm = {'rho', 'pi_r'};
    if V{k,4}, X = [X, ig(t-2)]; nm{end+1} = 'rho2'; if V{k,2} == 1, kp = ~fl(t-2); y = y(kp); X = X(kp,:); t = t(kp); end, end
    if V{k,3}, y = y - u_fix*ug(t-1); else, X = [X, ug(t-1)]; nm{end+1} = 'u_r'; end
    kp = isfinite(y) & all(isfinite(X),2); y = y(kp); X = X(kp,:);
    b = X\y; e = y - X*b; s2 = e'*e/(numel(y)-numel(b)); se = sqrt(diag(s2*inv(X'*X)));
    rs = b(1); if V{k,4}, rs = b(1) + b(3); end
    dw = sum(diff(e).^2)/sum(e.^2);
    fprintf('%-28s T %3d:', V{k,1}, numel(y)); for j = 1:numel(b), fprintf(' %s %+.4f (se %.4f)', nm{j}, b(j), se(j)); end
    if V{k,4}, c = s2*inv(X'*X); sers = sqrt(c(1,1)+c(3,3)+2*c(1,3)); else, sers = se(1); end
    fprintf(' | sum rho %.4f (se %.4f, t vs 0.92 %+.2f) LR pi %.3f DW %.2f\n', rs, sers, (rs-0.92)/sers, b(2)/(1-rs), dw);
end
disp('EST RULE: DONE');
