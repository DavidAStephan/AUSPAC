addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    brake_strength_probe;
catch ME
    fprintf('BRAKE STRENGTH PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
