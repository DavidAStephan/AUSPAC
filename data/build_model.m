function build_model()
%BUILD_MODEL  Master orchestrator: model-data CSVs -> all model-ready DATA objects, one command.
%
%   Run AFTER updating the single source of truth data/model_data_{quarterly,annual}.csv -- either
%   BY HAND (paste the new quarter) or via build_model_data.m (which rebuilds the CSVs from the raw
%   ABS/RBA/FRED source files). This script then regenerates, IN DEPENDENCY ORDER, every intermediate
%   derived CSV and .mat that the Dynare model and the estimators consume:
%
%       builders (derived CSVs)
%         -> prepare_supply_data / _sector      (supply_data*.mat)
%         -> compute_trend_objects              (trend_series.mat, trend_efficiency.mat, CES calib)
%         -> prepare_trade_price_data           (trade_price_data.mat)
%         -> prepare_household_income           (extended_dataset au_wt_H_real_gap)
%         -> prepare_l2_data_extras             (l2_data_layer*.mat)
%         -> prepare_estimation_data            (estimation_data.mat, estimation_meta.mat)
%
%   This rebuilds the model DATA. Estimator COEFFICIENTS (the au_pac.mod parameters) are a SEPARATE
%   step: run check_calibration_sync.m to see which have drifted from their estimators, then the
%   per-block estimators / patch_hpac / patch_pv to refresh them.
%
%   It does NOT run build_model_data.m: a hand-edited model_data CSV is authoritative, so run that
%   yourself first ONLY when you want to re-pull from the raw ABS/RBA/FRED files.
%
%   Usage:  matlab -batch "cd data; build_model"

here = fileparts(mfilename('fullpath'));
addpath(here);
addpath(fullfile(here, 'pac_blocks', 'matlab_io'));
addpath(fullfile(here, 'pac_blocks', 'pac_helpers'));

% Steps in dependency order (see the DAG in the header). Each is a script or function under data/.
STEPS = {
    % builders: raw/CSV -> intermediate derived CSVs
    'build_domestic_deflators'
    'build_dwelling_data'
    'build_market_sector_capital'
    'build_mining_investment_quarterly'
    'build_nonmining_investment_quarterly'
    'build_io_bridge'
    'build_house_price_spliced'
    'build_house_price_extended'
    % supply block -> supply_data*.mat  (needs market_sector_* from build_market_sector_capital)
    'prepare_supply_data'
    'prepare_supply_data_sector'
    % trends + CES calibration -> trend_series.mat (needs supply_data.mat)
    'compute_trend_objects'
    % remaining data prepares
    'prepare_trade_price_data'
    'prepare_household_income'
    'prepare_l2_data_extras'
    % estimation / forecast jump-off -> estimation_data.mat (needs trend_series.mat + nonmining_investment)
    'prepare_estimation_data'
};

fprintf('\n=== build_model: %d steps (model-data CSV -> model-ready data) ===\n', numel(STEPS));
tAll = tic; ok = {}; fail = {};
for i = 1:numel(STEPS)
    nm = STEPS{i}; t = tic;
    fprintf('[%2d/%2d] %-38s ... ', i, numel(STEPS), nm);
    try
        run_isolated(nm);
        fprintf('OK (%.1fs)\n', toc(t)); ok{end+1} = nm; %#ok<AGROW>
    catch e
        fprintf('FAILED: %s\n', e.message); fail{end+1} = nm; %#ok<AGROW>
    end
end
fprintf('\n=== build_model done in %.0fs: %d ok, %d failed ===\n', toc(tAll), numel(ok), numel(fail));
if ~isempty(fail)
    fprintf('FAILED steps: %s\n', strjoin(fail, ', '));
    error('build_model:stepFailed', '%d step(s) failed', numel(fail));
end
fprintf('Model-ready DATA regenerated. Coefficients: run check_calibration_sync.m to check drift.\n');
end

function run_isolated(name)
% Run a pipeline script/function in THIS function's workspace, isolated from build_model's.
% Functions are feval'd; scripts are run() in this frame (so their `clear`/vars can't touch the loop).
    if is_function(name)
        feval(name);
    else
        run(which(name));
    end
end

function tf = is_function(name)
    try
        nargin(name);   % errors for a script; returns arg count for a function
        tf = true;
    catch
        tf = false;
    end
end
