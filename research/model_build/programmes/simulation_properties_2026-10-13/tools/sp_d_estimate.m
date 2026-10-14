function sp_d_estimate(out)
% sp_d_estimate -- ROW SP.D part 3 (PREREG_SP_D3.md; Tier 0, the live record, no model change): the LIVE consumption host estimated on the
% data-launched history, CONDITIONAL on the minted expectation terms (H1, H2), the long-run target by DOLS (H3) and the government-spending
% term in permanent income (H4). Controls C-SYN (synthetic recovery) and C-ID (host residual). Token 'SP_D ESTIMATE: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
pv = @(n) M_.params(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_D ESTIMATE (R0 history, conditional on the minted h) | %s | history %s..%s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), ...
  char(init.dates(1)), char(last));
need = {'AU_HH_COR','AU_HH_TARGET','AU_Y_GAP','AU_WB_L','AU_DSR_GAP','AU_DEP_INC_GAP','AU_TR_H_REAL_GAP','AU_HH_OCOR_L','pe_ocor','pe_i_gap', ...
        'pe_pi_gap','pe_yh','pe_c_tau','AU_PV_YH','AU_I_GAP','AU_PI_GAP','AU_TAU_PAYG_GAP','AU_WT_H_REAL_GAP','AU_YH_INC_AGG','AU_TR_H_FISC', ...
        'AU_PROP_H_REAL_GAP','AU_WEALTH_GAP','AU_G','AU_HH_YPOT'};
miss = need(~ismember(need, init.name)); if ~isempty(miss), p('MISSING from init: %s\n', strjoin(miss, ', ')); fclose(fid); error('sp_d_estimate: missing'); end
v = struct(); for k = 1:numel(need), v.(need{k}) = init.(need{k}).data; end
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)];
lc = log(v.AU_HH_COR); dlc = [nan; diff(lc)];
E = v.pe_ocor + pv('pac_consumption_component1_pac_growth_neutrality_correction')*(L(v.AU_HH_OCOR_L,1) - L(v.AU_HH_OCOR_L,2)) ...
    + pv('au_c_tw_i')*v.pe_i_gap + pv('au_c_tw_pi')*v.pe_pi_gap + pv('au_c_tw_yh')*v.pe_yh + pv('au_c_tw_tau')*v.pe_c_tau;
X = [L(v.AU_HH_TARGET,1) - L(lc,1), L(dlc,1), v.AU_Y_GAP, L(v.AU_WB_L,1) - L(v.AU_WB_L,2), v.AU_DSR_GAP - L(v.AU_DSR_GAP,1), ...
     v.AU_DEP_INC_GAP - L(v.AU_DEP_INC_GAP,1), L(v.AU_TR_H_REAL_GAP,1) - L(v.AU_TR_H_REAL_GAP,2)];
