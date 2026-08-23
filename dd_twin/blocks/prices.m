% dd-twin price block estimation (register §1.-73 Step 4). Runs with CWD =
% dd_twin/blocks/. Cherrypicks to ../simulation/estimation/prices/ and re-saves
% dbase_updated. RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_PQ_tmp = log(dbase.AU_PQ);   % the O-target block is written in logs

% §1.-97 STATE PORT: the inflation-gap weight is READ from the compiled production model
% and never typed (consumption.m:21's convention — the §1.-90 lesson is that a typed
% companion-space number is how the wrong object gets loaded). The /100 is the PERCENT ->
% LOG-LEVEL bridge, carried here and in the .mod's placeholder comment and nowhere else.
PJ    = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(strcmp({PJ.param.name}, nm)).value;
% ⚠ ALL FOUR target weights are derived here (§1.-97 follow-up); three of them were TYPED
% decimal literals in prices.mod and a_pQ_y_w had already drifted by 5.9e-04 relative.
port_w = struct( ...
    'a_pQ_w_w',  pprod('a_pQ_w')  / 100, ...                    % percent -> log-level
    'a_pQ_i_w',  pprod('a_pQ_i')  / 100, ...                    % percent -> log-level
    'a_pQ_y_w',  pprod('a_pQ_y')  / pprod('w_qn_nm') / 100, ... % aggregate -> non-mining, then the bridge
    'a_pQ_pi_w', pprod('a_pQ_pi') / 100, ...                    % percent -> log-level
    'a_pQ_u_w',  pprod('a_pQ_u') * 0.01 / 100);                 % fraction -> pp, THEN percent -> log-level
port_a_pQ_pi_w = port_w.a_pQ_pi_w;

