function sp_g_t0(out)
% sp_g_t0 -- ROW SP.G Tier 0 (R232, PREREG_SP_G0.md; no model change): wealth as a LEVEL term in the consumption target.
% (a) R0 accounting of the wealth term's two pieces per arm; (b) long-run DOLS; (c) the PAC-consistent host with the relative vs level form.
% Token 'SP_G T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EV = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence'); HS = load(fullfile(EV, 'sp_g', 'sp_d_pacnls_H.mat'));   % re-minted on the SP.F record
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); aw = pv('au_c_w'); T = 200;
p('SP_G T0 | au_c_w %.4f | %s\n', aw, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
% ---- (a) accounting
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T); rl = r - 1;
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt'));
p('\n(a) R0 accounting, peaks over Q1-Q40 (x100): wealth piece au_c_w*W(-1) | income piece -au_c_w*yh_agg(-1) | target | income piece / target at the target''s peak\n');
for a = {'eps_i', 'eps_g', 'eps_s', 'eps_tot_perm', 'eps_tax', 'eps_c'}
    X = innov0.data;
    if strcmp(a{1}, 'eps_tax'), ie = find(strcmp(exon, 'res_c_taupayg'), 1); X(1, ie) = X(1, ie) + 0.01;
    else
        sz = str2double(regexp(ctab, ['^ARM ' a{1} '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
        ex = strtrim(strsplit(char(regexp(ctab, ['^ARM ' a{1} '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), ','));
        for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) + sz; end
    end
    s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon)); d = @(nm, rr) s1.(nm)(rr).data - s0.(nm)(rr).data;
    wp = 100*aw*d('AU_WEALTH_GAP', rl); ip = -100*aw*d('AU_YH_INC_AGG', rl); tg = 100*d('AU_HH_TARGET', r); w = 1:40;
    [~, kw] = max(abs(wp(w))); [~, ki] = max(abs(ip(w))); [~, kt] = max(abs(tg(w)));
    p('   %-13s wealth %+.4f @Q%-3d | income %+.4f @Q%-3d | target %+.4f @Q%-3d | share %+.2f\n', a{1}, wp(kw), kw, ip(ki), ki, tg(kt), kt, ip(kt)/tg(kt));
end
% ---- histories
evalc('[init, ~, ~, last] = auspac_baseline(40);');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lc = log(g('AU_HH_COR')); W = g('AU_WEALTH_GAP'); YA = g('AU_YH_INC_AGG'); cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
% ---- (b) long run
yl = lc - g('AU_HH_OCOR_L');
LRS = {'(i) relative W-yh_agg', [g('AU_I_GAP') g('AU_PI_GAP') L(W - YA, 1)], {'I_GAP','PI_GAP','W - yh_agg'};
       '(ii) W level', [g('AU_I_GAP') g('AU_PI_GAP') L(W, 1)], {'I_GAP','PI_GAP','W'};
       '(iii) W and yh_agg free', [g('AU_I_GAP') g('AU_PI_GAP') L(W, 1) L(YA, 1)], {'I_GAP','PI_GAP','W','yh_agg'}};
p('\n(b) long run, DOLS of ln C - OCOR_L (+/-2, NW4, ex-2020/21); anchor au_c_w %.4f (the relative form implies yh_agg = -%.4f)\n', aw, aw);
for s = 1:size(LRS,1)
    Z = LRS{s,2}; K = size(Z,2); dZ = [nan(1,K); diff(Z)]; LL = [];
    for sh = -2:2, if sh >= 0, LL = [LL L(dZ, sh)]; else, LL = [LL [dZ(1-sh:end,:); nan(-sh,K)]]; end, end %#ok<AGROW>
    Wm = [Z ones(n,1) LL]; o = all(isfinite([yl Wm]), 2) & ~cov; [b, se, e] = ols(yl(o), Wm(o,:), 4);
    p('   %-24s T %d, s %.5f, residual AR(1) %.3f |', LRS{s,1}, sum(o), std(e), e(1:end-1)\e(2:end));
    for j = 3:K, p(' %s %+.4f (t %+.2f; vs %+.4f t %+.2f)', LRS{s,3}{j}, b(j), b(j)/se(j), aw*(1-2*strcmp(LRS{s,3}{j}, 'yh_agg')), (b(j) - aw*(1-2*strcmp(LRS{s,3}{j}, 'yh_agg')))/se(j)); end
    p('\n');
end
% ---- (c) the PAC-consistent host
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf)); EC = HS.EC; L1 = HS.L1; nE = numel(EC); nL = numel(L1);
i0 = find(abs(EC - pv('au_ecm_pac_consumption')) < 1e-9, 1); j0 = find(abs(L1 - pv('au_hh_cor_pac_L1')) < 1e-9, 1);
assert(max(abs(P0(ix) - HS.H(:, i0, j0))) < 1e-9, 'sp_g_t0: the h grid does not belong to the live record');
docv = L(g('AU_HH_OCOR_L'),1) - L(g('AU_HH_OCOR_L'),2); isgn = strcmp(HS.hn, 'pac_consumption_component1_pac_growth_neutrality_correction');
tw = arrayfun(pv, {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau'}); peN = {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'}; Eg = nan(n, nE, nL);
for i = 1:nE, for j = 1:nL
    M_.params = P0; M_.params(ix) = HS.H(:, i, j); d = equation.evaluate(init, peN); hv = HS.H(:, i, j);
    Eg(:, i, j) = d.pe_ocor.data + hv(isgn)*docv + tw(1)*d.pe_i_gap.data + tw(2)*d.pe_pi_gap.data + tw(3)*d.pe_yh.data + tw(4)*d.pe_c_tau.data;
end, end
M_.params = P0;
dlc = [nan; diff(lc)]; lag = L(dlc, 1);
X5 = [g('AU_Y_GAP'), L(g('AU_WT_H_REAL_GAP'),1) - L(g('AU_WT_H_REAL_GAP'),2), g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1), g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1), ...
      L(g('AU_TR_H_REAL_GAP'),1) - L(g('AU_TR_H_REAL_GAP'),2)];
D = double(repmat(cov, 1, 1)); D = cell2mat(arrayfun(@(k) double((1:n)' == k), find(cov)', 'UniformOutput', false));
tg0 = g('AU_HH_TARGET') - aw*(L(W,1) - L(YA,1));   % the target WITHOUT its wealth term
V = {'record: relative term at 0.1193', aw*(L(W,1) - L(YA,1)), [];
     'level term at 0.1193', aw*L(W,1), [];
     'level term, au_c_w FREE', zeros(n,1), L(W,1);
     'no wealth term', zeros(n,1), []};
p('\n(c) the PAC-consistent host (COVID dummies, the live legs)\n');
for v = 1:size(V,1)
    tgt = tg0 + V{v,2}; zf = V{v,3}; S = inf(nE, nL);
    for i = 1:nE, for j = 1:nL
        y = dlc - Eg(:, i, j) - EC(i)*(L(tgt,1) - L(lc,1)) - L1(j)*lag; Wm = [X5 D]; if ~isempty(zf), Wm = [X5 EC(i)*L(zf,1) D]; end
        o = all(isfinite([y Wm]), 2); b = Wm(o,:)\y(o); e = y(o) - Wm(o,:)*b; S(i, j) = e'*e;
    end, end
    Tn = sum(all(isfinite([dlc X5 L(W,2) L(YA,2)]), 2)); [smin, kk] = min(S(:)); [im, jm] = ind2sub(size(S), kk); lr = Tn*log(S/smin); ci = EC(min(lr, [], 2) <= 3.84);
    bic = Tn*log(smin/Tn) + (5 + size(D,2) + 2 + ~isempty(zf))*log(Tn);
    p('   %-34s EC %.3f (%.3f..%.3f) L1 %.2f | SSR %.6e | BIC %.2f', V{v,1}, EC(im), min(ci), max(ci), L1(jm), smin, bic);
    if ~isempty(zf)
        y = dlc - Eg(:, im, jm) - EC(im)*(L(tgt,1) - L(lc,1)) - L1(jm)*lag; Wm = [X5 EC(im)*L(zf,1) D]; o = all(isfinite([y Wm]), 2); [b, se] = ols(y(o), Wm(o,:));
        p(' | au_c_w %+.4f (se %.4f; t vs 0 %+.2f, vs 0.1193 %+.2f)', b(6), se(6), b(6)/se(6), (b(6) - aw)/se(6));
    end
    p('\n');
end
p('\nSP_G T0: DONE\n'); fclose(fid_out); type(out);
end

function [b, se, e] = ols(y, X, nw)
if nargin < 3, nw = 0; end
T = numel(y); k = size(X,2); XX = inv(X'*X); b = XX*(X'*y); e = y - X*b;
if nw == 0, V = (e'*e/(T-k))*XX; else
    S = (X.*e)'*(X.*e); for l = 1:nw, w = 1 - l/(nw+1); G = (X(l+1:end,:).*e(l+1:end))'*(X(1:end-l,:).*e(1:end-l)); S = S + w*(G + G'); end
    V = XX*S*XX*T/(T-k); end
se = sqrt(diag(V));
end
