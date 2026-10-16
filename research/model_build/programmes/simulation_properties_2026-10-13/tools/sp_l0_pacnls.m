function sp_l0_pacnls(out, root)
% sp_l0_pacnls -- ROW SP.L0 Tier 0 (PREREG_SP_L0.md; no model change): the dwelling host by a PAC-CONSISTENT concentrated NLS (h re-minted per
% (EC, L1) after dwelling.m has run in the base workspace of a SCRATCH copy `root`); legs a_y (dY_GAP), a_c (DLN_PH(-1)); pop imposed 1;
% the FR-BDF 2026 / ECB-BASE accelerator (detrended GDP growth) as an alternative. Token 'SP_L0 PACNLS: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_L0 PACNLS | root %s | %s\n', root, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
cd(fullfile(root, 'blocks')); addpath(fullfile(root, 'blocks')); addpath(root);
dbu = fullfile(root, 'data', 'dbase_updated.mat'); copyfile(dbu, [dbu '.spl0bak']);
tic; evalc("evalin('base', 'dwelling')"); p('block driver ran in %.0f s\n', toc);
pb = @(n) gparam(n); GN = 'pac_ih_component1_pac_growth_neutrality_correction';
hn = M_.param_names(startsWith(M_.param_names, 'h_pac_ih_') | strcmp(M_.param_names, GN));
ec0 = pb('au_ecm_pac_ih'); l10 = pb('au_ih_pac_L1');
EC = unique([0.002 0.005 0.01:0.01:0.30, 0.35:0.05:0.60, ec0]); L1 = unique([-0.30:0.05:0.80, l10]);
H = nan(numel(hn), numel(EC), numel(L1)); nfail = 0;
for i = 1:numel(EC), for j = 1:numel(L1)
    set_param_value('au_ecm_pac_ih', EC(i)); set_param_value('au_ih_pac_L1', L1(j));
    try, evalc("pac.update.expectation('pac_ih')"); H(:, i, j) = cellfun(pb, hn); catch, nfail = nfail + 1; end
end, end
p('stage 1: %d h parameters re-minted on %d x %d points (%d failed); record EC %.4f, L1 %.4f\n', numel(hn), numel(EC), numel(L1), nfail, ec0, l10);
copyfile([dbu '.spl0bak'], dbu);
clear global M_ oo_ options_; global M_ oo_ options_ %#ok<GVMIS,TLEV,REDEFGG>
cd(fullfile(root, 'model')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); init = get_init();
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf));
i0 = find(abs(EC - ec0) < 1e-12, 1); j0 = find(abs(L1 - l10) < 1e-12, 1);
dh = max(abs(P0(ix) - H(:, i0, j0))); p('C-H block h at the record point vs the joint: max|diff| %.2e -> %s\n', dh, string(dh < 1e-9));
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lib = log(g('AU_IH')); dl = [nan; diff(lib)] - pv('au_ih_pop')*[nan; diff(g('AU_POP_L'))]; O = g('AU_IH_O'); gap = L(g('AU_IH_TARGET'), 1) - L(lib, 1); lag1 = L([nan; diff(lib)], 1); docv = L(O,1) - L(O,2);
YG = g('AU_Y_GAP'); dyg = [nan; diff(YG)]; cg = L(g('AU_DLN_PH'), 1); ay0 = pv('au_ih_ygap_sr'); ac0 = pv('au_ih_ceg'); hatw = pv('au_ih_hat_w'); isgn = strcmp(hn, GN);
dyy = [nan; diff(log(g('AU_YER')))];
Eg = nan(n, numel(EC), numel(L1));
for i = 1:numel(EC), for j = 1:numel(L1)
    if any(~isfinite(H(:, i, j))), continue, end
    M_.params = P0; M_.params(ix) = H(:, i, j); d = equation.evaluate(init, {'pe_ih_o', 'pe_ih_hat'});
    Eg(:, i, j) = d.pe_ih_o.data + H(isgn, i, j)*docv + hatw*d.pe_ih_hat.data;
