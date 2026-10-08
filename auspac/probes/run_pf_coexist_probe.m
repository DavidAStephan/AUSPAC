% run_pf_coexist_probe — driver for pf_coexist_probe (PASS 28).
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_coexist_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    pf_coexist_probe;
catch ME
    fprintf('PF COEXIST PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
