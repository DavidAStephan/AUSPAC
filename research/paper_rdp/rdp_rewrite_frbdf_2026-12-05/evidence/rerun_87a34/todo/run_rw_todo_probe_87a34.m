% run_rw_todo_probe_87a34 -- runner for the RERUN_87A34 copy of rw_todo_probe.m (evidence/rerun_87a34/todo/, 2026-12-14). A copy of
% tools/run_rw_todo_probe.m whose tree is getenv('RW_ROOT') (the Tier D workspace ~/AUSPAC_devws, its joint asserted byte-identical to the
% live record by rerun_chain.sh before the call), not the live repository; the report goes to getenv('RW_TODO_OUT').
%   RW_ROOT=<tree> RW_TODO_OUT=<file> $AUSPAC_MATLAB -batch "run('<this folder>/run_rw_todo_probe_87a34.m')"
here = fileparts(mfilename('fullpath'));
repo = getenv('RW_ROOT'); assert(~isempty(repo) && isfolder(fullfile(repo, 'auspac', 'model')), 'run_rw_todo_probe_87a34: RW_ROOT is not a tree with auspac/model');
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
    fprintf(2, 'run_rw_todo_probe_87a34: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack)
        fprintf(2, '  at %s:%d\n', e.stack(k).name, e.stack(k).line);
    end
end
