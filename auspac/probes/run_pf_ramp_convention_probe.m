addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    pf_ramp_convention_probe;
catch ME
    fprintf('PF RAMP CONVENTION PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
