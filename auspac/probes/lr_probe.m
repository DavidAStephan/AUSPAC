% lr_probe -- PHASE N0 of the dd-form production programme (research/model_build/programmes/dd_form_production_2026-09-16/prompt.md §4, §8).
% THE EXACT TIER'S INSTRUMENT. Nothing in the battery before this read a long-run LEVEL response: BGP coherence walls growth
% RATES, W3 walls PE-jumper REVERSION. This probe reads, per arm and per regime (R0 backward VAR, MCE full, HY hybrid), the
% deviation of every named object from the no-shock baseline at T/2 and at the terminal T, and scores the charter's walls:
%
%   LR1  eps_pop_bar B (AU_POP_L + AU_NSUP_L + AU_LSUP_L +1 %, permanent): real quantities +1.00 %, gaps/rates/real wage 0
%   LR2  eps_part_bar (AU_NSUP_L + AU_LSUP_L), eps_hours_bar (AU_LSUP_L alone -- AU_LSUP_L = AU_NSUP_L + trend hours per head,
%        build_dbase.m:717, so trend hours ARE carried), eps_ustar A (AU_UBAR -1 pp), eps_eff_bar (AU_EFF_L +1 %)
%   LR3  every temporary arm of the class set: every real LEVEL and STOCK RATIO back to baseline
%   LR4  a PERMANENT inflation-target shift (+1 pp annualised): real levels, u, real wage, RER, real rate unchanged; pi and i +1 pp
%
% ⛔ N0 FIXES NOTHING. It measures; a FAIL here is the baseline every later row is scored against.
%
% ⭐⭐ R70, 2026-09-19 (register §1.-468, STANDING_CLAUSES v9, ROW W0.1): THE HORIZON IS T = 200 AND CONVERGENCE IS PART
% OF THE WALL. Every row above is read at T = 200 (half-horizon Q100) and passes only if it is inside tolerance there
% AND SETTLED -- |x(T) - x(T-40)| <= the same tolerance. A row inside the band but still travelling through it prints
% MOVING and counts as a FAIL. That is the ruling's second clause ("if it hasn't converged by then it never will") made
% operational; the convention is PROVISIONAL and a register entry reverses it.
%
% ⚖ THREE MEASUREMENT CONVENTIONS, each stated because each is a choice (register entry of the charter ruling):
%   (1) PRICE LEVELS under LR3 are REPORTED, not walled. Every inflation-targeting member of the class (ECB-MC, ECB-BASE,
%       FR-BDF, MARTIN) exhibits base drift in the price LEVEL after a temporary nominal shock; the charter's LR1 row already
%       treats price levels as a design output. Real levels and stock ratios are walled.
%   (2) LR4's permanent target shift is a PERMANENT residual on AU_PIBAR's own law, sized (1-lambda)(1-omega)*0.25 so the
%       law's fixed point moves by exactly 0.25 %/q = 1 pp annualised (lambda, omega READ from the compiled M_.params). AUSPAC
%       carries no separate target-level parameter an exogenous path can move; this is the exact equivalent of au_pi_ss + 0.25
%       inside that one equation.
%   (3) Temporary arm SIZES are the class table's own normalised impulses, PARSED from class_table_report.txt (never typed);
%       eps_tp / eps_pQ_nm use the pin-file parse class_table_probe.m uses. LR3's tolerance is relative to each object's own
%       peak, so size is not load-bearing for the verdict.
%
% UNITS: '%' = 100*log-difference; 'pp' = percentage points of a percent-class object (fraction-class gaps *100, visible
% below); 'pp_ann' = annualised pp (4 * a %/q difference). Stock proxies: cumulated flow balances (AU_B_ROW, AU_B_G are
% FRACTION-of-GDP flows, *100 visible) -- AUSPAC has no NFA or debt STOCK object (ledger row 8.1); the proxy is labelled.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ and probes/ on the path. MATLAB may segfault at teardown after
% PF runs (§1.-66) -- judge by the report token (last line: "LR NEUTRALITY PROBE: ...").

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'lr_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
report  = fullfile(root, 'probes', 'lr_neutrality_report.txt');
ctabf   = fullfile(root, 'probes', 'class_table_report.txt');
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');

global M_ options_
% ⭐⭐ R70 -- THE HORIZON (PRINCIPAL RULING, register §1.-468; STANDING_CLAUSES v9), ROW W0.1, 2026-09-19:
% "on the horizon, let's make it T=200; if it hasn't converged by then it never will." T = 200 is THE ONLY
% SCOREABLE HORIZON. The charter's §11.9 (T = 400) and v6's "at T = 400" are SUPERSEDED. Half-horizon = Q100.
T = 200;
TSCORE = 200;             % the scoreable horizon; the token below downgrades on T ~= TSCORE
% ⭐ LR_T (2026-09-18, re-scoped by R70): the solved horizon, overridable for DIAGNOSIS ONLY. A longer T is how
% you tell a SLOW MODE from a PERMANENT LEVEL (§1.-462) -- but under R70 a slow mode is a DEFECT owned by row
% N2.2, and NO ROW MAY PROPOSE A LONGER HORIZON AS ITS REMEDY. ⚖ The token downgrade now fires on T ~= 200, NOT
% on LR_T being set: the token must describe the HORIZON THAT WAS SOLVED, not which knob set it, so LR_T=200 is
% scoreable and LR_T=800 is not. No T = 200 verdict is re-litigated with a longer-horizon number (v9).
tk = getenv('LR_T'); if ~isempty(tk), T = str2double(tk); assert(isfinite(T) && T >= 50 && T == fix(T), 'lr_probe: LR_T must be an integer >= 50'); end
H = T/2;
% ⭐⭐ THE SETTLED CLAUSE (R70's second sentence; PROVISIONAL implementing convention, §1.-468, reversible by a
% register entry). "Converged by Q200 or failed": a wall row passes only if it is inside tolerance at T AND has
% not MOVED by more than that same tolerance over the last SETW quarters, |x(T) - x(T-SETW)| <= tol. A row inside
% the band but still TRAVELLING through it is a FAIL (verdict word MOVING), not a disclosure. HDEP (the half
% horizon outside tolerance) stays a printed disclosure. SETW is literal 40 quarters, not a fraction of T.
SETW = 40;
S = T - SETW; assert(S >= 1, 'lr_probe: T must exceed the settlement window SETW=%d', SETW);
ABSF = 0.01;              % LR3 absolute floor: 1e-4 in log/fraction units = 0.01 in % / pp units
% ⚖ R76 (PRINCIPAL RULING 2026-09-21, "ok, change the band"; register §1.-498): the LR3 floor for STOCK RATIOS is 0.05 % of GDP. ABSF is
% R67's FLOW floor; applied to a stock-to-GDP ratio it asks a stock that integrates every quarter's flow to return to within 0.01 % of GDP,
% and ECB-MC states no NFA stabiliser at all ([assumed-absent]). MEASURED before the change (Tier 2 'stageA'): 12 of the 17 rows R75 does
% not accept were AU_NFA_GDP at 0.02-0.15 % of GDP. 0.05 is R67's own number for levels. The settled clause uses the SAME tolerance, as ever.
ABSF_STOCK = 0.05; STOCK_RATIOS = {'AU_NFA_GDP','AU_W_G_GAP'};   % both print in % of GDP (see lr_obj)
t0 = tic;

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-form LR NEUTRALITY PROBE -- Phase N0 (research/dd_form_production_2026-09-16/prompt.md §4). MEASURES; FIXES NOTHING.\n');
[~, sha] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
frep('run stamp: %s | consumption_joint.mod %s | T=%d, half-horizon %d, settlement window %d (x(T) vs x(%d))\n', ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha(1:min(12,end))), T, H, SETW, S);
frep('R70 (register §1.-468): T=%d is the ONLY scoreable horizon; this run is %s\n', TSCORE, ...
     ternary(T == TSCORE, 'AT the scoreable horizon', 'DIAGNOSTIC -- NOT SCOREABLE (horizon)'));
