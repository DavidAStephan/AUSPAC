function sp_e_t0(out)
% sp_e_t0 -- ROW SP.E stage T0 (R225, PREREG_SP_E.md; no model change): the consumption host estimated PAC-consistently (the SP.D2 h grid) on
% the live target (REC) and the AGGREGATE target (REC less the four income-composition legs), with a predetermined output-gap leg, and a
% general-to-specific search over the short-run legs (rule fixed in the prereg). COVID dummies 2020Q1-2021Q4. Token 'SP_E T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EVD = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_e'); HS = load(fullfile(EVD, 'sp_d_pacnls_H.mat'));
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf));
EC = HS.EC; L1 = HS.L1; nE = numel(EC); nL = numel(L1); ec0 = pv('au_ecm_pac_consumption'); i0 = find(abs(EC - ec0) < 1e-9, 1); l10 = pv('au_hh_cor_pac_L1'); j0 = find(abs(L1 - l10) < 1e-9, 1);
dh = max(abs(P0(ix) - HS.H(:, i0, j0)));
p('SP_E T0 | record EC %.4f L1 %.4f | h grid vs the live joint at the record point %.2e | %s\n', ec0, l10, dh, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
assert(dh < 1e-9, 'sp_e_t0: the h grid does not belong to the live record');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; lag = L(dlc, 1);
yh1 = L(g('AU_YH_INC_AGG'), 1);
comp = pv('beta_cl')*(L(g('AU_WT_H_REAL_GAP'),1) - yh1) + pv('beta_ct')*(L(g('AU_TR_H_REAL_GAP'),1) - L(g('AU_TR_H_FISC'),1) - yh1) ...
     + pv('beta_cp')*(L(g('AU_PROP_H_REAL_GAP'),1) - yh1) + pv('au_c_w')*(L(g('AU_WEALTH_GAP'),1) - yh1);
okc = isfinite(comp); p('composition legs in the target: mean %+.5f, sd %.5f, range %+.4f..%+.4f (log points)\n', mean(comp(okc)), std(comp(okc)), min(comp), max(comp));
TG.REC = g('AU_HH_TARGET'); TG.AGG = g('AU_HH_TARGET') - (comp - mean(comp(okc)));
yg = g('AU_Y_GAP');
LEG = struct('name', {'gap leg', 'dWB(-1) (alpha_c_wb)', 'dDSR (au_c_dsr)', 'dDEP (au_c_dep)', 'dTR(-1) (au_c_trwb)'}, ...
             'x', {[], L(g('AU_WB_L'),1) - L(g('AU_WB_L'),2), g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1), g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1), ...
                   L(g('AU_TR_H_REAL_GAP'),1) - L(g('AU_TR_H_REAL_GAP'),2)});
