function sp_k_pacnls(out, root, ECg, L1g, out2)
% K0b (PREREG_SP_K0.md Addendum A): optional grids ECg / L1g; out2 given -> K2 (PREREG_SP_K2.md) runs on the same data (tools/sp_k2_t0.m).
% sp_k_pacnls -- ROWS SP.K0 + SP.K1 (PREREG_SP_K0.md; Tier 0, no model change): the non-mining business-investment host by a PAC-CONSISTENT
% concentrated NLS, and its accelerator leg against FR-BDF 2026's and ECB-BASE's forms. For each (EC, L1) on a grid the block RE-MINTS the
% expectation (pac.update.expectation('pac_binv') after business_inv.m has run in `root` -- a SCRATCH copy of auspac/, since the driver
% rewrites tracked artefacts); the joint's pe_ibnm_o / pe_ibhat / growth-neutrality histories are rebuilt from those h (equation.evaluate on
% the data-launched init). Given (EC, L1) the legs are linear: OLS. Controls C-L2, C-H, C-R, C-V (see the prereg). Token 'SP_K PACNLS: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});   % fid_out: the block driver run by evalc below uses `fid` itself
p('SP_K PACNLS | root %s | %s\n', root, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
% ---------------- stage 1: the block, re-minted on the grid
cd(fullfile(root, 'blocks')); addpath(fullfile(root, 'blocks')); addpath(root);
dbu = fullfile(root, 'data', 'dbase_updated.mat'); copyfile(dbu, [dbu '.spkbak']);   % the driver rewrites it with ONE block's series
tic; evalc("evalin('base', 'business_inv')"); p('block driver ran in %.0f s\n', toc);   % base: the .mod's native eparams_b lands in base, as under run_pilot
pb = @(n) gparam(n);   % reads the LIVE global M_ (an anonymous function over M_ would capture a snapshot)
GN = 'pac_binv_component1_pac_growth_neutrality_correction';
hn = M_.param_names(startsWith(M_.param_names, 'h_pac_binv_') | strcmp(M_.param_names, GN));
ec0 = pb('au_ecm_pac_binv'); l10 = pb('au_ib_nm_pac_L1'); l20 = pb('au_ib_nm_pac_L2');
remint = @() evalc("pac.update.expectation('pac_binv')");
% C-L2: does the second lag enter the minted h?
set_param_value('au_ib_nm_pac_L2', 0); remint(); hA = cellfun(pb, hn);
set_param_value('au_ib_nm_pac_L2', 0.20); remint(); hB = cellfun(pb, hn);
set_param_value('au_ib_nm_pac_L2', l20); remint(); hR = cellfun(pb, hn);
dL2 = max(abs(hA - hB)); linL2 = dL2 < 1e-12;
p('C-L2 max|h(L2=0) - h(L2=0.20)| at the record (EC, L1) = %.3e -> L2 %s\n', dL2, ...
  ternary(linL2, 'does NOT enter h: a LINEAR leg (FINDING: the live h is minted as if L2 were absent)', 'ENTERS h: gridded'));
EC = unique([0.01:0.01:0.25, ec0]); L1 = unique([-0.30:0.05:0.50, l10]);
if nargin > 2 && ~isempty(ECg), EC = unique([ECg(:)', ec0]); end, if nargin > 3 && ~isempty(L1g), L1 = unique([L1g(:)', l10]); end
if linL2, L2 = l20; else, L2 = unique([0 l20 0.20]); end
H = nan(numel(hn), numel(EC), numel(L1), numel(L2)); tic; nfail = 0; lastfail = '';
for i = 1:numel(EC), for j = 1:numel(L1), for m = 1:numel(L2)
    set_param_value('au_ecm_pac_binv', EC(i)); set_param_value('au_ib_nm_pac_L1', L1(j)); set_param_value('au_ib_nm_pac_L2', L2(m));
    try, remint(); H(:, i, j, m) = cellfun(pb, hn); catch err, nfail = nfail + 1; lastfail = err.message; end
end, end, end
p('stage 1: %d h parameters re-minted on %d x %d x %d (EC x L1 x L2) points in %.0f s; record EC %.4f, L1 %.4f, L2 %.4f\n', ...
  numel(hn), numel(EC), numel(L1), numel(L2), toc, ec0, l10, l20);
if nfail > 0, p('   %d grid points FAILED to mint (left NaN, excluded from the profile); last error: %s\n', nfail, lastfail); end
% ---------------- stage 2: the joint model's history
copyfile([dbu '.spkbak'], dbu);   % restore the full chain's dbase before the baseline
clear global M_ oo_ options_; global M_ oo_ options_ %#ok<GVMIS,TLEV,REDEFGG>
cd(fullfile(root, 'model')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
pv = @(n) M_.params(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf), 'sp_k_pacnls: h names absent from the joint: %s', strjoin(hn(~tf), ','));
i0 = find(abs(EC - ec0) < 1e-12, 1); j0 = find(abs(L1 - l10) < 1e-12, 1); m0 = find(abs(L2 - l20) < 1e-12, 1);
dh = max(abs(M_.params(ix) - H(:, i0, j0, m0))); p('C-H the block''s h at the record point vs the joint''s: max|diff| %.2e -> %s\n', dh, string(dh < 1e-9));
assert(abs(pv('au_ecm_pac_binv') - ec0) < 1e-12 && abs(pv('au_ib_nm_pac_L1') - l10) < 1e-12 && abs(pv('au_ib_nm_pac_L2') - l20) < 1e-12, 'sp_k_pacnls: block and joint speeds differ');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)];
has = @(nm) ismember(nm, init.name); g = @(nm) init.(nm).data;
lib = log(g('AU_IB_NM')); dl = [nan; diff(lib)]; gap = L(g('AU_IB_NM_TARGET'), 1) - L(lib, 1); lag1 = L(dl, 1); lag2 = L(dl, 2);
O = g('AU_IB_NM_O'); docv = L(O,1) - L(O,2); hatw = pv('au_binv_hat_w');
YD = g('AU_YHAT_NM_DEM'); Xy = L(YD,1) - L(YD,2); Xk = L(g('AU_Q_GAP'), 1);
ay0 = pv('au_binv_ygap'); ak0 = pv('au_binv_kacc');
P0 = M_.params; isgn = strcmp(hn, GN);
Ehist = @(hv) local_E(hv, ix, P0, init, isgn, docv, hatw);
% ---- K1 regressors (built once, so every spec shares one sample)
DF = g('AU_HH_COR') + g('AU_IH') + g('AU_G') + g('AU_IG') + g('AU_X'); ldf = log(DF); sg = isfinite(ldf);
tr = nan(n,1); [tr(sg), ~] = sample_hp_filter(ldf(sg), 1600); xb = [nan; diff(ldf) - diff(tr)];
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
dy = [nan; diff(log(g('AU_YER')))]; dy = dy - mean(dy(isfinite(dy) & ~cov)); xc = L(dy, 1);
YG = g('AU_Y_GAP'); xd = L(YG,1) - L(YG,2);
p('K1 regressors: df = ln(C+I_H+G+I_G+X), mean levels %.1f/%.1f/%.1f/%.1f/%.1f ($bn; summed volumes, disclosed); sd(xb) %.5f, sd(xc) %.5f, sd(xd) %.5f, sd(Xy) %.5f\n', ...
  mean(g('AU_HH_COR'),'omitnan'), mean(g('AU_IH'),'omitnan'), mean(g('AU_G'),'omitnan'), mean(g('AU_IG'),'omitnan'), mean(g('AU_X'),'omitnan'), ...
  std(xb,'omitnan'), std(xc,'omitnan'), std(xd,'omitnan'), std(Xy,'omitnan'));
