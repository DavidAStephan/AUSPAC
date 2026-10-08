% run_m4_prod_sgap_legs_probe -- runner for m4_prod_sgap_legs_probe (ladder row M4, PARKED-PHASE
% MEASUREMENT, PART (a)). PRODUCTION-SIDE ONLY: no AUSPAC model is compiled, no auspac/model
% pipeline is touched. archive/ is read-only (compiling writes only its own gitignored build
% artefacts), exactly as m2_r8_channel_probe.m's own runner does.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m4_prod_sgap_legs_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
entryDir = pwd;
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'probes'));
    m4_prod_sgap_legs_probe;   % SCRIPT (m2_r8_channel_probe.m idiom)
catch ME
    fprintf('M4 PROD SGAP LEGS PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