nm = {'EC speed','lag dlnC(-1)','Y_GAP (b3_c)','dWB(-1) (alpha_c_wb)','dDSR (au_c_dsr)','dDEP (au_c_dep)','dTR(-1) (au_c_trwb)'};
pn = {'au_ecm_pac_consumption','au_hh_cor_pac_L1','b3_c','alpha_c_wb','au_c_dsr','au_c_dep','au_c_trwb'};
anc = cellfun(pv, pn);
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
ok = all(isfinite([dlc E X]), 2); t1 = find(ok, 1); p('host sample %s..%s (%d q; first quarter with every term finite)\n', q{t1}, q{find(ok,1,'last')}, sum(ok));
% C-ID: the host residual at the ported values
u = dlc - E - X*anc(:);
p('\nC-ID host residual at the PORTED values: mean %+.5f, sd %.5f (dlog units)', mean(u(ok)), std(u(ok)));
if ismember('res_AU_HH_COR', init.name), r = init.res_AU_HH_COR.data; dd = max(abs(r(ok) - u(ok))); p(', vs init res_AU_HH_COR max|diff| %.2e -> %s', dd, string(dd < 1e-6)); else, p(', init carries no res_AU_HH_COR (not compared)'); end
p('\n');
% C-SYN: synthetic recovery
rng(20261014, 'twister'); ys = X*anc(:) + std(u(ok))*randn(n, 1);
b = ols(ys(ok), X(ok,:), 0); syn = all(abs(b.b - anc(:)) < 2.5*b.se);
p('C-SYN synthetic recovery (ported + N(0, sd)): %s\n', string(syn)); for j = 1:7, p('    %-24s ported %+.5f  recovered %+.5f (se %.5f)\n', nm{j}, anc(j), b.b(j), b.se(j)); end
if ~syn, p('C-SYN FAIL -- the estimates below are NOT read\n'); end
% H1 / H2
y = dlc - E;
for xc = [false true]
    D = zeros(n, 0); if xc, ix = find(cov & ok); D = zeros(n, numel(ix)); for k = 1:numel(ix), D(ix(k), k) = 1; end, end
    lab = 'FULL SAMPLE'; if xc, lab = 'EX-2020Q1-2021Q4'; end
    b = ols(y(ok), [X(ok,:) D(ok,:)], 0); rep(p, sprintf('H1 %s: dlnC - E on the host terms, no constant', lab), b, nm, anc, 7);
    p('    R89 per member: %s | R214 set (all seven pass): %s\n', strjoin(arrayfun(@(j) sprintf('%d', abs(b.b(j)/b.se(j)) >= 1.96), 1:7, 'UniformOutput', false), ''), string(all(abs(b.b(1:7)./b.se(1:7)) >= 1.96)));
    p('    residual sd %.5f vs %.5f at the ported values (same sample)\n', b.s, std(u(ok & ~(xc & cov))));
    b = ols(y(ok), [X(ok,:) ones(sum(ok),1) D(ok,:)], 0); rep(p, sprintf('H1 %s, WITH a constant (robustness)', lab), b, [nm {'constant'}], [anc 0], 8);
    b = ols(dlc(ok), [X(ok,:) E(ok) D(ok,:)], 0); rep(p, sprintf('H2 %s: the expectation sum E free (model: 1)', lab), b, [nm {'theta_E'}], [anc 1], 8);
end
% H3 / H4: DOLS of the long run
g = L(v.AU_G, 1)./L(v.AU_HH_YPOT, 1); yh1 = L(v.AU_YH_INC_AGG, 1);
Z = [v.AU_PV_YH, v.AU_I_GAP, v.AU_PI_GAP, v.AU_TAU_PAYG_GAP, L(v.AU_WT_H_REAL_GAP,1) - yh1, L(v.AU_TR_H_REAL_GAP,1) - L(v.AU_TR_H_FISC,1) - yh1, ...
     L(v.AU_PROP_H_REAL_GAP,1) - yh1, L(v.AU_WEALTH_GAP,1) - yh1];
zn = {'PV_YH','I_GAP','PI_GAP','TAU_PAYG_GAP','labour (beta_cl)','transfers (beta_ct)','property (beta_cp)','wealth (au_c_w)'};
za = [1, pv('au_c_tw_i_live'), pv('au_c_tw_pi_live'), pv('au_c_tw_tau'), pv('beta_cl'), pv('beta_ct'), pv('beta_cp'), pv('au_c_w')];
yl = lc - v.AU_HH_OCOR_L;
p('\nlive target coefficients (the anchors): %s\n', strjoin(arrayfun(@(j) sprintf('%s %+.4f', zn{j}, za(j)), 1:8, 'UniformOutput', false), ', '));
p('G/YPOT(-1): mean %.4f, sd %.4f, range %.4f..%.4f (w_nm_g %.4f)\n', mean(g,'omitnan'), std(g,'omitnan'), min(g), max(g), pv('w_nm_g'));
for h4 = [false true]
  for xc = [false true]
    ZZ = Z; zz = zn; aa = za; if h4, ZZ = [Z g]; zz = [zn {'G/YPOT(-1) (H4)'}]; aa = [za 0]; end
    K = size(ZZ, 2); dZ = [nan(1,K); diff(ZZ)]; LL = [];
    for s = -2:2, if s >= 0, LL = [LL L(dZ, s)]; else, LL = [LL [dZ(1-s:end,:); nan(-s,K)]]; end, end %#ok<AGROW>
    W = [ZZ ones(n,1) LL]; okl = all(isfinite([yl W]), 2) & (~xc | ~cov);
    lab = 'FULL SAMPLE'; if xc, lab = 'EX-2020Q1-2021Q4 (dropped)'; end
    tag = 'H3'; if h4, tag = 'H4'; end
    b = ols(yl(okl), W(okl,:), 4); rep(p, sprintf('%s %s: DOLS of lnC - OCOR_L (imposed unit elasticity), +/-2 leads/lags, NW(4); %s..%s, %d q', tag, lab, q{find(okl,1)}, q{find(okl,1,'last')}, sum(okl)), b, [zz {'constant'}], [aa 0], K+1);
    if h4, p('    H4 reading: 0 = households net government''s own output (model); +%.3f = they do not (FR-BDF/ECB-BASE form)\n', pv('w_nm_g')); end
  end
