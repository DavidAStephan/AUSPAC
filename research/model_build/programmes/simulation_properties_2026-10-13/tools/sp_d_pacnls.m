function sp_d_pacnls(out, root, L1grid)
% sp_d_pacnls -- ROW SP.D2 (R218, PREREG_SP_D2.md; Tier 0, no model change): the consumption host's speeds by a PAC-CONSISTENT concentrated NLS.
% For each (EC, L1) on a grid the block RE-MINTS the expectation (pac.update.expectation on blocks/consumption.mod, after consumption.m has run
% in `root` -- a SCRATCH copy of auspac/, since the driver rewrites tracked artefacts), and the joint model's history of pe_ocor / pe_i_gap /
% pe_pi_gap / pe_yh / pe_c_tau and the growth-neutrality term are rebuilt from those h values (equation.evaluate on the data-launched init).
% Given (EC, L1) the five short-run legs are linear: OLS, SSR. The profile over the grid gives the PAC-consistent EC (and L1), an LR interval,
% and the legs at the optimum, full sample and ex-2020Q1-2021Q4 (one dummy per quarter). Controls: C-H (the block's h at the record's
% (EC, L1) equal the joint's to 1e-9) and C-E (the conditional fit at the record point reproduces sp_d_estimate's H1). Token 'SP_D PACNLS: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
fid_out = fopen(out, 'w'); p = @(varargin) fprintf(fid_out, varargin{:});   % fid_out: the block driver run by evalc below uses `fid` itself
p('SP_D PACNLS | root %s | %s\n', root, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
% ---------------- stage 1: the block, re-minted on the grid
cd(fullfile(root, 'blocks')); addpath(fullfile(root, 'blocks')); addpath(root);
dbu = fullfile(root, 'data', 'dbase_updated.mat'); copyfile(dbu, [dbu '.spd2bak']);   % the driver rewrites it with ONE block's series
evalc('consumption');   % the block driver: estimates the target constant, ports, mints, cherrypicks (in the scratch copy)
pb = @(n) gparam(n);   % reads the LIVE global M_: an anonymous function over M_ captures a SNAPSHOT (the first run's bug: h never moved)
GN = 'pac_consumption_component1_pac_growth_neutrality_correction';
hn = M_.param_names(startsWith(M_.param_names, 'h_pac_consumption_') | strcmp(M_.param_names, GN));
ec0 = pb('au_ecm_pac_consumption'); l10 = pb('au_hh_cor_pac_L1');
EC = unique([0.02:0.01:0.30, ec0]); L1 = [0 l10 0.05 0.10 0.15];
if nargin > 2, L1 = unique([L1grid(:)' l10], 'stable'); end   % SP.E: a wider L1 grid (the first SP.E T0 put L1 at the 0.15 edge)
H = nan(numel(hn), numel(EC), numel(L1));
for i = 1:numel(EC), for j = 1:numel(L1)
    set_param_value('au_ecm_pac_consumption', EC(i)); set_param_value('au_hh_cor_pac_L1', L1(j)); evalc("pac.update.expectation('pac_consumption')");
    H(:, i, j) = cellfun(pb, hn);
end, end
p('stage 1: %d h parameters re-minted on %d x %d (EC x L1) points; record point EC %.4f, L1 %.4f\n', numel(hn), numel(EC), numel(L1), ec0, l10);
% ---------------- stage 2: the joint model's history
copyfile([dbu '.spd2bak'], dbu);   % restore the full chain's dbase before the baseline
clear global M_ oo_ options_; global M_ oo_ options_ %#ok<GVMIS,TLEV,REDEFGG>
cd(fullfile(root, 'model')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
pv = @(n) M_.params(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf), 'sp_d_pacnls: h names absent from the joint: %s', strjoin(hn(~tf), ','));
i0 = find(EC == ec0); j0 = find(abs(L1 - l10) < 1e-12, 1); dh = max(abs(M_.params(ix) - H(:, i0, j0)));
p('C-H the block''s h at the record (EC, L1) vs the joint''s: max|diff| %.2e -> %s\n', dh, string(dh < 1e-9));
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)];
g = @(nm) init.(nm).data;
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)];
gap = L(g('AU_HH_TARGET'), 1) - L(lc, 1); lag = L(dlc, 1);
X5 = [g('AU_Y_GAP'), L(g('AU_WB_L'),1) - L(g('AU_WB_L'),2), g('AU_DSR_GAP') - L(g('AU_DSR_GAP'),1), g('AU_DEP_INC_GAP') - L(g('AU_DEP_INC_GAP'),1), ...
      L(g('AU_TR_H_REAL_GAP'),1) - L(g('AU_TR_H_REAL_GAP'),2)];
