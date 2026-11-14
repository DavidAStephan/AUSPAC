function co5_mining_price_restriction()
% co5_mining_price_restriction -- Programme CO, row CO5 (spec: research/model_build/programmes/close_out_2026-11-13/specs/CO4_CO5_CO6_SPEC.md, CO5.3-CO5.5).
% OFFLINE. Reads a COPY of auspac/data/dbase_updated.mat; changes nothing. Run AFTER the battery (the pilot rewrites dbase_updated.mat).
%
%   cd auspac/blocks; matlab -batch "addpath('<abs path to tools>'); co5_mining_price_restriction"        (CWD = auspac/blocks, call by name)
%
% The restriction test sits INSIDE the shipped annual estimator: for a candidate long-run elasticity eps the restricted law is (rho, s*a0p, s*a1p) with
% s* = eps*(1-rho)/(a0p+a1p); its FY slope comes from h2b2_mining_scale itself (.ported_slope when handed the scaled pair), and
%   t = (FY slope_data - slope(s*)) / se(FY slope_data)     (one restriction, df T-2; the spec's |t| < 1.96 rule).
% Report: research/model_build/programmes/close_out_2026-11-13/evidence/co5_mining_price_restriction.txt   Last console line: CO5 ESTIMATE: DONE

here  = fileparts(mfilename('fullpath'));
evdir = fullfile(here, '..', 'evidence'); if ~isfolder(evdir), mkdir(evdir); end
outf  = fullfile(evdir, 'co5_mining_price_restriction.txt');
fid   = fopen(outf, 'w'); assert(fid > 0, 'co5: cannot open %s', outf);
fcl   = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});

% ---- environment: CWD contract, paths -----------------------------------------------------------------------------------------
assert(isfile(fullfile(pwd, 'h2b2_mining_scale.m')) && isfile(fullfile(pwd, 'h2a_pick.m')), 'co5: run with CWD = auspac/blocks (h2b2_mining_scale.m not found in %s)', pwd);
blocks = pwd; aus = fullfile(pwd, '..'); repo = fullfile(pwd, '..', '..');
addpath(aus);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
assert(~isempty(which('auspac_cut')) && ~isempty(which('h2b2_mining_scale')), 'co5: auspac_cut / h2b2_mining_scale not on the path');

src = fullfile(aus, 'data', 'dbase_updated.mat'); assert(isfile(src), 'co5: %s not found', src);
sd  = dir(src);
tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db  = dseries(tmp);

