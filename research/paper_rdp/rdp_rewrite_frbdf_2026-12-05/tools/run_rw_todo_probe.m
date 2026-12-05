% run_rw_todo_probe -- runner for rw_todo_probe.m (programme RW, register §1.-1244); the preamble of auspac/probes/run_lr_probe.m.
%   $AUSPAC_MATLAB -batch "run('research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/tools/run_rw_todo_probe.m')"
here = fileparts(mfilename('fullpath'));
repo = fileparts(fileparts(fileparts(fileparts(here))));
addpath(fullfile(repo, 'auspac'));
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fullfile(repo, 'auspac');
addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
addpath(here);
try
    cd(fullfile(root, 'model'));
    rw_todo_probe;
catch e
    fprintf(2, 'run_rw_todo_probe: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack)
        fprintf(2, '  at %s:%d\n', e.stack(k).name, e.stack(k).line);
    end
end
