function co4_house_price_candidates()
% co4_house_price_candidates -- Programme CO, row CO4 (spec: research/model_build/programmes/close_out_2026-11-13/specs/CO4_CO5_CO6_SPEC.md, CO4.3-CO4.5).
% OFFLINE. Reads a COPY of auspac/data/dbase_updated.mat; changes nothing. Run AFTER the battery (the pilot rewrites dbase_updated.mat).
%
%   cd auspac/blocks; matlab -batch "addpath('<abs path to tools>'); co4_house_price_candidates"        (CWD = auspac/blocks, call by name)
%
% The frame is rebuilt exactly as auspac/blocks/dwelling.m builds it (lines 188-266, 284), not taken from the dbase's later columns.
% Control first: the shipped law's OLS must reproduce the NTL2 pilot print and the compiled parameters, else CONTROL FAILED and stop (kill K1).
% Candidates in the spec's order: A, B (B0 cross-check), C = C2 (C1 cross-check), D (D-prime sensitivity), then the fallback E.
% Report: research/model_build/programmes/close_out_2026-11-13/evidence/co4_house_price_candidates.txt     Last console line: CO4 ESTIMATES: DONE

here  = fileparts(mfilename('fullpath'));
evdir = fullfile(here, '..', 'evidence'); if ~isfolder(evdir), mkdir(evdir); end
outf  = fullfile(evdir, 'co4_house_price_candidates.txt');
fid   = fopen(outf, 'w'); assert(fid > 0, 'co4: cannot open %s', outf);
fcl   = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});

% ---- environment ---------------------------------------------------------------------------------------------------------------
assert(isfile(fullfile(pwd, 'h2a_pick.m')) && isfile(fullfile(pwd, 'dwelling.m')), 'co4: run with CWD = auspac/blocks (dwelling.m not found in %s)', pwd);
aus = fullfile(pwd, '..'); repo = fullfile(pwd, '..', '..');
addpath(aus);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
assert(~isempty(which('auspac_cut')) && ~isempty(which('auspac_min_obs')), 'co4: auspac_cut / auspac_min_obs not on the path');
src = fullfile(aus, 'data', 'dbase_updated.mat'); assert(isfile(src), 'co4: %s not found', src);
sd  = dir(src);
tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db  = dseries(tmp);

