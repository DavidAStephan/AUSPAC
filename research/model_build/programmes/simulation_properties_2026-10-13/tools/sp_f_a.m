function sp_f_a(out)
% sp_f_a -- ROW SP.F stage A (R228, PREREG_SP_F_A.md; Tier 0, no model change): the consumption tax loading on OBSERVED tax data (ABS 5206).
% A1 the observed tax-rate gaps vs the synthetic AU_TAU_PAYG_GAP history; A2 the tax law; A3 the PAC-consistent host with the state's history
% replaced by the observed gap (every pe_* rebuilt), the loading L fixed / free / at the after-tax values; a long-run DOLS supplement.
% Token 'SP_F A: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EV = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence'); HS = load(fullfile(EV, 'sp_e', 'sp_d_pacnls_H.mat'));
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf));
EC = HS.EC; L1 = HS.L1; nE = numel(EC); nL = numel(L1); ec0 = pv('au_ecm_pac_consumption'); i0 = find(abs(EC - ec0) < 1e-9, 1); j0 = find(abs(L1 - pv('au_hh_cor_pac_L1')) < 1e-9, 1);
dh = max(abs(P0(ix) - HS.H(:, i0, j0))); assert(dh < 1e-9, 'sp_f_a: the h grid does not belong to the live record');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
p('SP_F A | record EC %.4f, tax loading au_c_tw_tau %.4f | h grid check %.1e | history %s..%s | %s\n', ec0, pv('au_c_tw_tau'), dh, q{1}, q{end}, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
% ---- A1: observed gaps on the model's quarters
T = readtable(fullfile(EV, 'sp_f', 'abs5206_tax.csv'), 'TextType', 'string');
[okq, loc] = ismember(string(q), T.quarter); tc = nan(n,1); ta = nan(n,1); tc(okq) = T.tau_coe(loc(okq)); ta(okq) = T.tau_all(loc(okq));
syn = g('AU_TAU_PAYG_GAP'); tt = (1:n)';
mk = @(x) x - mean(x(isfinite(x)));
dt = @(x) x - [ones(n,1) tt]*([ones(sum(isfinite(x)),1) tt(isfinite(x))]\x(isfinite(x)));
G = struct('name', {'tau_COE (mean-gap)', 'tau_ALL (mean-gap)', 'tau_COE (detrended)'}, 'x', {mk(tc), mk(ta), dt(tc)});
ok = isfinite(syn) & isfinite(tc);
p('\nA1 the synthetic AU_TAU_PAYG_GAP: sd %.5f, AR(1) %.3f\n', std(syn(ok)), syn(ok(2:end)&ok(1:end-1))\syn([false; ok(2:end)&ok(1:end-1)]));
for k = 1:numel(G)
    x = G(k).x; o = isfinite(x) & isfinite(syn); a1 = x(1:end-1); b1 = x(2:end); oo = isfinite(a1) & isfinite(b1);
    p('   %-20s mean of level %.4f | gap sd %.5f | AR(1) %.3f | corr with synthetic %+.3f\n', G(k).name, mean(tc(isfinite(tc)))*(k~=2) + mean(ta(isfinite(ta)))*(k==2), ...
      std(x(o)), a1(oo)\b1(oo), corr(x(o), syn(o)));
end
% ---- A2: the tax law
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}); yg = g('AU_Y_GAP');
p('\nA2 the tax law tau_t = c + rho*tau_{t-1} + alpha*Y_GAP_{t-1} (ported rho %.3f, alpha %.3f)\n', pv('rho_tau_PAYG'), pv('alpha_tau'));
for k = 1:numel(G)
    for xc = [false true]
        x = G(k).x; W = [ones(n,1) L(x,1) L(yg,1)]; o = all(isfinite([x W]), 2) & (~xc | ~cov);
        [b, se] = ols(x(o), W(o,:)); lab = 'full'; if xc, lab = 'ex-2020/21'; end
        p('   %-20s %-10s rho %.3f (se %.3f; t vs ported %+.2f) | alpha %+.4f (se %.4f; t vs 0 %+.2f, vs ported %+.2f) | T %d\n', G(k).name, lab, ...
          b(2), se(2), (b(2)-pv('rho_tau_PAYG'))/se(2), b(3), se(3), b(3)/se(3), (b(3)-pv('alpha_tau'))/se(3), sum(o));
    end
end
% ---- A3: the PAC-consistent host with the observed history
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; lag = L(dlc, 1); Lt = pv('au_c_tw_tau');
X5 = [g('AU_Y_GAP'), L(g('AU_WB_L'),1) - L(g('AU_WB_L'),2), g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1), g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1), ...
      L(g('AU_TR_H_REAL_GAP'),1) - L(g('AU_TR_H_REAL_GAP'),2)];
