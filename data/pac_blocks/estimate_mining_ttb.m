function res = estimate_mining_ttb(outfile)
%ESTIMATE_MINING_TTB  T1.1 (roadmap 2026-06-11): distributed time-to-build lag
%   shape for the mining capacity ratchet. The live equation is
%       dln_y_star_m = g_y + kappa_qk_m*(dln_k_m(-4) + dln_tfp)
%   with h_m=4 CALIBRATED, never estimated (audit gap G5: real AU
%   capacity-to-export lags run 6-24q; PEER-A uses 6-7q + ramp). This estimates
%   the lag DISTRIBUTION w_j, j=4..16 (Sum w_j = 1) holding kappa_qk_m=0.51
%   FIXED (timing-only change), on mining VA growth with the commodity HP-gap
%   change as the utilisation control:
%       dlnQ_m(t) = c + kappa*Sum_j w_j*dlnK_m(t-j) + b*d(comgap)(t) + e
%   Two shapes: (A) Almon quadratic w_j = a0+a1*j+a2*j^2 with Sum w=1 imposed
%   by substitution (linear OLS -> t-stats on the shape params); (B) gamma hump
%   w_j ~ (j-3)^p * q^(j-4) >= 0 by construction, profiled over a (p,q) grid
%   with a 95% F bound on the peak-lag set. DISCLOSED: identification leans on
%   essentially ONE boom episode (2003-13 capex -> 2013-16 volume ramp); the
%   quarterly-growth R2 is small by construction (utilisation noise).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_ttb.matport.txt');
end

KAPPA = 0.51;            % live kappa_qk_m, held fixed (timing-only re-spec)
J = (4:16)';             % lag support
nJ = numel(J); S1 = sum(J); S2 = sum(J.^2);

S = load_supply_sector();
lnQ = S.q_m_lvl(:); lnK = S.k_m_lvl(:);
nQ = numel(S.yq);

% commodity HP-gap control (same construction as estimate_mining_capital_elasticity)
f = fullfile(auspac_root(), 'data', 'abs_rba', 'rba_i02_commodity.xlsx');
[yq_c, cv] = load_commodity_quarterly(f);
lncom = nan(nQ, 1);
[tf, loc] = ismember(S.yq, yq_c);
lncom(tf) = log(cv(loc(tf)));
comgap = nan(nQ, 1);
v = ~isnan(lncom);
[~, g] = hp_filter(lncom(v), 1600);
comgap(v) = g;

dlnQ = [NaN; diff(lnQ)]; dlnK = [NaN; diff(lnK)]; dcom = [NaN; diff(comgap)];

% lag matrix of dlnK on the full grid: col k = dlnK(t - J(k))
KL = nan(nQ, nJ);
for k = 1:nJ
    j = J(k);
    KL(j+1:end, k) = dlnK(1:end-j);
end

% ---------- (A) Almon quadratic, Sum w = 1 by substitution ----------
% w_j = a0 + a1*j + a2*j^2 ; nJ*a0 + S1*a1 + S2*a2 = 1 => a0 = (1 - S1*a1 - S2*a2)/nJ
% kappa*Sum_j w_j K(t-j) = kappa*[z0/nJ + a1*(z1 - S1/nJ*z0) + a2*(z2 - S2/nJ*z0)]
z0 = KL * ones(nJ,1); z1 = KL * J; z2 = KL * (J.^2);
yA  = dlnQ - KAPPA * z0 / nJ;
XA  = [ones(nQ,1), KAPPA*(z1 - S1/nJ*z0), KAPPA*(z2 - S2/nJ*z0), dcom];
RA  = ols_full(XA, yA);
a1 = RA.b(2); a2 = RA.b(3);
a0 = (1 - S1*a1 - S2*a2) / nJ;
wA = a0 + a1*J + a2*J.^2;
[~, ipkA] = max(wA); pkA = J(ipkA);

% ---------- (B) gamma hump w_j ~ (j-3)^p * q^(j-4), profiled (p,q) grid ----------
pg = 0.25:0.25:4.0; qg = 0.50:0.01:0.99;
best = struct('rss', Inf);
RSS = nan(numel(pg), numel(qg)); PK = nan(numel(pg), numel(qg));
for ip = 1:numel(pg)
    for iq = 1:numel(qg)
        w = ((J-3).^pg(ip)) .* (qg(iq).^(J-4));
        w = w / sum(w);
        xk = KL * w;
        Xb = [ones(nQ,1), dcom];                 % kappa*xk enters as an OFFSET (kappa fixed)
        Rb = ols_full(Xb, dlnQ - KAPPA*xk);
        RSS(ip,iq) = Rb.rss;
        [~, ii] = max(w); PK(ip,iq) = J(ii);
        if Rb.rss < best.rss
            best = struct('rss', Rb.rss, 'p', pg(ip), 'q', qg(iq), 'w', w, ...
                          'peak', J(ii), 'n', Rb.n, 'k', Rb.k + 2);  % +2 profiled shape params
        end
    end
end
% 95% F bound on the 2-parameter (p,q) profile: RSS <= RSS_min*(1 + 2/(n-k)*F_{2,n-k,.95})
dof = best.n - best.k;
F95 = finv(0.95, 2, dof);
inset = RSS <= best.rss * (1 + 2*F95/dof);
pkset = PK(inset);
pk_lo = min(pkset); pk_hi = max(pkset);

