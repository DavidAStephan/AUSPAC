% run_rb3a_probe_conv — the §1.-108 REOPEN leg: rb3a_probe on the CARRIED-RESIDUAL baseline.
% Rule research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/DECISION_RULE_REOPEN.md. Report-only; no default flips.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    RB3A_BASE = struct('res_carry', 'hosts', 'res_window', 12);
    rb3a_probe;
catch ME
    fprintf('RB3A PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
