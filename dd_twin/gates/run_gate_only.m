% run_gate_only — re-run the pilot gate against the already-built joint model
% (steps 1-3 artefacts on disk). Recompiles consumption_joint (fast) to get M_.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m (run_parity.m's own pattern;
                                                 % absent here until §1.-88 — pilot_gate
                                                 % died at its first pval call)
addpath(fullfile(root, 'gates'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    pilot_gate;
catch ME
    fprintf('GATE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
