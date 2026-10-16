function sp_k5_mining(out, root)
% sp_k5_mining -- ROW SP.K5 Tier 0 (PREREG_SP_K5.md; no model change): the mining-investment host by a PAC-CONSISTENT concentrated NLS. For each
% (EC, L1) the block re-mints h (pac.update.expectation('pac_mining') after mining.m has run in the base workspace of a SCRATCH copy `root`); the
% joint's pac_expectation_pac_mining and growth-neutrality histories are rebuilt; a_p (dPCOM) linear. Token 'SP_K5 MINING: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_K5 MINING | root %s | %s\n', root, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
cd(fullfile(root, 'blocks')); addpath(fullfile(root, 'blocks')); addpath(root);
dbu = fullfile(root, 'data', 'dbase_updated.mat'); copyfile(dbu, [dbu '.spk5bak']);
tic; evalc("evalin('base', 'mining')"); p('block driver ran in %.0f s\n', toc);
pb = @(n) gparam(n); GN = 'pac_mining_pac_growth_neutrality_correction';
hn = M_.param_names(startsWith(M_.param_names, 'h_pac_mining_') | strcmp(M_.param_names, GN));
ec0 = pb('au_ecm_pac_mining'); l10 = pb('au_ib_m_pac_L1');
EC = unique([0.002 0.005 0.01:0.01:0.30, ec0]); L1 = unique([-0.40:0.05:0.60, l10]);
H = nan(numel(hn), numel(EC), numel(L1)); nfail = 0;
for i = 1:numel(EC), for j = 1:numel(L1)
    set_param_value('au_ecm_pac_mining', EC(i)); set_param_value('au_ib_m_pac_L1', L1(j));
    try, evalc("pac.update.expectation('pac_mining')"); H(:, i, j) = cellfun(pb, hn); catch, nfail = nfail + 1; end
end, end
p('stage 1: %d h parameters re-minted on %d x %d points (%d failed); record EC %.4f, L1 %.4f\n', numel(hn), numel(EC), numel(L1), nfail, ec0, l10);
copyfile([dbu '.spk5bak'], dbu);
clear global M_ oo_ options_; global M_ oo_ options_ %#ok<GVMIS,TLEV,REDEFGG>
cd(fullfile(root, 'model')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); init = get_init();
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf));
i0 = find(abs(EC - ec0) < 1e-12, 1); j0 = find(abs(L1 - l10) < 1e-12, 1);
dh = max(abs(P0(ix) - H(:, i0, j0))); p('C-H block h at the record point vs the joint: max|diff| %.2e -> %s\n', dh, string(dh < 1e-9));
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lib = log(g('AU_IB_M')); dl = [nan; diff(lib)]; O = g('AU_IB_M_O'); gap = L(O, 1) - L(lib, 1); lag1 = L(dl, 1); docv = L(O,1) - L(O,2);
dp = [nan; diff(g('AU_PCOM_L'))]; ap0 = pv('au_ib_m_pcom_sr'); isgn = strcmp(hn, GN);
Eg = nan(n, numel(EC), numel(L1));
for i = 1:numel(EC), for j = 1:numel(L1)
    if any(~isfinite(H(:, i, j))), continue, end
    M_.params = P0; M_.params(ix) = H(:, i, j); d = equation.evaluate(init, {'pac_expectation_pac_mining'});
    Eg(:, i, j) = d.pac_expectation_pac_mining.data + H(isgn, i, j)*docv;
end, end
M_.params = P0;
C = squeeze(max(abs(H(:, :, j0) - H(:, i0, j0)), [], 1)); p('C-V max|h - h_record| at L1 record: EC %.3f %.2e, EC %.3f %.2e\n', EC(1), C(1), EC(end), C(end));
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
ok0 = all(isfinite([dl gap lag1 dp Eg(:, i0, j0)]), 2); T = sum(ok0);
p('host sample %s..%s (T %d) | record residual sd %.5f\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, T, std(dl(ok0) - Eg(ok0, i0, j0) - ec0*gap(ok0) - l10*lag1(ok0) - ap0*dp(ok0)));
for xcv = [true false]
    D = zeros(n, 0); lab = 'FULL SAMPLE';
    if xcv, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'EX-2020Q1-2021Q4 (PRIMARY)'; end
    S = nan(numel(EC), numel(L1));
    for i = 1:numel(EC), for j = 1:numel(L1)
        if any(~isfinite(Eg(ok0, i, j))), continue, end
        y = dl - Eg(:, i, j) - EC(i)*gap - L1(j)*lag1; Z = [dp D]; b = Z(ok0,:)\y(ok0); e = y(ok0) - Z(ok0,:)*b; S(i, j) = e'*e;
    end, end
    [smin, k] = min(S(:)); [im, jm] = ind2sub(size(S), k); lr = T*log(S/smin);
    ci = EC(min(lr, [], 2) <= 3.84); ciL = L1(min(lr, [], 1) <= 3.84);
    p('\n=== %s\nOPTIMUM EC %.3f, L1 %+.2f; record EC %.4f L1 %.4f: LR %.2f (chi2(2) 5.99)\n', lab, EC(im), L1(jm), ec0, l10, lr(i0, j0));
    p('EC 95%% LR interval: %.3f .. %.3f%s | record %s\n', min(ci), max(ci), ternary(any(ci == EC(1)) || any(ci == EC(end)), ' (touches the grid edge)', ''), ternary(ismember(ec0, ci), 'INSIDE', 'REJECTED'));
    p('L1 95%% LR set: %+.2f .. %+.2f%s | record %s\n', min(ciL), max(ciL), ternary(any(ciL == L1(1)) || any(ciL == L1(end)), ' (touches the grid edge)', ''), ternary(ismember(l10, ciL), 'INSIDE', 'REJECTED'));
    lrE = min(lr, [], 2); p('EC profile (LR, L1 concentrated out): %s\n', strjoin(arrayfun(@(i) sprintf('%.3f:%.1f', EC(i), lrE(i)), [1 3 5 8 11 14 17 21 26 numel(EC)], 'UniformOutput', false), '  '));
    for pt = {'optimum', im, jm; 'record speeds', i0, j0}'
        y = dl - Eg(:, pt{2}, pt{3}) - EC(pt{2})*gap - L1(pt{3})*lag1; [b, se] = ols(y(ok0), [dp(ok0) D(ok0,:)]);
        p('   a_p at the %s (EC %.3f, L1 %+.2f): %+.4f (se %.4f) | t vs 0 %+.2f | anchor %+.4f, t vs anchor %+.2f\n', pt{1}, EC(pt{2}), L1(pt{3}), b(1), se(1), b(1)/se(1), ap0, (b(1)-ap0)/se(1));
    end
end
save(fullfile(fileparts(out), 'sp_k5_mining_H.mat'), 'H', 'EC', 'L1', 'hn');
p('\nSP_K5 MINING: DONE\n'); fclose(fid); type(out);
end

function init = get_init()
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<NASGU>
end

function [b, se] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*pinv(X'*X)));
end

function v = gparam(n)
global M_ %#ok<GVMIS>
v = M_.params(strcmp(M_.param_names, n));
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
