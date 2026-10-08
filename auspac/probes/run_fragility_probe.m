% run_fragility_probe — driver for fragility_probe (PASS 39).
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare')); dynare_config;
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
