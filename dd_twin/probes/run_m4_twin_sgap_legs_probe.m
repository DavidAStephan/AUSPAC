% run_m4_twin_sgap_legs_probe -- runner for m4_twin_sgap_legs_probe (ladder row M4, PARKED-PHASE
% MEASUREMENT, PART (b)). SESSION SHAPE IDENTICAL TO run_cq16_sgap_legs_probe.m -- path order and
% all. MUST be run inside a SCRATCH clone rebuilt to the L35B model (see
% research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_scratch_build.sh); this runner compiles
% $SCR/dd_twin/model/consumption_joint.mod (dynare() resets options_ on every compile, hence the
% probe's own re-assert of the canonical solver triple).
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('$SCR/dd_twin/probes/run_m4_twin_sgap_legs_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));   % $SCR/dd_twin (self-resolved)
entryDir = pwd;
addpath(root);                                   % pval.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    m4_twin_sgap_legs_probe;   % SCRIPT, CWD = $SCR/dd_twin/model (shock_battery.m's own contract)
catch ME
    fprintf('M4 TWIN SGAP LEGS PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
