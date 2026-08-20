% dd-twin wage block estimation (register §1.-74 Phase B). Runs with CWD =
% dd_twin/blocks/, after employment and prices. Cherrypicks to
% ../simulation/estimation/wages/ and re-saves dbase_updated.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_W_tmp = log(dbase.AU_W);   % the O-target block is written in logs

ok       = find(isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PQ.data) ...
              & isfinite(dbase.AU_YER.data) & isfinite(dbase.AU_N.data) ...
              & isfinite(dbase.AU_U_GAP.data) & isfinite(dbase.AU_PROD_TR.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+wages', pwd())), rmdir('+wages', 's'); end
if isfolder(sprintf('%s/wages', pwd())), rmdir('wages', 's'); end

dynare('wages', 'nopreprocessoroutput', 'notime')

% Target: the real-wage norm's LEVEL estimated, both unit elasticities imposed.
dbase = dyn_ols(dbase, {'AU_WAGE_TARGET', 'AU_W_O'}, {'AU_WAGE_TARGET'}, {}, ...
                {{'au_wage_tar_const'}}, rangeOLS);

% Single-equation companion: OLS, not SUR (one equation).
dyn_ols(dbase, {}, {'AU_W_O'}, {}, {{'au_w_o_drift', 'au_w_o_ar_L1'}}, rangeOLS);

dbase.res_AU_W = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_W');
pac.initialize('pac_w');
pac.update.expectation('pac_w');
pac.estimate.nls('AU_WAGE_PAC', eparams_w, dbase, rangePAC, 'annealing');

try
    pac.print('pac_w', 'AU_WAGE_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;
    fprintf('NOTE pac.print failed on the wage target: %s\n', ME_print.message);
end

% The real-wage gap's adjustment speed, reported because it is what makes the
% wage-price loop stable in the dimension that matters. With wages error-correcting to
% P + productivity and prices to W - productivity, the REAL wage gap follows an AR(1)
% with root 1 - (ec_wage + ec_price); the NOMINAL level has a unit root, which is the
% disclosed consequence of the twin having no nominal anchor.
ec_w = pval('au_ecm_pac_w');
ec_p = pval_block(fullfile('..'), 'prices_block_report.txt', 'au_ecm_pac_pq');
real_root = 1 - (ec_w + ec_p);

fid = fopen('wages_block_report.txt', 'w');
fprintf(fid, 'dd-twin wages — SIMPLE kind=dd PAC target; closes the wage -> ULC -> price loop\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'declared kind = %s\n\n', M_.pac.pac_w.kind);
fprintf(fid, 'PRECONDITION on a block that is NOT a PAC host in production — the read is of\n');
fprintf(fid, 'production''s Phillips-curve LOADINGS (au_pac.mod:2705), and it is decisive twice:\n');
fprintf(fid, '  gamma_w = 0        -> DEAD. No direct price-inflation indexation leg exists in\n');
fprintf(fid, '                        production, so none is ported: prices reach wages through\n');
fprintf(fid, '                        the TARGET only. Not an omission — the precondition obeyed.\n');
fprintf(fid, '  kappa_w = 289.8781 -> LIVE, DOMINANT, and UNCONSTRUCTIBLE (pv_u_gap needs a\n');
fprintf(fid, '                        labour FORCE; the bridge has employment, no participation).\n');
fprintf(fid, '  lambda_rw = 0.03, lambda_rw_lvl = 0.055 -> LIVE, and these ARE the error\n');
fprintf(fid, '                        correction: production''s Phillips curve is an ECM toward a\n');
fprintf(fid, '                        real-wage norm, written in growth form.\n');
fprintf(fid, '  verdict: the §1.-73 THIRD OUTCOME again — live-but-unavailable — so a SIMPLE\n');
fprintf(fid, '  kind-dd target plus a NAMED DEBT for slack.\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_wage_tar_const','au_w_o_drift','au_w_o_ar_L1','au_ecm_pac_w', ...
          'au_w_pac_L1','au_w_prod_sr','au_w_slack'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nSLACK IS NOW WIRED (§1.-75): au_w_slack = %+.10f on AU_U_GAP(-1), pp class.\n', pval('au_w_slack'));
fprintf(fid, '  expected NEGATIVE — slack cuts wage growth — and this is the leg that decides\n');
fprintf(fid, '  whether the price response finally signs correctly. sign ok : %s\n', ...
        string(pval('au_w_slack') < 0));
fprintf(fid, '  ESTIMATED, not ported: production''s kappa_w = 289.8781 loads a PV of the gap,\n');
fprintf(fid, '  a different object from the gap itself, so its magnitude may not be borrowed.\n');
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity in the price level)\n', ...
        'au_w_hom', pval('au_w_hom'));
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity in TREND labour productivity —\n', ...
        'au_w_prod_tr', pval('au_w_prod_tr'));
fprintf(fid, '                              the real product wage equals TREND productivity,\n');
fprintf(fid, '                              production''s ln_rw_level anchor)\n');
fprintf(fid, '\n⚠⚠ THE PRODUCTIVITY CONCEPT CHANGED AT §1.-76, AND IT IS A DEFECT FIX, NOT A\n');
fprintf(fid, 'REFINEMENT. This target used to read ACTUAL productivity, log(P*Y/N). The price\n');
fprintf(fid, 'target has read TREND unit labour cost since §1.-75. So the wage EC pinned\n');
fprintf(fid, 'log W - log P = log(Y/N) while the price EC pinned log W - log P = AU_PROD_TR:\n');
fprintf(fid, 'the two agreed only while trend and actual productivity coincided, which they did\n');
fprintf(fid, 'while AU_PROD_TR was a moving average OF actual productivity. That is why nothing\n');
fprintf(fid, 'caught it, and it broke the moment potential output became a production function.\n');
fprintf(fid, 'The symptom was tot_parking WALL T6 firing at 7.4e-03 against a 5e-03 wall on a\n');
fprintf(fid, 'permanent ToT shock; the cause is real, because a permanent commodity boom raises\n');
fprintf(fid, 'mining investment, hence capital, hence potential output and TREND productivity,\n');
fprintf(fid, 'while ACTUAL productivity does not follow (output is demand-determined and the\n');
fprintf(fid, 'employment target''s output elasticity is 0.666, not 1).\n');
fprintf(fid, 'THE FIX IS A PORT: production''s wage equation indexes to dln_prod = dln_lambdaN,\n');
fprintf(fid, 'the LABOUR-AUGMENTING TREND, not to measured productivity. Actual productivity\n');
fprintf(fid, 'growth still reaches the wage through the SHORT-RUN leg au_w_prod_sr, which is\n');
fprintf(fid, 'exactly where production puts it. Trend in the target, actual in the short-run\n');
fprintf(fid, 'leg, now in BOTH the wage and the price block.\n');
fprintf(fid, '\ncomparators (production values; WARNINGS, never walls — different objects):\n');
fprintf(fid, '  au_w_pac_L1 vs lambda_w           : %+.4f vs +0.4979 (wage-growth persistence)\n', ...
        pval('au_w_pac_L1'));
fprintf(fid, '  au_ecm_pac_w vs lambda_rw_lvl     : %+.4f vs +0.0550 (real-wage level correction;\n', ec_w);
fprintf(fid, '                                      production splits it over a gap and a level leg)\n');
fprintf(fid, '\nTHE LOOP, and where it is pinned:\n');
fprintf(fid, '  wage EC %.6f + price EC %.6f -> the REAL wage gap is AR(1) with root %.6f\n', ...
        ec_w, ec_p, real_root);
fprintf(fid, '  stable in the real dimension : %s\n', string(abs(real_root) < 1));
fprintf(fid, '  ⚠ the NOMINAL level has a unit root and that is EXPECTED, not a defect: wages are\n');
fprintf(fid, '  homogeneous in prices and prices in wages, and nothing anchors the level because\n');
fprintf(fid, '  the policy block is a reduced-form AR rather than a Taylor rule. Inflation\n');
fprintf(fid, '  responses over a finite horizon stay meaningful (that is what parity compares);\n');
fprintf(fid, '  the price LEVEL does not return, and no wall may be written as if it did.\n');
fprintf(fid, '\n⚠ THIS BLOCK CORRECTS §1.-73''s ATTRIBUTION, and the correction matters more than\n');
fprintf(fid, 'the block. §1.-73 said prices could not be parity-evaluated before WAGES migrated.\n');
fprintf(fid, 'Building the block shows that was too generous: kappa_w (unemployment in the wage\n');
fprintf(fid, 'equation), a_pQ_u and a_pQ_y (the unemployment and output gaps in the price target)\n');
fprintf(fid, 'are ALL supply-side objects, and none of them arrives with wages. The mechanism is\n');
fprintf(fid, 'visible in the twin''s own arithmetic: employment''s estimated output elasticity is\n');
fprintf(fid, '0.67, so a 1%% output fall takes employment down 0.67%% and measured productivity\n');
fprintf(fid, 'down 0.33%% — RAISING unit labour cost exactly when demand is weak. That is real\n');
fprintf(fid, '(labour hoarding); production offsets it with slack legs the twin has not got.\n');
fprintf(fid, 'CORRECTED CONSTRAINT: prices cannot be parity-evaluated before the SUPPLY BLOCK.\n');
fprintf(fid, 'Whether the price sign flips with wages live is MEASURED, not predicted, in\n');
fprintf(fid, 'parity/monetary_irf_report.txt.\n');
fprintf(fid, '\nWHAT THIS BLOCK MAKES ENDOGENOUS (simulation/identities/):\n');
fprintf(fid, '  AU_COE    = AU_W * AU_N          — so unit labour cost, the price target''s only\n');
fprintf(fid, '                                     trend driver, now moves with BOTH wages and\n');
fprintf(fid, '                                     employment instead of being exogenous\n');
fprintf(fid, '  AU_HH_DIR = AU_COE / AU_PQ       — real labour income, consumption''s target\n');
fprintf(fid, '                                     driver. §1.-73 deliberately did NOT wire this\n');
fprintf(fid, '                                     because with COE fixed a tightening would RAISE\n');
fprintf(fid, '                                     real income; with wages endogenous that\n');
fprintf(fid, '                                     one-sidedness is gone and it is wired here.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_w') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('wages','model','pac-expectations','pac_w-expression.inc');
if isfile(incp), fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp)); end
fprintf(fid, '\nWAGES BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('wages', fullfile('..', 'simulation', 'estimation', 'wages'), ...
    {'AU_WAGE_PAC', 'AU_WAGE_TARGET'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('wages block: estimated, cherrypicked\n');
type('wages_block_report.txt');
