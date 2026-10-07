% run_s3b — rerun ONLY the pi attribution instrument (run 1 hit the mlP-1 index bug;
% pf_e2_e3's re-run stands and is not repeated). Judge by the report token (§1.-66).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
repo = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(repo, 'auspac'));
addpath(fullfile(repo, 'auspac', 'parity'));
addpath(fullfile(repo, 'auspac', 'probes'));
addpath(fullfile(repo, 'auspac', 'model'));
addpath(fullfile(repo, 'research', 'model_build/dd_twin_port/s3_exhibits_2026-08-31'));
try
    cd(fullfile(repo, 'auspac', 'model'));
    s3_pi_impact_attribution;
catch ME
    fprintf('S3B RUNNER: FAILED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
