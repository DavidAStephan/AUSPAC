function oe1_probe(TEST)
% oe1_probe -- programme OB, row OE1 (register 1.-1238; specs/OE1_SPEC.md section 4): the import target gap, the sample and a level step.
% READ-ONLY. Nothing under auspac/ is written; the dbase is read from a temporary copy under build/OE1/tmp/ (the emp_reads.m idiom, but never the system temp directory). Frame: the block's own.
%   CWD = auspac/blocks;  $AUSPAC_MATLAB -batch "addpath('<abs>/build/OE1'); oe1_probe"
%   Writes <programme>/evidence/OE1_probe.txt. Last line (the token):
%   OE1 PROBE: DONE form=<c|b2|none> verdict=<CANDIDATE|FOR_THE_PRINCIPAL|NOT_ADOPTED> dateA=<q> pairA=<speed>,<lag> dateB=<q> pairB=<speed>,<lag> pairB2=<speed>,<lag> k10=<PASS|FIRES> inwin=<q,q|none>
%   ENV OE1_WINDOW = report (default, the provisional decision of 2026-12-03: in-window dates of the S2d set are read, marked, and make K10 FIRE)
%                  | stop (the spec's original S2d stop: no token; checked before the simulations).
% Sections: SELF-CHECK (stops on failure, no token) | S1 stationarity with simulated critical values (rules A and B for the step) | S2 speeds,
% R89 as coded | S2d the date set (K10) | S3 stability | S4 the step | S5 reads that decide nothing | probe controls (placebo, planted step) | K lines.
% The functions adf, adf_aic, ols_nw are copied from research/audits_reviews/rdp_feedback_2026-12-02/tools/emp_reads.m; mc_cv is extended with
% the AIC lag rule and the break-date search (both date rules on the same draws). The simulations use fast_adf, a QR form of the same tests,
% asserted below to equal the copied functions on the data before any simulated value is used.
% TEST (optional struct; a MATLAB-free self-test of the arithmetic only): fields names, data, init, prm (struct of compiled values), port
% (b0_m_ne, b1_m_ne), ndraw, ndpow, out. It skips dseries, Dynare and auspac_bgp_rate.
here = fileparts(mfilename('fullpath'));
if nargin == 0
    prog = fileparts(fileparts(here)); evdir = fullfile(prog, 'evidence'); if ~isfolder(evdir), mkdir(evdir); end
    outf = fullfile(evdir, 'OE1_probe.txt');
    assert(isfile(fullfile(pwd, 'imports.m')) && isfile(fullfile(pwd, 'imports.mod')), 'oe1_probe: run with CWD = auspac/blocks');
    aus = fullfile(pwd, '..'); addpath(aus); addpath(pwd);
    dyn = getenv('AUSPAC_DYNARE'); if isempty(dyn), dyn = '/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'; end
    addpath(dyn); dynare_config;
    % the copy goes under build/OE1/tmp/ (the programme's hard limit: never the system temp directory, which tempname() with no argument uses)
    tmpd = fullfile(here, 'tmp'); if ~isfolder(tmpd), mkdir(tmpd); end
    src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname(tmpd) '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
    db = dseries(tmp); n = db.nobs; init = strtrim(char(db.dates(1))); lastlab = strtrim(char(db.dates(end)));
    J = jsondecode(fileread(fullfile(aus, 'aux', 'auspac_model_object.json'))); PJ = J.param; if iscell(PJ), PJ = [PJ{:}]; end
    PO = jsondecode(fileread(fullfile(aus, 'ported', 'model_object.json'))); PP = PO.param; if iscell(PP), PP = [PP{:}]; end
    pv = @(nm) one_value(PJ, nm); pp = @(nm) one_value(PP, nm);
    getS = @(nm) db.(nm).data(:);
    gbgp = auspac_bgp_rate(); ndraw = 20000; ndpow = 2000;
    [st0, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
    d = dir(src); hdr = sprintf('model_facts --stamp (status %d): %s\ndbase_updated.mat mtime %s', st0, strtrim(txt), d.date);
else
    outf = TEST.out; n = size(TEST.data, 1); init = TEST.init; lastlab = '';
    pv = @(nm) TEST.prm.(nm); pp = @(nm) TEST.port.(nm);
    getS = @(nm) TEST.data(:, find(strcmp(TEST.names, nm), 1));
    gbgp = NaN; ndraw = TEST.ndraw; ndpow = TEST.ndpow; hdr = 'TEST MODE (arithmetic self-test; not evidence)';
end
fid = fopen(outf, 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});
rng(20261203, 'twister');
P('oe1_probe   %s\n%s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'), hdr);

% ---------------------------------------------------------------- dates, series, compiled values
c = sscanf(init, '%dQ%d'); k0 = c(1)*4 + c(2) - 1; kk = k0 + (0:n-1)'; lab = arrayfun(@(k) sprintf('%dQ%d', floor(k/4), mod(k, 4) + 1), kk, 'UniformOutput', false);
if ~isempty(lastlab), assert(strcmp(lab{end}, lastlab), 'oe1_probe: the date labels do not reproduce the dbase (%s against %s)', lab{end}, lastlab); end
idx = @(s) find(strcmp(lab, s), 1); i95 = idx('1995Q1'); i19 = idx('2019Q4'); rr = (1:n)';
S = struct(); for nm = {'AU_M', 'AU_IAD_L', 'AU_G_IAD', 'AU_M_O', 'AU_RPM_NE_GAP', 'AU_RPM_E_GAP', 'AU_YHAT_NM_DEM', 'AU_Y_GAP', 'AU_P_M_NE_L', 'AU_P_M_E_L', 'AU_P_QNM_L', 'AU_P_STAR_L'}
    S.(nm{1}) = getS(nm{1}); assert(numel(S.(nm{1})) == n, 'oe1_probe: series %s missing from the dbase', nm{1});
end
c0 = pv('au_imp_tar_const'); lam0 = pv('au_ecm_pac_m'); rho0 = pv('au_m_pac_L1'); gm = pv('au_g_m')/100; mabs = pv('au_m_abs');
gne = pv('au_gamma_m_ne_w'); ge = pv('au_gamma_m_e_w'); chi = pv('chi_m_cyc_w'); port = [pp('b0_m_ne'); pp('b1_m_ne')]; ship = [lam0; rho0];
P('compiled: au_imp_tar_const %.10f | au_ecm_pac_m %.10f | au_m_pac_L1 %.10f | au_g_m %.10f %%/q | au_m_abs %.4f | au_gamma_m_ne_w %.10f | au_gamma_m_e_w %.10f | chi_m_cyc_w %.6f\n', ...
  c0, lam0, rho0, 100*gm, mabs, gne, ge, chi);
P('ported anchors (auspac/ported/model_object.json): b0_m_ne %.4f, b1_m_ne %.4f\n', port(1), port(2));
lm = log(S.AU_M); iad = S.AU_IAD_L; giad = S.AU_G_IAD; mo = S.AU_M_O; rne = S.AU_RPM_NE_GAP; rpe = S.AU_RPM_E_GAP; yhl = Lg(S.AU_YHAT_NM_DEM, 1);
core = mabs*iad + gne*rne + ge*rpe + chi*yhl;                         % the target less its constant (imports.mod AU_IMP_TARGET)
ok = isfinite(S.AU_M) & isfinite(iad) & isfinite(S.AU_P_M_NE_L) & isfinite(S.AU_P_M_E_L) & isfinite(S.AU_P_QNM_L) & isfinite(S.AU_Y_GAP) & isfinite(S.AU_YHAT_NM_DEM);
fo = find(ok); r1 = max(fo(1), i95); r2 = fo(end); inrng = false(n, 1); inrng(r1:r2) = true;    % imports.m:27-31 (rangeOLS)
inr = isfinite(mo); rows = find(inr); T = numel(rows); rlast = rows(end);                      % the fitted target rows (dyn_ols's sample)
pre = inr & rr <= i19; post = double(rr > i19); covq = (floor(kk/4) == 2020 | floor(kk/4) == 2021);
dlm = dd(lm); yE = dlm - gm - (dd(iad) - giad);                                                % imports.m:209-210
dsam = inrng & isfinite(core) & isfinite(lm); dsam(r1) = false;                % dyn_ols slices ds(rangeOLS): the (-1) of the first quarter falls outside it
P('block range (rangeOLS) %s..%s; target rows %s..%s (T %d, contiguous %d); to 2019Q4: %d rows\n', lab{r1}, lab{r2}, lab{rows(1)}, lab{rlast}, T, all(diff(rows) == 1), sum(pre));

% ================================================================= SELF-CHECK (stop if any fails)
P('\n=== SELF-CHECK: the shipped coefficients from this frame ===\n');
scok = true;
rpmd = max(abs([rne(inr) - (S.AU_P_M_NE_L(inr) + S.AU_P_STAR_L(inr) - S.AU_P_QNM_L(inr))/100; rpe(inr) - (S.AU_P_M_E_L(inr) + S.AU_P_STAR_L(inr) - S.AU_P_QNM_L(inr))/100]));
P('  SC0 the two relative import prices equal their level formula (imports.m:22-23): max|diff| %.2e (wall 1e-12)\n', rpmd); scok = scok && rpmd < 1e-12;
chat = mean(lm(inr) - core(inr)); P('  SC1 au_imp_tar_const = mean over %s..%s of (log M - target terms): %.12f against %.12f, diff %.1e (wall 1e-10)\n', lab{rows(1)}, lab{rlast}, chat, c0, chat - c0);
scok = scok && abs(chat - c0) < 1e-10;
mod_ = max(abs(mo(inr) - (c0 + core(inr)))); P('  SC2 the dbase AU_M_O = constant + the four target terms: max|diff| %.2e (wall 1e-12)\n', mod_); scok = scok && mod_ < 1e-12;
[gA0, ~] = tgt_fit(lm, core, inr, inr, zeros(n, 0)); gM0 = mo - lm;                % (a): the constant re-fitted (= SC1); gM0: the dbase gap itself
E0 = ecm_fit(yE, gM0, dlm, gm, inrng, zeros(n, 0)); [pr0, hd0] = r89(E0, port);
P('  SC3 the joint ECM (imports.m:209-213): speed %.12f (shipped %.12f, diff %.1e), lag %.12f (shipped %.12f, diff %.1e), T %d (wall 1e-10)\n', E0.b(1), lam0, E0.b(1) - lam0, E0.b(2), rho0, E0.b(2) - rho0, E0.n);
scok = scok && max(abs(E0.b - ship)) < 1e-10;
P('  SC4 the R89 two-step as coded reproduces the shipped pair: %.12f, %.12f (held: %d %d)\n', pr0(1), pr0(2), hd0(1), hd0(2)); scok = scok && max(abs(pr0 - ship)) < 1e-10;
if isfinite(gbgp), P('  SC5 auspac_bgp_rate() %.12f against au_g_m %.12f, diff %.1e (wall 1e-12)\n', gbgp, 100*gm, gbgp - 100*gm); scok = scok && abs(gbgp - 100*gm) < 1e-12;
else, P('  SC5 auspac_bgp_rate(): NOT READ (test mode)\n'); end
[tq, pq] = adf_aic(gA0, inr, 6); [tf, pf] = fast_adf(gA0(rows), 6);
P('  SC6 the simulation''s fast ADF equals the copied adf_aic on the shipped gap: AIC lag %d / %d, t %.10f / %.10f, ADF(1) %.10f / %.10f, ADF(4) %.10f / %.10f\n', pq, pf, tq, tf(1), adf(gA0, inr, 1), tf(2), adf(gA0, inr, 4), tf(3));
scok = scok && pq == pf && abs(tq - tf(1)) < 1e-9 && abs(adf(gA0, inr, 1) - tf(2)) < 1e-9 && abs(adf(gA0, inr, 4) - tf(3)) < 1e-9;
sc7 = isequal(inr, dsam); P('  SC7 the target rows = rangeOLS less its first quarter, where the target terms are finite (the sample imports.m''s date assert uses): %d\n', sc7); scok = scok && sc7;
if ~scok
    P('SELF-CHECK: FAIL -- nothing below is computed\n');
    error('OE1 PROBE: SELF-CHECK FAILED (read %s)', outf);
end
P('SELF-CHECK: PASS\n');

% ================================================================= the candidates' gaps
[gB2, bB2] = tgt_fit(lm, core, inr, pre, zeros(n, 0));                          % (b2): constant fitted to 2019Q4, gap on every target row
ilo = rows(20); ihi = rows(end - 12);                                           % the date search: row 20 to row T-12 of the target rows
nd = ihi - ilo + 1; SR = nan(nd, 8);                                            % [row delta ssr adfAIC pAIC adf1 adf4 constant]
for i = ilo:ihi
    [gs, bs] = tgt_fit(lm, core, inr, inr, double(rr >= i)); [ta, pa] = adf_aic(gs, inr, 6);
    SR(i - ilo + 1, :) = [i, bs(2), sum(gs(inr).^2), ta, pa, adf(gs, inr, 1), adf(gs, inr, 4), bs(1)];
end
[~, jA] = min(SR(:, 3)); [~, jB] = min(SR(:, 4)); iA = SR(jA, 1); iB = SR(jB, 1);
[gA, bA] = tgt_fit(lm, core, inr, inr, double(rr >= iA)); [gB, bB] = tgt_fit(lm, core, inr, inr, double(rr >= iB));
% K9: the least-squares date with the last four quarters dropped
k4 = inr & rr <= rlast - 4; r4 = find(k4); s4 = inf(n, 1);
for i = r4(20):r4(end - 12)
    [gs, ~] = tgt_fit(lm, core, inr, k4, double(rr >= i)); s4(i) = sum(gs(k4).^2);
end
[~, iA4] = min(s4);
% S2d's date set and the launch window, fixed by the data alone (no draw): read HERE, before the simulations, so the 'stop' mode costs no minutes.
% PROVISIONAL DECISION (main session, 2026-12-03): OE1_WINDOW defaults to 'report' -- the in-window dates are read, marked, and make K10 FIRE
% (so (c) is FOR THE PRINCIPAL and is not adopted provisionally). OE1_WINDOW=stop restores the spec's original S2d stop (no token).
DS = unique([(iA - 2):(iA + 2), (iB - 2):(iB + 2)]); wq = rlast - 12; inwin = DS > wq;
wmode = getenv('OE1_WINDOW'); if isempty(wmode), wmode = 'report'; end
assert(any(strcmp(wmode, {'report', 'stop'})), 'oe1_probe: OE1_WINDOW must be report or stop, not %s', wmode);
if any(inwin) && strcmp(wmode, 'stop')
    P('IDENTITY: STEP INSIDE THE WINDOW (%s)\n', jn(lab(DS(inwin))));
    error('OE1 PROBE: a date of the set is inside the launch window; section 3 identity changes (read %s; OE1_WINDOW=report continues)', outf);
end

% ================================================================= S1 stationarity
P('\n=== S1: STATIONARITY OF THE GAP (ADF with a constant; lag by AIC on the common sample, at most 6; ADF(1), ADF(4) beside) ===\n');
P('  simulated critical values: %d draws, seed 20261203, driftless random walks of the sample length; the date searched over the same rows\n', ndraw);
CVa = mc_plain(T, ndraw); CVp = mc_plain(sum(pre), ndraw);
CVb = mc_break(T, ndraw, ilo - rows(1) + 1, ihi - rows(1) + 1);                % [5%; 10%] x [A_aic A_1 A_4 B_aic B_1 B_4]
ipl = idx('2012Q1'); CVf = mc_fixed(T, ndraw, ipl - rows(1) + 1);               % the placebo's fixed-date values
P('  no step, T %d: AIC 5 %% %.2f 10 %% %.2f | ADF(1) %.2f %.2f | ADF(4) %.2f %.2f\n', T, CVa(:, 1), CVa(:, 2), CVa(:, 3));
P('  no step, T %d (to 2019Q4): AIC 5 %% %.2f 10 %% %.2f | ADF(1) %.2f %.2f | ADF(4) %.2f %.2f\n', sum(pre), CVp(:, 1), CVp(:, 2), CVp(:, 3));
P('  rule A (the date of the smallest sum of squares, then ADF there), T %d: AIC 5 %% %.2f 10 %% %.2f | ADF(1) %.2f %.2f | ADF(4) %.2f %.2f\n', T, CVb(:, 1), CVb(:, 2), CVb(:, 3));
P('  rule B (the smallest ADF over all dates), T %d:                       AIC 5 %% %.2f 10 %% %.2f | ADF(1) %.2f %.2f | ADF(4) %.2f %.2f\n', T, CVb(:, 4), CVb(:, 5), CVb(:, 6));
P('  a step at the fixed date 2012Q1 (the placebo), T %d:               AIC 5 %% %.2f 10 %% %.2f | ADF(1) %.2f %.2f | ADF(4) %.2f %.2f\n', T, CVf(:, 1), CVf(:, 2), CVf(:, 3));
G = struct('nm', {'(a) shipped', '(b1) constant full, ECM to 2019Q4', '(b2) constant and ECM to 2019Q4', sprintf('(c) rule A, step from %s', lab{iA}), sprintf('(c) rule B, step from %s', lab{iB})}, ...
           'gap', {gA0, gA0, gB2, gA, gB}, 'k', {inr, pre, pre, inr, inr}, 'kecm', {inrng, inrng & pre, inrng & pre, inrng, inrng});
CVs = {CVa, CVp, CVp, CVb(:, 1:3), CVb(:, 4:6)};
s1 = zeros(5, 4);
for f = 1:5
    [ta, pa] = adf_aic(G(f).gap, G(f).k, 6); t1 = adf(G(f).gap, G(f).k, 1); t4 = adf(G(f).gap, G(f).k, 4); cv = CVs{f};
    if f == 5, ta = SR(jB, 4); pa = SR(jB, 5); t1 = min(SR(:, 6)); t4 = min(SR(:, 7)); end   % rule B's statistics are the minima over the dates
    s1(f, :) = [ta, pa, t1, t4];
    P('  %-40s ADF(AIC p=%d) %.2f [5 %% %.2f, 10 %% %.2f: %s] | ADF(1) %.2f [%.2f] | ADF(4) %.2f [%.2f] | sd %.4f\n', G(f).nm, pa, ta, cv(1, 1), cv(2, 1), ...
      passlab(ta, cv(:, 1)), t1, cv(1, 2), t4, cv(1, 3), std(G(f).gap(G(f).k)));
end
P('  rule B: the smallest ADF(1) over the dates is at %s, the smallest ADF(4) at %s (each set against its own simulated value above)\n', lab{SR(find(SR(:, 6) == min(SR(:, 6)), 1), 1)}, lab{SR(find(SR(:, 7) == min(SR(:, 7)), 1), 1)});
statA = s1(4, 1); statB = s1(5, 1); cA5 = statA < CVb(1, 1); cA10 = statA < CVb(2, 1); cB5 = statB < CVb(1, 4);
P('  RULE A: date %s, statistic %.2f against rule A 5 %% %.2f, 10 %% %.2f -> %s\n', lab{iA}, statA, CVb(1, 1), CVb(2, 1), passlab(statA, CVb(:, 1)));
P('  RULE B: date %s, statistic %.2f against rule B 5 %% %.2f, 10 %% %.2f -> %s\n', lab{iB}, statB, CVb(1, 4), CVb(2, 4), passlab(statB, CVb(:, 4)));
P('  the date search (every date; delta, sum of squares, ADF):\n');
for j = 1:nd
    P('    %s delta %+.4f ssr %.5f ADF(AIC p=%d) %.2f ADF(1) %.2f ADF(4) %.2f%s\n', lab{SR(j, 1)}, SR(j, 2), SR(j, 3), SR(j, 5), SR(j, 4), SR(j, 6), SR(j, 7), ...
      [repmat('  <- rule A', 1, j == jA), repmat('  <- rule B', 1, j == jB)]);
end
P('  K9: the least-squares date with the last four quarters dropped is %s (full sample %s; moved %d quarters)\n', lab{iA4}, lab{iA}, iA4 - iA);

% ================================================================= S2 speeds
P('\n=== S2: THE SPEEDS (the joint OLS of imports.m:209-213, classical t with Newey-West(4) beside; the R89 two-step of :215-220) ===\n');
PAIR = zeros(5, 2); HELD = false(5, 2);
for f = 1:5
    E = ecm_fit(yE, G(f).gap, dlm, gm, G(f).kecm, zeros(n, 0)); [pr, hd, tC, seC] = r89(E, port); PAIR(f, :) = pr'; HELD(f, :) = hd';
    P('  %-40s joint: speed %.4f (t %.2f, NW4 t %.2f) lag %.4f (t %.2f, NW4 t %.2f) T %d\n', G(f).nm, E.b(1), E.t(1), E.tnw(1), E.b(2), E.t(2), E.tnw(2), E.n);
    for i = 1:2
        nmc = {'speed', 'lag'};
        if hd(i), P('      R89 %-5s %.10f  HELD at the ported value (t %.2f < 1.96 in this form)\n', nmc{i}, pr(i), tC(i));
        else, P('      R89 %-5s %.10f  ADOPTED (t %.2f) | t against the value it replaces (%.10f) %+.2f | t against the ported %.4f %+.2f\n', nmc{i}, pr(i), tC(i), ship(i), (pr(i) - ship(i))/seC(i), port(i), (pr(i) - port(i))/seC(i)); end
    end
end

% ================================================================= S3 stability, S2d the date set (K10)
P('\n=== S3 and S2d: THE ECM''S STABILITY AND THE DATE SET (K10) ===\n');
s3 = @(gp) s3_t(yE, gp, dlm, gm, inrng, post);
s3A = s3(gA); P('  S3 at rule A''s date %s: t on gap(-1) x (after 2019Q4) %.2f (pass |t| < 1.96: %d); on the shipped target %.2f\n', lab{iA}, s3A, abs(s3A) < 1.96, s3(gA0));
P('  the date set: %s; the quarter before the 12-quarter launch window is %s; OE1_WINDOW=%s\n', jn(lab(DS)), lab{wq}, wmode);
if any(inwin)   % only 'report' reaches here (the 'stop' mode errored before the simulations)
    P('IDENTITY: STEP INSIDE THE WINDOW (%s)\n', jn(lab(DS(inwin))));
    P('  OE1_WINDOW=report (provisional decision, 2026-12-03): the dates inside the window are read and marked; section 3 identity does not hold for a step dated there (none of them is taken to Tier D); a date inside the window makes K10 FIRE\n');
    if iB == wq, P('  rule B''s date %s is the last date the search allows (row T-12 = the quarter before the window): its minimum sits on the search boundary\n', lab{iB}); end
end
K10 = zeros(numel(DS), 9);
for j = 1:numel(DS)
    i = DS(j); [gs, bs] = tgt_fit(lm, core, inr, inr, double(rr >= i)); [ta, pa] = adf_aic(gs, inr, 6);
    E = ecm_fit(yE, gs, dlm, gm, inrng, zeros(n, 0)); [pr, hd] = r89(E, port); t3 = s3(gs);
    K10(j, :) = [i, bs(2), ta, pr(1), pr(2), hd(1), hd(2), t3, pa];
    P('  %s delta %+.4f ADF(1) %.2f ADF(4) %.2f ADF(AIC p=%d) %.2f | joint speed %.4f (t %.2f) lag %.4f (t %.2f) | R89 %.4f, %.4f (%s) | S3 t %.2f%s\n', lab{i}, bs(2), ...
      adf(gs, inr, 1), adf(gs, inr, 4), pa, ta, E.b(1), E.t(1), E.b(2), E.t(2), pr(1), pr(2), heldlab(hd), t3, repmat('  [INSIDE THE LAUNCH WINDOW]', 1, inwin(j)));
end
s3f = abs(K10(:, 8)) >= 1.96; formdiff = numel(unique(K10(:, 6))) > 1 || numel(unique(K10(:, 7))) > 1;
k10fires = any(s3f) || formdiff || any(inwin);    % provisional decision 2026-12-03: a date of the set inside the launch window makes K10 FIRE
inwtxt = ternary(any(inwin), jn(lab(DS(inwin)), ','), 'none');
hl = lab(DS(K10(:, 7) == 1)); al = lab(DS(K10(:, 7) == 0)); hs = lab(DS(K10(:, 6) == 1));
r89txt = sprintf('lag held at %s; lag adopted at %s', jn(hl), jn(al));
if ~isempty(hs), r89txt = sprintf('%s; speed held at %s', r89txt, jn(hs)); end
P('K10: %s s3_fail=%s r89_form=<%s> speed_range=%.4f..%.4f inwin=%s\n', ternary(k10fires, 'FIRES', 'PASS'), jn(lab(DS(s3f)), ','), r89txt, min(K10(:, 4)), max(K10(:, 4)), inwtxt);
if any(inwin)   % a report beside K10 (decides nothing): the same read on the dates outside the window only
    ow = ~inwin(:); s3o = s3f & ow; fdo = numel(unique(K10(ow, 6))) > 1 || numel(unique(K10(ow, 7))) > 1;
    P('  K10 read on the %d dates outside the window only (report, decides nothing): %s s3_fail=%s r89_form_differs=%d speed_range=%.4f..%.4f\n', sum(ow), ...
      ternary(any(s3o) || fdo, 'would FIRE', 'would PASS'), jn(lab(DS(s3o)), ','), fdo, min(K10(ow, 4)), max(K10(ow, 4)));
end

% ================================================================= S4 the step
P('\n=== S4: THE STEP (a levels regression on trending series: the standard error is a SCALE, not a test) ===\n');
[bS, seS] = ols_nw(lm(inr) - core(inr), [ones(T, 1), double(rows >= iA)], 8);
P('  rule A %s: delta %+.4f (Newey-West(8) s.e. %.4f), constant %.6f; rule B %s: delta %+.4f\n', lab{iA}, bS(2), seS(2), bS(1), lab{iB}, bB(2));

% ================================================================= S5 reads that decide nothing
P('\n=== S5: READS THAT DECIDE NOTHING ===\n');
one = ones(n, 1);
for f = 1:5
    E = ecm_fit(yE, G(f).gap, dlm, gm, G(f).kecm, one);
    P('  intercept in the host, %-40s %+.5f (t %.2f); lag with it %.4f (t %.2f)\n', G(f).nm, E.b(3), E.t(3), E.b(2), E.t(2));
end
diad = dd(iad); yC = dlm - gm - (diad - gm); Xs = [Lg(gA0, 1), Lg(dlm, 1) - gm, one]; ks = inrng & isfinite(yC) & all(isfinite(Xs), 2); [bs_, ~] = ols_nw(yC(ks), Xs(ks, :), 0);
es = yC(ks) - Xs(ks, :)*bs_; Vs = ((es'*es)/(sum(ks) - 3))*inv(Xs(ks, :)'*Xs(ks, :));
P('  the seam read (AU_G_IAD set to au_g_m/100 on history): intercept %+.5f (t %.2f); history means dlog M %.5f, dIAD %.5f, AU_G_IAD %.5f, au_g_m/100 %.5f\n', bs_(3), bs_(3)/sqrt(Vs(3, 3)), ...
  mean(dlm(inr & isfinite(dlm))), mean(diad(inr & isfinite(diad))), mean(giad(inr & isfinite(giad))), gm);
srt = dd(gne*rne + ge*rpe + chi*yhl);
for f = [1 4]
    E = ecm_fit(yE, G(f).gap, dlm, gm, G(f).kecm, srt); P('  a short-run term in the change of (M* - c - IAD), %-40s %+.4f (t %.2f); speed %.4f lag %.4f\n', G(f).nm, E.b(3), E.t(3), E.b(1), E.b(2));
    E = ecm_fit(yE, G(f).gap, dlm, gm, G(f).kecm & ~covq, zeros(n, 0)); P('  the ECM excluding 2020-21, %-40s speed %.4f (t %.2f) lag %.4f (t %.2f) T %d\n', G(f).nm, E.b(1), E.t(1), E.b(2), E.t(2), E.n);
end
cx = gne*rne + ge*rpe + chi*yhl; [gI, bI] = tgt_fit(lm, cx, inr, inr, iad);
P('  the free index elasticity: %.4f; its gap ADF(1) %.2f ADF(4) %.2f (closed by the principal, 2026-08-20: read only)\n', bI(2), adf(gI, inr, 1), adf(gI, inr, 4));
cn = mabs*iad + ge*rpe + chi*yhl; [gN, bN] = tgt_fit(lm, cn, inr, inr, rne);
P('  the free non-energy price elasticity: %.4f against the imposed %.4f; its gap ADF(1) %.2f ADF(4) %.2f\n', bN(2), gne, adf(gN, inr, 1), adf(gN, inr, 4));
[gT, bT] = tgt_fit(lm, core, inr, inr, (1:n)'); P('  a linear trend in the target (K6: not growth neutral, never adopted): %+.5f /q; gap ADF(1) %.2f ADF(4) %.2f\n', bT(2), adf(gT, inr, 1), adf(gT, inr, 4));
win = (rlast - 11):rlast;
for f = [1 3 4 5]
    gp = G(f).gap; P('  launch %s, %-40s raw gap %+.4f | 12-quarter mean %+.4f | difference (the re-based gap) %+.4f\n', lab{rlast}, G(f).nm, gp(rlast), mean(gp(win)), gp(rlast) - mean(gp(win)));
end
P('  (b2) constant fitted to 2019Q4: %.10f (shipped %.10f)\n', bB2(1), c0);

% ================================================================= probe controls
P('\n=== PROBE CONTROLS ===\n');
[gP, bP] = tgt_fit(lm, core, inr, inr, double(rr >= ipl)); [tP, pP] = adf_aic(gP, inr, 6); tP3 = s3(gP);
plS1fail = ~(tP < CVf(1, 1)); plS3fail = abs(tP3) >= 1.96;
P('  PLACEBO step 2012Q1: delta %+.4f | ADF(AIC p=%d) %.2f against the fixed-date 5 %% %.2f (rule A 5 %% %.2f), ADF(1) %.2f ADF(4) %.2f | S3 t %.2f | fails S1: %d, fails S3: %d -> %s\n', ...
  bP(2), pP, tP, CVf(1, 1), CVb(1, 1), adf(gP, inr, 1), adf(gP, inr, 4), tP3, plS1fail, plS3fail, ternary(plS1fail && plS3fail, 'CONTROL HOLDS', 'CONTROL FAILS'));
eA = gA(rows); sig = std(eA(2:end) - 0.83*eA(1:end-1));
[pow, phit, ppass] = mc_power(T, ndpow, 0.83, sig, 0.10, 108, ilo - rows(1) + 1, ihi - rows(1) + 1, CVb(1, 1));
P('  PLANTED STEP: AR(1) 0.83, innovation s.d. %.5f (the rule-A gap''s own, at 0.83 -- the spec does not fix the scale; this choice is disclosed), step +0.10 at row 108 of %d, %d draws:\n', sig, T, ndpow);
P('    dated within four quarters %.3f; rule A statistic below rule A 5 %% %.3f; both %.3f -> %s (bar 0.80)\n', phit, ppass, pow, ternary(pow >= 0.80, 'HAS POWER', 'NO POWER HERE'));

% ================================================================= K lines and the verdict
P('\n=== K LINES (specs/OE1_SPEC.md section 7) ===\n');
k1 = ternary(cA5, 'CANDIDATE', ternary(cA10, 'FOR_THE_PRINCIPAL', 'NOT_ADOPTED')); why = {}; if cA10 && ~cA5, why{end+1} = 'K1 rule A between 5 % and 10 %'; end
P('K1: rule A %s (%.2f against 5 %% %.2f, 10 %% %.2f); rule B %s (%.2f against its own 5 %% %.2f) -> (c) %s\n', passlab(statA, CVb(:, 1)), statA, CVb(1, 1), CVb(2, 1), passlab(statB, CVb(:, 4)), statB, CVb(1, 4), k1);
vc = k1;
if cB5 ~= cA5, vc = 'FOR_THE_PRINCIPAL'; why{end+1} = 'K1 rules A and B disagree at 5 %'; end
k2 = abs(s3A) < 1.96 && pow >= 0.80;
P('K2: S3 at rule A %.2f (%s), planted-step power %.3f (%s) -> %s\n', s3A, ternary(abs(s3A) < 1.96, 'pass', 'FAIL'), pow, ternary(pow >= 0.80, 'pass', 'FAIL: the test has no power here'), ternary(k2, 'PASS', 'FAILS'));
if ~k2, why{end+1} = 'K2 fails (my reading: (c) cannot then be a candidate; it goes to the principal)'; if strcmp(vc, 'CANDIDATE'), vc = 'FOR_THE_PRINCIPAL'; end, end
k9 = abs(iA4 - iA) <= 4; P('K9: %s (the date moves %d quarters when the last four are dropped)\n', ternary(k9, 'PASS', 'FIRES'), iA4 - iA);
if ~k9, why{end+1} = 'K9 fires'; if strcmp(vc, 'CANDIDATE'), vc = 'FOR_THE_PRINCIPAL'; end, end
if k10fires, why{end+1} = ternary(any(inwin), sprintf('K10 fires (dates of the set inside the launch window: %s)', inwtxt), 'K10 fires'); if strcmp(vc, 'CANDIDATE'), vc = 'FOR_THE_PRINCIPAL'; end, end
b2pass = s1(3, 1) < CVp(1, 1); b1pass = s1(2, 1) < CVp(1, 1);
P('K3: (b2) gap ADF(AIC) %.2f against 5 %% %.2f: %s; (b1) %.2f: %s; (b) is a fallback, FOR THE PRINCIPAL only; (b1) is not offered if (b2) passes\n', s1(3, 1), CVp(1, 1), ternary(b2pass, 'pass', 'fail'), s1(2, 1), ternary(b1pass, 'pass', 'fail'));
if ~strcmp(vc, 'NOT_ADOPTED'), form = 'c'; verdict = vc;
elseif b2pass, form = 'b2'; verdict = 'FOR_THE_PRINCIPAL'; why{end+1} = '(c) not adopted by K1; (b2) passes its gap test (K3: for the principal only)';
else, form = 'none'; verdict = 'NOT_ADOPTED'; why{end+1} = '(c) not adopted by K1; (b2) fails its gap test';
    if b1pass, why{end+1} = 'K3: (b1) passes its gap test and is offered FOR THE PRINCIPAL (the token has no b1 form)'; end
end
if ~(plS1fail && plS3fail), why{end+1} = 'the placebo control FAILED: the instrument may not discriminate'; end
P('OE1 VERDICT: form %s, %s; reasons: %s\n', form, verdict, jn(why, '; '));
P('the pairs (R89 as coded, K4): rule A (c) %.10f, %.10f | rule B (c) %.10f, %.10f | (b2) %.10f, %.10f | (b1) %.10f, %.10f\n', PAIR(4, :), PAIR(5, :), PAIR(3, :), PAIR(2, :));
P('OE1 PROBE: DONE form=%s verdict=%s dateA=%s pairA=%.10f,%.10f dateB=%s pairB=%.10f,%.10f pairB2=%.10f,%.10f k10=%s inwin=%s\n', form, verdict, lab{iA}, PAIR(4, :), lab{iB}, PAIR(5, :), PAIR(3, :), ternary(k10fires, 'FIRES', 'PASS'), inwtxt);
end

% ===================================================================== helpers
function say(fid, varargin), fprintf(1, varargin{:}); fprintf(fid, varargin{:}); end
function v = one_value(PJ, nm), j = find(strcmp({PJ.name}, nm)); assert(numel(j) == 1, 'oe1_probe: parameter %s found %d times in the model object', nm, numel(j)); v = PJ(j).value; end
function v = Lg(x, k), v = [nan(k, 1); x(1:end-k)]; end
function v = dd(x), v = [NaN; diff(x)]; end
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
function s = jn(c, sep), if nargin < 2, sep = ' '; end, if isempty(c), s = '-'; else, s = strjoin(reshape(c, 1, []), sep); end, end
function s = passlab(t, cv), if t < cv(1), s = 'PASS at 5 %'; elseif t < cv(2), s = 'between 5 % and 10 %'; else, s = 'FAIL at 10 %'; end, end
function s = heldlab(hd), lb = {'speed adopted', 'speed held'; 'lag adopted', 'lag held'}; s = sprintf('%s, %s', lb{1, 1 + hd(1)}, lb{2, 1 + hd(2)}); end
function [gp, b] = tgt_fit(lm, core, inr, k, extra)
% the target constant (and any extra term) re-fitted by OLS of (log M - target terms) over the rows k; the gap M* - log M on the target rows
n = numel(lm); X = [ones(n, 1), extra]; kk = k(:) & all(isfinite(X), 2) & isfinite(lm - core);
b = X(kk, :)\(lm(kk) - core(kk)); gp = X*b + core - lm; gp(~inr) = NaN;
end
function E = ecm_fit(yE, gap, dlm, gm, k, extra)
% imports.m:209-213: yE on [gap(-1), dlog M(-1) - g] (+ extra), no constant, classical t; Newey-West(4) beside
X = [Lg(gap, 1), Lg(dlm, 1) - gm, extra]; kk = k(:) & isfinite(yE) & all(isfinite(X), 2); y = yE(kk); X = X(kk, :);
b = X\y; e = y - X*b; nn = numel(y); se = sqrt(diag(((e'*e)/(nn - size(X, 2)))*inv(X'*X))); [~, seN] = ols_nw(y, X, 4);
E = struct('b', b, 'se', se, 't', b./se, 'tnw', b./seN, 'n', nn, 'y', y, 'X', X);
end
function [pair, held, tC, seC] = r89(E, port)
% imports.m:215-229 exactly: |t| >= 1.96 adopts; if one is insignificant it keeps its PORTED value and the other is re-fitted conditional on it
bE = E.b(1:2); tE = E.t(1:2); XE = E.X(:, 1:2); y = E.y; sigE = abs(tE) >= 1.96; bC = bE; tC = tE; seC = E.se(1:2);
if any(sigE) && ~all(sigE)
    j = find(sigE); i0 = find(~sigE); yC = y - XE(:, i0)*port(i0); xC = XE(:, j);
    bj = xC\yC; ej = yC - xC*bj; sej = sqrt(((ej'*ej)/(numel(yC) - 1))/(xC'*xC)); bC(j) = bj; tC(j) = bj/sej; seC(j) = sej; sigE(j) = abs(tC(j)) >= 1.96;
end
pair = port(:); held = true(2, 1);
for i = 1:2, if sigE(i), pair(i) = bC(i); held(i) = false; end, end
end
function t = s3_t(yE, gap, dlm, gm, k, post)
E = ecm_fit(yE, gap, dlm, gm, k, Lg(gap, 1).*post); t = E.t(3);
end
% ---- copied from emp_reads.m (adf, adf_aic, ols_nw), unchanged
function [t, nn] = adf(x, smp, p, trend)
if nargin < 4, trend = false; end
dx = [NaN; diff(x)]; Lg_ = @(v, k) [nan(k, 1); v(1:end-k)];
X = [ones(numel(x), 1), Lg_(x, 1)]; for k = 1:p, X = [X, Lg_(dx, k)]; end %#ok<AGROW>
if trend, X = [X, (1:numel(x))']; end
ok = smp(:) & all(isfinite([dx X]), 2); b = X(ok, :)\dx(ok); e = dx(ok) - X(ok, :)*b; nn = nnz(ok);
s2 = (e'*e)/(nn - size(X, 2)); V = s2*inv(X(ok, :)'*X(ok, :)); t = b(2)/sqrt(V(2, 2));
end
function [t, pbest] = adf_aic(x, smp, pmax)
dx = [NaN; diff(x)]; Lg_ = @(v, k) [nan(k, 1); v(1:end-k)]; Xm = [ones(numel(x), 1), Lg_(x, 1)]; for k = 1:pmax, Xm = [Xm, Lg_(dx, k)]; end %#ok<AGROW>
ok = smp(:) & all(isfinite([dx Xm]), 2); aic = inf(pmax + 1, 1);
for p = 0:pmax, X = Xm(ok, 1:2+p); e = dx(ok) - X*(X\dx(ok)); aic(p+1) = log((e'*e)/nnz(ok)) + 2*size(X, 2)/nnz(ok); end
[~, i] = min(aic); pbest = i - 1; t = adf(x, smp, pbest);
end
function [b, se, V] = ols_nw(y, X, Lmax)
k = isfinite(y) & all(isfinite(X), 2); y = y(k); X = X(k, :);
b = X\y; e = y - X*b; XtXi = inv(X'*X); S = (X.*e)'*(X.*e);
for l = 1:Lmax, G = (X(l+1:end, :).*e(l+1:end))'*(X(1:end-l, :).*e(1:end-l)); S = S + (1 - l/(Lmax + 1))*(G + G'); end
V = XtXi*S*XtXi; se = sqrt(diag(V));
end
% ---- the simulations (mc_cv of emp_reads.m, extended): a contiguous series with no missing quarter
function [a, p] = fast_adf(e, pmax)
% a = [ADF(AIC lag), ADF(1), ADF(4)] with a constant; the AIC lag chosen on the common (pmax) sample, as adf_aic; p = that lag
T = numel(e); dx = [NaN; diff(e)]; Xm = ones(T, 2 + pmax); Xm(:, 2) = [NaN; e(1:end-1)];
for k = 1:pmax, Xm(:, 2 + k) = [nan(k, 1); dx(1:end-k)]; end
c = (pmax + 2):T; y = dx(c); [Q, R] = qr(Xm(c, :), 0); %#ok<ASGLU>
qy = Q'*y; ss = y'*y - cumsum(qy.^2); nc = numel(c); aic = log(ss(2:end)/nc) + 2*(2:2 + pmax)'/nc;
[~, i] = min(aic); p = i - 1;
a = [adft(Xm, dx, p), adft(Xm, dx, 1), adft(Xm, dx, 4)];
end
function t = adft(Xm, dx, p)
T = numel(dx); c = (p + 2):T; X = Xm(c, 1:2 + p); y = dx(c); b = X\y; e = y - X*b; V = ((e'*e)/(numel(y) - size(X, 2)))*inv(X'*X); t = b(2)/sqrt(V(2, 2));
end
function Q = mc_plain(T, R)
v = zeros(R, 3); for r = 1:R, v(r, :) = fast_adf(cumsum(randn(T, 1)), 6); end
Q = pct(v);
end
function Q = mc_fixed(T, R, i)
v = zeros(R, 3);
for r = 1:R, x = cumsum(randn(T, 1)); e = x; e(1:i-1) = x(1:i-1) - mean(x(1:i-1)); e(i:T) = x(i:T) - mean(x(i:T)); v(r, :) = fast_adf(e, 6); end
Q = pct(v);
end
function Q = mc_break(T, R, ilo, ihi)
% per draw: rule A = the statistics at the date of the smallest sum of squares; rule B = the minimum of each statistic over the dates
v = zeros(R, 6);
for r = 1:R
    x = cumsum(randn(T, 1)); cs = cumsum(x); tot = cs(T); best = inf; aA = []; mB = inf(1, 3);
    for i = ilo:ihi
        e = x - cs(i-1)/(i-1); e(i:T) = x(i:T) - (tot - cs(i-1))/(T - i + 1); s = e'*e; a = fast_adf(e, 6);
        if s < best, best = s; aA = a; end
        mB = min(mB, a);
    end
    v(r, :) = [aA, mB];
end
Q = pct(v);
end
function [pow, hit, pass] = mc_power(T, R, rho, sig, step, i0, ilo, ihi, cv5)
h = false(R, 1); p = false(R, 1); tt = (1:T)';
for r = 1:R
    u = zeros(T, 1); u(1) = sig/sqrt(1 - rho^2)*randn; for t = 2:T, u(t) = rho*u(t-1) + sig*randn; end
    x = u + step*(tt >= i0); cs = cumsum(x); tot = cs(T); best = inf; iA = 0;
    for i = ilo:ihi
        s = x'*x - cs(i-1)^2/(i-1) - (tot - cs(i-1))^2/(T - i + 1);
        if s < best, best = s; iA = i; end
    end
    e = x - cs(iA-1)/(iA-1); e(iA:T) = x(iA:T) - (tot - cs(iA-1))/(T - iA + 1); a = fast_adf(e, 6);
    h(r) = abs(iA - i0) <= 4; p(r) = a(1) < cv5;
end
pow = mean(h & p); hit = mean(h); pass = mean(p);
end
function Q = pct(v)
v = sort(v, 1); R = size(v, 1); Q = v([round(0.05*R), round(0.10*R)], :);   % the emp_reads.m convention: the sorted value at 5 % and 10 % of R
end
