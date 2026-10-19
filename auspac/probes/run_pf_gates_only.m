% run_pf_gates_only -- the PF GATES exhibit alone (P63 diagnosis; since ROW LS1, R284, register §1.-921, also the ROW SCREEN's W3e leg). pf_gates_auspac ALONE (W1, W2, W3, W3E-R with the per-host witness,
% and the negative controls) on the PF setup it builds itself (pf_exhibit_setup compiles the MCE joint; PF_SETUP_CACHE=1 caches its solves). NOT run:
% pf_phase0/phase2 probes, the monetary and HY exhibits, e2/e3. ⚠ The gate's precondition reads probes/pf_phase2_report.txt from DISK -- in a screen that
% is the RECORD's phase-2 report, not this model's; the screen token says so, and only the landing battery runs phase 2. Judge by the report token.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'gates'));
addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    pf_gates_auspac;
catch ME
    fprintf('PF GATES: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
