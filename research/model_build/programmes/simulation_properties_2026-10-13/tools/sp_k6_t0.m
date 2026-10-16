function sp_k6_t0(out)
% sp_k6_t0 -- ROW SP.K6 Tier 0 (PREREG_SP_K6.md; the live record f1b47f88, no model change): actual output in the business-investment target.
% Candidates GAP: (a) AU_Y_GAP, (b) AU_YHAT_NM, (c) AU_YHAT_NM_DEM/w_qn_nm; drift on history; the PAC-consistent profile (K0b h grid, L1 0.33 held)
% with phi = 1 and phi free; legs L2 and the final-demand accelerator (on dlog DF less its history mean, R244). Token 'SP_K6 T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EV = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_k'); HS = load(fullfile(EV, 'sp_k_pacnls_H.mat'));
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); init = get_init();
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf));
ec0 = pv('au_ecm_pac_binv'); l1 = pv('au_ib_nm_pac_L1'); EC = HS.EC; nE = numel(EC);
i0 = find(abs(EC - ec0) < 1e-9, 1); j0 = find(abs(HS.L1 - l1) < 1e-9, 1);
dh = max(abs(P0(ix) - HS.H(:, i0, j0, 1))); assert(dh < 1e-9, 'sp_k6_t0: the h grid does not belong to the live record (%.2e)', dh);
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lib = log(g('AU_IB_NM')); dl = [nan; diff(lib)]; gap = L(g('AU_IB_NM_TARGET'), 1) - L(lib, 1); lag1 = L(dl, 1); lag2 = L(dl, 2);
O = g('AU_IB_NM_O'); docv = L(O,1) - L(O,2); isgn = strcmp(HS.hn, 'pac_binv_component1_pac_growth_neutrality_correction'); hatw = pv('au_binv_hat_w');
Eg = nan(n, nE);
for i = 1:nE
    M_.params = P0; M_.params(ix) = HS.H(:, i, j0, 1); d = equation.evaluate(init, {'pe_ibnm_o', 'pe_ibhat'}); hv = HS.H(:, i, j0, 1);
    Eg(:, i) = d.pe_ibnm_o.data + hv(isgn)*docv + hatw*d.pe_ibhat.data;
end
M_.params = P0;
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
DF = g('AU_HH_COR') + g('AU_IH') + g('AU_G') + g('AU_IG') + g('AU_X'); ddf = [nan; diff(log(DF))]; xdf = ddf - mean(ddf(isfinite(ddf) & ~cov));
G = {'(a) AU_Y_GAP', g('AU_Y_GAP'); '(b) AU_YHAT_NM', g('AU_YHAT_NM'); '(c) VA gap AU_YHAT_NM_DEM/w', g('AU_YHAT_NM_DEM')/pv('au_w_qn_nm')};
ok0 = all(isfinite([dl gap lag1 lag2 xdf Eg(:, i0) L(G{1,2},1) L(G{2,2},1) L(G{3,2},1)]), 2); T = sum(ok0); tt = (1:n)';
p('SP_K6 T0 | record EC %.4f L1 %.2f (R240) | grid check %.1e | sample %s..%s (T %d) | au_binv_df live %.4f | %s\n', ec0, l1, dh, q{find(ok0,1)}, q{find(ok0,1,'last')}, T, pv('au_binv_df'), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('\nDRIFT on history (sample above): mean, linear trend per quarter (pp/q), sd\n');
drift = nan(3,1);
for c = 1:3
    x = G{c,2}; o = ok0 & isfinite(x); b = [ones(sum(o),1) tt(o)]\x(o); drift(c) = 100*b(2);
    p('   %-30s mean %+.5f | trend %+.5f pp/q (%+.2f pp over the sample) | sd %.5f -> %s\n', G{c,1}, mean(x(o)), 100*b(2), 100*b(2)*sum(o), std(x(o)), ternary(abs(100*b(2)) < 0.01, 'STATIONARY', 'TRENDING'));
end
for xcv = [true false]
    D = zeros(n, 0); lab = 'FULL SAMPLE';
    if xcv, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'EX-2020Q1-2021Q4 (PRIMARY)'; end
    p('\n=== %s\n', lab);
    for v = 0:6
        if v == 0, nm = 'record target'; qv = zeros(n,1); free = false;
        else, c = ceil(v/2); free = mod(v,2) == 0; x = L(G{c,2}, 1); qv = x - mean(x(ok0)); nm = sprintf('%s %s', G{c,1}, ternary(free, 'phi free', 'phi = 1')); end
        S = nan(nE,1);
        for i = 1:nE, [y, Z] = spec(i, qv, free); b = Z(ok0,:)\y(ok0); e = y(ok0) - Z(ok0,:)*b; S(i) = e'*e; end
        [smin, im] = min(S); lr = T*log(S/smin); ci = EC(lr <= 3.84);
        [y, Z] = spec(im, qv, free); [b, se] = ols(y(ok0), Z(ok0,:)); bic = T*log(smin/T) + (size(Z,2) + 1)*log(T);
        p('   %-38s EC opt %.3f (95%% %.3f..%.3f) record-EC LR %.2f | BIC %8.2f | L2 %+.3f (t %+.2f) | a_df %+.3f (t %+.2f)', nm, EC(im), min(ci), max(ci), lr(i0), bic, b(1), b(1)/se(1), b(2), b(2)/se(2));
        if free, gm = b(3); sg = se(3); p(' | phi %+.3f (se %.3f; t vs 0 %+.2f, vs 1 %+.2f)', gm/EC(im), sg/EC(im), gm/sg, (gm/EC(im) - 1)/(sg/EC(im))); end
        p('\n');
    end
end
p('\nSP_K6 T0: DONE\n'); fclose(fid); type(out);

    function [y, Z] = spec(i, qv, free)
        gp = gap; if ~free, gp = gap + qv; end
        y = dl - Eg(:, i) - EC(i)*gp - l1*lag1; Z = [lag2 xdf]; if free, Z = [Z qv]; end, Z = [Z D];
    end
end

function init = get_init()
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<NASGU>
end

function [b, se] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*pinv(X'*X)));
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