end
% H5 (added after H3/H4 showed the split long run unidentified; PREREG_SP_D3.md §H5): PARSIMONIOUS long runs, the FR-BDF aggregate form
% (no composition legs), with and without the G term; residual AR(1) printed as the cointegration indicator.
S = {{'I_GAP','PI_GAP'}, {'I_GAP','PI_GAP','G'}, {'I_GAP','PI_GAP','PV_YH'}, {'I_GAP','PI_GAP','PV_YH','G'}, {'G'}};
src = struct('I_GAP', v.AU_I_GAP, 'PI_GAP', v.AU_PI_GAP, 'PV_YH', v.AU_PV_YH, 'G', g);
san = struct('I_GAP', pv('au_c_tw_i_live'), 'PI_GAP', pv('au_c_tw_pi_live'), 'PV_YH', 1, 'G', 0);
for s5 = 1:numel(S)
  for xc = [false true]
    ZZ = cell2mat(cellfun(@(f) src.(f), S{s5}, 'UniformOutput', false)); K = size(ZZ, 2); dZ = [nan(1,K); diff(ZZ)]; LL = [];
    for s = -2:2, if s >= 0, LL = [LL L(dZ, s)]; else, LL = [LL [dZ(1-s:end,:); nan(-s,K)]]; end, end %#ok<AGROW>
    W = [ZZ ones(n,1) LL]; okl = all(isfinite([yl W]), 2) & (~xc | ~cov);
    lab = 'FULL'; if xc, lab = 'EX-2020Q1-2021Q4'; end
    b = ols(yl(okl), W(okl,:), 4); e = yl(okl) - W(okl,:)*b.b; rho = e(1:end-1)\e(2:end);
    rep(p, sprintf('H5 {%s} %s: DOLS of lnC - OCOR_L, %d q, residual AR(1) %.3f', strjoin(S{s5}, ','), lab, sum(okl), rho), b, [S{s5} {'constant'}], ...
        [cellfun(@(f) san.(f), S{s5}) 0], K+1);
  end
end
p('\nSP_D ESTIMATE: DONE\n'); fclose(fid); type(out);
end

function b = ols(y, X, nw)
T = numel(y); k = size(X, 2); XX = inv(X'*X); b.b = XX*(X'*y); e = y - X*b.b; b.s = sqrt(e'*e/(T-k)); b.T = T;
if nw == 0, V = b.s^2*XX; else
    S = (X.*e)'*(X.*e); for l = 1:nw, w = 1 - l/(nw+1); G = (X(l+1:end,:).*e(l+1:end))'*(X(1:end-l,:).*e(1:end-l)); S = S + w*(G + G'); end
    V = XX*S*XX*T/(T-k); end
b.se = sqrt(diag(V)); b.r2 = 1 - (e'*e)/sum((y-mean(y)).^2);
end

function rep(p, title, b, nm, anc, m)
p('\n%s: T %d, R2 %.3f, s %.5f\n', title, b.T, b.r2, b.s);
for j = 1:m, p('    %-26s %+9.5f (se %.5f) | t vs 0 %+6.2f | anchor %+9.5f, t vs anchor %+6.2f\n', nm{j}, b.b(j), b.se(j), b.b(j)/b.se(j), anc(j), (b.b(j)-anc(j))/b.se(j)); end
end
