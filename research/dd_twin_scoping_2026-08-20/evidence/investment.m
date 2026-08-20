% Probe 1b: investment block estimation (runs AFTER consumption.m; appends its DB).

nls = true;

% Load the database consumption.m saved.
dbase = dseries('model_data_updated.mat');

% tmp investment data for target estimation
dbase.U2_ITR_tmp = dbase.U2_ITR;

rangeExtVar = dates('2000Q1'):dates('2018Q4');
rangeOLS    = dates('2000Q1'):dates('2018Q4');
rangePAC    = dates('2001Q2'):dates('2017Q4');

if isfolder(sprintf('%s/+investment', pwd()))
    rmdir('+investment', 's');
end
if isfolder(sprintf('%s/investment', pwd()))
    rmdir('investment', 's');
end

dynare('investment', 'nopreprocessoroutput', 'notime')

% Estimate the investment target by OLS
dbase = dyn_ols(dbase, {'U2_OITR_TARGET', 'U2_OITR', 'exp'}, {'U2_OITR_TARGET'}, {}, {{'u2_investment_tar_const'}}, rangeOLS);

% SUR estimation of the extended VAR (OITR ECM + shared trend)
sur(dbase, M_.param_names(1:2), strcat('U2_', {'OITR', 'H_Q_YER400'}), 'U2_OITR', true, rangeExtVar);

% PAC estimation
dbase.res_U2_ITR = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_U2_ITR');

pac.initialize('pac_investment');
pac.update.expectation('pac_investment');

if nls
    pac.estimate.nls('U2_INVESTMENT_PAC', eparams_i, dbase, rangePAC, 'annealing');
else
    pac.estimate.iterative_ols('U2_INVESTMENT_PAC', eparams_i, dbase, rangePAC);
end

pac.print('pac_investment', 'U2_INVESTMENT_PAC');

% Cherry-pick into the investment-specific estimation folder
investment_vars_simul = strcat('U2_', {'INVESTMENT_PAC', 'OITR_TARGET'});
cherrypick('investment', [cd,'/simulation/estimation_i/'], investment_vars_simul, false);

dbase.save('model_data_updated2');
