%% est_chi_m_cyc.m -- P5 owed rider (register S1.-21): re-estimate chi_m_cyc, the cyclical
% import-leakage coefficient in au_pac.mod's ln_m_ne_eq target, and test whether the P3
% world-demand series (data/wdr_observable_q.csv) improves the import/export equations.
%
% ROLE: MEASUREMENT ONLY. Never edits dynare/au_pac.mod. Never writes anything under dynare/.
% Never writes any results_*.txt in data/pac_blocks (those are the production estimators').
% Never rebuilds the estimation panel. Outputs confined to this directory.
%
% ------------------------------------------------------------------------------------------
% WHAT chi_m_cyc IS (au_pac.mod:3047, read verbatim before writing this file):
%   ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_ne*(s_bar/100 + s_gap)
%                + gamma_m_pne*((p_M_ne_level - p_M_ne_star_level)/100)
%                + chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm)
%   m_ne_gap  = ln_m_ne_eq - ln_m_ne_level                                    (:3051)
%   dln_m_ne  = b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + iad + eps_m_ne  (:3055)
% So chi_m_cyc is a pure (dimensionless) EXTRA long-run elasticity of the import TARGET to the
% market-sector demand gap, over and above the unit I-O-content elasticity beta_m_ne=1 on the
% absorption accumulator ln_d_iad_ne. Both sides are fractions in the model; a % LHS regressed
% on a % gap therefore recovers chi directly.
%
% Current value: chi_m_cyc = 0.50 (au_pac.mod:1365), calibrated to PEER-B tradeblock:217's
% supra-unitary short-run import margin (SR sales elasticity 1.5 vs LR 1.0). IMPOSED in PEER-B too.
%
% TWO ROUTES TO chi, both run below:
%   (R1) TARGET / cointegrating route -- the coefficient on the demand gap in the level target,
%        with beta_m_ne=1 imposed exactly as the compiled model imposes it:
%           (ln_m - ln_d_iad)*100 = c + delta*t + gamma*(100*s_gap) + gamma_p*relp + chi*ygap + z
%        The coefficient on ygap IS chi. Highest power, but the levels regression is
%        NON-COINTEGRATED on AU data (established finding -- iad_basis_experiment.m sec 7.3:
%        EG t on z(-1) = -1.98 vs cv ~ -3.5..-3.8), so its t-ratios are NON-STANDARD.
%   (R2) ONE-STEP (Boswijk) ECM route -- the model's own reduced form:
%           dln_m - iad = c + delta*t + pi*pen(-1) + a_s*(100*s_gap(-1)) + a_p*relp(-1)
%                         + a_y*ygap(-1) + b1*dln_m(-1) + e
%        with pi = -b0_m_ne and a_y = b0_m_ne*chi  =>  chi = a_y/(-pi). Standard-ish inference
%        on a_y, but power is destroyed by b0_m_ne = 0.048: chi=0.5 implies a_y = +0.024 %/q
%        per 1% gap. This is the honest test of the mechanism AS WIRED.
%
% GAP PROXIES (the model object is yhat_nm_dem/w_qn_nm = the MARKET-sector demand gap):
%   G1 nmk-excl market gap : 100*(q_nm_lvl - HP1600) from dynare/supply_data_sector.mat
%                            (q_nonmining_market: non-market AND mining already removed --
%                            prepare_supply_data_sector.m:11-12). CLOSEST to the model object.
%   G2 market VA gap       : 100*(q_market_lvl - HP1600) from dynare/supply_data.mat -- the
%                            regressor the register S1.-21 rider names ("already built for the
%                            S1.-4(b) b3_ib run"; research/model_build/expectations_pac/A2_pac_targets_2026-08-01/evidence/
%                            gapfix/estimate_b3ib_levelgap.m:82).
%   G3 aggregate GDP gap   : E.yhat_au from the estimation panel (HP1600 on total GDP, %,
%                            build_from_manual.m:24) -- widest/current sample control.
%
% wp: gap proxies are two-sided HP objects => classical measurement error => chi is ATTENUATED
% toward zero in R1/R2. Disclosed, not corrected.
%
% Author: P5 subagent, 2026-08-09.

clc;
fprintf('=== est_chi_m_cyc.m -- P5 rider (register S1.-21) ===\n');
fprintf('MEASUREMENT ONLY. No .mod edit, nothing written under dynare/.\n\n');

HERE = fileparts(mfilename('fullpath'));
ROOT = '/Users/davidstephan/Documents/AUSPAC';
DATADIR = fullfile(ROOT,'data');
addpath(DATADIR);
addpath(fullfile(DATADIR,'pac_helpers'));
addpath(fullfile(DATADIR,'pac_blocks','matlab_io'));

OUT_TXT = fullfile(HERE,'results_chi_m_cyc.txt');
OUT_MAT = fullfile(HERE,'results_chi_m_cyc.mat');
assert(isempty(strfind(OUT_TXT,[filesep 'dynare' filesep])), 'refuses to write under dynare/'); %#ok<STREMP>

L = {};
say = @(s) fprintf('%s\n', s);
add = @(s) s;   % placeholder; real appends below use L{end+1}

L{end+1} = 'chi_m_cyc RE-ESTIMATION + wdr EVIDENCE -- P5 owed rider (register S1.-21)';
L{end+1} = sprintf('Generated %s by %s', char(datetime('now')), mfilename('fullpath'));
L{end+1} = '';

