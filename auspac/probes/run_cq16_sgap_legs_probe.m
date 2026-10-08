% run_cq16_sgap_legs_probe -- runner for cq16_sgap_legs_probe (STAGE SPEC 3.1+3.2+3.3 JOINT v3
% §3 CONTROL C-Q16). SESSION SHAPE IDENTICAL TO auspac/parity/run_shock_battery.m -- path order
% and all (same idiom as run_m3_exports_decomp_probe_b.m). Run AFTER the L35A battery has
% compiled/regenerated auspac/model/consumption_joint.mod; this runner recompiles it once more
% (dynare() resets options_ on every compile, hence the probe's own re-assert of the canonical
% solver triple) but touches no file the battery reads.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_cq16_sgap_legs_probe.m')"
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
    cq16_sgap_legs_probe;   % SCRIPT, CWD = auspac/model (shock_battery.m's own contract)
catch ME
    fprintf('C-Q16 SGAP LEGS PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
