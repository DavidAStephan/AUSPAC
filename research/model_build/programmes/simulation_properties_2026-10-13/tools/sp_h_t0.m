function sp_h_t0(out, varargin)
% sp_h_t0 -- ROW SP.H Tier 0 (PREREG_SP_H0.md; no model change): a rule-of-thumb share theta on the CURRENT growth of disposable labour +
% transfer income, the ECB-BASE eq. 7 form, estimated PAC-consistently (the h grid). H0 record legs; H1 theta with (1-theta) scaling, wage-bill and
% transfer legs retired; H2 additive theta; H3 = H1 with the output-gap leg as its change. OLS and 2SLS. Token 'SP_H T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EV = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence'); HS = load(fullfile(EV, 'sp_g', 'sp_d_pacnls_H.mat'));
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf)); EC = HS.EC; L1 = HS.L1; nE = numel(EC); nL = numel(L1);
i0 = find(abs(EC - pv('au_ecm_pac_consumption')) < 1e-9, 1); j0 = find(abs(L1 - pv('au_hh_cor_pac_L1')) < 1e-9, 1);
dh = max(abs(P0(ix) - HS.H(:, i0, j0))); assert(dh < 1e-9, 'sp_h_t0: the h grid does not belong to the live record');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
wl = pv('au_w_sav_l'); wt = pv('au_w_sav_t'); sl = wl/(wl+wt); st = wt/(wl+wt);
WT = g('AU_WT_H_REAL_GAP'); TR = g('AU_TR_H_REAL_GAP'); x = sl*[nan; diff(WT)] + st*[nan; diff(TR)];
p('SP_H T0 | record EC %.4f | h grid check %.1e | weights labour %.3f transfers %.3f | %s\n', pv('au_ecm_pac_consumption'), dh, sl, st, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; lag = L(dlc, 1); gap = L(g('AU_HH_TARGET'), 1) - L(lc, 1);
yg = g('AU_Y_GAP'); dwt1 = L(WT,1) - L(WT,2); dtr1 = L(TR,1) - L(TR,2); dd = g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1); de = g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1);
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
D = cell2mat(arrayfun(@(k) double((1:n)' == k), find(cov)', 'UniformOutput', false));
docv = L(g('AU_HH_OCOR_L'),1) - L(g('AU_HH_OCOR_L'),2); isgn = strcmp(HS.hn, 'pac_consumption_component1_pac_growth_neutrality_correction');
tw = arrayfun(pv, {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau'}); peN = {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'}; Eg = nan(n, nE, nL);
for i = 1:nE, for j = 1:nL
    M_.params = P0; M_.params(ix) = HS.H(:, i, j); d = equation.evaluate(init, peN); hv = HS.H(:, i, j);
    Eg(:, i, j) = d.pe_ocor.data + hv(isgn)*docv + tw(1)*d.pe_i_gap.data + tw(2)*d.pe_pi_gap.data + tw(3)*d.pe_yh.data + tw(4)*d.pe_c_tau.data;
end, end
M_.params = P0;
if nargin > 1 && strcmp(varargin{1}, 'wt')   % R234: short-run NET wage income only -- the model's after-tax labour income gap, current growth
    x = [nan; diff(WT)];
    p('x = current growth of the AFTER-TAX labour income gap AU_WT_H_REAL_GAP (net wages only)\n');
elseif nargin > 1 && strcmp(varargin{1}, 'netwage')   % R234: MEASURED net wages (ABS 5206: COE - income tax) / consumption price, current growth
    T5 = readtable('/Users/davidstephan/Documents/AUSPAC/data/au_household_tax_rate_q.csv', 'TextType', 'string');
    [okq, loc] = ismember(string(q), T5.quarter); nw = nan(n,1); nw(okq) = T5.coe(loc(okq)) - T5.tax(loc(okq));
    x = [nan; diff(log(nw) - g('AU_P_C_L')/100)]; x = x - mean(x(isfinite(x) & ~cov));
    p('x = MEASURED net wage growth (ABS 5206 COE - income tax, / consumption price), demeaned\n');
elseif nargin > 1 && strcmp(varargin{1}, 'abs')   % SP.H robustness: MEASURED real household gross disposable income growth (ABS 5206, deflated by the consumption price)
    T5 = readtable('/Users/davidstephan/Documents/AUSPAC/data/au_household_tax_rate_q.csv', 'TextType', 'string');
    [okq, loc] = ismember(string(q), T5.quarter); gdi = nan(n,1); gdi(okq) = T5.gdi(loc(okq));
    rgdi = log(gdi) - g('AU_P_C_L')/100; x = [nan; diff(rgdi)]; x = x - mean(x(isfinite(x) & ~cov));   % demeaned (a gap growth, as the host's other legs)
    p('x = MEASURED real GDI growth (ABS 5206 / consumption price), demeaned\n');
end
p('x (current disposable labour + transfer income growth, gap): sd %.5f; corr with dlnC (ex-COVID) %.3f\n', std(x(isfinite(x) & ~cov)), corr(x(isfinite(x)&isfinite(dlc)&~cov), dlc(isfinite(x)&isfinite(dlc)&~cov)));
S = {'H0 record legs', 'none', [yg dwt1 dd de dtr1], {'Y_GAP','dWT(-1)','dDSR','dDEP','dTR(-1)'};
     'H1 theta scaled, wb/tr retired', 'scaled', [yg dd de], {'Y_GAP','dDSR','dDEP'};
     'H2 theta additive, wb/tr retired', 'additive', [yg dd de], {'Y_GAP','dDSR','dDEP'};
     'H3 = H1 with dY_GAP', 'scaled', [[nan; diff(yg)] dd de], {'dY_GAP','dDSR','dDEP'};
     'H4 dY_GAP leg alone (FR-BDF), wb/tr kept, no theta', 'none', [[nan; diff(yg)] dwt1 dd de dtr1], {'dY_GAP','dWT(-1)','dDSR','dDEP','dTR(-1)'}};
Z = [L(x,1) L(x,2)];   % instruments for x
for s = 1:size(S,1)
    Xl = S{s,3}; mode = S{s,2}; Sg = inf(nE, nL);
    for i = 1:nE, for j = 1:nL
        P = Eg(:, i, j) + EC(i)*gap + L1(j)*lag; y = dlc - P;
        switch mode, case 'none', W = [Xl D]; case 'scaled', W = [x - P, Xl, D]; case 'additive', W = [x, Xl, D]; end
        o = all(isfinite([y W]), 2); b = W(o,:)\y(o); e = y(o) - W(o,:)*b; Sg(i, j) = e'*e;
    end, end
    Tn = sum(all(isfinite([dlc Xl x L(x,2)]), 2)); [smin, kk] = min(Sg(:)); [im, jm] = ind2sub(size(Sg), kk); lr = Tn*log(Sg/smin); ci = EC(min(lr, [], 2) <= 3.84);
    k = size(Xl,2) + size(D,2) + 2 + ~strcmp(mode, 'none'); bic = Tn*log(smin/Tn) + k*log(Tn);
    P = Eg(:, im, jm) + EC(im)*gap + L1(jm)*lag; y = dlc - P;
    switch mode, case 'none', W = [Xl D]; xr = []; case 'scaled', xr = x - P; W = [xr Xl D]; case 'additive', xr = x; W = [xr Xl D]; end
    o = all(isfinite([y W Z]), 2); [b, se] = ols(y(o), W(o,:));
    p('\n=== %s: EC %.3f (%.3f..%.3f) L1 %.2f | SSR %.6e | BIC %.2f\n', S{s,1}, EC(im), min(ci), max(ci), L1(jm), smin, bic);
    off = 0; if ~isempty(xr), off = 1; p('   theta OLS  %+.4f (se %.4f; t vs 0 %+.2f, vs 0.361 %+.2f)\n', b(1), se(1), b(1)/se(1), (b(1)-0.361)/se(1)); end
    for jj = 1:size(Xl,2), p('   %-10s %+.4f (t %+.2f)\n', S{s,4}{jj}, b(off+jj), b(off+jj)/se(off+jj)); end
    if ~isempty(xr)   % 2SLS: instrument the endogenous regressor with x(-1), x(-2) (for 'scaled', instrument x and keep -P exogenous)
        if strcmp(mode, 'scaled'), endo = x; exo = -P; else, endo = x; exo = zeros(n,1); end   % additive: exo is a zero column (kept out of Wx below)
        if strcmp(mode, 'scaled'), Wx = [Xl D exo]; else, Wx = [Xl D]; end; o2 = all(isfinite([y endo Wx Z]), 2);
        Fz = [Z(o2,:) Wx(o2,:)]; bf = Fz\endo(o2); ef = endo(o2) - Fz*bf; er = endo(o2) - Wx(o2,:)*(Wx(o2,:)\endo(o2));
        F1 = ((er'*er - ef'*ef)/2)/(ef'*ef/(sum(o2)-size(Fz,2)));
        xh = Fz*bf; if strcmp(mode, 'scaled'), r1 = xh + exo(o2); else, r1 = xh; end
        W2 = [r1 Xl(o2,:) D(o2,:)]; b2 = W2\y(o2); e2 = y(o2) - [ (strcmp(mode,'scaled')*(endo(o2)+exo(o2)) + ~strcmp(mode,'scaled')*endo(o2)) Xl(o2,:) D(o2,:)]*b2;
        se2 = sqrt(diag((e2'*e2/(sum(o2)-size(W2,2)))*inv(W2'*W2)));
        p('   theta 2SLS %+.4f (se %.4f; t vs 0 %+.2f, vs 0.361 %+.2f) | first-stage F %.2f\n', b2(1), se2(1), b2(1)/se2(1), (b2(1)-0.361)/se2(1), F1);
    end
end
% H4 2SLS: dY_GAP instrumented by dY_GAP(-1), dY_GAP(-2), at H4's optimum grid point
dyg = [nan; diff(yg)]; Xk = [dwt1 dd de dtr1]; Sg = inf(nE, nL);
for i = 1:nE, for j = 1:nL
    P = Eg(:, i, j) + EC(i)*gap + L1(j)*lag; y = dlc - P; W = [dyg Xk D]; o = all(isfinite([y W]), 2); b = W(o,:)\y(o); e = y(o) - W(o,:)*b; Sg(i, j) = e'*e;
end, end
[~, kk] = min(Sg(:)); [im, jm] = ind2sub(size(Sg), kk); P = Eg(:, im, jm) + EC(im)*gap + L1(jm)*lag; y = dlc - P;
Zi = [L(dyg,1) L(dyg,2)]; Wx = [Xk D]; o2 = all(isfinite([y dyg Wx Zi]), 2);
Fz = [Zi(o2,:) Wx(o2,:)]; bf = Fz\dyg(o2); ef = dyg(o2) - Fz*bf; er = dyg(o2) - Wx(o2,:)*(Wx(o2,:)\dyg(o2)); F1 = ((er'*er - ef'*ef)/2)/(ef'*ef/(sum(o2)-size(Fz,2)));
W2 = [Fz*bf Wx(o2,:)]; b2 = W2\y(o2); e2 = y(o2) - [dyg(o2) Wx(o2,:)]*b2; se2 = sqrt(diag((e2'*e2/(sum(o2)-size(W2,2)))*inv(W2'*W2)));
p('\nH4 2SLS: dY_GAP %+.4f (se %.4f; t vs 0 %+.2f, vs FR-BDF 0.26 %+.2f) | first-stage F %.2f | EC %.3f L1 %.2f\n', b2(1), se2(1), b2(1)/se2(1), (b2(1)-0.26)/se2(1), F1, EC(im), L1(jm));
% R234 plan B, CONDITIONAL on the live (EC, L1) = (0.12, 0.01): the dY_GAP leg's coefficient (the build would run at the record's speed)
P = Eg(:, i0, j0) + EC(i0)*gap + L1(j0)*lag; y = dlc - P;
for v = {'dY_GAP replaces the Y_GAP level', [dyg dwt1 dd de dtr1]; 'dY_GAP beside the Y_GAP level', [dyg yg dwt1 dd de dtr1]; 'record legs', [yg dwt1 dd de dtr1]}'
    W = [v{2} D]; o = all(isfinite([y W]), 2); [b, se] = ols(y(o), W(o,:)); e = y(o) - W(o,:)*b; bic = sum(o)*log(e'*e/sum(o)) + size(W,2)*log(sum(o));
    p('CONDITIONAL (EC %.2f, L1 %.2f) %-32s | BIC %.2f | %s\n', EC(i0), L1(j0), v{1}, bic, sprintf('%+.4f(t%+.2f) ', [b(1:size(v{2},2))'; (b(1:size(v{2},2))./se(1:size(v{2},2)))']));
end
p('\nSP_H T0: DONE\n'); fclose(fid_out); type(out);
end

function [b, se] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*inv(X'*X)));
end
