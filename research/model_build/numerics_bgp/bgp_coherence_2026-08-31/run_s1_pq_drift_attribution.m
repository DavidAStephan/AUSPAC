addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
repo = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(repo, 'dd_twin'));
addpath(fullfile(repo, 'dd_twin', 'parity'));
addpath(fullfile(repo, 'research', 'model_build/numerics_bgp/bgp_coherence_2026-08-31'));
try
    cd(fullfile(repo, 'dd_twin', 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    s1_pq_drift_attribution;
catch ME
    fprintf('S1 PQ DRIFT ATTRIBUTION RUNNER: FAILED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
