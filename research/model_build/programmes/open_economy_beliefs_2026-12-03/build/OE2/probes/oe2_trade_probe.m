function oe2_trade_probe()
% oe2_trade_probe -- PROGRAMME OB, ROW OE2 (register 1.-1238; specs/OE2_SPEC.md section 4): the trade elasticities and the import pass-through,
% read in each block's OWN frame. READS ONLY: nothing under auspac/ is written; dbase_updated.mat is read in place with load() (read-only; fix
% round 2026-12-03: no temporary copy in the system temp directory).
%   CWD = the WORKSPACE's auspac/blocks (~/AUSPAC_devws/auspac/blocks, synced from the live tree). No Dynare call, no model solve.
%     cd ~/AUSPAC_devws/auspac/blocks && matlab -batch "addpath('<this folder>'); oe2_trade_probe"
%   Writes <programme>/evidence/OE2_P1_estimates.txt (OE2_EVIDENCE_DIR overrides the folder): one `key = value` line per statistic, every
%   self-check as `SELFCHECK <name>: PASS|FAIL`, comment lines start with '#'. Last line: OE2 PROBE: DONE
%   ENV: OE2_EVIDENCE_DIR (output folder), OE2_OE1_FILE (OE1's probe output; default <evidence>/OE1_probe.txt), OE2_SIM_DRAWS (critical-value
%        draws, default 5000).
% Parts (spec section 4). EXPORTS E1 self-check (exports.m:13-23, :100-108), E2 the world-demand elasticity free, E3 to 2019Q4, E4 dynamic OLS,
%   E5 residual unit-root tests. IMPORTS I1 self-check (imports.m:21-31, :184-213), I2 the two price slopes free (forms s and c), I3 one composite
%   gap, I4 residual unit-root tests, I5 the speeds re-fitted on I2's gap. PASS-THROUGH T1 self-check (prices.m:2360-2395, df_ols), T2 dynamic OLS
%   of the long-run pass-through, T3 the short run re-fitted at T2's weight, T4 Engle-Granger in forms (n) and (p) with the controls.
% Every critical value is SIMULATED here for the test as run (random-walk null, the same deterministic terms, sample length and lag rule).
%   MacKinnon's response surface is not typed: it has no entry for the 2020-21 dummies, the step or the kinked trend; for form (n) the
%   simulated value is the MacKinnon case (two variables, constant) to simulation error.
% Newey-West: lag 8 with Bartlett weights 1 - l/9 for every NEW statistic (exports.m:107); each SELF-CHECK uses its block's own convention
%   (exports NW(8), imports classical, prices df_ols NW(4)).
here = fileparts(mfilename('fullpath')); prog = fullfile(here, '..', '..', '..');
evdir = getenv('OE2_EVIDENCE_DIR'); if isempty(evdir), evdir = fullfile(prog, 'evidence'); end
if ~isfolder(evdir), mkdir(evdir); end
assert(isfile(fullfile(pwd, 'exports.m')) && isfile(fullfile(pwd, 'imports.m')) && isfile(fullfile(pwd, 'prices.m')), ...
    'oe2_trade_probe: run with CWD = the workspace auspac/blocks (exports.m, imports.m, prices.m not found in %s)', pwd);
aus = fileparts(pwd);
outf = fullfile(evdir, 'OE2_P1_estimates.txt'); fid = fopen(outf, 'w'); assert(fid > 0, 'oe2_trade_probe: cannot write %s', outf);
fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
K = @(key, val) kv(fid, key, val); C = @(varargin) cm(fid, sprintf(varargin{:}));
ndraw = str2double(getenv('OE2_SIM_DRAWS')); if ~isfinite(ndraw), ndraw = 5000; end
seed_rng(20261203);

