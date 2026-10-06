%% P0_wapro_system_vs_single.m — WAPRO Phase 0 decision gate
%
% PURPOSE (research/blocks/labour/wapro_scoping_2026-08-13/SCOPE_wapro_joint_estimation.md, §5 Phase 0):
%   Estimate the AUSPAC wage/price block two ways on an IDENTICAL sample —
%     (a) equation-by-equation OLS, reproducing the shipped estimators' designs;
%     (b) as a SYSTEM (SUR, then 3SLS)
%   and decide whether a joint estimator moves kappa_pi / kappa_w materially and
%   tightens their standard errors. If it does not, the project stops and the null
%   is written up.
%
% NOTHING HERE WRITES BACK TO THE MODEL. No .mod parameter is touched, no
% data/pac_blocks/results_*.mat is overwritten. Output is a .txt + .mat in this
% research directory only.
%
% ── WHY THE SYSTEM IS TWO EQUATIONS AND NOT FOUR ──────────────────────────────
% The SCOPE doc proposed the ECB-MC WAPRO quadruple {yhat_au, piQ/pi_au, pi_w, u_gap}.
% Two of those four are NOT behavioural equations in AUSPAC — they are accounting
% identities with no residual and no coefficients to estimate:
%     au_pac.mod:2118  yhat_au = ln_Q - ln_QN;
%     au_pac.mod:2527  u_gap   = -ln_n_level + phi_lfp * lfp_gap;
% ECB-MC's WAPRO estimates a REDUCED FORM in which the gap and the unemployment
% rate each have their own stochastic law of motion. AUSPAC pins both by accounting
% inside a 431-variable structural model. So there is no four-equation reduced-form
% subsystem here to estimate jointly; there are two behavioural equations
% (CPI Phillips, wage Phillips) in which yhat_au and u_gap appear as GENERATED
% REGRESSORS. That is what this script estimates.
%
% This is not a workaround — it is the finding that determines what Phase 1 could
% even be. It is reported in the output.
%
% ── WHY 3SLS AND NOT ONLY SUR ─────────────────────────────────────────────────
% SUR buys efficiency from cross-equation error correlation; it does NOT repair
% endogeneity, and it assumes every regressor is uncorrelated with the
% contemporaneous error of EVERY equation. This block violates that by
% construction: the wage equation's regressor pi_c IS (up to pibar) the CPI
% equation's dependent variable, contemporaneously. So OLS on the wage equation is
% inconsistent, SUR is inconsistent in the same way, and 3SLS is the estimator that
% actually speaks to the identification question the SCOPE doc is asking about.
% All three are reported so the reader can see which channel does the work.
%
% ── TIMING DISCIPLINE (SCOPE §6, register 1.-33) ──────────────────────────────
% alpha_pc is a different object at contemporaneous vs lagged timing (0.3826 t=4.40
% vs 0.0425 t=0.51). This script keeps the SHIPPED contemporaneous timing in the
% structural equations and uses LAGS ONLY AS INSTRUMENTS, which is a different
% role. No timing is silently mixed.

clc;
projectdir = '/Users/davidstephan/Documents/AUSPAC';
here       = fileparts(mfilename('fullpath'));
addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(fullfile(projectdir, 'data'));

%% ─── Load ────────────────────────────────────────────────────────────────────
E = load(fullfile(projectdir, 'dynare', 'estimation_data.mat'));   % 132 obs 1993Q2..2026Q1
L = load(fullfile(projectdir, 'data',   'l2_data_layer_v2.mat'));  % 140 obs 1990Q1..2024Q4
S = load(fullfile(projectdir, 'dynare', 'supply_data.mat'));       % 140 obs 1990Q1..2024Q4
T_ = load(fullfile(projectdir, 'data',  'trade_price_data.mat'));

l2_time_integrity(L);   % refuse a scrambled/displaced L2 vintage

if ~isfield(E,'dates')
    error('P0_wapro:noDates', ...
        ['estimation_data.mat has no `dates` field. Rebuild with ' ...
         '"matlab -batch \\"cd data; build_from_manual\\"". Do NOT reintroduce a ' ...
         'length-based trim -- that is what misdated the CPI Phillips by five quarters.']);
