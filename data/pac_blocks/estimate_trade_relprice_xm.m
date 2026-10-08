%% estimate_trade_relprice_xm.m — XM-T (2026-08-10) imports/exports cross-model pass.
%
% THREE QUESTIONS, each a family-vs-AUSPAC difference found by reading ECB-MC wp3119 §A.1,
% FR-BDF wp736 §4.6.4, PEER-B references/peerb/10.tradeblock.prg and PEER-A D1/D2/A2h:
%
% Q1 (XM-T2, imports).  AUSPAC's import target reads the RER (s_bar+s_gap) and the import
%     deflator's OWN EC RESIDUAL (p_M_ne - p_M_ne_star), au_pac.mod:3253. All three
%     comparators read the persistent RELATIVE IMPORT PRICE instead:
%       ECB-MC eq.16  a1 = -0.296/-0.301/-0.305/-0.343/-0.283 on (meed - yed), se ~0.024
%       PEER-B  tradeblock:78    -sigma_y_nc on (log pmgs_nc - log py_nc)
%       FR-BDF eq.74  beta1 = +1.11 (se 0.19) on (pX - pMO)
%     Does the AU cointegration prefer the relative price, the RER, or both?
%
% Q2 (XM-T1, imports SR).  AUSPAC imposes EXACTLY 1.0 on iad in dln_m_ne (au_pac.mod:3261).
%     All three comparators put a SUPRA-UNITARY coefficient on the CHANGE in import-adjusted
%     demand, with the long run still 1:
%       ECB-MC eq.17  a2mtr = 1.496 (se 0.205) -- and 1.496/1.497/1.498 in the other 4 countries
%       PEER-B  tradeblock:84/217   1.5 imposed, with a (1-1.5)*trend correction
%       FR-BDF eq.75  beta0 = 1.91 (se 0.13) on lagged Delta d_MO
%     AUSPAC's stand-in is chi_m_cyc = 0.50 in the LEVEL TARGET, whose .mod comment cites
%     "PEER-B tradeblock:217" -- which is this short-run coefficient, not a target term.
%     Is the AU short-run coefficient 1.0, or the family's ~1.5?
%
% Q3 (exports LR).  AUSPAC's export target reads gamma_x*(s_bar/100+s_gap) = a STATIONARY RER
%     gap (au_pac.mod:3206). Comparators read price competitiveness:
%       ECB-MC eq.19  a1xtr = -1.028..-1.157 (se ~0.16)
%       FR-BDF eq.70  beta1 = -1.27 (se 0.41)
%       PEER-B  tradeblock:135   -2.0 imposed
%     Measured on NON-RESOURCE exports (PEER-B's xgs_nc), with the unit world-demand elasticity
%     imposed as in every comparator.
%
% Run: $AUSPAC_MATLAB -batch "run('data/pac_blocks/estimate_trade_relprice_xm.m')"
% Output: data/pac_blocks/results_trade_relprice_xm.txt

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
proj = auspac_paths('root');
addpath(fullfile(proj,'data','pac_helpers'));
addpath(fullfile(proj,'data','pac_blocks','matlab_io'));
addpath(fullfile(proj,'data'));

D = load(fullfile(proj,'data','trade_price_data.mat'));
E = load(fullfile(proj,'archive','estimation_data.mat'));
M = load(fullfile(proj,'archive','estimation_meta.mat'));

fid = fopen(fullfile(proj,'data','pac_blocks','results_trade_relprice_xm.txt'),'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('XM-T trade relative-price / short-run-overshoot estimation\n');
pr('Generated %s\n\n', datetime('now'));

qk = @(d) year(d)*4 + floor((month(d)-1)/3);

%% ---------------------------------------------------------------- data assembly
% master grid = ipd_dates (deflators); everything mapped onto it by quarter key
md  = D.ipd_dates(:);  mk = qk(md);  T = numel(md);
put = @(src_dates, src_vals) local_map(qk(src_dates(:)), src_vals(:), mk);

lpX = log(D.p_X_lvl(:));  lpM = log(D.p_M_lvl(:));  lpQ = log(D.p_Q_lvl(:));
lcom = put(D.q_pcom_dates, log(D.pcom_lvl));
ltwi = put(D.q_twi_dates,  log(D.twi_lvl));
lx   = put(D.vol_dates,    log(D.x_vol));
lm   = put(D.vol_dates,    log(D.m_vol));
dln_x = put(D.vol_dates, D.dln_x);   dln_m = put(D.vol_dates, D.dln_m);
dln_g = put(D.vol_dates, D.dln_g);

est_start = M.meta.sample_start;  n_est = numel(E.dln_c);
ed = est_start + calquarters(0:n_est-1);
dln_c  = put(ed, E.dln_c);   dln_ib = put(ed, E.dln_ib);
pi_us  = put(ed, E.pi_us);   yhat_au = put(ed, E.yhat_au);

[ihd, ihl] = get_series('A2304098T');     % SA private GFCF dwellings total
ok = ~isnan(ihl);
dln_ih = put(ihd(ok), [NaN; diff(log(ihl(ok)))*100]);

try
    [igd, igl] = get_series('A2304116J');     % public GFCF (general government), SA
    ok = ~isnan(igl); dln_ig = put(igd(ok), [NaN; diff(log(igl(ok)))*100]);
    ig_note = 'dln_ig = A2304116J (public GFCF, SA)';
catch
    dln_ig = dln_g;  ig_note = 'dln_ig UNAVAILABLE in model_data -> proxied by dln_g (weight 0.046; immaterial)';
end

% measured world demand (P3, 2026-08-08)
W = readtable(fullfile(proj,'data','wdr_observable_q.csv'), 'CommentStyle','#');
wq = zeros(height(W),1);
for i=1:height(W)
    s = string(W.q(i)); wq(i) = double(extractBefore(s,5))*4 + double(extractAfter(s,"Q")) - 1;
end
lwdr = local_map(wq, W.ln_wdr_obs_x100/100, mk);

% resource export volumes (BoP goods CVM, items 1400+1450+1500 — the chi_xdd basis, reg §1.-19)
Bp = readtable(fullfile(proj,'data','abs_bop_goods_exports_cvm.csv'));
sel = ismember(Bp.DATA_ITEM,[1400 1450 1500]) & Bp.MEASURE==2;
Bs  = Bp(sel,:);
tp  = string(Bs.TIME_PERIOD);
bq  = double(extractBefore(tp,5))*4 + double(extractAfter(tp,"-Q")) - 1;
uq  = unique(bq);  xres = nan(numel(uq),1);
for i=1:numel(uq), xres(i) = sum(Bs.OBS_VALUE(bq==uq(i)),'omitnan'); end
xres_l = local_map(uq, xres, mk);

%% foreign price level (cumulated US inflation) and competitiveness
% comp = -(log RTWI) = -log TWI + log P_foreign - log P_Q  == the model's (pcm_aud - pQ_nm_cyc)
lpf = nan(T,1); acc = 0; started = false;
for t=1:T
    if ~isnan(pi_us(t)), if ~started, acc = 0; started = true; else, acc = acc + pi_us(t)/100; end
        lpf(t) = acc;
    elseif started, lpf(t) = acc; end
end
comp = -ltwi + lpf - lpQ;          % competitiveness: up = AU cheap
comp = comp - mean(comp,'omitnan');

relp_m = lpM - lpQ;                % ECB-MC (meed - yed) / PEER-B (pmgs_nc - py_nc)
relp_m = relp_m - mean(relp_m,'omitnan');
sgapp  = put(D.q_twi_dates, D.s_gap_proxy);   % log TWI - HP trend; NOTE: +ve = APPRECIATION
sgap_model = -sgapp;               % model sign convention: +ve s_gap = depreciation

%% iad from the COMPILED weights (au_pac.mod, queried 2026-08-10 via model_facts)
w_c=0.5146111234838946; w_ib=0.1771722719290163; w_ih=0.04751761596716478;
w_g=0.08331894256909451; w_x=0.1316488967325409; w_ig=0.045731149318288825;
g_drift = 0.75;                                   % g_c=g_ib=g_ih=g_g=g_x=g_y (compiled)
iad = w_c*(dln_c-g_drift) + w_ib*(dln_ib-g_drift) + w_ih*(dln_ih-g_drift) + ...
      w_g*(dln_g-g_drift) + w_x*(dln_x-g_drift)  + w_ig*(dln_ig-g_drift);
% NOTE: this omits the intra-leg splits (q_iad_cnr rental, s_iad_ne_ibm mining-capex slot,
% two-basis x). Those redistribute WITHIN legs and are scale-preserving by the N_iad pin;
% the level of iad is what the tests below need. Disclosed, not hidden.
ln_d_iad = local_cumsum(iad/100);

pr('Sample grid: %s .. %s (T=%d)\n', datestr(md(1)), datestr(md(end)), T);
pr('%s\n', ig_note);
pr('iad weights (compiled): c %.4f ib %.4f ih %.4f g %.4f x %.4f ig %.4f\n\n', ...
   w_c,w_ib,w_ih,w_g,w_x,w_ig);

%% ================================================================ Q1: imports LR
pr('================================================================\n');
pr('Q1 (XM-T2) IMPORTS LONG RUN — Engle-Granger, unit iad elasticity IMPOSED\n');
pr('   dependent: z = ln_m - ln_d_iad   (the N_iad unit-elasticity pin, reg 2026-08-07)\n');
pr('   family: ECB-MC eq.16 a1 = -0.30 (se 0.024) on (meed-yed); FR-BDF eq.74 beta1 = +1.11\n');
pr('================================================================\n');
z = lm - ln_d_iad;
specs = { 'I0 RER only            (incumbent gamma_m_ne)', [sgap_model] ,        {'s_gap'}
          'I1 rel. price only     (ECB-MC eq.16 / PEER-B) ', [relp_m],            {'(p_M-p_Q)'}
          'I2 both                                      ', [sgap_model relp_m], {'s_gap','(p_M-p_Q)'} };
for i=1:size(specs,1)
    run_eg(fid, specs{i,1}, z, specs{i,2}, specs{i,3});
end
% robustness: free demand elasticity
pr('\n  [robustness] free demand elasticity (unit pin RELAXED):\n');
run_eg(fid, 'I1f rel. price, free beta_iad          ', lm, [ln_d_iad relp_m], {'ln_d_iad','(p_M-p_Q)'});

% ECB-MC eq.16 carries a TREND in the cointegrating vector (a2mtr, 0.001-0.004 in all five
% countries). Without it the AU (p_M-p_Q) coefficient is a trend-on-trend artefact: AU import
% prices fell ~40% against the GDP deflator 1990-2020 on globalisation, which no relative-price
% elasticity should be asked to explain. Re-run the family spec AS SPECIFIED.
trend = (1:T)'; trend(~isfinite(z)) = trend(~isfinite(z));
pr('\n  [ECB-MC eq.16 AS SPECIFIED — trend in the cointegrating vector]:\n');
run_eg(fid, 'I0t RER + trend                        ', z, [sgap_model trend], {'s_gap','trend'});
run_eg(fid, 'I1t rel. price + trend                 ', z, [relp_m trend],     {'(p_M-p_Q)','trend'});
run_eg(fid, 'I3t competitiveness + trend            ', z, [comp trend],       {'comp','trend'});
run_eg(fid, 'I2t both + trend                       ', z, [sgap_model relp_m trend], {'s_gap','(p_M-p_Q)','trend'});

%% ================================================================ Q2: imports SR
pr('\n================================================================\n');
pr('Q2 (XM-T1) IMPORTS SHORT RUN — free coefficient on iad\n');
pr('   dln_m = c + b0*ecgap(-1) + b1*dln_m(-1) + phi*iad  [+ theta*yhat_au(-1)]\n');
pr('   AUSPAC imposes phi = 1. Family: ECB-MC 1.496 (se .205) / PEER-B 1.5 / FR-BDF 1.91\n');
pr('================================================================\n');
% ecgap from spec I2 (the richest LR); recomputed inside
[~, ecI2] = run_eg([], '', z, [sgap_model relp_m], {});
[~, ecI1t] = run_eg([], '', z, [relp_m (1:T)'], {});
L = @(x)[NaN; x(1:end-1)];
srspecs = { 'S1 baseline (no gap-level term)      ', [ones(T,1) L(ecI2) L(dln_m) iad],              {'c','ecgap(-1)','dln_m(-1)','iad'}
            'S2 + yhat_au(-1)  (chi_m_cyc object) ', [ones(T,1) L(ecI2) L(dln_m) iad L(yhat_au)],  {'c','ecgap(-1)','dln_m(-1)','iad','yhat_au(-1)'}
            'S3 gap from I1t (trend-corrected LR) ', [ones(T,1) L(ecI1t) L(dln_m) iad],            {'c','ecgap(-1)','dln_m(-1)','iad'}
            'S4 NO gap at all (phi robustness)    ', [ones(T,1) L(dln_m) iad],                     {'c','dln_m(-1)','iad'} };
for i=1:size(srspecs,1)
    b = run_ols(fid, srspecs{i,1}, dln_m, srspecs{i,2}, srspecs{i,3});
    ip = find(strcmp(srspecs{i,3},'iad'));
    if ~isempty(b)
        pr('      H0: phi = 1.00 (AUSPAC)  -> t = %+6.2f\n', (b.b(ip)-1)/b.se(ip));
        pr('      H0: phi = 1.50 (family)  -> t = %+6.2f\n', (b.b(ip)-1.5)/b.se(ip));
    end
end
% pre-COVID robustness (COVID import collapse/rebound is the obvious threat to phi)
pre = md < datetime(2020,1,1);
Xp = [ones(T,1) L(ecI1t) L(dln_m) iad]; yp = dln_m;
Xp(~pre,:) = NaN; yp(~pre) = NaN;
bp = run_ols(fid, 'S5 pre-COVID (<= 2019Q4)             ', yp, Xp, {'c','ecgap(-1)','dln_m(-1)','iad'});
if ~isempty(bp)
    pr('      H0: phi = 1.00 (AUSPAC)  -> t = %+6.2f\n', (bp.b(4)-1)/bp.se(4));
    pr('      H0: phi = 1.50 (family)  -> t = %+6.2f\n', (bp.b(4)-1.5)/bp.se(4));
end

%% ================================================================ Q3: exports LR
pr('\n================================================================\n');
pr('Q3 EXPORTS LONG RUN — NON-RESOURCE exports (PEER-B xgs_nc), unit world-demand IMPOSED\n');
pr('   dependent: ln_x_nc - ln_wdr    ; family price elasticity 1.03-1.27 (ECB-MC/FR-BDF)\n');
pr('   caveat: x_nc = x_vol - x_res on chain volumes (not exactly additive) — disclosed\n');
pr('================================================================\n');
xres_share = xres_l ./ max(xres_l);      %#ok<NASGU>
xnc = exp(lx) - xres_l*NaN;              % placeholder replaced below
% put both on a common scale: rescale resource CVM ($m) to the x_vol index by regression-free
% ratio at the overlap mean, then subtract.
ov = isfinite(exp(lx)) & isfinite(xres_l);
if sum(ov) > 20
    k = mean(exp(lx(ov)))/mean(xres_l(ov)) * 0.5;    % resource ~ 50% of exports by value
    xnc = exp(lx) - k*xres_l;
    bad = ~(xnc > 0); xnc(bad) = NaN;
    lxnc = log(xnc);
    pr('  x_res rescaled by k=%.5f (resource set to ~50%% of the export index by construction)\n', k);
    run_eg(fid, 'X0 RER only         (incumbent gamma_x)', lxnc - lwdr, [sgap_model],       {'s_gap'});
    run_eg(fid, 'X1 competitiveness  (ECB-MC eq.19)     ', lxnc - lwdr, [comp],             {'comp'});
    run_eg(fid, 'X2 both                                ', lxnc - lwdr, [sgap_model comp],  {'s_gap','comp'});
    pr('\n  [robustness] TOTAL exports, same specs (composite target, no capacity legs):\n');
    run_eg(fid, 'XT0 RER only                           ', lx - lwdr, [sgap_model],  {'s_gap'});
    run_eg(fid, 'XT1 competitiveness                    ', lx - lwdr, [comp],        {'comp'});

    % PRE-COVID — mandatory after Q2 showed phi=1.37 was a COVID artefact (S5).
    pr('\n  [PRE-COVID <= 2019Q4] — the same specs, COVID excluded:\n');
    msk = @(v) local_mask(v, md < datetime(2020,1,1));
    run_eg(fid, 'X1p  competitiveness, non-resource      ', msk(lxnc - lwdr), [msk(comp)], {'comp'});
    run_eg(fid, 'XT1p competitiveness, TOTAL exports     ', msk(lx  - lwdr), [msk(comp)],  {'comp'});
    run_eg(fid, 'XT0p RER only,       TOTAL exports      ', msk(lx  - lwdr), [msk(sgap_model)], {'s_gap'});
    pr('\n  [PRE-COVID <= 2019Q4] imports LR, ECB-MC eq.16 as specified:\n');
    run_eg(fid, 'I1tp rel. price + trend                 ', msk(z), [msk(relp_m) msk((1:T)')], {'(p_M-p_Q)','trend'});
    run_eg(fid, 'I0tp RER + trend                        ', msk(z), [msk(sgap_model) msk((1:T)')], {'s_gap','trend'});
else
    pr('  INSUFFICIENT OVERLAP for the non-resource split — skipped.\n');
end

fclose(fid);
type(fullfile(proj,'data','pac_blocks','results_trade_relprice_xm.txt'));

%% ---------------------------------------------------------------- helpers
function v = local_map(src_key, src_val, tgt_key)
    v = nan(numel(tgt_key),1);
    for t = 1:numel(tgt_key)
        ix = find(src_key == tgt_key(t), 1);
        if ~isempty(ix), v(t) = src_val(ix); end
    end
end

function c = local_cumsum(x)
    c = nan(size(x)); acc = 0; started = false;
    for t = 1:numel(x)
        if ~isnan(x(t))
            if ~started, acc = 0; started = true; else, acc = acc + x(t); end
            c(t) = acc;
        elseif started, c(t) = acc; end
    end
end

function [out, ec] = run_eg(fid, label, y, X, names)
    T = numel(y); Xf = [ones(T,1) X];
    g = all(isfinite([y Xf]),2); n = sum(g);
    ec = nan(T,1); out = [];
    if n < 30
        if ~isempty(fid), fprintf(fid,'  %s : only %d obs — SKIPPED\n', label, n); end
        return
    end
    b = Xf(g,:)\y(g); u = y - Xf*b; ec(g) = u(g);
    % HAC (Newey-West, Andrews-style lag)
    L = floor(4*(n/100)^(2/9)); Xg = Xf(g,:); ug = u(g);
    S = (Xg.*ug)'*(Xg.*ug);
    for l = 1:L
        w = 1 - l/(L+1);
        G = (Xg(1+l:end,:).*ug(1+l:end))'*(Xg(1:end-l,:).*ug(1:end-l));
        S = S + w*(G+G');
    end
    XtX = Xg'*Xg; V = (XtX\S)/XtX; se = sqrt(diag(V));
    % Engle-Granger ADF(4) on the residual
    ur = ug; dur = diff(ur); rl = ur(1:end-1); p = 4; Z = rl;
    for k=1:p, Z = [Z, [nan(k,1); dur(1:end-k)]]; end %#ok<AGROW>
    gg = all(isfinite([dur Z]),2);
    ba = Z(gg,:)\dur(gg); ea = dur(gg)-Z(gg,:)*ba;
    s2 = (ea'*ea)/(sum(gg)-size(Z,2)); Va = s2*inv(Z(gg,:)'*Z(gg,:)); %#ok<MINV>
    t_eg = ba(1)/sqrt(Va(1,1));
    ar1  = rl(gg(1:end))'*0; ar1 = corr(ur(2:end), ur(1:end-1), 'rows','complete');
    if isempty(fid), out = []; return; end
    fprintf(fid,'\n  %s   n=%d\n', label, n);
    for k=1:numel(names)
        fprintf(fid,'      %-14s %+8.4f  (HAC se %6.4f, t %+6.2f)\n', names{k}, b(k+1), se(k+1), b(k+1)/se(k+1));
    end
    fprintf(fid,'      EG-ADF t = %+6.2f  (5%% crit ~ -3.4 with 1 regressor, ~-3.8 with 2) | resid AR(1) = %.4f\n', t_eg, ar1);
    out.b = b; out.se = se; out.t_eg = t_eg;
end

function out = run_ols(fid, label, y, X, names)
    g = all(isfinite([y X]),2); n = sum(g); out = [];
    if n < 30, fprintf(fid,'  %s : only %d obs — SKIPPED\n', label, n); return; end
    Xg = X(g,:); yg = y(g);
    b = Xg\yg; u = yg - Xg*b; k = size(Xg,2);
    L = floor(4*(n/100)^(2/9)); S = (Xg.*u)'*(Xg.*u);
    for l=1:L
        w = 1 - l/(L+1);
        G = (Xg(1+l:end,:).*u(1+l:end))'*(Xg(1:end-l,:).*u(1:end-l));
        S = S + w*(G+G');
    end
    XtX = Xg'*Xg; V = (XtX\S)/XtX; se = sqrt(diag(V));
    R2 = 1 - (u'*u)/sum((yg-mean(yg)).^2);
    fprintf(fid,'\n  %s   n=%d  R2=%.4f\n', label, n, R2);
    for j=1:k
        fprintf(fid,'      %-14s %+8.4f  (HAC se %6.4f, t %+6.2f)\n', names{j}, b(j), se(j), b(j)/se(j));
    end
    out.b = b; out.se = se;
end

function v = local_mask(x, keep)
    v = x; v(~keep) = NaN;
end
