function fe_c3_ar(origin)
% fe_c3_ar -- CONTROL C3 of the dd forecast evaluation (PREREG §9): an INDEPENDENT MATLAB re-computation of the AR(BIC) benchmark at one
% origin (backslash OLS, its own data reads), printed in score.py --c3's format so the two can be compared to 1e-10.
repo = fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))));
T = readtable(fullfile(repo, 'data', 'manual_data_quarterly.csv'));
L = readtable(fullfile(repo, 'data', 'labour_macro_series.csv'));
key = @(d) year(d)*4 + floor((month(d)-1)/3);
tk = sscanf(origin, '%dQ%d'); k0 = tk(1)*4 + tk(2) - 1; k1 = 1993*4 + 1;   % 1993Q2
kT = key(T.date); kL = key(L.date);
pick = @(k, v, ks) arrayfun(@(q) v(k == q), ks);
ks = (k1:k0)';
S.GDP  = 100*log(pick(kT, T.au_gdp_cvm, ks) ./ pick(kT, T.au_gdp_cvm, ks-1));
S.CPI  = 100*log(pick(kT, T.au_cpi, ks) ./ pick(kT, T.au_cpi, ks-1));
S.U    = pick(kL, L.unemployment_rate_sa, ks);
S.CASH = pick(kT, T.au_cash_rate, ks);
for nm = {'GDP', 'CPI', 'U', 'CASH'}
    y = S.(nm{1}); bic = inf(4, 1);
    for p = 1:4
        X = ones(numel(y)-4, 1); for l = 1:p, X = [X, y(5-l:end-l)]; end %#ok<AGROW>
        Y = y(5:end); b = X\Y; e = Y - X*b; N = numel(Y);
        bic(p) = N*log((e'*e)/N) + (p+1)*log(N);
    end
    [~, p] = min(bic);
    X = ones(numel(y)-p, 1); for l = 1:p, X = [X, y(p+1-l:end-l)]; end %#ok<AGROW>
    b = X\y(p+1:end);
    h = y(:)'; f = zeros(1, 8);
    for j = 1:8, f(j) = b(1) + b(2:end)'*h(end:-1:end-p+1)'; h(end+1) = f(j); end %#ok<AGROW>
    fprintf('%s p %d b %s f %s\n', nm{1}, p, strjoin(compose('%.12g', b'), ' '), strjoin(compose('%.12g', f), ' '));
end
end