frep('row format: LRROW | wall | arm | regime | object | unit | required | tol | dev@T/2 | dev@T-%d | dev@T | verdict\n', SETW);
frep('verdict: PASS = inside tol at T AND SETTLED (|dev@T - dev@T-%d| <= tol). MOVING = inside the band but still\n', SETW);
frep('travelling through it -- a FAIL (R70). FAIL = outside tol at T, with MOVING appended when it is also unsettled.\n');
frep('HDEP appended when dev@T/2 is outside tol of required (horizon dependence);\n');
frep('REPORT = a design output, not a wall; ABSENT = the object is not in that regime''s compiled model or the arm did not solve.\n\n');

% ============================================================================ ARM TABLE
ctab = fileread(ctabf);
CLS = shock_defs('class');
imp_of = @(cert, arm) parse_imp(ctab, cert, arm);
pintxt = fileread(pinfile);
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once');       assert(~isempty(tpq), 'lr_probe: pQ size');
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once'); assert(~isempty(ttp), 'lr_probe: tp size');

A = struct('id', {}, 'wall', {}, 'exo', {}, 'kind', {}, 'size', {}, 'decay', {}, 'note', {});
addA = @(A, id, wall, exo, kind, sz, dec, note) [A, struct('id', id, 'wall', wall, 'exo', {exo}, 'kind', kind, 'size', sz, 'decay', dec, 'note', note)];
A = addA(A, 'eps_pop_bar_B', 'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'}, 'level', 0.01, NaN, 'population +1 %: heads, trend heads, trend hours together');
A = addA(A, 'eps_part_bar',  'LR2', {'AU_NSUP_L','AU_LSUP_L'},            'level', 0.01, NaN, 'participation +1 %: AU_POP_L untouched');
A = addA(A, 'eps_hours_bar', 'LR2', {'AU_LSUP_L'},                         'level', 0.01, NaN, 'trend hours per head +1 %: AU_LSUP_L = AU_NSUP_L + trend hours (build_dbase.m:717)');
A = addA(A, 'eps_ustar_A',   'LR2', {'AU_UBAR'},                           'level', -1,   NaN, 'NAIRU -1 pp, permanent');
A = addA(A, 'eps_eff_bar',   'LR2', {'AU_EFF_L'},                          'level', 0.01, NaN, 'labour-augmenting efficiency +1 %');
% ⚖ ROW XC (R429c, register §1.-1161; PROVISIONAL): the GLOBAL twins -- the home arm AND world demand +1 %. With R72's export leg removed (R428) a
% home-only expansion moves the terms of trade (the FEER's relative-supply leg), so consumption and imports no longer scale 1:1 on the home arms;
% every-volume-+1 is walled HERE, where home and world grow together, with exports added.
A = addA(A, 'eps_pop_wdr',   'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L','AU_WDR_L'}, 'level', 0.01, NaN, 'GLOBAL: population +1 % AND world demand +1 % (ROW XC)');
A = addA(A, 'eps_eff_wdr',   'LR2', {'AU_EFF_L','AU_WDR_L'},               'level', 0.01, NaN, 'GLOBAL: efficiency +1 % AND world demand +1 % (ROW XC)');
tmp = {'eps_c','';'eps_i','';'eps_g','';'eps_s','';'eps_pibar_au','';'eps_ustar','B';'eps_tp','';'eps_pQ_nm',''};
for k = 1:size(tmp,1)
    ix = find(strcmp({CLS.cert}, tmp{k,1}) & strcmp({CLS.arm}, tmp{k,2}), 1);
    assert(~isempty(ix), 'lr_probe: %s%s not in shock_defs(''class'')', tmp{k,1}, tmp{k,2});
    sh = CLS(ix);
    switch sh.cert
      case 'eps_tp',    sz = str2double(ttp{1});
      case 'eps_pQ_nm', sz = str2double(tpq{1}) / 100;     % the class table's own /100 bridge (pp -> fraction)
      otherwise,        sz = imp_of(sh.cert, sh.arm);
    end
    A = addA(A, [sh.cert ternary(isempty(sh.arm), '', ['_' sh.arm])], 'LR3', sh.exo, sh.kind, sz, sh.decay, sh.label);
end
% ⚠ DIAGNOSTIC MODE (scratch only; the battery never sets it): LR_DIAG=1 adds decomposition arms that are NOT walls of the
% charter, and LR_REGIMES (e.g. 'R0') restricts the regimes solved. A report written in either mode carries no completion token
% the scoreboard accepts ("LR NEUTRALITY PROBE (DIAGNOSTIC)"), so it can never be scored as D0.
DIAG = strcmp(getenv('LR_DIAG'), '1');
REGSEL = strsplit(getenv('LR_REGIMES'), ','); if isempty(REGSEL{1}), REGSEL = {'R0','MCE','HY'}; end
% ⭐ LR_ARMS (2026-09-18, the principal's minimal check): run ONE arm in every regime, so a model change can be
% sanity-checked in minutes instead of a 64-minute battery. Like LR_DIAG/LR_REGIMES it DOWNGRADES THE TOKEN, so a
% partial run can never be scored as D0 -- the whole point is that a fast check must not be mistakable for the wall.
ARMSEL = strsplit(getenv('LR_ARMS'), ','); if isempty(ARMSEL{1}), ARMSEL = {}; end
% ⭐⚖ ROW N3.1 / N3.2 (2026-09-20, register §1.-491; PROVISIONAL, principal-visible): THE LR4 ARM SHOCKS THE EXOGENOUS TARGET.
% [superseded] {'res_AU_PIBAR'} at size (1-lambda)*(1-omega)*0.25: a PERMANENT RESIDUAL on the anchor's own law. That experiment holds the
% anchor away from its attractor for ever, and with omega = 0.30 it could only DELIVER +0.816 of the intended +1 pp (N0's disclosed limit,
% the question row N3.2 asked). The target is now a policy variable, AU_PITAR_DEV (%/q, zero on every baseline), so the arm is +0.25 on IT
% and delivers +1.00 pp annualised EXACTLY. The id is KEPT so the pinned LR4 rows stay comparable and heal visibly. A change of INSTRUMENT
% is not a kill (workflow §0.6); the first report under it is the new baseline for these rows.
A = addA(A, 'eps_pibar_perm', 'LR4', {'AU_PITAR_DEV'}, 'level', 0.25, NaN, 'inflation TARGET +1 pp annualised, PERMANENT (the exogenous target, ROW N3.1)');
% ⚖ ROW N4.1 (2026-09-22, register §1.-516; PROVISIONAL option (c) = disclose): a PERMANENT DEMAND-COMPOSITION shock. No wall of the charter
% covers it and none is added here -- every row is REPORT -- so the property (a permanent output gap, u-gap and rate gap in R0/HY with
% inflation at target) is MEASURED in every battery instead of by hand. ECB-MC has no exchange rate of its own and ECB-BASE's equilibrium
% real rate is a constant; both close this shock through a price level AUSPAC anchors (rows 11.14, N3.3). Walling it is the principal's call.
A = addA(A, 'eps_wdr_perm', 'LR5', {'AU_WDR_L'}, 'level', 0.01, NaN, 'world demand +1 % PERMANENT (ROW N4.1: REPORT rows only, no wall)');
% ROW LD1 (2026-09-26, SPEC_LD1.md candidate C1): a PERMANENT commodity-price-TREND shock, the N4.1 idiom applied to LD1's own class (§1.-635's
% inherited long-run non-neutrality on eps_tot_perm). No wall of the charter covers it either -- every row is REPORT, same as eps_wdr_perm above.
% res_AU_PCOM_BAR is a DRIFTLESS random walk (consumption_joint.mod:2250), so a single Q1 'res' innovation of log(1.10) is EXACTLY a permanent
% +10%% level shift of AU_PCOM_BAR -- the SAME size shock_defs.m:70-72 certifies with impulse=0.1 (that instrument's own rounding of log(1.10)).
A = addA(A, 'eps_tot_perm', 'LR5', {'res_AU_PCOM_BAR','res_AU_PCOM_STEP'}, 'res', log(1.10), NaN, 'commodity price +10 % PERMANENT, REALISED: trend and observed level (ROW LD1: REPORT rows only, no wall; review row 1.0)');
if DIAG
    A = addA(A, 'diag_pop_wdr', 'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L','AU_WDR_L'}, 'level', 0.01, NaN, ...
             'DIAGNOSTIC: population +1 % AND world demand +1 % (export target +au_x_wdr_eff %) -- isolates the export leg');
    A = addA(A, 'diag_pop_xo', 'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L','res_AU_X_NR_O'}, 'level', 0.01, NaN, ...   % ROW IG3 (register 1.-545): the non-resource target
             'DIAGNOSTIC: population +1 % AND the export TARGET +1 % (res_AU_X_O level) -- option (a) without touching the baseline');
