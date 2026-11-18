function pr_import_deflator_t0()
% pr_import_deflator_t0 -- programme A3 group PR, audit 3 part A2 finding F7 (spec specs/a3/PR.md section F7). DATA TIER 0, no model change.
% The non-energy import deflator AU_PI_M_NE (prices.m ROW DF (1a)) passes the A$ foreign price through at au_pmne_sr 0.647 on impact (0.73 after its
% own lag 0.113) while its ERROR CORRECTION (0.018) closes on a PORTED long-run weight 1 - au_pmne_w = 0.56 on the foreign price: an overshoot
% that unwinds over decades. Question: in the block's own frame, with the long-run weight FREE, what does the data say?
%   y  = AU_PI_M_NE - T                          (T = au_piss_au + AU_PITAR_DEV, the target path; %/q)
%   y  = rho*(y(-1)) + alpha*(dq - T) + sr*d(AU_PCM_AUD_L) + lamD*D(-1) + lamR*R(-1) + c + e
%   D  = AU_P_QNM_L - AU_P_STAR_L - AU_P_M_NE_L  (domestic VA over the import price, percent)
%   R  = AU_PCM_AUD_L - AU_PQ_NM_CYC             (the A$ foreign price over the domestic one, percent)
% The record's EC gap is exactly D + (1 - au_pmne_w)*R (asserted below), so lamD = the EC speed and theta = lamR/lamD = the free long-run
% foreign weight (delta-method s.e.). OLS with Newey-West(4) (df_ols's estimator), sample 1994Q1 on (the block's df_t), plus two robustness samples.
% DECISION RULE (fixed here, before the run; a Python preview on the same dbase was computed while writing the spec, see PR.md F7.6):
%   R1 re-weight (theta replaces 0.56, imposed in prices.m (1a) and the ECM re-estimated) ONLY IF, on the primary sample, lamD > 0 with t >= 1.96
%      AND theta lies in [0, 1] AND |theta - 0.56| / se >= 1.96;
%   R2 otherwise the weight stays 0.56 and the finding closes BY MEASUREMENT, disclosed with theta, its s.e., and the no-overshoot test below;
%   R3 the overshoot is "supported" only if theta - sr/(1-rho) is significantly negative (t <= -1.96); if not, the disclosure says the data
%      cannot tell the ported long run from the short run's cumulated 0.73.
%   CONTROL C-R: the record form (the gap as one regressor) reproduces au_pmne_rho/alpha/sr/ecm to 1e-10, or the script stops.
%   cd auspac/blocks; $AUSPAC_MATLAB -batch "addpath('<abs path to tools/a3>'); pr_import_deflator_t0"     Last line: PR IMPORT DEFLATOR T0: DONE
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', '..', 'evidence', 'a3'); if ~isfolder(evdir), mkdir(evdir); end
fid = fopen(fullfile(evdir, 'pr_import_deflator_t0.txt'), 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});
assert(isfile(fullfile(pwd, 'df_ols.m')) && isfile(fullfile(pwd, 'prices.m')), 'pr_import_deflator_t0: run with CWD = auspac/blocks');
aus = fullfile(pwd, '..'); addpath(aus);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db = dseries(tmp); n = db.nobs; g = @(nm) col(db, nm);
[st, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
P('pr_import_deflator_t0   run %s\nmodel_facts --stamp (status %d): %s\n', char(datetime('now')), st, strtrim(txt));
mf = @(nm) mfval(aus, nm);
need = {'AU_PI_M_NE','AU_PQ_NM','AU_PITAR_DEV','AU_PCM_AUD_L','AU_P_M_NE_STAR_L','AU_P_STAR_L','AU_P_M_NE_L','AU_P_QNM_L','AU_PQ_NM_CYC'};
for k = 1:numel(need), assert(ismember(need{k}, db.name), 'pr_import_deflator_t0: dbase_updated lacks %s', need{k}); end
Lg = @(x) [NaN; x(1:end-1)];
T = mf('au_piss_au') + g('AU_PITAR_DEV'); dq = [NaN; 100*diff(log(g('AU_PQ_NM')))];
y = g('AU_PI_M_NE'); pcm = g('AU_PCM_AUD_L'); dpcm = [NaN; diff(pcm)]; one = ones(n, 1);
w = mf('au_pmne_w');
gap = Lg(g('AU_P_M_NE_STAR_L') - g('AU_P_STAR_L') - g('AU_P_M_NE_L'));
D = g('AU_P_QNM_L') - g('AU_P_STAR_L') - g('AU_P_M_NE_L'); R = g('AU_PCM_AUD_L') - g('AU_PQ_NM_CYC');
dec = max(abs((D + (1 - w)*R) - (g('AU_P_M_NE_STAR_L') - g('AU_P_STAR_L') - g('AU_P_M_NE_L'))), [], 'omitnan');
P('decomposition control: max |EC gap - (D + (1 - au_pmne_w)*R)| = %.2e (au_pmne_w %.4f, ported long-run foreign weight %.4f)\n', dec, w, 1 - w);
assert(dec < 1e-9, 'pr_import_deflator_t0: the EC gap is not D + (1-w)R -- the frame is wrong');
d1 = sscanf(char(db.dates(1)), '%dQ%d'); kq = d1(1)*4 + d1(2) - 1 + (0:n-1)';
i94 = find(kq == 1994*4, 1); tt = (max(i94, 3):n)';
cv = kq >= 2020*4 & kq <= 2021*4 + 3;
SM = {'primary 1994Q1 on (df_t)', tt; 'without 2020Q1-2021Q4', tt(~cv(tt)); 'to 2019Q4', tt(kq(tt) <= 2019*4 + 3)};
% ---- CONTROL C-R: the record form
[b, ~, ~, nn] = nwols(y - T, [Lg(y) - T, dq - T, dpcm, gap, one], tt);
rec = [mf('au_pmne_rho'), mf('au_pmne_alpha'), mf('au_pmne_sr'), mf('au_pmne_ecm')];
P('CONTROL C-R (record form, n %d): rho %.10f alpha %.10f sr %.10f ecm %.10f | joint %.10f %.10f %.10f %.10f\n', nn, b(1:4), rec);
assert(max(abs(b(1:4)' - rec)) < 1e-10, 'pr_import_deflator_t0: CONTROL C-R failed -- this is not the block''s frame');
% ---- the free long-run weight
P('\nFREE LONG-RUN WEIGHT: y = rho*y(-1) + alpha*(dq-T) + sr*dPCM + lamD*D(-1) + lamR*R(-1) + c;  theta = lamR/lamD (ported %.2f)\n', 1 - w);
for s = 1:size(SM, 1)
    [b, se, V, nn, sd] = nwols(y - T, [Lg(y) - T, dq - T, dpcm, Lg(D), Lg(R), one], SM{s, 2});
    th = b(5)/b(4); gr = zeros(6, 1); gr(4) = -b(5)/b(4)^2; gr(5) = 1/b(4); sth = sqrt(gr'*V*gr);
    cum = b(3)/(1 - b(1));
    % theta - sr/(1-rho), delta method on (rho, sr, lamD, lamR)
    gd = zeros(6, 1); gd(4) = -b(5)/b(4)^2; gd(5) = 1/b(4); gd(3) = -1/(1 - b(1)); gd(1) = -b(3)/(1 - b(1))^2; sdd = sqrt(gd'*V*gd);
    P('  %-26s n %3d | rho %+.3f alpha %+.3f sr %+.3f (t %5.1f) | lamD %+.4f (t %+.2f) lamR %+.4f (t %+.2f) | theta %.3f (se %.3f; t vs %.2f %+.2f) | sr/(1-rho) %.3f, theta minus it t %+.2f | sd %.3f\n', ...
        SM{s, 1}, nn, b(1), b(2), b(3), b(3)/se(3), b(4), b(4)/se(4), b(5), b(5)/se(5), th, sth, 1 - w, (th - (1 - w))/sth, cum, (th - cum)/sdd, sd);
    if s == 1, prim = struct('lamD', b(4), 'tD', b(4)/se(4), 'th', th, 'sth', sth, 'tdev', (th - cum)/sdd); end
end
r1 = prim.lamD > 0 && prim.tD >= 1.96 && prim.th >= 0 && prim.th <= 1 && abs(prim.th - (1 - w))/prim.sth >= 1.96;
if r1, v = sprintf('R1 RE-WEIGHT: theta %.3f replaces %.2f in prices.m (1a); re-estimate the short run on it', prim.th, 1 - w);
else,  v = sprintf('R2 CLOSE BY MEASUREMENT: the weight stays %.2f (lamD t %.2f; theta %.3f, se %.3f); disclose', 1 - w, prim.tD, prim.th, prim.sth); end
if prim.tdev <= -1.96, v3 = 'R3: the overshoot IS supported (theta significantly below the cumulated short run)';
else, v3 = sprintf('R3: the data cannot tell the long run from the cumulated short run (t %+.2f): disclose the overshoot as unidentified', prim.tdev); end
P('\nVERDICT (rule fixed in the header): %s\n%s\n', v, v3);
P('PR IMPORT DEFLATOR T0: DONE\n');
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