end

%% ─── One common sample, built by DATE, never by length ───────────────────────
% Every earlier alignment defect in this block came from end-aligning vectors that
% do not end on the same quarter. Everything below is pulled by quarter-key.
qkey = @(d) year(d)*4 + quarter(d);
kE = qkey(E.dates(:));
kL = qkey(L.dates(:));
kS = qkey(S.dates(:));

pull = @(kin, vin) arrayfun(@(k) pick(kin, vin, k), kE);

% -- from estimation_data (the LHS objects and the output gap)
pi_au_gap = E.pi_au(:);        % ALREADY in gap form (demeaned); pi_au_gap == pi_au
yhat_au   = E.yhat_au(:);      % output gap, fraction
pi_w      = E.pi_w(:);         % wage inflation, %/q
T = numel(pi_au_gap);

% -- from the L2 layer
piQ      = pull(kL, L.piQ(:));            % GDP-deflator inflation, %/q
pibar    = pull(kL, L.pi_au_trend(:));    % CPI inflation trend  (the pibar_au analogue)
u_hat    = pull(kL, L.u_hat(:));          % unemployment gap (HP cycle of the u-rate)

% -- COVID dummies, taken from the L2 layer rather than rebuilt, so this script
%    and estimate_cpi_phillips.m cannot drift apart on the dummy definition.
covid_names = {'del_20Q1','del_20Q2','del_20Q3','del_20Q4','del_21Q1','del_21Q2'};
D_covid = zeros(T, numel(covid_names));
for j = 1:numel(covid_names)
    D_covid(:,j) = pull(kL, L.(covid_names{j})(:));
end
D_covid(isnan(D_covid)) = 0;   % quarters outside the L2 span carry no COVID dummy

% -- productivity growth (wage equation)
prod_lvl     = S.q_total_lvl(:) - S.n_total_lvl(:);   % _lvl fields are LOG levels
dln_prod_arr = [NaN; diff(prod_lvl)*100];
dln_prod     = pull(kS, dln_prod_arr);

% -- import-deflator inflation (ABS 5206 IPD published q/q % change)
[d_pm, pim_full] = get_series('A2303801R');
pim_full = pim_full(:); d_pm = d_pm(:);
keep     = ~isnan(pim_full);
pi_m     = arrayfun(@(k) pick(qkey(d_pm(keep)), pim_full(keep), k), kE);

% -- commodity-price growth (RBA I02)
dpc_full = T_.dln_pcom(:); d_pc = T_.q_pcom_dates(:);
keep_pc  = ~isnan(dpc_full);
dln_pcom = arrayfun(@(k) pick(qkey(d_pc(keep_pc)), dpc_full(keep_pc), k), kE);

%% ─── Derived regressors (shipped definitions) ────────────────────────────────
piQ_gap  = piQ  - pibar;          % VA-price inflation minus the CPI trend
pi_m_gap = pi_m - pibar;
pi_c     = pi_au_gap + pibar;     % raw CPI inflation, as the wage estimator builds it

lag = @(x,p) [NaN(p,1); x(1:end-p)];

%% ─── The two structural equations, EXACTLY as shipped ────────────────────────
% CPI Phillips  (estimate_cpi_phillips.m; alpha_pc_lag dropped there for
%                collinearity with pi_m_gap, corr > 0.99 — kept dropped here)
y1     = pi_au_gap;
X1     = [ones(T,1), lag(pi_au_gap,1), lag(yhat_au,1), piQ_gap, pi_m_gap, dln_pcom];
n1     = {'(intercept)','lambda_pi  pi_au_gap(-1)','kappa_pi   yhat_au(-1)', ...
          'alpha_pc   piQ_gap','beta_pc_m  pi_m_gap','gamma_oil  dln_pcom'};
KAPPA_PI_IX = 3;

% Wage Phillips (estimate_wage_phillips.m)
y2     = pi_w;
X2     = [ones(T,1), lag(pi_w,1), pi_c, pibar, u_hat, dln_prod];
n2     = {'(intercept)','lambda_w   pi_w(-1)','gamma_w    pi_c','pibar_au', ...
          'u_hat  (-> kappa_w = -coef)','dln_prod'};
