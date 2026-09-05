% run_p4b3_probe -- runner for p4b3_pv_u_gap_probe (STAGE_SPEC_4A_B3_PV_U_GAP.md Sec0b PROBE
% P4B3). SESSION SHAPE IDENTICAL TO dd_twin/parity/run_shock_battery.m -- path order and all
% (same idiom as run_cq16_sgap_legs_probe.m). This runner recompiles consumption_joint.mod once
% (dynare() resets options_ on every compile, hence the probe's own re-assert of the canonical
% solver triple) but touches no file the battery reads. Read-only: no block, parity, model, pin
% or dbase file is edited by this run.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_p4b3_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
entryDir = pwd;
addpath(root);                                   % pval.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    p4b3_pv_u_gap_probe;   % SCRIPT, CWD = dd_twin/model (shock_battery.m's own contract)
catch ME
    fprintf('P4B3 PV_U_GAP PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
