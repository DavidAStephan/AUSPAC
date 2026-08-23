% run_fragility_probe — driver for fragility_probe (PASS 39).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    fragility_probe;
catch ME
    fprintf('FRAGILITY REGISTER: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