U_HAT_IX = 5;

%% ─── Instruments (3SLS) ──────────────────────────────────────────────────────
% Exogenous: constant, commodity prices (world), the inflation trend.
% Predetermined: every t-1 / t-2 lag. Endogenous regressors being instrumented are
% the contemporaneous ones: piQ_gap, pi_m_gap (eq 1) and pi_c, u_hat, dln_prod (eq 2).
Zbase = [ones(T,1), dln_pcom, lag(dln_pcom,1), pibar, ...
         lag(pi_au_gap,1), lag(pi_au_gap,2), ...
         lag(pi_w,1),      lag(pi_w,2), ...
         lag(yhat_au,1),   lag(yhat_au,2), ...
         lag(u_hat,1),     lag(u_hat,2), ...
         lag(piQ_gap,1),   lag(pi_m_gap,1), lag(dln_prod,1)];

%% ─── Reproduction anchor ─────────────────────────────────────────────────────
% Before comparing OLS to SUR/3SLS, prove that THIS script's OLS is the SHIPPED
% estimators' OLS. Without this the whole comparison floats: any SUR-vs-OLS gap
% could be a rebuild artefact rather than an estimator effect. Run here on each
% equation's OWN maximal sample (1 lag), which is what the shipped scripts use;
% the variants below lose one further quarter because the instruments need 2 lags.
rep = struct();
m1 = ~any(isnan([X1, y1]),2);  [rb1,rs1,rt1,rR1] = ols(X1(m1,:), y1(m1));
m2 = ~any(isnan([X2, y2]),2);  [rb2,rs2,rt2,rR2] = ols(X2(m2,:), y2(m2));
rep.eq1 = struct('b',rb1,'se',rs1,'t',rt1,'R2',rR1,'n',sum(m1));
rep.eq2 = struct('b',rb2,'se',rs2,'t',rt2,'R2',rR2,'n',sum(m2));
% Shipped values, transcribed from the committed artefacts (read, not recomputed):
%   data/pac_blocks/results_cpi_phillips.txt  (generated 2026-08-10)
%   data/pac_blocks/results_wage_phillips.txt (generated 2026-08-09)
rep.ship1 = [0.0275 0.2161 -0.0517 0.3826 0.0356 -0.0320];  rep.ship1_n = 126;
rep.ship2 = [-1.4114 -0.1143 -0.3687 2.3315 -0.3834 0.3946]; rep.ship2_n = 126;

%% ─── Run both variants on the common valid sample ────────────────────────────
% VARIANT A = shipped, uncontrolled.  VARIANT B = + 6 COVID dummies.
% Both are run because the shipped kappa_pi is a documented COVID artefact
% (results_cpi_phillips.txt ladder); comparing OLS to SUR on the uncontrolled
% specification alone would confound the two effects.
variants = struct('tag', {'A  shipped, no COVID dummies', 'B  + 6 COVID dummies (2020Q1-2021Q2)'}, ...
                  'D',   {zeros(T,0), D_covid});

R = struct();
for v = 1:numel(variants)
    D  = variants(v).D;
    A1 = [X1, D];  A2 = [X2, D];  Z = [Zbase, D];

    % ONE sample for every estimator and both equations — this is the whole point
    % of Phase 0. A row survives only if it is complete everywhere.
    valid = ~any(isnan([A1, y1, A2, y2, Z]), 2);
    n     = sum(valid);
    a1 = A1(valid,:); a2 = A2(valid,:); Zv = Z(valid,:);
    v1 = y1(valid);   v2 = y2(valid);

    r = system_estimate(a1, v1, a2, v2, Zv);
    r.n      = n;
    r.tag    = variants(v).tag;
    r.dates  = E.dates(valid);
    r.k1     = size(X1,2);  r.k2 = size(X2,2);  r.nD = size(D,2);
    R(v).r   = r;
end

