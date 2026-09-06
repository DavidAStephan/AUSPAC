% run_m5_twin_cpi_perm_probe -- runner for m5_twin_cpi_perm_probe (ladder row M5, PARKED-PHASE
% MEASUREMENT, PART (b)). SESSION SHAPE IDENTICAL TO run_m4_twin_sgap_legs_probe.m. Set `m5Arm`
% to 'S'|'L'|'CF0'|'CF1' BEFORE running this file (it is preserved across `dynare()`'s own
% workspace clear because it is set in the CALLER's base workspace and this runner is invoked by
% `run()`, not by name, so its own local variables clear but the caller's persist -- verified
% against the same contract m4's runner relies on for M_/oo_/options_ post-compile reads).
%
% ARM 'S' compiles the REAL repo's OWN dd_twin/model/consumption_joint.mod in place (no scratch).
% ARMs 'L'/'CF0'/'CF1' MUST be run with this file COPIED (or invoked in place) under the relevant
% scratch's own dd_twin/probes/, exactly as m4's own runner requires, so that
% `root = fileparts(fileparts(mfilename('fullpath')))` self-resolves to that scratch's dd_twin/.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "m5Arm='S'; run('dd_twin/probes/run_m5_twin_cpi_perm_probe.m')"
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "m5Arm='L'; run('$SCR_L/dd_twin/probes/run_m5_twin_cpi_perm_probe.m')"
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "m5Arm='CF0'; run('$SCR_CF/dd_twin/probes/run_m5_twin_cpi_perm_probe.m')"
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "m5Arm='CF1'; run('$SCR_CF/dd_twin/probes/run_m5_twin_cpi_perm_probe.m')"   % AFTER CF0 has completed and closed its report
assert(exist('m5Arm', 'var') == 1, 'run_m5_twin_cpi_perm_probe: set m5Arm to S/L/CF0/CF1 before running this file');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));   % <arm root>/dd_twin (self-resolved)
entryDir = pwd;
addpath(root);                                   % pval.m, pnames.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    % E4's edit (apply_m5_cf.py) wires au_pc_ecm's COMPILED DEFAULT to pprod('b_ECM_pc') via
    % prices.m's own port_pmx-style struct at build time (the same mechanism that gives
    % au_pc_gst its compiled value from pprod('alpha_GST')) -- so ARM CF1 needs NO override:
    % the pilot's own regeneration already baked in the live value. ONLY CF0 (the null) needs
    % an explicit post-compile override, via Dynare's own set_param_value accessor.
    if strcmp(m5Arm, 'CF0')
        set_param_value('au_pc_ecm', 0);
    end
    m5_twin_cpi_perm_probe;   % SCRIPT, CWD = <arm root>/dd_twin/model, m5Arm already set
catch ME
    fprintf('M5 TWIN CPI PERM PROBE (ARM %s): ABORTED\n%s\n', m5Arm, getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
