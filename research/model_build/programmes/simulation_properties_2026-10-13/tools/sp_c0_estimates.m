function sp_c0_estimates(out)
% sp_c0_estimates -- ROW SP.C C0 Tier 0 (DATA ONLY, the dd history auspac/data/dbase_updated.mat; no model compiled). R212: firms choose
% TOTAL HOURS. Constructs market total hours  lL = log AU_N_MKT + HRSTR + AU_H_GAP  (HRSTR = AU_LSUP_L - AU_NSUP_L, trend log hours per
% worker; the AGGREGATE hours gap applied to the market sector, disclosed) and its trend  lLstar = AU_NSTAR_MKT_L + HRSTR.
% (A) single-equation ECMs (OLS, INDICATIVE -- not the PAC NLS): for HEADS and for HOURS, with target = trend + c + g*Y_GAP(-1):
%       dlog X = k + gamma*(lXstar(-1) + g*Y_GAP(-1) - lX(-1)) + phi*dlog X(-1) + delta*dlog Q_NM + e
%     estimated as dlog X on [1, lXstar(-1)-lX(-1), Y_GAP(-1), dlog X(-1), dlog Q_NM] (g = coef(Y_GAP)/gamma), full sample and
%     ex-2020Q1-2021Q4 (one dummy per quarter). Reports gamma (t), the implied requirement gain g, phi, delta.
% (B) the cyclical hours-per-worker equation on the model's gaps: H = rho*H(-1) + a0*Y_GAP + a1*Y_GAP(-1) (+ dummies).
% (C) the split check: heads gap vs hours gap response to Y_GAP (OLS of each gap on Y_GAP), ex-COVID.
% Token 'SP_C0 ESTIMATES: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
d = dseries('/Users/davidstephan/Documents/AUSPAC/auspac/data/dbase_updated.mat');
g = @(n) d.(n).data; q = d.dates.strings; q = q(:);
lN = log(g('AU_N_MKT')); hrstr = g('AU_LSUP_L') - g('AU_NSUP_L'); H = g('AU_H_GAP'); lL = lN + hrstr + H;
lNs = g('AU_NSTAR_MKT_L'); lLs = lNs + hrstr; Y = g('AU_Y_GAP'); lQ = log(g('AU_Q_NM'));
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_C0 ESTIMATES (data only, dbase %s..%s) | %s\n', q{1}, q{end}, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('trend hours per worker (log) sd %.4f; hours gap sd %.4f; market heads gap (lN - lNs) sd %.4f; market hours gap (lL - lLs) sd %.4f\n', ...
  std(hrstr,'omitnan'), std(H,'omitnan'), std(lN-lNs,'omitnan'), std(lL-lLs,'omitnan'));
n = numel(lN); t = (3:n)';
for xs = {'HEADS', 'HOURS'}
  if strcmp(xs{1}, 'HEADS'), x = lN; xs_ = lNs; else, x = lL; xs_ = lLs; end
  dx = [NaN; diff(x)]; dq = [NaN; diff(lQ)];
  for xc = [false true]
    yv = dx(t); X = [ones(numel(t),1), xs_(t-1)-x(t-1), Y(t-1), dx(t-1), dq(t)]; nm = {'const','EC gap(-1)','Y_GAP(-1)','dlog X(-1)','dlog Q_NM'};
    if xc, ix = find(cov(t)); D = zeros(numel(t), numel(ix)); for k = 1:numel(ix), D(ix(k), k) = 1; end, X = [X D]; end %#ok<AGROW>
    ok = all(~isnan([yv X]), 2); yv = yv(ok); X = X(ok,:); b = X\yv; e = yv - X*b; T = numel(yv); s2 = e'*e/(T - size(X,2)); se = sqrt(diag(s2*inv(X'*X)));
    lab = 'full sample'; if xc, lab = 'ex-2020Q1-2021Q4'; end
    p('\n(A) %s ECM, %s: T %d, R2 %.3f\n', xs{1}, lab, T, 1 - e'*e/sum((yv-mean(yv)).^2));
    for j = 1:5, p('    %-12s %+.4f (se %.4f, t %+.2f)\n', nm{j}, b(j), se(j), b(j)/se(j)); end
    p('    implied requirement gain on Y_GAP g = %.3f; EC half-life %.1f q\n', b(3)/b(2), log(0.5)/log(max(1e-6, 1 - b(2))));
  end
end
for xc = [false true]
  t2 = (2:n)'; yv = H(t2); X = [ones(numel(t2),1), H(t2-1), Y(t2), Y(t2-1)];
  if xc, ix = find(cov(t2)); D = zeros(numel(t2), numel(ix)); for k = 1:numel(ix), D(ix(k), k) = 1; end, X = [X D]; end %#ok<AGROW>
  ok = all(~isnan([yv X]), 2); yv = yv(ok); X = X(ok,:); b = X\yv; e = yv - X*b; T = numel(yv); s2 = e'*e/(T-size(X,2)); se = sqrt(diag(s2*inv(X'*X)));
  lab = 'full sample'; if xc, lab = 'ex-2020Q1-2021Q4'; end
  p('\n(B) hours per worker H = rho*H(-1) + a0*Y_GAP + a1*Y_GAP(-1), %s: T %d, R2 %.3f\n', lab, T, 1 - e'*e/sum((yv-mean(yv)).^2));
  nm = {'const','H(-1)','Y_GAP','Y_GAP(-1)'}; for j = 1:4, p('    %-10s %+.4f (se %.4f, t %+.2f)\n', nm{j}, b(j), se(j), b(j)/se(j)); end
  p('    long-run gain (a0+a1)/(1-rho) = %.3f\n', (b(3)+b(4))/(1-b(2)));
end
ok = ~cov & ~isnan(Y) & ~isnan(H) & ~isnan(lN-lNs);
bh = [ones(sum(ok),1) Y(ok)] \ H(ok); bn = [ones(sum(ok),1) Y(ok)] \ (lN(ok)-lNs(ok)); bl = [ones(sum(ok),1) Y(ok)] \ (lL(ok)-lLs(ok));
p('\n(C) static split on the model gaps, ex-COVID: hours gap %.3f, market heads gap %.3f, market hours gap %.3f per unit Y_GAP; hours share %.3f (theta_h 0.323)\n', bh(2), bn(2), bl(2), bh(2)/(bh(2)+bn(2)));
p('\nSP_C0 ESTIMATES: DONE\n'); fclose(fid); type(out);
end
