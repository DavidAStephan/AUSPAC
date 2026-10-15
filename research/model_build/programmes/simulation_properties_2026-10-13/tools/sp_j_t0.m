function sp_j_t0(out)
% sp_j_t0 -- ROW SP.J Tier 0 (PREREG_SP_J0.md; no model change): the consumption target's HISTORY with the terms-of-trade gains (TG) and the
% import-cost term (TGM) the joint model's AU_HH_OCOR_L equation carries (consumption_joint.mod), against the record's history (the block's dyn_ols
% fit const + log YPOT(-1), without them). Token 'SP_J T0: DONE'.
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
dh = max(abs(P0(ix) - HS.H(:, i0, j0))); assert(dh < 1e-9, 'sp_j_t0: the h grid does not belong to the live record');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data; has = @(nm) ismember(nm, init.name);
yp = g('AU_HH_YPOT');
tgarg = 1 + pv('au_tg_res')*(g('AU_VN_M')./exp((g('AU_P_C_L') + g('AU_P_STAR_L') + g('AU_PADJ_C'))/100) - pv('au_tg_rp0')*g('AU_Q_M'))./yp;
TG = pv('au_c_tg')*log(L(tgarg, 1));
if pv('au_tgm_on') == 0, TGM = zeros(n,1); else
    assert(has('X_AU_RPREF'), 'sp_j_t0: X_AU_RPREF history absent');
    tmarg = 1 + pv('au_tgm_res')*g('AU_M').*(exp((g('AU_P_M_L') - g('AU_P_C_L'))/100) - exp(g('X_AU_RPREF')))./yp;
    TGM = pv('au_tgm_on')*pv('au_c_tg')*log(L(tmarg, 1)); end
add = TG - TGM; ok = isfinite(add); adj = add - mean(add(ok)); adj(~ok) = 0;
res0 = g('AU_HH_OCOR_L') - (pv('au_consumption_tar_const') + pv('au_hh_ypot')*log(L(yp,1)) + TG - TGM);
resJ = res0 + adj;   % the residual once the history carries the gains (re-centred)
o = isfinite(res0) & isfinite(TG);
p('SP_J T0 | h grid check %.1e | TG - TGM: mean %+.5f, sd %.5f | %s\n', dh, mean(add(ok)), std(add(ok)), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('(1) the OCOR equation''s history residual: RECORD sd %.5f, corr with TG %+.3f | J sd %.5f, corr with TG %+.3f\n', std(res0(o)), corr(res0(o), TG(o)), std(resJ(o)), corr(resJ(o), TG(o)));
IJ = init; IJ.AU_HH_OCOR_L = dseries(g('AU_HH_OCOR_L') + adj, init.dates(1), 'AU_HH_OCOR_L'); IJ.AU_HH_TARGET = dseries(g('AU_HH_TARGET') + adj, init.dates(1), 'AU_HH_TARGET');
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; lag = L(dlc, 1);
WT = g('AU_WT_H_REAL_GAP'); TR = g('AU_TR_H_REAL_GAP');
X5 = [g('AU_Y_GAP'), L(WT,1) - L(WT,2), g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1), g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1), L(TR,1) - L(TR,2)];
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
D = cell2mat(arrayfun(@(k) double((1:n)' == k), find(cov)', 'UniformOutput', false));
isgn = strcmp(HS.hn, 'pac_consumption_component1_pac_growth_neutrality_correction');
tw = arrayfun(pv, {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau'}); peN = {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'};
p('\n(2) the PAC-consistent host (COVID dummies, the live legs)\n');
for c = {'RECORD history', init; 'J history (with TG - TGM)', IJ}'
    I = c{2}; oc = I.AU_HH_OCOR_L.data; docv = L(oc,1) - L(oc,2); gap = L(I.AU_HH_TARGET.data, 1) - L(lc, 1); Eg = nan(n, nE, nL);
    for i = 1:nE, for j = 1:nL
        M_.params = P0; M_.params(ix) = HS.H(:, i, j); d = equation.evaluate(I, peN); hv = HS.H(:, i, j);
        Eg(:, i, j) = d.pe_ocor.data + hv(isgn)*docv + tw(1)*d.pe_i_gap.data + tw(2)*d.pe_pi_gap.data + tw(3)*d.pe_yh.data + tw(4)*d.pe_c_tau.data;
    end, end
    M_.params = P0; S = inf(nE, nL);
    for i = 1:nE, for j = 1:nL
        y = dlc - Eg(:, i, j) - EC(i)*gap - L1(j)*lag; W = [X5 D]; o2 = all(isfinite([y W]), 2); b = W(o2,:)\y(o2); e = y(o2) - W(o2,:)*b; S(i, j) = e'*e;
    end, end
    Tn = sum(o2); [smin, kk] = min(S(:)); [im, jm] = ind2sub(size(S), kk); lr = Tn*log(S/smin); ci = EC(min(lr, [], 2) <= 3.84);
    k = 5 + size(D,2) + 2; bic = Tn*log(smin/Tn) + k*log(Tn); bicL = Tn*log(S(i0, j0)/Tn) + (k-2)*log(Tn);
    p('   %-28s PROFILE EC %.3f (%.3f..%.3f) L1 %.2f, BIC %.2f | LIVE speed (EC %.2f, L1 %.2f) BIC %.2f, LR vs profile %.2f\n', c{1}, EC(im), min(ci), max(ci), L1(jm), bic, EC(i0), L1(j0), bicL, lr(i0, j0));
end
% (3) long run
for c = {'RECORD', g('AU_HH_OCOR_L'); 'J', g('AU_HH_OCOR_L') + adj}'
    yl = lc - c{2}; Z = [g('AU_I_GAP') g('AU_PI_GAP')]; K = 2; dZ = [nan(1,K); diff(Z)]; LL = [];
    for sh = -2:2, if sh >= 0, LL = [LL L(dZ, sh)]; else, LL = [LL [dZ(1-sh:end,:); nan(-sh,K)]]; end, end %#ok<AGROW>
    Wm = [Z ones(n,1) LL]; o3 = all(isfinite([yl Wm]), 2) & ~cov; b = Wm(o3,:)\yl(o3); e = yl(o3) - Wm(o3,:)*b;
    p('(3) long run %-7s ln C - OCOR_L on the rate gaps: residual sd %.5f, AR(1) %.3f\n', c{1}, std(e), e(1:end-1)\e(2:end));
end
p('\nSP_J T0: DONE\n'); fclose(fid_out); type(out);
end
