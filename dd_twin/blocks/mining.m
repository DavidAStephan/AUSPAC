% dd-twin mining block estimation (register §1.-70 Step 3). Runs with CWD =
% dd_twin/blocks/. Reads ../data/dbase_updated.mat, so it runs AFTER consumption;
% cherrypicks to ../simulation/estimation/mining/ and re-saves dbase_updated.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_IB_M_tmp = log(dbase.AU_IB_M);   % the O-target block is written in logs

% Ranges are DERIVED. Mining investment ends a quarter before the consumption
% panel, so a hardcoded 2026Q1 would estimate off a NaN row.
ib_ok    = find(isfinite(dbase.AU_IB_M.data) & isfinite(dbase.AU_PCOM_L.data) ...
              & isfinite(dbase.AU_ELS_L.data));   % §1.-77: the target now carries AU_ELS_L
firstobs = dbase.dates(ib_ok(1));
lastobs  = dbase.dates(ib_ok(end));
rangeOLS = max(firstobs, dates('1995Q1')):lastobs;
rangePAC = (rangeOLS(1)+5):lastobs;

if isfolder(sprintf('%s/+mining', pwd())), rmdir('+mining', 's'); end
if isfolder(sprintf('%s/mining', pwd())), rmdir('mining', 's'); end

dynare('mining', 'nopreprocessoroutput', 'notime')

% Target: constant estimated, commodity elasticity imposed at theta_ibm (in the .mod).
dbase = dyn_ols(dbase, {'AU_MINING_TARGET', 'AU_IB_M_O'}, {'AU_MINING_TARGET'}, {}, ...
                {{'au_mining_tar_const'}}, rangeOLS);

% The O-target's perceived-law drift, estimated equation by equation rather than by
% SUR. SUR needs a nonsingular cross-equation residual covariance and there is none
% here: the O-target is an exact affine map of the commodity price, so the two
% equations' residuals are perfectly collinear (measured — see the note in
% mining.mod). Equation-by-equation OLS is not a workaround for a broken tool, it is
% the estimator that fits this structure.
% ⚠ au_pcom_drift is GONE, not merely unestimated (§1.-82). AU_PCOM_L is a DRIFTLESS
% RW — production's pcom_bar form. The drift estimate was +0.010012/q and
% SIGNIFICANT; it is imposed away on a THEORY TARGET (a relative price cannot grow
% without bound on a BGP), with the full argument beside the equation in mining.mod.
dyn_ols(dbase, {}, {'AU_IB_M_O'}, {}, {{'au_ib_m_o_drift'}}, rangeOLS);

% PAC host by NLS.
dbase.res_AU_IB_M = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_IB_M');
pac.initialize('pac_mining');
pac.update.expectation('pac_mining');
pac.estimate.nls('AU_MINING_PAC', eparams_m, dbase, rangePAC, 'annealing');

