% run_p4b3_probe -- runner for p4b3_pv_u_gap_probe (STAGE_SPEC_4A_B3_PV_U_GAP.md Sec0b PROBE
% P4B3). SESSION SHAPE IDENTICAL TO auspac/parity/run_shock_battery.m -- path order and all
% (same idiom as run_cq16_sgap_legs_probe.m). This runner recompiles consumption_joint.mod once
% (dynare() resets options_ on every compile, hence the probe's own re-assert of the canonical
% solver triple) but touches no file the battery reads. Read-only: no block, parity, model, pin
% or dbase file is edited by this run.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_p4b3_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
entryDir = pwd;
addpath(root);                                   % pval.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    p4b3_pv_u_gap_probe;   % SCRIPT, CWD = auspac/model (shock_battery.m's own contract)
catch ME
    fprintf('P4B3 PV_U_GAP PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
