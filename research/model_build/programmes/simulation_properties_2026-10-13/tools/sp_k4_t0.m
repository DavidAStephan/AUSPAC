function sp_k4_t0(out)
% sp_k4_t0 -- ROW SP.K4 Tier 0 (PREREG_SP_K4.md; the live record, no model change): FR-BDF 2026's accelerator in the business-investment host
% at EC 0.096, L1 0.33, a_k 0 (R242), L2 free, with three trends for final demand: HP (the ruling's object), potential output growth
% (the implemented form) and a constant. Token 'SP_K4 T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EV = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_k'); HS = load(fullfile(EV, 'sp_k_pacnls_H.mat'));
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
init = get_init();
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf));
ec = pv('au_ecm_pac_binv'); l1 = pv('au_ib_nm_pac_L1'); i0 = find(abs(HS.EC - ec) < 1e-9, 1); j0 = find(abs(HS.L1 - l1) < 1e-9, 1);
dh = max(abs(P0(ix) - HS.H(:, i0, j0, 1))); assert(dh < 1e-9);
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lib = log(g('AU_IB_NM')); dl = [nan; diff(lib)]; gap = L(g('AU_IB_NM_TARGET'), 1) - L(lib, 1); lag1 = L(dl, 1); lag2 = L(dl, 2);
O = g('AU_IB_NM_O'); docv = L(O,1) - L(O,2); isgn = strcmp(HS.hn, 'pac_binv_component1_pac_growth_neutrality_correction');
d = equation.evaluate(init, {'pe_ibnm_o', 'pe_ibhat'}); E = d.pe_ibnm_o.data + P0(ix(isgn))*docv + pv('au_binv_hat_w')*d.pe_ibhat.data;
DF = g('AU_HH_COR') + g('AU_IH') + g('AU_G') + g('AU_IG') + g('AU_X'); ldf = log(DF); ddf = [nan; diff(ldf)]; sg = isfinite(ldf);
tr = nan(n,1); [tr(sg), ~] = sample_hp_filter(ldf(sg), 1600); dys = [nan; diff(g('AU_YSTAR_L'))];
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
X = {'(i) ddf - ddf_HP (the ruling''s object)', ddf - [nan; diff(tr)]; '(ii) ddf - dYSTAR (IMPLEMENTED)', ddf - dys; '(iii) ddf - mean(ddf)', ddf - mean(ddf(isfinite(ddf) & ~cov)); '(iv) ddf - au_g_y/100 (R243 IMPLEMENTED)', ddf - pv('au_g_y')/100};
y = dl - E - ec*gap - l1*lag1;
ok = all(isfinite([y lag2 X{1,2} X{2,2} X{3,2} X{4,2}]), 2);
x2 = X{2,2}; p('SP_K4 T0 | EC %.3f L1 %.2f a_k 0 | grid check %.1e | sample %s..%s (T %d) | %s\n', ec, l1, dh, q{find(ok,1)}, q{find(ok,1,'last')}, sum(ok), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('history: ddf - dYSTAR mean %+.5f, sd %.5f (full); mean %+.5f ex-2020/21 | ddf mean %+.5f, dYSTAR mean %+.5f\n', mean(x2(ok)), std(x2(ok)), mean(x2(ok & ~cov)), mean(ddf(ok)), mean(dys(ok)));
i07 = find(strcmp(q, '2007Q1'));
for smp = {'FULL SAMPLE (the ruling''s)', zeros(n,0); 'EX-2020/21 + 2007Q1 dummy', [double((1:n)' == i07) cell2mat(arrayfun(@(k) double((1:n)' == k), find(cov)', 'UniformOutput', false))]}'
    D = smp{2}; p('\n=== %s\n', smp{1});
    for v = 1:size(X,1)
        W = [lag2 X{v,2} D]; [b, se, e] = ols(y(ok), W(ok,:)); T = sum(ok); bic = T*log(e'*e/T) + size(W,2)*log(T);
        p('   %-40s beta3 %+.4f (se %.4f, t %+.2f) | L2 %+.3f (t %+.2f) | BIC %.2f\n', X{v,1}, b(2), se(2), b(2)/se(2), b(1), b(1)/se(1), bic);
        if v == 4 && isempty(D), b2 = b(2); s2 = se(2); end
    end
end
p('\nRULE (R243): implemented beta3 = (iv) full sample %+.4f (se %.4f, t %+.2f); inside 0.78 +/- se: %s; significant: %s -> %s\n', b2, s2, b2/s2, ...
  string(abs(b2 - 0.78) <= s2), string(abs(b2/s2) >= 1.96), ternary(abs(b2 - 0.78) <= s2 && abs(b2/s2) >= 1.96, 'BUILD', 'STOP, the principal is told'));
p('\nSP_K4 T0: DONE\n'); fclose(fid); type(out);
end

function init = get_init()
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<NASGU>
end

function [b, se, e] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*inv(X'*X)));
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
