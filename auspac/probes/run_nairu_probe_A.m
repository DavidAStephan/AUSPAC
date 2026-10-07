addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    nairu_probe_A;
catch ME
    fprintf('PROBE A: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
