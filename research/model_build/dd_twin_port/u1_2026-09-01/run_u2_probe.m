% run_u2_probe — the RUNNER for u2_i10y_park_probe.m.
%
% ⚠⚠ WHY THIS FILE HAD TO EXIST BEFORE THE PROBE COULD BE RUN AT ALL (2026-09-01, S0/PHASE 0).
% `u2_i10y_park_probe.m` was written on 2026-09-01 with a CWD CONTRACT (`CWD = auspac/model`)
% and NO RUNNER, and the obvious invocation cannot satisfy that contract:
%
%     matlab -batch "run('research/model_build/dd_twin_port/u1_2026-09-01/u2_i10y_park_probe.m')"     % ⛔ FAILS
%
% because MATLAB's `run()` CHANGES THE CURRENT FOLDER TO THE SCRIPT'S OWN FOLDER before
% executing it. So the probe ran with CWD = research/model_build/dd_twin_port/u1_2026-09-01 and tripped its own first
% assert. `-sd auspac/model` does not help either — `run()` cds AFTER the -sd. The auspac's own
% convention is the fix and it is already in the repo: every CWD-contracted probe is called BY
% NAME from a runner that has cd'd first (`run_pf_battery.m`, `run_parity.m`).
%
% ⚠ AND THE PROBE ALSO NEEDS `M_`. `auspac_baseline` reads the joint model's JSON through
% `M_.fname`, so a compile must precede it or the failure is the un-obvious
% "Dot indexing is not supported for variables of type double" (M_ still a double).
% `run_parity.m`'s first line is the same recompile, and for the same reason.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('research/model_build/dd_twin_port/u1_2026-09-01/run_u2_probe.m')"
%
% Judge by research/model_build/dd_twin_port/u1_2026-09-01/U2_I10Y_PARK_PROBE_REPORT.txt, never the exit code (§1.-66).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
here = fileparts(mfilename('fullpath'));
repo = fileparts(fileparts(fileparts(fileparts(here))));
root = fullfile(repo, 'auspac');
addpath(root);                                   % pval.m
addpath(fullfile(root, 'parity'));               % auspac_baseline
addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'model'));
addpath(here);                                   % the probe itself
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    u2_i10y_park_probe;                          % BY NAME — see the header
catch ME
    fprintf('U2 PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