n5 = {'Y_GAP (b3_c)','dWB(-1) (alpha_c_wb)','dDSR (au_c_dsr)','dDEP (au_c_dep)','dTR(-1) (au_c_trwb)'};
a5 = cellfun(pv, {'b3_c','alpha_c_wb','au_c_dsr','au_c_dep','au_c_trwb'});
docv = L(g('AU_HH_OCOR_L'),1) - L(g('AU_HH_OCOR_L'),2);
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
P0 = M_.params; peN = {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'}; tw = cellfun(pv, {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau'});
Ehist = @(hv) local_E(hv, ix, P0, init, peN, tw, docv, strcmp(hn, GN));
E0 = Ehist(H(:, i0, j0)); ok0 = all(isfinite([dlc gap lag X5 E0]), 2);
p('host sample %s..%s (%d q)\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, sum(ok0));
% C-V (added after the first run printed the SAME E sd at EC 0.08 and 0.2006): does the re-mint move h, and does E move with h?
dH = squeeze(max(abs(H - H(:, i0, j0)), [], 1)); p('C-V max|h - h_record| over the h vector: EC 0.02 %.3e, 0.08 %.3e, 0.30 %.3e (L1 record)\n', dH(1, j0), dH(EC == 0.08, j0), dH(end, j0));
[~, kbig] = max(abs(H(:, 1, j0) - H(:, i0, j0))); p('    largest mover: %s  %.5f (EC 0.02) / %.5f (record) / %.5f (EC 0.30)\n', hn{kbig}, H(kbig, 1, j0), H(kbig, i0, j0), H(kbig, end, j0));
for ee = [1 find(EC == 0.08) i0 numel(EC)], Ee = Ehist(H(:, ee, j0)); okE = ok0 & isfinite(Ee); p('    EC %.3f: E sd %.6f, max|E - E_record| %.3e\n', EC(ee), std(Ee(okE)), max(abs(Ee(okE) - E0(okE)))); end
save(fullfile(fileparts(out), 'sp_d_pacnls_H.mat'), 'H', 'EC', 'L1', 'hn');
for xc = [false true]
    D = zeros(n, 0); if xc, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, end
    lab = 'FULL SAMPLE'; if xc, lab = 'EX-2020Q1-2021Q4'; end
    S = nan(numel(EC), numel(L1)); T = sum(ok0);
    for i = 1:numel(EC), for j = 1:numel(L1)
        E = Ehist(H(:, i, j)); y = dlc - E - EC(i)*gap - L1(j)*lag; ok = ok0 & isfinite(E);
        Z = [X5 D]; b = Z(ok,:)\y(ok); e = y(ok) - Z(ok,:)*b; S(i, j) = e'*e;
    end, end
    [smin, k] = min(S(:)); [im, jm] = ind2sub(size(S), k); lr = T*log(S/smin);
    p('\n=== %s: concentrated SSR profile (T %d)\n%-8s%s\n', lab, T, 'EC \\ L1', sprintf('%12.3f', L1));
    for i = 1:numel(EC), p('%-8.3f%s\n', EC(i), sprintf('%12.6f', 1e4*S(i,:))); end
    p('(SSR x 1e4)\nOPTIMUM EC %.3f, L1 %.3f (grid); record point EC %.4f L1 %.4f: LR %.2f (5%% chi2(2) 5.99, chi2(1) 3.84)\n', EC(im), L1(jm), ec0, l10, lr(i0, j0));
    ci = EC(min(lr, [], 2) <= 3.84); p('EC 95%% LR interval (L1 concentrated out): %.3f .. %.3f%s\n', min(ci), max(ci), ...
        repmat(' (touches the grid edge)', 1, any(ci == EC(1)) || any(ci == EC(end))));
    ci1 = L1(min(lr, [], 1) <= 3.84); p('L1 values inside the 95%% LR set (EC concentrated out): %s\n', sprintf('%.3f ', ci1));
    E = Ehist(H(:, im, jm)); y = dlc - E - EC(im)*gap - L1(jm)*lag; ok = ok0 & isfinite(E);
    [b, se] = ols(y(ok), [X5(ok,:) D(ok,:)]);
    p('short-run legs at the optimum (conditional on its EC, L1):\n');
    for j = 1:5, p('    %-24s %+9.5f (se %.5f) | t vs 0 %+6.2f | anchor %+9.5f, t vs anchor %+6.2f\n', n5{j}, b(j), se(j), b(j)/se(j), a5(j), (b(j)-a5(j))/se(j)); end
    [b, se] = ols(dlc(ok) - EC(im)*gap(ok) - L1(jm)*lag(ok), [X5(ok,:) E(ok) D(ok,:)]);
    p('    theta_E at the optimum (E free; model 1): %+.4f (se %.4f), t vs 1 %+.2f\n', b(6), se(6), (b(6)-1)/se(6));
    p('    E (the expectation sum) sd: record point %.5f, optimum %.5f\n', std(E0(ok)), std(E(ok)));
    if xc, emax = 'R89 at the optimum: the EC and L1 legs are judged by the LR set (EC excludes 0: %s; L1 set excludes 0: %s)\n';
        p(emax, string(min(ci) > EC(1)), string(~ismember(0, ci1))); end
end
p('\nSP_D PACNLS: DONE\n'); fclose(fid_out); type(out);
end

function E = local_E(hv, ix, P0, init, peN, tw, docv, isgn)
global M_ %#ok<GVMIS>
M_.params = P0; M_.params(ix) = hv;
d = equation.evaluate(init, peN);
E = d.pe_ocor.data + hv(isgn)*docv + tw(1)*d.pe_i_gap.data + tw(2)*d.pe_pi_gap.data + tw(3)*d.pe_yh.data + tw(4)*d.pe_c_tau.data;
M_.params = P0;
end

function [b, se] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*inv(X'*X)));
end

function v = gparam(n)
global M_ %#ok<GVMIS>
v = M_.params(strcmp(M_.param_names, n));
end
