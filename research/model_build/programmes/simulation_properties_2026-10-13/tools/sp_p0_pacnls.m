function sp_p0_pacnls(out, root)
% sp_p0_pacnls -- ROW SP.P0 Tier 0 (PREREG_SP_P0.md; no model change): the core price host by a PAC-CONSISTENT concentrated NLS (h re-minted per
% (EC, L1) after prices.m has run in the base workspace of a SCRATCH copy `root`); legs a_y (dY_GAP), a_c (DLN_PH(-1)); pop imposed 1;
% legs a_w (PIW_GAP/100), a_rer (RER_PQ_GAP(-1)), a_y (YHAT_NM_DEM), a_uck (dRKB_GAP); forms R (legs free), F (FR-BDF: demand leg only), N (legs held). Token 'SP_P0 PACNLS: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_P0 PACNLS | root %s | %s\n', root, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
cd(fullfile(root, 'blocks')); addpath(fullfile(root, 'blocks')); addpath(root);
dbu = fullfile(root, 'data', 'dbase_updated.mat'); copyfile(dbu, [dbu '.spp0bak']);
tic; evalc("evalin('base', 'prices')"); p('block driver ran in %.0f s\n', toc);
pb = @(n) gparam(n); GN = 'pac_pq_component1_pac_growth_neutrality_correction';
hn = M_.param_names(startsWith(M_.param_names, 'h_pac_pq_') | strcmp(M_.param_names, GN));
ec0 = pb('au_ecm_pac_pq'); l10 = pb('au_pq_pac_L1');
EC = unique([0.002 0.005 0.01:0.01:0.30, 0.35:0.05:0.60, ec0]); L1 = unique([-0.30:0.05:0.90, l10]);
H = nan(numel(hn), numel(EC), numel(L1)); nfail = 0;
for i = 1:numel(EC), for j = 1:numel(L1)
    set_param_value('au_ecm_pac_pq', EC(i)); set_param_value('au_pq_pac_L1', L1(j));
    try, evalc("pac.update.expectation('pac_pq')"); H(:, i, j) = cellfun(pb, hn); catch, nfail = nfail + 1; end
end, end
p('stage 1: %d h parameters re-minted on %d x %d points (%d failed); record EC %.4f, L1 %.4f\n', numel(hn), numel(EC), numel(L1), nfail, ec0, l10);
copyfile([dbu '.spp0bak'], dbu); dpost = fullfile(root, 'data', 'dbase_post_pilot.mat'); if isfile(dpost), copyfile(dpost, dbu); p('stage 2 reads the POST-pilot dbase (Addendum A)\n'); end
clear global M_ oo_ options_; global M_ oo_ options_ %#ok<GVMIS,TLEV,REDEFGG>
cd(fullfile(root, 'model')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); init = get_init();
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf));
i0 = find(abs(EC - ec0) < 1e-12, 1); j0 = find(abs(L1 - l10) < 1e-12, 1);
dh = max(abs(P0(ix) - H(:, i0, j0))); p('C-H block h at the record point vs the joint: max|diff| %.2e -> %s\n', dh, string(dh < 1e-9));
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lpq = log(g('AU_PQ_NM')); dl = [nan; diff(lpq)]; O = g('AU_PQ_O'); gap = L(g('AU_PQ_TARGET'), 1) - L(lpq, 1); lag1 = L(dl, 1); docv = L(O,1) - L(O,2);
hatw = pv('au_pq_hat_tw'); isgn = strcmp(hn, GN);
LG = [g('AU_PIW_GAP')/100, L(g('AU_RER_PQ_GAP'), 1), g('AU_YHAT_NM_DEM'), [nan; diff(g('AU_RKB_GAP'))]];
an = [pv('au_pq_ulc_sr'), pv('au_pq_rer'), pv('au_pq_ygap_sr'), pv('au_pq_uck_sr')]; ln = {'a_w wage-inflation gap', 'a_rer real exchange rate', 'a_y demand gap', 'a_uck d user cost'};
Eg = nan(n, numel(EC), numel(L1));
for i = 1:numel(EC), for j = 1:numel(L1)
    if any(~isfinite(H(:, i, j))), continue, end
    M_.params = P0; M_.params(ix) = H(:, i, j); d = equation.evaluate(init, {'pe_pq_o', 'pe_pq_hat'});
    Eg(:, i, j) = d.pe_pq_o.data + H(isgn, i, j)*docv + hatw*d.pe_pq_hat.data;
