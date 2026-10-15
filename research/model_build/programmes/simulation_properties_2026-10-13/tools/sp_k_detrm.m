function sp_k_detrm(out)
% sp_k_detrm -- ROW SP.K0c (R241, PREREG_SP_K0c.md; Tier 0, the live record, no model change): deterministic terms in the non-mining
% business-investment host, PAC-consistent (the K0b h grid, evidence/sp_k/sp_k_pacnls_H.mat), EC profiled with L1 HELD at 0.33 (R240).
% Specs D0..D7 (COVID dummies, host constant, target trend, target step searched / 2008Q4 / 2013Q1, trend break searched, host-growth step
% searched, outlier dummies); the K1 accelerator forms under the BIC-preferred spec. Token 'SP_K DETRM: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EV = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_k'); HS = load(fullfile(EV, 'sp_k_pacnls_H.mat'));
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
init = get_init();   % a subfunction: evalc cannot create variables in a function that has nested functions
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf));
ec0 = pv('au_ecm_pac_binv'); l1 = pv('au_ib_nm_pac_L1'); assert(abs(l1 - 0.33) < 1e-12, 'R240 holds L1 at 0.33');
EC = HS.EC; nE = numel(EC); i0 = find(abs(EC - ec0) < 1e-9, 1); j0 = find(abs(HS.L1 - l1) < 1e-9, 1);
dh = max(abs(P0(ix) - HS.H(:, i0, j0, 1))); assert(dh < 1e-9, 'sp_k_detrm: the h grid does not belong to the live record');
p('SP_K DETRM | record EC %.4f, L1 %.2f (held, R240) | grid check %.1e | %s\n', ec0, l1, dh, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lib = log(g('AU_IB_NM')); dl = [nan; diff(lib)]; gap = L(g('AU_IB_NM_TARGET'), 1) - L(lib, 1); lag1 = L(dl, 1); lag2 = L(dl, 2);
O = g('AU_IB_NM_O'); docv = L(O,1) - L(O,2); hatw = pv('au_binv_hat_w'); isgn = strcmp(HS.hn, 'pac_binv_component1_pac_growth_neutrality_correction');
YD = g('AU_YHAT_NM_DEM'); Xy = L(YD,1) - L(YD,2); Xk = L(g('AU_Q_GAP'), 1); anc = [pv('au_ib_nm_pac_L2') pv('au_binv_ygap') pv('au_binv_kacc')];
Eg = nan(n, nE);
for i = 1:nE
    M_.params = P0; M_.params(ix) = HS.H(:, i, j0, 1); d = equation.evaluate(init, {'pe_ibnm_o', 'pe_ibhat'}); hv = HS.H(:, i, j0, 1);
    Eg(:, i) = d.pe_ibnm_o.data + hv(isgn)*docv + hatw*d.pe_ibhat.data;
end
M_.params = P0;
% K1 regressors (as sp_k_pacnls)
DF = g('AU_HH_COR') + g('AU_IH') + g('AU_G') + g('AU_IG') + g('AU_X'); ldf = log(DF); sg = isfinite(ldf);
tr = nan(n,1); [tr(sg), ~] = sample_hp_filter(ldf(sg), 1600); xb = [nan; diff(ldf) - diff(tr)];
cvq = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}; cov = ismember(q, cvq);
dy = [nan; diff(log(g('AU_YER')))]; dy = dy - mean(dy(isfinite(dy) & ~cov)); xc = L(dy, 1); YG = g('AU_Y_GAP'); xd = L(YG,1) - L(YG,2);
ok0 = all(isfinite([dl gap lag1 lag2 Xy Xk Eg(:, i0) xb L(xb,1) L(xb,2) xc xd]), 2); T = sum(ok0);
tt = (1:n)'; qd = @(s) find(strcmp(q, s)); dum = @(qs) cell2mat(cellfun(@(s) double(tt == qd(s)), qs, 'UniformOutput', false));
Dc = dum(cvq); trL = L(tt - qd('2008Q4'), 1);
p('host sample %s..%s (T %d) | EC grid %.3f..%.3f\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, T, EC(1), EC(end));
stepT = @(d) L(double(tt >= d), 1); brkT = @(d) L(max(0, tt - d), 1); stepH = @(d) double(tt >= d);
cand = find(ok0); cand = cand(cand >= qd('2000Q1') & cand <= qd('2022Q4') & cand >= find(ok0,1) + 8 & cand <= find(ok0,1,'last') - 8);
[~, S1] = fitspec(Dc, zeros(n,0)); [~, kk] = min(S1); SSR1 = S1(kk);
% searched breaks: best date by profile SSR
[dT, srT] = search(@(d) {Dc, stepT(d)}); [dB, srB] = search(@(d) {Dc, [trL brkT(d)]}); [dH, srH] = search(@(d) {[Dc stepH(d)], zeros(n,0)});
p('break searches (sup-LR vs D1 / vs D3 for the trend break; Andrews 5%% ~ 8.85, one break, 15%% trimming): target step %s sup-LR %.2f | trend break %s sup-LR %.2f | host-growth step %s sup-LR %.2f\n', ...
  q{dT}, T*log(SSR1/srT), q{dB}, T*log(fitmin({Dc, trL})/srB), q{dH}, T*log(SSR1/srH));
% D7 outliers from the D1 optimum
[b1, ~, e1, im1] = legsat(Dc, zeros(n,0)); s1 = std(e1); oq = find(ok0); oq = oq(abs(e1) > 3*s1 & ~cov(oq));
p('D1 optimum EC %.3f: outliers |e| > 3 s.e. (%.4f) outside 2020/21: %s\n', EC(im1), s1, strjoin(q(oq)', ' '));
Do = zeros(n, numel(oq)); for k = 1:numel(oq), Do(oq(k), k) = 1; end
S = {'D0 none', zeros(n,0), {}, zeros(n,0), {};
     'D1 COVID dummies', Dc, {}, zeros(n,0), {};
     'D2 D1 + host constant', [Dc ones(n,1)], {'host constant'}, zeros(n,0), {};
     'D3 D1 + target trend', Dc, {}, trL, {'target trend /q'};
     ['D4 D1 + target step ' q{dT} ' (searched)'], Dc, {}, stepT(dT), {'target step'};
     'D4a D1 + target step 2008Q4', Dc, {}, stepT(qd('2008Q4')), {'target step'};
     'D4b D1 + target step 2013Q1', Dc, {}, stepT(qd('2013Q1')), {'target step'};
     ['D5 D1 + target trend + break ' q{dB} ' (searched)'], Dc, {}, [trL brkT(dB)], {'target trend /q', 'trend change /q'};
     ['D6 D1 + host-growth step ' q{dH} ' (searched)'], [Dc stepH(dH)], {'host growth step'}, zeros(n,0), {};
     sprintf('D7 D1 + %d outlier dummies', numel(oq)), [Dc Do], {}, zeros(n,0), {}};
BIC = nan(size(S,1), 1); nm = {'L2', 'a_y', 'a_k'};
for s = 1:size(S,1)
    F = S{s,2}; Z = S{s,4}; [~, Sg] = fitspec(F, Z); [smin, im] = min(Sg); lr = T*log(Sg/smin); ci = EC(lr <= 3.84);
    kf = 3 + size(F,2) + size(Z,2) + 1; BIC(s) = T*log(smin/T) + kf*log(T);
    [b, se, e] = legsat(F, Z, im); rho = e(1:end-1)\e(2:end);
    p('\n=== %s: BIC %.2f, residual AR(1) %.3f\n    OPTIMUM EC %.3f (95%% LR %.3f..%.3f%s); record EC LR %.2f (chi2(1) 3.84)\n', S{s,1}, BIC(s), rho, EC(im), min(ci), max(ci), ...
      repmat(' -- reaches the grid edge', 1, any(ci == EC(1)) || any(ci == EC(end))), lr(i0));
    for c = 1:3, p('    %-18s %+9.4f (se %.4f) | t %+6.2f | anchor %+8.4f, t vs anchor %+6.2f\n', nm{c}, b(c), se(c), b(c)/se(c), anc(c), (b(c)-anc(c))/se(c)); end
    nf = size(F,2) - numel(S{s,3});
    for c = 1:numel(S{s,3}), k = 3 + nf + c; p('    %-18s %+9.5f (se %.5f) | t %+6.2f\n', S{s,3}{c}, b(k), se(k), b(k)/se(k)); end
    for c = 1:numel(S{s,5}), k = 3 + size(F,2) + c; p('    %-18s %+9.5f (se %.5f) | t %+6.2f   [target shift]\n', S{s,5}{c}, b(k), se(k), b(k)/se(k)); end
end
p('\nBIC relative to D1 (negative = preferred): %s\n', strjoin(arrayfun(@(s) sprintf('%s %+.2f', strtok(S{s,1}), BIC(s) - BIC(2)), 1:size(S,1), 'UniformOutput', false), ' | '));
[~, sb] = min(BIC); F = S{sb,2}; Z = S{sb,4}; [~, Sg] = fitspec(F, Z); [~, im] = min(Sg);
p('\nK1 under the BIC-preferred spec (%s) at EC %.3f:\n', S{sb,1}, EC(im));
base = dl - Eg(:, im) - EC(im)*gap - l1*lag1;
V = {'(a) record dYHAT_NM_DEM(-1)', Xy; '(b) FR-BDF26 ddf - ddf_bar (t)', xb; '(b'') the same (t-1)', L(xb,1); '(d) dY_GAP(-1)', xd; '(0) none', zeros(n,0)};
for v = 1:size(V,1)
    W = [lag2 V{v,2} Xk F EC(im)*Z]; [b, se, e] = ols(base(ok0), W(ok0,:)); bic = T*log(e'*e/T) + (size(W,2) + 1)*log(T);
    if isempty(V{v,2}), p('    %-32s BIC %8.2f\n', V{v,1}, bic); else, p('    %-32s %+8.4f (se %.4f, t %+6.2f) | BIC %8.2f\n', V{v,1}, b(2), se(2), b(2)/se(2), bic); end
end
p('\nSP_K DETRM: DONE\n'); fclose(fid_out); type(out);

    function [SSRmin, Sg] = fitspec(F, Z)
        Sg = nan(nE, 1);
        for ii = 1:nE
            y = dl - Eg(:, ii) - EC(ii)*gap - l1*lag1; W = [lag2 Xy Xk F EC(ii)*Z]; bb = W(ok0,:)\y(ok0); ee = y(ok0) - W(ok0,:)*bb; Sg(ii) = ee'*ee;
        end
        SSRmin = min(Sg);
    end
    function v = fitmin(c), v = fitspec(c{1}, c{2}); end
    function [dbest, sbest] = search(mk)
        sbest = inf; dbest = NaN;
        for dd = cand', c = mk(dd); v = fitmin(c); if v < sbest, sbest = v; dbest = dd; end, end
    end
    function [b, se, e, im] = legsat(F, Z, im)
        if nargin < 3, [~, Sg2] = fitspec(F, Z); [~, im] = min(Sg2); end
        y = dl - Eg(:, im) - EC(im)*gap - l1*lag1; W = [lag2 Xy Xk F EC(im)*Z]; [b, se, e] = ols(y(ok0), W(ok0,:));
    end
end

function [b, se, e] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*pinv(X'*X)));
end

function init = get_init()
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<NASGU>
end
