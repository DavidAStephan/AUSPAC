% run_pf_battery — the PF half of AUSPAC battery, in the ladder order (§1.-90 K7):
% phase-0 (rebuilds the PF joint) -> phase-2 (rebuilds the MCE joint, re-derives
% PESTAR at 2T = 400) -> the three §6 exhibits. Each script asserts its own
% preconditions (CWD = auspac/model, the phase-2 token) and writes its own report;
% judge by the report tokens, never the exit code (§1.-66). pf_blip_probe is NOT
% run here — a pinned historical attribution (§1.-85).
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_battery.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m
addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'gates'));
addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    pf_phase0_probe;
    cd(fullfile(root, 'model'));
    pf_phase2_probe;
    cd(fullfile(root, 'model'));
    pf_monetary_irf;
    cd(fullfile(root, 'model'));
    pf_e2_e3;
    cd(fullfile(root, 'model'));
    pf_gates_auspac;
    cd(fullfile(root, 'model'));
    hyb_monetary_irf;   % ROW 4c-H3: LAST, because it compiles a different .mod. It restores
                        % fin-OFF on exit (C-H9) and LEAVES consumption_joint_hyb.mod on disk
                        % on purpose, so Check MF S4 cannot SKIP (E5).
catch ME
    fprintf('PF BATTERY: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
