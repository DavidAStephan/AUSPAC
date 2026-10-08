% run_class_table_probe — the D2/D3 INSTRUMENT's own runner (ledger row 7.4, 2026-09-12).
%
% WHY IT EXISTS. `class_table_probe.m` is the instrument `check_three_regime.py`'s D2 and D3 are
% computed from — i.e. the instrument the programme's exit criterion is read off — and until this
% row it ran ONLY BY HAND. That is the same defect §1.-244/§1.-245 recorded twice before: Check H
% lived in a prose driver and was therefore in NO automated path and FAILING for a day, and the BGP
% coherence probe lived in a human habit and was as fresh as the last time somebody remembered it.
% ⛔ A CHECK KEPT OUTSIDE AUTOMATION IS A CHECK THAT SILENTLY GOES STALE. This puts the class table
% in the battery, so a battery cannot be spent without it, and its report's mtime then dates it.
%
% It follows run_pf_battery.m's own preamble exactly (dynare_config, the four addpaths, CWD =
% auspac/model) because the probe's CWD CONTRACT is that directory, and a second, different
% preamble is how two launchers drift apart.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_class_table_probe.m')"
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
    class_table_probe;
catch e
    % Judge by the report token, never the exit code (§1.-66). An abort is PRINTED so the battery's
    % .done block shows it rather than showing a stale report that looks like a fresh one.
    fprintf(2, 'run_class_table_probe: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack)
        fprintf(2, '  at %s:%d\n', e.stack(k).name, e.stack(k).line);
    end
end