end, end
M_.params = P0;
C = squeeze(max(abs(H(:, :, j0) - H(:, i0, j0)), [], 1)); p('C-V max|h - h_record| at L1 record: EC %.3f %.2e, EC %.3f %.2e\n', EC(1), C(1), EC(end), C(end));
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
ok0 = all(isfinite([dl gap lag1 LG Eg(:, i0, j0)]), 2); T = sum(ok0);
p('host sample %s..%s (T %d) | record residual sd %.5f (percent/q x100: %.3f)\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, T, std(dl(ok0) - Eg(ok0, i0, j0) - ec0*gap(ok0) - l10*lag1(ok0) - LG(ok0,:)*an'), 100*std(dl(ok0) - Eg(ok0, i0, j0) - ec0*gap(ok0) - l10*lag1(ok0) - LG(ok0,:)*an'));
F = {'R  all four legs free', 1:4, false; 'F  FR-BDF set: demand leg only', 3, false; 'N  legs held at the record (speeds only)', [], true};
for xcv = [true false]
    D = zeros(n, 0); lab = 'FULL SAMPLE';
    if xcv, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'EX-2020Q1-2021Q4 (PRIMARY)'; end
    p('\n=== %s\n', lab);
    for f = 1:size(F, 1)
        kk = F{f,2}; held = F{f,3}; off = zeros(n,1); if held, off = LG*an'; end
        S = nan(numel(EC), numel(L1));
        for i = 1:numel(EC), for j = 1:numel(L1)
            if any(~isfinite(Eg(ok0, i, j))), continue, end
            y = dl - Eg(:, i, j) - EC(i)*gap - L1(j)*lag1 - off; Z = [LG(:,kk) D];
            if isempty(Z), e = y(ok0); else, b = Z(ok0,:)\y(ok0); e = y(ok0) - Z(ok0,:)*b; end, S(i, j) = e'*e;
        end, end
        [smin, k] = min(S(:)); [im, jm] = ind2sub(size(S), k); lr = T*log(S/smin); ci = EC(min(lr, [], 2) <= 3.84); ciL = L1(min(lr, [], 1) <= 3.84);
        bic = T*log(smin/T) + (numel(kk) + size(D,2) + 2)*log(T);
        p('%-44s optimum EC %.3f L1 %+.2f | EC 95%% %.3f..%.3f%s | L1 %+.2f..%+.2f%s | record (%.4f, %.4f) LR %.2f -> %s | BIC %.2f\n', F{f,1}, EC(im), L1(jm), min(ci), max(ci), ternary(any(ci == EC(1)), ' (LOWER EDGE)', ''), min(ciL), max(ciL), ternary(any(ciL == L1(1)) || any(ciL == L1(end)), ' (EDGE)', ''), ec0, l10, lr(i0, j0), ternary(lr(i0,j0) > 5.99, 'REJECTED', 'not rejected'), bic);
        if isempty(kk), continue, end
        y = dl - Eg(:, im, jm) - EC(im)*gap - L1(jm)*lag1; [b, se] = ols(y(ok0), [LG(ok0,kk) D(ok0,:)]);
        for r = 1:numel(kk)
            p('      %-26s %+.4f (se %.4f; t vs 0 %+.2f | record %+.4f, t vs record %+.2f)\n', ln{kk(r)}, b(r), se(r), b(r)/se(r), an(kk(r)), (b(r)-an(kk(r)))/se(r));
        end
        lrE = min(lr, [], 2); p('      EC profile: %s\n', strjoin(arrayfun(@(i) sprintf('%.3f:%.1f', EC(i), lrE(i)), [1 3 5 8 11 16 21 26 31 33 35 37 numel(EC)], 'UniformOutput', false), '  '));
    end
end
save(fullfile(fileparts(out), 'sp_p0_pacnls_H.mat'), 'H', 'EC', 'L1', 'hn');
p('\nSP_P0 PACNLS: DONE\n'); fclose(fid); type(out);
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