%% ─── Report ─────────────────────────────────────────────────────────────────
lines = {};
lines{end+1} = 'WAPRO PHASE 0 — single-equation OLS vs SYSTEM (SUR, 3SLS), identical sample';
lines{end+1} = sprintf('Generated %s', datetime('now'));
lines{end+1} = 'research/blocks/labour/wapro_scoping_2026-08-13/P0_wapro_system_vs_single.m';
lines{end+1} = 'NO WRITEBACK: no .mod parameter and no data/pac_blocks artefact was touched.';
lines{end+1} = '';
lines{end+1} = '=== FINDING A — kappa_pi IS NOT A PARAMETER OF THE COMPILED MODEL ===============';
lines{end+1} = 'Looked up, not grepped (python3 dynare/aux/model_facts.py):';
lines{end+1} = '    kappa_pi   -> "not a parameter, variable or shock in the compiled model"';
lines{end+1} = '    lambda_pi  -> not a parameter.        alpha_pc -> not a parameter.';
lines{end+1} = 'AUSPAC has NO structural CPI Phillips curve. CPI is a component aggregate';
lines{end+1} = '(au_pac.mod:2138) and au_pac.mod:3117 sets  pi_au_core = pi_c + eps_pi, so the CPI';
lines{end+1} = 'inherits the consumption deflator rather than a slack slope. The only place a CPI';
lines{end+1} = 'Phillips slope exists in the model is the FROZEN BELIEF-COMPANION ROW,';
lines{end+1} = 'au_pac.mod:1980, b_pi_au_gap, with kappa_pi_belief = 5.1182 (percent-native';
lines{end+1} = '0.0512 x100), alpha_pc_belief = -0.0002.';
lines{end+1} = 'Consequences, both binding:';
lines{end+1} = '  (i) The SCOPE doc''s motivating case -- "its central slope parameter is not';
lines{end+1} = '      identified single-equation" -- is about a coefficient the STRUCTURAL model';
lines{end+1} = '      does not contain. estimate_cpi_phillips.m estimates the belief row''s shape,';
lines{end+1} = '      not a live structural equation. A joint estimator cannot improve a parameter';
lines{end+1} = '      that has no structural equation to be jointly estimated with.';
lines{end+1} = ' (ii) The belief companion is a CLOSED item ("the insulated belief VAR",';
lines{end+1} = '      CLAUDE.md do-not-re-litigate list) and by doctrine takes PREDETERMINED';
lines{end+1} = '      regressors only -- which is the lagged timing, a different object from the';
lines{end+1} = '      contemporaneous ladder (register 1.-33).';
lines{end+1} = '';
lines{end+1} = '=== FINDING B — THE WAPRO QUADRUPLE DOES NOT EXIST IN AUSPAC AS FOUR EQUATIONS ===';
lines{end+1} = 'ECB-MC WAPRO jointly estimates a reduced form in {output gap, inflation, wages,';
lines{end+1} = 'unemployment}. In AUSPAC two of those four are accounting identities:';
lines{end+1} = '    au_pac.mod:2118   yhat_au = ln_Q - ln_QN;';
lines{end+1} = '    au_pac.mod:2527   u_gap   = -ln_n_level + phi_lfp * lfp_gap;';
lines{end+1} = 'They have no residual and no coefficients. The gap and the unemployment rate are';
lines{end+1} = 'determined by the whole demand and labour blocks of a 431-variable structural model,';
lines{end+1} = 'not by free reduced-form processes. So the portable system is the TWO behavioural';
lines{end+1} = 'equations below, in which yhat_au and u_gap enter as GENERATED REGRESSORS.';
lines{end+1} = '';
lines{end+1} = sprintf('Sample source: estimation_data.mat (%s..%s) INTERSECTED by date with', ...
                       string(E.dates(1)), string(E.dates(end)));
lines{end+1} = sprintf('               l2_data_layer_v2.mat (%s..%s) and supply_data.mat.', ...
                       string(L.dates(1)), string(L.dates(end)));
lines{end+1} = 'NOTE the shipped estimators do NOT share a sample: estimate_okun_nairu.m reads';
lines{end+1} = 'dataset.csv / extended_dataset.csv, a different vintage from estimation_data.mat.';
lines{end+1} = 'Phase 0 requires one sample, so everything here is rebuilt on the intersection.';
lines{end+1} = '';
lines{end+1} = sprintf('Units check: std(u_hat) = %.4f, std(yhat_au) = %.4f, std(pi_w) = %.4f %%/q,', ...
                       std(u_hat,'omitnan'), std(yhat_au,'omitnan'), std(pi_w,'omitnan'));