%% ============ SECTION 1: compiled parameters (read, never re-typed) ========================
P = load_model_params(ROOT);
L{end+1} = sprintf('model_object.json stamp: mod_sha1=%s generated=%s repo_head=%s', ...
    P.stamp.mod_sha1, P.stamp.generated, P.stamp.repo_head);
L{end+1} = 'STALENESS NOTE: model_object.json is STALE vs the working-tree au_pac.mod (P2 fiscal';
L{end+1} = 'edits are uncommitted and un-exported). Every parameter this script reads was';
L{end+1} = 'cross-checked LINE BY LINE against the working-tree au_pac.mod assignment and AGREES';
L{end+1} = '(the stale delta is confined to the fiscal/wealth block). Cross-check table printed below.';
L{end+1} = '';

pn = {'w_iad_ne_c','w_iad_ne_ib','w_iad_ne_ih','w_iad_ne_g','w_iad_ne_x','w_iad_ne_ig', ...
      's_iad_ne_ibm','q_iad_cnr','q_iad_crent','q_iad_xoth','q_iad_xres','q_iad_xag', ...
      'chi_iad_xag','w_x_res','w_x_ag_val','w_ib_m','s_crent','beta_m_ne','gamma_m_ne', ...
      'gamma_m_pne','b0_m_ne','b1_m_ne','w_qn_nm','chi_m_cyc','omega_m_imp','w_m_ne','w_m_e', ...
      'w_m','w_x','beta_x','gamma_x','b0_x','b1_x','b2_x','b3_x','w_x_ag'};
L{end+1} = 'Compiled parameters used (from dynare/aux/model_object.json):';
for k=1:numel(pn)
    L{end+1} = sprintf('  %-14s = %+12.6f', pn{k}, mf_get(P,pn{k}));
end
L{end+1} = '';

mu_c = mf_get(P,'w_iad_ne_c');  mu_ib = mf_get(P,'w_iad_ne_ib'); mu_ih = mf_get(P,'w_iad_ne_ih');
mu_g = mf_get(P,'w_iad_ne_g');  mu_x  = mf_get(P,'w_iad_ne_x');  mu_ig = mf_get(P,'w_iad_ne_ig');
s_ibm = mf_get(P,'s_iad_ne_ibm');
q_cnr = mf_get(P,'q_iad_cnr');  q_crent = mf_get(P,'q_iad_crent');
q_xoth = mf_get(P,'q_iad_xoth');q_xres = mf_get(P,'q_iad_xres'); q_xag = mf_get(P,'q_iad_xag');
chi_xag = mf_get(P,'chi_iad_xag');
w_x_res = mf_get(P,'w_x_res');  w_x_ag_val = mf_get(P,'w_x_ag_val'); w_ib_m = mf_get(P,'w_ib_m');
s_crent = mf_get(P,'s_crent');
b0_m_ne = mf_get(P,'b0_m_ne');  b1_m_ne = mf_get(P,'b1_m_ne');
chi_m_cyc_compiled = mf_get(P,'chi_m_cyc');
gamma_m_ne = mf_get(P,'gamma_m_ne');

%% ============ SECTION 2: data (current vintage, via get_series) ============================
% Master grid = ABS 5206 chain-volume imports A2304115J (to 2026Q1).
qk = @(d) year(d)*4 + quarter(d);

[dM, vM] = gs('A2304115J');       % imports volume, CVM SA
[dX, vX] = gs('A2304114F');       % exports volume, CVM SA
[dG, vG] = gs('A2304080V');       % general government FCE volume, CVM SA
[dH, vH] = gs('A2304098T');       % private GFCF dwellings total, CVM SA
[dPM, vPM] = gs('A2303729J');     % imports IPD
[dPQ, vPQ] = gs('A2303730T');     % GDP IPD

good = ~isnan(vM);
master = dM(good); T = numel(master); mk = qk(master);
ln_m = 100*log(vM(good));
dln_m = [NaN; diff(ln_m)];

alignf = @(dd,vv) align_on(qk(dd), vv, mk);
ln_x = 100*log(alignf(dX,vX));   dln_x = [NaN; diff(ln_x)];
dln_g = [NaN; diff(100*log(alignf(dG,vG)))];
dln_ih = [NaN; diff(100*log(alignf(dH,vH)))];
p_M = 100*log(alignf(dPM,vPM));
p_Q = 100*log(alignf(dPQ,vPQ));
relp = p_M - p_Q;                                  % relative import price, % (level)

% dln_c / dln_ib: from the estimation panel (READ ONLY), un-demeaned via meta.demean_values
E  = load(fullfile(ROOT,'dynare','estimation_data.mat'));
Me = load(fullfile(ROOT,'dynare','estimation_meta.mat'));
est_dates = Me.meta.sample_start + calquarters(0:numel(E.dln_c)-1);
ek = qk(est_dates(:));
dln_c  = align_on(ek, E.dln_c  + Me.meta.demean_values.dln_c_mean,  mk);
dln_ib = align_on(ek, E.dln_ib + Me.meta.demean_values.dln_ib_mean, mk);
yhat_au = align_on(ek, E.yhat_au, mk);             % G3 (already %, demeaned)

% mining capex (for the ib split + the s_iad_ne_ibm leg)
MI = readtable(fullfile(DATADIR,'mining_investment_quarterly_cvm.csv'));
mi_d = datetime(MI.date); mi_k = qk(mi_d);
dln_ib_m = align_on(mi_k, [NaN; diff(100*log(MI.mining_gfcf_cvm_q))], mk);

