% run_nairu_probe — compile the (ported) joint model and run nairu_reanchor_probe.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare')); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    nairu_reanchor_probe;
catch ME
    fprintf('NAIRU PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
