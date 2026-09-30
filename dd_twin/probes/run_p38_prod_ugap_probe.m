% run_p38_prod_ugap_probe -- runner for p38_prod_ugap_probe (ladder row 3.8, MEASUREMENT-first,
% tag 3.8A, ARM P). PRODUCTION-SIDE ONLY: no twin model is compiled, no dd_twin/model pipeline is
% touched. archive/ is read-only (compiling writes only its own gitignored build artefacts), exactly
% as m4_prod_sgap_legs_probe.m's / m5_prod_cpi_perm_probe.m's own runners do.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_p38_prod_ugap_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
entryDir = pwd;
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'probes'));
    p38_prod_ugap_probe;   % SCRIPT (m4/m5 prod-probe idiom)
catch ME
    fprintf('P38 PROD UGAP PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
