% run_equivalence_battery — the equivalence test (rule P51). Recompiles consumption_joint (fast),
% then calls the exercise BY NAME with CWD = dd_twin/model. Writes NO sealed report.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/parity/run_equivalence_battery.m')"
% Judge by parity/equivalence_report.txt's final token after the run settles, never the exit code.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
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
