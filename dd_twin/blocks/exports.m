% dd-twin export block estimation (register §1.-74 Phase C). Runs with CWD =
% dd_twin/blocks/, after the financial block (its target's kind-ll component is the
% exchange rate). Cherrypicks to ../simulation/estimation/exports/.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_X_tmp = log(dbase.AU_X);

ok       = find(isfinite(dbase.AU_X.data) & isfinite(dbase.AU_WDR_L.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_YHAT_US.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+exports', pwd())), rmdir('+exports', 's'); end
if isfolder(sprintf('%s/exports', pwd())), rmdir('exports', 's'); end

dynare('exports', 'nopreprocessoroutput', 'notime')

dbase = dyn_ols(dbase, {'AU_EXP_TARGET', 'AU_X_O'}, {'AU_EXP_TARGET'}, {}, ...
                {{'au_exp_tar_const'}}, rangeOLS);
sur(dbase, {'au_x_o_drift', 'au_x_o_ar_L1', 'au_s_gap_ar_L1'}, ...
    {'AU_X_O', 'AU_S_GAP'}, 'AU_X_O', true, rangeOLS);

dbase = equation.evaluate(dbase, {'AU_X_TARGET'});
dbase.res_AU_X = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X');
pac.initialize('pac_x');
pac.update.expectation('pac_x');
pac.estimate.nls('AU_EXP_PAC', eparams_x, dbase, rangePAC, 'annealing');

try, pac.print('pac_x', 'AU_EXP_PAC'); pacprint_ok = true;
catch ME_print, pacprint_ok = false;
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

fid = fopen('exports_block_report.txt', 'w');
fprintf(fid, 'dd-twin exports — COMPOSITE (Design II) target: world demand + competitiveness\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'THE DATA WAS NEVER MISSING. The Step-4 prompt marked exports/imports/ln_wdr\n');
fprintf(fid, '[assumed-absent] and said to find them first. Found: ABS 5206 cvm exports\n');
fprintf(fid, '(A2304114F) and imports (A2304115J), 267 obs to 2026Q1, already on\n');
fprintf(fid, 'data/model_data_quarterly.csv; world demand in the certified wdr_observable_q.csv\n');
fprintf(fid, '(142 quarters). The mark did its job — it was checked, not trusted.\n\n');
fprintf(fid, 'AND THE PHASE-5 BLOCKER DOES NOT ARISE. The ll migration paused because a trending\n');
fprintf(fid, 'ln_wdr drove the target to I(2); in dd form world demand is just an I(1) log level\n');
fprintf(fid, 'in the O-target and the host differences it. No trend_component_model needed here.\n\n');
fprintf(fid, 'PRECONDITION: beta_x = 1, gamma_x = 0.3928 LIVE (competitiveness), w_x_res = 0.5158,\n');
fprintf(fid, 'w_x_ag = 0.1. Verdict: DESIGN II — and the first block whose live loading became\n');
fprintf(fid, 'constructible because an EARLIER PHASE supplied the state (the exchange rate).\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_exp_tar_const','au_x_o_drift','au_x_o_ar_L1','au_s_gap_ar_L1', ...
          'au_ecm_pac_x','au_x_pac_L1','au_x_us'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (production beta_x = 1, unit world-demand elasticity)\n', ...
        'au_x_wdr', pval('au_x_wdr'));
fprintf(fid, '  %-24s = %+.10f   (= gamma_x/100; SIGN: AU_S_GAP < 0 is an appreciation, so a\n', ...
        'gamma_x_w', pval('gamma_x_w'));
fprintf(fid, '                              POSITIVE weight means a depreciation raises exports)\n');
fprintf(fid, '\ncomparators (production; WARNINGS, never walls):\n');
fprintf(fid, '  au_ecm_pac_x vs b0_x              : %+.4f vs +0.3749\n', pval('au_ecm_pac_x'));
fprintf(fid, '  au_x_pac_L1  vs b1_x              : %+.4f vs +0.0979\n', pval('au_x_pac_L1'));
fprintf(fid, '  au_x_us      vs b2_x              : %+.4f vs +0.0220\n', pval('au_x_us'));
fprintf(fid, '\nSUBSTITUTED, disclosed: production splits exports into resource, agriculture and\n');
fprintf(fid, 'other legs, and the first two scale on their own CAPACITY (ln_QN_m, ln_Q_ag) —\n');
fprintf(fid, 'together 61.6%% of the weight. The twin has one aggregate export series and no\n');
fprintf(fid, 'sectoral capacity, so all of it scales on world demand. That overstates the\n');
fprintf(fid, 'world-demand elasticity and understates supply determination; it closes when the\n');
fprintf(fid, 'mining and agriculture output blocks migrate.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_x') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
fprintf(fid, '\nEXPORTS BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('exports', fullfile('..', 'simulation', 'estimation', 'exports'), ...
    {'AU_EXP_PAC', 'AU_EXP_TARGET', 'AU_X_TARGET'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('exports block: estimated, cherrypicked\n');
type('exports_block_report.txt');