% pac.print is what writes the .inc artefacts read below. It is guarded because it
% crashes on COMPOSITE targets (print_expectations.m:442, measured on consumption);
% mining's target is simple, so this is expected to succeed — the guard is there so
% a shipped-code failure can never take down a run after the mint has succeeded and
% before the report token is written.
try
    pac.print('pac_mining', 'AU_MINING_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;
    fprintf('NOTE pac.print failed on the mining target: %s\n', ME_print.message);
end

fid = fopen('mining_block_report.txt', 'w');
fprintf(fid, 'dd-twin mining block — mining business investment, SIMPLE kind=dl PAC target\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED from the data)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'declared kind = %s   (§1.-46: dl can NEVER be inferred; Dynare would have said dd)\n\n', ...
        M_.pac.pac_mining.kind);
fprintf(fid, 'estimated:\n');
for nm = {'au_mining_tar_const','au_ib_m_o_drift', ...
          'au_ecm_pac_mining','au_ib_m_pac_L1','au_ib_m_pcom_sr'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (= theta_ibm_cf*(1-s_rent_m)/100 * 100, production 1.9898/0.5)\n', ...
        'theta_ibm', pval('theta_ibm'));
fprintf(fid, '  %-24s = %+.10f\n', 'au_beta_discount_mining', pval('au_beta_discount_mining'));
fprintf(fid, '  %-24s = %+.10f   (unit elasticity on AU_ELS_L — production writes ln_Leff_cyc into\n', ...
        'au_ibm_leff', pval('au_ibm_leff'));
fprintf(fid, '                              ib_m_hat at EXACTLY 1, au_pac.mod:2389; §1.-77. It reached the joint\n');
fprintf(fid, '                              model with no tag until Check V (§1.-102) — a SILENT PORT for 12 sessions)\n');
fprintf(fid, '  au_pcom_drift REMOVED — AU_PCOM_L is a DRIFTLESS RW (§1.-82, production''s\n');
fprintf(fid, '  pcom_bar form, au_pac.mod:2374). The dyn_ols estimate was +0.010012/q and\n');
fprintf(fid, '  SIGNIFICANT; imposed away on a THEORY TARGET (a relative price cannot grow\n');
fprintf(fid, '  without bound on a BGP; the history rides res_AU_PCOM as permanent shocks to\n');
fprintf(fid, '  a driftless trend). Full argument beside the equation in mining.mod. It was\n');
fprintf(fid, '  100%% of the mining target''s +0.9961%%/q projection drift (§1.-81).\n');
fprintf(fid, '\ncomparators (production values; WARNINGS, never walls):\n');
fprintf(fid, '  au_ecm_pac_mining vs b0_ibm       : %+.4f vs +0.1269\n', pval('au_ecm_pac_mining'));
fprintf(fid, '  au_ib_m_pac_L1    vs b1_ibm       : %+.4f vs +0.0742\n', pval('au_ib_m_pac_L1'));
fprintf(fid, '  au_ib_m_pcom_sr   vs b3_ibm       : %+.4f vs +0.0986\n', pval('au_ib_m_pcom_sr'));
fprintf(fid, '\nOUTSIDE the target, disclosed: ln_Leff_cyc (production''s third driver). No supply\n');
fprintf(fid, 'block exists in the twin, so the mining EC pins the commodity trend alone.\n');
fprintf(fid, 'NOT declared: any kind-ll gap component. Production''s sigma_ibm = 0, so mining''s\n');
fprintf(fid, 'target carries no stationary content and a component would be zero-loaded (Check J).\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_mining') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('mining','model','pac-expectations','pac_mining-expression.inc');
if isfile(incp)
    fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp));
else
    fprintf(fid, '\nunrolled PAC expectation: .inc ABSENT (pac.print ok = %s)\n', string(pacprint_ok));
end
fprintf(fid, '\n§1.-77 — THE §1.-72 NAMED DEBT IS PAID. That entry disclosed ln_Leff_cyc as\n');
fprintf(fid, 'OUTSIDE the target because the twin had no supply block, so "the twin''s mining EC\n');
fprintf(fid, 'pins the commodity trend alone". The target now carries AU_ELS_L — the twin''s\n');
fprintf(fid, 'effective trend labour supply — at coefficient au_ibm_leff = %.4f, IMPOSED,\n', pval('au_ibm_leff'));
fprintf(fid, 'because production writes ln_Leff_cyc into ib_m_hat with coefficient EXACTLY 1\n');
fprintf(fid, '(au_pac.mod:2389): desired mining capital scales one-for-one with the effective\n');
fprintf(fid, 'labour-supply input, so capital DEEPENS with population, the NAIRU, participation\n');
fprintf(fid, 'and hours. This is one of three legs of the twin''s first SUPPLY -> DEMAND channel.\n');
fprintf(fid, '\nMINING BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('mining', fullfile('..', 'simulation', 'estimation', 'mining'), ...
    {'AU_MINING_PAC', 'AU_MINING_TARGET', 'AU_PCOM_L'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('mining block: estimated, cherrypicked\n');
type('mining_block_report.txt');
