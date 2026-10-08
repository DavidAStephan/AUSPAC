% run_m1_prestage_probe — runner for m1_prestage_probe (ladder rows 3.1+3.2 JOINT,
% pre-stage measurement M1), the PF battery's own path/CWD idiom (run_pf_battery.m /
% run_pf_gn_wedge_probe.m). Judge by the report token, never the exit code (§1.-66:
% MATLAB segfaults at teardown after PF runs).
%
% M1 is a MEASUREMENT: no model file is edited, no pin moves. Every parameter
% override (`au_s_uip = 0`) is on a live global M_ and is restored before the probe
% returns. The probe touches `archive/` only by COMPILING (au_pac.mod under REGIME=0,
% the same read-only compile every gate/pin script performs) — it never writes into
% archive/pins/ or any tracked archive/ source file.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m1_prestage_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
entryDir = pwd;
addpath(root);                                   % pval.m
addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'gates'));
addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    m1_prestage_probe;   % SCRIPT (pf_gn_wedge_probe.m's own idiom) -- no block pipeline,
                          % recompiles the on-disk consumption_joint.mod directly
catch ME
    fprintf('M1 PRE-STAGE MEASUREMENT: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
cd(entryDir);