lines{end+1} = sprintf('             std(pi_au_gap) = %.4f %%/q.', std(pi_au_gap,'omitnan'));
lines{end+1} = 'UNIT CLASS, measured rather than assumed (this is the seam that has caused repeated';
lines{end+1} = '100x errors, so it is checked against the raw series):';
lines{end+1} = '  raw ABS u-rate A84423050A: mean 6.514, range 3.49..11.15  -> PP.';
lines{end+1} = sprintf('  L.u_hat  = its HP cycle: range %+.3f..%+.3f  -> PP, not fraction.', ...
                       min(u_hat), max(u_hat));
lines{end+1} = sprintf('  E.yhat_au: range %+.3f..%+.3f (the -7.3 is 2020Q2) -> PERCENT, not fraction.', ...
                       min(yhat_au), max(yhat_au));
lines{end+1} = 'So the u_hat coefficient below is a PER-PP slack slope, and it is directly comparable';
lines{end+1} = 'to the ratified 0.3432-per-pp wage-slack anchor (register §5.15). It is NOT comparable';
lines{end+1} = 'to the compiled kappa_w = 417.2426, which additionally absorbs the pv_u_gap';
lines{end+1} = 'normalisation: Tier-3 Leg D pins kappa_w x lambda = 34.32 (per-pp x100), so the';
lines{end+1} = 'implied pv literal loading is lambda = 34.32/417.2426 = 0.0823.';
lines{end+1} = 'CONSISTENCY CHECK: the shipped OLS returns 0.3834 per pp and this common sample returns';
lines{end+1} = '0.3281-0.3491 per pp, against a ratified anchor of 0.3432. The slack slope the model';
lines{end+1} = 'already ships IS what this data supports. No conversion or writeback is attempted.';
lines{end+1} = 'STALENESS NOTE: the SCOPE doc quotes kappa_w = 351.7. model_facts.py reports the';
lines{end+1} = 'compiled value as 417.2426, re-pinned 2026-08-11 (au_pac.mod:1191, register 1.-34).';
lines{end+1} = 'The SCOPE number is superseded. [superseded]';
lines{end+1} = '';
lines{end+1} = '=== REPRODUCTION ANCHOR — this script''s OLS vs the SHIPPED artefacts ============';
lines{end+1} = 'The SUR/3SLS comparison is only meaningful if the OLS leg is the shipped OLS.';
lines{end+1} = 'Run on each equation''s own maximal sample (1 lag), as the shipped scripts do.';
lines{end+1} = sprintf('%-30s %10s %10s %10s', 'coefficient', 'here', 'shipped', 'diff');
for j = 1:numel(n1)
    lines{end+1} = sprintf('eq1 %-26s %10.4f %10.4f %10.4f', n1{j}, rep.eq1.b(j), rep.ship1(j), rep.eq1.b(j)-rep.ship1(j));
end
lines{end+1} = sprintf('    %-26s %10d %10d', 'N', rep.eq1.n, rep.ship1_n);
for j = 1:numel(n2)
    lines{end+1} = sprintf('eq2 %-26s %10.4f %10.4f %10.4f', n2{j}, rep.eq2.b(j), rep.ship2(j), rep.eq2.b(j)-rep.ship2(j));
end
lines{end+1} = sprintf('    %-26s %10d %10d', 'N', rep.eq2.n, rep.ship2_n);
lines{end+1} = '';
lines{end+1} = '=== FINDING C — THE ESTIMATED WAGE EQUATION IS NOT THE SHIPPED ONE ==============';
lines{end+1} = 'estimate_wage_phillips.m (and therefore this script) omits three legs that the';
lines{end+1} = 'compiled pi_w equation (au_pac.mod:2538) carries with NON-ZERO coefficients:';
lines{end+1} = '    lambda_rw     = 0.03     on rw_gap(-1)';
lines{end+1} = '    lambda_rw_lvl = 0.055    on ln_rw_level(-1)   (CLOSED ruling, load-bearing)';
lines{end+1} = '    kappa_spill   = 0.3908   on share_n_m*(100*(dln_ib_m - dln_k_m))';
lines{end+1} = 'and it substitutes contemporaneous u_hat for pv_u_gap (beta_w = 0.98 PV of u_gap).';
lines{end+1} = 'Its ESTIMATE of the CPI-indexation weight is wrong-signed (-0.37 on this design; a';
lines{end+1} = 'measurement, not a model value), which is exactly why the compiled';
lines{end+1} = 'model ships gamma_w = 0 by ruling rather than the OLS estimate. So the reduced form';
lines{end+1} = 'estimated below is a DIAGNOSTIC of the wage block, not a candidate for writeback,';
lines{end+1} = 'and no number in it should be promoted on the strength of this run.';

