function sp_d_step(out)
% sp_d_step -- ROW SP.D3c (R221; Tier 0, the live record, history only): where does the 2008Q4 step in ln C - AU_HH_OCOR_L come from?
% Exact identity on the data-launched history (consumption_joint.mod:2193):
%   ln C - OCOR_L = [ln C - log YPOT(-1)] - const - TG(-1 terms) + TGM(-1 terms) - res_AU_HH_OCOR
% and  ln C - log YPOT(-1) = [ln C - YSTAR_L(-1)] - log(mining factor)(-1).
% Each piece: mean 2005Q1-2008Q3 vs 2009Q1-2012Q4, and the step coefficient in x = a + b*1[t >= 2008Q4] + c*t (NW 4), ex-2020/21.
% Comparators: ln C - log(household disposable income, AU_YH_DIS_REP), ln C - log(real COE, AU_HH_DIR), YSTAR_L - log GDP. Token 'SP_D STEP: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});
q = init.dates.strings; q = q(:); n = numel(q); L = @(x) [NaN; x(1:end-1)]; g = @(nm) init.(nm).data;
has = @(nm) ismember(nm, init.name);
lc = log(g('AU_HH_COR')); ocor = g('AU_HH_OCOR_L'); yp = g('AU_HH_YPOT'); ys = g('AU_YSTAR_L');
tgarg = 1 + pv('au_tg_res')*(g('AU_VN_M')./exp((g('AU_P_C_L') + g('AU_P_STAR_L') + g('AU_PADJ_C'))/100) - pv('au_tg_rp0')*g('AU_Q_M'))./yp;
TG = pv('au_c_tg')*log(L(tgarg));
if pv('au_tgm_on') == 0, TGM = zeros(n,1); else   % X_AU_RPREF is an EXOGENOUS series (not a parameter)
    assert(has('X_AU_RPREF'), 'sp_d_step: X_AU_RPREF history absent from init');
    tmarg = 1 + pv('au_tgm_res')*g('AU_M').*(exp((g('AU_P_M_L') - g('AU_P_C_L'))/100) - exp(g('X_AU_RPREF')))./yp;
    TGM = pv('au_tgm_on')*pv('au_c_tg')*log(L(tmarg)); end
cst = pv('au_consumption_tar_const')*ones(n,1); a_y = pv('au_hh_ypot');
res = ocor - (cst + a_y*log(L(yp)) + TG - TGM);
mfac = log(L(yp)) - L(ys);   % log of the mining-slice factor (YPOT = exp(YSTAR) * factor since SP.D1)
C = {'ln C - OCOR_L (the long-run dependent)', lc - ocor;
     '  ln C - YSTAR_L(-1)  [consumption vs potential]', lc - L(ys);
     '  - log mining factor(-1)  [enters with a minus]', -mfac;
     '  - constant', -cst;
     '  - terms-of-trade gains term TG', -TG;
     '  + import term TGM', TGM;
     '  - res_AU_HH_OCOR (the inverted residual)', -res};
chk = lc - ocor - (lc - L(ys) - mfac - cst - TG + TGM - res);
p('SP_D STEP | %s | history %s..%s | identity max|resid| %.2e | a_y %.3f, c_tg %.4f, tgm_on %g\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), q{1}, char(last), max(abs(chk(isfinite(chk)))), a_y, pv('au_c_tg'), pv('au_tgm_on'));
cmp = {};
if has('AU_YH_DIS_REP'), cmp(end+1,:) = {'CMP ln C - log disposable income (AU_YH_DIS_REP)  [saving-rate proxy, inverted]', lc - log(g('AU_YH_DIS_REP'))}; end
cmp(end+1,:) = {'CMP ln C - log real COE (AU_HH_DIR)', lc - log(g('AU_HH_DIR'))};
cmp(end+1,:) = {'CMP YSTAR_L - log GDP (AU_YER)  [minus the output gap]', ys - log(g('AU_YER'))};
cmp(end+1,:) = {'CMP ln C - log GDP', lc - log(g('AU_YER'))};
C = [C; cmp];
tt = (1:n)'; i08 = find(strcmp(q, '2008Q4')); step = double(tt >= i08); cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
w1 = tt >= find(strcmp(q,'2005Q1')) & tt <= find(strcmp(q,'2008Q3')); w2 = tt >= find(strcmp(q,'2009Q1')) & tt <= find(strcmp(q,'2012Q4'));
p('%-82s %10s %10s %10s | %s\n', 'piece (log points x100)', '05-08Q3', '09-12', 'change', 'step 2008Q4 in a + b*step + c*t, ex-2020/21 (NW4)');
for k = 1:size(C,1)
    x = 100*C{k,2}; ok = isfinite(x) & ~cov; m1 = mean(x(w1 & ok)); m2 = mean(x(w2 & ok));
    X = [ones(n,1) step tt - i08]; [b, se] = ols(x(ok), X(ok,:), 4);
    p('%-82s %+10.2f %+10.2f %+10.2f | b %+7.2f (t %+6.2f), trend %+6.3f/q (t %+6.2f)\n', C{k,1}, m1, m2, m2 - m1, b(2), b(2)/se(2), b(3), b(3)/se(3));
end
p('\nyearly means (x100), Q1-Q4:\n%-6s', 'year'); for k = 1:size(C,1), p('%9s', sprintf('[%d]', k)); end; p('\n');
yr = cellfun(@(s) str2double(s(1:4)), q);
for y = 2002:2016, p('%-6d', y); for k = 1:size(C,1), x = 100*C{k,2}; p('%+9.2f', mean(x(yr == y), 'omitnan')); end; p('\n'); end
p('\nSP_D STEP: DONE\n'); fclose(fid_out); type(out);
end

function [b, se] = ols(y, X, nw)
T = numel(y); k = size(X,2); XX = inv(X'*X); b = XX*(X'*y); e = y - X*b;
S = (X.*e)'*(X.*e); for l = 1:nw, w = 1 - l/(nw+1); G = (X(l+1:end,:).*e(l+1:end))'*(X(1:end-l,:).*e(1:end-l)); S = S + w*(G + G'); end
se = sqrt(diag(XX*S*XX*T/(T-k)));
end
