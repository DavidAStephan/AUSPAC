% dd-twin consumption block estimation (pilot). Runs with CWD = dd_twin/blocks/
% (the twin's estimation CWD convention — dynare writes its build dirs here, both
% gitignored). Reads ../data/dbase.mat; cherrypicks the two estimated equations to
% ../simulation/estimation/consumption/; saves ../data/dbase_updated.mat.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic and twin estimates must
% be reproducible.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase.mat'));
dbase.AU_HH_COR_tmp = dbase.AU_HH_COR;

% Estimation ranges: full panel minus the trend-observable burn-in.
rangeOLS    = dates('1995Q1'):dates('2026Q1');
rangeExtVar = dates('1995Q1'):dates('2026Q1');
rangePAC    = dates('1996Q2'):dates('2026Q1');

if isfolder(sprintf('%s/+consumption', pwd())), rmdir('+consumption', 's'); end
if isfolder(sprintf('%s/consumption', pwd())), rmdir('consumption', 's'); end

dynare('consumption', 'nopreprocessoroutput', 'notime')

% Target: constant estimated, income elasticity imposed at 1 (in the .mod).
dbase = dyn_ols(dbase, {'AU_HH_OCOR_TARGET', 'AU_HH_OCOR', 'exp'}, {'AU_HH_OCOR_TARGET'}, {}, {{'au_consumption_tar_const'}}, rangeOLS);

% Trend-component pair by SUR.
sur(dbase, M_.param_names(1:2), {'AU_HH_OCOR', 'AU_H_Q_YER'}, 'AU_HH_OCOR', true, rangeExtVar);

% PAC host by NLS.
dbase.res_AU_HH_COR = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_HH_COR');
pac.initialize('pac_consumption');
pac.update.expectation('pac_consumption');
pac.estimate.nls('AU_CONSUMPTION_PAC', eparams_c, dbase, rangePAC, 'annealing');
pac.print('pac_consumption', 'AU_CONSUMPTION_PAC');

% Cherry-pick the estimated equations for the aggregate simulation model.
cherrypick('consumption', fullfile('..', 'simulation', 'estimation', 'consumption'), ...
    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('consumption block: estimated, cherrypicked, dbase_updated saved\n');