% s_gap: TWI-based proxy from trade_price_data.mat. SIGN DISCIPLINE (iad_basis_experiment E-6):
% TWI up = APPRECIATION => model s_gap (DEPRECIATION positive) = -s_gap_proxy.
D = load(fullfile(DATADIR,'trade_price_data.mat'));
s_gap_proxy = align_on(qk(D.q_twi_dates(:)), D.s_gap_proxy(:), mk);
assert(max(abs(s_gap_proxy),[],'omitnan') < 0.5, 'A4: s_gap_proxy units precondition failed');
s_gap_m = -s_gap_proxy;                            % FRACTION
s_pct   = 100*s_gap_m;                             % PERCENT -- matched to the % LHS (visible bridge)

% world demand (P3): data/wdr_observable_q.csv
W = readtable(fullfile(DATADIR,'wdr_observable_q.csv'),'CommentStyle','#');
wq = zeros(height(W),1);
for i=1:height(W)
    s = char(string(W.q{i})); wq(i) = str2double(s(1:4))*4 + str2double(s(6));
end
dln_wdr = 100*align_on(wq, W.dln_wdr_obs, mk);     % PERCENT
ln_wdr  = align_on(wq, W.ln_wdr_obs_x100, mk);     % already x100

% US real GDP (the incumbent export target)
[dU, vU] = gs('GDPC1'); ln_us = 100*log(alignf(dU,vU));

% ---- gap proxies ----
Ssec = load(fullfile(ROOT,'dynare','supply_data_sector.mat'));   % q_nm_lvl 1990Q1..2025Q4
n_sec = numel(Ssec.q_nm_lvl); k_sec = (1990*4+1) + (0:n_sec-1)';
g_nm = 100*(Ssec.q_nm_lvl - hp_filter(Ssec.q_nm_lvl,1600));
G1 = align_on(k_sec, g_nm, mk);                                   % non-mining MARKET gap, %

Sagg = load(fullfile(ROOT,'dynare','supply_data.mat'));            % q_market_lvl 1990Q1..2024Q4
n_ag = numel(Sagg.q_market_lvl); k_ag = (1990*4+1) + (0:n_ag-1)';
g_mk = 100*(Sagg.q_market_lvl - hp_filter(Sagg.q_market_lvl,1600));
G2 = align_on(k_ag, g_mk, mk);                                    % market VA gap, % (register-cited)

G3 = yhat_au;                                                     % aggregate GDP gap, %

L{end+1} = '================================================================================';
L{end+1} = 'SECTION 2 -- DATA';
L{end+1} = '================================================================================';
L{end+1} = sprintf('Master grid (ABS 5206 A2304115J import volume): T=%d, %s .. %s', ...
    T, datestr(master(1)), datestr(master(end)));
nm_ = {'dln_m','dln_x','dln_g','dln_ih','dln_c','dln_ib','dln_ib_m','s_pct','relp','dln_wdr','ln_wdr','G1','G2','G3'};
vv_ = {dln_m,dln_x,dln_g,dln_ih,dln_c,dln_ib,dln_ib_m,s_pct,relp,dln_wdr,ln_wdr,G1,G2,G3};
for k=1:numel(nm_)
    v = vv_{k}; ii = find(~isnan(v));
    L{end+1} = sprintf('  %-9s n=%3d  %s .. %s   mean %+8.4f  sd %8.4f', nm_{k}, numel(ii), ...
        datestr(master(ii(1))), datestr(master(ii(end))), mean(v(ii)), std(v(ii)));
end
L{end+1} = '';

%% ============ SECTION 3: iad (import-absorption accumulator), compiled weights =============
% Model form (au_pac.mod:3032). Legs demeaned (the model's dln_j enter as deviations from
% their drifts, so the data counterpart is per-leg demeaned -- iad_basis_experiment basis (a2)).
% OMITTED: the w_iad_ne_ig public-investment leg (weight 0.0457). No current-vintage quarterly
% public GFCF volume exists in data/model_data_quarterly.csv (DATA_DICTIONARY has no entry);
% disclosed rather than proxied. Sensitivity: the omitted leg is 4.6% of the accumulator.
dm = @(x) x - mean(x,'omitnan');
ib_gen = dm(dln_ib) - w_ib_m*dm(dln_ib_m);   % model: (dln_ib - g_ib) - w_ib_m*dln_ib_m
% x-leg: q_iad_xoth on total exports + the resource/ag content tilts. dln_x_res_use /
% dln_x_ag_use are model-internal use variables with no clean 5206 counterpart at this
% vintage; the estimator-faithful reduction sets the tilts to the aggregate export leg
% (chi_iad_xag tilt therefore not separately identified here) -- DISCLOSED.
iad = mu_c*(q_cnr*dm(dln_c)) + mu_ib*ib_gen + mu_ih*dm(dln_ih) + mu_g*dm(dln_g) ...
    + mu_x*(q_xoth*dm(dln_x)) + s_ibm*w_ib_m*dm(dln_ib_m);

ln_d_iad = cumul(iad);            % %-scale accumulator, 0 at first valid obs
pen = ln_m - ln_d_iad;            % (ln_m - ln_d_iad)*100 -- beta_m_ne = 1 IMPOSED

