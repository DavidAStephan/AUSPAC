function sp_i_t0(out)
% sp_i_t0 -- ROW SP.I Tier 0 (PREREG_SP_I0.md; no model change): interest-rate transmission. (a) FR-BDF's short-run change-of-real-lending-rate
% leg in the live host (live speed and profile); (b) the long-run term on the policy vs lending rate (DOLS). Token 'SP_I T0: DONE'.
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
dh = max(abs(P0(ix) - HS.H(:, i0, j0))); assert(dh < 1e-9, 'sp_i_t0: the h grid does not belong to the live record');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
nlh = g('AU_I_LH') - pv('au_lh_anchor') - g('AU_PITAR_EFF'); rlh = nlh - g('AU_PI_GAP');
p('SP_I T0 | record EC %.4f | h grid check %.1e | real lending gap sd %.4f, nominal sd %.4f (%%/q) | %s\n', pv('au_ecm_pac_consumption'), dh, std(rlh(isfinite(rlh))), std(nlh(isfinite(nlh))), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; lag = L(dlc, 1); gap = L(g('AU_HH_TARGET'), 1) - L(lc, 1);
WT = g('AU_WT_H_REAL_GAP'); TR = g('AU_TR_H_REAL_GAP');
X5 = [g('AU_Y_GAP'), L(WT,1) - L(WT,2), g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1), g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1), L(TR,1) - L(TR,2)];
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
D = cell2mat(arrayfun(@(k) double((1:n)' == k), find(cov)', 'UniformOutput', false));
docv = L(g('AU_HH_OCOR_L'),1) - L(g('AU_HH_OCOR_L'),2); isgn = strcmp(HS.hn, 'pac_consumption_component1_pac_growth_neutrality_correction');
tw = arrayfun(pv, {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau'}); peN = {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'}; Eg = nan(n, nE, nL);
for i = 1:nE, for j = 1:nL
    M_.params = P0; M_.params(ix) = HS.H(:, i, j); d = equation.evaluate(init, peN); hv = HS.H(:, i, j);
    Eg(:, i, j) = d.pe_ocor.data + hv(isgn)*docv + tw(1)*d.pe_i_gap.data + tw(2)*d.pe_pi_gap.data + tw(3)*d.pe_yh.data + tw(4)*d.pe_c_tau.data;
end, end
M_.params = P0;
drl = [nan; diff(rlh)]; dnl = [nan; diff(nlh)];
V = {'record legs', zeros(n,0), {};
     '+ d(real lending gap)', drl, {'d rlh'};
     '+ d(real lending gap)(-1)', L(drl,1), {'d rlh(-1)'};
     '+ d(real lending gap) and its lag', [drl L(drl,1)], {'d rlh', 'd rlh(-1)'};
     '+ d(nominal lending gap)', dnl, {'d nlh'}};
p('\n(a) the short-run leg (COVID dummies)\n');
for v = 1:size(V,1)
    Xe = [V{v,2} X5]; ke = size(V{v,2},2);
    % at the live speed
    P = Eg(:, i0, j0) + EC(i0)*gap + L1(j0)*lag; y = dlc - P; W = [Xe D]; o = all(isfinite([y W L(drl,2)]), 2);
    [b, se] = ols(y(o), W(o,:)); e = y(o) - W(o,:)*b; bic = sum(o)*log(e'*e/sum(o)) + size(W,2)*log(sum(o));
    p('   %-34s LIVE speed: BIC %.2f', V{v,1}, bic); for jj = 1:ke, p(' | %s %+.4f (t %+.2f)', V{v,3}{jj}, b(jj), b(jj)/se(jj)); end
    % the profile
    S = inf(nE, nL);
    for i = 1:nE, for j = 1:nL
        P = Eg(:, i, j) + EC(i)*gap + L1(j)*lag; y = dlc - P; W = [Xe D]; o = all(isfinite([y W L(drl,2)]), 2); bb = W(o,:)\y(o); ee = y(o) - W(o,:)*bb; S(i, j) = ee'*ee;
    end, end
    [smin, kk] = min(S(:)); [im, jm] = ind2sub(size(S), kk); P = Eg(:, im, jm) + EC(im)*gap + L1(jm)*lag; y = dlc - P; W = [Xe D]; o = all(isfinite([y W L(drl,2)]), 2);
    [b, se] = ols(y(o), W(o,:)); bic2 = sum(o)*log(smin/sum(o)) + (size(W,2)+2)*log(sum(o));
    p('\n   %-34s PROFILE (EC %.2f L1 %.2f): BIC %.2f', '', EC(im), L1(jm), bic2); for jj = 1:ke, p(' | %s %+.4f (t %+.2f)', V{v,3}{jj}, b(jj), b(jj)/se(jj)); end
    p('\n');
end
% (b) long run
yl = lc - g('AU_HH_OCOR_L'); aI = pv('au_c_tw_i_live');
LRS = {'(i) policy i_gap, pi_gap (record)', [g('AU_I_GAP') g('AU_PI_GAP')], {'I_GAP','PI_GAP'}, [aI -aI];
       '(ii) real lending gap', rlh, {'rlh'}, aI;
       '(iii) nominal lending gap', nlh, {'nlh'}, aI};
p('\n(b) long run, DOLS ln C - OCOR_L (+/-2, NW4, ex-2020/21); the record''s anchor %.4f per point (R155)\n', aI);
for s = 1:size(LRS,1)
    Z = LRS{s,2}; K = size(Z,2); dZ = [nan(1,K); diff(Z)]; LL = [];
    for sh = -2:2, if sh >= 0, LL = [LL L(dZ, sh)]; else, LL = [LL [dZ(1-sh:end,:); nan(-sh,K)]]; end, end %#ok<AGROW>
    Wm = [Z ones(n,1) LL]; o = all(isfinite([yl Wm]), 2) & ~cov; [b, se, e] = ols(yl(o), Wm(o,:), 4);
    p('   %-34s T %d, residual AR(1) %.3f', LRS{s,1}, sum(o), e(1:end-1)\e(2:end));
    for jj = 1:K, p(' | %s %+.4f (t vs 0 %+.2f, vs anchor %+.4f t %+.2f)', LRS{s,3}{jj}, b(jj), b(jj)/se(jj), LRS{s,4}(jj), (b(jj)-LRS{s,4}(jj))/se(jj)); end
    p('\n');
end
p('\nSP_I T0: DONE\n'); fclose(fid_out); type(out);
end

function [b, se, e] = ols(y, X, nw)
if nargin < 3, nw = 0; end
T = numel(y); k = size(X,2); XX = inv(X'*X); b = XX*(X'*y); e = y - X*b;
if nw == 0, V = (e'*e/(T-k))*XX; else
    S = (X.*e)'*(X.*e); for l = 1:nw, w = 1 - l/(nw+1); G = (X(l+1:end,:).*e(l+1:end))'*(X(1:end-l,:).*e(1:end-l)); S = S + w*(G + G'); end
    V = XX*S*XX*T/(T-k); end
se = sqrt(diag(V));
end