end
nA = numel(A);

% ============================================================================ R0 (backward VAR)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
% ⭐ AUSPAC_G_TYPED (2026-09-18, ROW N1.6 / N1.0b): set the TYPED growth constants au_g_* AFTER compile.
% WHY: au_g_ih = 0.75 is PRODUCTION's BGP (g_y = g_prod + g_pop), but AUSPAC's own BGP is 0.556 %/q.
% AU_K_DW_G's fixed point is (growth of AU_IH) - au_g_ih/100, so the wrong constant parks it at -0.0019
% rather than 0 -- and that constant is added to the ACCUMULATING AU_Q_NM_DEM_L every quarter, which is a
% linear drift by construction. UNSET => untouched. Token downgraded. Applied at BOTH dynare call sites.
gt = getenv('AUSPAC_G_TYPED');
if ~isempty(gt)
    gtv = str2double(gt);
    % PERCOMP: production de-drifts each component by its OWN g_j (dln_c-g_c, dln_ib-g_ib, ...),
    % au_pac.mod:3110/3150. A single common rate is AUSPAC's simplification; these are each
    % component's MEASURED baseline growth (ROW N1.6). gtv<0 selects this per-component set.
    PERC = {'au_g_c',0.55677;'au_g_g',0.55653;'au_g_ib',0.55668;'au_g_ih',0.55886; ...
            'au_g_m',0.56080;'au_g_x',0.55769;'au_g_y',0.55635};
    for gi = 1:size(PERC,1)
        ix = find(strcmp(M_.param_names, PERC{gi,1}), 1);
        assert(~isempty(ix), 'lr_probe: %s is not a compiled parameter', PERC{gi,1});
        if gtv < 0, M_.params(ix) = PERC{gi,2}; else, M_.params(ix) = gtv; end
    end
end
lam = M_.params(strcmp(M_.param_names, 'au_lambda_pibar')); omg = M_.params(strcmp(M_.param_names, 'au_omega_pibar'));
assert(isscalar(lam) && isscalar(omg), 'lr_probe: au_lambda_pibar / au_omega_pibar not in the compiled model');
% ROW N3.1: the arm's size is set at its definition (0.25 on AU_PITAR_DEV); lam / omg above are still read, and asserted, as before.
% ⭐ LR_ARMS FILTER GOES HERE, NOT EARLIER. The line above indexes eps_pibar_perm BY NAME, so a list
% filtered before it assigns to 0 elements and the probe aborts -- measured on the first run, not reasoned.
if ~isempty(ARMSEL)
    keep = ismember({A.id}, ARMSEL);
    assert(any(keep), 'lr_probe: LR_ARMS matched no arm (%s); ids are: %s', strjoin(ARMSEL, ','), strjoin({A.id}, ','));
    A = A(keep); nA = numel(A);
    frep('⚠ LR_ARMS FILTER ACTIVE: %d of the full arm set. THIS REPORT IS NOT SCOREABLE AS D0.\n', nA);
end
frep('ARMS (%d):\n', nA);
for k = 1:nA
    frep('  LRARMDEF | %-15s | %s | kind=%-5s | size=%.8g | exo={%s} | %s\n', A(k).id, A(k).wall, A(k).kind, A(k).size, strjoin(A(k).exo, ','), A(k).note);
end
frep('  (LR4 size = (1-%.4g)*(1-%.4g)*0.25, read from the compiled model)\n\n', lam, omg);

VARS = {'AU_YER','AU_YSTAR_L','AU_N','AU_K','AU_KB_NM','AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IB','AU_IH','AU_M','AU_X','AU_G','AU_IG', ...
        'AU_Q_NMK_L','AU_QN_G_L','AU_U_GAP','AU_U','AU_LFP_GAP','AU_H_GAP','AU_Y_GAP','AU_YHAT_NM_DEM','AU_PQ','AU_PQ_NM', ...
        'AU_YHAT_NMK_DEM','AU_QM_GAP','AU_YHAT_DW_GAP','AU_IV_GAP','AU_YHAT_AG_GAP', ...   % ROW N1.6: the six sector gaps N1.1 would sum
        'AU_Q_NM_DEM_L','AU_QN_NM_L','AU_ELS_L','AU_KB_NM', ...   % ROW N1.6: the two SIDES of the demand gap, to read their growth rates
        'AU_IB', ...   % ROW N1.6: the demand COMPONENTS -- which g_j differs from AU_G_QNM?
        'AU_K_DW_USE','AU_X_RES_USE','AU_X_AG_USE','AU_IAD','AU_IAD_E', ...   % ROW N1.6: the LEVEL terms inside the accumulation
        'AU_PI_AU','AU_I_AU','AU_I10Y_GAP','AU_W','AU_RW_L','AU_S_GAP','AU_S_BAR','AU_B_ROW','AU_B_G','AU_GOV_DEBT_RES', ...
        'AU_NFA_BAR','AU_UBAR_EFF','AU_PIBAR', ...
        'AU_W_G_GAP','AU_NFA_GDP','AU_TB_GAP','AU_INC_OUT_GAP', ...
        'AU_P_QNM_L','AU_P_QDW_LEVEL','AU_P_QG_L','AU_P_QM_L','AU_PTREND_L','AU_P_STAR_L', ...   % ROW M3b (programme IS batch C, ruling R416, register §1.-1142; review M3): the sector price levels
        'AU_SD_GDP'};   % ROW IG0 (register 1.-529): the statistical discrepancy, % of GDP -- a REPORT row on every arm, never a wall until row IG2   % ⭐ ROW W0.1 / N2.1: the two STOCK RATIOS. AU_W_G_GAP is compiled today
                                  % (consumption_joint.mod:2613, the discounted accumulation of AU_B_G); AU_NFA does NOT
                                  % and AU_NFA_GDP is ROW N2.1's stock (the 'AU_NFA' placeholder until N2.1 built it).
                                  % Printed as REPORT so N2.1b/N2.3 can be MEASURED from the report, MATLAB-free.

[initB, innov0B, exonB, lastB] = auspac_baseline(T);
% ⭐ AUSPAC_G_QNM (2026-09-18, ROW N1.6): force the de-drifting rate AU_G_QNM on the FORWARD path, to
% measure d(gap drift)/d(AU_G_QNM). AU_G_QNM is a varexo whose history supply.m seam-asserts equals
% production's g_qnm = 0.75, but AUSPAC's OWN potential grows at 0.556 %/q -- so production's
% construction guarantee ("the VA-weighted dln_y_star stays EXACTLY g_y") does not carry over, and
% AU_Q_NM_DEM_L and au_w_qn_nm*AU_QN_NM_L grow 4.459e-5/q apart. UNSET => untouched. Token downgraded.
gq = getenv('AUSPAC_G_QNM');
if ~isempty(gq)
    iq = find(strcmp(exonB, 'AU_G_QNM'), 1);
    assert(~isempty(iq), 'lr_probe: AU_G_QNM is not in the backward model''s exogenous set');
    Xq = innov0B.data; Xq(:, iq) = str2double(gq);
    innov0B = dseries(Xq, lastB+1, exonB);
    frep('⚠ AUSPAC_G_QNM OVERRIDE: AU_G_QNM forced to %s %%/q on the forward path. NOT SCOREABLE.\n', gq);
end
rs = (lastB+1):(lastB+T);
sim0 = auspac_simul_bw(initB, T, innov0B, [2 9 0]);   % ROW SB (programme A3, R449): the production wrapper (R180), block-recursive fallback first; the default's result bit for bit where it converges
P0.R0 = paths_ds(sim0, VARS, rs);
PATH.R0 = cell(nA,1); WHY.R0 = cell(nA,1);
for k = 1:nA
    X1 = innov0B.data;
    for e = 1:numel(A(k).exo)
        ii = find(strcmp(exonB, A(k).exo{e}), 1);
        if isempty(ii), WHY.R0{k} = sprintf('exogenous %s not in the backward model', A(k).exo{e}); break, end
        X1(:, ii) = X1(:, ii) + A(k).size * shape_of(A(k), T);
    end
    if ~isempty(WHY.R0{k}), continue, end
    try
        s1 = auspac_simul_bw(initB, T, dseries(X1, lastB+1, exonB), [2 9 0]);   % ROW SB
        PATH.R0{k} = paths_ds(s1, VARS, rs);
        if ~all(isfinite(PATH.R0{k}.AU_YER)), WHY.R0{k} = 'non-finite GDP path'; PATH.R0{k} = []; end
    catch err
        WHY.R0{k} = ['simul_backward_model threw: ' err.message];
    end
