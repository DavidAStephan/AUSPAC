% run_s3 — S3 execution: the re-pointed pf_e2_e3 (R4-4) and the pi impact attribution
% instrument, on the current (post-S10A) compiled state. Judge by report tokens (§1.-66).
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('research/model_build/dd_twin_port/s3_exhibits_2026-08-31/run_s3.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
repo = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(repo, 'dd_twin'));
addpath(fullfile(repo, 'dd_twin', 'parity'));
addpath(fullfile(repo, 'dd_twin', 'probes'));
addpath(fullfile(repo, 'dd_twin', 'gates'));
addpath(fullfile(repo, 'dd_twin', 'model'));
addpath(fullfile(repo, 'research', 'model_build/dd_twin_port/s3_exhibits_2026-08-31'));
try
    cd(fullfile(repo, 'dd_twin', 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    pf_e2_e3;
    cd(fullfile(repo, 'dd_twin', 'model'));
    s3_pi_impact_attribution;
catch ME
    fprintf('S3 RUNNER: FAILED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
