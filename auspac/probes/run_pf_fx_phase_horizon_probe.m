% run_pf_fx_phase_horizon_probe -- runner for row 8.1's P4 probe (2026-09-12).
% Same preamble as run_pf_battery.m, deliberately: the probe's CWD contract is auspac/model and a
% second, different preamble is how two launchers drift apart.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_fx_phase_horizon_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    pf_fx_phase_horizon_probe;
catch e
    fprintf(2, 'run_pf_fx_phase_horizon_probe: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack)
        fprintf(2, '  at %s:%d\n', e.stack(k).name, e.stack(k).line);
    end
end
