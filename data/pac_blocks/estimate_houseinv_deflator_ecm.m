function res = estimate_houseinv_deflator_ecm(outfile)
%ESTIMATE_HOUSEINV_DEFLATOR_ECM  MATLAB port of estimate_houseinv_deflator_ecm.py
%   (ECB-MC transfer C3: omega_pih + b_ECM_pih). Reproduces
%   results_houseinv_deflator_ecm.txt: a_vapq=+1.2129, EG-ADF t=-3.158,
%   omega_pih -> use 0.9626, b_ECM_pih=+0.0080 (t=+1.38), T=184.
%
%   Two-step Engle-Granger on ABS 5206 IPDs (abs_5206_ipd.xlsx Data1), post-1980:
%     Step 1a free cointegration log p_IH on [1, log p_Q, log p_M] + EG-ADF(p=4,
%             no det terms) on the residual — PLAIN classical OLS SE, NOT the
%             Newey-West of the .m sibling consumption_deflator_ecm;
%     Step 1b restricted convex weight; OMEGA_USE = clip(a_vapq/(a_vapq+a_m),0,1)
%             (NOT the Step-1b 1.2802);
%     Step 2  ECM toward p_IH_star = OMEGA_USE*pQ + (1-OMEGA_USE)*pM.
%   Columns are picked by FIRST lowercase-substring match on the row-1 header
%   (the Python find_col semantics — duplicate columns resolve to the first).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
addpath(fullfile(here, '..'));   % data/ dir for get_series (single source of truth)
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_houseinv_deflator_ecm.matport.txt');
end

% ABS 5206 IPD levels now come from the consolidated model_data CSV via get_series
% (SINGLE SOURCE OF TRUTH) instead of a raw abs_5206_ipd.xlsx read:
%   dwellings-total (was find_col{'dwellings','total'} = col 11 Index Numbers) = A2303713R
%   imports-of-goods (was find_col{'imports of goods'})                        = A2303729J
%   GDP (was find_col{'gross domestic product'})                               = A2303730T
% NOTE: the dwellings-total IPD *level* is A2303713R (col 11 "Index Numbers"); A2303769A is the
% col-49 "Percentage changes" companion, not the level find_col picks first.
% Use the dwellings dates as the master quarterly grid and re-align imports & GDP onto
% it by a year*4+quarter key, then apply the SAME >=1980 & finite mask as the raw read.
qkey = @(x) year(x)*4 + floor((month(x)-1)/3);   % quarter index for date alignment
[dts,  gih_v] = get_series('A2303713R');          % Private GFCF Dwellings - Total deflator (master grid)
[gm_d, gm_v ] = get_series('A2303729J');          % Imports of goods deflator level
[gq_d, gq_v ] = get_series('A2303730T');          % GDP/VA deflator level
mapIH = containers.Map(qkey(dts),  gih_v);
mapM  = containers.Map(qkey(gm_d), gm_v);
mapQ  = containers.Map(qkey(gq_d), gq_v);
nrow = numel(dts) + 1;   % preserve the row-count contract (data rows = nrow-1)
lpIH = nan(numel(dts),1); lpM = nan(numel(dts),1); lpQ = nan(numel(dts),1);
for i = 1:numel(dts)
    if ~isnat(dts(i))
        ki = qkey(dts(i));
        if isKey(mapIH,ki), lpIH(i) = mapIH(ki); end
        if isKey(mapM, ki), lpM(i)  = mapM(ki);  end
        if isKey(mapQ, ki), lpQ(i)  = mapQ(ki);  end
    end
end
lpIH = log(lpIH);
lpM  = log(lpM);
lpQ  = log(lpQ);
ok = ~isnat(dts) & (year(dts) >= 1980) & isfinite(lpIH) & isfinite(lpM) & isfinite(lpQ);
lpIH = lpIH(ok); lpM = lpM(ok); lpQ = lpQ(ok); dd = dts(ok);
Tn = numel(lpIH);

% Step 1a: free cointegration (diagnostic) + EG-ADF on the residual
X1 = [ones(Tn,1), lpQ, lpM];
R1 = ols_full(X1, lpIH);
resid = lpIH - X1 * R1.b;
t_eg = eg_adf(resid, 4);

