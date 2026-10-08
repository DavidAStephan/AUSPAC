% run_m2_r8_channel_probe -- runner for m2_r8_channel_probe (ladder rows 3.1+3.2 JOINT,
% pre-stage measurement M2). PRODUCTION-SIDE ONLY: no AUSPAC model is compiled, no auspac/model
% pipeline is touched. archive/ is read-only (compiling writes only its own gitignored build
% artefacts, exactly as m1_prestage_probe.m PART (a) does).
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m2_r8_channel_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
entryDir = pwd;
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'probes'));
    m2_r8_channel_probe;   % SCRIPT (pf_gn_wedge_probe.m / m1_prestage_probe.m PART (a) idiom)
catch ME
    fprintf('M2 R8 CHANNEL PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
