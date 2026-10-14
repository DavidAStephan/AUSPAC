function sp_d_detrm(out, mode)
% sp_d_detrm -- ROW SP.D3b (R220, PREREG_SP_D3b.md; Tier 0, the live record, no model change): deterministic terms in the consumption host,
% estimated PAC-consistently (the SP.D2 h grid, sp_d_pacnls_H.mat: h re-minted at each (EC, L1)). Specs D0..D7 (COVID dummies, host constant,
% target step 2008Q4, target trend, host-growth step, 2022 re-opening dummies); plus the long-run DOLS with a step / trend. Token 'SP_D DETRM: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EV = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_d'); HS = load(fullfile(EV, 'sp_d_pacnls_H.mat'));
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
if nargin < 2, mode = 'record'; end
if strcmp(mode, 'nonet')   % SP.D3d (R222): the foreign-owned mining netting OUT of permanent income on history, constant re-centred on the sample
    mf = [NaN; log(init.AU_HH_YPOT.data(1:end-1)) - init.AU_YSTAR_L.data(1:end-1)];   % log mining factor (-1); YPOT = exp(YSTAR)*factor since SP.D1
    qq = init.dates.strings; qq = qq(:); okm = isfinite(mf); adj = mf - mean(mf(okm));   % the history starts 1997Q2, inside the constant's rangeOLS
    init.AU_HH_OCOR_L = dseries(init.AU_HH_OCOR_L.data - adj, init.dates(1), 'AU_HH_OCOR_L');
    init.AU_HH_TARGET = dseries(init.AU_HH_TARGET.data - adj, init.dates(1), 'AU_HH_TARGET');
end
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf));
EC = HS.EC; L1 = HS.L1; nE = numel(EC); nL = numel(L1); ec0 = pv('au_ecm_pac_consumption'); i0 = find(abs(EC - ec0) < 1e-9); j0 = 2;
dh = max(abs(P0(ix) - HS.H(:, i0, j0)));
p('SP_D DETRM [%s] | record EC %.4f | h grid vs the live joint at the record point max|diff| %.2e (must be ~0: the grid belongs to this record) | %s\n', mode, ec0, dh, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
assert(dh < 1e-9, 'sp_d_detrm: the saved h grid does not belong to the live record');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; gap = L(g('AU_HH_TARGET'), 1) - L(lc, 1); lag = L(dlc, 1);
X5 = [g('AU_Y_GAP'), L(g('AU_WB_L'),1) - L(g('AU_WB_L'),2), g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1), g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1), ...
      L(g('AU_TR_H_REAL_GAP'),1) - L(g('AU_TR_H_REAL_GAP'),2)];