end, end
M_.params = P0;
C = squeeze(max(abs(H(:, :, j0) - H(:, i0, j0)), [], 1)); p('C-V max|h - h_record| at L1 record: EC %.3f %.2e, EC %.3f %.2e\n', EC(1), C(1), EC(end), C(end));
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
dyy = dyy - mean(dyy(isfinite(dyy) & ~cov)); ok0 = all(isfinite([dl gap lag1 dyg cg dyy Eg(:, i0, j0)]), 2); T = sum(ok0);
p('host sample %s..%s (T %d) | record residual sd %.5f\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, T, std(dl(ok0) - Eg(ok0, i0, j0) - ec0*gap(ok0) - l10*lag1(ok0) - ay0*dyg(ok0) - ac0*cg(ok0)));
for xcv = [true false]
    D = zeros(n, 0); lab = 'FULL SAMPLE';
    if xcv, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'EX-2020Q1-2021Q4 (PRIMARY)'; end
    S = nan(numel(EC), numel(L1));
    for i = 1:numel(EC), for j = 1:numel(L1)
        if any(~isfinite(Eg(ok0, i, j))), continue, end
        y = dl - Eg(:, i, j) - EC(i)*gap - L1(j)*lag1; Z = [dyg cg D]; b = Z(ok0,:)\y(ok0); e = y(ok0) - Z(ok0,:)*b; S(i, j) = e'*e;
    end, end
    [smin, k] = min(S(:)); [im, jm] = ind2sub(size(S), k); lr = T*log(S/smin);
    ci = EC(min(lr, [], 2) <= 3.84); ciL = L1(min(lr, [], 1) <= 3.84);
    p('\n=== %s\nOPTIMUM EC %.3f, L1 %+.2f; record EC %.4f L1 %.4f: LR %.2f (chi2(2) 5.99)\n', lab, EC(im), L1(jm), ec0, l10, lr(i0, j0));
    p('EC 95%% LR interval: %.3f .. %.3f%s | record %s\n', min(ci), max(ci), ternary(any(ci == EC(1)) || any(ci == EC(end)), ' (touches the grid edge)', ''), ternary(ismember(ec0, ci), 'INSIDE', 'REJECTED'));
    p('L1 95%% LR set: %+.2f .. %+.2f%s | record %s\n', min(ciL), max(ciL), ternary(any(ciL == L1(1)) || any(ciL == L1(end)), ' (touches the grid edge)', ''), ternary(ismember(l10, ciL), 'INSIDE', 'REJECTED'));
    lrE = min(lr, [], 2); p('EC profile (LR, L1 concentrated out): %s\n', strjoin(arrayfun(@(i) sprintf('%.3f:%.1f', EC(i), lrE(i)), [1 3 5 8 11 16 21 26 31 33 35 37 numel(EC)], 'UniformOutput', false), '  '));
    for pt = {'optimum', im, jm; 'record speeds', i0, j0}'
        y = dl - Eg(:, pt{2}, pt{3}) - EC(pt{2})*gap - L1(pt{3})*lag1; [b, se, e] = ols(y(ok0), [dyg(ok0) cg(ok0) D(ok0,:)]); bicr = T*log(e'*e/T) + (2+size(D,2))*log(T);
        p('   at the %s (EC %.3f, L1 %+.2f): a_y %+.4f (se %.4f, t %+.2f; anchor %+.4f, t vs %+.2f) | a_c %+.4f (se %.4f, t %+.2f; anchor %+.4f, t vs %+.2f) | BIC %.2f\n', pt{1}, EC(pt{2}), L1(pt{3}), b(1), se(1), b(1)/se(1), ay0, (b(1)-ay0)/se(1), b(2), se(2), b(2)/se(2), ac0, (b(2)-ac0)/se(2), bicr);
        [b2, se2, e2] = ols(y(ok0), [dyy(ok0) cg(ok0) D(ok0,:)]); bica = T*log(e2'*e2/T) + (2+size(D,2))*log(T);
        p('      FR-BDF26/ECB-BASE accelerator (dlog GDP - mean, contemporaneous) in place of dY_GAP: %+.4f (se %.4f, t %+.2f) | a_c %+.4f (t %+.2f) | BIC %.2f\n', b2(1), se2(1), b2(1)/se2(1), b2(2), b2(2)/se2(2), bica);
    end
end
save(fullfile(fileparts(out), 'sp_l0_pacnls_H.mat'), 'H', 'EC', 'L1', 'hn');
p('\nSP_L0 PACNLS: DONE\n'); fclose(fid); type(out);
end

function init = get_init()
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<NASGU>
end

function [b, se, e] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*pinv(X'*X)));
end

function v = gparam(n)
global M_ %#ok<GVMIS>
v = M_.params(strcmp(M_.param_names, n));
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
