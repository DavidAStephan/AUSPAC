% run_m5_prod_cpi_perm_probe -- runner for m5_prod_cpi_perm_probe (ladder row M5, PARKED-PHASE
% MEASUREMENT, PART (a)). PRODUCTION-SIDE ONLY: no twin model is compiled, no dd_twin/model
% pipeline is touched. archive/ is read-only (compiling writes only its own gitignored build
% artefacts), exactly as m4_prod_sgap_legs_probe.m's own runner does. RUN THIS FIRST -- PART (b)'s
% T7 idiom (not used by M5 directly, but the report this writes is a standing artefact other
% stages may read) reads production's report from the REAL repo.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_m5_prod_cpi_perm_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
entryDir = pwd;
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'probes'));
    m5_prod_cpi_perm_probe;   % SCRIPT (m4_prod_sgap_legs_probe.m idiom)
catch ME
    fprintf('M5 PROD CPI PERM PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
