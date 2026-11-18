function cl_consumption_t0()
% cl_consumption_t0 -- programme A3 group CL (2026-11-17; spec specs/a3/CL.md, findings 12 (consumption part) and 7). DATA TIER 0, no model change.
% DRAFT, NOT RUN BY ITS AUTHOR. The frame of SP.D2 / cons_htm_tier0 (register 1.-818, 1.-1079; research/model_build/programmes/
% review_fixes_workflow_2026-10-27/tools/cons_htm_tier0.m), updated to the record host (joint 124cabfbb2df: no pe_c_tau term any more):
% the joint's data-launched history (auspac_baseline), the host's own expectation terms rebuilt by equation.evaluate at the RECORD h, and
%     y = dlog C - E - ec*(T(-1) - c(-1)) - L1*dlog C(-1)
% regressed by OLS (and Newey-West(4)) on the host's five short-run legs, with a constant (auspac_baseline's ROW BL1b shifts the target's
% history by its launch add-factor, which a constant absorbs), full sample and ex-2020Q1-2021Q4 (one dummy per quarter).
%
% PART A, FINDING 12 (au_c_dsr, au_c_dep: ported impact loadings on the changes of the debt-service and deposit-income gaps, PERCENT class,
% the /100 folded into the loading, consumption.mod:284-285). DECISION RULE, stated before the run: in the GOVERNING regression (C0, all five
% legs free, ex-2020Q1-2021Q4 with dummies -- the consumption block's convention since R380) each loading is KEPT AT ITS ESTIMATE if
% |t vs 0| >= 1.96 under BOTH the OLS and the Newey-West(4) standard error AND it has the theory sign (au_c_dsr < 0, au_c_dep > 0);
% otherwise it is set to ZERO and disclosed with both samples' numbers. C1 (the other three legs held at their live values) is a robustness read.
% PART B, FINDING 7 (diagnostic; the landing form of F7 is gap form and does not change history, so no coefficient is re-set from this part):
% the wage-and-transfer leg and the output-gap leg in their candidate forms, each swapped for the live one in C0, with t and the BIC change.
%   cd <tree>/auspac/model; matlab -batch "addpath('<dynare>'); addpath('<abs path to tools/a3>'); cl_consumption_t0"     Token: CL CONSUMPTION T0: DONE
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', '..', 'evidence', 'a3'); if ~isfolder(evdir), mkdir(evdir); end
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'cl_consumption_t0: run with CWD = auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
fid = fopen(fullfile(evdir, 'cl_consumption_t0.txt'), 'w'); assert(fid > 0);
p = @(varargin) say(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod'); [st, stamp] = system(sprintf('python3 "%s" --stamp', fullfile(root, 'aux', 'model_facts.py')));
p('CL CONSUMPTION T0 | consumption_joint.mod %s | %s\nmodel_facts --stamp (status %d): %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), st, strtrim(stamp));
% CONTROL C-H: the host this test hand-rebuilds must be the record's, term for term (a changed host would make y a different object)
host = regexp(fileread('consumption_joint.mod'), '^\s*diff\(log\(AU_HH_COR\)\) =  ([^\n]*);\s*$', 'tokens', 'once', 'lineanchors');
want = ['au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+b3_c*AU_Y_GAP' ...
        '+alpha_c_wb*diff(AU_WT_H_REAL_GAP(-1))+au_c_dsr*AU_DSR_GAP-au_c_dsr*AU_DSR_GAP(-1)+au_c_dep*AU_DEP_INC_GAP-au_c_dep*AU_DEP_INC_GAP(-1)' ...
        '+au_c_trwb*AU_TR_H_REAL_GAP(-1)-au_c_trwb*AU_TR_H_REAL_GAP(-2)+pe_ocor+pac_consumption_component1_pac_growth_neutrality_correction' ...
        '*diff(AU_HH_OCOR_L(-1))+au_c_tw_i*pe_i_gap+au_c_tw_pi*pe_pi_gap+au_c_tw_yh*pe_yh+res_AU_HH_COR'];
assert(~isempty(host) && strcmp(strtrim(host{1}), want), 'cl_consumption_t0 CONTROL C-H: the host is not the record''s (joint 124cabfbb2df); re-write y first');
p('CONTROL C-H PASS: the host is the record''s, term for term\n');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
pv = @(nm) M_.params(strcmp(M_.param_names, nm));
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<ASGLU>
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k, size(x, 2)); x(1:end-k, :)];
g = @(nm) init.(nm).data;
ec = pv('au_ecm_pac_consumption'); l1 = pv('au_hh_cor_pac_L1');
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; tg = L(g('AU_HH_TARGET'), 1) - L(lc, 1);
d = equation.evaluate(init, {'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh'});
oc = g('AU_HH_OCOR_L'); GN = pv('pac_consumption_component1_pac_growth_neutrality_correction');
E = d.pe_ocor.data + GN*(L(oc, 1) - L(oc, 2)) + pv('au_c_tw_i')*d.pe_i_gap.data + pv('au_c_tw_pi')*d.pe_pi_gap.data + pv('au_c_tw_yh')*d.pe_yh.data;
y = dlc - E - ec*tg - l1*L(dlc, 1);
wt = g('AU_WT_H_REAL_GAP'); yg = g('AU_Y_GAP'); dsr = g('AU_DSR_GAP'); dep = g('AU_DEP_INC_GAP'); tr = g('AU_TR_H_REAL_GAP');
X5 = [yg, L(wt, 1) - L(wt, 2), dsr - L(dsr, 1), dep - L(dep, 1), L(tr, 1) - L(tr, 2)];
n5 = {'Y_GAP (b3_c)', 'dWT(-1) (alpha_c_wb)', 'dDSR (au_c_dsr)', 'dDEP (au_c_dep)', 'dTR(-1) (au_c_trwb)'};
a5 = cellfun(pv, {'b3_c', 'alpha_c_wb', 'au_c_dsr', 'au_c_dep', 'au_c_trwb'});
cov = ismember(q, {'2020Q1', '2020Q2', '2020Q3', '2020Q4', '2021Q1', '2021Q2', '2021Q3', '2021Q4'});
ok0 = all(isfinite([y X5]), 2); one = ones(n, 1);
p('record point: EC %.4f, L1 %.4f | host sample %s..%s (%d q) | sd y %.5f | live legs: %s\n', ec, l1, q{find(ok0, 1)}, q{find(ok0, 1, 'last')}, ...
  sum(ok0), std(y(ok0)), sprintf('%+.6g ', a5));
p('units: AU_DSR_GAP and AU_DEP_INC_GAP are PERCENT class, so a coefficient is per pp, the class of the live au_c_dsr / au_c_dep (alpha/100)\n');
dum = @(xc, ok) local_dum(xc, cov & ok, n);
% ---------------------------------------------------------------- PART A: finding 12
p('\n=== PART A (finding 12): the debt-service and deposit-income legs ===\n');
verdict = cell(2, 1);
for xc = [false true]
    lab = 'FULL SAMPLE'; if xc, lab = 'EX-2020Q1-2021Q4 (one dummy per quarter) -- GOVERNING'; end
    D = dum(xc, ok0); Z = [one X5 D];
    [b, se, sen, ssr, T] = ols(y(ok0), Z(ok0, :));
    p('\n-- C0, five legs free + constant, %s (T %d, SSR %.4e)\n', lab, T, ssr);
    for j = 1:5
        k = j + 1; p('    %-24s %+10.6f  OLS se %.6f t %+6.2f | NW(4) t %+6.2f | live %+10.6f, t vs live %+6.2f\n', n5{j}, b(k), se(k), b(k)/se(k), b(k)/sen(k), a5(j), (b(k) - a5(j))/se(k));
    end
    [w, pw] = wald(b([4 5]), local_cov(Z(ok0, :), y(ok0), b), [4 5]); p('    joint Wald (dDSR, dDEP) = 0: chi2(2) %.2f, p %.3f\n', w, pw);
    if xc
        rd = b(4) < 0 && abs(b(4)/se(4)) >= 1.96 && abs(b(4)/sen(4)) >= 1.96; rp = b(5) > 0 && abs(b(5)/se(5)) >= 1.96 && abs(b(5)/sen(5)) >= 1.96;
        verdict{1} = local_v('au_c_dsr', rd, b(4)); verdict{2} = local_v('au_c_dep', rp, b(5));
    end
    % C1: the other three legs at their live values, the two tested legs free
    yc = y - a5(1)*X5(:, 1) - a5(2)*X5(:, 2) - a5(5)*X5(:, 5); Zc = [one X5(:, [3 4]) D];
    [b1, se1, sen1] = ols(yc(ok0), Zc(ok0, :));
    p('    C1 (b3_c, alpha_c_wb, au_c_trwb at live): dDSR %+.6f (t %+5.2f, NW %+5.2f) | dDEP %+.6f (t %+5.2f, NW %+5.2f)\n', b1(2), b1(2)/se1(2), b1(2)/sen1(2), b1(3), b1(3)/se1(3), b1(3)/sen1(3));
end
p('\nDECISION (rule in the header; governing = C0 ex-2020-21): %s; %s\n', verdict{1}, verdict{2});
p('memo, earlier reads of the same legs (not this run): SP.D2 1.-818 full -0.02619 (t -0.89) / +0.04337 (t +0.67), ex-2020/21 -0.01405 (t -1.57) / +0.02234 (t +1.14);\n');
p('      cons_htm_tier0 2026-10-30 (joint 51a51d22) full +0.00143 (t +0.11) / +0.00159 (t +0.06), ex-2020-21 +0.00337 (t +0.47) / -0.00025 (t -0.02)\n');
% ---------------------------------------------------------------- PART B: finding 7 (diagnostic)
p('\n=== PART B (finding 7, diagnostic): candidate forms of the two legs, each swapped into C0 ===\n');
els = g('AU_ELS_L'); gq = g('AU_G_QNM'); hd = log(g('AU_HH_DIR')); ly = log(g('AU_YER'));
hpg = [nan; diff(hpt(ly, 1600))];                                 % FR-BDF 2026 p.45: y-tilde = the HP trend of output growth (two-sided on history)
W = {'W0 live: dWT(-1) = d[log HH_DIR - ELS](-1) + payg', X5(:, 2);
     'W1 Tier D form: dWT(-1) + dELS(-1) - G_QNM(-1)/100', X5(:, 2) + L([nan; diff(els)], 1) - L(gq, 1)/100;
     'W2 FR-BDF 2026 eq.35: dlog HH_DIR(-1) - HP trend output growth(-1)', L([nan; diff(hd)], 1) - L(hpg, 1)};
G = {'G0 live: Y_GAP', X5(:, 1); 'G1 FR-BDF 2019 eq.61: d(Y_GAP)', [nan; diff(yg)]; 'G2 dlog YER - G_QNM/100', [nan; diff(ly)] - gq/100};
for xc = [false true]
    D = dum(xc, ok0); lab = 'full'; if xc, lab = 'ex-2020-21'; end
    for k = 1:size(W, 1)
        Xk = X5; Xk(:, 2) = W{k, 2}; ok = ok0 & all(isfinite(Xk), 2); Dk = dum(xc, ok); [b, se, sen, s1, T] = ols(y(ok), [one(ok) Xk(ok, :) Dk(ok, :)]);
        [~, ~, ~, s0] = ols(y(ok), [one(ok) X5(ok, :) Dk(ok, :)]);   % the live form on the SAME rows
        p('  %-10s %-62s coef %+8.4f (t %+5.2f, NW %+5.2f) | T %d | dBIC vs live %+6.2f\n', lab, W{k, 1}, b(3), b(3)/se(3), b(3)/sen(3), T, T*log(s1/s0));
    end
    for k = 1:size(G, 1)
        Xk = X5; Xk(:, 1) = G{k, 2}; ok = ok0 & all(isfinite(Xk), 2); Dk = dum(xc, ok); [b, se, sen, s1, T] = ols(y(ok), [one(ok) Xk(ok, :) Dk(ok, :)]);
        [~, ~, ~, s0] = ols(y(ok), [one(ok) X5(ok, :) Dk(ok, :)]);   % the live form on the SAME rows
        p('  %-10s %-62s coef %+8.4f (t %+5.2f, NW %+5.2f) | T %d | dBIC vs live %+6.2f\n', lab, G{k, 1}, b(2), b(2)/se(2), b(2)/sen(2), T, T*log(s1/s0));
    end
end
p('reading Part B: same parameter count in every swap, so dBIC = T*log(SSR/SSR_live) (negative favours the candidate). The output-gap leg is\n');
p('contemporaneous (OLS is biased up: Y_GAP contains C; R380''s IV ex-2020-21 was 0.165, t 1.28); this part sizes, it does not set.\n');
p('\nCL CONSUMPTION T0: DONE\n'); fclose(fid);
end

function say(fid, varargin), fprintf(fid, varargin{:}); fprintf(varargin{:}); end
function D = local_dum(xc, mask, n)
D = zeros(n, 0); if ~xc, return, end
ix = find(mask); D = zeros(n, numel(ix)); for k = 1:numel(ix), D(ix(k), k) = 1; end
end
function s = local_v(nm, keep, b)
if keep, s = sprintf('%s KEEP at the estimate %+.6f', nm, b); else, s = sprintf('%s -> 0 (not significant with the theory sign; disclose)', nm); end
end
function [b, se, sen, ssr, T] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X, 2); ssr = e'*e; XXi = inv(X'*X);
se = sqrt(diag((ssr/(T - k))*XXi));
Xe = X.*e; S = Xe'*Xe; for l = 1:4, G = Xe(l+1:end, :)'*Xe(1:end-l, :); S = S + (1 - l/5)*(G + G'); end
sen = sqrt(diag(XXi*S*XXi));
end
function V = local_cov(X, y, b)
e = y - X*b; T = numel(y); k = size(X, 2); V = (e'*e/(T - k))*inv(X'*X);
end
function [w, pval] = wald(bs, V, ix)
Vs = V(ix, ix); w = bs(:)'*(Vs\bs(:)); assert(numel(ix) == 2); pval = exp(-w/2);   % chi2(2) survival, exact; no toolbox
end
function tr = hpt(x, lam)
tr = nan(size(x)); ok = find(isfinite(x)); ok = ok(1):ok(end); z = x(ok); assert(all(isfinite(z)), 'hpt: a gap inside the series');
m = numel(z); e = ones(m, 1); D2 = spdiags([e -2*e e], 0:2, m-2, m); tr(ok) = (speye(m) + lam*(D2'*D2))\z;
end