n5 = {'Y_GAP (b3_c)','dWB(-1) (alpha_c_wb)','dDSR (au_c_dsr)','dDEP (au_c_dep)','dTR(-1) (au_c_trwb)'};
a5 = arrayfun(pv, {'b3_c','alpha_c_wb','au_c_dsr','au_c_dep','au_c_trwb'});
docv = L(g('AU_HH_OCOR_L'),1) - L(g('AU_HH_OCOR_L'),2);
tw = arrayfun(pv, {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau'}); isgn = strcmp(HS.hn, 'pac_consumption_component1_pac_growth_neutrality_correction');
peN = {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'};
Eg = nan(n, nE, nL);   % the expectation sum at every grid point (computed once)
for i = 1:nE, for j = 1:nL
    M_.params = P0; M_.params(ix) = HS.H(:, i, j); d = equation.evaluate(init, peN); hv = HS.H(:, i, j);
    Eg(:, i, j) = d.pe_ocor.data + hv(isgn)*docv + tw(1)*d.pe_i_gap.data + tw(2)*d.pe_pi_gap.data + tw(3)*d.pe_yh.data + tw(4)*d.pe_c_tau.data;
end, end
M_.params = P0;
qd = @(s) find(strcmp(q, s)); tt = (1:n)'; i08 = qd('2008Q4');
step = double(tt >= i08); stepL = L(step, 1); trL = L(tt - i08, 1);   % trend centred at 2008Q4 (so the step and the trend are not collinear by construction)
cvq = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}; rq = {'2022Q1','2022Q2','2022Q3','2022Q4'};
dum = @(qs) cell2mat(cellfun(@(s) double(tt == qd(s)), qs, 'UniformOutput', false));
ok0 = all(isfinite([dlc gap lag X5 Eg(:, i0, j0)]), 2);
p('host sample %s..%s (%d q); 2008Q4 = obs %d\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, sum(ok0), i08);
% spec: {name, fixed regressors (n x k), names, ec-scaled regressors (n x m), names}
S = {'D0 none', zeros(n,0), {}, zeros(n,0), {};
     'D1 COVID dummies 2020Q1-2021Q4', dum(cvq), {}, zeros(n,0), {};
     'D2 D1 + host constant', [dum(cvq) ones(n,1)], {'host constant'}, zeros(n,0), {};
     'D3 D1 + target step 2008Q4', dum(cvq), {}, stepL, {'target step 2008Q4 (delta)'};
     'D4 D1 + target trend', dum(cvq), {}, trL, {'target trend per q (tau)'};
     'D5 D1 + target step + trend', dum(cvq), {}, [stepL trL], {'target step 2008Q4 (delta)', 'target trend per q (tau)'};
     'D6 D1 + host-growth step 2008Q4', [dum(cvq) step], {'host growth step 2008Q4'}, zeros(n,0), {};
     'D7 D1 + re-opening dummies 2022Q1-Q4', [dum(cvq) dum(rq)], {}, zeros(n,0), {}};
BIC = nan(size(S,1), 1);
for s = 1:size(S,1)
    F = S{s,2}; Z = S{s,4}; nd = size(F,2) - numel(S{s,3}); Sg = nan(nE, nL);
    for i = 1:nE, for j = 1:nL
        y = dlc - Eg(:, i, j) - EC(i)*gap - L1(j)*lag; W = [X5 F EC(i)*Z]; ok = ok0 & all(isfinite(W), 2);
        b = W(ok,:)\y(ok); e = y(ok) - W(ok,:)*b; Sg(i, j) = e'*e;
    end, end
    T = sum(ok0 & all(isfinite([F Z]), 2)); [smin, k] = min(Sg(:)); [im, jm] = ind2sub(size(Sg), k); lr = T*log(Sg/smin);
    ci = EC(min(lr, [], 2) <= 3.84); kf = 5 + size(F,2) + size(Z,2) + 2; BIC(s) = T*log(smin/T) + kf*log(T);
    y = dlc - Eg(:, im, jm) - EC(im)*gap - L1(jm)*lag; W = [X5 F EC(im)*Z]; ok = ok0 & all(isfinite(W), 2);
    [b, se, e] = ols(y(ok), W(ok,:)); rho = e(1:end-1)\e(2:end);
    p('\n=== %s: T %d, SSR %.6e, BIC %.2f, residual AR(1) %.3f\n', S{s,1}, T, smin, BIC(s), rho);
    p('    OPTIMUM EC %.3f (95%% LR %.3f..%.3f%s), L1 %.3f; record point LR %.2f (chi2(2) 5.99)\n', EC(im), min(ci), max(ci), ...
      repmat(' -- touches the grid edge', 1, any(ci == EC(1)) || any(ci == EC(end))), L1(jm), lr(i0, j0));
    for jj = 1:5, p('    %-30s %+9.5f (se %.5f) | t %+6.2f | anchor %+9.5f, t vs anchor %+6.2f\n', n5{jj}, b(jj), se(jj), b(jj)/se(jj), a5(jj), (b(jj)-a5(jj))/se(jj)); end
    for jj = 1:numel(S{s,3}), c = 5 + nd + jj; p('    %-30s %+9.5f (se %.5f) | t %+6.2f\n', S{s,3}{jj}, b(c), se(c), b(c)/se(c)); end
    for jj = 1:numel(S{s,5}), c = 5 + size(F,2) + jj; p('    %-30s %+9.5f (se %.5f) | t %+6.2f   [the coefficient on EC*regressor IS the target shift]\n', S{s,5}{jj}, b(c), se(c), b(c)/se(c)); end
    if strcmp(S{s,1}(1:2), 'D7'), c = 5 + 8 + (1:4); p('    re-opening dummies 2022Q1-Q4: %s (t %s)\n', sprintf('%+.4f ', b(c)), sprintf('%+.2f ', b(c)./se(c))); end
    [b2, se2] = ols(dlc(ok) - EC(im)*gap(ok) - L1(jm)*lag(ok), [W(ok,:) Eg(ok, im, jm)]);
    p('    theta_E at the optimum: %+.4f (se %.4f), t vs 1 %+.2f\n', b2(end), se2(end), (b2(end)-1)/se2(end));
end
p('\nBIC relative to D1 (negative = preferred): %s\n', strjoin(arrayfun(@(s) sprintf('%s %+.2f', S{s,1}(1:2), BIC(s) - BIC(2)), 1:size(S,1), 'UniformOutput', false), ' | '));
% long run: DOLS of lnC - OCOR on the rate gaps, + step 2008Q4, + trend (SP.D H5 form)
yl = lc - g('AU_HH_OCOR_L'); cov = ismember(q, cvq);
LR = {'rate gaps', [g('AU_I_GAP') g('AU_PI_GAP')], {'I_GAP','PI_GAP'};
      'rate gaps + step 2008Q4', [g('AU_I_GAP') g('AU_PI_GAP') step], {'I_GAP','PI_GAP','step 2008Q4'};
      'rate gaps + trend', [g('AU_I_GAP') g('AU_PI_GAP') tt - i08], {'I_GAP','PI_GAP','trend'};
      'rate gaps + step + trend', [g('AU_I_GAP') g('AU_PI_GAP') step tt - i08], {'I_GAP','PI_GAP','step 2008Q4','trend'}};
for s = 1:size(LR,1), for xc = [false true]
    ZZ = LR{s,2}; K = size(ZZ,2); kd = min(K, 2); dZ = [nan(1,kd); diff(ZZ(:,1:kd))]; LL = [];
    for sh = -2:2, if sh >= 0, LL = [LL L(dZ, sh)]; else, LL = [LL [dZ(1-sh:end,:); nan(-sh,kd)]]; end, end %#ok<AGROW>
    W = [ZZ ones(n,1) LL]; okl = all(isfinite([yl W]), 2) & (~xc | ~cov);
    [b, se, e] = ols(yl(okl), W(okl,:), 4); rho = e(1:end-1)\e(2:end); lab = 'FULL'; if xc, lab = 'EX-2020/21'; end
    p('\nLONG RUN {%s} %s: DOLS of lnC - OCOR_L, %d q, s %.5f, residual AR(1) %.3f\n', LR{s,1}, lab, sum(okl), std(e), rho);
    for jj = 1:K, p('    %-14s %+9.5f (se %.5f) | t %+6.2f\n', LR{s,3}{jj}, b(jj), se(jj), b(jj)/se(jj)); end
end, end
p('\nSP_D DETRM: DONE\n'); fclose(fid_out); type(out);
end

function [b, se, e] = ols(y, X, nw)
if nargin < 3, nw = 0; end
T = numel(y); k = size(X,2); XX = inv(X'*X); b = XX*(X'*y); e = y - X*b; s2 = e'*e/(T-k);
if nw == 0, V = s2*XX; else
    S = (X.*e)'*(X.*e); for l = 1:nw, w = 1 - l/(nw+1); G = (X(l+1:end,:).*e(l+1:end))'*(X(1:end-l,:).*e(1:end-l)); S = S + w*(G + G'); end
    V = XX*S*XX*T/(T-k); end
se = sqrt(diag(V));
end