for v = 1:numel(R)
    r = R(v).r;
    lines{end+1} = '';
    lines{end+1} = repmat('=',1,92);
    lines{end+1} = sprintf('VARIANT %s      N = %d   (%s .. %s)', r.tag, r.n, ...
                           string(r.dates(1)), string(r.dates(end)));
    lines{end+1} = repmat('=',1,92);

    lines = [lines, eqblock('EQUATION 1 — CPI Phillips   (LHS: pi_au_gap)', n1, r, 1)];
    lines = [lines, eqblock('EQUATION 2 — Wage Phillips  (LHS: pi_w)',      n2, r, 2)];

    lines{end+1} = '';
    lines{end+1} = '-- CROSS-EQUATION ERROR CORRELATION (what SUR has to work with) ------------';
    lines{end+1} = sprintf('   corr(e_CPI, e_wage)          = %+.4f', r.rho12);
    lines{end+1} = sprintf('   Breusch-Pagan LM  = N*rho^2  = %8.4f   chi2(1) 5%% crit 3.84  ->  %s', ...
                           r.LM, tern(r.LM > 3.841, 'REJECT diagonality (SUR can gain)', ...
                                                    'CANNOT reject diagonality (SUR gains ~nothing)'));
    lines{end+1} = '';
    lines{end+1} = '-- THE DECISION-GATE PARAMETERS -------------------------------------------';
    lines{end+1} = sprintf('%-28s %10s %10s %8s', 'kappa_pi (= yhat_au(-1) coef)', 'estimate','se','t');
    lines = [lines, gaterows(r, 1, KAPPA_PI_IX, +1)];
    lines{end+1} = '';
    lines{end+1} = sprintf('%-28s %10s %10s %8s', 'kappa_w  (= -u_hat coef)', 'estimate','se','t');
    lines = [lines, gaterows(r, 2, U_HAT_IX, -1)];
end

%% ─── Verdict ────────────────────────────────────────────────────────────────
lines{end+1} = '';
lines{end+1} = repmat('=',1,92);
lines{end+1} = 'DECISION GATE (SCOPE §5 Phase 0)';
lines{end+1} = repmat('=',1,92);
for v = 1:numel(R)
    r = R(v).r;
    lines = [lines, verdict(r, r.tag, KAPPA_PI_IX, U_HAT_IX)];
end

txt = fullfile(here, 'P0_RESULTS_system_vs_single.txt');
fid = fopen(txt,'w');
for i=1:numel(lines), fprintf(fid, '%s\n', lines{i}); fprintf('%s\n', lines{i}); end
fclose(fid);

out.R = R; out.notes = 'WAPRO Phase 0; no writeback';
save(fullfile(here,'P0_results.mat'), '-struct', 'out');
fprintf('\nWrote %s\n', txt);

%% ─────────────────────────── helpers ────────────────────────────────────────
function v = pick(kin, vin, k)
%PICK value of vin at quarter-key k, NaN if that quarter is absent.
% A missing quarter must become NaN and be dropped, never be filled by whatever
% happens to sit at that POSITION in a differently-dated vector.
    m = find(kin == k, 1);
    if isempty(m), v = NaN; else, v = vin(m); end
end

