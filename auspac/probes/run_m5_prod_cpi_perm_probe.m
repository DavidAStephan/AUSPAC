% run_m5_prod_cpi_perm_probe -- runner for m5_prod_cpi_perm_probe (ladder row M5, PARKED-PHASE
% MEASUREMENT, PART (a)). PRODUCTION-SIDE ONLY: no AUSPAC model is compiled, no auspac/model
% pipeline is touched. archive/ is read-only (compiling writes only its own gitignored build
% artefacts), exactly as m4_prod_sgap_legs_probe.m's own runner does. RUN THIS FIRST -- PART (b)'s
% T7 idiom (not used by M5 directly, but the report this writes is a standing artefact other
% stages may read) reads production's report from the REAL repo.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m5_prod_cpi_perm_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
entryDir = pwd;
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'probes'));
    m5_prod_cpi_perm_probe;   % SCRIPT (m4_prod_sgap_legs_probe.m idiom)
catch ME
    fprintf('M5 PROD CPI PERM PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