D = cell2mat(cellfun(@(s) double(strcmp(q, s)), {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}, 'UniformOutput', false));
tw = arrayfun(pv, {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh'}); isgn = strcmp(HS.hn, 'pac_consumption_component1_pac_growth_neutrality_correction');
peN = {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'};
for k = [0 1 2 3]   % 0 = the synthetic history (reference); 1..3 = the observed gaps
    I = init; if k > 0, x = G(k).x; x(~isfinite(x)) = 0; I.AU_TAU_PAYG_GAP = dseries(x, init.dates(1), 'AU_TAU_PAYG_GAP'); tau = x; nm = G(k).name; else, tau = syn; nm = 'synthetic (record)'; end
    targ0 = g('AU_HH_TARGET') - Lt*syn;   % the target WITHOUT its tax term (the live target carries Lt * synthetic tau)
    E0 = nan(n, nE, nL); Pt = nan(n, nE, nL);
    for i = 1:nE, for j = 1:nL
        M_.params = P0; M_.params(ix) = HS.H(:, i, j); d = equation.evaluate(I, peN); hv = HS.H(:, i, j);
        E0(:, i, j) = d.pe_ocor.data + hv(isgn)*(L(g('AU_HH_OCOR_L'),1) - L(g('AU_HH_OCOR_L'),2)) + tw(1)*d.pe_i_gap.data + tw(2)*d.pe_pi_gap.data + tw(3)*d.pe_yh.data;
        Pt(:, i, j) = d.pe_c_tau.data;
    end, end
    M_.params = P0;
    p('\nA3 [%s] host ex-2020/21 (COVID dummies), the tax loading L in the target AND its expectation\n', nm);
    res = struct();
    for spec = {'fixed -0.2387', 'FREE', 'after-tax -0.70', 'after-tax -1.19'}
        Lfix = []; switch spec{1}, case 'fixed -0.2387', Lfix = Lt; case 'after-tax -0.70', Lfix = -0.70; case 'after-tax -1.19', Lfix = -1.19; end
        S = inf(nE, nL); bestb = [];
        for i = 1:nE, for j = 1:nL
            z = EC(i)*L(tau,1) + Pt(:, i, j);   % one regressor: d(dlnC)/dL
            y = dlc - E0(:, i, j) - EC(i)*(L(targ0,1) - L(lc,1)) - L1(j)*lag;
            if isempty(Lfix), W = [X5 z D]; else, y = y - Lfix*z; W = [X5 D]; end
            o = all(isfinite([y W]), 2); b = W(o,:)\y(o); e = y(o) - W(o,:)*b; S(i, j) = e'*e;
        end, end
        Tn = sum(all(isfinite([dlc X5 L(tau,1)]), 2)); [smin, kk] = min(S(:)); [im, jm] = ind2sub(size(S), kk); lr = Tn*log(S/smin); ci = EC(min(lr, [], 2) <= 3.84);
        kpar = 5 + 8 + 2 + isempty(Lfix); bic = Tn*log(smin/Tn) + kpar*log(Tn);
        z = EC(im)*L(tau,1) + Pt(:, im, jm); y = dlc - E0(:, im, jm) - EC(im)*(L(targ0,1) - L(lc,1)) - L1(jm)*lag;
        if isempty(Lfix)
            W = [X5 z D]; o = all(isfinite([y W]), 2); [b, se] = ols(y(o), W(o,:)); Lh = b(6); Ls = se(6);
            p('   L FREE      : L %+.4f (se %.4f) | t vs 0 %+.2f, vs -0.2387 %+.2f, vs -0.70 %+.2f, vs -1.19 %+.2f | EC %.3f (%.3f..%.3f) L1 %.2f | BIC %.2f\n', ...
              Lh, Ls, Lh/Ls, (Lh-Lt)/Ls, (Lh+0.70)/Ls, (Lh+1.19)/Ls, EC(im), min(ci), max(ci), L1(jm), bic);
        else
            p('   L %-11s: EC %.3f (%.3f..%.3f) L1 %.2f | SSR %.6e | BIC %.2f\n', spec{1}(max(1,end-10):end), EC(im), min(ci), max(ci), L1(jm), smin, bic);
        end
    end
end
% ---- long-run supplement
yl = lc - g('AU_HH_OCOR_L');
for k = [1 2]
    Z = [g('AU_I_GAP') g('AU_PI_GAP') G(k).x]; K = 3; dZ = [nan(1,K); diff(Z)]; LL = [];
    for sh = -2:2, if sh >= 0, LL = [LL L(dZ, sh)]; else, LL = [LL [dZ(1-sh:end,:); nan(-sh,K)]]; end, end %#ok<AGROW>
    W = [Z ones(n,1) LL]; o = all(isfinite([yl W]), 2) & ~cov; [b, se] = ols(yl(o), W(o,:), 4);
    p('\nLONG RUN ex-2020/21, DOLS ln C - OCOR_L on rate gaps + %s: tax %+.4f (se %.4f; t vs 0 %+.2f, vs -0.2387 %+.2f, vs -0.70 %+.2f, vs -1.19 %+.2f), T %d\n', ...
      G(k).name, b(3), se(3), b(3)/se(3), (b(3)-Lt)/se(3), (b(3)+0.70)/se(3), (b(3)+1.19)/se(3), sum(o));
end
p('\nSP_F A: DONE\n'); fclose(fid_out); type(out);
end

function [b, se] = ols(y, X, nw)
if nargin < 3, nw = 0; end
T = numel(y); k = size(X,2); XX = inv(X'*X); b = XX*(X'*y); e = y - X*b;
if nw == 0, V = (e'*e/(T-k))*XX; else
    S = (X.*e)'*(X.*e); for l = 1:nw, w = 1 - l/(nw+1); Gm = (X(l+1:end,:).*e(l+1:end))'*(X(1:end-l,:).*e(1:end-l)); S = S + w*(Gm + Gm'); end
    V = XX*S*XX*T/(T-k); end
se = sqrt(diag(V));
end
