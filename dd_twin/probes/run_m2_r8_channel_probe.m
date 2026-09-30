% run_m2_r8_channel_probe -- runner for m2_r8_channel_probe (ladder rows 3.1+3.2 JOINT,
% pre-stage measurement M2). PRODUCTION-SIDE ONLY: no twin model is compiled, no dd_twin/model
% pipeline is touched. archive/ is read-only (compiling writes only its own gitignored build
% artefacts, exactly as m1_prestage_probe.m PART (a) does).
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_m2_r8_channel_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
entryDir = pwd;
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'probes'));
    m2_r8_channel_probe;   % SCRIPT (pf_gn_wedge_probe.m / m1_prestage_probe.m PART (a) idiom)
catch ME
    fprintf('M2 R8 CHANNEL PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