end
frep('R0 solved (%.0f s)\n', toc(t0));

% ============================================================================ MCE (full model-consistent)
okM = false; PATH.MCE = cell(nA,1); WHY.MCE = repmat({'regime not selected (LR_REGIMES)'}, nA, 1); ROUTE.MCE = cell(nA,1);
if any(strcmp(REGSEL, 'MCE'))
S0 = pf_exhibit_setup(T);                   % REVIEW ROW 0.4 (R434, 2026-11-10; finding H4): PESTAR derived at 2T, the class table's own idiom, so the row scored at Q(T) is not
%                                           % the quarter the terminal condition was derived at. [superseded] pf_exhibit_setup(T/2), guess oo2T0: the MCE no-shock path bent at Q(T)
b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S0.a, b0);
okM = d0.ok && d0.relres < 1e-10;
frep('MCE NO-SHOCK REFERENCE at T=%d: ok %d relres %.3e (seed: pf_exhibit_setup''s 2T fixed-point solve) : %s\n', T, d0.ok, d0.relres, string(okM));
PATH.MCE = cell(nA,1); WHY.MCE = cell(nA,1); ROUTE.MCE = cell(nA,1);
if okM
    P0.MCE = paths_oo(oo0, VARS, S0.a.mlP, T);
    for k = 1:nA
        a_arm = S0.a;
        a_arm.ishk = find(ismember(S0.xnames, A(k).exo));
        if numel(a_arm.ishk) ~= numel(A(k).exo) || ~all(S0.a.x2p(a_arm.ishk) > 0)
            WHY.MCE{k} = 'an exogenous of the arm is not mapped into the MCE model'; continue
        end
        a_arm.shock = A(k).size; a_arm.shape = shape_of(A(k), T);
        b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
        % ⭐ ROW N3.1 (register §1.-491): THE TERMINAL FOLLOWS A PERMANENT CHANGE IN THE NOMINAL DRIFT -- BY FORMULA, NOT BY RE-DERIVATION.
        % PE* = ec*g/(1-(1-ec)*beta) is derived ONCE on the no-shock path and held fixed (pf_solve_fp's live doctrine), and that header
        % names its own weak spot: "a shocked path whose own tail drift differs from the baseline's does carry a terminal-condition
        % error". A permanent target change IS that case, to first order: MEASURED on MINI_N31, MCE CPI inflation read +0.99 pp at Q100
        % and +0.73 at Q200 AND FALLING -- right away from the terminal, dragged to the OLD rate near it. Here the drift change is KNOWN:
        % the nominal PE host's target drifts Delta/100 faster, so dPE* = ec*(Delta/100)/(1-(1-ec)*beta). Closed form; no per-run fixed
        % point, so the difference of the two solves stays clean. Applied ONLY to arms that shock AU_PITAR_DEV and ONLY to nominal hosts.
        if any(strcmp(A(k).exo, 'AU_PITAR_DEV'))
            NOMHOSTS = {'AU_PQ_NM'};
            for hk = 1:numel(S0.binfo.hosts)
                if any(strcmp(S0.binfo.hosts{hk}, NOMHOSTS))
                    ech = M_.params(strcmp(M_.param_names, S0.binfo.ec{hk}));
                    dpe = ech*(A(k).size/100)/(1 - (1-ech)*S0.binfo.beta);
                    b1.termPE(hk) = b1.termPE(hk) + dpe;
                    frep('  ROW N3.1 terminal: host %s PE* %+.6e -> %+.6e (ec %.4f, target drift +%.4f %%/q)\n', S0.binfo.hosts{hk}, S0.fullb.termPE(hk), b1.termPE(hk), ech, A(k).size);
                end
            end
        end
        [oo1, d1] = pf_solve_auspac(T, a_arm, b1);
        ROUTE.MCE{k} = 'pf_solve_auspac';
        if ~(d1.ok && isfinite(d1.relres) && d1.relres < 1e-10)
            b2 = b1; b2.pereq = 0;
            [oo1, d1b] = pf_solve_pereq(T, a_arm, b2);
            if any(strcmp(d1b.pereq_mode, {'CONVERGED','STALLED'})) && isfinite(d1b.relres) && d1b.relres < 1e-10
                ROUTE.MCE{k} = sprintf('FALLBACK-PEREQ (primary ok=%d relres %.2e)', d1.ok, d1.relres); d1 = d1b;
            else
                WHY.MCE{k} = sprintf('REFUSED: primary ok=%d relres %.2e; pereq %s relres %.2e', d1.ok, d1.relres, d1b.pereq_mode, d1b.relres);
                continue
            end
        end
        PATH.MCE{k} = paths_oo(oo1, VARS, S0.a.mlP, T);
        ROUTE.MCE{k} = sprintf('%s relres %.2e', ROUTE.MCE{k}, d1.relres);
    end
else
    [WHY.MCE{:}] = deal('MCE no-shock reference did not converge');
end
end
frep('MCE solved (%.0f s)\n', toc(t0));

% ============================================================================ HY (hybrid)
PATH.HY = cell(nA,1); WHY.HY = repmat({'regime not selected (LR_REGIMES)'}, nA, 1); ROUTE.HY = cell(nA,1);
if any(strcmp(REGSEL, 'HY'))
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
% ⭐ AUSPAC_G_TYPED (2026-09-18, ROW N1.6 / N1.0b): set the TYPED growth constants au_g_* AFTER compile.
% WHY: au_g_ih = 0.75 is PRODUCTION's BGP (g_y = g_prod + g_pop), but AUSPAC's own BGP is 0.556 %/q.
% AU_K_DW_G's fixed point is (growth of AU_IH) - au_g_ih/100, so the wrong constant parks it at -0.0019
% rather than 0 -- and that constant is added to the ACCUMULATING AU_Q_NM_DEM_L every quarter, which is a
% linear drift by construction. UNSET => untouched. Token downgraded. Applied at BOTH dynare call sites.
gt = getenv('AUSPAC_G_TYPED');
if ~isempty(gt)
    gtv = str2double(gt);
    % PERCOMP: production de-drifts each component by its OWN g_j (dln_c-g_c, dln_ib-g_ib, ...),
    % au_pac.mod:3110/3150. A single common rate is AUSPAC's simplification; these are each
    % component's MEASURED baseline growth (ROW N1.6). gtv<0 selects this per-component set.
    PERC = {'au_g_c',0.55677;'au_g_g',0.55653;'au_g_ib',0.55668;'au_g_ih',0.55886; ...
            'au_g_m',0.56080;'au_g_x',0.55769;'au_g_y',0.55635};
    for gi = 1:size(PERC,1)
        ix = find(strcmp(M_.param_names, PERC{gi,1}), 1);
        assert(~isempty(ix), 'lr_probe: %s is not a compiled parameter', PERC{gi,1});
        if gtv < 0, M_.params(ix) = PERC{gi,2}; else, M_.params(ix) = gtv; end
    end
end
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initH, innov0H, exonH, lastH] = auspac_baseline(T);
enames = M_.endo_names; xnamesB = M_.exo_names;
ishkH = find(strcmp(exonH, 'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(T, numel(xnamesB));
for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
bHyb = build_joint_mce(struct('mode', 'hybrid', 'fin', true));
frep('HY MODEL BUILT HERE: mode=%s fin.on=%d\n', bHyb.mode, bHyb.fin.on);
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, 0.25);
opt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);   % HY accept_relres (register 1.-650): rungs judged on the correctness wall (N1.2b/N1.6d)
a0h = pf_emref_attach(a0h, T, opt);   % ROW EM (register §1.-1206): the integral's references from the HY EM-off no-shock path at this horizon (pf_emref_attach)
[oo0h, d0h] = pf_solve_ramp(T, a0h, opt);
okH = ~isfield(d0h, 'rampfail') && d0h.ok && d0h.relres < 1e-10;
frep('HY NO-SHOCK REFERENCE at T=%d: ok %d relres %.3e : %s\n', T, d0h.ok, d0h.relres, string(okH));
PATH.HY = cell(nA,1); WHY.HY = cell(nA,1); ROUTE.HY = cell(nA,1);
if okH
    P0.HY = paths_oo(oo0h, VARS, a0h.mlP, T);
    for k = 1:nA
        a_arm = a0h;
        a_arm.ishk = find(ismember(xnamesB, A(k).exo));
        if numel(a_arm.ishk) ~= numel(A(k).exo) || ~all(a0h.x2p(a_arm.ishk) > 0)
            WHY.HY{k} = 'an exogenous of the arm is not mapped into the HY model'; continue
        end
        a_arm.shock = A(k).size; a_arm.shape = shape_of(A(k), T);
        % seeded per-equation solve first (row 5.6i cell R2: the converged no-shock path is a sound seed); the ramp is the fallback
        b1 = opt; b1.shock = true; b1.guess = oo0h.endo_simul; b1.pereq = 0;
        [oo1, d1] = pf_solve_pereq(T, a_arm, b1);
        ROUTE.HY{k} = 'pf_solve_pereq(seeded)';
        if ~(any(strcmp(d1.pereq_mode, {'CONVERGED','STALLED'})) && isfinite(d1.relres) && d1.relres < 1e-10)
            b2 = opt; b2.shock = true;
            [oo1, d1b] = pf_solve_ramp(T, a_arm, b2);
            if ~isfield(d1b, 'rampfail') && d1b.ok && isfinite(d1b.relres) && d1b.relres < 1e-10
                ROUTE.HY{k} = sprintf('FALLBACK-RAMP (seeded pereq %s relres %.2e)', d1.pereq_mode, d1.relres); d1 = d1b;
            else
                WHY.HY{k} = sprintf('REFUSED: seeded pereq %s relres %.2e; ramp relres %.2e', d1.pereq_mode, d1.relres, d1b.relres);
                continue
            end
        end
        PATH.HY{k} = paths_oo(oo1, VARS, a0h.mlP, T);
        ROUTE.HY{k} = sprintf('%s relres %.2e', ROUTE.HY{k}, d1.relres);
    end