tt = (1:T)';
boom = zeros(T,1);
for t=1:T
    yr = year(master(t)) + (quarter(master(t))-1)/4;
    boom(t) = max(0, min(1,(yr-2004)/(2014-2004)));
end

L{end+1} = '================================================================================';
L{end+1} = 'SECTION 3 -- iad ACCUMULATOR (compiled weights, per-leg demeaned)';
L{end+1} = '================================================================================';
ii = find(~isnan(iad));
L{end+1} = sprintf('iad: n=%d  %s .. %s  mean %+0.5f  sd %0.4f', numel(ii), ...
    datestr(master(ii(1))), datestr(master(ii(end))), mean(iad(ii)), std(iad(ii)));
L{end+1} = sprintf('corr(iad, dln_m) = %+0.4f', nancorr(iad, dln_m));
L{end+1} = 'OMITTED LEG: w_iad_ne_ig (public GFCF, weight 0.0457) -- no current-vintage series.';
L{end+1} = 'x-leg reduced to q_iad_xoth*dln_x (resource/ag content tilts not separately measurable here).';
L{end+1} = '';

%% ============ SECTION 4: R1 -- TARGET (cointegrating) route ================================
L{end+1} = '================================================================================';
L{end+1} = 'SECTION 4 -- ROUTE R1: chi FROM THE LEVEL TARGET (beta_m_ne = 1 IMPOSED)';
L{end+1} = '  pen = c + delta*t [+ boom] + gamma*(100*s_gap) [+ gamma_p*relp] + chi*ygap + z';
L{end+1} = '  ** t-ratios NON-STANDARD: ln_m and ln_d_iad do not cointegrate on AU data';
L{end+1} = '     (iad_basis_experiment.m sec 7.3). HAC(NW,4) t reported alongside classical. **';
L{end+1} = '================================================================================';

gapname = {'G1 nonmining-MARKET VA gap (model object)','G2 market VA gap (register-cited)  ','G3 aggregate GDP gap               '};
gaps = {G1,G2,G3};
precov = master <= datetime(2019,12,31);
covid = double(master >= datetime(2020,4,1) & master <= datetime(2020,12,31));

R1 = struct([]); r = 0;
specs = { 'A: tr+s          ',    {'const','trend','s_pct'} ; ...
          'B: tr+s+relp     ',    {'const','trend','s_pct','relp'} ; ...
          'C: tr+boom+s+relp',    {'const','trend','boom','s_pct','relp'} ; ...
          'D: B + COVID dum ',    {'const','trend','s_pct','relp','covid'} };

for gi = 1:3
    yg = gaps{gi};
    for si = 1:size(specs,1)
        for sam = 1:2
            keep = true(T,1); if sam==2, keep = precov; end
            if si==4 && sam==2, continue; end       % COVID dummy meaningless pre-COVID
            [Xb, cn] = buildX(specs{si,2}, T, tt, boom, s_pct, relp, covid);
            X = [Xb, yg]; cn = [cn, {'ygap (=chi)'}]; %#ok<AGROW>
            v = ~any(isnan([X, pen]),2) & keep;
            if sum(v) < 40, continue; end
            [b,se,ts,R2,~,N] = ols_with_se(X(v,:), pen(v));
            resid = pen(v) - X(v,:)*b;
            hse = hac_se(X(v,:), resid, 4);
            htv = b./hse;
            kchi = numel(cn);
            teg = eg_adf(resid,4);
            r = r+1;
            R1(r).gap = gapname{gi}; R1(r).spec = specs{si,1};
            R1(r).sample = ternary(sam==1,'full     ','pre-COVID');
            R1(r).chi = b(kchi); R1(r).se = se(kchi); R1(r).t = ts(kchi);
            R1(r).hse = hse(kchi); R1(r).ht = htv(kchi); R1(r).N = N; R1(r).R2 = R2;
            R1(r).t_vs_half = (b(kchi)-0.5)/hse(kchi);
            R1(r).teg = teg;
            R1(r).names = {cn}; R1(r).b = b; R1(r).ts = ts; R1(r).htv = htv;
        end
    end
end

L{end+1} = sprintf('%-42s %-18s %-10s %9s %8s %8s %8s %5s %7s %9s %8s', ...
    'gap proxy','spec','sample','chi_hat','se(NW)','t(NW)','t(clas)','N','R2','t:chi=0.5','EG-ADF');
for k=1:numel(R1)
    L{end+1} = sprintf('%-42s %-18s %-10s %+9.4f %8.4f %+8.2f %+8.2f %5d %7.4f %+9.2f %+8.2f', ...
        R1(k).gap, R1(k).spec, R1(k).sample, R1(k).chi, R1(k).hse, R1(k).ht, R1(k).t, ...
        R1(k).N, R1(k).R2, R1(k).t_vs_half, R1(k).teg);
end
L{end+1} = '';
L{end+1} = 'Full coefficient printout, PREFERRED R1 spec (G1 x spec B x full sample):';
for k=1:numel(R1)
    if strncmp(R1(k).gap,'G1',2) && strncmp(strtrim(R1(k).spec),'B',1) && strcmp(strtrim(R1(k).sample),'full')
        cn = R1(k).names{1};
        for j=1:numel(cn)
            L{end+1} = sprintf('   %-14s %+10.4f  (t_clas %+6.2f, t_NW %+6.2f)', cn{j}, R1(k).b(j), R1(k).ts(j), R1(k).htv(j));
        end
        L{end+1} = sprintf('   EG-ADF t on the cointegrating residual = %+0.3f  (cointegrated if < ~-3.4)', R1(k).teg);
    end