% ---------------------------------------------------------------- the frame: the warm dbase, the compiled record's parameters
src = fullfile(aus, 'data', 'dbase_updated.mat'); S = load(src);   % load() reads only; the workspace file is never written here
nmz = S.NAMES__; if ischar(nmz), nmz = cellstr(nmz); end
nmz = cellfun(@strtrim, nmz(:), 'UniformOutput', false); DATA = S.DATA__; n = size(DATA, 1); init = strtrim(char(S.INIT__));
g = @(name) col(DATA, nmz, name);
J = jsondecode(fileread(fullfile(aus, 'aux', 'auspac_model_object.json'))); PJ = J.param; if iscell(PJ), PJ = [PJ{:}]; end
pv = @(name) pget(PJ, name);
JP = jsondecode(fileread(fullfile(aus, 'ported', 'model_object.json'))); PP = JP.param; if iscell(PP), PP = [PP{:}]; end
pp = @(name) pget(PP, name);
[st0, mf] = system(sprintf('python3 "%s" --check', fullfile(aus, 'aux', 'model_facts.py')));
q1 = sscanf(init, '%dQ%d'); kk = q1(1)*4 + q1(2) - 1 + (0:n-1)';
idx = @(s) find(kk == str2double(s(1:4))*4 + str2double(s(6)) - 1, 1);
lab = @(i) sprintf('%dQ%d', floor(kk(i)/4), mod(kk(i), 4) + 1);
L = @(v) [NaN; v(1:end-1)];
C('OE2 PROBE  run %s', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
C('CWD %s', pwd);
C('dbase_updated.mat %s..%s (%d quarters, %d series); parameters from %s', init, lab(n), n, numel(nmz), fullfile(aus, 'aux', 'auspac_model_object.json'));
C('model_facts --check (status %d): %s', st0, strtrim(strrep(mf, newline, ' | ')));
C('critical values: %d draws per test, seed 20261203', ndraw);
K('draws', ndraw); K('launch_date', lab(n));

% ================================================================ EXPORTS (exports.m:13-23, :100-108)
okx = isfinite(g('AU_X_NR')) & isfinite(g('AU_WDR_L')) & isfinite(g('AU_S_GAP')) & isfinite(g('AU_YHAT_US')) & isfinite(g('AU_QNM_CYC')) ...
    & isfinite(g('AU_QM_TREND')) & isfinite(g('AU_ELS_L')) & isfinite(g('AU_RER_PQ_GAP'));
fx = find(okx); xi1 = max(fx(1), idx('1995Q1')); xi2 = fx(end); xr = (xi1:xi2)';
xtr = (kk - 1995*4)/100;                                   % AU_XNR_TR, exports.m:16-17 (quarters since 1995Q1 over 100)
xy = log(g('AU_X_NR')) - pv('au_xnr_wdr')*g('AU_WDR_L'); rer = g('AU_RER_PQ_GAP');
assert(all(isfinite(xy(xr))) && all(isfinite(rer(xr))), 'oe2_trade_probe E1: a non-finite input inside the export range');
dmy = @(rows) dummies(kk(rows));
C(' '); C('=== EXPORTS: the block frame, %s..%s (%d quarters) ===', lab(xi1), lab(xi2), numel(xr));
% ---- E1 self-check
XE1 = [ones(numel(xr), 1), rer(xr), xtr(xr), dmy(xr)]; [b1, se1, e1] = ols_nw(xy(xr), XE1, 8);
[tg_rep, nx_rep] = rep_num(fullfile(pwd, 'exports_block_report.txt'), 'au_xnr_gamma\s*=\s*[-+0-9.]+\s*<- ESTIMATED \(ROW XT: the competitiveness level, NW t ([-+0-9.]+), (\d+) obs');
tt_rep = rep_num(fullfile(pwd, 'exports_block_report.txt'), 'au_xnr_tau\s*=\s*[-+0-9.]+\s*<- ESTIMATED \(ROW XT: the share trend per 100 quarters on AU_XNR_TR, NW t ([-+0-9.]+);');
okE1 = abs(b1(1) - pv('au_exp_tar_const')) < 1e-8 && abs(b1(2) - pv('au_xnr_gamma')) < 1e-8 && abs(b1(3) - pv('au_xnr_tau')) < 1e-8 ...
    && abs(b1(2)/se1(2) - tg_rep) < 0.0051 && abs(b1(3)/se1(3) - tt_rep) < 0.0051 && numel(xr) == nx_rep;
C('E1 c %+.10f (record %+.10f), gamma %+.10f (record %+.10f) NW t %.2f (report %.2f), tau %+.10f (record %+.10f) NW t %.2f (report %.2f), n %d (report %d)', ...
  b1(1), pv('au_exp_tar_const'), b1(2), pv('au_xnr_gamma'), b1(2)/se1(2), tg_rep, b1(3), pv('au_xnr_tau'), b1(3)/se1(3), tt_rep, numel(xr), nx_rep);
selfcheck(fid, 'E1', okE1);
K('E1_c', b1(1)); K('E1_gamma', b1(2)); K('E1_gamma_se', se1(2)); K('E1_gamma_t', b1(2)/se1(2)); K('E1_tau', b1(3)); K('E1_tau_se', se1(3)); K('E1_tau_t', b1(3)/se1(3)); K('E1_n', numel(xr));
K('E1_first', lab(xi1)); K('E1_last', lab(xi2));
% ---- the launch values the launch-neutral constant needs (spec section 3): last history quarter and the 12-quarter launch window. DATA READS,
%      written whatever E1 says (fix round 2026-12-03, build finding 2): run D1's control and D3 need them even when E1 voids OE2.X
w12 = (n-11:n)';
K('launch_AU_RER_PQ_GAP', rer(n)); K('win12_AU_RER_PQ_GAP', mean(rer(w12))); K('mean_AU_RER_PQ_GAP', mean(rer(xr)));
K('launch_AU_XNR_TR', xtr(n)); K('win12_AU_XNR_TR', mean(xtr(w12)));
C('launch %s: AU_RER_PQ_GAP %+.4f (12-quarter window mean %+.4f, sample mean %+.4f); AU_XNR_TR %.4f (window mean %.4f)', lab(n), rer(n), mean(rer(w12)), mean(rer(xr)), xtr(n), mean(xtr(w12)));
if okE1
    % ---- E2: the world-demand elasticity free
    lx = log(g('AU_X_NR')); wdr = g('AU_WDR_L');
    XE2 = [ones(numel(xr), 1), wdr(xr), rer(xr), xtr(xr), dmy(xr)]; [b2, se2] = ols_nw(lx(xr), XE2, 8);
    cw = corr_rows(wdr, xtr, xr);
    K('E2_bwdr', b2(2)); K('E2_bwdr_se', se2(2)); K('E2_bwdr_t1', (b2(2) - 1)/se2(2)); K('E2_gamma', b2(3)); K('E2_corr_wdr_tr', cw);
    C('E2 free world-demand elasticity %+.4f (NW s.e. %.4f; t against 1: %+.2f), gamma beside it %+.4f; corr(AU_WDR_L, AU_XNR_TR) %.4f -- a READ (growth neutrality imposes 1)', ...
      b2(2), se2(2), (b2(2) - 1)/se2(2), b2(3), cw);
    % ---- E3: to 2019Q4, no dummies
    xr3 = (xi1:idx('2019Q4'))'; XE3 = [ones(numel(xr3), 1), rer(xr3), xtr(xr3)]; [b3, se3, e3] = ols_nw(xy(xr3), XE3, 8);
    gref = pp('gamma_x')/(1 - pp('w_x_res'));
    K('E3_gamma', b3(2)); K('E3_gamma_se', se3(2)); K('E3_gamma_t0', b3(2)/se3(2)); K('E3_gamma_t_rec', (b3(2) - pv('au_xnr_gamma'))/se3(2));
    K('E3_ref', gref); K('E3_gamma_t_ref', (b3(2) - gref)/se3(2)); K('E3_tau', b3(3)); K('E3_tau_t', b3(3)/se3(3)); K('E3_n', numel(xr3));
    C('E3 %s..2019Q4, no dummies: gamma %+.4f (NW t %.2f; against the record %.4f: %+.2f; against the re-expressed reference %.4f: %+.2f), tau %+.4f (t %.2f), n %d', ...
      lab(xi1), b3(2), b3(2)/se3(2), pv('au_xnr_gamma'), (b3(2) - pv('au_xnr_gamma'))/se3(2), gref, (b3(2) - gref)/se3(2), b3(3), b3(3)/se3(3), numel(xr3));
    % ---- E4: dynamic OLS, leads and lags -2..+2 of the change in AU_RER_PQ_GAP (the sample loses the quarters a lead or lag cannot reach)
    LL = leadlag(rer, 2); xr4 = xr(all(isfinite(LL(xr, :)), 2)); D4 = dmy(xr4);
    XE4 = [ones(numel(xr4), 1), rer(xr4), xtr(xr4), D4, LL(xr4, :)]; [b4, se4] = ols_nw(xy(xr4), XE4, 8);
    K('E4_c', b4(1)); K('E4_gamma', b4(2)); K('E4_gamma_se', se4(2)); K('E4_gamma_t0', b4(2)/se4(2)); K('E4_gamma_t_rec', (b4(2) - pv('au_xnr_gamma'))/se4(2));
    K('E4_tau', b4(3)); K('E4_tau_se', se4(3)); K('E4_tau_t', b4(3)/se4(3)); K('E4_n', numel(xr4)); K('E4_first', lab(xr4(1))); K('E4_last', lab(xr4(end)));
    C('E4 dynamic OLS %s..%s: c %+.6f, gamma %+.6f (NW s.e. %.4f, t %.2f; t against the record %.6f: %+.2f), tau %+.6f (t %.2f), n %d', lab(xr4(1)), lab(xr4(end)), ...
      b4(1), b4(2), se4(2), b4(2)/se4(2), pv('au_xnr_gamma'), (b4(2) - pv('au_xnr_gamma'))/se4(2), b4(3), b4(3)/se4(3), numel(xr4));
    % ---- E5: residual unit-root tests (Engle-Granger, ADF with a constant, lags by BIC up to 4), simulated critical values
    [a1, p1] = adf_bic(e1, 4); [c5, c10] = sim_cv([ones(numel(xr), 1), xtr(xr), dmy(xr)], 1, 4, ndraw);
    putadf(K, C, 'E5_E1', a1, p1, c5, c10, sprintf('E1 residual (one stochastic regressor; constant, trend, %d dummies; T %d)', size(dmy(xr), 2), numel(xr)));
    [a3, p3] = adf_bic(e3, 4); [c5, c10] = sim_cv([ones(numel(xr3), 1), xtr(xr3)], 1, 4, ndraw);
    putadf(K, C, 'E5_E3', a3, p3, c5, c10, sprintf('E3 residual (one stochastic regressor; constant, trend; T %d)', numel(xr3)));
end

% ================================================================ IMPORTS (imports.m:21-31, :184-213)
lm = log(g('AU_M')); iad = g('AU_IAD_L'); yhd = g('AU_YHAT_NM_DEM');
ne = (g('AU_P_M_NE_L') + g('AU_P_STAR_L') - g('AU_P_QNM_L'))/100;   % imports.m:22
en = (g('AU_P_M_E_L')  + g('AU_P_STAR_L') - g('AU_P_QNM_L'))/100;   % imports.m:23
okm = isfinite(g('AU_M')) & isfinite(iad) & isfinite(g('AU_P_M_NE_L')) & isfinite(g('AU_P_M_E_L')) & isfinite(g('AU_P_QNM_L')) ...
    & isfinite(g('AU_Y_GAP')) & isfinite(yhd);
fm = find(okm); mi1 = max(fm(1), idx('1995Q1')); mi2 = fm(end);
mo = g('AU_M_O'); chi = pv('chi_m_cyc_w');
% the rows dyn_ols wrote: the block range where the dbase target is finite (the range less its first quarter, 1995Q2 on the record)
Lyhd = L(yhd); mr = (mi1:mi2)';
mr = mr(isfinite(mo(mr)) & isfinite(ne(mr)) & isfinite(en(mr)) & isfinite(lm(mr)) & isfinite(iad(mr)) & isfinite(Lyhd(mr)));
assert(all(diff(mr) == 1), 'oe2_trade_probe I1: the import target rows are not contiguous');
C(' '); C('=== IMPORTS: the block frame, range %s..%s; target rows %s..%s (%d) ===', lab(mi1), lab(mi2), lab(mr(1)), lab(mr(end)), numel(mr));
core = iad*pv('au_m_abs') + chi*L(yhd);
% ---- I1 self-check: the constant at the imposed slopes, the dbase target, and row E1-m's speeds
zc = lm - core - pv('au_gamma_m_ne_w')*ne - pv('au_gamma_m_e_w')*en; c1 = mean(zc(mr));
tgt_rec = c1 + core + pv('au_gamma_m_ne_w')*ne + pv('au_gamma_m_e_w')*en; dmo = max(abs(tgt_rec(mr) - mo(mr)));
gm = pv('au_g_m')/100; port = [pp('b0_m_ne'); pp('b1_m_ne')];
[sp, spt, spT, spj, spjt] = e1m_speeds(lm, iad, g('AU_G_IAD'), mo, gm, (mi1:mi2)', port);
[te_rep, Te_rep] = rep_num(fullfile(pwd, 'imports_block_report.txt'), 'au_ecm_pac_m\s*=\s*[-+0-9.]+\s*<- ESTIMATED \(ROW E1-m, R89: OLS in the equation''s form[^,]*, t ([-+0-9.]+), T (\d+)');
tl_rep = rep_num(fullfile(pwd, 'imports_block_report.txt'), 'au_m_pac_L1\s*=\s*[-+0-9.]+\s*<- ESTIMATED \(ROW E1-m, R89: OLS in the equation''s form[^,]*, t ([-+0-9.]+), T (\d+)');
okI1 = abs(c1 - pv('au_imp_tar_const')) < 1e-8 && dmo < 1e-8 && abs(sp(1) - pv('au_ecm_pac_m')) < 1e-8 && abs(sp(2) - pv('au_m_pac_L1')) < 1e-8 ...
    && abs(spt(1) - te_rep) < 0.0051 && abs(spt(2) - tl_rep) < 0.0051 && spT == Te_rep;
C('I1 constant %+.10f (record %+.10f), max |target - dbase AU_M_O| %.2e; speeds %.10f (t %.2f, report %.2f) / %.10f (t %.2f, report %.2f), T %d (report %d) [joint OLS %.6f (t %.2f) / %.6f (t %.2f)]', ...
  c1, pv('au_imp_tar_const'), dmo, sp(1), spt(1), te_rep, sp(2), spt(2), tl_rep, spT, Te_rep, spj(1), spjt(1), spj(2), spjt(2));
selfcheck(fid, 'I1', okI1);
K('I1_const', c1); K('I1_ecm', sp(1)); K('I1_ecm_t', spt(1)); K('I1_lag', sp(2)); K('I1_lag_t', spt(2)); K('I1_T', spT); K('I1_n', numel(mr));
K('I1_first', lab(mr(1))); K('I1_last', lab(mr(end)));
K('rec_au_gamma_m_ne_w', pv('au_gamma_m_ne_w')); K('rec_au_gamma_m_e_w', pv('au_gamma_m_e_w')); K('rec_au_imp_tar_const', pv('au_imp_tar_const'));
K('rec_au_wm_ne', pv('au_wm_ne')); K('rec_au_wm_e', pv('au_wm_e'));
% ---- form (c)'s step date: OE1's probe output, never a default (spec section 4 I2)
oe1f = getenv('OE2_OE1_FILE'); if isempty(oe1f), oe1f = fullfile(evdir, 'OE1_probe.txt'); end
[bdate, bsrc] = oe1_date(oe1f);
okDate = ~isempty(bdate) && ~isempty(idx(bdate)) && idx(bdate) > mr(1) && idx(bdate) <= mr(end);
selfcheck(fid, 'OE1_date', okDate);
if okDate, K('OE1_break_date', bdate); C('form (c): the step from %s (%s, %s)', bdate, bsrc, oe1f);
else, C('form (c) VOID: no break date read from %s (%s); rule M3 can take form (s) only', oe1f, bsrc); end
% ---- launch values for the launch-neutral constant: DATA READS, written whatever I1 says (fix round 2026-12-03, build finding 2)
w12 = (n-11:n)';
K('launch_AU_RPM_NE_GAP', ne(n)); K('win12_AU_RPM_NE_GAP', mean(ne(w12))); K('mean_AU_RPM_NE_GAP', mean(ne(mr)));
K('launch_AU_RPM_E_GAP', en(n));  K('win12_AU_RPM_E_GAP', mean(en(w12)));  K('mean_AU_RPM_E_GAP', mean(en(mr)));
C('launch %s: AU_RPM_NE_GAP %+.4f (window mean %+.4f, sample mean %+.4f); AU_RPM_E_GAP %+.4f (window mean %+.4f, sample mean %+.4f)', lab(n), ne(n), mean(ne(w12)), mean(ne(mr)), en(n), mean(en(w12)), mean(en(mr)));
if okI1
    yI = lm - iad - chi*L(yhd);                 % au_m_abs = 1 kept (register 1.-78)
    w = pv('au_wm_ne'); cmp = w*ne + (1 - w)*en;
    K('I3_corr_ne_e', corr_rows(ne, en, mr)); C('corr(AU_RPM_NE_GAP, AU_RPM_E_GAP) on the target rows %.4f', corr_rows(ne, en, mr));
    stp = zeros(n, 1); if okDate, stp(idx(bdate):end) = 1; end
    if okDate
        % ---- OE1's in-block date assert, REPLICATED (build/OE1/apply_OE1c.py NEW_P1; fix round 2026-12-03, build finding 1). Stacked with OE2.M in
        %      form (c), imports.m sets OE2.M's ESTIMATED slopes (port_m, set_param_value) BEFORE PASS 1, where OE1's assert re-searches the step date
        %      at the slopes in place; a W1 pilot ABORTS there if those slopes move the least-squares date. The control: at the IMPOSED slopes the
        %      replica must return OE1's own date, else the pre-read is VOID (oe2_devset.py reads both).
        ro = (mi1+1:mi2)'; y0 = yI - pv('au_gamma_m_ne_w')*ne - pv('au_gamma_m_e_w')*en; ro = ro(isfinite(y0(ro)));
        assert(numel(ro) > 60 && all(diff(ro) == 1), 'oe2_trade_probe: the OE1 date-assert rows are not one contiguous block');
        i0 = ls_step_date(y0, ro); K('OE1_lsdate_imposed', lab(i0));
        C('OE1 in-block date assert replicated at the IMPOSED slopes, rows %s..%s: least-squares date %s (OE1''s date %s; equal or the pre-read is VOID)', lab(ro(1)), lab(ro(end)), lab(i0), bdate);
    end
    forms = {'s', 'primary: the target rows with one dummy per quarter 2020Q1-2021Q4, the shipped target form'};
    if okDate, forms(end+1, :) = {'c', sprintf('primary, plus the 0/1 step from %s (OE1 form c)', bdate)}; end
    r19 = mr(mr <= idx('2019Q4'));
    for f = 1:size(forms, 1)
        F = forms{f, 1}; rows = mr; Dm = dmy(rows); extra = zeros(numel(rows), 0); if strcmp(F, 'c'), extra = stp(rows); end
        % ---- I2: the two slopes free
        X2 = [ones(numel(rows), 1), ne(rows), en(rows), extra, Dm]; [b, se, e, V] = ols_nw(yI(rows), X2, 8);
        pre = ['I2' F '_']; tag = forms{f, 2};
        K([pre 'const'], b(1)); K([pre 'bne'], b(2)); K([pre 'bne_se'], se(2)); K([pre 'bne_t0'], b(2)/se(2)); K([pre 'bne_trec'], (b(2) - pv('au_gamma_m_ne_w'))/se(2));
        K([pre 'be'], b(3)); K([pre 'be_se'], se(3)); K([pre 'be_t0'], b(3)/se(3)); K([pre 'be_trec'], (b(3) - pv('au_gamma_m_e_w'))/se(3)); K([pre 'cov_ne_e'], V(2, 3)); K([pre 'n'], numel(rows));
        if strcmp(F, 'c')
            K([pre 'step'], b(4)); K([pre 'step_t'], b(4)/se(4));
            iC = ls_step_date(yI - b(2)*ne - b(3)*en, ro); K('I2c_lsdate', lab(iC));
            C('I2(c) OE1''s in-block date assert at these two slopes: least-squares date %s (OE1''s %s): %s', lab(iC), bdate, ...
              ifc(iC == idx(bdate), 'HOLDS', 'MOVES -- a W1 pilot stacking OE1 (c) with these slopes ABORTS at that assert'));
        end
        C('I2(%s) %s: const %+.6f, non-energy %+.4f (NW s.e. %.4f, t %.2f; against %.4f: %+.2f), energy %+.4f (NW s.e. %.4f, t %.2f; against %.4f: %+.2f)%s, n %d', F, tag, b(1), ...
          b(2), se(2), b(2)/se(2), pv('au_gamma_m_ne_w'), (b(2) - pv('au_gamma_m_ne_w'))/se(2), b(3), se(3), b(3)/se(3), pv('au_gamma_m_e_w'), (b(3) - pv('au_gamma_m_e_w'))/se(3), ...
          ifc(strcmp(F, 'c'), sprintf(', step %+.4f (t %.2f)', b(end - size(Dm, 2)), b(end - size(Dm, 2))/se(end - size(Dm, 2))), ''), numel(rows));
        % ---- I4: its residual (dummy quarters kept)
        [a, p] = adf_bic(e, 4); [c5, c10] = sim_cv([ones(numel(rows), 1), extra, Dm], 2, 4, ndraw);
        putadf(K, C, ['I4' F], a, p, c5, c10, sprintf('I2(%s) residual (two stochastic regressors; constant%s, %d dummies; T %d)', F, ifc(strcmp(F, 'c'), ', step', ''), size(Dm, 2), numel(rows)));
        % ---- I5: row E1-m's speeds on the gap implied by I2's slopes and constant (the dummies stay out of the target)
        tg = b(1) + iad + b(2)*ne + b(3)*en + chi*L(yhd); if strcmp(F, 'c'), tg = tg + b(4)*stp; end
        tgr = nan(n, 1); tgr(rows) = tg(rows);
        [s5, t5, T5] = e1m_speeds(lm, iad, g('AU_G_IAD'), tgr, gm, (mi1:mi2)', port);
        K(['I5' F '_ecm'], s5(1)); K(['I5' F '_ecm_t'], t5(1)); K(['I5' F '_lag'], s5(2)); K(['I5' F '_lag_t'], t5(2)); K(['I5' F '_T'], T5);
        C('I5(%s) row E1-m on that gap: EC %.4f (t %.2f), lag %.4f (t %.2f), T %d (reported; the pilot re-fits)', F, s5(1), t5(1), s5(2), t5(2), T5);
        % ---- I3: one composite gap at au_wm_ne
        X3 = [ones(numel(rows), 1), cmp(rows), extra, Dm]; [b3c, se3c, e3c] = ols_nw(yI(rows), X3, 8);
        K(['I3' F '_const'], b3c(1)); K(['I3' F '_bc'], b3c(2)); K(['I3' F '_bc_se'], se3c(2)); K(['I3' F '_bc_t0'], b3c(2)/se3c(2));
        K(['I3' F '_bc_trec'], (b3c(2) - pv('au_gamma_m_ne_w')/w)/se3c(2)); K(['I3' F '_n'], numel(rows));
        C('I3(%s) composite gap (weight %.4f): slope %+.4f (NW s.e. %.4f, t %.2f; against the reference non-energy elasticity %.4f: %+.2f) -> au_gamma_m_ne_w %+.4f, au_gamma_m_e_w %+.4f', F, w, ...
          b3c(2), se3c(2), b3c(2)/se3c(2), pv('au_gamma_m_ne_w')/w, (b3c(2) - pv('au_gamma_m_ne_w')/w)/se3c(2), b3c(2)*w, b3c(2)*(1 - w));
        [a, p] = adf_bic(e3c, 4); [c5, c10] = sim_cv([ones(numel(rows), 1), extra, Dm], 1, 4, ndraw);
        putadf(K, C, ['I4' F '3'], a, p, c5, c10, sprintf('I3(%s) residual (one stochastic regressor; T %d)', F, numel(rows)));
        if strcmp(F, 'c')
            iC3 = ls_step_date(yI - b3c(2)*cmp, ro); K('I3c_lsdate', lab(iC3));
            C('I3(c) OE1''s in-block date assert at the composite slope: least-squares date %s (OE1''s %s): %s', lab(iC3), bdate, ...
              ifc(iC3 == idx(bdate), 'HOLDS', 'MOVES -- a W1 pilot stacking OE1 (c) with this slope ABORTS at that assert'));
        end
    end
    % ---- robustness: to 2019Q4, no dummies, form (s) -- reported, never the sample of record (register 1.-1236 D11)
    X2r = [ones(numel(r19), 1), ne(r19), en(r19)]; [br, ser, er] = ols_nw(yI(r19), X2r, 8);
    K('I2r_const', br(1)); K('I2r_bne', br(2)); K('I2r_bne_t0', br(2)/ser(2)); K('I2r_be', br(3)); K('I2r_be_t0', br(3)/ser(3)); K('I2r_n', numel(r19));
    C('I2(s) robustness %s..2019Q4, no dummies: non-energy %+.4f (t %.2f), energy %+.4f (t %.2f), n %d -- a READ', lab(r19(1)), br(2), br(2)/ser(2), br(3), br(3)/ser(3), numel(r19));
    [a, p] = adf_bic(er, 4); [c5, c10] = sim_cv(ones(numel(r19), 1), 2, 4, ndraw);
    putadf(K, C, 'I4r', a, p, c5, c10, sprintf('I2(s) to 2019Q4 residual (two stochastic regressors; constant; T %d)', numel(r19)));
    % ---- control: the shipped gap at the imposed slopes (DESIGN.md: ADF -2.52 against -2.86 on the full sample)
    gship = mo - lm; [a, p] = adf_bic(gship(mr), 4); [c5, c10] = sim_cv(ones(numel(mr), 1), 0, 4, ndraw);
    putadf(K, C, 'I4ship', a, p, c5, c10, sprintf('the SHIPPED gap AU_M_O - log AU_M at the imposed slopes (a control; T %d)', numel(mr)));
    K('I4ship_adf1', adf_t(gship(mr), 1)); K('I4ship_adf4', adf_t(gship(mr), 4));
    C('   control: ADF(1) %.2f, ADF(4) %.2f on the shipped gap (DESIGN.md records -2.52 against -2.86)', adf_t(gship(mr), 1), adf_t(gship(mr), 4));
end

% ================================================================ PASS-THROUGH (prices.m:2360-2395, ROW DF / ROW PMT)
piss = pv('au_piss_au'); T = piss + g('AU_PITAR_DEV'); dq = [NaN; 100*diff(log(g('AU_PQ_NM')))]; psl = g('AU_P_STAR_L');
yv = g('AU_PI_M_NE'); pcm = g('AU_PCM_AUD_L'); gap = L(g('AU_P_M_NE_STAR_L') - psl - g('AU_P_M_NE_L'));
trn = (1:n)'; kq = idx('2011Q3'); assert(~isempty(kq), 'oe2_trade_probe T1: 2011Q3 is not in the dbase');
tq = (max(idx('1994Q1'), 3):n)';
C(' '); C('=== PASS-THROUGH: the prices block frame (df_ols, NW(4)), candidate rows from %s ===', lab(tq(1)));
X1 = [L(yv) - T, dq - T, [NaN; diff(pcm)], gap, L(trn), L(min(trn, kq)), ones(n, 1)];
[bt1, st1, nt1, ft1, lt1] = dfo_ols(yv - T, X1, tq, 4);
X0 = [L(yv) - T, dq - T, [NaN; diff(pcm)], gap, ones(n, 1)]; [bt0, st0b] = dfo_ols(yv - T, X0, tq, 4);
pr = fullfile(pwd, 'prices_block_report.txt'); nmT = {'au_pmne_rho', 'au_pmne_alpha', 'au_pmne_sr', 'au_pmne_ecm'}; okT1 = true;
for j = 1:4
    [trep, nrep] = rep_num(pr, [nmT{j} '\s*=\s*[-+0-9.eE]+\s*<- ESTIMATED \(ROW DF, R427: [^;]*; NW t ([-+0-9.]+); n (\d+),']);
    okT1 = okT1 && abs(bt1(j) - pv(nmT{j})) < 1e-8 && abs(bt1(j)/st1(j) - trep) < 0.0051 && nt1 == nrep;
    C('T1 %-14s %+.10f (record %+.10f) NW t %.2f (report %.2f), n %d (report %d)', nmT{j}, bt1(j), pv(nmT{j}), bt1(j)/st1(j), trep, nt1, nrep);
    K(['T1_' nmT{j}(4:end)], bt1(j)); K(['T1_' nmT{j}(4:end) '_t'], bt1(j)/st1(j));
end
selfcheck(fid, 'T1', okT1); K('T1_n', nt1); K('T1_first', lab(ft1)); K('T1_last', lab(lt1));
K('T1_ecm_notrend', bt0(4)); K('T1_ecm_notrend_t', bt0(4)/st0b(4));
C('T1 control: the fit with no target trend gives EC %+.4f (t %.2f) beside the with-trend %+.4f (prices_block_report.txt:7 records +0.0182, t 2.33)', bt0(4), bt0(4)/st0b(4), bt1(4));
rel = pcm - g('AU_PQ_NM_CYC'); yl = g('AU_P_M_NE_L') + psl - g('AU_P_QNM_L'); ptrec = 1 - pv('au_pmne_w');
w12 = (n-11:n)'; K('launch_REL', rel(n)); K('win12_REL', mean(rel(w12))); K('rec_pt_ne', ptrec);
C('launch %s: AU_PCM_AUD_L - AU_PQ_NM_CYC %+.3f %% (12-quarter window mean %+.3f; sample range %+.1f to %+.1f)', lab(n), rel(n), mean(rel(w12)), min(rel(tq)), max(rel(tq)));
if okT1
    % ---- T2: dynamic OLS of the long-run pass-through, with row PMT's two trends; and without them (a read)
    LLp = leadlag(rel, 2); kink = min(trn, kq);
    X2 = [ones(n, 1), rel, trn, kink, LLp]; [b2p, s2p, n2p, f2p, l2p] = dfo_ols(yl, X2, tq, 8);
    X2n = [ones(n, 1), rel, LLp]; [b2n, s2n] = dfo_ols(yl, X2n, tq, 8);
    K('T2_b', b2p(2)); K('T2_b_se', s2p(2)); K('T2_b_t0', b2p(2)/s2p(2)); K('T2_b_trec', (b2p(2) - ptrec)/s2p(2)); K('T2_n', n2p); K('T2_first', lab(f2p)); K('T2_last', lab(l2p));
    K('T2_b_notrend', b2n(2)); K('T2_b_notrend_se', s2n(2)); K('T2_b_notrend_trec', (b2n(2) - ptrec)/s2n(2));
    C('T2 dynamic OLS %s..%s (constant, linear trend, trend to 2011Q3, leads/lags -2..+2): pass-through b %+.4f (NW s.e. %.4f, t %.2f; against %.2f: %+.2f), n %d', lab(f2p), lab(l2p), ...
      b2p(2), s2p(2), b2p(2)/s2p(2), ptrec, (b2p(2) - ptrec)/s2p(2), n2p);
    C('T2 read without the trends: b %+.4f (NW s.e. %.4f; against %.2f: %+.2f) -- the trends and the level loading compete', b2n(2), s2n(2), ptrec, (b2n(2) - ptrec)/s2n(2));
    dw = (1 - b2p(2)) - pv('au_pmne_w'); K('T2_d_w', dw); K('T2_launch_gap_pct', -dw*rel(n));
    C('T2 implied au_pmne_w %.4f (d %+.4f): a Tier D edit would open a launch gap of %+.3f %% in the error correction (rule: Tier D only if under 0.5 %% in size)', 1 - b2p(2), dw, -dw*rel(n));
    % ---- T3: the short run re-fitted on the target at T2's b
    gapb = L(g('AU_P_QNM_L') + b2p(2)*rel - psl - g('AU_P_M_NE_L'));
    X3 = [L(yv) - T, dq - T, [NaN; diff(pcm)], gapb, L(trn), L(min(trn, kq)), ones(n, 1)]; [b3t, s3t] = dfo_ols(yv - T, X3, tq, 4);
    for j = 1:4, K(['T3_' nmT{j}(4:end)], b3t(j)); K(['T3_' nmT{j}(4:end) '_t'], b3t(j)/s3t(j)); end
    C('T3 the short run at b %.4f: rho %+.4f (t %.2f), alpha %+.4f (t %.2f), sr %+.4f (t %.2f), ecm %+.4f (t %.2f)', b2p(2), b3t(1), b3t(1)/s3t(1), b3t(2), b3t(2)/s3t(2), ...
      b3t(3), b3t(3)/s3t(3), b3t(4), b3t(4)/s3t(4));
    % ---- T4: Engle-Granger on the STATIC levels regression behind T2, forms (n) and (p); the homogeneity control
    rT = tq(isfinite(yl(tq)) & isfinite(rel(tq))); assert(all(diff(rT) == 1), 'oe2_trade_probe T4: the levels sample is not contiguous');
    [~, ~, en4] = ols_nw(yl(rT), [ones(numel(rT), 1), rel(rT)], 8); [bn4] = [ones(numel(rT), 1), rel(rT)] \ yl(rT);
    [a, p] = adf_bic(en4, 4); [c5, c10] = sim_cv(ones(numel(rT), 1), 1, 4, ndraw);
    putadf(K, C, 'T4n', a, p, c5, c10, sprintf('static levels, constant only (b %.4f; two variables, the MacKinnon case; T %d)', bn4(2), numel(rT)));
    Dp = [ones(numel(rT), 1), trn(rT), kink(rT)]; [bp4, ~, ep4] = ols_nw(yl(rT), [Dp, rel(rT)], 8);
    [a, p] = adf_bic(ep4, 4); [c5, c10] = sim_cv(Dp, 1, 4, ndraw);
    putadf(K, C, 'T4p', a, p, c5, c10, sprintf('static levels with row PMT''s two trends (b %.4f; kink fixed at 2011Q3; simulated; T %d)', bp4(4), numel(rT)));
    K('T4n_b', bn4(2)); K('T4p_b', bp4(4));
    eh = yl(rT) - ptrec*rel(rT); eh = eh - mean(eh); [a, p] = adf_bic(eh, 4); [c5, c10] = sim_cv(ones(numel(rT), 1), 0, 4, ndraw);
    putadf(K, C, 'T4h', a, p, c5, c10, sprintf('CONTROL: homogeneity at the ported pass-through %.2f, %s..%s (register 1.-1158 records EG ADF -2.4 on 1994Q1-2026Q1)', ptrec, lab(rT(1)), lab(rT(end))));
    K('T4h_adf1', adf_t(eh, 1)); K('T4h_adf4', adf_t(eh, 4));
    C('   control: ADF(1) %.2f, ADF(4) %.2f', adf_t(eh, 1), adf_t(eh, 4));
end
C(' ');
C('every number above is a READ of the dbase histories; the candidates are decided by tools/oe2_devset.py from this file (spec section 4 rule M, K1-K3, K7)');
fprintf(fid, 'OE2 PROBE: DONE\n'); fprintf(1, 'OE2 PROBE: DONE\n');
end

% ===================================================================== helpers
function kv(fid, key, val)
if ischar(val), s = val; else, s = sprintf('%.12g', val); end
fprintf(fid, '%s = %s\n', key, s); fprintf(1, '%s = %s\n', key, s);
end
function cm(fid, s)
fprintf(fid, '# %s\n', s); fprintf(1, '# %s\n', s);
end
function selfcheck(fid, name, ok)
if ok, s = 'PASS'; else, s = 'FAIL'; end
fprintf(fid, 'SELFCHECK %s: %s\n', name, s); fprintf(1, 'SELFCHECK %s: %s\n', name, s);
end
function s = ifc(c, a, b)
if c, s = a; else, s = b; end
end
function seed_rng(s)
try
    rng(s, 'twister');
catch
    rand('twister', s); randn('state', s); %#ok<RAND>
end
end
function v = col(DATA, nmz, name)
j = find(strcmp(nmz, name), 1); assert(~isempty(j), 'oe2_trade_probe: %s is not in dbase_updated', name); v = DATA(:, j);
end
function v = pget(P, name)
j = find(strcmp({P.name}, name), 1); assert(~isempty(j), 'oe2_trade_probe: parameter %s is not in the model object', name); v = P(j).value;
end
function D = dummies(k)
% one 0/1 column per quarter 2020Q1..2021Q4 present in k (exports.m:104)
D = double(k(:) == (2020*4:2021*4+3)); D = D(:, any(D, 1));
end
function LL = leadlag(x, m)
% the first difference of x at leads +m..+1, 0 and lags 1..m (dynamic OLS terms); NaN where a lead or lag leaves the data
d = [NaN; diff(x(:))]; nx = numel(d); LL = nan(nx, 2*m + 1); c = 0;
for k = -m:m
    c = c + 1;
    if k < 0, LL(1:nx+k, c) = d(1-k:nx);       % lead |k|: d(t+|k|)
    elseif k == 0, LL(:, c) = d;
    else, LL(k+1:nx, c) = d(1:nx-k);           % lag k: d(t-k)
    end
end
end
function [b, se, e, V] = ols_nw(y, X, Lmax)
% OLS with Newey-West(Lmax) standard errors, Bartlett weights 1 - l/(Lmax+1) (exports.m:107 for Lmax 8; df_ols.m for Lmax 4). y and X on the sample.
y = y(:); assert(all(isfinite(y)) && all(isfinite(X(:))), 'ols_nw: a non-finite value in the sample');
b = X \ y; e = y - X*b; Q = inv(X'*X); S = (X.*e)'*(X.*e);
for l = 1:Lmax, G = (X(l+1:end, :).*e(l+1:end))'*(X(1:end-l, :).*e(1:end-l)); S = S + (1 - l/(Lmax + 1))*(G + G'); end
V = Q*S*Q; se = sqrt(diag(V));
end
function [b, se, nn, f, l] = dfo_ols(y, X, t, Lmax)
% auspac/blocks/df_ols.m's arithmetic: the candidate rows cut to the quarters where y and every X column are finite; OLS; NW(Lmax)
t = t(:); t = t(isfinite(y(t)) & all(isfinite(X(t, :)), 2)); [b, se] = ols_nw(y(t), X(t, :), Lmax); nn = numel(t); f = t(1); l = t(end);
end
function r = corr_rows(a, b, rows)
a = a(rows); b = b(rows); k = isfinite(a) & isfinite(b); a = a(k) - mean(a(k)); b = b(k) - mean(b(k)); r = (a'*b)/sqrt((a'*a)*(b'*b));
end
function t = adf_t(x, p)
% ADF with a constant and p lagged differences on a contiguous series (emp_reads.m's adf): the t of the lagged level
x = x(:); dx = [NaN; diff(x)]; X = [ones(numel(x), 1), [NaN; x(1:end-1)]];
for k = 1:p, X = [X, [nan(k, 1); dx(1:end-k)]]; end %#ok<AGROW>
ok = all(isfinite([dx X]), 2); b = X(ok, :) \ dx(ok); e = dx(ok) - X(ok, :)*b; s2 = (e'*e)/(nnz(ok) - size(X, 2));
V = s2*inv(X(ok, :)'*X(ok, :)); t = b(2)/sqrt(V(2, 2));
end
function [t, pb] = adf_bic(x, pmax)
% the lag by BIC on the common (pmax) sample, then the test re-run at that lag on its own sample (emp_reads.m's adf_aic with BIC)
x = x(:); dx = [NaN; diff(x)]; Xm = [ones(numel(x), 1), [NaN; x(1:end-1)]];
for k = 1:pmax, Xm = [Xm, [nan(k, 1); dx(1:end-k)]]; end %#ok<AGROW>
ok = all(isfinite([dx Xm]), 2); nn = nnz(ok); bic = inf(pmax + 1, 1);
for p = 0:pmax, X = Xm(ok, 1:2+p); e = dx(ok) - X*(X\dx(ok)); bic(p+1) = log((e'*e)/nn) + size(X, 2)*log(nn)/nn; end
[~, i] = min(bic); pb = i - 1; t = adf_t(x, pb);
end
function [c5, c10] = sim_cv(D, nst, pmax, R)
% the 5 % and 10 % critical values of the residual ADF test AS RUN: y a driftless random walk, nst independent random-walk regressors,
% the deterministic columns D (constant, trends, step, dummies) on the same rows, OLS residual, then adf_bic with the same lag rule.
Tn = size(D, 1); tv = zeros(R, 1);
for r = 1:R
    y = cumsum(randn(Tn, 1));
    if nst > 0, X = [D, cumsum(randn(Tn, nst))]; else, X = D; end
    tv(r) = adf_bic(y - X*(X\y), pmax);
end
tv = sort(tv); c5 = tv(max(1, round(0.05*R))); c10 = tv(max(1, round(0.10*R)));
end
function putadf(K, C, pre, a, p, c5, c10, what)
K([pre '_adf'], a); K([pre '_lag'], p); K([pre '_cv5'], c5); K([pre '_cv10'], c10); K([pre '_reject'], double(a < c5));
C('%s ADF %.2f (BIC lag %d) against the simulated 5 %% %.2f / 10 %% %.2f: %s -- %s', pre, a, p, c5, c10, ifc(a < c5, 'REJECTS a unit root at 5 %', 'does NOT reject'), what);
end
function [v1, v2] = rep_num(file, pat)
% one or two numbers read from a block report by a pattern (never typed); NaN when absent, so the self-check FAILS
v1 = NaN; v2 = NaN;
if ~isfile(file), return, end
tk = regexp(fileread(file), pat, 'tokens', 'once');
if isempty(tk), return, end
v1 = str2double(tk{1}); if numel(tk) >= 2, v2 = str2double(tk{2}); end
end
function [sp, spt, T, bj, tj] = e1m_speeds(lm, iad, giad, tgt, gm, rr, port)
% ROW E1-m (imports.m:209-221): both speeds by OLS in the equation's form (classical s.e.); an insignificant one is held at its ported value
% and the other re-fitted conditional on it. tgt is the target history (AU_M_O); rr the block range rows.
Lx = @(v, k) [nan(k, 1); v(1:end-k)];
y = (lm - Lx(lm, 1)) - gm - (iad - Lx(iad, 1) - giad); X = [Lx(tgt, 1) - Lx(lm, 1), (Lx(lm, 1) - Lx(lm, 2)) - gm];
y = y(rr); X = X(rr, :); k = isfinite(y) & all(isfinite(X), 2); y = y(k); X = X(k, :); T = numel(y);
bj = X \ y; e = y - X*bj; tj = bj ./ sqrt(diag(((e'*e)/(T - 2))*inv(X'*X)));
sig = abs(tj) >= 1.96; sp = bj; spt = tj;
if any(sig) && ~all(sig)
    j = find(sig); i0 = find(~sig); yc = y - X(:, i0)*port(i0); xc = X(:, j);
    bb = xc \ yc; ec = yc - xc*bb; sp(j) = bb; spt(j) = bb / sqrt(((ec'*ec)/(T - 1))/(xc'*xc)); sig(j) = abs(spt(j)) >= 1.96;
end
sp(~sig) = port(~sig);
end
function i = ls_step_date(y, rows)
% build/OE1/apply_OE1c.py's in-block date assert, its arithmetic verbatim: y on a constant and a 0/1 step over the target rows, step dates from
% row 20 to row T-12 of those rows; the first date with the smallest sum of squares (MATLAB's min, as the assert)
y = y(:); rows = rows(:); ssr = inf(numel(y), 1);
for i0 = rows(20):rows(end - 12)
    X = [ones(numel(rows), 1), double(rows >= i0)]; e = y(rows) - X*(X\y(rows)); ssr(i0) = e'*e;
end
[~, i] = min(ssr);
end
function [d, src] = oe1_date(f)
% OE1's searched break date: a `break_date = YYYYQn` line, else the `dateA=` token of OE1's last line (OE1_SPEC section 10). Never a default.
d = ''; src = 'file absent';
if ~isfile(f), return, end
tx = fileread(f);
tk = regexp(tx, '(?m)^break_date\s*=\s*(\d{4}Q[1-4])\s*$', 'tokens', 'once');
if ~isempty(tk), d = tk{1}; src = 'the break_date line'; return, end
tk = regexp(tx, '(?m)^OE1 PROBE: DONE[^\n]*\sdateA=(\d{4}Q[1-4])', 'tokens', 'once');
if ~isempty(tk), d = tk{1}; src = 'the dateA token of the OE1 PROBE: DONE line'; return, end
src = 'no break_date line and no dateA token';
end
