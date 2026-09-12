% run_pf_fx_phase_horizon_probe -- runner for row 8.1's P4 probe (2026-09-12).
% Same preamble as run_pf_battery.m, deliberately: the probe's CWD contract is dd_twin/model and a
% second, different preamble is how two launchers drift apart.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_pf_fx_phase_horizon_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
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
