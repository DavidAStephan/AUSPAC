% dd-twin price block estimation (register §1.-73 Step 4). Runs with CWD =
% dd_twin/blocks/. Cherrypicks to ../simulation/estimation/prices/ and re-saves
% dbase_updated. RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_PQ_tmp = log(dbase.AU_PQ);   % the O-target block is written in logs

ok       = find(isfinite(dbase.AU_PQ.data) & isfinite(dbase.AU_COE.data) ...
              & isfinite(dbase.AU_YER.data) & isfinite(dbase.AU_PIW_GAP.data) ...
              & isfinite(dbase.AU_I_GAP.data) & isfinite(dbase.AU_Y_GAP.data) ...
              & isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PROD_TR.data));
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

% PAC host by NLS on the three-component composite target.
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
fprintf(fid, '  verdict: DESIGN II, and the strongest reading of the four Step-4 blocks. Unlike\n');
fprintf(fid, '  consumption it is dominated by a COST leg, so the wage-inflation gap is declared\n');
fprintf(fid, '  first and the rate gap second — the order of economic weight.\n');
fprintf(fid, '  TWO kind-ll components: new. Nothing in the API restricts the count, but a\n');
fprintf(fid, '  multi-gap composite had never been minted in this repo before this block.\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_price_tar_const','au_pq_o_drift','au_pq_o_ar_L1','au_piw_ar_L1', ...
          'au_i_gap_ar_L1','au_ygap_ar_L1','au_ecm_pac_pq','au_pq_pac_L1','au_pq_ulc_sr'}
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
fprintf(fid, '  ⚠ a_pQ_u = -0.021 is LIVE in production and DELIBERATELY NOT DECLARED, and the\n');
fprintf(fid, '  reason is ARITHMETIC not availability: re-expressed on the twin''s pp-class gap in\n');
fprintf(fid, '  a LOG target it is -2.1e-6, against a_pQ_w''s 4.367e-3 — about 1:2000. Declaring it\n');
fprintf(fid, '  would wire the very channel WALL 6 exists to catch. THE FINDING IS THE ARITHMETIC:\n');
fprintf(fid, '  production''s price TARGET barely responds to slack directly; its demand response\n');
fprintf(fid, '  runs through WAGES. That is why the wage slack leg is the one that matters.\n');
fprintf(fid, '                              both /100 = the percent-class -> log-level bridge,\n');
fprintf(fid, '                              carried in this file and nowhere else\n');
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
fprintf(fid, 'choice. NOT PORTED: the u_gap, output-gap and GST legs (no NAIRU, no potential, no\n');
fprintf(fid, 'tax block) — named debts. ⚠ The output-gap debt CLOSED at §1.-75.\n');
fprintf(fid, '\nDELIBERATELY NOT WIRED [inferred]: AU_HH_DIR could become the identity AU_COE/AU_PQ\n');
fprintf(fid, 'now that a price level is endogenous, giving consumption a real-income channel. The\n');
fprintf(fid, 'twin has no wage block, so nominal COE would stay fixed while prices moved and a\n');
fprintf(fid, 'tightening would RAISE real income and consumption — reversing the sign of the one\n');
fprintf(fid, 'parity leg that passes. A one-sided real-income channel is worse than an absent one.\n');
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
cherrypick('prices', fullfile('..', 'simulation', 'estimation', 'prices'), ...
    {'AU_PRICE_PAC', 'AU_PRICE_TARGET', 'AU_PQ_TARGET', 'AU_PIW_GAP'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('prices block: estimated, cherrypicked\n');
type('prices_block_report.txt');
