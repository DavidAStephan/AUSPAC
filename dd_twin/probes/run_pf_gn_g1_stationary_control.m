% run_pf_gn_g1_stationary_control — runner for the G1 stationary-host control (ladder row 0.8,
% WORKFLOW_UNBLOCK W0.4). TEXT ONLY: no Dynare, no compile, no solve — it reads the generated
% consumption_joint.mod and doctors a COPY IN MEMORY. Judge by the report token.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_pf_gn_g1_stationary_control.m')"
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    pf_gn_g1_stationary_control;
catch ME
    fprintf('G1 STATIONARY-HOST CONTROL: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