E0 = Ehist(H(:, i0, j0, m0));
ok0 = all(isfinite([dl gap lag1 lag2 Xy Xk E0 xb L(xb,1) L(xb,2) xc xd]), 2);
p('host sample %s..%s (%d q, %d of them 2020Q1-2021Q4)\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, sum(ok0), sum(ok0 & cov));
% C-R: the record point with the record's coefficients reproduces the residual history
eR = dl - E0 - ec0*gap - l10*lag1 - l20*lag2 - ay0*Xy - ak0*Xk;
if has('res_AU_IB_NM'), rr = g('res_AU_IB_NM'); okr = ok0 & isfinite(rr); p('C-R max|fitted residual - res_AU_IB_NM history| %.2e over %d q -> %s\n', max(abs(eR(okr) - rr(okr))), sum(okr), string(max(abs(eR(okr) - rr(okr))) < 1e-8));
else, p('C-R res_AU_IB_NM history ABSENT from the init; the record-point residual sd is %.5f (reported only)\n', std(eR(ok0))); end
% C-V
dH = squeeze(max(abs(H(:, :, j0, m0) - H(:, i0, j0, m0)), [], 1)); p('C-V max|h - h_record| at L1 record: EC 0.01 %.3e, EC 0.05 %.3e, EC 0.25 %.3e\n', dH(1), dH(EC == 0.05), dH(end));
for ee = [1 find(EC == 0.05) i0 numel(EC)], Ee = Ehist(H(:, ee, j0, m0)); p('    EC %.3f: E sd %.6f, max|E - E_record| %.3e\n', EC(ee), std(Ee(ok0)), max(abs(Ee(ok0) - E0(ok0)))); end
save(fullfile(fileparts(out), 'sp_k_pacnls_H.mat'), 'H', 'EC', 'L1', 'L2', 'hn');
Ecache = cell(numel(EC), numel(L1), numel(L2));
for i = 1:numel(EC), for j = 1:numel(L1), for m = 1:numel(L2), if all(isfinite(H(:, i, j, m))), Ecache{i,j,m} = Ehist(H(:, i, j, m)); else, Ecache{i,j,m} = nan(n, 1); end, end, end, end
anc = struct('L2', l20, 'ay', ay0, 'ak', ak0);
for xcv = [true false]
    lab = 'EX-2020Q1-2021Q4 (PRIMARY)'; D = zeros(n, 0);
    if xcv, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, else, lab = 'FULL SAMPLE'; end
    T = sum(ok0); S = nan(numel(EC), numel(L1), numel(L2));
    for i = 1:numel(EC), for j = 1:numel(L1), for m = 1:numel(L2)
        [y, Z] = spec(Ecache{i,j,m}, EC(i), L1(j), L2(m), linL2, Xy, Xk, D, dl, gap, lag1, lag2);
        b = Z(ok0,:)\y(ok0); e = y(ok0) - Z(ok0,:)*b; S(i, j, m) = e'*e;
    end, end, end
    [smin, k] = min(S(:)); [im, jm, mm] = ind2sub(size(S), k); lr = T*log(S/smin);
    S2 = min(S, [], 3); p('\n=== %s: concentrated SSR profile x 1e4 (T %d; L2 %s)\n%-8s%s\n', lab, T, ternary(linL2, 'linear', 'concentrated out'), 'EC\\L1', sprintf('%9.2f', L1));
    for i = 1:numel(EC), p('%-8.3f%s\n', EC(i), sprintf('%9.3f', 1e4*S2(i,:))); end
    lrE = min(min(lr, [], 3), [], 2); lrL = min(min(lr, [], 3), [], 1);
    ci = EC(lrE <= 3.84); ciL = L1(lrL <= 3.84);
    p('OPTIMUM EC %.3f, L1 %.3f, L2 %.3f (grid); record EC %.4f L1 %.4f L2 %.4f: LR %.2f (chi2(2) 5%% 5.99)\n', EC(im), L1(jm), L2(mm), ec0, l10, l20, lr(i0, j0, m0));
    p('EC 95%% LR interval: %.3f .. %.3f%s | record 0.096 %s\n', min(ci), max(ci), ternary(any(ci == EC(1)) || any(ci == EC(end)), ' (touches the grid edge)', ''), ternary(ismember(ec0, ci), 'INSIDE', 'REJECTED'));
    p('L1 95%% LR set: %.2f .. %.2f%s | record 0.33 %s\n', min(ciL), max(ciL), ternary(any(ciL == L1(1)) || any(ciL == L1(end)), ' (touches the grid edge)', ''), ternary(ismember(l10, ciL), 'INSIDE', 'REJECTED'));
    for pt = {'optimum', im, jm, mm; 'record speeds', i0, j0, m0}'
        [ii, jj, mmm] = pt{2:4};
        [y, Z, nm] = spec(Ecache{ii,jj,mmm}, EC(ii), L1(jj), L2(mmm), linL2, Xy, Xk, D, dl, gap, lag1, lag2);
        [b, se] = ols(y(ok0), Z(ok0,:)); p('legs at the %s (EC %.3f, L1 %.2f):\n', pt{1}, EC(ii), L1(jj));
        for c = 1:numel(nm), p('    %-22s %+9.4f (se %.4f) | t vs 0 %+6.2f | anchor %+8.4f, t vs anchor %+6.2f\n', nm{c}, b(c), se(c), b(c)/se(c), anc.(nm{c}), (b(c)-anc.(nm{c}))/se(c)); end
        k1(fid_out, EC(ii), L1(jj), L2(mmm), linL2, Ecache{ii,jj,mmm}, Xy, Xk, D, dl, gap, lag1, lag2, xb, xc, xd, ok0, L, b(strcmp(nm, 'L2')));
    end
end
p('\nSP_K PACNLS: DONE\n'); fclose(fid_out); type(out);
if nargin > 4
    K = struct('EC', EC, 'L1', L1, 'Ecache', {Ecache}, 'i0', i0, 'j0', j0, 'dl', dl, 'gap', gap, 'lag1', lag1, 'lag2', lag2, 'Xy', Xy, 'Xk', Xk, ...
        'ok0', ok0, 'cov', cov, 'n', n, 'q', {q}, 'YD', YD, 'YHAT_NM', g('AU_YHAT_NM'), 'wq', pv('au_w_qn_nm'), 'ay0', ay0, 'ak0', ak0, 'l20', l20, 'L', L);
    sp_k2_t0(out2, K);
end
end

function [y, Z, nm] = spec(E, ec, l1, l2, linL2, Xy, Xk, D, dl, gap, lag1, lag2)
if linL2, y = dl - E - ec*gap - l1*lag1; Z = [lag2 Xy Xk D]; nm = {'L2', 'ay', 'ak'};
else, y = dl - E - ec*gap - l1*lag1 - l2*lag2; Z = [Xy Xk D]; nm = {'ay', 'ak'}; end
end

function k1(fid, ec, l1, l2, linL2, E, Xy, Xk, D, dl, gap, lag1, lag2, xb, xc, xd, ok, L, l2hat)
p = @(varargin) fprintf(fid, varargin{:}); T = sum(ok);
if linL2, base = dl - E - ec*gap - l1*lag1; Zl = lag2; else, base = dl - E - ec*gap - l1*lag1 - l2*lag2; Zl = zeros(numel(dl), 0); end
V = {'(a) record: dYHAT_NM_DEM(-1)', Xy; '(b) FR-BDF26: ddf - ddf_bar (t)', xb; '(b'') ddf - ddf_bar (t-1)', L(xb,1); '(d) dY_GAP(-1)', xd; '(0) no accelerator', zeros(numel(dl), 0)};
p('    K1 accelerator forms at this point (same sample, T %d; BIC = T ln(SSR/T) + k ln T):\n', T);
for v = 1:size(V,1)
    Z = [Zl V{v,2} Xk D]; [b, se, e] = ols(base(ok), Z(ok,:)); bic = T*log(e'*e/T) + size(Z,2)*log(T); c = size(Zl,2) + 1;
    if isempty(V{v,2}), p('      %-34s BIC %9.2f\n', V{v,1}, bic); else, p('      %-34s coef %+8.4f (se %.4f, t %+6.2f) | BIC %9.2f\n', V{v,1}, b(c), se(c), b(c)/se(c), bic); end
end
% (b) by 2SLS: instruments xb(-1), xb(-2)
X = [Zl Xk D]; W = [X L(xb,1) L(xb,2)]; o = ok & all(isfinite(W), 2);
gfs = W(o,:)\xb(o); xh = W(o,:)*gfs; ur = xb(o) - xh; rr = xb(o) - X(o,:)*(X(o,:)\xb(o)); F = ((rr'*rr - ur'*ur)/2)/(ur'*ur/(sum(o) - size(W,2)));
Zh = [Zl(o,:) xh X(o, size(Zl,2)+1:end)]; bh = Zh\base(o); Za = [Zl(o,:) xb(o) X(o, size(Zl,2)+1:end)]; e2 = base(o) - Za*bh;
se2 = sqrt(diag((e2'*e2/(sum(o) - size(Za,2)))*inv(Zh'*Zh))); c = size(Zl,2) + 1;
p('      %-34s coef %+8.4f (se %.4f, t %+6.2f) | first-stage F %.2f (2 excluded instruments)\n', '(b) by 2SLS', bh(c), se2(c), bh(c)/se2(c), F);
% (c) ECB-BASE theta form: dl - P = theta*(xc - P) + ak*Xk + D, P the PAC part (L2 at its estimate here when linear)
if linL2, P = E + ec*gap + l1*lag1 + l2hat*lag2; else, P = E + ec*gap + l1*lag1 + l2*lag2; end
Z = [xc - P, Xk, D]; [b, se, e] = ols(dl(ok) - P(ok), Z(ok,:)); bic = T*log(e'*e/T) + (size(Z,2) + size(Zl,2))*log(T);
p('      %-34s theta %+8.4f (se %.4f, t vs 0 %+6.2f, t vs 0.5 %+6.2f) | BIC %9.2f (L2 held at %.3f)\n', '(c) ECB-BASE theta, dy(-1)', b(1), se(1), b(1)/se(1), (b(1)-0.5)/se(1), bic, ternary(linL2, l2hat, l2));
end

function E = local_E(hv, ix, P0, init, isgn, docv, hatw)
global M_ %#ok<GVMIS>
M_.params = P0; M_.params(ix) = hv;
d = equation.evaluate(init, {'pe_ibnm_o', 'pe_ibhat'});
E = d.pe_ibnm_o.data + hv(isgn)*docv + hatw*d.pe_ibhat.data;
M_.params = P0;
end

function [b, se, e] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*inv(X'*X)));
end

function v = gparam(n)
global M_ %#ok<GVMIS>
v = M_.params(strcmp(M_.param_names, n));
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