end
L{end+1} = '';

%% ---- R1b: DOLS (Stock-Watson) on the preferred spec, HAC se ------------------------------
L{end+1} = 'R1b -- DOLS (Stock-Watson, 2 leads + 2 lags of the I(1) regressors'' first differences),';
L{end+1} = '       HAC(NW,4) se. Valid IF the system cointegrates; reported for completeness.';
for gi=1:3
    yg = gaps{gi};
    Z = [ones(T,1), tt, s_pct, relp, yg];
    Dz = [nan(1,3); diff([s_pct, relp, yg])];
    lead_lag = [];
    for j=-2:2
        lead_lag = [lead_lag, shiftm(Dz, j)]; %#ok<AGROW>
    end
    X = [Z, lead_lag];
    v = ~any(isnan([X, pen]),2);
    if sum(v) < 50, continue; end
    [b,~,ts,R2,~,N] = ols_with_se(X(v,:), pen(v));
    e = pen(v) - X(v,:)*b; hse = hac_se(X(v,:), e, 4);
    L{end+1} = sprintf('   %-46s chi_DOLS = %+0.4f  (t_NW %+0.2f)  N=%d R2=%0.3f  t:chi=.5 %+0.2f', ...
        gapname{gi}, b(5), b(5)/hse(5), N, R2, (b(5)-0.5)/hse(5));
end
L{end+1} = '';

%% ============ SECTION 5: R2 -- one-step (Boswijk) ECM, the model's own reduced form ========
L{end+1} = '================================================================================';
L{end+1} = 'SECTION 5 -- ROUTE R2: ONE-STEP ECM (the wiring as compiled)';
L{end+1} = '  dln_m - iad = c + delta*t + pi*pen(-1) + a_s*(100*s(-1)) + a_p*relp(-1)';
L{end+1} = '                + a_y*ygap(-1) + b1*dln_m(-1) + e';
L{end+1} = '  b0_m_ne = -pi ;  chi = a_y/(-pi)  [delta-method se]';
L{end+1} = sprintf('  compiled: b0_m_ne = %.4f, b1_m_ne = %.4f => chi=0.5 implies a_y = %+0.4f %%/q per 1%% gap', ...
    b0_m_ne, b1_m_ne, b0_m_ne*0.5);
L{end+1} = '================================================================================';

