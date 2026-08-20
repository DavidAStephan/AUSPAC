% run_parity — re-run the parity exercises against the already-built joint model
% (blocks estimated and aggregated on disk). Recompiles consumption_joint (fast) to
% get M_. Judge by parity/*_report.txt tokens, never the exit code.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/parity/run_parity.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m
addpath(fullfile(root, 'parity'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    monetary_irf;
    tot_parking;
    govt_shock;
    cutover_package;   % scoping §6 items 1 and 4 (§1.-76)
catch ME
    fprintf('PARITY: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