P('co5_mining_price_restriction  (spec CO5.3-CO5.5)   run %s\n', char(datetime('now')));
P('dbase_updated.mat mtime %s, %d bytes (read from a copy)\n', sd.date, sd.bytes);
[st, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
P('model_facts --stamp (status %d): %s\n', st, strtrim(txt));

% ---- reference values, read and never typed ----------------------------------------------------------------------------------
PJ    = jsondecode(fileread(fullfile(aus, 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
AJ    = jsondecode(fileread(fullfile(aus, 'aux', 'auspac_model_object.json')));
pcomp = @(nm) AJ.param(find(strcmp({AJ.param.name}, nm), 1)).value;
rho = pprod('rho_pQm'); a0p = pprod('alpha_pQm'); a1p = pprod('alpha_pQm1'); piss = pprod('pi_ss_au');
wb  = pcomp('au_pxr_wb'); a0_shipped = pcomp('au_pqm_alpha0'); a1_shipped = pcomp('au_pqm_alpha1');
P('ported: rho_pQm %.4f  alpha_pQm %.4f  alpha_pQm1 %.4f  pi_ss_au %.4f | compiled: au_pxr_wb %.10f  au_pqm_alpha0 %.15g  au_pqm_alpha1 %.15g\n', rho, a0p, a1p, piss, wb, a0_shipped, a1_shipped);

% ---- the frame (prices.m:373-381, 1084, 1116-1143) ---------------------------------------------------------------------------
n  = db.nobs; has = @(nm) ismember(nm, db.name); g = @(nm) col(db, nm);
d1 = sscanf(char(db.dates(1)), '%dQ%d'); assert(numel(d1) == 2, 'co5: cannot parse the dbase start date');
kq = d1(1)*4 + d1(2) - 1 + (0:n-1)';                       % h2a_kr: integer quarter key, year*4+quarter-1
need = {'AU_PCOM_L','AU_PCOM_AUD_L','AU_DPCOM','AU_PITAR_DEV','AU_PQ_NM_CYC','AU_PQ_NM','AU_PIBAR','AU_EN_X_RES','AU_VN_M','AU_GOS_NM'};
for k = 1:numel(need), assert(has(need{k}), 'co5: dbase_updated lacks %s', need{k}); end
h2b_T = auspac_cut(readtable(fullfile(repo, 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string'), 'au_industry_deflators_q.csv');
h2b_k = str2double(extractBefore(h2b_T.date, 'Q'))*4 + str2double(extractAfter(h2b_T.date, 'Q')) - 1;
h2b_pi = @(cn) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2b_T.(cn), h2b_k, k), kq)))];
y   = h2b_pi('defl_mining') - piss - g('AU_PITAR_DEV');
ex  = arrayfun(@(k) h2a_pick(h2b_T.extrapolated, h2b_k, k), kq) == 1;
yr  = floor(kq/4); qq = mod(kq, 4) + 1; fy = yr + (qq >= 3);

% pqcyc: first the frame's own column (spec); if the control fails, prices.m:430-439's construction (spec fallback)
pq_frame = g('AU_PQ_NM_CYC');
pqnm = g('AU_PQ_NM'); Bq = g('AU_PIBAR'); i0c = find(isfinite(Bq), 1);
dpq = [NaN; 100*diff(log(pqnm))]; pq_own = nan(n, 1); pq_own(i0c) = 0;
for t = i0c+1:n
    if isfinite(dpq(t)), pq_own(t) = pq_own(t-1) + dpq(t) - piss; else, pq_own(t) = pq_own(t-1); end
end
pq_own(~isfinite(pqnm)) = NaN;
P('pqcyc: frame AU_PQ_NM_CYC vs prices.m construction, max |difference| %.3e\n', max(abs(pq_frame - pq_own), [], 'omitnan'));

% ---- C0, the control --------------------------------------------------------------------------------------------------------
ok0 = false;
for variant = 1:2
    if variant == 1, pqcyc = pq_frame; vn = 'frame AU_PQ_NM_CYC'; else, pqcyc = pq_own; vn = 'prices.m construction'; end
    [yy, x0, x1, dc, keep] = h2b2_inputs(db, g, y, ex, yr, kq, pqcyc);
    E = h2b2_mining_scale(yy, x0, x1, dc, fy, keep, rho, a0p, a1p);
    c1 = abs(E.slope - 1.2231249068) < 1e-6; c2 = abs(E.se - 0.0538) < 1e-4; c3 = (E.T == 30); c4 = abs(E.s - 0.8904) < 1e-4; c5 = abs(E.ported_slope - 1.372) < 5e-4;
    c6 = abs(E.s*a0p - a0_shipped) <= 1e-6*abs(a0_shipped) && abs(E.s*a1p - a1_shipped) <= 1e-6*abs(a1_shipped);
    P('C0 [%s]: FY slope %.10f (shipped 1.2231249068) | se %.4f (0.0538) | T %d (30) | s %.4f (0.8904) | ported slope %.4f (1.372) | s*alpha0 %.12g vs compiled %.12g, s*alpha1 %.12g vs %.12g\n', ...
      vn, E.slope, E.se, E.T, E.s, E.ported_slope, E.s*a0p, a0_shipped, E.s*a1p, a1_shipped);
    P('C0 [%s]: slope %d se %d T %d s %d ported %d alphas(rel 1e-6) %d\n', vn, c1, c2, c3, c4, c5, c6);
    if all([c1 c2 c3 c4 c5 c6]), ok0 = true; break, end
end
if ~ok0, P('CONTROL FAILED: the shipped estimator does not reproduce (slope / se / T / s / alphas above). Nothing else is read. CO5 K1.\n'); error('co5:control', 'CONTROL FAILED (CO5 K1)'); end
P('C0 PASSED using: %s\n\n', vn);
se_d = E.se; sl_d = E.slope; Tfy = E.T; dfree = Tfy - 2;

% FY sums as the estimator forms them (needed for the report-only DOLS)
fys = unique(fy(keep)); ya = []; xa = [];
for f = fys(:)'
    i = find(keep & fy == f); if numel(i) == 4, ya(end+1, 1) = sum(yy(i)); xa(end+1, 1) = sum(x0(i)); end %#ok<AGROW>
end
bchk = [xa, ones(numel(xa), 1)] \ ya; assert(abs(bchk(1) - sl_d) < 1e-10 && numel(ya) == Tfy, 'co5: local FY sums do not reproduce the estimator slope');

% ---- IO shares (build_io_bridge.m indices; spec CO5.4 step 3) -------------------------------------------------------------------
xl = fullfile(repo, 'data', 'io_tables_australia.xlsx'); assert(isfile(xl), 'co5: %s not found', xl);
t5 = readcell(xl, 'Sheet', 'Table 5');
assert(size(t5, 1) >= 129 && size(t5, 2) >= 126, 'co5 K2: Table 5 is %d x %d, expected at least 129 x 126', size(t5, 1), size(t5, 2));
lab = @(k) numcell(t5{k+1, 1});                         % industry k (1..115) sits at row k+1; its code is in column 1
codes = arrayfun(@(k) round(lab(k)), 1:115);
mcodes = [601 701 801 802 901 1001]; ccodes = [601 701 801 802 901];
mi = zeros(1, 6); for j = 1:6, f = find(codes == mcodes(j)); assert(numel(f) == 1, 'co5 K2: IOIG code %d found %d times in Table 5 row labels', mcodes(j), numel(f)); mi(j) = f; end
for j = 1:6, assert(round(str2double(string(t5{1, mi(j)+1}))) == mcodes(j), 'co5 K2: column header of industry %d is not code %d', mi(j), mcodes(j)); end
assert(strcmp(strtrim(char(string(t5{125, 1}))), 'P6'), 'co5 K2: Table 5 row 125 is not P6 (imports)');
ci = mi(1:5);                                             % commodity-priced mining industries (1001, exploration and support, is a service)
nonm = setdiff(1:115, mi);
M = @(r, c) numcell(t5{r, c});
Xc  = sum(arrayfun(@(k) M(k+1, 124), ci));
Dnm = sum(arrayfun(@(k) sum(arrayfun(@(c) M(k+1, c+1), nonm)), ci));      % commodity-priced sales to industries outside division B
Dfu = sum(arrayfun(@(k) sum(arrayfun(@(c) M(k+1, c), 118:123)), ci));     % domestic final use (C, G, three GFCF columns, inventories)
Dc  = Dnm + Dfu;
Dintra = sum(arrayfun(@(k) sum(arrayfun(@(c) M(k+1, c+1), mi)), ci));    % sales inside division B (nets out)
VAB = sum(arrayfun(@(k) M(129, k+1), mi));
sub = floor(codes/100);
Dman = sum(arrayfun(@(k) sum(arrayfun(@(c) M(k+1, c+1), nonm(sub(nonm) >= 11 & sub(nonm) <= 25))), ci));
Dutl = sum(arrayfun(@(k) sum(arrayfun(@(c) M(k+1, c+1), nonm(sub(nonm) >= 26 & sub(nonm) <= 29))), ci));
Doth = Dnm - Dman - Dutl;
kx = [find(codes == 2102), find(codes == 1701)]; assert(numel(kx) == 2, 'co5 K2: IOIG 2102 / 1701 not found');
Xnmo = sum(arrayfun(@(k) M(k+1, 124), kx));
SX = Xc/VAB; SIO = (Xc + Dc)/VAB;
P('IO (ABS 5209 2021-22 Table 5, industry x industry): X_c %.0f | D_c %.0f = to manufacturing(ANZSIC 11-25) %.0f + utilities(26-29) %.0f + other industries %.0f + domestic final use %.0f | intra-division sales %.0f | VA_B %.0f | X_nmo (2102, 1701) %.0f\n', ...
  Xc, Dc, Dman, Dutl, Doth, Dfu, Dintra, VAB, Xnmo);
P('IO shares: S_X = X_c/VA_B = %.4f (spec 1.134)   S_IO = (X_c+D_c)/VA_B = %.4f (spec 1.428)   [manufacturing/utilities split uses floor(IOIG/100) as the ANZSIC subdivision: inferred]\n', SX, SIO);
if abs(SIO - 1.428) > 0.005 || abs(SX - 1.134) > 0.005, P('CONTROL FAILED: the IO controls miss (S_IO 1.428 +/- 0.005, S_X 1.134 +/- 0.005). CO5 K2.\n'); error('co5:io', 'CONTROL FAILED (CO5 K2)'); end
P('IO controls PASSED\n\n');

% ---- frame shares ---------------------------------------------------------------------------------------------------------------
enx = g('AU_EN_X_RES'); vnm = g('AU_VN_M'); gos = g('AU_GOS_NM');
fin = isfinite(enx) & isfinite(vnm) & isfinite(gos); il = find(fin, 1, 'last');
r_last = enx(il)/vnm(il); r4 = mean(enx(il-3:il)./vnm(il-3:il)); r_fy = mean(enx(keep & fin)./vnm(keep & fin));
P('Frame: EN_X_RES/VN_M last quarter (%s) %.4f | mean of last four %.4f | mean over the FY-sample rows %.4f | au_pxr_wb %.6f | eps_M = wb*last-quarter ratio = %.4f (spec 1.06)\n', ...
  quarter_str(kq(il)), r_last, r4, r_fy, wb, wb*r_last);
epsM = wb*r_last;

% ---- the test, for each eps -----------------------------------------------------------------------------------------------------
eps_s = E.s*(a0p + a1p)/(1 - rho);                                          % the shipped elasticity, from the shipped scale
names = {'shipped', 'wb*S_IO (target eps*)', 'S_IO (no wb)', 'S_X', 'wb*S_X', 'eps_M = wb*EN_X_RES/VN_M (profit neutral)'};
epsv  = [eps_s, wb*SIO, SIO, SX, wb*SX, epsM];
res = zeros(numel(epsv), 5);
P('Restricted FY regressions (inside h2b2_mining_scale; data FY slope %.6f, se %.6f, T %d, df %d)\n', sl_d, se_d, Tfy, dfree);
P('%-42s %8s %8s %9s %9s %10s %8s %6s %8s\n', 'eps', 'value', 's*', 'alpha0', 'alpha1', 'slope(s*)', 't', '|t|<1.96', 'LR');
for j = 1:numel(epsv)
    sj = epsv(j)*(1 - rho)/(a0p + a1p);
    Ej = h2b2_mining_scale(yy, x0, x1, dc, fy, keep, rho, sj*a0p, sj*a1p);
    assert(abs(Ej.slope - sl_d) < 1e-12, 'co5: the data slope moved between calls');
    tj = (sl_d - Ej.ported_slope)/se_d; lrj = (sj*a0p + sj*a1p)/(1 - rho);
    res(j, :) = [sj, sj*a0p, sj*a1p, Ej.ported_slope, tj];
    P('%-42s %8.4f %8.4f %9.4f %9.4f %10.4f %+8.2f %6s %8.4f\n', names{j}, epsv(j), sj, sj*a0p, sj*a1p, Ej.ported_slope, tj, yn(abs(tj) < 1.96), lrj);
end
t_star = res(2, 5); t_sio = res(3, 5);
P('Spec pre-registration: t(1.288) +1.29, t(S_IO) -1.01, t(S_X) +3.81, t(wb*S_X) +5.64, t(1.06) +5.04\n\n');

% ---- accepted interval: eps with |t| < 1.96, by bisection on the actual function (slope rises in s) ------------------------------
sl_of = @(s) subsl(yy, x0, x1, dc, fy, keep, rho, s*a0p, s*a1p);
tgt_hi = sl_d + 1.96*se_d;     % t = -1.96 here (restricted slope above the data)
tgt_lo = sl_d - 1.96*se_d;     % t = +1.96 here
s_lo = bis(sl_of, 0.7, 1.1, tgt_lo); s_hi = bis(sl_of, 0.7, 1.1, tgt_hi);
e_lo = s_lo*(a0p + a1p)/(1 - rho); e_hi = s_hi*(a0p + a1p)/(1 - rho);
P('Accepted interval (|t| < 1.96): eps in [%.4f, %.4f]   (spec [1.247, 1.485])\n', e_lo, e_hi);
P('  wb*S_IO %.4f inside: %s | S_IO %.4f inside: %s | S_X %.4f inside: %s | wb*S_X %.4f inside: %s | eps_M %.4f inside: %s\n\n', wb*SIO, yn(wb*SIO >= e_lo && wb*SIO <= e_hi), SIO, yn(SIO >= e_lo && SIO <= e_hi), ...
  SX, yn(SX >= e_lo && SX <= e_hi), wb*SX, yn(wb*SX >= e_lo && wb*SX <= e_hi), epsM, yn(epsM >= e_lo && epsM <= e_hi));

% ---- report only: DOLS on FY levels (my reading of the spec: cumulated FY sums; +/-1 lead and lag of the FY change of x0; Newey-West(2)) ----
[bd, sed, Td] = dols_fy(ya, xa);
P('REPORT ONLY -- DOLS on FY levels (Y = cumsum of FY sums of y on X = cumsum of FY sums of x0; regressors X, const, dX(-1), dX, dX(+1) with dX = the FY sum of x0; Newey-West(2), Bartlett): T %d, long-run coefficient %.4f (se %.4f)\n', Td, bd, sed);
for j = 1:numel(epsv), P('  t of the DOLS coefficient against %-42s = %.4f: %+.2f\n', names{j}, epsv(j), (bd - epsv(j))/sed); end
P('  (the DOLS coefficient is the cumulated-level analogue of the FY slope; it is a cross-check and plays no part in the rule)\n\n');

% ---- accounting print (spec step 7), at launch = the last quarter with the three series finite --------------------------------------
P('Accounting, +10%% permanent commodity price at fixed volumes, at %s: dGOS_NM/GOS_NM = (wb*EN_X_RES - eps*VN_M)*0.1/GOS_NM   [EN_X_RES %.3f, VN_M %.3f, GOS_NM %.3f]\n', quarter_str(kq(il)), enx(il), vnm(il), gos(il));
for j = 1:numel(epsv)
    P('  %-42s eps %.4f: %+.3f %%\n', names{j}, epsv(j), 100*(wb*enx(il) - epsv(j)*vnm(il))*0.1/gos(il));
end
legit = wb*(Xnmo - Dc)/VAB*vnm(il)*0.1/gos(il);
P('  IO-legitimate part, wb*(X_nmo - D_c)/VA_B*VN_M*0.1/GOS_NM = %+.3f %%  (X_nmo %.0f, D_c %.0f, VA_B %.0f)\n\n', 100*legit, Xnmo, Dc, VAB);

% ---- the pre-registered rule (CO5.5, with kill clause K3 of CO5.7) -----------------------------------------------------------------
acc_star = abs(t_star) < 1.96; acc_sio = abs(t_sio) < 1.96;
P('Rule: |t(eps*)| = %.2f %s 1.96 -> %s ; |t(S_IO)| = %.2f -> %s\n', abs(t_star), ternary(acc_star, '<', '>='), ternary(acc_star, 'accepted', 'rejected'), abs(t_sio), ternary(acc_sio, 'accepted', 'rejected'));
if acc_star ~= acc_sio
    P('K3 TRIGGERED: t(eps*) and t(S_IO) straddle 1.96 with opposite verdicts, so the decision would rest on wb alone: report both and adopt nothing (keep, disclose).\n');
    P('CO5: KEEP ESTIMATE\n');
elseif acc_star
    P('IMPOSE detail: eps* = wb*S_IO = %.6f  s* = %.6f  alpha0 = %.6f  alpha1 = %.6f  (DEV_SET="au_pqm_alpha0=%.6f,au_pqm_alpha1=%.6f")\n', epsv(2), res(2,1), res(2,2), res(2,3), res(2,2), res(2,3));
    P('CO5: IMPOSE %.4f\n', epsv(2));
else
    P('CO5: KEEP ESTIMATE\n');
end
P('CO5 ESTIMATE: DONE\n');
end

% ======================================================================== local functions ========================================================================
function say(fid, varargin)
fprintf(fid, varargin{:}); fprintf(varargin{:});
end

function v = col(db, nm)
v = db.(nm).data; v = v(:);
end

function s = yn(b)
if b, s = 'yes'; else, s = 'no'; end
end

function s = ternary(b, a, c)
if b, s = a; else, s = c; end
end

function s = quarter_str(k)
s = sprintf('%dQ%d', floor(k/4), mod(k, 4) + 1);
end

function y = numcell(val)
% build_io_bridge.m's numcell: float if numeric scalar and not missing, else 0
if isnumeric(val) && isscalar(val) && ~ismissing(val), y = double(val);
elseif islogical(val) && isscalar(val), y = double(val);
else, y = 0.0; end
end

function [yy, x0, x1, dc, keep] = h2b2_inputs(db, g, y, ex, yr, kq, pqcyc)
% prices.m:1084 and 1116-1143, verbatim in substance
dpcom_f = g('AU_DPCOM');
m9_ra = 100*(g('AU_PCOM_AUD_L') - g('AU_PCOM_L')) + pqcyc;
x0 = [NaN; 100*diff(g('AU_PCOM_L'))] + [NaN; diff(m9_ra)];
x1 = [NaN; 100*dpcom_f(1:end-1)] + [NaN; NaN; diff(m9_ra(1:end-1))];
dc = [NaN; diff(pqcyc)];
yy = y;
keep = (yr >= 1995) & ~ex & isfinite(yy) & isfinite(x0);
assert(numel(x0) == db.nobs && numel(x1) == db.nobs && numel(dc) == db.nobs && numel(kq) == db.nobs, 'co5: h2b2 input lengths');
end

function s = subsl(yy, x0, x1, dc, fy, keep, rho, a0, a1)
E = h2b2_mining_scale(yy, x0, x1, dc, fy, keep, rho, a0, a1);
s = E.ported_slope;
end

function s = bis(f, lo, hi, target)
assert(f(lo) < target && f(hi) > target, 'co5: the accepted-interval bracket [%.2f, %.2f] does not contain the target slope %.4f', lo, hi, target);
for it = 1:60
    m = (lo + hi)/2;
    if f(m) < target, lo = m; else, hi = m; end
end
s = (lo + hi)/2;
end

function [b, se, T] = dols_fy(ya, xa)
% DOLS on FY levels: Y = cumsum(ya), X = cumsum(xa); dX_f = xa_f (the FY change of X); regress Y_f on [X_f, 1, dX_{f-1}, dX_f, dX_{f+1}], f = 2..T-1; Newey-West(2).
Y = cumsum(ya); X = cumsum(xa); dX = xa; Tn = numel(Y);
f = (2:Tn-1)';
Z = [X(f), ones(numel(f), 1), dX(f-1), dX(f), dX(f+1)];
yv = Y(f);
bb = Z \ yv; e = yv - Z*bb; T = numel(yv);
S = zeros(size(Z, 2));
for l = 0:2
    w = 1 - l/3;
    G = (Z(l+1:end, :) .* e(l+1:end))' * (Z(1:end-l, :) .* e(1:end-l));
    if l == 0, S = S + G; else, S = S + w*(G + G'); end
end
iZ = inv(Z'*Z); V = iZ * S * iZ; %#ok<MINV>
b = bb(1); se = sqrt(V(1, 1));
end
