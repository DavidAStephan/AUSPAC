% run_m3_exports_decomp_probe -- runner for m3_exports_decomp_probe, PART (a) ONLY (ladder row
% M3, the eps_g EXPORTS/RER transmission MEASUREMENT). Compiles PRODUCTION ONLY (archive/,
% read-only) -- the twin half runs in a SEPARATE session via run_m3_exports_decomp_probe_b.m
% (see m3_exports_decomp_probe.m's own header: the same-session hypothesis for the twin's
% earlier Newton failure is FALSIFIED -- the real cause was a mis-templated +1.0 trial).
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_m3_exports_decomp_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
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
