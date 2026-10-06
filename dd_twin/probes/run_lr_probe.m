% run_lr_probe — the D0 (LONG-RUN NEUTRALITY) instrument's runner. Phase N0 of the dd-form production programme
% (research/model_build/programmes/dd_form_production_2026-09-16/prompt.md §4 "How the walls are wired"). Same preamble as run_class_table_probe.m, for
% the same reason: the probe's CWD contract is dd_twin/model, and two launchers with different preambles drift apart.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_lr_probe.m')"
% ⚠ It PARSES the class table's normalised impulses, so it runs AFTER run_class_table_probe in run_step.sh.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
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
    lr_probe;
catch e
    % Judge by the report token, never the exit code (§1.-66). An abort is PRINTED so the .done block shows it.
    fprintf(2, 'run_lr_probe: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack)
        fprintf(2, '  at %s:%d\n', e.stack(k).name, e.stack(k).line);
    end
end
