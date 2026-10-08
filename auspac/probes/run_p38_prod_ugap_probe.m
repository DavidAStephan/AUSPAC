% run_p38_prod_ugap_probe -- runner for p38_prod_ugap_probe (ladder row 3.8, MEASUREMENT-first,
% tag 3.8A, ARM P). PRODUCTION-SIDE ONLY: no AUSPAC model is compiled, no auspac/model pipeline is
% touched. archive/ is read-only (compiling writes only its own gitignored build artefacts), exactly
% as m4_prod_sgap_legs_probe.m's / m5_prod_cpi_perm_probe.m's own runners do.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_p38_prod_ugap_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
entryDir = pwd;
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'probes'));
    p38_prod_ugap_probe;   % SCRIPT (m4/m5 prod-probe idiom)
catch ME
    fprintf('P38 PROD UGAP PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
