function estimate_comfx_impact_usd()
% estimate_comfx_impact_usd -- R204 step 1b. Step 1 (estimate_comfx_impact.m) regressed on dAU_PCOM_L, whose HISTORY is the RBA index
% in AUSTRALIAN DOLLARS (GRCPAIAD, build_dbase.m:152): an AUD appreciation lowers it, so the regressor carries the dependent variable
% and the coefficient is biased toward depreciation (measured -0.15..-0.25). The simulation reads AU_PCOM_L as a FOREIGN-CURRENCY world
% price (fuel, oil, the mining deflator and tradables CPI all add AU_E_L to it), so its history-consistent regressor is the US$ index
% GRCPAIUSD -- the one the data elasticity (phase A, 2026-07-27) was measured on.
% (0) sanity: the reduced form dAU_S_GAP_hist (= -100 dln TWI) on 100*dln pcom_USD must reproduce the phase-A impact (~0.22).
% (1) the simulation's GAP on history: g = AU_S_GAP_hist - S_BAR_usd, with S_BAR_usd = AU_S_BAR_hist + 100*theta*(ln pcom_AUD - ln pcom_USD)
%     (the anchor's commodity leg rebuilt on the US$ index; constants go to the regression constant). Conditional on the shipped law
%     (rho, uip, pi, nfa at their values): r = g - rho*g(-1) - offsets on [1, -100*dln pcom_USD], HAC NW(4); and joint (rho free).
% CWD auspac/model; data via get_series (the doctrine). Token 'COMFX IMPACT ESTIMATE USD: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'CWD must be auspac/model');
here = fileparts(mfilename('fullpath')); out = fullfile(here, '..', 'evidence', 'db5', 'r204');
repo = fileparts(fileparts(pwd)); addpath(fullfile(repo, 'data'));
d = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
P = jsondecode(fileread(fullfile('..', 'aux', 'auspac_model_object.json'))); Q = P.param; if iscell(Q), Q = [Q{:}]; end
pv = @(n) Q(find(strcmp({Q.name}, n), 1)).value;
rho = pv('au_s_rho'); uip = pv('au_s_uip'); spi = pv('au_s_pi'); nfa = pv('au_s_nfa'); th = pv('au_theta_rer_com');
[du, vu] = get_series('GRCPAIUSD'); [da, va] = get_series('GRCPAIAD');
% align on the dbase quarters
qd = d.dates; pc = d.AU_PCOM_L.data; n = numel(pc);
% get_series returns datetimes; the quarter's month label is either its first or its last month. Try both and keep the one under which
% the AUD index reproduces the dbase's AU_PCOM_L exactly (the dbase IS that index) -- the alignment is then proved, not assumed.
best = Inf;
for mo = [-2 0]
    lu_ = nan(n, 1); la_ = nan(n, 1);
    for i = 1:n
        s_ = char(qd(i)); yr = str2double(s_(1:4)); qq = str2double(s_(end));
        j = find(year(du) == yr & month(du) == 3*qq + mo, 1); if ~isempty(j), lu_(i) = log(vu(j)); end
        j = find(year(da) == yr & month(da) == 3*qq + mo, 1); if ~isempty(j), la_(i) = log(va(j)); end
    end
    okk = isfinite(la_) & isfinite(pc);
    if nnz(okk) > 50, e_ = max(abs(la_(okk) - pc(okk))); if e_ < best, best = e_; lu = lu_; la = la_; end, end
end
assert(best < 1e-8, 'estimate_comfx_impact_usd: the AUD index does not reproduce AU_PCOM_L under either month label (best %.3g)', best);
fr = fopen(fullfile(out, 'comfx_impact_estimate_usd.txt'), 'w');
fprintf(fr, 'COMFX IMPACT ESTIMATE, US$ INDEX (R204 step 1b) | %s | theta_rer_com %.4f rho %.4f uip %.4f pi %.4f nfa %.3e\n', ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), th, rho, uip, spi, nfa);
ok = isfinite(la) & isfinite(pc);
fprintf(fr, 'alignment check: max|ln GRCPAIAD (get_series) - AU_PCOM_L (dbase)| = %.2e over %d quarters (must be ~0: the dbase IS the AUD index)\n', max(abs(la(ok) - pc(ok))), nnz(ok));
SG = d.AU_S_GAP.data; SB = d.AU_S_BAR.data; PV = d.AU_PV_I_UIP.data; pg = d.AU_PI_GAP.data; pu = d.AU_PI_US_GAP.data;
ng = d.AU_NFA_GDP.data; nb = d.AU_NFA_BAR.data;
SBu = SB + 100*th*(la - lu); g = SG - SBu;
t = (2:n)'; xu = 100*(lu(t) - lu(t-1)); xa = 100*(la(t) - la(t-1));
off = -uip*100*PV(t) + spi*pg(t) - spi*pu(t) - nfa*100*ng(t-1) + nfa*100*nb(t-1);
dt = qd(t);
for smp = {{'1995Q1-2026Q2', '1995Q1', '2026Q2'}, {'1995Q1-2019Q4', '1995Q1', '2019Q4'}}
    sm = smp{1}; in = (dt >= dates(sm{2})) & (dt <= dates(sm{3}));
    in = in(:) & isfinite(xu) & isfinite(g(t)) & isfinite(g(t-1)) & isfinite(off) & isfinite(SG(t)) & isfinite(SG(t-1));
    [b0, s0] = olshac(SG(t(in)) - SG(t(in)-1), [ones(nnz(in), 1), xu(in)], 4);
    [ba, sa] = olshac(SG(t(in)) - SG(t(in)-1), [ones(nnz(in), 1), xa(in)], 4);
    fprintf(fr, '\n[%s] n=%d\n  (0) reduced form dS_GAP_hist on 100*dln pcom: US$ slope %.4f (HAC se %.4f) => impact elasticity %.3f appreciation-positive | AUD-index slope %.4f (se %.4f) => %.3f (numeraire-contaminated)\n', ...
            sm{1}, nnz(in), b0(2), s0(2), -b0(2), ba(2), sa(2), -ba(2));
    r = g(t(in)) - rho*g(t(in)-1) - off(in);
    [b1, s1] = olshac(r, [ones(nnz(in), 1), -xu(in)], 4);
    fprintf(fr, '  (1) CONDITIONAL on the shipped law, gap vs the US$ anchor: au_s_dpcom = %.5f HAC se %.5f t = %.2f\n', b1(2), s1(2), b1(2)/s1(2));
    [b2, s2] = olshac(g(t(in)) - off(in), [ones(nnz(in), 1), g(t(in)-1), -xu(in)], 4);
    fprintf(fr, '      JOINT (rho free):                                       au_s_dpcom = %.5f HAC se %.5f t = %.2f | rho %.4f (se %.4f)\n', b2(3), s2(3), b2(3)/s2(3), b2(2), s2(2));
end
fprintf(fr, '\nR199 needs au_s_dpcom ESTIMATED AND SIGNIFICANT (and, on the step-0 arm-B control 0.1865, about 0.034..0.083 to land in 0.2206..0.27).\n');
fprintf(fr, 'COMFX IMPACT ESTIMATE USD: DONE\n'); fclose(fr);
type(fullfile(out, 'comfx_impact_estimate_usd.txt'));
end

function [b, se] = olshac(y, X, L)
b = X \ y; e = y - X*b; n = numel(y); XX = inv(X'*X); S = zeros(size(X, 2));
for l = 0:L
    w = 1 - l/(L+1); G = zeros(size(X, 2));
    for i = l+1:n, G = G + e(i)*e(i-l)*(X(i, :)'*X(i-l, :)); end
    if l == 0, S = S + G; else, S = S + w*(G + G'); end
end
se = sqrt(diag(XX*S*XX));
end
