function pr_gst_t0()
% pr_gst_t0 -- programme A3 group PR, audit 3 finding 12 price part (part D finding 7; spec specs/a3/PR.md section F12). DATA TIER 0, no model change.
% The consumption deflator law (prices.m ROW DF (3a)) carries the GST rate gap as a LEVEL in an inflation equation at the PORTED au_pc_gst 0.05
% beside an ESTIMATED error-correction speed (0.0579): long-run pass-through 0.05/0.0579 = 0.86, 5 % on impact. FR-BDF models the deflator
% excluding VAT and adds the tax by an identity (pass-through 1 at once). Question: what does the data say about the IMPACT and the LONG RUN
% when the tax enters the level the error correction closes on?
%   y = AU_PI_C - T;  regressors as prices.m (3a): y(-1) [AU_PI_C(-1) - T], dq - T, AU_PI_M - T, CPI energy and food legs, the IO EC gap, a constant
%   A  record form, the GST gap LEVEL loading free:  + b*100*gap                 -> implied long run b/ecm
%   B  proposed form on the model's GAP:              + ecm*theta*100*gap(-1) + s*100*(dgap - rho*dgap(-1))
%   C  proposed form on the RAW rate (data/tax_rates_q.csv gst_rate: GST + sales taxes over nominal consumption, WITH the 2000Q3 step that the
%      within-regime gap removes):                    + ecm*theta*100*rate(-1) + s*100*(drate - rho*drate(-1))
%   C2 as C with the impact on the two-quarter change (the revenue-based rate reaches its new level a quarter after prices: 2000Q3 +1.66 pp,
%      2000Q4 +1.12 pp) and the level a quarter ahead
% theta = (level coefficient)/ecm, s.e. by the delta method; rho in the quasi-difference is the record's au_pc_rho. OLS, Newey-West(4).
% DECISION RULE (fixed here, before this run; a Python preview on the same dbase was computed while the spec was written, PR.md F12.6, so the
% rule is NOT blind to it):
%   G1 LONG RUN: theta is IMPOSED at 1 (the model's own accounting: AU_TLS_N books the whole gap on nominal consumption; FR-BDF's identity)
%      unless form C on the primary sample rejects 1 (|theta - 1|/se >= 1.96) with theta significant (t >= 1.96); then report and STOP for a ruling.
%   G2 IMPACT: form C is the identifying form (the 2000Q3 step is the only large GST event; B and A see only within-regime wiggles).
%      If C's s has t >= 1.96 it is ESTIMATED: the law takes pr_gst_sr = s (C2's s is the timing-robust bracket, reported beside it).
%      If not, the FR-BDF identity (s = theta = 1) is imposed and disclosed as a calibration.
%   G3 the EC speed: if C's ecm differs from the record's 0.0579 by more than 2 s.e., the landing re-estimates (3a) on the raw-rate form.
%   CONTROL C-R: the record form reproduces au_pc_rho/alpha/sm/en/food/au_b_ecm_pc to 1e-10 and au_pc_lvl0 to 1e-10, or the script stops.
%   cd auspac/blocks; $AUSPAC_MATLAB -batch "addpath('<abs path to tools/a3>'); pr_gst_t0"     Last line: PR GST T0: DONE
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', '..', 'evidence', 'a3'); if ~isfolder(evdir), mkdir(evdir); end
fid = fopen(fullfile(evdir, 'pr_gst_t0.txt'), 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});
assert(isfile(fullfile(pwd, 'df_ols.m')) && isfile(fullfile(pwd, 'prices.m')), 'pr_gst_t0: run with CWD = auspac/blocks');
aus = fullfile(pwd, '..'); repo = fullfile(pwd, '..', '..'); addpath(aus);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db = dseries(tmp); n = db.nobs; g = @(nm) col(db, nm);
[st, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
P('pr_gst_t0   run %s\nmodel_facts --stamp (status %d): %s\n', char(datetime('now')), st, strtrim(txt));
mf = @(nm) mfval(aus, nm);
need = {'AU_PI_C','AU_P_C_L','AU_P_QNM_L','AU_P_STAR_L','AU_P_QG_L','AU_P_QDW_LEVEL','AU_PTREND_L','AU_P_M_L','AU_PI_M','AU_PI_AU_EN', ...
        'AU_PI_AU_FOOD','AU_PIBAR','AU_PQ_NM','AU_TAU_GST_GAP','AU_PITAR_DEV'};
for k = 1:numel(need), assert(ismember(need{k}, db.name), 'pr_gst_t0: dbase_updated lacks %s', need{k}); end
Lg = @(x) [NaN; x(1:end-1)]; Fw = @(x) [x(2:end); NaN];
T = mf('au_piss_au') + g('AU_PITAR_DEV'); dq = [NaN; 100*diff(log(g('AU_PQ_NM')))]; one = ones(n, 1);
wn = mf('au_pc_wn'); wdw = mf('au_pc_wdw'); wl = mf('au_pc_wl'); wq = 1 - wn - wdw - wl; psl = g('AU_P_STAR_L');
cg0 = wq*g('AU_P_QNM_L') + wn*(g('AU_P_QG_L') + psl) + wdw*(g('AU_P_QDW_LEVEL') + g('AU_PTREND_L')) + wl*(g('AU_P_M_L') + psl) - g('AU_P_C_L') - psl;
lvl0 = cg0(find(isfinite(cg0), 1, 'last'));
P('au_pc_lvl0: rebuilt %.12f, joint %.12f\n', lvl0, mf('au_pc_lvl0')); assert(abs(lvl0 - mf('au_pc_lvl0')) < 1e-10, 'pr_gst_t0: au_pc_lvl0 not reproduced');
gp = Lg(cg0 - lvl0); en = g('AU_PI_AU_EN') - g('AU_PIBAR'); fd = g('AU_PI_AU_FOOD') - g('AU_PIBAR');
pc = g('AU_PI_C'); gst = g('AU_TAU_GST_GAP'); rho = mf('au_pc_rho'); gpo = mf('au_pc_gst'); ecr = mf('au_b_ecm_pc');
d1 = sscanf(char(db.dates(1)), '%dQ%d'); kq = d1(1)*4 + d1(2) - 1 + (0:n-1)';
i94 = find(kq == 1994*4, 1); tt = (max(i94, 3):n)'; cv = kq >= 2020*4 & kq <= 2021*4 + 3;
SM = {'primary 1994Q1 on (df_t)', tt; 'without 2020Q1-2021Q4', tt(~cv(tt))};
% the raw rate, joined on the date (prices.m ROW SP.M2's reader)
tr = auspac_cut(readtable(fullfile(repo, 'data', 'tax_rates_q.csv'), 'TextType', 'string'), 'tax_rates_q.csv');
tk = str2double(extractBefore(tr.date, 'Q'))*4 + str2double(extractAfter(tr.date, 'Q')) - 1;
rate = arrayfun(@(k) h2a_pick(tr.gst_rate, tk, k), kq); ggap = arrayfun(@(k) h2a_pick(tr.gst_gap, tk, k), kq);
fin = isfinite(gst) & isfinite(ggap);
P('the GST gap in the dbase = data/tax_rates_q.csv gst_gap: max |diff| %.2e over %d quarters (the within-regime gap; the 2000Q3 step is NOT in it)\n', max(abs(gst(fin) - ggap(fin))), nnz(fin));
i00 = find(kq == 2000*4 + 2, 1);
P('around the GST: rate %s | AU_PI_C %s (2000Q2..2001Q1)\n', mat2str(rate(i00-1:i00+2)', 4), mat2str(pc(i00-1:i00+2)', 3));
% ---- CONTROL C-R: the record form
Xr = [Lg(pc) - T, dq - T, g('AU_PI_M') - T, en, fd, gp, one];
[b, ~, ~, nn] = nwols(pc - T - gpo*100*gst, Xr, tt);
rec = [rho, mf('au_pc_alpha'), mf('au_pc_sm'), mf('au_pc_en'), mf('au_pc_food'), ecr];
P('CONTROL C-R (n %d): %s\n                joint %s\n', nn, mat2str(b(1:6)', 10), mat2str(rec, 10));
assert(max(abs(b(1:6)' - rec)) < 1e-10, 'pr_gst_t0: CONTROL C-R failed -- this is not the block''s frame');
G = 100*gst; Rt = 100*rate; dG = [NaN; diff(G)]; dR = [NaN; diff(Rt)]; qd = @(d) d - rho*Lg(d); d2 = dR + Fw(dR);
FM = {'A  record form, GST level loading free', [Xr(:, 1:6), G, one], 'A';
      'B  level in the EC on the GAP, quasi-differenced impact', [Xr(:, 1:6), Lg(G), qd(dG), one], 'B';
      'C  level in the EC on the RAW rate, quasi-differenced impact', [Xr(:, 1:6), Lg(Rt), qd(dR), one], 'B';
      'C2 as C, impact on the two-quarter change, level a quarter ahead', [Xr(:, 1:6), Lg(Fw(Rt)), qd(d2), one], 'B'};
res = struct();
for f = 1:size(FM, 1)
    P('\n=== %s\n', FM{f, 1});
    for s = 1:size(SM, 1)
        [b, se, V, nn, sd] = nwols(pc - T, FM{f, 2}, SM{s, 2});
        k = size(FM{f, 2}, 2); gr = zeros(k, 1); gr(6) = -b(7)/b(6)^2; gr(7) = 1/b(6); th = b(7)/b(6); sth = sqrt(gr'*V*gr);
        if FM{f, 3} == 'A'
            P('  %-26s n %3d | ecm %.4f (t %.2f) | GST level loading %+.4f (t %+.2f; ported %.2f) -> implied long run %.3f (se %.3f) | sd %.4f\n', ...
                SM{s, 1}, nn, b(6), b(6)/se(6), b(7), b(7)/se(7), gpo, th, sth, sd);
        else
            P('  %-26s n %3d | ecm %.4f (t %.2f; record %.4f) | level %+.5f (t %+.2f) -> theta %.3f (se %.3f; t vs 1 %+.2f) | impact s %+.3f (t %+.2f; t vs 1 %+.2f) | rho %.3f sd %.4f\n', ...
                SM{s, 1}, nn, b(6), b(6)/se(6), ecr, b(7), b(7)/se(7), th, sth, (th - 1)/sth, b(8), b(8)/se(8), (b(8) - 1)/se(8), b(1), sd);
            if s == 1, res.(strtrim(FM{f, 1}(1:2))) = struct('th', th, 'sth', sth, 's', b(8), 'ts', b(8)/se(8), 'ecm', b(6), 'secm', se(6)); end
        end
    end
end
c = res.C; c2 = res.C2;
if abs(c.th - 1)/c.sth >= 1.96 && c.th/c.sth >= 1.96, g1 = sprintf('G1 STOP: the data reject a long run of 1 (theta %.3f, se %.3f): a ruling is owed', c.th, c.sth);
else, g1 = sprintf('G1 the long run is IMPOSED at 1 (theta %.3f, se %.3f, t vs 1 %+.2f)', c.th, c.sth, (c.th - 1)/c.sth); end
if c.ts >= 1.96, g2 = sprintf('G2 the impact is ESTIMATED: pr_gst_sr = %.3f (t %.2f); the timing-robust bracket (C2) %.3f (t %.2f)', c.s, c.ts, c2.s, c2.ts);
else, g2 = sprintf('G2 the impact is not identified (s %.3f, t %.2f): the FR-BDF identity (1) is imposed and disclosed', c.s, c.ts); end
if abs(c.ecm - ecr)/c.secm > 2, g3 = sprintf('G3 the EC speed moves (%.4f against %.4f): re-estimate (3a) on the raw-rate form at landing', c.ecm, ecr);
else, g3 = sprintf('G3 the EC speed is the record''s within 2 s.e. (%.4f against %.4f)', c.ecm, ecr); end
P('\nVERDICT (rule fixed in the header):\n  %s\n  %s\n  %s\n', g1, g2, g3);
P('PR GST T0: DONE\n');
end

function say(fid, varargin), fprintf(fid, varargin{:}); fprintf(varargin{:}); end
function v = col(db, nm), v = db.(nm).data; v = v(:); end
function v = mfval(aus, nm)
[s, o] = system(sprintf('python3 "%s" %s', fullfile(aus, 'aux', 'model_facts.py'), nm)); assert(s == 0, 'model_facts failed for %s', nm);
tk = regexp(o, '(?m)^\s*value\s+(\S+)', 'tokens', 'once'); assert(~isempty(tk), 'model_facts: no value for %s', nm); v = str2double(tk{1});
end
function [b, se, V, nn, sd] = nwols(y, X, t)
% df_ols's estimator (OLS, Newey-West(4), Bartlett weights 1 - L/5), returning the covariance for the delta method
t = t(:); t = t(isfinite(y(t)) & all(isfinite(X(t, :)), 2)); yy = y(t); XX = X(t, :);
b = XX \ yy; e = yy - XX*b; XtXi = inv(XX'*XX); S = (XX.*e)'*(XX.*e);
for L = 1:4, G = (XX(L+1:end, :).*e(L+1:end))'*(XX(1:end-L, :).*e(1:end-L)); S = S + (1 - L/5)*(G + G'); end
V = XtXi*S*XtXi; se = sqrt(diag(V)); nn = numel(t); sd = std(e);
end