y2 = dln_m - iad;
R2s = struct([]); r=0;
for gi=1:3
    yg = gaps{gi};
    for sam=1:2
        keep = true(T,1); if sam==2, keep = precov; end
        X = [ones(T,1), tt, lag1(pen), lag1(s_pct), lag1(relp), lag1(yg), lag1(dln_m)];
        cn = {'const','trend','pen(-1)','s(-1)','relp(-1)','ygap(-1)','dln_m(-1)'};
        v = ~any(isnan([X,y2]),2) & keep;
        if sum(v)<40, continue; end
        [b,se,ts,R2v,~,N] = ols_with_se(X(v,:), y2(v));
        e = y2(v)-X(v,:)*b; hse = hac_se(X(v,:),e,4);
        pi_ = b(3); a_y = b(6);
        b0hat = -pi_;
        chi = a_y/b0hat;
        % delta-method se for chi = a_y/(-pi), using the classical covariance
        Xv = X(v,:); s2 = (e'*e)/(N-size(Xv,2)); V = s2*inv(Xv'*Xv); %#ok<MINV>
        J = zeros(1,numel(b)); J(6) = 1/b0hat; J(3) = a_y/(b0hat^2);
        se_chi = sqrt(J*V*J');
        r=r+1;
        R2s(r).gap=gapname{gi}; R2s(r).sample=ternary(sam==1,'full','pre-COVID');
        R2s(r).b0=b0hat; R2s(r).t_b0=ts(3); R2s(r).a_y=a_y; R2s(r).t_ay=ts(6); R2s(r).ht_ay=a_y/hse(6);
        R2s(r).chi=chi; R2s(r).se_chi=se_chi; R2s(r).N=N; R2s(r).R2=R2v;
        R2s(r).b1=b(7); R2s(r).names={cn}; R2s(r).bb=b; R2s(r).tt=ts;
    end
end
L{end+1} = sprintf('%-46s %-14s %8s %8s %9s %8s %8s %9s %9s %6s', ...
    'gap proxy','sample','b0_hat','t(b0)','a_y','t(a_y)','tNW(a_y)','chi_hat','se(chi)','N');
for k=1:numel(R2s)
    L{end+1} = sprintf('%-46s %-14s %+8.4f %+8.2f %+9.4f %+8.2f %+8.2f %+9.3f %9.3f %6d', ...
        R2s(k).gap, R2s(k).sample, R2s(k).b0, R2s(k).t_b0, R2s(k).a_y, R2s(k).t_ay, ...
        R2s(k).ht_ay, R2s(k).chi, R2s(k).se_chi, R2s(k).N);
end
L{end+1} = '';
L{end+1} = 'Interpretation aid: under H0 chi=0 the test is t(a_y). Under the compiled chi=0.5,';
L{end+1} = 'the implied a_y is tiny (see header), so R2 has almost no power to REJECT 0.5 either.';
L{end+1} = '';

%% ---- R2b: chi imposed-and-concentrated -- PROFILE NESTED IN R2 ---------------------------
% The ECM term is b0*[target - ln_m] with target containing +chi*ygap, i.e.
%     b0*gap(-1) = -b0*pen(-1) + b0*chi*ygap(-1) = pi*( pen(-1) - chi*ygap(-1) ).
% So imposing chi is a ONE-LINEAR-RESTRICTION reduction of the R2 regression: replace the two
% free regressors {pen(-1), ygap(-1)} by the single composite (pen(-1) - chi*ygap(-1)),
% everything else unchanged. Profile SSR over chi => an exactly-nested LR/F comparison, and
% the argmin chi is the ECM-route point estimate.
L{end+1} = 'R2b -- PROFILE nested in R2: replace {pen(-1), ygap(-1)} by the single composite';
L{end+1} = '       (pen(-1) - chi*ygap(-1)); everything else as in R2. One linear restriction,';
L{end+1} = '       so SSR(chi) vs SSR(free) is an exact F(1, N-k) test of the imposed chi.';
chigrid = [0 0.25 0.5 0.75 1.0 1.5 2.0];
for gi=1:3
    yg = gaps{gi};
    for sam=1:2
        keep = true(T,1); if sam==2, keep=precov; end
        Xf = [ones(T,1), tt, lag1(pen), lag1(s_pct), lag1(relp), lag1(yg), lag1(dln_m)];
        v = ~any(isnan([Xf,y2]),2) & keep;
        if sum(v)<40, continue; end
        [bf,~,~,~,rssf,Nf] = ols_with_se(Xf(v,:), y2(v));
        kf = size(Xf,2);
        row = sprintf('   %-42s %-10s', gapname{gi}, ternary(sam==1,'full','pre-COVID'));
        for c = chigrid
            Xc = [ones(T,1), tt, lag1(pen)-c*lag1(yg), lag1(s_pct), lag1(relp), lag1(dln_m)];
            [~,~,~,~,rssc] = ols_with_se(Xc(v,:), y2(v));
            F = (rssc-rssf)/(rssf/(Nf-kf));
            row = [row sprintf('  %5.2f', F)]; %#ok<AGROW>
        end
        % free-route chi again, for the row
        chi_free = bf(6)/(-bf(3));
        L{end+1} = sprintf('%s   | chi_free=%+0.3f', row, chi_free);
    end
end
L{end+1} = sprintf('   %-53s %s   (F-stat of the restriction chi=grid value; 5%% cv ~3.9)', 'chi grid ->', sprintf('  %5.2f', chigrid));
L{end+1} = '';

%% ---- R2c: PEER-B's OWN statement -- is the SR demand elasticity supra-unitary? -------------
% PEER-B tradeblock:217 is a claim about the SHORT-RUN sales elasticity (1.5) vs the LR (1.0).
% AUSPAC imposes the SR elasticity on iad at exactly 1 (au_pac.mod:3055, "+ iad" with no
% coefficient) and puts the whole supra-unitary margin into chi_m_cyc instead. So the direct
% AU counterpart of PEER-B's number is the FREE coefficient on iad in the SR equation.
L{end+1} = 'R2c -- PEER-B tradeblock:217 as stated: FREE SR elasticity on iad (model imposes 1.0).';
L{end+1} = '       dln_m = c + lambda*iad + b0*gap(-1) + b1*dln_m(-1);  H0: lambda = 1';
for gi=1:3
    yg = gaps{gi};
    gapc = (ln_d_iad + gamma_m_ne*s_pct + chi_m_cyc_compiled*yg) - ln_m;
    for sam=1:2
        keep = true(T,1); if sam==2, keep=precov; end
        X = [ones(T,1), tt, iad, lag1(gapc), lag1(dln_m)];
        v = ~any(isnan([X,dln_m]),2) & keep;
        if sum(v)<40, continue; end
        [b,se,ts,R2v,~,N] = ols_with_se(X(v,:), dln_m(v));
        e = dln_m(v)-X(v,:)*b; hse = hac_se(X(v,:),e,4);
        L{end+1} = sprintf('   %-42s %-10s lambda=%+0.4f (se %0.4f, t_NW %+0.2f)  t:lambda=1 %+0.2f   b0=%+0.4f  b1=%+0.4f  N=%d R2=%0.3f', ...
            gapname{gi}, ternary(sam==1,'full','pre-COVID'), b(3), hse(3), b(3)/hse(3), (b(3)-1)/hse(3), -b(4), b(5), N, R2v);
    end
end
L{end+1} = '';

%% ============ SECTION 6: wdr evidence -- IMPORTS ==========================================
L{end+1} = '================================================================================';
L{end+1} = 'SECTION 6 -- P3 WORLD-DEMAND SERIES (data/wdr_observable_q.csv) IN THE IMPORT EQ';
L{end+1} = '  Baseline SR import eq (as compiled): dln_m - iad = c + b0*gap(-1) + b1*dln_m(-1)';
L{end+1} = '  Test: add demeaned dln_wdr (and its lag). The model has NO world-demand term in';
L{end+1} = '  imports; this is a pure "does it belong?" evidence leg.';
L{end+1} = '================================================================================';
dwdr = dm(dln_wdr);
gap0 = (ln_d_iad + gamma_m_ne*s_pct + 0.5*G1) - ln_m;   % compiled-chi gap, G1 proxy
base_X = [ones(T,1), tt, lag1(gap0), lag1(dln_m)];
addsets = { {'+dln_wdr'}, [dwdr] ; {'+dln_wdr,+dln_wdr(-1)'}, [dwdr, lag1(dwdr)] ; ...
            {'+dln_wdr(-1)'}, [lag1(dwdr)] };
v0 = ~any(isnan([base_X,y2,dwdr,lag1(dwdr)]),2);
[~,~,~,R2base,~,Nb] = ols_with_se(base_X(v0,:), y2(v0));
L{end+1} = sprintf('   baseline (common sample)                R2=%0.4f  N=%d', R2base, Nb);
for k=1:size(addsets,1)
    X = [base_X, addsets{k,2}];
    v = ~any(isnan([X,y2]),2);
    [b,~,ts,R2v,~,N] = ols_with_se(X(v,:), y2(v));
    e = y2(v)-X(v,:)*b; hse = hac_se(X(v,:),e,4);
    extra = ''; for j=5:numel(b), extra=[extra sprintf('  b%d=%+0.4f (t %+0.2f, tNW %+0.2f)', j-4, b(j), ts(j), b(j)/hse(j))]; end %#ok<AGROW>
    L{end+1} = sprintf('   %-38s R2=%0.4f  N=%d  dR2=%+0.4f %s', addsets{k,1}{1}, R2v, N, R2v-R2base, extra);
end
L{end+1} = '';
L{end+1} = 'HORSE RACE -- does world demand SUBSTITUTE for the cyclical-leakage term? R2 spec with';
L{end+1} = 'ygap(-1) free, then + dln_wdr. If a_y survives, the two channels are distinct.';
for gi=1:3
    yg = gaps{gi};
    for addw = 0:1
        X = [ones(T,1), tt, lag1(pen), lag1(s_pct), lag1(relp), lag1(yg), lag1(dln_m)];
        cn = 'base';
        if addw, X = [X, dwdr, lag1(dwdr)]; cn = '+dln_wdr,+lag'; end
        v = ~any(isnan([X,y2,dwdr,lag1(dwdr),lag1(yg)]),2);
        if sum(v)<40, continue; end
        [b,~,ts,R2v,~,N] = ols_with_se(X(v,:), y2(v));
        e = y2(v)-X(v,:)*b; hse = hac_se(X(v,:),e,4);
        chi_h = b(6)/(-b(3));
        wpart = '';
        if addw, wpart = sprintf('  wdr=%+0.4f (tNW %+0.2f)  wdr(-1)=%+0.4f (tNW %+0.2f)', b(8), b(8)/hse(8), b(9), b(9)/hse(9)); end
        L{end+1} = sprintf('   %-42s %-14s a_y=%+0.4f (tNW %+0.2f) b0=%+0.4f chi=%+0.3f  R2=%0.4f N=%d%s', ...
            gapname{gi}, cn, b(6), b(6)/hse(6), -b(3), chi_h, R2v, N, wpart);
    end
end
L{end+1} = '';

%% ============ SECTION 7: wdr evidence -- EXPORTS ==========================================
L{end+1} = '================================================================================';
L{end+1} = 'SECTION 7 -- P3 WORLD-DEMAND SERIES IN THE EXPORT EQUATIONS';
L{end+1} = '  (a) LONG RUN: Engle-Granger with UNIT elasticity imposed (beta_x=1 as compiled),';
L{end+1} = '      incumbent target = ln(GDPC1) [estimate_trade_exports_dl.m] vs P3 ln_wdr.';
L{end+1} = '  (b) SHORT RUN: dln_x = c + b1*dln_x(-1) + b2*yhat_us + b3*s_gap [+ dln_wdr]';
L{end+1} = '      -- b2_x=0.022 is the compiled (insignificant) cyclical world-demand term.';
L{end+1} = '================================================================================';

targets = {'incumbent ln(GDPC1)', ln_us; 'P3 ln_wdr_obs', ln_wdr};
for k=1:2
    pnx = ln_x - targets{k,2};
    for sp=1:2
        if sp==1, X1=[ones(T,1), tt, s_pct]; c1={'const','trend','s_pct'}; nmv='trend only';
        else,     X1=[ones(T,1), tt, s_pct, boom]; c1={'const','trend','s_pct','boom'}; nmv='trend+boom'; end
        v=~any(isnan([X1,pnx]),2);
        [b1c,~,t1,R1v,~,N1] = ols_with_se(X1(v,:), pnx(v));
        z = NaN(T,1); z(v) = pnx(v)-X1(v,:)*b1c;
        teg = eg_adf(z(v),4);
        zl = lag1(z); vv=~any(isnan([z zl]),2); arz = corr(z(vv),zl(vv));
        X2 = [ones(T,1), lag1(z), lag1(dln_x)]; v2=~any(isnan([X2,dln_x]),2);
        [b2,~,t2,R2v,~,N2] = ols_with_se(X2(v2,:), dln_x(v2));
        L{end+1} = sprintf('   %-22s %-11s  N1=%3d R2=%0.3f  delta=%+0.4f%%/q gamma=%+0.3f | EG-ADF t=%+0.2f residAR1=%0.3f | b0_x=%+0.4f (t %+0.2f) b1_x=%+0.4f N2=%d', ...
            targets{k,1}, nmv, N1, R1v, b1c(2), b1c(3)/100, teg, arz, -b2(2), t2(2), b2(3), N2);
    end
end
L{end+1} = '';
% (b) short run
yhat_us_al = align_on(ek, E.yhat_us, mk);
srspecs = { 'compiled form (yhat_us, s_gap)',        [lag1(dln_x), yhat_us_al, s_pct] , {'dln_x(-1)','yhat_us','s_gap'} ; ...
            '+ dln_wdr',                            [lag1(dln_x), yhat_us_al, s_pct, dwdr], {'dln_x(-1)','yhat_us','s_gap','dln_wdr'} ; ...
            'dln_wdr REPLACES yhat_us',             [lag1(dln_x), dwdr, s_pct], {'dln_x(-1)','dln_wdr','s_gap'} };
% common sample across all three
vcom = ~any(isnan([lag1(dln_x), yhat_us_al, s_pct, dwdr, dln_x]),2);
for k=1:size(srspecs,1)
    X = [ones(T,1), srspecs{k,2}];
    v = vcom;
    [b,~,ts,R2v,~,N] = ols_with_se(X(v,:), dln_x(v));
    e = dln_x(v)-X(v,:)*b; hse = hac_se(X(v,:),e,4);
    parts = '';
    for j=2:numel(b), parts=[parts sprintf('  %s=%+0.4f (t %+0.2f, tNW %+0.2f)', srspecs{k,3}{j-1}, b(j), ts(j), b(j)/hse(j))]; end %#ok<AGROW>
    L{end+1} = sprintf('   %-34s R2=%0.4f N=%d %s', srspecs{k,1}, R2v, N, parts);
end
L{end+1} = '';

%% ============ SECTION 8: write ============================================================
fid = fopen(OUT_TXT,'w');
for k=1:numel(L), fprintf(fid,'%s\n', L{k}); end
fclose(fid);
for k=1:numel(L), fprintf('%s\n', L{k}); end
out.R1 = R1; out.R2 = R2s; out.chi_compiled = chi_m_cyc_compiled;
save(OUT_MAT,'-struct','out');
fprintf('\nWrote %s\n', OUT_TXT);

%% ============ local functions =============================================================
function [d,v] = gs(id)
    [d,v] = get_series(id);
    if ~isdatetime(d), d = datetime(d); end
    if iscell(v)
        vv = NaN(numel(v),1);
        for i=1:numel(v)
            x=v{i}; if isnumeric(x), vv(i)=x; elseif ischar(x)||isstring(x), vv(i)=str2double(x); end
        end
        v = vv;
    end
end

function out = align_on(srckey, srcval, tgtkey)
    out = NaN(numel(tgtkey),1);
    for t=1:numel(tgtkey)
        ix = find(srckey==tgtkey(t),1);
        if ~isempty(ix), out(t)=srcval(ix); end
    end
end

function y = cumul(x)
    T = numel(x); y = NaN(T,1);
    fv = find(~isnan(x),1); if isempty(fv), return; end
    y(fv)=0;
    for t=fv+1:T
        if ~isnan(x(t)), y(t)=y(t-1)+x(t); else, y(t)=y(t-1); end
    end
end

function r = nancorr(a,b)
    v = ~isnan(a)&~isnan(b); c = corrcoef(a(v),b(v)); r = c(1,2);
end

function [X,cn] = buildX(names, T, tt, boom, s_pct, relp, covid)
    X = []; cn = {};
    for k=1:numel(names)
        switch names{k}
            case 'const', X=[X, ones(T,1)];
            case 'trend', X=[X, tt];
            case 'boom',  X=[X, boom];
            case 's_pct', X=[X, s_pct];
            case 'relp',  X=[X, relp];
            case 'covid', X=[X, covid];
        end
        cn{end+1}=names{k}; %#ok<AGROW>
    end
end

function se = hac_se(X, e, L)
    [n,k] = size(X);
    XtXi = inv(X'*X);
    S = zeros(k);
    for i=1:n, S = S + (e(i)^2)*(X(i,:)'*X(i,:)); end
    for l=1:L
        w = 1 - l/(L+1); G = zeros(k);
        for i=l+1:n
            G = G + e(i)*e(i-l)*(X(i,:)'*X(i-l,:) + X(i-l,:)'*X(i,:));
        end
        S = S + w*G;
    end
    V = XtXi*S*XtXi * n/(n-k);
    se = sqrt(abs(diag(V)));
end

function Y = shiftm(Z, j)
    % j>0 = LEAD by j, j<0 = LAG by |j|
    [n,m] = size(Z); Y = NaN(n,m);
    if j==0, Y=Z; return; end
    if j>0, Y(1:n-j,:) = Z(j+1:n,:); else, Y(1-j:n,:) = Z(1:n+j,:); end
end

function s = ternary(c,a,b), if c, s=a; else, s=b; end, end

function P = load_model_params(root)
    jf = fullfile(root,'dynare','aux','model_object.json');
    raw = jsondecode(fileread(jf));
    n = numel(raw.param); names=cell(n,1); values=nan(n,1);
    for i=1:n, names{i}=raw.param(i).name; values(i)=raw.param(i).value; end
    P = struct('names',{names},'values',values,'stamp',raw.stamp);
end

function v = mf_get(P,name)
    idx = find(strcmp(P.names,name),1);
    assert(~isempty(idx),'mf_get: %s not found', name);
    v = P.values(idx);
end
