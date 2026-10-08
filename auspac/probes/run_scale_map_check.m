% run_scale_map_check — rebuild the bridge under the new units map, then assert the
% map series by series against the archived pre-change bridge (S2 of §1.-94).
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
addpath(fullfile(root, 'probes'));
try
    run(fullfile(root, 'data', 'build_dbase.m'));
    scale_map_check;
catch ME
    fprintf('SCALE MAP CHECK: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
