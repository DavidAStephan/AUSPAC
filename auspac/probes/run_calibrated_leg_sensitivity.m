% run_calibrated_leg_sensitivity.m -- ROW DB2.7: battery wrapper for calibrated_leg_sensitivity (R0, post-compile switches only).
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    calibrated_leg_sensitivity;
catch e
    fprintf(2, 'run_calibrated_leg_sensitivity: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack), fprintf(2, '  at %s:%d\n', e.stack(k).name, e.stack(k).line); end
end