P('co4_house_price_candidates  (spec CO4.3-CO4.5)   run %s\n', char(datetime('now')));
P('dbase_updated.mat mtime %s, %d bytes (read from a copy)\n', sd.date, sd.bytes);
[st, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
P('model_facts --stamp (status %d): %s\n', st, strtrim(txt));
P('Units: AU_I_GAP, AU_PI_GAP, AU_PIBAR, AU_PITAR_EFF, AU_I_LH, AU_I10Y_GAP, AU_RKB_GAP are %%/q; every rate regressor below is /100 (fraction/q); exp2y is %% p.a. (/4 is the visible bridge).\n');
P('NOTE on the long-run line: LR = 100*0.0025*(alpha/lambda - theta_uc), the spec CO4.2 table (shipped -6.80 direct, -1.00 target, -7.80 total). The sentence in CO4.4 step 4 writes (alpha/lambda + theta_uc)*(-0.0025), which has the opposite sign on the direct leg and contradicts that table; the table is used.\n\n');

% ---- reference values, read and never typed ------------------------------------------------------------------------------------
PJ    = jsondecode(fileread(fullfile(aus, 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
AJ    = jsondecode(fileread(fullfile(aus, 'aux', 'auspac_model_object.json')));
pcomp = @(nm) AJ.param(find(strcmp({AJ.param.name}, nm), 1)).value;
rho_r = pprod('rho_ph'); al_r = pprod('alpha_ph_r'); lam_r = pprod('lambda_ph'); hd_r = pprod('alpha_ph_hd');
rho_uc = pprod('rho_uc_tr'); th_uc = pprod('theta_uc'); th_s = pprod('theta_stamp');
lh_anchor = pprod('i_ss') + (1 - pprod('omega_lh'))*pprod('tp_ss') + pprod('spread_lh');
shp = struct('rho', pcomp('au_rho_ph'), 'lam', pcomp('au_lambda_ph'), 'hd', pcomp('au_alpha_ph_hd'), 'r', pcomp('au_alpha_ph_r'), 'lh', pcomp('au_lh_anchor'));
P('Reference (ported/model_object.json): rho %.4f  alpha_r %.4f  lambda %.4f  alpha_hd %.4f  rho_uc_tr %.4f  theta_uc %.4f  theta_stamp %.4f  lh_anchor (derived) %.4f\n', rho_r, al_r, lam_r, hd_r, rho_uc, th_uc, th_s, lh_anchor);
P('Shipped (auspac_model_object.json): rho %.16g  lambda %.16g  alpha_hd %.16g  alpha_r %.16g  au_lh_anchor %.4f\n\n', shp.rho, shp.lam, shp.hd, shp.r, shp.lh);
assert(abs(lh_anchor - shp.lh) < 1e-9, 'co4: the derived lending-rate anchor %.6f differs from the compiled au_lh_anchor %.6f', lh_anchor, shp.lh);

% ---- the block frame, as dwelling.m builds it ------------------------------------------------------------------------------------
n  = db.nobs; g = @(nm) col(db, nm);
need = {'AU_I_GAP','AU_PI_GAP','AU_HD_GAP','AU_PQ','AU_PIBAR','AU_PITAR_EFF','AU_I_LH','AU_I10Y_GAP','AU_RKB_GAP','AU_I_US','AU_PI_US'};
for k = 1:numel(need), assert(ismember(need{k}, db.name), 'co4: dbase_updated lacks %s', need{k}); end
d1 = sscanf(char(db.dates(1)), '%dQ%d'); assert(numel(d1) == 2, 'co4: cannot parse the dbase start date');
kq = d1(1)*4 + d1(2) - 1 + (0:n-1)';                 % integer quarter key year*4+quarter-1 (dwelling.m: m2_kr)

% dwelling.m:188-193 -- the stamp-duty gap (data)
m2_T = auspac_cut(readtable(fullfile(repo, 'data', 'tax_rates_q.csv'), 'TextType', 'string'), 'tax_rates_q.csv');
m2_k = str2double(extractBefore(m2_T.date, 'Q'))*4 + str2double(extractAfter(m2_T.date, 'Q')) - 1;
m2_c = @(cn) arrayfun(@(k) h2a_pick(m2_T.(cn), m2_k, k), kq);
m2_pp = m2_c('prop_gap')/4; m2_sp = m2_c('stamp_gap');
f2 = find(isfinite(m2_pp), 1, 'last'); m2_pp(f2+1:end) = m2_pp(f2); f2 = find(isfinite(m2_sp), 1, 'last'); m2_sp(f2+1:end) = m2_sp(f2);
assert(all(isfinite([m2_pp; m2_sp])), 'co4: the property-tax data do not cover the window');

% dwelling.m:196-203 -- the user-cost trend on the realised-deflated real rate
uc_rr = (g('AU_I_GAP') - g('AU_PI_GAP'))/100;
uc_tr = ucbuild(uc_rr, rho_uc, n);

% dwelling.m:219-261 -- the real house price, de-trended; its change
ph_T  = auspac_cut(readtable(fullfile(repo, 'data', 'house_price_q.csv')), 'house_price_q.csv');
ph_d  = datetime(ph_T.date);
ph_q  = year(ph_d)*4 + floor((month(ph_d)-1)/3);
ph_v  = log(ph_T.ph_spliced(:));
ph_al = nan(n, 1);
for t = 1:n
    j = find(ph_q == kq(t), 1);
    if ~isempty(j), ph_al(t) = ph_v(j); end
end
assert(sum(isfinite(ph_al)) > auspac_min_obs(100), 'co4: the house-price join matched only %d of %d quarters', sum(isfinite(ph_al)), n);
ph_re = ph_al - log(g('AU_PQ')); ph_ok = isfinite(ph_re);
ph_idx = (1:n)'; ph_b = [ones(sum(ph_ok), 1) ph_idx(ph_ok)] \ ph_re(ph_ok);
ph_gp = nan(n, 1); ph_gp(ph_ok) = ph_re(ph_ok) - ([ones(sum(ph_ok), 1) ph_idx(ph_ok)] * ph_b);
ph_dl = [NaN; diff(ph_gp)];

% dwelling.m:264-266 -- the equilibrium level
ph_eqh = nan(n, 1);
ph_eqh(2:end) = -th_uc*uc_tr(1:end-1) - th_s*m2_sp(1:end-1);

F = struct('dl', ph_dl, 'gp', ph_gp, 'eqh', ph_eqh, 'hd', g('AU_HD_GAP'), 'uc', uc_tr, 'sp', m2_sp, 'n', n);

% dwelling.m:284 -- the shipped sample, and the two others the spec prints
t_all = (find(kq == 1995*4):n)'; assert(~isempty(t_all), 'co4: 1995Q1 not in the frame');
cvm   = kq(t_all) >= 2020*4 & kq(t_all) <= 2021*4 + 3;
SM = {'ship', t_all(~cvm); 'full', t_all; 'to2019Q4', t_all(kq(t_all) <= 2019*4 + 3)};
SL = {'ex 2020-21 (shipped)', 'full (1995Q1 on)', 'to 2019Q4'};
assert(numel(SM{2,2}) - numel(SM{1,2}) == 8 && ~any(kq(SM{1,2}) >= 2020*4 & kq(SM{1,2}) <= 2021*4 + 3), 'co4: the sample masks are wrong (the 2020Q1-2021Q4 window should hold 8 quarters)');
P('Frame: %d quarters from %s to %s; regression rows before the finiteness filter: shipped %d, full %d, to 2019Q4 %d\n', n, qstr(kq(1)), qstr(kq(end)), numel(SM{1,2}), numel(SM{2,2}), numel(SM{3,2}));

% ---- the survey expectation (data/real_rate_q.csv, joined on the DATE key, never by position) ------------------------------------
% RULING (coordinator, 2026-11-13): exp2y is blank in Q1 and Q2 of 1995-2004 (the survey ran twice a year). Two treatments, both run:
%   PRIMARY    carry the last observed survey value FORWARD into the blank quarters (never backward); rows with no earlier observation are dropped and counted.
%   ROBUSTNESS drop every row where exp2y is not observed in the quarter the regressor reads (t-1); no filling.
rq = auspac_cut(readtable(fullfile(repo, 'data', 'real_rate_q.csv'), 'TextType', 'string'), 'real_rate_q.csv');
assert(all(ismember({'date', 'exp2y'}, rq.Properties.VariableNames)), 'co4: real_rate_q.csv lacks date / exp2y');
rq_k = str2double(extractBefore(rq.date, 'Q'))*4 + str2double(extractAfter(rq.date, 'Q')) - 1;
assert(all(isfinite(rq_k)), 'co4: real_rate_q.csv has a date that does not parse');
exp2y_r = arrayfun(@(k) h2a_pick(rq.exp2y, rq_k, k), kq);          % as observed
nfx = find(isfinite(exp2y_r));
exp2y_p = exp2y_r;                                                  % PRIMARY: last observation carried forward only
for t = 2:n
    if ~isfinite(exp2y_p(t)) && isfinite(exp2y_p(t-1)), exp2y_p(t) = exp2y_p(t-1); end
end
% the assertion that replaces "finite on every regression row": the PRIMARY series is finite from its first observation to the end of the frame
assert(all(isfinite(exp2y_p(nfx(1):end))), 'co4: the carried-forward exp2y is not finite after its first observation');
assert(all(exp2y_p(isfinite(exp2y_r)) == exp2y_r(isfinite(exp2y_r))), 'co4: the carry-forward changed an observed value');
xe_p = exp2y_p/4 - g('AU_PIBAR');                     % x_e = exp2y/4 - AU_PIBAR (the /4 bridge visible), %/q: PRIMARY
xe_r = exp2y_r/4 - g('AU_PIBAR');                     % ROBUSTNESS: unobserved quarters stay NaN
P('exp2y: %d of %d frame quarters observed, first %s, last %s; %d quarters inside that span are blank (Q1 %d, Q2 %d, Q3 %d, Q4 %d) and are filled by the PRIMARY carry-forward; quarters before %s stay non-finite\n\n', ...
  numel(nfx), n, qstr(kq(nfx(1))), qstr(kq(nfx(end))), sum(~isfinite(exp2y_r(nfx(1):nfx(end)))), ...
  sum(~isfinite(exp2y_r(nfx(1):nfx(end))) & mod(kq(nfx(1):nfx(end)), 4) == 0), sum(~isfinite(exp2y_r(nfx(1):nfx(end))) & mod(kq(nfx(1):nfx(end)), 4) == 1), ...
  sum(~isfinite(exp2y_r(nfx(1):nfx(end))) & mod(kq(nfx(1):nfx(end)), 4) == 2), sum(~isfinite(exp2y_r(nfx(1):nfx(end))) & mod(kq(nfx(1):nfx(end)), 4) == 3), qstr(kq(nfx(1))));

% ---- candidate regressors (CO4.3), each in a PRIMARY and a ROBUSTNESS version -----------------------------------------------------
bld = @(xe) deal((g('AU_I_GAP') - xe)/100, (g('AU_I_LH') - lh_anchor - g('AU_PITAR_EFF') - xe)/100, (g('AU_I10Y_GAP') - xe)/100);
[rrA_p, rrB_p, rrC2_p] = bld(xe_p); [rrA_r, rrB_r, rrC2_r] = bld(xe_r);
rrB0 = (g('AU_I_LH') - lh_anchor - g('AU_PITAR_EFF') - g('AU_PI_GAP'))/100;
rrC1 = g('AU_RKB_GAP')/100;
ucA_p = ucbuild(rrA_p, rho_uc, n); ucA_r = ucbuild(rrA_r, rho_uc, n);   % Dp: robustness keeps the block's own carry rule inside the recursion; rows additionally need exp2y observed at t-1
% columns: 1 id, 2 label, 3 uses x_e, 4 kind, 5 rate (PRIMARY), 6 rate (ROBUST), 7 uc (PRIMARY), 8 uc (ROBUST), 9 adoption id, 10 threshold, 11 required-finite series (PRIMARY), 12 (ROBUST)
C = {'shipped', 'shipped law (realised deflator)', false, 'rate', uc_rr, uc_rr, [], [], '',  NaN, [], []; ...
     'A',  'A  (I_GAP - x_e)',                               true,  'rate', rrA_p,  rrA_r,  [], [], 'A', 1.96, [], []; ...
     'B',  'B  (I_LH - anchor - PITAR_EFF - x_e)',           true,  'rate', rrB_p,  rrB_r,  [], [], 'B', 2.50, [], []; ...
     'B0', 'B0 (I_LH - anchor - PITAR_EFF - PI_GAP) [cross-check of B]', false, 'rate', rrB0, rrB0, [], [], '', 2.50, [], []; ...
     'C1', 'C1 (RKB_GAP) [cross-check of C]',               false, 'rate', rrC1,   rrC1,   [], [], '', 2.50, [], []; ...
     'C2', 'C2 (I10Y_GAP - x_e)',                           true,  'rate', rrC2_p, rrC2_r, [], [], 'C', 2.50, [], []; ...
     'D',  'D  (user-cost split, theta estimated)',         false, 'D', [], [], uc_tr, uc_tr, 'D', 2.50, [], []; ...
     'Dp', 'Dp (D with uc_trend rebuilt on A) [sensitivity]', true, 'D', [], [], ucA_p, ucA_r, '', 2.50, xe_p, xe_r};
nc = size(C, 1);
RES = cell(nc, 3, 2, 2);                     % candidate, sample, form (1 no constant, 2 constant), treatment (1 PRIMARY, 2 ROBUSTNESS)
CTL = cell(nc, 3, 2, 2);                     % the shipped law re-run on EXACTLY the rows that candidate used
for ci = 1:nc
    for si = 1:3
        for fi = 1:2
            for tr = 1:2
                if tr == 2 && ~C{ci, 3}, RES{ci, si, fi, 2} = RES{ci, si, fi, 1}; continue, end
                RES{ci, si, fi, tr} = runcell(F, C(ci, :), SM{si, 2}, fi == 2, tr, rho_r, al_r, lam_r, th_uc, th_s);
                if C{ci, 3}, CTL{ci, si, fi, tr} = runcell(F, C(1, :), RES{ci, si, fi, tr}.rows, fi == 2, 1, rho_r, al_r, lam_r, th_uc, th_s); end
            end
        end
    end
end

% ---- C0, the control (must pass before anything else prints) ----------------------------------------------------------------------
R0 = RES{1, 1, 1, 1};
ib = @(nm) find(strcmp(R0.names, nm));
b_rho = R0.b(ib('rho')); b_al = R0.b(ib('alpha_r')); b_lam = R0.b(ib('lambda')); b_hd = R0.b(ib('alpha_hd'));
tA = R0.tanc(ib('alpha_r'));
hd_ship = hd_r*b_lam/lam_r;
chk = [R0.T == 118, ...
       abs(b_rho - shp.rho) <= 1e-6*abs(shp.rho), abs(b_lam - shp.lam) <= 1e-6*abs(shp.lam), abs(hd_ship - shp.hd) <= 1e-6*abs(shp.hd), ...
       abs(b_rho - 0.5645) < 1e-4, abs(b_al - 0.0037) < 1e-4, abs(b_lam - 0.0303) < 1e-4, abs(b_hd + 0.0506) < 1e-4, abs(tA - 3.40) < 0.01];
P('C0 CONTROL (shipped OLS, no constant, sample ex 2020-21):  T %d (118) | rho %.10f vs compiled %.10f | lambda %.10f vs compiled %.10f | alpha_hd rule %.10f vs compiled %.10f | alpha_r %+.4f (0.0037) | alpha_hd coef %+.4f (-0.0506) | t(alpha_r vs %.4f) %+.2f (+3.40)\n', ...
  R0.T, b_rho, shp.rho, b_lam, shp.lam, hd_ship, shp.hd, b_al, b_hd, al_r, tA);
P('C0 checks: T %d | rho(rel 1e-6) %d | lambda(rel 1e-6) %d | alpha_hd(rel 1e-6) %d | NTL2 print: rho %d alpha_r %d lambda %d alpha_hd %d t %d\n', double(chk));
if ~all(chk)
    j = find(~chk, 1);
    P('CONTROL FAILED: the shipped regression does not reproduce; first failing check is number %d in the order above. Nothing else is read (CO4 K1).\n', j);
    error('co4:control', 'CONTROL FAILED (CO4 K1)');
end
P('C0 PASSED\n\n');

% ---- sample sizes ------------------------------------------------------------------------------------------------------------------
P('Sample sizes T (no constant): shipped law %d / %d / %d (ex 2020-21 / full / to 2019Q4)\n', RES{1,1,1,1}.T, RES{1,2,1,1}.T, RES{1,3,1,1}.T);
for ci = 1:nc
    if ~C{ci, 3}, continue, end
    P('  %-4s PRIMARY T %d / %d / %d (rows dropped for want of an earlier observation: %d / %d / %d) | ROBUSTNESS T %d / %d / %d\n', C{ci, 1}, ...
      RES{ci,1,1,1}.T, RES{ci,2,1,1}.T, RES{ci,3,1,1}.T, RES{ci,1,1,1}.ndrop, RES{ci,2,1,1}.ndrop, RES{ci,3,1,1}.ndrop, RES{ci,1,1,2}.T, RES{ci,2,1,2}.T, RES{ci,3,1,2}.T);
end
P('\n');

% ---- the full print: one line per candidate x sample x form x treatment; each x_e candidate is followed by the shipped law on the same rows ---------------------
P('Each line: T, R2, DW, then every coefficient with (t against 0; t against its reference where one exists). References: rho %.4f, alpha_r %.4f, lambda %.4f, theta_uc %.4f. For the D split the coefficients are lambda, lambda*theta_uc, lambda*theta_s; theta-hat is delta-method.\n', rho_r, al_r, lam_r, th_uc);
for ci = 1:nc
    P('--- %s ---\n', C{ci, 2});
    for tr = 1:(1 + C{ci, 3})
        for si = 1:3
            for fi = 1:2
                tg = sprintf('%-4s %-20s %-5s', tern(C{ci, 3}, tern(tr == 1, 'PRIM', 'ROBU'), ''), SL{si}, tern(fi == 2, 'const', 'noc'));
                pline(P, tg, RES{ci, si, fi, tr}, th_uc, th_s);
                if C{ci, 3}, pline(P, '     control, shipped law on the same rows', CTL{ci, si, fi, tr}, th_uc, th_s); end
            end
        end
    end
end
P('\n');

% ---- adoption rule (CO4.5) + the coordinator''s added condition ---------------------------------------------------------------------
order = {'A', 'B', 'C', 'D'};
ids = C(:, 1);
lookup = @(aid) find(strcmp(C(:, 9), aid), 1);
P('Adoption rule: order A, B, C(=C2), D; first to pass is adopted and no later one is tried. Pass needs ALL of: (i) right sign (alpha<0; theta>0 for D); (ii) |t vs 0| >= 1.96 (A) or 2.50 (B, C, D) on the shipped sample;\n');
P('  (iii) the same sign on the full and the to-2019Q4 samples, |t| >= 1.0 on each; (iv) lambda-hat in (0,1), both roots inside the unit circle, lambda-hat rejects the reference %.4f at |t| >= 1.96 (shipped sample, no constant);\n', lam_r);
P('  (v) ADDED BY RULING: the ROBUSTNESS estimate (shipped sample, no constant, exp2y-observed rows only) has the same (right) sign; it applies to the candidates that use exp2y (A, B, C, Dp). All of (i)-(iv) are computed on PRIMARY (carry-forward).\n');
verdict = struct(); status = struct();
for oi = 1:numel(order)
    aid = order{oi}; ci = lookup(aid);
    rb = []; if C{ci, 3}, rb = RES{ci,1,1,2}; end
    [pass, why] = judge(RES{ci,1,1,1}, RES{ci,2,1,1}, RES{ci,3,1,1}, C{ci,10}, strcmp(aid, 'D'), lam_r, rb);
    status.(aid) = tern(pass, 'PASS', 'FAIL'); verdict.(aid) = why;
    P('Own test, %s: %s -- %s\n', aid, status.(aid), why);
end
% cross-checks (never a basis for adoption)
for xid = {'B0', 'C1', 'Dp'}
    ci = find(strcmp(ids, xid{1}), 1);
    rb = []; if C{ci, 3}, rb = RES{ci,1,1,2}; end
    [pass, why] = judge(RES{ci,1,1,1}, RES{ci,2,1,1}, RES{ci,3,1,1}, 2.50, strcmp(xid{1}, 'Dp'), lam_r, rb);
    P('Cross-check %s (the B/C/D rule applied, information only): %s -- %s\n', xid{1}, tern(pass, 'PASS', 'FAIL'), why);
end

% ---- fallback E (shipped form, shipped sample, no constant) -----------------------------------------------------------------------------
aE = al_r*b_lam/lam_r; seA = R0.se(ib('alpha_r')); tE = (b_al - aE)/seA;
P('Fallback E: alpha_E = alpha_ref*lambda-hat/lambda_ref = %.4f*%.4f/%.4f = %+.4f (spec predicts -0.1360); t = (alpha-hat - alpha_E)/se = (%+.4f - %+.4f)/%.4f = %+.2f (spec predicts +0.57); shipped value %.4f is rejected at t = %+.2f\n', ...
  al_r, b_lam, lam_r, aE, b_al, aE, seA, tE, shp.r, (b_al - shp.r)/seA);
ltE = 100*0.0025*(aE/b_lam - th_uc); ltS = 100*0.0025*(shp.r/b_lam - th_uc);
P('  long-run house-price response to +100 bp sustained: E %+.2f %%, shipped %+.2f %% (reference law %+.2f %%)\n\n', ltE, ltS, 100*0.0025*(al_r/lam_r - th_uc));

% ---- decisions: the one line per candidate -------------------------------------------------------------------------------------------
adopted = '';
for oi = 1:numel(order)
    aid = order{oi};
    if ~isempty(adopted)
        P('CO4 %s: REJECT (not tried for adoption: %s adopted earlier in the order; own test %s)\n', aid, adopted, status.(aid));
    elseif strcmp(status.(aid), 'PASS')
        adopted = aid; P('CO4 %s: ADOPT -- %s\n', aid, verdict.(aid));
    else
        P('CO4 %s: REJECT (%s)\n', aid, verdict.(aid));
    end
end
if ~isempty(adopted)
    P('CO4 E: REJECT (not needed: %s adopted)\n', adopted);
elseif abs(tE) < 1.96
    P('CO4 E: ADOPT (alpha_r = %+.4f = alpha_ref*lambda-hat/lambda_ref; the shipped-form fit does not reject it: t %+.2f)\n', aE, tE);
else
    P('CO4 E: REJECT (|t| = %.2f >= 1.96: keep %.4f and keep the disclosure, now naming the sixfold long-run inflation)\n', abs(tE), shp.r);
end

% ---- 2SLS for the first candidate that passes (A, B or C: they carry a rate column), on PRIMARY ---------------------------------------------
if ~isempty(adopted) && ~strcmp(adopted, 'D')
    ci = lookup(adopted); rc = C{ci, 5};
    t = SM{1, 2}; t1 = t - 1; t2 = t - 2; t3 = t - 3;
    rus = (g('AU_I_US') - g('AU_PI_US'))/100;
    y = F.dl(t); ec = -(F.gp(t1) - F.eqh(t1));
    Xo = [F.dl(t1), ec, F.hd(t1)]; z = rc(t1); W = [rc(t2), rc(t3), rus(t1)];
    kp = isfinite(y) & all(isfinite(Xo), 2) & isfinite(z) & all(isfinite(W), 2);
    [b2, se2, F1, T2] = tsls(y(kp), Xo(kp, :), z(kp), W(kp, :));
    P('2SLS for %s (PRIMARY; rate column on [own(-2), own(-3), (I_US - PI_US)(-1)], own(-k) read as the series lagged k quarters; (%%/q)/100): T %d, first-stage F (excluded instruments) %.2f | rho %+.4f (t %.2f) alpha_r %+.4f (se %.4f, t %.2f) lambda %+.4f (t %.2f) alpha_hd %+.4f (t %.2f)\n', ...
      adopted, T2, F1, b2(1), b2(1)/se2(1), b2(2), se2(2), b2(2)/se2(2), b2(3), b2(3)/se2(3), b2(4), b2(4)/se2(4));
elseif strcmp(adopted, 'D')
    P('2SLS: not run -- D has no direct rate column (the endogeneity sits in uc_trend)\n');
else
    P('2SLS: not run -- no candidate with a rate column (A, B, C) passed the rule\n');
end
P('CO4 ESTIMATES: DONE\n');
end

% ======================================================================== local functions ========================================================================
function say(fid, varargin)
fprintf(fid, varargin{:}); fprintf(varargin{:});
end

function v = col(db, nm)
v = db.(nm).data; v = v(:);
end

function s = tern(b, a, c)
if b, s = a; else, s = c; end
end

function s = qstr(k)
s = sprintf('%dQ%d', floor(k/4), mod(k, 4) + 1);
end

function uc_tr = ucbuild(rr, rho_uc, n)
% dwelling.m:196-203, verbatim in substance
uc_f  = isfinite(rr);
uc_tr = nan(n, 1); uc_i0 = find(uc_f, 1); uc_tr(1:uc_i0) = 0;
for t = uc_i0+1:n
    if uc_f(t-1), uc_tr(t) = rho_uc*uc_tr(t-1) + (1 - rho_uc)*rr(t-1);
    else,         uc_tr(t) = uc_tr(t-1); end
end
end

function R = runcell(F, c, t, wconst, tr, rho_r, al_r, lam_r, th_uc, th_s)
% one regression: candidate row c (columns documented in the main function); sample rows t; constant or not; tr = 1 PRIMARY series, 2 ROBUSTNESS series.
% Rows with a non-finite regressor are dropped, as the block's isfinite filter does; R.rows are the kept positions, R.ndrop counts the rows lost to the rate/required series only.
t1 = t - 1; t2 = t - 2; y = F.dl(t);
if strcmp(c{4}, 'rate')
    rc = c{4 + tr};
    X = [F.dl(t1), rc(t1), -(F.gp(t1) - F.eqh(t1)), F.hd(t1)];
    nm = {'rho', 'alpha_r', 'lambda', 'alpha_hd'}; anc = [rho_r, al_r, lam_r, NaN];
    ridx = 2; req = [];
else
    ucs = c{6 + tr};
    z1 = -F.gp(t1); z2 = -ucs(t2); z3 = -F.sp(t2);
    X = [F.dl(t1), z1, z2, z3, F.hd(t1)];
    nm = {'rho', 'lambda', 'lam_th_uc', 'lam_th_s', 'alpha_hd'}; anc = [rho_r, lam_r, NaN, NaN, NaN];
    ridx = 0; req = c{10 + tr};
    if strcmp(c{1}, 'D')   % the split must reproduce the shipped error-correction term exactly when theta is imposed
        ok = isfinite(F.gp(t1)) & isfinite(F.eqh(t1)) & isfinite(z2) & isfinite(z3);
        dd = -(F.gp(t1(ok)) - F.eqh(t1(ok))) - (z1(ok) + th_uc*z2(ok) + th_s*z3(ok));
        assert(isempty(dd) || max(abs(dd)) < 1e-12, 'co4: the D split does not reproduce the shipped EC term (max %.3e); the timing of uc_trend / stamp is wrong', max(abs(dd)));
    end
end
if wconst, X = [ones(numel(t), 1), X]; nm = [{'const'}, nm]; anc = [NaN, anc]; if ridx > 0, ridx = ridx + 1; end, end
R = struct('notrun', false, 'names', {nm}, 'kind', c{4}, 'id', c{1});
oth = true(size(X, 2), 1); if ridx > 0, oth(ridx) = false; end
okoth = isfinite(y) & all(isfinite(X(:, oth)), 2);
if ridx > 0, okreq = isfinite(X(:, ridx)); elseif ~isempty(req), okreq = isfinite(req(t1)); else, okreq = true(numel(t), 1); end
R.ndrop = sum(okoth & ~okreq);
kp = okoth & okreq & all(isfinite(X), 2);
R.rows = t(kp);
yk = y(kp); Xk = X(kp, :);
b = Xk \ yk; e = yk - Xk*b; T = numel(yk); k = size(Xk, 2);
s2 = (e'*e)/(T - k); V = s2*inv(Xk'*Xk); se = sqrt(diag(V)); %#ok<MINV>
R.b = b; R.se = se; R.V = V; R.T = T; R.t0 = b./se; R.tanc = (b - anc(:))./se; R.anc = anc(:);
R.R2 = 1 - (e'*e)/sum((yk - mean(yk)).^2); R.DW = sum(diff(e).^2)/sum(e.^2);
ib = @(s) find(strcmp(nm, s));
if strcmp(c{4}, 'rate')
    R.rho = b(ib('rho')); R.lam = b(ib('lambda')); R.alpha = b(ib('alpha_r')); R.t_alpha = R.t0(ib('alpha_r'));
    R.t_lam_anc = R.tanc(ib('lambda'));
    % long run, +100 bp sustained: the spec CO4.2 table's sign (direct leg alpha/lambda, target leg -theta_uc); CO4.4 step 4's prose has the direct leg's sign reversed
    R.lr = 100*0.0025*(R.alpha/R.lam - th_uc);
else
    i2 = ib('lambda'); i3 = ib('lam_th_uc'); i4 = ib('lam_th_s');
    R.rho = b(ib('rho')); R.lam = b(i2); R.t_lam_anc = R.tanc(i2);
    R.theta = b(i3)/b(i2); gr = [-b(i3)/b(i2)^2, 1/b(i2)]; R.se_theta = sqrt(gr*V([i2 i3], [i2 i3])*gr'); R.t_theta = R.theta/R.se_theta; R.t_theta_anc = (R.theta - th_uc)/R.se_theta;
    R.thetas = b(i4)/b(i2); gs = [-b(i4)/b(i2)^2, 1/b(i2)]; R.se_thetas = sqrt(gs*V([i2 i4], [i2 i4])*gs'); R.t_thetas_anc = (R.thetas - th_s)/R.se_thetas;
    R.alpha = R.theta; R.t_alpha = R.t_theta;      % the quantity the rule tests
    R.lr = -100*0.0025*R.theta;
end
R.roots = roots([1, -(1 + R.rho - R.lam), R.rho]);
end

function pline(P, tag, R, th_uc, th_s)
if R.notrun
    P('%s NOT RUN: x_e (exp2y/4 - AU_PIBAR) is not finite on %d of %d regression rows (spec: assert finite on every regression row; no fill rule given)\n', tag, R.nmiss, R.nrows);
    return
end
P('%s T %3d R2 %.2f DW %.2f:', tag, R.T, R.R2, R.DW);
for j = 1:numel(R.b)
    if isfinite(R.anc(j)), P(' %s %+.4f (t %.2f; vs ref %+.2f)', R.names{j}, R.b(j), R.t0(j), R.tanc(j));
    else,                  P(' %s %+.4f (t %.2f)', R.names{j}, R.b(j), R.t0(j)); end
end
if strcmp(R.kind, 'D')
    P(' | theta_uc-hat %+.4f (se %.4f, t %.2f; vs %.4f: %+.2f) theta_s-hat %+.4f (se %.4f; vs %.4f: %+.2f)', R.theta, R.se_theta, R.t_theta, th_uc, R.t_theta_anc, R.thetas, R.se_thetas, th_s, R.t_thetas_anc);
end
P(' | roots %.4f %.4f (|.| %.4f %.4f) | LR(+100bp) %+.2f %%\n', real(R.roots(1)), real(R.roots(2)), abs(R.roots(1)), abs(R.roots(2)), R.lr);
end

function [pass, why] = judge(Rm, Rf, R19, thr, isD, lam_r, Rrob)
% CO4.5: (i) sign, (ii) |t vs 0| >= thr, (iii) same sign and |t| >= 1 on full and to-2019Q4, (iv) lambda in (0,1), roots inside the unit circle, lambda rejects its reference at |t| >= 1.96;
% (v) added by ruling: the ROBUSTNESS estimate (Rrob, shipped sample, no constant) has the same sign. Rrob = [] skips (v).
if isD, sg = @(R) R.theta > 0; else, sg = @(R) R.alpha < 0; end
tt = @(R) R.t_alpha;
parts = {}; ok = true;
if ~sg(Rm), ok = false; parts{end+1} = sprintf('wrong sign (%+.4f)', Rm.alpha); end
if abs(tt(Rm)) < thr, ok = false; parts{end+1} = sprintf('|t| %.2f < %.2f', abs(tt(Rm)), thr); end
if ~(sg(Rf) && abs(tt(Rf)) >= 1.0), ok = false; parts{end+1} = sprintf('full sample: coef %+.4f t %.2f (need same sign and |t| >= 1)', Rf.alpha, tt(Rf)); end
if ~(sg(R19) && abs(tt(R19)) >= 1.0), ok = false; parts{end+1} = sprintf('to-2019Q4 sample: coef %+.4f t %.2f (need same sign and |t| >= 1)', R19.alpha, tt(R19)); end
if ~(Rm.lam > 0 && Rm.lam < 1), ok = false; parts{end+1} = sprintf('lambda-hat %.4f not in (0,1)', Rm.lam); end
if any(abs(Rm.roots) >= 1), ok = false; parts{end+1} = sprintf('root modulus %.4f / %.4f not inside the unit circle', abs(Rm.roots(1)), abs(Rm.roots(2))); end
if abs(Rm.t_lam_anc) < 1.96, ok = false; parts{end+1} = sprintf('lambda-hat %.4f no longer rejects %.4f (t %.2f): re-rule the whole law (AUSPAC_PH=ported) rather than adopt piecemeal', Rm.lam, lam_r, Rm.t_lam_anc); end
rob = '';
if ~isempty(Rrob)
    rs = sg(Rrob);
    if ~rs, ok = false; parts{end+1} = 'robustness estimate does not have the right sign'; end
    rob = sprintf(' | robustness condition (same sign on exp2y-observed rows only): %s (coef %+.4f, t %.2f, T %d)', tern(rs, 'MET', 'NOT MET'), Rrob.alpha, tt(Rrob), Rrob.T);
end
pass = ok;
if ok
    why = sprintf('PRIMARY coef %+.4f (t %.2f, threshold %.2f, T %d); full t %.2f, to-2019Q4 t %.2f; lambda %.4f (t vs ref %+.2f), roots %.4f/%.4f; LR(+100bp) %+.2f %%%s', Rm.alpha, tt(Rm), thr, Rm.T, tt(Rf), tt(R19), Rm.lam, Rm.t_lam_anc, abs(Rm.roots(1)), abs(Rm.roots(2)), Rm.lr, rob);
else
    why = [strjoin(parts, '; ') rob];
end
end

function [b, se, F1, T] = tsls(y, Xo, z, W)
% Xo = exogenous regressors in the order [rho-col, EC, hd]; z = the endogenous rate column; W = excluded instruments. Coefficients are returned in the model's order [rho, rate, lambda, hd].
T = numel(y); X = [Xo(:, 1), z, Xo(:, 2:3)]; Zi = [Xo, W];
Pz = Zi*inv(Zi'*Zi)*Zi'; %#ok<MINV>
b = (X'*Pz*X) \ (X'*Pz*y); e = y - X*b;
s2 = (e'*e)/(T - size(X, 2)); V = s2*inv(X'*Pz*X); se = sqrt(diag(V)); %#ok<MINV>
% first stage: z on [Xo, W] against z on Xo; F on the excluded instruments
ru = z - Zi*(Zi\z); rr = z - Xo*(Xo\z); q = size(W, 2);
F1 = ((rr'*rr - ru'*ru)/q)/((ru'*ru)/(T - size(Zi, 2)));
end