% Step 1b: RESTRICTED convex-weight cointegration (log p_IH - log p_M) on (log p_Q - log p_M)
RW = ols_full([ones(Tn,1), lpQ - lpM], lpIH - lpM);
omega_pih_est = RW.b(2);
% convex weight from the free cointegration, clipped to [0,1]
OMEGA_USE = min(max(R1.b(2) / (R1.b(2) + R1.b(3)), 0), 1);

% Step 2: ECM toward the corrected target p_IH_star = OMEGA_USE*pQ + (1-OMEGA_USE)*pM
pIHstar = OMEGA_USE * lpQ + (1 - OMEGA_USE) * lpM;
ec = pIHstar(1:end-1) - lpIH(1:end-1);
dlpIH = diff(lpIH); dpstar = diff(pIHstar);
X2 = [ones(Tn-2,1), ec(2:end), dlpIH(1:end-1), dpstar(2:end)];
R2s = ols_full(X2, dlpIH(2:end));
b_ECM_pih = R2s.b(2); t_ecm = R2s.tstat(2);

if (b_ECM_pih > 0) && (t_ecm > 1.6)
    verdict = sprintf('AU-estimated omega_pih=%.4f, b_ECM_pih=%.4f (sig, correct sign) -> write back both', ...
                      OMEGA_USE, b_ECM_pih);
else
    verdict = sprintf('b_ECM_pih weak (b=%.4f, t=%.2f); omega_pih=%.4f write back, b_ECM verbatim', ...
                      b_ECM_pih, t_ecm, OMEGA_USE);
end

res = struct('omega_pih', OMEGA_USE, 'b_ECM_pih', b_ECM_pih, 't_ecm', t_ecm, ...
             't_eg', t_eg, 'T', Tn, 'omega_step1b', omega_pih_est);

L = {};
L{end+1} = 'Housing-inv deflator two-step ECM (ECB-MC C3, omega_pih + b_ECM_pih)';
% get_series carries quarter-START dates (yyyy-{01,04,07,10}-01); the raw abs_5206_ipd.xlsx
% carried the quarter-END-month label (yyyy-{03,06,09,12}-01). Shift the DISPLAY-ONLY sample
% string by +2 months so the printed label is byte-identical to the former raw read.
ddlab = dd + calmonths(2);
L{end+1} = sprintf('Sample %s..%s  T=%d', char(string(ddlab(1), 'yyyy-MM-dd')), ...
                   char(string(ddlab(end), 'yyyy-MM-dd')), Tn);
L{end+1} = '';
L{end+1} = sprintf('Step1a (free): a_vapq=%+.4f(t=%+.2f) a_m=%+.4f(t=%+.2f); EG-ADF t=%.3f', ...
                   R1.b(2), R1.tstat(2), R1.b(3), R1.tstat(3), t_eg);
L{end+1} = sprintf('Step1b (convex weight): omega_pih=%+.4f (t=%+.2f) -> use %.4f (was wp1044 0.17)', ...
                   omega_pih_est, RW.tstat(2), OMEGA_USE);
L{end+1} = sprintf('Step2 (corrected target): b_ECM_pih=%+.4f (t=%+.2f)  R2=%.3f  (was wp1044 0.07)', ...
                   b_ECM_pih, t_ecm, R2s.R2);
L{end+1} = sprintf('VERDICT: %s', verdict);
L{end+1} = 'Dwellings are domestically produced -> omega_pih (VA-price share) ~0.95 not 0.17.';
L{end+1} = 'pi_ih/p_IH_level reporting-only -> live IRFs bit-identical, BK-safe. All coeffs verbatim.';

write_results(outfile, L);
end

function j = find_col(hdr, needles)
% FIRST column whose lowercase header contains every needle (Python find_col)
for c = 1:numel(hdr)
    s = lower(cell2str_safe(hdr{c}));
    hit = true;
    for k = 1:numel(needles)
        if ~contains(s, lower(needles{k})), hit = false; break; end
    end
    if hit, j = c; return; end
end
error('find_col: no column matches {%s}', strjoin(needles, ','));
end

function v = series(C, j)
% float()-coerce column j over data rows 2:end (non-numeric -> NaN)
nrow = size(C, 1);
v = nan(nrow-1, 1);
for r = 2:nrow
    x = C{r, j};
    if isnumeric(x) && isscalar(x) && ~isnan(x), v(r-1) = double(x); end
end
end
