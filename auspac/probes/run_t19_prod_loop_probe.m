addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    t19_prod_loop_probe;
    % ⚠ t19_prod_loop_probe.m itself generates auspac/model/consumption_joint_t19.mod and
    % issues the SECOND dynare() compile ('consumption_joint_t19', same options as above) —
    % see the NAMED RESOLUTION R1 in that file's header. Both compiles happen, in order, with
    % identical options, across this one try/catch.
catch ME
    fprintf('T19 PROD LOOP PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
