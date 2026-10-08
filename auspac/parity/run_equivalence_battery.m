% run_equivalence_battery — the equivalence test (rule P51). Recompiles consumption_joint (fast),
% then calls the exercise BY NAME with CWD = auspac/model. Writes NO sealed report.
%   $AUSPAC_MATLAB -batch "run('auspac/parity/run_equivalence_battery.m')"
% Judge by parity/equivalence_report.txt's final token after the run settles, never the exit code.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'parity'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    equivalence_battery;
catch ME
    fprintf('EQUIVALENCE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