GF = struct('name', {'Y_GAP(-1)', 'dY_GAP(-1)'}, 'x', {L(yg,1), L(yg,1) - L(yg,2)});
docv = L(g('AU_HH_OCOR_L'),1) - L(g('AU_HH_OCOR_L'),2);
tw = arrayfun(pv, {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau'}); isgn = strcmp(HS.hn, 'pac_consumption_component1_pac_growth_neutrality_correction');
peN = {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'}; Eg = nan(n, nE, nL);
for i = 1:nE, for j = 1:nL
    M_.params = P0; M_.params(ix) = HS.H(:, i, j); d = equation.evaluate(init, peN); hv = HS.H(:, i, j);
    Eg(:, i, j) = d.pe_ocor.data + hv(isgn)*docv + tw(1)*d.pe_i_gap.data + tw(2)*d.pe_pi_gap.data + tw(3)*d.pe_yh.data + tw(4)*d.pe_c_tau.data;
end, end
M_.params = P0;
tt = (1:n)'; cvq = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'};
D = cell2mat(cellfun(@(s) double(tt == find(strcmp(q, s))), cvq, 'UniformOutput', false));
step = L(double(tt >= find(strcmp(q, '2008Q4'))), 1);
for tn = {'REC', 'AGG'}
    gap = L(TG.(tn{1}), 1) - L(lc, 1);
    p('\n######## TARGET %s\n', tn{1});
    % the gap-leg form: full set, BIC
    bic = nan(1, 2);
    for f = 1:2
        X = [GF(f).x, LEG(2).x, LEG(3).x, LEG(4).x, LEG(5).x]; r = prof(dlc, gap, lag, Eg, X, D, EC, L1);
        bic(f) = r.T*log(r.smin/r.T) + (size(X,2) + size(D,2) + 2)*log(r.T);
        p('  full set with %-11s: EC %.3f (%.3f..%.3f) L1 %.3f | BIC %.2f | legs %s\n', GF(f).name, r.ec, r.ci(1), r.ci(2), r.l1, bic(f), sprintf('%+.4f(t%+.2f) ', [r.b(1:5)'; r.t(1:5)']));
    end
    [~, fb] = min(bic); p('  carried gap-leg form: %s\n', GF(fb).name);
    keep = 1:5; names = [{GF(fb).name}, {LEG(2:5).name}]; xs = [{GF(fb).x}, {LEG(2:5).x}]; l1fix = [];
    while true
        X = cell2mat(xs(keep)); r = prof(dlc, gap, lag, Eg, X, D, EC, L1, l1fix);
        p('  step: legs {%s} | EC %.3f (LR %.3f..%.3f) L1 %.3f (LR set %s) | %s\n', strjoin(names(keep), ', '), r.ec, r.ci(1), r.ci(2), r.l1, sprintf('%.2f ', r.l1set), ...
          strjoin(arrayfun(@(m) sprintf('%s %+.4f (t %+.2f)', names{keep(m)}, r.b(m), r.t(m)), 1:numel(keep), 'UniformOutput', false), '; '));
        if isempty(l1fix) && any(r.l1set == 0), l1fix = 0; p('    L1 LR set contains 0 -> L1 fixed at 0\n'); continue; end
        [mt, k] = min(abs(r.t(1:numel(keep))));
        if isempty(keep) || mt >= 1.96, break; end
        p('    drop %s (|t| %.2f)\n', names{keep(k)}, mt); keep(k) = [];
        if isempty(keep), X = zeros(n, 0); r = prof(dlc, gap, lag, Eg, X, D, EC, L1, l1fix); break; end
    end
    adopt = r.ci(1) > EC(1) && (isempty(keep) || all(abs(r.t(1:numel(keep))) >= 1.96));
    p('  FINAL %s: EC %.3f (LR %.3f..%.3f), L1 %.3f, legs {%s} %s | theta_E %.3f (t vs 1 %+.2f) | ADOPTABLE under R214: %s\n', tn{1}, r.ec, r.ci(1), r.ci(2), r.l1, strjoin(names(keep), ', '), ...
      sprintf('%+.5f ', r.b(1:numel(keep))), r.thE, r.thEt, string(adopt));
    if ~isempty(keep), X = cell2mat(xs(keep)); else, X = zeros(n,0); end
    rs = prof(dlc, gap, lag, Eg, [X EC(1)*0 + step], D, EC, L1, l1fix);   % robustness: + a step regressor (its coefficient / EC ~ the target shift)
    p('  robustness (+2008Q4 step, not used): EC %.3f (LR %.3f..%.3f) | legs %s | step coef %+.5f (t %+.2f)\n', rs.ec, rs.ci(1), rs.ci(2), sprintf('%+.4f(t%+.2f) ', [rs.b(1:numel(keep))'; rs.t(1:numel(keep))']), rs.b(numel(keep)+1), rs.t(numel(keep)+1));
end
p('\nSP_E T0: DONE\n'); fclose(fid_out); type(out);
end

function r = prof(dlc, gap, lag, Eg, X, D, EC, L1, l1fix)
if nargin < 9, l1fix = []; end
jj = 1:numel(L1); if ~isempty(l1fix), jj = find(abs(L1 - l1fix) < 1e-12); end
ok0 = all(isfinite([dlc gap lag X]), 2); S = inf(numel(EC), numel(L1));
for i = 1:numel(EC), for j = jj
    y = dlc - Eg(:, i, j) - EC(i)*gap - L1(j)*lag; W = [X D]; ok = ok0 & isfinite(Eg(:, i, j));
    b = W(ok,:)\y(ok); e = y(ok) - W(ok,:)*b; S(i, j) = e'*e;
end, end
T = sum(ok0); [smin, k] = min(S(:)); [im, jm] = ind2sub(size(S), k); lr = T*log(S/smin);
ci = EC(min(lr, [], 2) <= 3.84); r.ci = [min(ci) max(ci)]; r.l1set = L1(min(lr(:, jj), [], 1) <= 3.84 & ismember(1:numel(L1), jj));
r.ec = EC(im); r.l1 = L1(jm); r.T = T; r.smin = smin;
y = dlc - Eg(:, im, jm) - EC(im)*gap - L1(jm)*lag; W = [X D]; ok = ok0 & isfinite(Eg(:, im, jm));
b = W(ok,:)\y(ok); e = y(ok) - W(ok,:)*b; V = (e'*e/(sum(ok)-size(W,2)))*inv(W(ok,:)'*W(ok,:)); se = sqrt(diag(V)); r.b = b; r.t = b./se;
W2 = [X Eg(:, im, jm) D]; y2 = dlc - EC(im)*gap - L1(jm)*lag; b2 = W2(ok,:)\y2(ok); e2 = y2(ok) - W2(ok,:)*b2; se2 = sqrt(diag((e2'*e2/(sum(ok)-size(W2,2)))*inv(W2(ok,:)'*W2(ok,:))));
r.thE = b2(size(X,2)+1); r.thEt = (r.thE - 1)/se2(size(X,2)+1);
end
