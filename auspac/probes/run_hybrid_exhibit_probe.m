% run_hybrid_exhibit_probe — runner for hybrid_exhibit_probe (ladder row 4c-H1,
% STAGE_SPEC_4C_H1_HYBRID_MODE.md). Judge by the report token, never the exit code —
% MATLAB may segfault at teardown after PF runs (§1.-66). SESSION SHAPE per rb3a's own
% runner (run_rb3a_probe.m): set paths, cd to auspac/model/, call the probe BY NAME.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_hybrid_exhibit_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    hybrid_exhibit_probe;
catch ME
    fprintf('HYBRID EXHIBIT PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