else
    [WHY.HY{:}] = deal('HY no-shock reference did not converge');
end
end
frep('HY solved (%.0f s)\n\n', toc(t0));

% ============================================================================ SCORING
REG = {'R0','MCE','HY'};
npass = 0; nfail = 0; nabs = 0; nrep = 0; FAILS = {};
for k = 1:nA
    frep('================================================================================\n');
    frep('%s  %s  (%s)\n', A(k).wall, A(k).id, A(k).note);
    for r = 1:3
        rg = REG{r};
        if isempty(PATH.(rg){k})
            frep('  LRARM | %s | %s | ABSENT | %s\n', A(k).id, rg, WHY.(rg){k});
            nabs = nabs + 1;
            continue
        end
        route = ''; if isfield(ROUTE, rg) && ~isempty(ROUTE.(rg){k}), route = ROUTE.(rg){k}; end
        frep('  LRARM | %s | %s | SOLVED | %s\n', A(k).id, rg, ternary(isempty(route), 'simul_backward_model', route));
        W = walls_for(A(k));
        for w = 1:size(W,1)
            key = W{w,1}; req = W{w,2}; tol = W{w,3}; cls = W{w,4};
            [x, unit, okobj] = lr_obj(key, PATH.(rg){k}, P0.(rg));
            if ~okobj
                % ⭐ ROW W0.1: the verdict WORD carries the class. A REPORT object that is not in this regime's
                % compiled model prints 'REPORT ABSENT' -- first word REPORT, so the scoreboard skips it, as it skips
                % every other REPORT row. A WALL object that is missing still prints 'ABSENT' and still FAILS.
                frep('  LRROW | %s | %s | %s | %-22s | %-6s | %8s | %6s | %9s | %9s | %9s | %s\n', A(k).wall, A(k).id, rg, key, unit, '-', '-', '-', '-', '-', ...
                     ternary(strcmp(cls, 'report'), 'REPORT ABSENT', 'ABSENT'));
                continue
            end
            if isa(req, 'function_handle'), rq = req(P0.(rg)); rT = rq(T); rH = rq(H); else, rT = req; rH = req; end
            if strcmp(cls, 'lr3')
                if any(strcmp(key, STOCK_RATIOS)), flr = ABSF_STOCK; else, flr = ABSF; end   % R76
                tolT = max(1e-3 * max(abs(x)), flr); tolstr = sprintf('%.6f', tolT);
            else
                tolT = tol; tolstr = sprintf('%.6f', tol);
            end
            if strcmp(cls, 'report')
                v = 'REPORT'; nrep = nrep + 1;
            else
                okT = abs(x(T) - rT) <= tolT + 1e-12;                % the BAND, as before
                okS = abs(x(T) - x(S)) <= tolT + 1e-12;              % ⭐ R70 SETTLED: same tol, last SETW quarters
                % ⚖ R75 (ROW W0.5, register §1.-503): monotonically CONVERGING with the right sign and at least halving Q100 -> Q200 is ACCEPTED and
                % DISCLOSED. The SAME test check_lr_neutrality.py recomputes from the three printed numbers (it never trusts this word).
                dcH = x(H) - rT; dcS = x(S) - rT; dcT = x(T) - rT;
                okC = ~(okT && okS) && abs(dcT) < abs(dcS) && abs(dcS) < abs(dcH) && dcT*dcH > 0 && abs(dcT) <= 0.5*abs(dcH);
                if okT && okS,       v = 'PASS';
                elseif okC,          v = 'CONVERGING';               % R75: accepted, disclosed -- not a FAIL
                elseif okT,          v = 'MOVING';                   % inside the band, still travelling => FAIL (v9)
                elseif okS,          v = 'FAIL';
                else,                v = 'FAIL MOVING';              % outside AND unsettled -- both disclosed
                end
                if abs(x(H) - rH) > tolT + 1e-12, v = [v ' HDEP']; end
                if (okT && okS) || okC, npass = npass + 1; else, nfail = nfail + 1; FAILS{end+1} = sprintf('%s/%s/%s', A(k).id, rg, key); end %#ok<AGROW>
            end
            frep('  LRROW | %s | %s | %s | %-22s | %-6s | %+10.6f | %8s | %+11.6f | %+11.6f | %+11.6f | %s\n', ...
                 A(k).wall, A(k).id, rg, key, unit, rT, tolstr, x(H), x(S), x(T), v);
        end
    end
end
frep('\n================================================================================\n');
% ⭐⭐ UNCONDITIONAL BASELINE DISCLOSURE (2026-09-18). Every LRROW above is a DEVIATION from the no-shock path, so
% the no-shock path's OWN long-run state has never been printed by this instrument. If the model is right these sit at
% zero at the terminal in every regime; N1.0 and N1.0b are both about ways they do not.
frep('\n%s\n', repmat('-', 1, 94));
frep('UNCONDITIONAL BASELINE -- the no-shock path''s OWN gaps (levels, NOT deviations). Zero is the property.\n');
frep('row format: LRBASE | regime | object | unit | value@T/2 | value@T\n');
BASEV = {'AU_Y_GAP','pp'; 'AU_YHAT_NM_DEM','pp'; 'AU_U_GAP','pp'; 'AU_LFP_GAP','pp'; 'AU_H_GAP','pp'; 'AU_S_GAP','%'; ...
         'AU_U','pp'; 'AU_UBAR_EFF','pp'; ...   % ROW N1.5b: is the parked u-gap ACTUAL unemployment drifting, or the NAIRU?
         'AU_YHAT_NMK_DEM','pp'; 'AU_QM_GAP','pp'; 'AU_YHAT_DW_GAP','pp'; 'AU_IV_GAP','pp'; 'AU_YHAT_AG_GAP','pp'; ...   % ROW N1.6: WHICH sector gap drifts?
         'AU_Q_NM_DEM_L','lvl'; 'AU_QN_NM_L','lvl'; 'AU_ELS_L','lvl'; ...   % ROW N1.6: levels -- (x@T - x@T/2)/(T/2) is their growth rate
         'AU_HH_COR','lvl'; 'AU_IB','lvl'; 'AU_IH','lvl'; 'AU_G','lvl'; 'AU_IG','lvl'; 'AU_X','lvl'; 'AU_M','lvl'; ...   % ROW N1.6: the seven de-drifted components
         'AU_K_DW_USE','raw'; 'AU_X_RES_USE','raw'; 'AU_X_AG_USE','raw'; 'AU_IAD','raw'; 'AU_IAD_E','raw'};   % ROW N1.6: LEVEL terms in an accumulation = linear drift