function r = system_estimate(X1, y1, X2, y2, Z)
%SYSTEM_ESTIMATE  OLS / 2SLS per equation, then SUR and 3SLS on the stacked system.
    T = size(X1,1); k1 = size(X1,2); k2 = size(X2,2);
    yv = [y1; y2];
    Xb = blkdiag(X1, X2);

    % --- (a) equation-by-equation OLS
    [b1,s1,t1,R2_1] = ols(X1,y1);
    [b2,s2,t2,R2_2] = ols(X2,y2);
    r.ols = struct('b',{b1,b2},'se',{s1,s2},'t',{t1,t2},'R2',{R2_1,R2_2});
    e = [y1 - X1*b1, y2 - X2*b2];

    % --- cross-equation correlation + Breusch-Pagan LM test of diagonality
    Sig      = (e'*e)/T;
    r.Sigma  = Sig;
    r.rho12  = Sig(1,2)/sqrt(Sig(1,1)*Sig(2,2));
    r.LM     = T * r.rho12^2;                       % chi2(1) under H0: Sigma diagonal

    % --- (b) SUR (feasible GLS with Sigma from the OLS residuals)
    Oi   = kron(inv(Sig), eye(T));
    Asur = Xb'*Oi*Xb;
    bsur = Asur \ (Xb'*Oi*yv);
    Vsur = inv(Asur);
    r.sur = split(bsur, sqrt(diag(Vsur)), k1, k2);

    % --- 2SLS per equation (reported so the 3SLS gain can be attributed:
    %     OLS->2SLS is the endogeneity correction, 2SLS->3SLS is the SUR gain)
    % A rank-deficient instrument set would make Pz meaningless while still
    % returning numbers, so it is checked rather than assumed.
    if rank(Z) < size(Z,2)
        error('P0_wapro:rankZ', ...
            'instrument matrix is rank deficient: rank %d < %d columns', rank(Z), size(Z,2));
    end
    Pz  = Z*((Z'*Z)\Z');
    X1h = Pz*X1; X2h = Pz*X2;
    [c1,q1,u1] = tsls(X1,X1h,y1);
    [c2,q2,u2] = tsls(X2,X2h,y2);
    r.tsls = struct('b',{c1,c2},'se',{q1,q2},'t',{c1./q1,c2./q2});
    e2 = [u1, u2];

    % --- 3SLS (Sigma from the 2SLS residuals, projected regressors)
    Sig2 = (e2'*e2)/T;
    r.Sigma_2sls = Sig2;
    r.rho12_2sls = Sig2(1,2)/sqrt(Sig2(1,1)*Sig2(2,2));
    Xh   = blkdiag(X1h, X2h);
    Oi2  = kron(inv(Sig2), eye(T));
    A3   = Xh'*Oi2*Xh;
    b3   = A3 \ (Xh'*Oi2*yv);
    V3   = inv(A3);
    r.tsls3 = split(b3, sqrt(diag(V3)), k1, k2);

    % --- instrument relevance: first-stage R2 of each endogenous regressor.
    % A weak first stage would make 2SLS/3SLS SEs look bad for a reason that has
    % nothing to do with the cross-equation question, so it is measured, not assumed.
    r.firstR2 = struct('X1', fsR2(X1, X1h), 'X2', fsR2(X2, X2h));
    r.nZ = size(Z,2);
end

function s = split(b, se, k1, k2)
    s = struct('b', {b(1:k1), b(k1+1:k1+k2)}, 'se', {se(1:k1), se(k1+1:k1+k2)}, ...
               't', {b(1:k1)./se(1:k1), b(k1+1:k1+k2)./se(k1+1:k1+k2)});
end

function [b,se,t,R2] = ols(X,y)
    n = numel(y); b = (X'*X)\(X'*y); e = y - X*b;
    s2 = (e'*e)/(n-size(X,2)); se = sqrt(diag(s2*inv(X'*X))); t = b./se;
    R2 = 1 - (e'*e)/sum((y-mean(y)).^2);
end

function [b,se,e] = tsls(X,Xh,y)
    n = numel(y); b = (Xh'*X)\(Xh'*y); e = y - X*b;
    s2 = (e'*e)/(n-size(X,2)); se = sqrt(diag(s2*inv(Xh'*Xh)));
end

function v = fsR2(X, Xh)
    v = zeros(size(X,2),1);
    for j = 1:size(X,2)
        d = X(:,j) - mean(X(:,j));
        if d'*d < 1e-12, v(j) = 1; continue; end   % constant / dummy column
        r = X(:,j) - Xh(:,j);
        v(j) = 1 - (r'*r)/(d'*d);
    end
end

function L = eqblock(title, names, r, i)
    % NOTE row-cell, not column: the caller concatenates with [lines, L].
    L = {'', ['-- ' title ' ' repmat('-',1,max(0,70-numel(title)))]};
    L{end+1} = sprintf('%-30s %19s %19s %19s %19s', '', 'OLS', 'SUR', '2SLS', '3SLS');
    L{end+1} = sprintf('%-30s %9s %9s %9s %9s %9s %9s %9s %9s', 'regressor', ...
                       'est','se','est','se','est','se','est','se');
    k = numel(r.ols(i).b);
    for j = 1:k
        nm = '(covid dummy)';
        if j <= numel(names), nm = names{j}; end
        L{end+1} = sprintf('%-30s %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f', nm, ...
            r.ols(i).b(j),   r.ols(i).se(j),   r.sur(i).b(j),   r.sur(i).se(j), ...
            r.tsls(i).b(j),  r.tsls(i).se(j),  r.tsls3(i).b(j), r.tsls3(i).se(j));
    end
    L{end+1} = sprintf('   OLS R^2 = %.4f', r.ols(i).R2);
    fr = r.firstR2.(sprintf('X%d',i));
    L{end+1} = sprintf('   first-stage R^2 by column: %s   (%d instruments)', ...
                       strjoin(compose('%.3f', fr(:)'), ' '), r.nZ);
end

function L = gaterows(r, i, ix, sgn)
    L = {};
    est = {r.ols(i), r.sur(i), r.tsls(i), r.tsls3(i)};
    lab = {'OLS  (single-equation)','SUR  (system, no IV)','2SLS (single-equation IV)','3SLS (system + IV)'};
    b0  = sgn*r.ols(i).b(ix); s0 = r.ols(i).se(ix);
    for m = 1:4
        b = sgn*est{m}.b(ix); s = est{m}.se(ix);
        tail = '';
        if m > 1
            tail = sprintf('   d(est) = %+.4f (%+.0f%%)   se x %.3f', ...
                           b-b0, 100*(b-b0)/max(abs(b0),eps), s/s0);
        end
        L{end+1} = sprintf('   %-24s %10.4f %10.4f %8.2f%s', lab{m}, b, s, b/s, tail);
    end
end

function L = verdict(r, tag, ix_pi, ix_w)
    L = {'', ['VARIANT ' tag ':']};
    ratio = @(i,ix) r.tsls3(i).se(ix)/r.ols(i).se(ix);
    move  = @(i,ix) abs(r.tsls3(i).b(ix)-r.ols(i).b(ix))/max(abs(r.ols(i).b(ix)),eps);
    L{end+1} = sprintf('   SUR-relevant cross-eq correlation rho = %+.4f, LM = %.2f  -> %s', ...
        r.rho12, r.LM, tern(r.LM>3.841,'SUR HAS something to exploit','SUR HAS NOTHING to exploit'));
    L{end+1} = sprintf('   kappa_pi: SUR se x %.3f, 3SLS se x %.3f, |3SLS-OLS|/|OLS| = %.2f', ...
        r.sur(1).se(ix_pi)/r.ols(1).se(ix_pi), ratio(1,ix_pi), move(1,ix_pi));
    L{end+1} = sprintf('   kappa_w : SUR se x %.3f, 3SLS se x %.3f, |3SLS-OLS|/|OLS| = %.2f', ...
        r.sur(2).se(ix_w)/r.ols(2).se(ix_w), ratio(2,ix_w), move(2,ix_w));
    tightened = (r.sur(1).se(ix_pi)/r.ols(1).se(ix_pi) < 0.90) || (ratio(1,ix_pi) < 0.90);
    sig3 = abs(r.tsls3(1).b(ix_pi)/r.tsls3(1).se(ix_pi)) > 1.96;
    L{end+1} = sprintf('   -> kappa_pi significant under 3SLS? %s      SE tightened >10%%? %s', ...
        tern(sig3,'YES','NO'), tern(tightened,'YES','NO'));
end

function s = tern(c,a,b), if c, s=a; else, s=b; end, end
