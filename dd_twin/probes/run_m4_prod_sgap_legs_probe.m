% run_m4_prod_sgap_legs_probe -- runner for m4_prod_sgap_legs_probe (ladder row M4, PARKED-PHASE
% MEASUREMENT, PART (a)). PRODUCTION-SIDE ONLY: no twin model is compiled, no dd_twin/model
% pipeline is touched. archive/ is read-only (compiling writes only its own gitignored build
% artefacts), exactly as m2_r8_channel_probe.m's own runner does.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_m4_prod_sgap_legs_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
entryDir = pwd;
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'probes'));
    m4_prod_sgap_legs_probe;   % SCRIPT (m2_r8_channel_probe.m idiom)
catch ME
    fprintf('M4 PROD SGAP LEGS PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
