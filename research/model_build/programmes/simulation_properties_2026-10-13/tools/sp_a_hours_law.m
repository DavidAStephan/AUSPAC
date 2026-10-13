function sp_a_hours_law(out)
% sp_a_hours_law -- PROGRAMME SP, Tier 0 for item 1 (the monetary unemployment under-response; RI.D §1.-791): the hours law
%   AU_H_GAP = rho*H(-1) + alpha*Y_GAP(-1) - lambda*(H(-1) - H_STAR(-1)) + e      (ported 0.70 / 0.50 / 0.10, hand-calibrated in the reference)
% estimated by OLS on the dd history (auspac/data/dbase_updated.mat), full sample and ex-2020Q1-2021Q4 (one dummy per quarter, row LB1's
% device). Reports rho-lambda (the H(-1) coefficient), alpha, lambda (identified only if H_STAR moves on history), the long-run gain
% alpha/(1-rho+lambda), each t against 0 AND against the ported value, and the contemporaneous variant (Y_GAP(0)) as a side read.
% Data only: no model is compiled or simulated. Token 'SP_A HOURS LAW: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; d = dseries(fullfile(R, 'data', 'dbase_updated.mat'));
H = d.AU_H_GAP; Y = d.AU_Y_GAP; HS = d.AU_H_STAR_GAP;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_A HOURS LAW (data only, %s) | dbase %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), char(d.dates(end)));
h = H.data; y = Y.data; hs = HS.data; dt = H.dates; n = numel(h);
p('AU_H_GAP: %d obs %s..%s, non-NaN %d, sd %.5f (FRACTION) | AU_Y_GAP sd %.5f | AU_H_STAR_GAP sd %.3g (max|.| %.3g)\n', n, char(dt(1)), char(dt(end)), sum(~isnan(h)), std(h,'omitnan'), std(y,'omitnan'), std(hs,'omitnan'), max(abs(hs)));
q = arrayfun(@(k) char(dt(k)), (1:n)', 'UniformOutput', false);
covid = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
for spec = 1:2
  for xc = [false true]
    t = (2:n)'; if spec == 1, X = [h(t-1) y(t-1)]; nm = {'H(-1)','Y_GAP(-1)'}; else, X = [h(t-1) y(t)]; nm = {'H(-1)','Y_GAP(0)'}; end
    if any(abs(hs) > 1e-12), X = [X hs(t-1)]; nm{end+1} = 'H_STAR(-1)'; end %#ok<AGROW>
    D = []; if xc, D = double(covid(t) & true); idx = find(D); D = zeros(numel(t), numel(idx)); for k = 1:numel(idx), D(idx(k), k) = 1; end, end
    Z = [ones(numel(t),1) X D]; yy = h(t); ok = all(~isnan([yy Z]), 2); Z = Z(ok,:); yy = yy(ok);
    b = Z\yy; e = yy - Z*b; T = numel(yy); k = size(Z,2); s2 = (e'*e)/(T-k); V = s2*inv(Z'*Z); se = sqrt(diag(V));
    lab = 'full sample'; if xc, lab = 'ex-2020Q1-2021Q4 (8 dummies)'; end
    p('\nspec %d (%s), %s: T %d, R2 %.3f\n', spec, strjoin(nm, ', '), lab, T, 1 - (e'*e)/sum((yy-mean(yy)).^2));
    p('  const       %+.5f (se %.5f)\n', b(1), se(1));
    for j = 1:numel(nm), p('  %-11s %+.4f (se %.4f, t %+.2f)\n', nm{j}, b(1+j), se(1+j), b(1+j)/se(1+j)); end
    a = b(3); r = b(2); g = a/(1 - r);
    J = [a/(1-r)^2, 1/(1-r)]; sg = sqrt(J*V(2:3,2:3)*J');
    p('  long-run gain alpha/(1-(rho-lambda)) %.3f (se %.3f)   [ported 0.50/(1-0.60) = 1.250; t vs ported %+.2f]\n', g, sg, (g-1.25)/sg);
    p('  alpha vs ported 0.50: t %+.2f | H(-1) coef vs ported rho-lambda 0.60: t %+.2f\n', (a-0.5)/se(3), (r-0.6)/se(2));
  end
end
p('\nSP_A HOURS LAW: DONE\n'); fclose(fid); type(out);
end
