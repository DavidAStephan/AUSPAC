% run_scale_map_check — rebuild the bridge under the new units map, then assert the
% map series by series against the archived pre-change bridge (S2 of §1.-94).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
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