for r = 1:3
    if ~isfield(P0, REG{r}) || isempty(P0.(REG{r})), continue, end
    Pr = P0.(REG{r});
    for v = 1:size(BASEV,1)
        nm = BASEV{v,1};
        if ~isfield(Pr, nm), continue, end
        x = Pr.(nm);
        frep('  LRBASE | %-3s | %-16s | %-4s | %+12.6f | %+12.6f\n', REG{r}, nm, BASEV{v,2}, x(round(T/2)), x(T));
    end
end
frep('%s\n\n', repmat('-', 1, 94));
% ⭐ LR_DUMP=1 (2026-09-20, ROW N1.12): DIAGNOSTIC -- the TRANSITION, not just the long run. Writes every arm's deviation path, per regime, at a
% fixed quarter grid to probes/lr_transition_dump.txt (lr_obj's own units). Changes nothing else; the report and its token are untouched.
if strcmp(getenv('LR_DUMP'), '1')
    DK = {'AU_YER','AU_YSTAR_L','AU_Y_GAP','AU_N','AU_U_GAP','AU_H_GAP','AU_HH_COR','AU_IB','AU_IH','AU_X','AU_M','AU_K','AU_KB_NM', ...
          'cpi_infl','AU_I_AU','real_policy_rate','real_wage','AU_RW_L','RER','AU_YHAT_NM_DEM'};
    DQ = [1 2 4 8 12 20 40 60 80 100 140 200]; DQ = DQ(DQ <= T);
    fdump = fopen(fullfile(fileparts(report), 'lr_transition_dump.txt'), 'w');
    fprintf(fdump, 'LR TRANSITION DUMP | %s | T=%d | units as lr_obj (%% / pp / pp_ann)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T);
    for k = 1:nA
        for r = 1:numel(REG)
            rg = REG{r};
            if ~isfield(PATH, rg) || isempty(PATH.(rg){k}) || ~isfield(P0, rg), continue, end
            fprintf(fdump, '\n== %s | %s ==\n%-18s', A(k).id, rg, 'object'); for dq = DQ, fprintf(fdump, ' %9s', sprintf('Q%d', dq)); end, fprintf(fdump, '\n');
            for j = 1:numel(DK)
                [xx, ~, okk] = lr_obj(DK{j}, PATH.(rg){k}, P0.(rg));
                if okk && ~isempty(xx), fprintf(fdump, '%-18s', DK{j}); fprintf(fdump, ' %+9.4f', xx(DQ)); fprintf(fdump, '\n'); end
            end
        end
    end
    fclose(fdump);
end
frep('SUMMARY: %d wall rows PASS, %d FAIL, %d REPORT, %d arm-regime ABSENT (elapsed %.0f s)\n', npass, nfail, nrep, nabs, toc(t0));
for r = 1:3
    for wl = {'LR1','LR2','LR3','LR4'}
        n = sum(startsWith(FAILS, strcat({A(strcmp({A.wall}, wl{1})).id}, ['/' REG{r} '/'])));
        frep('  %s %-3s failing rows: %d\n', wl{1}, REG{r}, n);
    end
end
frep('\n%s: %s -- %d PASS, %d FAIL, %d ABSENT arm-regimes over %d arms x 3 regimes\n', ...
     ternary(DIAG || numel(REGSEL) < 3 || ~isempty(ARMSEL) || ~isempty(getenv('AUSPAC_RES_CARRY')) || ~isempty(getenv('AUSPAC_RES_DECAY')) || ~isempty(getenv('AUSPAC_G_QNM')) || ~isempty(getenv('AUSPAC_G_TYPED')) || T ~= TSCORE, 'LR NEUTRALITY PROBE (DIAGNOSTIC -- NOT SCOREABLE)', 'LR NEUTRALITY PROBE'), ...
     ternary(nfail == 0 && nabs == 0, 'ALL WALLS PASS', 'WALLS OPEN'), npass, nfail, nabs, nA);
fclose(fid);
fprintf('lr_probe: done in %.0f s -- %d PASS %d FAIL %d ABSENT\n', toc(t0), npass, nfail, nabs);

% ============================================================================ LOCAL FUNCTIONS
function v = parse_imp(ctab, cert, arm)
if isempty(arm), pat = ['^ARM ' cert '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'];
else,            pat = ['^ARM ' cert '\s+' arm '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)']; end
t = regexp(ctab, pat, 'tokens', 'once', 'lineanchors');
assert(~isempty(t), 'lr_probe: no ARM line for %s%s in class_table_report.txt -- run the class table first', cert, arm);
v = str2double(t{1});
end

function s = shape_of(a, T)
switch a.kind
  case 'res',   s = [1; zeros(T-1,1)];
  case 'level', s = ones(T,1);
  case 'decay', s = a.decay .^ (0:T-1)';
  otherwise,    error('lr_probe: unknown kind %s', a.kind);
end
end

function P = paths_ds(ds, V, rs)
P = struct();
for i = 1:numel(V)
    if any(strcmp(ds.name, V{i})), P.(V{i}) = ds{V{i}}(rs).data; end
end
end

function P = paths_oo(oo, V, mlP, T)
global M_
P = struct();
for i = 1:numel(V)
    ix = find(strcmp(M_.endo_names, V{i}), 1);
    if ~isempty(ix), P.(V{i}) = oo.endo_simul(ix, mlP+(1:T)).'; end
end
end

function [x, unit, ok] = lr_obj(key, P1, P0)
% every object's deviation path, in its stated unit; the unit bridges are VISIBLE here (*100, *4)
x = []; ok = true;
has = @(varargin) all(cellfun(@(v) isfield(P1, v) && isfield(P0, v), varargin));
dl  = @(v) 100*(log(P1.(v)) - log(P0.(v)));          % level variable -> %
dv  = @(v) P1.(v) - P0.(v);                          % already in its own unit
switch key
  case {'AU_YER','AU_N','AU_K','AU_KB_NM','AU_HH_COR','AU_IH','AU_M','AU_X','AU_G','AU_IG','AU_PQ','AU_PQ_NM','AU_W'}
    unit = '%';  ok = has(key); if ok, x = dl(key); end
  case 'AU_IB'
    unit = '%';  ok = has('AU_IB');   % ROW M2(a) (ruling R418, register §1.-1146; review M2): AU_IB keeps farm; AU_IB_M + AU_IB_NM is ex-farm
    if ok, x = dl('AU_IB'); end
  case {'AU_YSTAR_L','AU_Q_NMK_L','AU_QN_G_L'}                                     % log levels, FRACTION -> % (*100)
    unit = '%';  ok = has(key); if ok, x = 100*dv(key); end
  case 'cpi_rel_va'   % ROW CPI1 (register 1.-558): headline CPI against the VA deflator, 100*dlog(PQ/PQ_NM) -- REPORT on the LR4 arm
    unit = '%';  ok = has('AU_PQ','AU_PQ_NM'); if ok, x = dl('AU_PQ') - dl('AU_PQ_NM'); end
  case {'relp_dw','relp_g','relp_m'}   % ROW M3b (programme IS batch C, ruling R416, register §1.-1142; review M3): a sector's VA price level against the market one, 100*log, PERCENT class both sides
    % ⚠ the sector levels are DETRENDED: the nominal accounts add AU_PTREND_L (mining, dwellings; joint AU_VN_M / AU_VN_DW) or AU_P_STAR_L
    %   (non-market; AU_VN_NMK), while AU_P_QNM_L is the full market level. The FULL price is compared, as the accounts use it.
    src = struct('relp_dw', {{'AU_P_QDW_LEVEL','AU_PTREND_L'}}, 'relp_g', {{'AU_P_QG_L','AU_P_STAR_L'}}, 'relp_m', {{'AU_P_QM_L','AU_PTREND_L'}});
    sv = src.(key); unit = '%';  ok = has(sv{1}, sv{2}, 'AU_P_QNM_L'); if ok, x = dv(sv{1}) + dv(sv{2}) - dv('AU_P_QNM_L'); end
  case 'real_wage'                                                                % 100*dlog(W/PQ_NM)
    unit = '%';  ok = has('AU_W','AU_PQ_NM'); if ok, x = dl('AU_W') - dl('AU_PQ_NM'); end
  case 'AU_RW_L'
    unit = '%';  ok = has(key); if ok, x = 100*dv(key); end
  case 'K_over_YSTAR'
    unit = '%';  ok = has('AU_K','AU_YSTAR_L'); if ok, x = dl('AU_K') - 100*dv('AU_YSTAR_L'); end
  case {'AU_U_GAP','AU_U'}                                                         % percent class already
    unit = 'pp'; ok = has(key); if ok, x = dv(key); end
  case {'AU_LFP_GAP','AU_H_GAP','AU_Y_GAP','AU_YHAT_NM_DEM'}                        % FRACTION class -> pp (*100)
    unit = 'pp'; ok = has(key); if ok, x = 100*dv(key); end
  case {'AU_PI_AU','AU_I_AU','AU_I10Y_GAP','AU_PIBAR'}                                        % %/q -> annualised pp (*4)
    unit = 'pp_ann'; ok = has(key); if ok, x = 4*dv(key); end
  case 'cpi_infl'                                                                 % 400*d dlog(PQ)
    unit = 'pp_ann'; ok = has('AU_PQ'); if ok, z = dl('AU_PQ'); x = 4*[z(1); diff(z)]; end
  case 'va_defl_infl'
    unit = 'pp_ann'; ok = has('AU_PQ_NM'); if ok, z = dl('AU_PQ_NM'); x = 4*[z(1); diff(z)]; end
  case 'real_policy_rate'
    unit = 'pp_ann'; ok = has('AU_I_AU','AU_PI_AU'); if ok, x = 4*(dv('AU_I_AU') - dv('AU_PI_AU')); end
  case 'RER'                                                                      % percent class (shock_legs.m's own object)
    unit = '%';  ok = has('AU_S_GAP','AU_S_BAR'); if ok, x = dv('AU_S_GAP') + dv('AU_S_BAR'); end
  case 'cum_B_ROW'                                                                % FRACTION-of-GDP flow, cumulated, *100
    unit = '%GDPq'; ok = has('AU_B_ROW'); if ok, x = 100*cumsum(dv('AU_B_ROW')); end
  case 'cum_B_G'
    unit = '%GDPq'; ok = has('AU_B_G'); if ok, x = 100*cumsum(dv('AU_B_G')); end
  case {'AU_GOV_DEBT_RES','AU_NFA_BAR'}
    unit = 'raw'; ok = has(key); if ok, x = dv(key); end
  case {'AU_W_G_GAP'}              % ⭐ ROW W0.1: STOCK RATIO, FRACTION class -> %GDP. The *100 bridge is VISIBLE.
    % AU_W_G_GAP = AU_B_G + AU_W_G_GAP(-1)*exp(-(g_y+pi_ss)/100) (consumption_joint.mod:2613): AU_B_G is a
    % FRACTION-of-GDP flow (the same object cum_B_G cumulates with its own *100), so the stock is fraction class too.
    % ⚠ Unlike cum_B_ROW/cum_B_G these are RATIOS, not cumulated flows: the unit is %GDP, not %GDPq.
    unit = '%GDP'; ok = has(key); if ok, x = 100*dv(key); end
  case {'AU_TB_GAP','AU_INC_OUT_GAP'}   % ⭐ ROW N2.1: the two FLOWS, PERCENT of GDP per quarter (same class as
    % AU_NFA_GDP, which accumulates them). REPORT only -- LR3 walls the STOCK, per N2.1b's ruling.
    unit = '%GDPq'; ok = has(key); if ok, x = dv(key); end
  case 'AU_SD_GDP'     % ROW IG0: ALREADY PERCENT of GDP (a visible *100 in its identity); pp deviation, REPORT only
    unit = 'pp'; ok = has(key); if ok, x = dv(key); end
  case 'AU_NFA_GDP'   % ⭐ ROW N2.1: the NFA stock. ⚠ ALREADY PERCENT OF GDP -- production's nfa_gdp class, and
    % financial.mod's own port comment says it: "nfa PERCENT of GDP both sides". So NO *100 bridge. Contrast
    % AU_W_G_GAP directly above, which IS fraction class and DOES carry one. Putting the two cases side by side
    % is deliberate: the 100x seam CLAUDE.md names is exactly a pair like this being given the same treatment.
    unit = '%GDP'; ok = has(key); if ok, x = dv(key); end
  otherwise
    error('lr_probe: unknown object %s', key);
end
end

function W = walls_for(a)
% {object, required (number or @(P0) path), tol, class}; class: 'wall' | 'lr3' (peak-relative tol) | 'report'
% ⚖ TOLERANCES — PRINCIPAL RULING R67 (register §1.-453, 2026-09-16): "±0.05, production's bar" (check_bk's |GDP/trend labour - 1|
%   <= 0.05). Applied to quantity and real-wage rows (TOLQ, %) and, by §1.-453's stated extension, to gap and annualised-rate rows
%   (TOLG, pp) -- production's own population response parks u-gap +0.03 pp. LR3's peak-relative tolerance is unchanged.
%   [superseded] §1.-452 item 1's provisional ±0.02 / ±0.01.
TOLQ = 0.05; TOLG = 0.05;
% ⚠ AU_QN_G_L is NOT a value-added level: it integrates share-weighted govt spending growth (a GDP CONTRIBUTION, ~0.12 per 1 %),
%   so it is REPORTED, never walled at +1 (smoke finding, 2026-09-16).
Q  = {'AU_YSTAR_L','AU_YER','AU_N','AU_K','AU_KB_NM','AU_HH_COR','AU_IB','AU_IH','AU_M','AU_G','AU_IG','AU_Q_NMK_L'};
G  = {'AU_U_GAP','AU_U','AU_LFP_GAP','AU_H_GAP','AU_Y_GAP','AU_YHAT_NM_DEM'};
R  = {'AU_PI_AU','cpi_infl','va_defl_infl','AU_I_AU','AU_I10Y_GAP'};
RPT = {'AU_QN_G_L','RER','AU_PQ','AU_X','AU_W','cum_B_ROW','cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR','K_over_YSTAR', ...
       'AU_W_G_GAP','AU_NFA_GDP','AU_SD_GDP'};   % ⭐ ROW W0.1/N2.1: the stock ratios, REPORTED. (+ AU_SD_GDP, ROW IG0) Walling them is row N2.1b's question, not this row's.
W = {};
add = @(W, keys, req, tol, cls) [W; [keys(:), repmat({req}, numel(keys), 1), repmat({tol}, numel(keys), 1), repmat({cls}, numel(keys), 1)]];
switch a.id
  case {'eps_wdr_perm', 'eps_tot_perm'}   % ROW N4.1 / ROW LD1: REPORT every gap, rate, level and external object; nothing is walled
    W = add(W, [Q, G, R, {'real_wage','AU_RW_L','RER','AU_X','AU_PQ','AU_W','AU_NFA_GDP','AU_W_G_GAP','AU_TB_GAP','AU_INC_OUT_GAP','AU_SD_GDP'}], NaN, NaN, 'report');
  case {'eps_pop_bar_B','eps_part_bar','eps_hours_bar','eps_eff_bar','eps_ustar_A','eps_pop_wdr','eps_eff_wdr'}
    if strcmp(a.id, 'eps_ustar_A')
        one = @(P0) 100*(log(1 - (P0.AU_UBAR_EFF - 1)/100) - log(1 - P0.AU_UBAR_EFF/100));   % +1/(1-u) %, u = the BASELINE NAIRU path
    else
        one = 1.00;
    end
    XCH = {'AU_HH_COR','AU_M'};   % ROW XC (R429c): REPORTED on a home-only arm, WALLED (with AU_X) on a global one
    if any(strcmp(a.id, {'eps_pop_wdr','eps_eff_wdr'}))
        W = add(W, [setdiff(Q, {'AU_N'}, 'stable'), {'AU_X'}], one, TOLQ, 'wall');
    else
        W = add(W, setdiff(Q, [{'AU_N'}, XCH], 'stable'), one, TOLQ, 'wall'); W = add(W, XCH, NaN, NaN, 'report');
    end
    if any(strcmp(a.id, {'eps_hours_bar','eps_eff_bar','eps_eff_wdr'})), W = add(W, {'AU_N'}, 0, TOLQ, 'wall');
    else,                                                  W = add(W, {'AU_N'}, one, TOLQ, 'wall'); end
    if strcmp(a.id, 'eps_ustar_A')
        W = add(W, {'AU_U'}, -1, TOLG, 'wall'); W = add(W, setdiff(G, {'AU_U'}, 'stable'), 0, TOLG, 'wall');
    else
        W = add(W, G, 0, TOLG, 'wall');
    end
    W = add(W, R, 0, TOLG, 'wall');
    switch a.id
      case {'eps_eff_bar','eps_eff_wdr'}, W = add(W, {'real_wage'}, 1.00, TOLQ, 'wall'); W = add(W, {'AU_RW_L'}, 0, TOLQ, 'wall');
      case 'eps_hours_bar', W = add(W, {'real_wage'}, 1.00, TOLQ, 'report'); W = add(W, {'AU_RW_L'}, 0, TOLQ, 'wall');
      otherwise,            W = add(W, {'real_wage','AU_RW_L'}, 0, TOLQ, 'wall');
    end
    if any(strcmp(a.id, {'eps_pop_wdr','eps_eff_wdr'})), W = add(W, setdiff(RPT, {'AU_X'}, 'stable'), NaN, NaN, 'report');   % ROW XC: AU_X is walled there
    else, W = add(W, RPT, NaN, NaN, 'report'); end
  case 'eps_pibar_perm'
    W = add(W, [Q, {'real_wage','AU_RW_L','RER'}], 0, TOLQ, 'wall');
    W = add(W, {'AU_U_GAP','AU_U','AU_Y_GAP','AU_YHAT_NM_DEM','real_policy_rate'}, 0, TOLG, 'wall');
    W = add(W, {'AU_PI_AU','cpi_infl','AU_I_AU'}, 1.00, TOLG, 'wall');
    W = add(W, {'AU_PIBAR','AU_PQ','AU_W','AU_I10Y_GAP','AU_QN_G_L','cum_B_ROW','cum_B_G','AU_GOV_DEBT_RES', ...
                'AU_W_G_GAP','AU_NFA_GDP','AU_SD_GDP','cpi_rel_va'}, NaN, NaN, 'report');   % ⭐ ROW W0.1/N2.1; cpi_rel_va ROW CPI1
  otherwise   % LR3: every temporary arm
    W = add(W, [Q, {'real_wage','AU_RW_L','RER','AU_X','K_over_YSTAR'}], 0, NaN, 'lr3');
    W = add(W, {'AU_U_GAP','AU_U','AU_Y_GAP','AU_YHAT_NM_DEM'}, 0, NaN, 'lr3');
    % ⚖⭐⭐ ROW N2.1b (2026-09-19, register §1.-471; PROVISIONAL, principal-visible). LR3 WALLS THE STOCK RATIOS THE
    % CHARTER NAMES. prompt.md:177-179 says the wall is "every level object ... AND EVERY STOCK RATIO -- AU_K against
    % its BGP, NFA/GDP, GOVERNMENT DEBT/GDP". The probe implemented one of those three (K_over_YSTAR, above) and
    % walled four other things instead. This is not a new convention; it is the charter's own text, put back.
    %
    % ⛔ THE DECISIVE FACT, measured two ways (a parse of the 299 equations, then a raw grep of every occurrence):
    %   AU_GOV_DEBT_RES (:74,:2636,:2637), AU_NFA_BAR (:142,:2225,:2226) and AU_B_ROW (:22,:2630,:2631) each appear
    %   in consumption_joint.mod EXACTLY THREE TIMES -- var declaration, own name tag, own equation. NOTHING READS
    %   THEM. And they measure +0.000000 in EVERY regime on eps_s: the two walls on them are VACUOUS, passing at
    %   machine zero because nothing drives them. A wall that cannot fail is not a wall.
    %
    % ✅ PROMOTED: AU_W_G_GAP is the charter's "government debt/GDP". consumption_joint.mod:2613 is the debt-ratio
    %   accumulation identity (primary balance + lagged ratio discounted by nominal growth), au_w_G_ss = -0.9 is the
    %   steady-state net-worth ratio it is a gap from, and it has THREE live readers: the tax rule (:2595), the
    %   balance identity (:2601) and the CREDIT PREMIUM (:2643). It drives fiscal AND financial behaviour.
    %
    % ⚠⚠ cum_B_ROW STAYS A WALL, against the workflow's own proposal to demote it -- and the measurement is why.
    %   On eps_s it sits at +1.4527 @Q200 vs +1.4549 @Q160: FLAT AT A NON-ZERO LEVEL, i.e. the current account HAS
    %   returned but its integral has parked -- exactly the permanent NFA shift the charter's ⭐ paragraph says LR3
    %   exists to catch. Demoting it BEFORE row N2.1 builds AU_NFA would leave LR3 with NO NFA TEST AT ALL for the
    %   whole of Phase N2. It is kept, labelled a PROXY (unit %GDPq is a cumulated flow, not a ratio), and N2.1
    %   demotes it in the SAME change that promotes AU_NFA -- never before.
    %
    % ⭐ cum_B_G is demoted, and the contrast with AU_W_G_GAP is the argument for the whole row: on eps_s the
    %   DISCOUNTED ratio returns (R0 +0.0128->+0.0004, HY +0.0199->-0.0001) while the UNDISCOUNTED integral does not
    %   (R0 -0.1547, HY -0.1691, both FAIL). Growth erodes a debt RATIO; it does not erode a cumulated balance. The
    %   ratio is the object the charter names and the object a fiscal rule stabilises.
    %
    % ⚠ AU_NFA is NOT walled yet, deliberately. It does not exist until N2.1, and W0.1 established that an ABSENT
    %   row of WALL class scores as a FAILURE -- walling it now would manufacture ~24 phantom failures. It stays
    %   REPORT (printing "REPORT ABSENT") until the object exists.
    %
    % ⚠ WALL COUNT PER LR3 ARM FALLS 4 -> 2 on these objects (cum_B_ROW + AU_W_G_GAP replace the old four). That is
    %   a DISCLOSED shrink, not a wall passing by leaving the table: the two dropped are identically zero by
    %   construction and the one added can actually fail. check_lr_neutrality's ROWS ratchet will fire at the next
    %   full battery; W0.2b's re-pin absorbs it, and R70 (§1.-468) already rules that a count change between two
    %   instruments is not a kill. They stay PRINTED as REPORT rows, so nothing is hidden.
    % ⭐⭐ ROW N2.1 EXECUTES THE SWAP ROW N2.1b PRE-REGISTERED (register §1.-471): "cum_B_ROW is kept, labelled a
    % PROXY, and N2.1 demotes it in the SAME change that promotes AU_NFA -- never before." AU_NFA_GDP now EXISTS
    % (financial.mod, ROW N2.1), so the real stock is walled and the cumulated-flow proxy steps down to REPORT.
    % ⚠ The LR3 stock-wall COUNT IS UNCHANGED at 2: {cum_B_ROW, AU_W_G_GAP} -> {AU_NFA_GDP, AU_W_G_GAP}. No shrink.
    W = add(W, {'AU_NFA_GDP','AU_W_G_GAP'}, 0, NaN, 'lr3');
    W = add(W, {'AU_PIBAR','AU_PQ','AU_PQ_NM','AU_W','AU_PI_AU','AU_I_AU','AU_QN_G_L', ...
                'cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR','cum_B_ROW','AU_TB_GAP','AU_INC_OUT_GAP','AU_SD_GDP'}, NaN, NaN, 'report');
end
W = add(W, {'relp_dw','relp_g','relp_m'}, NaN, NaN, 'report');   % ROW M3b (programme IS batch C, ruling R416, register §1.-1142; review M3): EVERY arm; Check RP ratchets |dev@T|
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