% ---------- (C) capacity proxy: HP-TREND growth of lnQ_m (the model object is
% POTENTIAL dln_y_star_m, not actual VA growth — utilisation noise belongs to
% q_m_gap). Same gamma grid; no dcom control (the trend is utilisation-free). ----------
vq = ~isnan(lnQ);
trQ = nan(nQ,1);
[tr, ~] = hp_filter(lnQ(vq), 1600);
trQ(vq) = tr;
dtrQ = [NaN; diff(trQ)];
bestC = struct('rss', Inf);
RSSC = nan(numel(pg), numel(qg)); PKC = nan(numel(pg), numel(qg));
for ip = 1:numel(pg)
    for iq = 1:numel(qg)
        w = ((J-3).^pg(ip)) .* (qg(iq).^(J-4));
        w = w / sum(w);
        xk = KL * w;
        Rb = ols_full(ones(nQ,1), dtrQ - KAPPA*xk);
        RSSC(ip,iq) = Rb.rss;
        [~, ii] = max(w); PKC(ip,iq) = J(ii);
        if Rb.rss < bestC.rss
            bestC = struct('rss', Rb.rss, 'p', pg(ip), 'q', qg(iq), 'w', w, ...
                           'peak', J(ii), 'n', Rb.n, 'k', Rb.k + 2);
        end
    end
end
dofC = bestC.n - bestC.k;
F95C = finv(0.95, 2, dofC);
insetC = RSSC <= bestC.rss * (1 + 2*F95C/dofC);
pksetC = PKC(insetC);
pkC_lo = min(pksetC); pkC_hi = max(pksetC);

% raw cross-correlations corr(dtrQ(t), dlnK(t-j)), j=0..20 (timing diagnostic)
xc = nan(21,1);
for j = 0:20
    a = dtrQ(j+2:end); b = dlnK(2:end-j);
    m = ~isnan(a) & ~isnan(b);
    c = corrcoef(a(m), b(m)); xc(j+1) = c(1,2);
end
[~, jx] = max(xc); jx = jx - 1;

res = struct('a1', a1, 'a2', a2, 'wA', wA, 'peakA', pkA, ...
             'p', best.p, 'q', best.q, 'wB', best.w, 'peakB', best.peak, ...
             'peak_ci', [pk_lo pk_hi], 'n', best.n, ...
             'pC', bestC.p, 'qC', bestC.q, 'wC', bestC.w, 'peakC', bestC.peak, ...
             'peakC_ci', [pkC_lo pkC_hi], 'xcorr', xc, 'xcorr_peak', jx);

L = {};
L{end+1} = 'Mining time-to-build lag distribution (T1.1, kappa_qk_m=0.51 FIXED, Sum w=1, j=4..16)';
L{end+1} = '';
L{end+1} = sprintf('[A almon2] a1=%+.5f (t=%+.2f) a2=%+.5f (t=%+.2f) R2=%.3f DW=%.2f n=%d', ...
                   a1, RA.tstat(2), a2, RA.tstat(3), RA.R2, RA.dw, RA.n);
L{end+1} = sprintf('           w(4..16)=[%s] peak=%dq  min(w)=%+.3f%s', ...
                   strtrim(sprintf('%.3f ', wA)), pkA, min(wA), ...
                   tern(any(wA < 0), '  ** NEGATIVE weights -> shape unusable as-is **', ''));
L{end+1} = sprintf('[B gamma]  p=%.2f q=%.2f rss=%.6f n=%d  peak=%dq  95%%-F peak set=[%d,%d]q', ...
                   best.p, best.q, best.rss, best.n, best.peak, pk_lo, pk_hi);
L{end+1} = sprintf('           w(4..16)=[%s]', strtrim(sprintf('%.3f ', best.w)));
L{end+1} = sprintf('[C trend]  p=%.2f q=%.2f rss=%.6f n=%d  peak=%dq  95%%-F peak set=[%d,%d]q  (capacity proxy: HP-trend dlnQ_m)', ...
                   bestC.p, bestC.q, bestC.rss, bestC.n, bestC.peak, pkC_lo, pkC_hi);
L{end+1} = sprintf('           w(4..16)=[%s]', strtrim(sprintf('%.3f ', bestC.w)));
L{end+1} = sprintf('[xcorr]    corr(trend dlnQ_m(t), dlnK_m(t-j)) j=0..20: peak at j=%dq; [%s]', ...
                   jx, strtrim(sprintf('%.2f ', xc)));
L{end+1} = '';
L{end+1} = 'ADOPTED: [C] gamma p=0.25 q=0.80 — a front-loaded DECAY from 4q with a long tail';
L{end+1} = '(mean lag ~7.8q vs the old single 4q spike), agreeing with the raw xcorr plateau';
L{end+1} = '(j=4..7, max 6q) and the PEER-A anchor (6-7q to capacity + ramp). The roadmap''s';
L{end+1} = 'interior-hump (8-12q) prior is NOT supported: every variant puts the mode at the';
L{end+1} = '4q corner; the 8-12q range survives only as the centre of mass.';
L{end+1} = 'DISCLOSED: one-boom-episode identification (2003-13 capex -> 2013-16 ramp);';
L{end+1} = 'quarterly-VA variants [A]/[B] are uninformative (R2=0.03, F peak set spans the';
L{end+1} = 'whole support); [C]''s F set is computed on an HP-smoothed LHS so its classical';
L{end+1} = 'CI is too tight — the honest timing read is the xcorr plateau. kappa held at';
L{end+1} = '0.51 (level response unchanged; this re-times it only).';

write_results(outfile, L);
end

function s = tern(c, a, b)
if c, s = a; else, s = b; end
end