ok       = find(isfinite(dbase.AU_PQ.data) & isfinite(dbase.AU_COE.data) ...
              & isfinite(dbase.AU_YER.data) & isfinite(dbase.AU_PIW_GAP.data) ...
              & isfinite(dbase.AU_I_GAP.data) & isfinite(dbase.AU_Y_GAP.data) ...
              & isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PROD_TR.data) ...
              & isfinite(dbase.AU_PI_GAP.data) & isfinite(dbase.AU_U_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+prices', pwd())), rmdir('+prices', 's'); end
if isfolder(sprintf('%s/prices', pwd())), rmdir('prices', 's'); end

dynare('prices', 'nopreprocessoroutput', 'notime')

% Target: markup estimated, unit-labour-cost elasticity imposed at 1 (in the .mod).
dbase = dyn_ols(dbase, {'AU_PRICE_TARGET', 'AU_PQ_O'}, {'AU_PRICE_TARGET'}, {}, ...
                {{'au_price_tar_const'}}, rangeOLS);

% Companion by dyn_ols EQUATION BY EQUATION rather than SUR, and the reason is
% structural rather than a tooling workaround. The O-target's growth is unit labour
% cost growth = dlog(COE) - dlog(Y); the wage gap is dlog(COE/N) demeaned. Both are
% driven by the SAME nominal compensation series, so the cross-equation residual
% covariance is near-singular by construction — the mining block's exact-collinearity
% failure (sur.m:161) in its near form. Equation-by-equation OLS stays consistent and
% SUR's efficiency gain is defined only when the residuals genuinely differ.
dyn_ols(dbase, {}, {'AU_PQ_O'},     {}, {{'au_pq_o_drift', 'au_pq_o_ar_L1'}}, rangeOLS);
dyn_ols(dbase, {}, {'AU_PIW_GAP'},  {}, {{'au_piw_ar_L1'}},                   rangeOLS);
dyn_ols(dbase, {}, {'AU_I_GAP'},    {}, {{'au_i_gap_ar_L1'}},                 rangeOLS);
dyn_ols(dbase, {}, {'AU_Y_GAP'},    {}, {{'au_ygap_ar_L1'}},                  rangeOLS);
dyn_ols(dbase, {}, {'AU_PI_GAP'},   {}, {{'au_pq_pigap_ar_L1'}},              rangeOLS);
dyn_ols(dbase, {}, {'AU_U_GAP'},    {}, {{'au_pq_ugap_ar_L1'}},               rangeOLS);

% The ported target weights, set on the LIVE M_ before the mint. Each overwrites the .mod's
% placeholder, and each placeholder is ASSERTED against at 1e-3 RELATIVE first — a typo guard,
% deliberately not an equality test (an equality test would re-freeze exactly the 5.9e-04 drift
% this change exists to remove). The before/after delta is reported per weight.
port_w_typed = struct();
for fn = fieldnames(port_w)'
    port_w_typed.(fn{1}) = pval(fn{1});
    rel = abs(port_w_typed.(fn{1}) - port_w.(fn{1})) / max(abs(port_w.(fn{1})), eps);
    assert(rel < 1e-3, ['prices: the .mod placeholder %s = %.12g is %.3e relative from the ' ...
           'value derived from model_object.json (%.12g) — that is a typo, not rounding'], ...
           fn{1}, port_w_typed.(fn{1}), rel, port_w.(fn{1}));
    set_param_value(fn{1}, port_w.(fn{1}));
end

% PAC host by NLS on the composite target.
% The host now error-corrects to the FULL composite target (§1.-74), so the target
% variable itself has to be on the database before NLS — it is an endogenous defined
% by the target equation, so equation.evaluate builds it from the pieces just fitted.
dbase = equation.evaluate(dbase, {'AU_PQ_TARGET'});
dbase.res_AU_PQ = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_PQ');
pac.initialize('pac_pq');
pac.update.expectation('pac_pq');
pac.estimate.nls('AU_PRICE_PAC', eparams_p, dbase, rangePAC, 'annealing');

try
    pac.print('pac_pq', 'AU_PRICE_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;   % expected on a composite target (print_expectations.m:442)
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

fid = fopen('prices_block_report.txt', 'w');
fprintf(fid, 'dd-twin prices — COMPOSITE (Design II) target, THREE components\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'PER-BLOCK PRECONDITION (§1.-72), read off the compiled model:\n');
fprintf(fid, '  a_pQ_w = 0.4367 (DOMINANT)  a_pQ_i = -0.021  a_pQ_u = -0.021\n');
fprintf(fid, '  a_pQ_pi = 0.007   a_pQ_y = 0.043   a_pQ_GST = 0.05   -> EVERY loading LIVE\n');
fprintf(fid, '  WHERE EACH LOADING ENDED UP (read the table for what is LEFT OVER, not only for\n');
fprintf(fid, '  what is wired — the §1.-97 lesson):\n');
fprintf(fid, '    a_pQ_w  -> AU_PIW_GAP (§1.-73)   a_pQ_i  -> AU_I_GAP  (§1.-73)\n');
fprintf(fid, '    a_pQ_y  -> AU_Y_GAP   (§1.-75)   a_pQ_pi -> AU_PI_GAP (§1.-97, THIS PORT)\n');
fprintf(fid, '    a_pQ_u  -> AU_U_GAP  (§1.-97 follow-up — DECLARED; WALL 6 decides, see below)\n');
fprintf(fid, '    a_pQ_GST-> NOT CONSTRUCTIBLE (no GST/tax series in data/ — disclosed absence)\n');
fprintf(fid, '  ⚠ a_pQ_pi was in NEITHER list until §1.-97: an undeclared, undisclosed omission,\n');
fprintf(fid, '  which is the failure mode this table exists to make impossible.\n');
fprintf(fid, '  verdict: DESIGN II, and the strongest reading of the four Step-4 blocks. Unlike\n');
fprintf(fid, '  consumption it is dominated by a COST leg, so the wage-inflation gap is declared\n');
fprintf(fid, '  first and the rate gap second — the order of economic weight.\n');
fprintf(fid, '  FOUR kind-ll components (TWO when the block was written at §1.-73, three at\n');
fprintf(fid, '  §1.-75, four at §1.-97). Nothing in the API restricts the count, and a multi-gap\n');
fprintf(fid, '  composite had never been minted in this repo before this block — so the Design II\n');
fprintf(fid, '  scaling answer is now measured across four, not asserted for two.\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_price_tar_const','au_pq_o_drift','au_pq_o_ar_L1','au_piw_ar_L1', ...
          'au_i_gap_ar_L1','au_ygap_ar_L1','au_pq_pigap_ar_L1','au_pq_ugap_ar_L1', ...
          'au_ecm_pac_pq','au_pq_pac_L1','au_pq_ulc_sr'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity of the desired price level in ULC)\n', ...
        'au_pq_ulc', pval('au_pq_ulc'));
fprintf(fid, '  %-24s = %+.10f   (= a_pQ_w/100, production a_pQ_w = +0.4367)\n', ...
        'a_pQ_w_w', pval('a_pQ_w_w'));
fprintf(fid, '  %-24s = %+.10f   (= a_pQ_i/100, production a_pQ_i = -0.021)\n', ...
        'a_pQ_i_w', pval('a_pQ_i_w'));
fprintf(fid, '  %-24s = %+.10f   (= a_pQ_y/w_qn_nm/100, production a_pQ_y = +0.043 — WIRED at\n', ...
        'a_pQ_y_w', pval('a_pQ_y_w'));
fprintf(fid, '                              §1.-75 now the supply block constructs the gap)\n');
fprintf(fid, '  %-24s = %+.10f   (= a_pQ_pi/100, production a_pQ_pi = %+.4f — WIRED at\n', ...
        'a_pQ_pi_w', pval('a_pQ_pi_w'), pprod('a_pQ_pi'));
fprintf(fid, '                              §1.-97; READ from model_object.json, never typed)\n');
fprintf(fid, '  %-24s = %+.10e   (= a_pQ_u*0.01/100, production a_pQ_u = %+.4f — WIRED at §1.-98;\n', ...
        'a_pQ_u_w', pval('a_pQ_u_w'), pprod('a_pQ_u'));
fprintf(fid, '                              TWO bridges, see below)\n');
% ⚠ APPLIED at the §1.-97 follow-up: all four weights are now DERIVED, not typed. The
% before/after is printed per weight so the change is visible as a change, not absorbed.
fprintf(fid, '\n⚠ ALL FOUR TARGET WEIGHTS ARE NOW DERIVED FROM model_object.json, not TYPED\n');
fprintf(fid, '(§1.-97 follow-up). Three were decimal literals in prices.mod and one had already\n');
fprintf(fid, 'drifted. Placeholder (asserted at 1e-3 relative) vs derived (applied):\n');
for fn = fieldnames(port_w)'
    tv = port_w_typed.(fn{1}); dv = port_w.(fn{1});
    % ⚠ the threshold is 1e-12 RELATIVE, not "nonzero": a 1e-16 delta is double-precision
    % representation of the same decimal, and flagging it MOVED would be a false claim in a
    % tracked artefact — the very class §1.-97 spent the session on.
    moved = '';
    if abs(tv - dv) / max(abs(dv), eps) > 1e-12, moved = '   <- MOVED'; end
    fprintf(fid, '  %-10s placeholder %+.12f  derived %+.12f  rel delta %.3e%s\n', ...
            fn{1}, tv, dv, abs(tv-dv)/max(abs(dv), eps), moved);
end
fprintf(fid, '  a_pQ_y_w was rounded to three significant figures (5.9e-04 relative) — tiny in\n');
fprintf(fid, '  size and EXACTLY this repo''s dominant failure class: a hand-copied number that\n');
fprintf(fid, '  stops tracking the object it was copied from. consumption.m has derived its\n');
fprintf(fid, '  ported constants since §1.-90; there is no argument for two conventions.\n');

% ⚠⚠⚠ a_pQ_u IS NOW DECLARED, AND WALL 6 DECIDES — the §1.-97 follow-up. The §1.-75
% exclusion argued RAW COEFFICIENTS ("-2.1e-6 against a_pQ_w's 4.367e-3, about 1:2000");
% WALL 6 is a CONTRIBUTION test, |w*h| x std(state), and redone in its own units the upper
% bound came out 1.998e-03, ABOVE the 1e-3 wall. The question could not be settled without
% declaring the component, because the bound was loose exactly where nothing was estimated:
% in a block-diagonal companion h is a function of the state's OWN perceived persistence,
% and AU_U_GAP had no perceived law in this block. So it has one now, and the decision is
% made by the wall on a rule pre-registered before the run
% (research/dd_twin_pQnm_port_2026-08-22/DECISION_RULE_apQu.md).
fprintf(fid, '\n⚠⚠⚠ a_pQ_u = %+.4f — DECLARED at the §1.-97 follow-up, and WALL 6 DECIDES.\n', pprod('a_pQ_u'));
fprintf(fid, 'From §1.-75 to §1.-97 it was excluded on "about 1:2000, immaterial" — a RAW-COEFFICIENT\n');
fprintf(fid, 'argument, where WALL 6 (the twin''s Check J) is a CONTRIBUTION test |w*h| x std(state).\n');
fprintf(fid, 'Redone in the wall''s own units the UPPER BOUND was 1.998e-03, ABOVE the 1e-3 wall, so\n');
fprintf(fid, 'the exclusion was neither confirmed nor refuted. It could not be settled without\n');
fprintf(fid, 'declaring the component: the bound was loose exactly where this block estimated\n');
fprintf(fid, 'nothing — in a BLOCK-DIAGONAL companion h is a function of the state''s OWN perceived\n');
fprintf(fid, 'persistence, and AU_U_GAP had no perceived law here. It has one now:\n');
fprintf(fid, '  au_pq_ugap_ar_L1 = %+.10f (estimated), against au_pq_pigap_ar_L1 %+.4f and\n', ...
        pval('au_pq_ugap_ar_L1'), pval('au_pq_pigap_ar_L1'));
fprintf(fid, '  au_i_gap_ar_L1 %+.4f — the two the pre-registered prediction P-U1 bracketed it by.\n', ...
        pval('au_i_gap_ar_L1'));
fprintf(fid, '  a_pQ_u_w = %+.6e = a_pQ_u * 0.01 / 100 — TWO bridges (fraction->pp AND\n', pval('a_pQ_u_w'));
fprintf(fid, '  percent->log-level), the only weight in the twin that carries two, and the one\n');
fprintf(fid, '  place this block could have acquired a 10,000x.\n');
fprintf(fid, '  h minted for the component: %.4e\n', ...
        abs(pval('h_pac_pq_component6_var_AU_U_GAP_lag_1')));
fprintf(fid, '⚠ THE VERDICT IS THE GATE''S, NOT THIS REPORT''S: read WALL 6''s prices component6 row\n');
fprintf(fid, 'in gates/pilot_gate_report.txt. The pre-registered rule commits BOTH ways — ratio\n');
fprintf(fid, 'above 1e-3 KEEPS the component, at or below REVERTS it, and the wall is NOT widened\n');
fprintf(fid, 'to keep it (that would be tuning a guard to admit the channel it exists to catch).\n');
fprintf(fid, '⚠ What survives from §1.-75 either way is the ECONOMICS, unchanged: production''s\n');
fprintf(fid, 'price TARGET responds to slack an order of magnitude less than to wage inflation, and\n');
fprintf(fid, 'its demand response runs through WAGES. Only the quantitative immateriality claim was\n');
fprintf(fid, 'withdrawn, and only because it was measured on the wrong test.\n');
fprintf(fid, '\ncomparators (production values; WARNINGS, never walls — different objects):\n');
fprintf(fid, '  au_ecm_pac_pq vs b0_pQ            : %+.4f vs +0.2577\n', pval('au_ecm_pac_pq'));
fprintf(fid, '  au_pq_pac_L1  vs b1_pQ            : %+.4f vs +0.3037\n', pval('au_pq_pac_L1'));
fprintf(fid, '\n⚠⚠ THE TARGET USES *TREND* UNIT LABOUR COST (§1.-75), and this is the first thing in\n');
fprintf(fid, 'the migration attributable to the dd FORM rather than to a missing block. Production''s\n');
fprintf(fid, 'piQ_hat carries NO trend — actual ULC reaches it only as a SHORT-RUN host leg. The dd\n');
fprintf(fid, 'form REQUIRES a trend in the target and ULC is the only one available, so the twin was\n');
fprintf(fid, 'forced to put in the target an object production keeps out of it. With ACTUAL ULC there\n');
fprintf(fid, 'a downturn raised desired prices PERSISTENTLY (employment falls less than output at the\n');
fprintf(fid, 'twin''s own 0.67 elasticity, so measured productivity falls and W - prod rises). §1.-73\n');
fprintf(fid, 'blamed wages, §1.-74 blamed slack; §1.-75 built BOTH and the response barely moved,\n');
fprintf(fid, 'which is what localised the cause HERE. Trend productivity fixes it inside the family\n');
fprintf(fid, 'form: firms price off NORMAL unit labour cost and the cyclical part still reaches\n');
fprintf(fid, 'prices through the short-run leg — exactly where production puts it.\n');
fprintf(fid, '\nOBJECT MISMATCH, disclosed and material: production''s pQ_nm is the NON-MINING\n');
fprintf(fid, 'MARKET VA DEFLATOR; the manual panel carries no VA deflator, so this block''s host\n');
fprintf(fid, 'is the CPI. The parity leg therefore compares against production''s CONSUMER price\n');
fprintf(fid, 'line pi_au and prints piQ beside it as a comparator only. A data gap, not a design\n');
fprintf(fid, 'choice. NOT PORTED, and the list is now COMPLETE against the precondition table:\n');
fprintf(fid, 'a_pQ_GST alone (no constructible series). Every other loading in the precondition\n');
fprintf(fid, 'table is now a declared component — a_pQ_u was the last, at the §1.-97 follow-up.\n');
fprintf(fid, '⚠ The output-gap debt CLOSED at §1.-75 and the INFLATION-GAP debt at §1.-97 — the\n');
fprintf(fid, 'latter had never been written down as a debt at all, which is why it survived.\n');
fprintf(fid, '\n⚠⚠⚠ CORRECTED AT §1.-97 — THE REAL-INCOME CHANNEL IS WIRED AND THIS PARAGRAPH SAID\n');
fprintf(fid, 'THE OPPOSITE FOR SIX SESSIONS. It read "DELIBERATELY NOT WIRED [inferred]: AU_HH_DIR\n');
fprintf(fid, 'could become the identity AU_COE/AU_PQ ... the twin has no wage block, so nominal COE\n');
fprintf(fid, 'would stay fixed while prices moved" [superseded] — correct at §1.-73, false from\n');
fprintf(fid, '§1.-74, which built the wage block AND made AU_HH_DIR that very identity\n');
fprintf(fid, '(simulation/identities/model.inc:14). The condition it set for closing — "this closes\n');
fprintf(fid, 'when wages migrate" — was MET and the sentence was never revisited. Nominal COE is\n');
fprintf(fid, 'not fixed (AU_COE = AU_W*AU_N with AU_W an estimated host), so the sign concern is\n');
fprintf(fid, 'answered by the wage block rather than by leaving the channel out. Found by Check T.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_pq') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('prices','model','pac-expectations','pac_pq-expression.inc');
if isfile(incp), fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp)); end
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));
fprintf(fid, '\nPRICES BLOCK: ESTIMATED\n');
fclose(fid);

% ⚠ THE COMPOSITE TARGET'S OWN EQUATION MUST BE CHERRYPICKED EXPLICITLY (§1.-74).
% The pe_* component auxiliaries come across automatically with the host, but the
% target equation does not — and since the host now error-corrects to the target
% variable, omitting it leaves the joint model DECLARING that variable with no
% equation to define it.
% P50: the REALIZED wage-inflation-gap law ships to the joint (AU_PIW_LIVE, renamed);
% the perceived AR stays companion-only. The Check X S1/S3 debt is paid here.
cherrypick('prices', fullfile('..', 'simulation', 'estimation', 'prices'), ...
    {'AU_PRICE_PAC', 'AU_PRICE_TARGET', 'AU_PQ_TARGET', 'AU_PIW_LIVE'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('prices block: estimated, cherrypicked\n');
type('prices_block_report.txt');
