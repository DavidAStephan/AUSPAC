% run_lr_probe — the D0 (LONG-RUN NEUTRALITY) instrument's runner. Phase N0 of the dd-form production programme
% (research/model_build/programmes/dd_form_production_2026-09-16/prompt.md §4 "How the walls are wired"). Same preamble as run_class_table_probe.m, for
% the same reason: the probe's CWD contract is auspac/model, and two launchers with different preambles drift apart.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_lr_probe.m')"
% ⚠ It PARSES the class table's normalised impulses, so it runs AFTER run_class_table_probe in run_step.sh.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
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
    lr_probe;
catch e
    % Judge by the report token, never the exit code (§1.-66). An abort is PRINTED so the .done block shows it.
    fprintf(2, 'run_lr_probe: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack)
        fprintf(2, '  at %s:%d\n', e.stack(k).name, e.stack(k).line);
    end
end
