% run_m3_exports_decomp_probe -- runner for m3_exports_decomp_probe, PART (a) ONLY (ladder row
% M3, the eps_g EXPORTS/RER transmission MEASUREMENT). Compiles PRODUCTION ONLY (archive/,
% read-only) -- AUSPAC half runs in a SEPARATE session via run_m3_exports_decomp_probe_b.m
% (see m3_exports_decomp_probe.m's own header: the same-session hypothesis for AUSPAC's
% earlier Newton failure is FALSIFIED -- the real cause was a mis-templated +1.0 trial).
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m3_exports_decomp_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
entryDir = pwd;
addpath(root);                                   % pval.m
addpath(fullfile(root, 'probes'));               % m3_propagate_filter.m
try
    cd(fullfile(root, 'probes'));
    m3_exports_decomp_probe;   % SCRIPT (pf_gn_wedge_probe.m / m1_prestage_probe.m PART (a) idiom)
catch ME
    fprintf('M3 EXPORTS DECOMP PROBE (PART a): ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
