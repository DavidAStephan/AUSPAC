function oe3_probe()
% oe3_probe -- programme OB, row OE3 (register 1.-1238; specs/OE3_SPEC.md sections 4 and 6 C4). THE EQUILIBRIUM REAL EXCHANGE RATE ON HISTORY.
% A READ. Nothing under auspac/ or data/ is written; the dbase is read in place with dseries. Frame: the financial block's own
% (auspac/data/dbase_updated.mat, as financial.m:11 and XE1 read it). Writes ONLY <programme>/evidence/OE3_P.txt (and echoes to the console).
%   CWD = the repo root;  $AUSPAC_MATLAB -batch "addpath('<repo>/research/model_build/programmes/open_economy_beliefs_2026-12-03/build/OE3/tools'); oe3_probe"
% Sections: SELF-CHECKS S1 (XE1 reproduced), S2 (RX-C1 and the two-part history), S3 (au_sp_rho reproduced) -- the probe STOPS on a failure with
% the failing number and prints no DONE token -- then P1 (the commodity loading; the terms-of-trade read), P2 (the split and the speed; control C4
% on synthetic data built from the model's own law), P3 (the gap law's two roots), P4 (au_s_tot, a non-binding read).
% Last two lines: 'OE3 PROBE: DONE <summary>' and the token 'PROBE OE3-P: DONE'. The token certifies S1-S3 (the probe's stopping controls)
% and P1, P3, P4. C4 is a control on P2 ONLY (specs/OE3_SPEC.md sections 6 and 7: it gates E3/E4, which adopt nothing in this row): a C4 FAIL
% prints 'P2 VERDICT: VOID (C4 FAIL ...)' and 'P2 VOID (C4 FAIL)' in the summary in place of P2's verdict, so no token line reads as a
% passed C4 (fixer pass 2, 2026-12-03; before it the summary printed 'C4 FAIL' beside the DONE token with P2's verdict intact).
% Statistic conventions: Newey-West(8) s.e. wherever a levels relation between I(1) series is fitted (the XE1 function, copied); OLS s.e. in P3.
% Sources copied, cited: XE1 = research/model_build/programmes/export_level_nfa_2026-11-27/tools/xe_rer_reg.m (its forms A0, A1, B, C and nw());
% S3 = auspac/model/apply_review_rows.m:1245-1251 (ROW UF/ST premium AR(1)); S2 = auspac/blocks/financial_anchors.m:23-49 and sbar_two_part.m.
here = fileparts(mfilename('fullpath'));                       % .../build/OE3/tools
prog = fileparts(fileparts(fileparts(here)));                  % .../open_economy_beliefs_2026-12-03
repo = fileparts(fileparts(fileparts(fileparts(prog))));       % the repo root
assert(isfile(fullfile(repo, 'auspac', 'model', 'consumption_joint.mod')), 'oe3_probe: the repo root did not resolve (%s)', repo);
evdir = fullfile(prog, 'evidence'); if ~isfolder(evdir), mkdir(evdir); end
outf = fullfile(evdir, 'OE3_P.txt');
dyn = getenv('AUSPAC_DYNARE'); if isempty(dyn), dyn = '/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'; end
addpath(dyn); dynare_config; addpath(fullfile(repo, 'auspac', 'blocks'));   % sbar_two_part.m
src = fullfile(repo, 'auspac', 'data', 'dbase_updated.mat');
db = dseries(src); n = db.nobs;   % read in place, as financial.m:11 and xe_rer_reg.m:8 do (writes nothing); no temporary copy (fixer pass 2: the copy went to the system temp directory)
J = jsondecode(fileread(fullfile(repo, 'auspac', 'aux', 'auspac_model_object.json'))); PJ = J.param; if iscell(PJ), PJ = [PJ{:}]; end
PO = jsondecode(fileread(fullfile(repo, 'auspac', 'ported', 'model_object.json'))); PP = PO.param; if iscell(PP), PP = [PP{:}]; end
pv = @(nm) one_value(PJ, nm); pp = @(nm) one_value(PP, nm);
[st0, stamp] = system(sprintf('python3 "%s" --stamp', fullfile(repo, 'auspac', 'aux', 'model_facts.py')));
dsrc = dir(src);
fid = fopen(outf, 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});
rng(20261203, 'twister');
P('OE3 PROBE (programme OB, row OE3; specs/OE3_SPEC.md section 4) | %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
P('model_facts --stamp (status %d): %s\n', st0, strtrim(stamp));
P('frame: auspac/data/dbase_updated.mat (mtime %s), read in place with dseries (as financial.m:11); %d quarters\n', dsrc.date, n);

% ---------------------------------------------------------------- dates, series, compiled values
init = strtrim(char(db.dates(1))); c = sscanf(init, '%dQ%d'); k0 = c(1)*4 + c(2) - 1; kk = k0 + (0:n-1)';
lab = arrayfun(@(k) sprintf('%dQ%d', floor(k/4), mod(k, 4) + 1), kk, 'UniformOutput', false);
assert(strcmp(lab{end}, strtrim(char(db.dates(n)))), 'oe3_probe: the date labels do not reproduce the dbase (%s against %s)', lab{end}, strtrim(char(db.dates(n))));
idx = @(s) find(strcmp(lab, s), 1);
g = @(s) db.(s).data(:);
rer = -g('AU_S_REAL_HIST')/100; pcom = g('AU_PCOM_L'); pcb = g('AU_PCOM_BAR');
sgap = g('AU_S_GAP'); sbar = g('AU_S_BAR'); sreal = g('AU_S_REAL_HIST'); pvfrb = g('AU_PV_FRB');
th_com = pv('au_theta_rer_com'); th_ib = pv('au_pcib_theta'); rho_ib = pv('au_pcib_rho');
fr_rho = pv('au_fr_rho'); sp_rho = pv('au_sp_rho'); s_tot = pv('au_s_tot'); stc_on = pv('au_stc_on'); lam_pcom = pv('au_lambda_pcom');
anchor = th_com + th_ib;
P('compiled (auspac_model_object.json): au_theta_rer_com %.6g, au_pcib_theta %.6g, au_pcib_rho %.6g, au_fr_rho %.6g, au_sp_rho %.10f, au_s_tot %g, au_stc_on %g, au_lambda_pcom %g\n', ...
  th_com, th_ib, rho_ib, fr_rho, sp_rho, s_tot, stc_on, lam_pcom);
P('the long-run anchor: au_theta_rer_com + au_pcib_theta = %.6f (the value E1 cites the estimate beside)\n\n', anchor);
ma4 = @(x) filter(ones(4,1)/4, 1, x);
piau = g('AU_PI_AU'); pius = g('AU_PI_US'); a4 = ma4(piau); a4(1:4) = NaN; u4 = ma4(pius); u4(1:3) = NaN;
rd = 4*((g('AU_I_AU') - a4) - (g('AU_I_US') - u4))/100;     % XE1:12-14, annual decimal
smp = {'full', 1, n; 'to 2019Q4', 1, idx('2019Q4'); 'from 2000Q1', idx('2000Q1'), n};

% ================================================================ SELF-CHECKS (stop on failure)
P('==== SELF-CHECKS\n');
% S1: XE1 reproduced (its four forms, three samples, unchanged; XE1.txt full-sample A0 0.404 / 0.039 / n 134 and C 0.424 / 0.036 / n 129)
X1 = struct();
for s = 1:size(smp, 1)
    R = xe1_forms(rer, pcom, rd, smp{s, 2}, smp{s, 3}, n);
    P('  XE1 sample %-11s (%s..%s)\n', smp{s, 1}, lab{smp{s, 2}}, lab{smp{s, 3}});
    P('    (A0) levels OLS, n %3d: commodity %+.3f (NW s.e. %.3f; t vs 0.214 %+.2f, vs 0.40 %+.2f) | R2 %.3f | residual AR(1) %.3f, ADF(1) t %+.2f\n', ...
      R.A0.n, R.A0.b, R.A0.se, (R.A0.b-0.214)/R.A0.se, (R.A0.b-0.40)/R.A0.se, R.A0.r2, R.A0.ar1, R.A0.adf);
    P('    (A1) levels OLS, n %3d: commodity %+.3f (NW s.e. %.3f) | differential %+.2f (%.2f) | ADF(1) t %+.2f\n', R.A1.n, R.A1.b, R.A1.se, R.A1.bd, R.A1.sed, R.A1.adf);
    P('    (B)  ECM, n %3d: correction %+.3f (t %+.2f) | LONG-RUN commodity %+.3f (s.e. %.3f)\n', R.B.n, R.B.corr, R.B.tcorr, R.B.lr, R.B.lrse);
    P('    (C)  dynamic OLS (2 leads and lags), n %3d: commodity %+.3f (NW s.e. %.3f)\n', R.C.n, R.C.b, R.C.se);
    X1.(sprintf('s%d', s)) = R;
end
F = X1.s1;
ok1 = F.A0.n == 134 && abs(F.A0.b - 0.404) < 0.0005 && abs(F.A0.se - 0.039) < 0.0005 && F.C.n == 129 && abs(F.C.b - 0.424) < 0.0005 && abs(F.C.se - 0.036) < 0.0005;
if ~ok1, stopf(fid, sprintf('S1 FAIL: XE1 not reproduced: A0 %.4f (se %.4f, n %d) against 0.404 (0.039, 134); C %.4f (se %.4f, n %d) against 0.424 (0.036, 129)', F.A0.b, F.A0.se, F.A0.n, F.C.b, F.C.se, F.C.n)); end
P('  S1 PASS: XE1 (A0) %.4f (NW s.e. %.4f, n %d) and (C) %.4f (NW s.e. %.4f, n %d) reproduce 0.404 / 0.039 / 134 and 0.424 / 0.036 / 129 to three decimals\n', F.A0.b, F.A0.se, F.A0.n, F.C.b, F.C.se, F.C.n);
% S2: RX-C1 (financial_anchors.m:44) and the two-part history (sbar_two_part.m with the ported theta_rer_com and the finite-mean norm)
rxc1 = sgap + sbar - sreal; kx = isfinite(rxc1); m_rx = max(abs(rxc1(kx)));
th_port = pp('theta_rer_com'); norm0 = mean(pcb(isfinite(pcb)));
[sb2, dv2, ib2, K2] = sbar_two_part(pcb, norm0, th_port);
ks = isfinite(sb2) & isfinite(sbar); m_sb = max(abs(sb2(ks) - sbar(ks)));
hib = g('AU_PCIB_L'); hdv = g('AU_PCDV_L'); kib = isfinite(ib2); kdv = isfinite(dv2);
m_ib = max(abs(ib2(kib) - hib(kib))); m_dv = max(abs(dv2(kdv) - hdv(kdv)));
if ~(sum(kx) > 100 && m_rx < 1e-8), stopf(fid, sprintf('S2 FAIL: AU_S_GAP + AU_S_BAR - AU_S_REAL_HIST max %.3e over %d quarters (bar 1e-8)', m_rx, sum(kx))); end
if ~(sum(ks) > 100 && m_sb < 1e-8), stopf(fid, sprintf('S2 FAIL: sbar_two_part does not reproduce AU_S_BAR: max %.3e over %d quarters (bar 1e-8)', m_sb, sum(ks))); end
if abs(th_port - th_com) > 1e-12 || abs(K2.theta - th_ib) > 1e-12 || abs(K2.rho - rho_ib) > 1e-12
    stopf(fid, sprintf('S2 FAIL: constants disagree: ported theta_rer_com %.9g vs compiled %.9g; sbar_two_part K %.9g / %.9g vs compiled %.9g / %.9g', th_port, th_com, K2.theta, K2.rho, th_ib, rho_ib));
end
P('  S2 PASS: RX-C1 max %.1e over %d quarters; sbar_two_part reproduces AU_S_BAR (max %.1e), AU_PCIB_L (%.1e), AU_PCDV_L (%.1e); norm %.6f, centring c %.6f\n', m_rx, sum(kx), m_sb, m_ib, m_dv, norm0, K2.c);
% S3: au_sp_rho reproduced (apply_review_rows.m:1249-1251: pr = S_GAP - rho*S_GAP(-1) + s_tot*on*(PCOM_L - PCOM_BAR), masked where AU_PV_FRB is not finite)
cgap = pcom - pcb;
pr = sgap - fr_rho*Lg(sgap, 1) + s_tot*stc_on*cgap; pr(~isfinite(pvfrb)) = NaN;
tt = find(isfinite(pr(2:end)) & isfinite(pr(1:end-1))) + 1;
xl = pr(tt - 1); yl = pr(tt); rho3 = (xl'*yl)/(xl'*xl);
if ~(numel(tt) >= 40 && abs(rho3 - sp_rho) < 1e-8), stopf(fid, sprintf('S3 FAIL: au_sp_rho re-estimated %.10f against compiled %.10f (|d| %.2e, %d pairs)', rho3, sp_rho, abs(rho3 - sp_rho), numel(tt))); end
P('  S3 PASS: au_sp_rho %.10f re-estimated on %d pairs (%s..%s) against compiled %.10f (|d| %.1e)\n\n', rho3, numel(tt), lab{tt(1)}, lab{tt(end)}, sp_rho, abs(rho3 - sp_rho));

% ================================================================ P1 the commodity loading and the terms-of-trade read
P('==== P1 the commodity loading (statistic: DOLS slope, NW(8) s.e.; t against 0 and against the anchor %.6f)\n', anchor);
nsim = 40000;
for s = 1:size(smp, 1)
    R = X1.(sprintf('s%d', s));
    cvs = eg_sim_cv(R.A0.n, nsim);
    P('  %-11s DOLS %+.4f (NW s.e. %.4f; t vs 0 %+.2f, t vs anchor %+.2f), n %d | levels OLS %+.4f (NW s.e. %.4f; t vs 0 %+.2f, t vs anchor %+.2f), n %d | EG ADF(1) t %+.2f: simulated 5%% cv %.3f (1%% %.3f) | MacKinnon 5%% %.3f (1%% %.3f)\n', ...
      smp{s, 1}, R.C.b, R.C.se, R.C.b/R.C.se, (R.C.b-anchor)/R.C.se, R.C.n, R.A0.b, R.A0.se, R.A0.b/R.A0.se, (R.A0.b-anchor)/R.A0.se, R.A0.n, R.A0.adf, cvs(2), cvs(1), mk_cv(R.A0.n, 5), mk_cv(R.A0.n, 1));
end
P('  EG critical values: SIMULATED (the value to read) = %d draws of two independent driftless random walks of length n, the exact test xe1_forms computes (levels OLS with a constant, ADF(1) on the residual, no constant), own RandStream seed 1227 (C4''s draws are untouched); Monte Carlo s.e. of the 1%% quantile about 0.02\n', nsim);
P('  MacKinnon (2010, QED WP 1227, Table 2), N = 2, constant: cv(T) = b_inf + b1/T + b2/T^2; 5%% (-3.33613, -6.1101, -6.823), 1%% (-3.89644, -10.9519, -33.527) [checked 2026-12-03 against statsmodels tsa/adfvalues.py tau_c_2010; a lag-0 surface, so it differs from the simulated ADF(1) value by small-sample terms]\n');
tA = (F.C.b - anchor)/F.C.se;
P('  E1 CLAUSE (1), full sample: DOLS t against the anchor %+.2f -> %s\n', tA, ternary(abs(tA) < 1.96, 'PASS (|t| < 1.96: the shipped total is not rejected; label E1 stands)', 'FOR THE PRINCIPAL (|t| >= 1.96)'));
% (b) the terms of trade, ABS: log(ipd_x / ipd_m) from data/abs_expenditure_deflators_q.csv (read raw, as prices.m:377 reads it; a READ, disclosed)
TT = readtable(fullfile(repo, 'data', 'abs_expenditure_deflators_q.csv'), 'TextType', 'string');
assert(all(ismember({'date', 'ipd_x', 'ipd_m'}, TT.Properties.VariableNames)), 'oe3_probe: the deflator CSV lacks date / ipd_x / ipd_m');
tot = NaN(n, 1); [hit, at] = ismember(string(lab), string(TT.date)); tot(hit) = log(TT.ipd_x(at(hit)) ./ TT.ipd_m(at(hit)));
P('  (b) tot = log(ipd_x/ipd_m), ABS 5206 implicit price deflators (data/abs_expenditure_deflators_q.csv): %d finite quarters on the panel, sd %.3f\n', sum(isfinite(tot)), std(tot, 'omitnan'));
if all(ismember({'AU_P_X_L', 'AU_P_M_L'}, db.name))
    tx = g('AU_P_X_L') - g('AU_P_M_L'); kq = isfinite(tx) & isfinite(tot); cc = corrcoef(tx(kq), tot(kq));
    P('      cross-check (no inference): the dbase AU_P_X_L - AU_P_M_L against tot: correlation %.4f on %d quarters, max |difference less its mean| %.2e\n', ...
      cc(1, 2), sum(kq), max(abs((tx(kq) - tot(kq)) - mean(tx(kq) - tot(kq)))));
end
for s = 1:size(smp, 1)
    i0 = smp{s, 2}; i1 = smp{s, 3};
    Lv = lev_fit(rer, tot, i0, i1); Dv = dols_fit(rer, tot, i0, i1, n);
    P('  %-11s b_tot DOLS %+.3f (NW s.e. %.3f; t vs 0.63 %+.2f, vs 0.98 %+.2f), n %d | levels %+.3f (%.3f; t vs 0.63 %+.2f, vs 0.98 %+.2f), n %d\n', ...
      smp{s, 1}, Dv.b, Dv.se, (Dv.b-0.63)/Dv.se, (Dv.b-0.98)/Dv.se, Dv.n, Lv.b, Lv.se, (Lv.b-0.63)/Lv.se, (Lv.b-0.98)/Lv.se, Lv.n);
end
% (c) eta: levels OLS of tot on pcom; the commodity loading converted to a terms-of-trade loading
E = lev_fit(tot, pcom, 1, n);
P('  (c) eta (tot on pcom, levels, full): %+.3f (NW s.e. %.3f), n %d | 0.404/eta %.3f (the XE1 headline); levels %.4f/eta %.3f; DOLS %.4f/eta %.3f\n', ...
  E.b, E.se, E.n, 0.404/E.b, F.A0.b, F.A0.b/E.b, F.C.b, F.C.b/E.b);
% (d) both regressors (a read of which one the rate follows)
kb = isfinite(rer) & isfinite(pcom) & isfinite(tot); Xb = [ones(sum(kb), 1) pcom(kb) tot(kb)]; [bb, eb] = ols(rer(kb), Xb); sb = sqrt(diag(nw(Xb, eb, 8)));
P('  (d) both, levels, full, n %d: pcom %+.3f (NW s.e. %.3f, t %+.2f) | tot %+.3f (NW s.e. %.3f, t %+.2f) | R2 %.3f\n\n', sum(kb), bb(2), sb(2), bb(2)/sb(2), bb(3), sb(3), bb(3)/sb(3), 1 - (eb'*eb)/sum((rer(kb)-mean(rer(kb))).^2));

% ================================================================ P2 the split and the speed
P('==== P2 the split and the speed: rer = c + th1*pcom + th2*s(rho), s the smooth of pcom from its first finite value (sbar_two_part.m:22-24), full sample\n');
grid = round((0.80:0.01:0.99)', 2);
k2 = isfinite(rer) & isfinite(pcom);
PR = p2_profile(rer, pcom, k2, grid, 0.944);
P('  rho    SSR        LR\n'); for j = 1:numel(grid), P('  %.2f   %.6f   %6.2f\n', grid(j), PR.ssr(j), PR.lr(j)); end
P('  at rho 0.944: th1 %+.4f (NW s.e. %.4f; t vs 0 %+.2f, vs %.6f %+.2f) | th2 %+.4f (NW s.e. %.4f; t vs 0 %+.2f, vs %.6f %+.2f) | sum %+.4f (s.e. %.4f)\n', ...
  PR.at.th(1), PR.at.se(1), PR.at.th(1)/PR.at.se(1), th_com, (PR.at.th(1)-th_com)/PR.at.se(1), PR.at.th(2), PR.at.se(2), PR.at.th(2)/PR.at.se(2), th_ib, (PR.at.th(2)-th_ib)/PR.at.se(2), PR.at.sum, PR.at.sumse);
P('  at rho-hat %.2f: th1 %+.4f (NW s.e. %.4f; t vs 0 %+.2f, vs %.6f %+.2f) | th2 %+.4f (NW s.e. %.4f; t vs 0 %+.2f, vs %.6f %+.2f) | sum %+.4f (s.e. %.4f)\n', ...
  PR.rhohat, PR.hat.th(1), PR.hat.se(1), PR.hat.th(1)/PR.hat.se(1), th_com, (PR.hat.th(1)-th_com)/PR.hat.se(1), PR.hat.th(2), PR.hat.se(2), PR.hat.th(2)/PR.hat.se(2), th_ib, (PR.hat.th(2)-th_ib)/PR.hat.se(2), PR.hat.sum, PR.hat.sumse);
P('  5%% LR interval for rho (LR <= 3.841, iid-error LR: over-tight with serially correlated residuals [inferred]): [%.2f, %.2f]%s\n', PR.lo, PR.hi, ternary(PR.inside, ' strictly inside the grid', ' REACHES A GRID EDGE'));
P('  P2 IDENTIFIED (spec section 4: |t th2 vs 0| >= 1.96 at rho-hat AND the interval strictly inside the grid): %s\n', ternary(PR.ident, 'YES', 'NO'));
% C4: the same profile on synthetic data from the model's own law (0.214, 0.185552, 0.944) plus the P3 residual process (fitted below first)
AR = p3_fit(sgap, pvfrb, n);
nrep = 500; burn = 100; cov = zeros(nrep, 3); idn = false(nrep, 1); rh = NaN(nrep, 1);
s944 = smooth1(pcom, rho_ib);
for r = 1:nrep
    u = ar2_sim(AR.b(1), AR.b(2), AR.sd, n + burn); u = u(burn+1:end);
    ysyn = th_com*pcom + th_ib*s944 - u/100;       % -S_GAP/100 is the gap part of rer (RX-C1), PERCENT to FRACTION
    Q = p2_profile(ysyn, pcom, k2, grid, rho_ib);
    rh(r) = Q.rhohat; idn(r) = Q.ident;
    cov(r, :) = [rho_ib >= Q.lo && rho_ib <= Q.hi, abs(Q.hat.th(1) - th_com) <= 1.96*Q.hat.se(1), abs(Q.hat.th(2) - th_ib) <= 1.96*Q.hat.se(2)];
    if r == 1, Q1 = Q; end
end
c4 = all(cov(1, :));
P('  C4 planted (replication 1 of %d, seed 20261203): rho-hat %.2f, interval [%.2f, %.2f], th1 %+.4f (%.4f), th2 %+.4f (%.4f) -> the three true values inside: %s\n', ...
  nrep, Q1.rhohat, Q1.lo, Q1.hi, Q1.hat.th(1), Q1.hat.se(1), Q1.hat.th(2), Q1.hat.se(2), ternary(c4, 'YES (C4 PASS)', 'NO (C4 FAIL)'));
P('  C4 over %d replications: coverage rho %.2f, th1 %.2f, th2 %.2f (nominal 0.95); identified by the rule in %.2f; rho-hat median %.2f, 5-95%% [%.2f, %.2f]\n', ...
  nrep, mean(cov(:, 1)), mean(cov(:, 2)), mean(cov(:, 3)), mean(idn), median(rh), prctile_(rh, 5), prctile_(rh, 95));
% C4 scopes P2 only (spec sections 6 and 7): a failed planted replication VOIDS P2's verdict either way; E3 and E4 adopt nothing on a void P2
if c4, p2v = ternary(PR.ident, 'IDENTIFIED', 'NOT IDENTIFIED'); else, p2v = 'VOID (C4 FAIL: the planted replication misses a true value; E3/E4 adopt nothing, the split and the speed stay CALIBRATED)'; end
P('  P2 VERDICT: %s\n\n', p2v);

% ================================================================ P3 the gap law's two roots
P('==== P3 the gap law on history: AU_S_GAP = a1*AU_S_GAP(-1) + a2*AU_S_GAP(-2) + e, no constant, the S3 sample (AU_PV_FRB finite at t and t-1)\n');
a10 = fr_rho + sp_rho; a20 = -fr_rho*sp_rho;
P('  compiled pair: a1 %.5f, a2 %.5f (roots %.4f and %.4f)\n', a10, a20, fr_rho, sp_rho);
P('  estimate, n %d (%s..%s): a1 %+.5f (OLS s.e. %.5f), a2 %+.5f (OLS s.e. %.5f), residual sd %.4f\n', AR.n, lab{AR.t(1)}, lab{AR.t(end)}, AR.b(1), AR.se(1), AR.b(2), AR.se(2), AR.sd);
D = AR.b(1)^2 + 4*AR.b(2);
if D >= 0
    r1 = (AR.b(1) + sqrt(D))/2; r2 = (AR.b(1) - sqrt(D))/2; G = [0.5*(1 + AR.b(1)/sqrt(D)); 1/sqrt(D)]; r1se = sqrt(G'*AR.V*G);
    P('  roots real: larger %.4f (delta-method s.e. %.4f; t vs %.3f %+.2f), smaller %.4f\n', r1, r1se, fr_rho, (r1 - fr_rho)/r1se, r2);
else
    P('  roots COMPLEX: %.4f +/- %.4fi (modulus %.4f); no larger root is defined\n', AR.b(1)/2, sqrt(-D)/2, sqrt(-AR.b(2)));
end
d0 = AR.b - [a10; a20]; Fst = (d0'/AR.V*d0)/2; df2 = AR.n - 2; pF = betainc(df2/(df2 + 2*Fst), df2/2, 1);
P('  F test of (a1, a2) against the compiled pair: F(2, %d) = %.3f, p = %.3f\n\n', df2, Fst, pF);

% ================================================================ P4 au_s_tot (non-binding)
P('==== P4 au_s_tot (compiled %g x au_stc_on %g) on history, NON-BINDING (R272: a proxy can set nothing)\n', s_tot, stc_on);
sdg = std(cgap(isfinite(cgap)));
P('  sd of AU_PCOM_L - AU_PCOM_BAR on history: %.4f over %d quarters (max |.| %.2e) -> %s\n', sdg, sum(isfinite(cgap)), max(abs(cgap(isfinite(cgap)))), ternary(sdg == 0, 'UNIDENTIFIED (the regressor is identically zero)', 'NOT identically zero'));
ew = NaN(n, 1); f0 = find(isfinite(pcom), 1); ew(f0) = pcom(f0);
for t = f0+1:n, ew(t) = (1 - lam_pcom)*ew(t-1) + lam_pcom*pcom(t); end
xp = pcom - ew; pr0 = sgap - fr_rho*Lg(sgap, 1); pr0(~isfinite(pvfrb)) = NaN;
k4 = isfinite(pr0) & isfinite(xp) & (1:n)' > f0;
[b4, e4] = ols(pr0(k4), xp(k4)); s4 = sqrt(nw(xp(k4), e4, 8));
P('  PROXY read: pr = AU_S_GAP - %.3f*AU_S_GAP(-1) on pcom - ewma(pcom; %.2f), through the origin, n %d: slope %+.3f (NW s.e. %.3f; t vs 0 %+.2f, t vs -%g %+.2f)\n', ...
  fr_rho, lam_pcom, sum(k4), b4, s4, b4/s4, s_tot*stc_on, (b4 + s_tot*stc_on)/s4);
P('  (the model reads -au_s_tot*(AU_PCOM_L - AU_PCOM_BAR); the proxy slope estimates -au_s_tot. Used only for the disclosure sentence.)\n\n');

P('OE3 PROBE: DONE S1-S3 PASS | DOLS %.4f (t vs anchor %+.2f) | b_tot DOLS %.3f | eta %.3f | P2 %s, rho-hat %.2f | P3 a1 %.4f a2 %.4f | P4 sd %.4f\n', ...
  F.C.b, tA, dols_fit(rer, tot, 1, n, n).b, E.b, ternary(c4, ternary(PR.ident, 'IDENTIFIED (C4 PASS)', 'NOT IDENTIFIED (C4 PASS)'), 'VOID (C4 FAIL)'), PR.rhohat, AR.b(1), AR.b(2), sdg);
P('PROBE OE3-P: DONE\n');
end

% ---------------------------------------------------------------- helpers
function R = xe1_forms(rer, pcom, rd, i0, i1, n)
% XE1's forms A0, A1, B, C on rows i0..i1 (xe_rer_reg.m:23-48, copied; output kept in a struct instead of printed)
ix = (i0:i1)';
for wd = 0:1
    ok = ix(isfinite(rer(ix)) & isfinite(pcom(ix)) & (wd == 0 | isfinite(rd(ix))));
    X = [ones(numel(ok), 1) pcom(ok)]; if wd, X = [X rd(ok)]; end %#ok<AGROW>
    y = rer(ok); [b, e] = ols(y, X); se = sqrt(diag(nw(X, e, 8)));
    de = diff(e); Z = e(1:end-1); Z2 = [Z(2:end) de(1:end-1)]; bb = Z2\de(2:end); ee = de(2:end) - Z2*bb; sb = sqrt(diag((ee'*ee)/(numel(ee)-2)*inv(Z2'*Z2))); %#ok<MINV>
    S = struct('n', numel(ok), 'b', b(2), 'se', se(2), 'r2', 1 - (e'*e)/sum((y-mean(y)).^2), 'ar1', Z\e(2:end), 'adf', bb(1)/sb(1));
    if wd, S.bd = b(3); S.sed = se(3); R.A1 = S; else, R.A0 = S; end
end
t = ix(ix >= 2); ok = t(isfinite(rer(t)) & isfinite(rer(t-1)) & isfinite(pcom(t)) & isfinite(pcom(t-1)) & isfinite(rd(t-1)));
y = rer(ok) - rer(ok-1); X = [ones(numel(ok), 1) rer(ok-1) pcom(ok-1) rd(ok-1) pcom(ok) - pcom(ok-1)];
[b, e] = ols(y, X); V = (e'*e)/(numel(ok) - size(X, 2))*inv(X'*X); se = sqrt(diag(V)); %#ok<MINV>
lr = -b(3)/b(2); G = [0; b(3)/b(2)^2; -1/b(2); 0; 0];
R.B = struct('n', numel(ok), 'corr', b(2), 'tcorr', b(2)/se(2), 'lr', lr, 'lrse', sqrt(G'*V*G));
D = dols_fit(rer, pcom, i0, i1, n); R.C = D;
end
function D = dols_fit(y0, x0, i0, i1, n)
% dynamic OLS with two leads and lags of d(x), NW(8) s.e. (xe_rer_reg.m:45-47)
ix = (i0:i1)'; t = ix(ix >= 4 & ix <= n - 2); dp = [NaN; diff(x0)];
ok = t(isfinite(y0(t)) & isfinite(x0(t)) & isfinite(dp(t-2)) & isfinite(dp(t-1)) & isfinite(dp(t)) & isfinite(dp(t+1)) & isfinite(dp(t+2)));
X = [ones(numel(ok), 1) x0(ok) dp(ok-2) dp(ok-1) dp(ok) dp(ok+1) dp(ok+2)]; [b, e] = ols(y0(ok), X); se = sqrt(diag(nw(X, e, 8)));
D = struct('n', numel(ok), 'b', b(2), 'se', se(2));
end
function L = lev_fit(y0, x0, i0, i1)
ix = (i0:i1)'; ok = ix(isfinite(y0(ix)) & isfinite(x0(ix)));
X = [ones(numel(ok), 1) x0(ok)]; [b, e] = ols(y0(ok), X); se = sqrt(diag(nw(X, e, 8)));
L = struct('n', numel(ok), 'b', b(2), 'se', se(2));
end
function PR = p2_profile(y, pcom, k, grid, rho0)
% the SSR profile over rho; NW(8) inference at rho0 and at rho-hat; the LR interval
nk = sum(k); PR.ssr = NaN(numel(grid), 1);
for j = 1:numel(grid)
    s = smooth1(pcom, grid(j)); X = [ones(nk, 1) pcom(k) s(k)]; [~, e] = ols(y(k), X); PR.ssr(j) = e'*e;
end
PR.lr = nk*log(PR.ssr/min(PR.ssr)); [~, jh] = min(PR.ssr); PR.rhohat = grid(jh);
inset = grid(PR.lr <= 3.841); PR.lo = min(inset); PR.hi = max(inset); PR.inside = PR.lo > grid(1) && PR.hi < grid(end);
PR.at = th_at(y, pcom, k, rho0); PR.hat = th_at(y, pcom, k, PR.rhohat);
PR.ident = abs(PR.hat.th(2)/PR.hat.se(2)) >= 1.96 && PR.inside;
end
function T = th_at(y, pcom, k, rho)
s = smooth1(pcom, rho); nk = sum(k); X = [ones(nk, 1) pcom(k) s(k)]; [b, e] = ols(y(k), X); V = nw(X, e, 8);
gs = [0; 1; 1]; T = struct('th', b(2:3), 'se', sqrt(diag(V(2:3, 2:3))), 'sum', b(2) + b(3), 'sumse', sqrt(gs'*V*gs));
end
function s = smooth1(x, rho)
% s(t) = rho*s(t-1) + (1-rho)*x(t), initialised at the first finite value (the convention of sbar_two_part.m:21-22)
s = NaN(size(x)); f = find(isfinite(x), 1); s(f) = x(f);
for t = f+1:numel(x), s(t) = rho*s(t-1) + (1 - rho)*x(t); end
end
function AR = p3_fit(g, pvfrb, n)
t = (3:n)'; t = t(isfinite(g(t)) & isfinite(g(t-1)) & isfinite(g(t-2)) & isfinite(pvfrb(t)) & isfinite(pvfrb(t-1)));
X = [g(t-1) g(t-2)]; [b, e] = ols(g(t), X); s2 = (e'*e)/(numel(t) - 2);
AR = struct('t', t, 'n', numel(t), 'b', b, 'V', s2*inv(X'*X), 'sd', sqrt(s2)); AR.se = sqrt(diag(AR.V)); %#ok<MINV>
end
function u = ar2_sim(a1, a2, sd, T)
u = zeros(T, 1); z = sd*randn(T, 1);
for t = 3:T, u(t) = a1*u(t-1) + a2*u(t-2) + z(t); end
end
function cv = mk_cv(T, lvl)
% MacKinnon (2010) Table 2, N = 2 (one regressor in the cointegrating relation), constant, no trend. Checked 2026-12-03 against the
% table as transcribed in statsmodels tsa/adfvalues.py tau_c_2010: the 1 % b2 is -33.527 (the build had typed -22.527; finding OE3 build 1b).
if lvl == 5, b = [-3.33613 -6.1101 -6.823]; else, b = [-3.89644 -10.9519 -33.527]; end
cv = b(1) + b(2)/T + b(3)/T^2;
end
function cv = eg_sim_cv(T, nrep)
% simulated Engle-Granger critical values [1 % 5 %] for EXACTLY the test xe1_forms computes (xe_rer_reg.m's form): y and x independent
% driftless Gaussian random walks of length T, levels OLS of y on [1 x], then the ADF(1) t on the residual e: de(t) on [e(t-1) de(t-1)], no
% constant. A private RandStream, so the global stream that C4 draws from (rng 20261203) is not disturbed.
rs = RandStream('mt19937ar', 'Seed', 1227);
tv = NaN(nrep, 1);
for r = 1:nrep
    z = cumsum(randn(rs, T, 2)); X = [ones(T, 1) z(:, 2)]; e = z(:, 1) - X*(X\z(:, 1));
    de = diff(e); Z = e(1:end-1); Z2 = [Z(2:end) de(1:end-1)]; bb = Z2\de(2:end); ee = de(2:end) - Z2*bb;
    sb = sqrt(diag((ee'*ee)/(numel(ee)-2)*inv(Z2'*Z2))); tv(r) = bb(1)/sb(1); %#ok<MINV>
end
tv = sort(tv); cv = [tv(ceil(0.01*nrep)) tv(ceil(0.05*nrep))];
end
function [b, e] = ols(y, X), b = X\y; e = y - X*b; end
function V = nw(X, e, L)
% Newey-West covariance of OLS coefficients (xe_rer_reg.m:52-57, copied)
k = size(X, 2); T = size(X, 1); u = X.*e; S = (u'*u);
for l = 1:L, w = 1 - l/(L+1); Gm = u(l+1:end, :)'*u(1:end-l, :); S = S + w*(Gm + Gm'); end
Q = inv(X'*X); V = Q*S*Q*T/(T-k); %#ok<MINV>
end
function q = prctile_(x, p), x = sort(x(isfinite(x))); q = x(max(1, min(numel(x), round(p/100*numel(x))))); end
function stopf(fid, msg), say(fid, 'OE3 PROBE: STOP %s\n', msg); error('oe3_probe:selfcheck', '%s', msg); end
function say(fid, varargin), fprintf(1, varargin{:}); fprintf(fid, varargin{:}); end
function v = one_value(PJ, nm), j = find(strcmp({PJ.name}, nm)); assert(numel(j) == 1, 'oe3_probe: parameter %s found %d times in the model object', nm, numel(j)); v = PJ(j).value; end
function v = Lg(x, k), v = [nan(k, 1); x(1:end-k)]; end
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
