function sp_l1_simul(out)
% sp_l1_simul -- ROW SP.L1 (PREREG_SP_L0.md Addendum C, R260): the dwelling accelerator's simultaneity test on the live record, h from the L0
% grid (no model change). Forms: A OLS dY_GAP; B OLS dY_GAP(-1); C OLS dYX (dwelling-free); D1 2SLS dY_GAP | dYX; D2 2SLS dY_GAP | lags 1-2.
% Token 'SP_L1 SIMUL: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
R = fullfile(fileparts(mfilename('fullpath')), '..', '..', '..', '..', '..', 'auspac');
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'model')); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system(['git hash-object ' fullfile(R, 'model', 'consumption_joint.mod')]);
p('SP_L1 SIMUL | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
HS = load(fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_l', 'sp_l0_pacnls_H.mat')); H = HS.H; EC = HS.EC; L1 = HS.L1; hn = HS.hn;
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); init = get_init();
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf)); GN = 'pac_ih_component1_pac_growth_neutrality_correction'; isgn = strcmp(hn, GN);
ec0 = pv('au_ecm_pac_ih'); l10 = pv('au_ih_pac_L1'); i0 = find(abs(EC - ec0) < 1e-12, 1); j0 = find(abs(L1 - l10) < 1e-12, 1);
ic = find(abs(EC - 0.05) < 1e-12, 1); jc = find(abs(L1 - 0.20) < 1e-12, 1);
dh = max(abs(P0(ix) - H(:, i0, j0))); p('grid check (h at the record point vs the joint) %.2e\n', dh); assert(dh < 1e-9);
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lib = log(g('AU_IH')); dl = [nan; diff(lib)] - pv('au_ih_pop')*[nan; diff(g('AU_POP_L'))]; O = g('AU_IH_O'); gap = L(g('AU_IH_TARGET'), 1) - L(lib, 1); lag1 = L([nan; diff(lib)], 1); docv = L(O,1) - L(O,2);
Y = g('AU_YER'); IH = g('AU_IH'); dyg = [nan; diff(g('AU_Y_GAP'))]; cg = L(g('AU_DLN_PH'), 1); hatw = pv('au_ih_hat_w');
dyx = dyg - ([nan; diff(log(Y))] - [nan; diff(log(Y - IH))]); dyy = [nan; diff(log(Y - IH))];
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}); dyy = dyy - mean(dyy(isfinite(dyy) & ~cov));
Eg = nan(n, numel(EC), numel(L1));
for i = 1:numel(EC), for j = 1:numel(L1)
    if any(~isfinite(H(:, i, j))), continue, end
    M_.params = P0; M_.params(ix) = H(:, i, j); d = equation.evaluate(init, {'pe_ih_o', 'pe_ih_hat'});
    Eg(:, i, j) = d.pe_ih_o.data + H(isgn, i, j)*docv + hatw*d.pe_ih_hat.data;
end, end
M_.params = P0;
ok0 = all(isfinite([dl gap lag1 dyg L(dyg,2) dyx cg dyy Eg(:, i0, j0)]), 2); T = sum(ok0);
s = mean(IH(ok0)./Y(ok0)); p('sample %s..%s (T %d) | dwelling share of GDP s %.4f\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, T, s);
p('sd: dY_GAP %.5f | dYX %.5f | corr(dY_GAP, dYX) %.3f\n', std(dyg(ok0)), std(dyx(ok0)), corr(dyg(ok0), dyx(ok0)));
F = {'A  OLS dY_GAP (the L0 row)', dyg, []; 'B  OLS dY_GAP(-1)', L(dyg,1), []; 'C  OLS dYX (dwelling-free gap change)', dyx, [];
     'D1 2SLS dY_GAP | dYX', dyg, dyx; 'D2 2SLS dY_GAP | dY_GAP(-1), dY_GAP(-2)', dyg, [L(dyg,1) L(dyg,2)]; 'E  OLS dlog(Y - IH) - mean (FR-BDF form, no dwellings)', dyy, []};
for xcv = [true false]
    D = zeros(n, 0); lab = 'FULL SAMPLE';
    if xcv, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'EX-2020Q1-2021Q4 (PRIMARY)'; end
    p('\n=== %s\n', lab);
    for f = 1:size(F, 1)
        x = F{f, 2}; z = F{f, 3}; W = [cg D];
        if ~isempty(z), [~, ~, ~, Fs] = fstage(x(ok0), z(ok0,:), W(ok0,:)); else, Fs = NaN; end
        S = nan(numel(EC), numel(L1));
        for i = 1:numel(EC), for j = 1:numel(L1)
            if any(~isfinite(Eg(ok0, i, j))), continue, end
            y = dl - Eg(:, i, j) - EC(i)*gap - L1(j)*lag1; [~, ~, e] = est(y(ok0), x(ok0), z, ok0, W); S(i, j) = e'*e;
        end, end
        [smin, k] = min(S(:)); [im, jm] = ind2sub(size(S), k); lr = T*log(S/smin); ci = EC(min(lr, [], 2) <= 3.84);
        for pt = {'R259 point', ic, jc; 'own optimum', im, jm}'
            y = dl - Eg(:, pt{2}, pt{3}) - EC(pt{2})*gap - L1(pt{3})*lag1; [b, se, e] = est(y(ok0), x(ok0), z, ok0, W);
            p('%-56s %-11s (EC %.3f, L1 %+.2f): a_y %+.4f (se %.4f, t %+.2f; 95%% %+.2f..%+.2f) | vs 0.218 t %+.2f | vs 0.49 t %+.2f | a_c %+.3f | ssr %.5f%s\n', ...
              F{f, 1}, pt{1}, EC(pt{2}), L1(pt{3}), b(1), se(1), b(1)/se(1), b(1) - 1.96*se(1), b(1) + 1.96*se(1), (b(1)-0.2179)/se(1), (b(1)-0.49)/se(1), b(2), e'*e, ternary(isnan(Fs), '', sprintf(' | first-stage F %.1f', Fs)));
            if strcmp(pt{1}, 'R259 point') && f == 1, p('   predicted mechanical OLS bias s*var(e)/var(dY_GAP) at this point: %+.3f\n', s*var(e)/var(dyg(ok0))); end
        end
        p('   EC interval (this form) %.3f..%.3f\n', min(ci), max(ci));
    end
end
p('\nSP_L1 SIMUL: DONE\n'); fclose(fid); type(out);
end

function [b, se, e] = est(y, x, z, ok0, W)
% OLS (z empty) or 2SLS of y on [x W], x instrumented by z (W exogenous). Residuals e use the structural x.
W = W(ok0, :); X = [x W];
if isempty(z), Xh = X; else, Z = [z(ok0, :) W]; Xh = Z*(Z\X); end
b = Xh\y; e = y - X*b; T = numel(y); k = size(X, 2); se = sqrt(diag((e'*e/(T-k))*pinv(Xh'*Xh)));
end

function [b, se, e, F] = fstage(x, z, W)
X = [z W]; b = X\x; e = x - X*b; e0 = x - W*(W\x); k = size(z, 2); T = numel(x); F = ((e0'*e0 - e'*e)/k)/(e'*e/(T - size(X,2))); se = [];
end

function init = get_init()
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<NASGU>
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
