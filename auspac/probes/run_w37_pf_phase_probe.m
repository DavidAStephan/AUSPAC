% run_w37_pf_phase_probe — runner for probes/w37_pf_phase_probe.m (ladder row 3.7, R35's PF ground).
% Meant to run INSIDE `clause3_dryrun.sh --probe`, which supplies C3DRY_OUT and restores every file under auspac/.
% run_pf_battery.m's preamble, without the battery: only the PF solves this measurement needs.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    w37_pf_phase_probe;
catch ME
    fprintf('W37 PF PHASE PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
