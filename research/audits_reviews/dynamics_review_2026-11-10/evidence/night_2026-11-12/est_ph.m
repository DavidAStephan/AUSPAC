% est_ph -- review row 4.3, offline: the house-price law on Australian data (the model's own regressors from dbase_updated).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
db = dseries('/Users/davidstephan/Documents/AUSPAC/auspac/data/dbase_updated.mat');
d0 = db.dates(1); n = db.nobs; q = d0:(d0+n-1); lag = @(x) [NaN; x(1:end-1)];
g = @(nm) db.(nm).data; has = @(nm) ismember(nm, db.name);
dph = g('AU_DLN_PH'); phg = g('AU_PH_GAP'); rr = (g('AU_I_GAP') - g('AU_PI_GAP'))/100; hd = g('AU_HD_GAP'); yg = g('AU_Y_GAP');
peq = zeros(n,1); if has('AU_PH_EQ'), peq = g('AU_PH_EQ'); end
fprintf('sd dph %.4f, sd ph_gap %.4f, sd ph_eq %.4f, sd rr %.5f, sd hd %.4f; first finite dph %s\n', nanstd(dph), nanstd(phg), nanstd(peq), nanstd(rr), nanstd(hd), char(q(find(isfinite(dph),1))));
L1 = lag(dph); L2 = lag(rr); L3 = lag(phg) - lag(peq); L4 = lag(hd); L5 = lag(yg);
r0 = find(q == dates('1995Q1')); r1 = find(q == dates('2026Q1'));
cv = false(n,1); cv(find(q == dates('2020Q1')):find(q == dates('2021Q4'))) = true;
V = {'full', 0; 'ex 2020-21', 1; 'to 2019Q4', 2};
for k = 1:3
    t = (r0:r1)'; if V{k,2} == 1, t = t(~cv(t)); elseif V{k,2} == 2, t = t(q(t) <= dates('2019Q4')); end
    for form = 1:3
        y = dph(t); nm = {'rho', 'alpha_r', 'lambda', 'alpha_hd'}; X = [L1(t), L2(t), -(L3(t)), L4(t)]; anc = [0.5114 -0.8253 0.184 NaN];
        if form == 2, X = [X, L5(t)]; nm{end+1} = 'alpha_y'; anc(end+1) = 0; end
        if form == 3, X = [ones(numel(t),1), X]; nm = [{'const'}, nm]; anc = [NaN anc]; end
        kp = isfinite(y) & all(isfinite(X),2); y = y(kp); X = X(kp,:);
        b = X\y; e = y - X*b; s2 = e'*e/(numel(y)-numel(b)); se = sqrt(diag(s2*inv(X'*X)));
        fprintf('%-11s f%d T %3d R2 %.2f DW %.2f:', V{k,1}, form, numel(y), 1 - (e'*e)/sum((y-mean(y)).^2), sum(diff(e).^2)/sum(e.^2));
        for j = 1:numel(b), fprintf(' %s %+.4f (t %.2f; vs anchor %+.2f)', nm{j}, b(j), b(j)/se(j), (b(j)-anc(j))/se(j)); end, fprintf('\n');
    end
end
disp('EST PH: DONE');
